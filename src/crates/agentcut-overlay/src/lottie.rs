// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 agentcut contributors

//! Lottie vector animation rendering via `velato` + `vello` on `wgpu`.
//!
//! Renders any Lottie Bodymovin `.json` frame at arbitrary resolution onto a
//! transparent `Rgba8Unorm` GPU texture and reads back unpremultiplied straight
//! RGBA8 pixels matching `concat-render`'s compositor convention.

use std::collections::HashMap;
use std::path::Path;
use std::sync::{Arc, Mutex, OnceLock};
use std::time::Duration;

use concat_core::frame::Frame;
use concat_core::time::{FrameRate, Rational};
use velato::vello;
use vello::kurbo::Affine;
use vello::peniko::Color;

use crate::util::{fps_to_frame_rate, unpremultiply_rgba8};

/// Timeout for GPU readback polls so a wedged driver never hangs a render.
const GPU_POLL_WAIT: Duration = Duration::from_secs(30);

/// Fast sniff returning `true` when `path` is a `.json` file whose root JSON
/// object looks like a Lottie Bodymovin animation (`v`, `fr`, `ip`, `op`,
/// `layers`), avoiding false positives on `.seq.json` or arbitrary JSON files.
pub fn is_lottie_file(path: &Path) -> bool {
    let Some(name) = path.file_name().and_then(|n| n.to_str()) else {
        return false;
    };
    let lower = name.to_ascii_lowercase();
    if !lower.ends_with(".json") || lower.ends_with(".seq.json") {
        return false;
    }
    let Ok(bytes) = std::fs::read(path) else {
        return false;
    };
    is_lottie_bytes(&bytes)
}

/// Returns `true` when `bytes` is a JSON object carrying Lottie Bodymovin root
/// fields (`fr`, `ip`, `op`, `layers`).
pub fn is_lottie_bytes(bytes: &[u8]) -> bool {
    let Ok(val) = serde_json::from_slice::<serde_json::Value>(bytes) else {
        return false;
    };
    let Some(obj) = val.as_object() else {
        return false;
    };
    obj.get("fr").is_some_and(|v| v.is_number())
        && obj.get("ip").is_some_and(|v| v.is_number())
        && obj.get("op").is_some_and(|v| v.is_number())
        && obj.get("layers").is_some_and(|v| v.is_array())
}

/// Parsed Lottie composition ready for frame-accurate GPU vector rendering.
#[derive(Clone)]
pub struct LottieAnimation {
    /// Velato runtime composition.
    pub composition: Arc<velato::Composition>,
    /// Optional decoded raster image assets referenced by Lottie image layers.
    pub images: Arc<HashMap<String, vello::peniko::ImageData>>,
    /// Authored width in pixels.
    pub width: u32,
    /// Authored height in pixels.
    pub height: u32,
    /// Exact frame rate.
    pub fps: FrameRate,
    /// Total duration of one full pass (`(op - ip) / fr`).
    pub duration: Rational,
    /// Frame count (`op - ip`).
    pub frames: u32,
}

impl LottieAnimation {
    /// Parses Lottie Bodymovin JSON bytes.
    pub fn from_slice(bytes: &[u8]) -> Result<Self, String> {
        let comp = velato::Composition::from_slice(bytes)
            .map_err(|e| format!("could not parse Lottie animation: {e}"))?;
        let width = u32::try_from(comp.width).unwrap_or(512).max(1);
        let height = u32::try_from(comp.height).unwrap_or(512).max(1);
        let fr = if comp.frame_rate.is_finite() && comp.frame_rate > 0.0 {
            comp.frame_rate
        } else {
            30.0
        };
        let span = (comp.frames.end - comp.frames.start).max(1.0);
        let fps = fps_to_frame_rate(fr);
        let dur_us = ((span / fr) * 1_000_000.0).round().max(1.0) as i64;
        let duration = Rational::new(dur_us, 1_000_000);
        let frames = span.round().max(1.0) as u32;

        Ok(Self {
            composition: Arc::new(comp),
            images: Arc::new(HashMap::new()),
            width,
            height,
            fps,
            duration,
            frames,
        })
    }

    /// Evaluates and renders the Lottie animation at exact timeline instant
    /// `time` onto a transparent `(target_w, target_h)` straight-RGBA8 [`Frame`].
    pub fn render_frame(
        &self,
        time: Rational,
        target_w: u32,
        target_h: u32,
        looping: bool,
    ) -> Result<Frame, String> {
        let comp = &self.composition;
        let fr = if comp.frame_rate.is_finite() && comp.frame_rate > 0.0 {
            comp.frame_rate
        } else {
            30.0
        };
        let span = (comp.frames.end - comp.frames.start).max(1.0);
        let raw_f = time.as_f64() * fr;
        let local_f = if looping {
            raw_f.rem_euclid(span)
        } else {
            raw_f.clamp(0.0, (span - 1e-4).max(0.0))
        };
        let lottie_frame = comp.frames.start + local_f;

        let target_w = target_w.max(1);
        let target_h = target_h.max(1);
        let src_w = f64::from(self.width);
        let src_h = f64::from(self.height);
        let scale = (f64::from(target_w) / src_w).min(f64::from(target_h) / src_h);
        let tx = (f64::from(target_w) - src_w * scale) * 0.5;
        let ty = (f64::from(target_h) - src_h * scale) * 0.5;
        let transform = Affine::translate((tx, ty)) * Affine::scale(scale);

        let mut velato_renderer = velato::Renderer::new();
        let scene =
            velato_renderer.render_to_vello_scene(comp, &self.images, lottie_frame, transform, 1.0);

        let pixels = VelloGpu::render_scene(&scene, target_w, target_h)?;
        Frame::from_rgba(target_w, target_h, pixels).ok_or_else(|| {
            format!("rendered Lottie buffer size mismatch for {target_w}x{target_h}")
        })
    }
}

/// Shared headless Vello GPU renderer backed by `wgpu 30`.
struct VelloGpu {
    device: wgpu::Device,
    queue: wgpu::Queue,
    renderer: vello::Renderer,
    /// Reusable target texture `(width, height, texture, view)`.
    target: Option<(u32, u32, wgpu::Texture, wgpu::TextureView)>,
}

impl VelloGpu {
    fn open() -> Result<Self, String> {
        let force_software = std::env::var("CONCAT_GPU").is_ok_and(|v| v == "software");
        let attempts: &[bool] = if force_software {
            &[true]
        } else {
            &[false, true]
        };

        let mut last_err = String::from("no compatible wgpu adapter found");
        for &software in attempts {
            let instance =
                wgpu::Instance::new(wgpu::InstanceDescriptor::new_without_display_handle());
            let adapter =
                match pollster::block_on(instance.request_adapter(&wgpu::RequestAdapterOptions {
                    power_preference: wgpu::PowerPreference::HighPerformance,
                    force_fallback_adapter: software,
                    compatible_surface: None,
                    apply_limit_buckets: false,
                })) {
                    Ok(a) => a,
                    Err(e) => {
                        last_err = format!("wgpu request_adapter(software={software}): {e}");
                        continue;
                    }
                };

            let (device, queue) =
                match pollster::block_on(adapter.request_device(&wgpu::DeviceDescriptor {
                    label: Some("agentcut vello lottie"),
                    required_features: wgpu::Features::empty(),
                    required_limits: wgpu::Limits::default(),
                    ..Default::default()
                })) {
                    Ok(pair) => pair,
                    Err(e) => {
                        last_err = format!("wgpu request_device(software={software}): {e}");
                        continue;
                    }
                };

            let renderer = vello::Renderer::new(
                &device,
                vello::RendererOptions {
                    use_cpu: false,
                    antialiasing_support: vello::AaSupport::area_only(),
                    num_init_threads: None,
                    pipeline_cache: None,
                },
            )
            .map_err(|e| format!("could not initialize vello renderer: {e}"))?;

            return Ok(Self {
                device,
                queue,
                renderer,
                target: None,
            });
        }
        Err(last_err)
    }

    fn render_scene(scene: &vello::Scene, width: u32, height: u32) -> Result<Vec<u8>, String> {
        static SHARED: OnceLock<Mutex<Option<VelloGpu>>> = OnceLock::new();
        let mutex = SHARED.get_or_init(|| Mutex::new(None));
        let mut guard = mutex
            .lock()
            .unwrap_or_else(|poisoned| poisoned.into_inner());
        if guard.is_none() {
            *guard = Some(Self::open()?);
        }
        let ctx = guard.as_mut().expect("just initialized");
        ctx.render_rgba8(scene, width, height)
    }

    fn render_rgba8(
        &mut self,
        scene: &vello::Scene,
        width: u32,
        height: u32,
    ) -> Result<Vec<u8>, String> {
        let reuse = self
            .target
            .as_ref()
            .is_some_and(|(w, h, _, _)| *w == width && *h == height);
        if !reuse {
            let texture = self.device.create_texture(&wgpu::TextureDescriptor {
                label: Some("agentcut vello target"),
                size: wgpu::Extent3d {
                    width,
                    height,
                    depth_or_array_layers: 1,
                },
                mip_level_count: 1,
                sample_count: 1,
                dimension: wgpu::TextureDimension::D2,
                format: wgpu::TextureFormat::Rgba8Unorm,
                usage: wgpu::TextureUsages::STORAGE_BINDING | wgpu::TextureUsages::COPY_SRC,
                view_formats: &[],
            });
            let view = texture.create_view(&wgpu::TextureViewDescriptor::default());
            self.target = Some((width, height, texture, view));
        }

        let (_, _, texture, view) = self.target.as_ref().expect("target present");
        let params = vello::RenderParams {
            base_color: Color::TRANSPARENT,
            width,
            height,
            antialiasing_method: vello::AaConfig::Area,
        };
        self.renderer
            .render_to_texture(&self.device, &self.queue, scene, view, &params)
            .map_err(|e| format!("vello render_to_texture failed: {e}"))?;

        let unpadded_row = width * 4;
        let align = wgpu::COPY_BYTES_PER_ROW_ALIGNMENT;
        let padded_row = unpadded_row.div_ceil(align) * align;
        let buf_size = u64::from(padded_row) * u64::from(height);

        let staging = self.device.create_buffer(&wgpu::BufferDescriptor {
            label: Some("agentcut vello readback"),
            size: buf_size,
            usage: wgpu::BufferUsages::COPY_DST | wgpu::BufferUsages::MAP_READ,
            mapped_at_creation: false,
        });

        let mut encoder = self
            .device
            .create_command_encoder(&wgpu::CommandEncoderDescriptor {
                label: Some("agentcut vello copy"),
            });
        encoder.copy_texture_to_buffer(
            wgpu::TexelCopyTextureInfo {
                texture,
                mip_level: 0,
                origin: wgpu::Origin3d::ZERO,
                aspect: wgpu::TextureAspect::All,
            },
            wgpu::TexelCopyBufferInfo {
                buffer: &staging,
                layout: wgpu::TexelCopyBufferLayout {
                    offset: 0,
                    bytes_per_row: Some(padded_row),
                    rows_per_image: Some(height),
                },
            },
            wgpu::Extent3d {
                width,
                height,
                depth_or_array_layers: 1,
            },
        );
        self.queue.submit([encoder.finish()]);

        let slice = staging.slice(..);
        let (tx, rx) = std::sync::mpsc::channel();
        slice.map_async(wgpu::MapMode::Read, move |res| {
            let _ = tx.send(res);
        });
        self.device
            .poll(wgpu::PollType::Wait {
                submission_index: None,
                timeout: Some(GPU_POLL_WAIT),
            })
            .map_err(|e| format!("vello GPU readback poll failed: {e}"))?;
        rx.recv_timeout(GPU_POLL_WAIT)
            .map_err(|_| "vello GPU readback timed out".to_owned())?
            .map_err(|e| format!("vello buffer map failed: {e}"))?;

        let mapped = slice
            .get_mapped_range()
            .map_err(|e| format!("vello readback buffer range error: {e}"))?;
        let mut pixels = vec![0u8; (unpadded_row * height) as usize];
        for row in 0..height as usize {
            let src_off = row * padded_row as usize;
            let dst_off = row * unpadded_row as usize;
            pixels[dst_off..dst_off + unpadded_row as usize]
                .copy_from_slice(&mapped[src_off..src_off + unpadded_row as usize]);
        }
        drop(mapped);
        staging.unmap();

        // Vello renders premultiplied RGBA8 onto Color::TRANSPARENT; convert to
        // straight RGBA8 for `concat-render`.
        unpremultiply_rgba8(&mut pixels);
        Ok(pixels)
    }
}
