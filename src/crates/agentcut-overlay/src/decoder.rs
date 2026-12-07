// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 agentcut contributors

//! Unified `concat_media::MediaProvider`, `FrameSource`, and `SeekableSource`
//! implementation for Lottie, APNG, image sequences, and tinted SVG overlays.

use std::path::{Path, PathBuf};
use std::sync::Arc;

use concat_core::frame::{Frame, Signal};
use concat_core::time::{FrameRate, Rational};
use concat_media::{
    ColorRange, DecodeOptions, Error as MediaError, FrameSource, MediaInfo, MediaProvider,
    ProvidedDecoder, Result as MediaResult, SeekableSource, VideoStream,
};

use crate::apng::{ApngAnimation, is_apng_file};
use crate::catalogue::{ResolvedAsset, resolve_catalogue_asset};
use crate::lottie::{LottieAnimation, is_lottie_file};
use crate::sequence::{ImageSequence, is_sequence_path};
use crate::svg::{DEFAULT_ICON_SIZE, build_iconify_svg, probe_svg_bytes, render_svg_bytes};
use crate::types::{
    OVERLAY_CATALOGUE_PREFIX, OVERLAY_FILE_PREFIX, OverlayOptions, OverlayTarget, parse_overlay_uri,
};

enum SourceKind {
    Lottie(LottieAnimation),
    Apng(ApngAnimation),
    Sequence(ImageSequence),
    Svg { frame: Frame },
}

struct OpenedOverlay {
    kind: SourceKind,
    codec: &'static str,
    width: u32,
    height: u32,
    fps: FrameRate,
    duration: Option<Rational>,
    looping: bool,
}

fn fail(path: &Path, detail: impl Into<String>) -> MediaError {
    MediaError::Probe {
        path: path.to_path_buf(),
        detail: detail.into(),
    }
}

fn load_overlay(path: &Path, target_size: Option<(u32, u32)>) -> MediaResult<OpenedOverlay> {
    let raw_str = path.to_string_lossy();
    let (target, opts) = match parse_overlay_uri(&raw_str) {
        Ok(Some(parsed)) => parsed,
        Ok(None) => (
            OverlayTarget::File(path.to_path_buf()),
            OverlayOptions::default(),
        ),
        Err(msg) => return Err(fail(path, msg)),
    };

    match target {
        OverlayTarget::Catalogue(id) => {
            let (_info, asset) =
                resolve_catalogue_asset(&id).map_err(|e| fail(path, e.to_string()))?;
            match asset {
                ResolvedAsset::LottieBytes(bytes) => {
                    let anim = LottieAnimation::from_slice(&bytes).map_err(|e| fail(path, e))?;
                    let (w, h) = fit_vector_dims(anim.width, anim.height, opts.size, target_size);
                    let looping = opts.looping.unwrap_or(false);
                    let duration = (!looping).then_some(anim.duration);
                    Ok(OpenedOverlay {
                        fps: anim.fps,
                        kind: SourceKind::Lottie(anim),
                        codec: "lottie",
                        width: w,
                        height: h,
                        duration,
                        looping,
                    })
                }
                ResolvedAsset::ApngBytes(bytes) => {
                    let anim = ApngAnimation::decode(&bytes).map_err(|e| fail(path, e))?;
                    let (w, h) = fit_raster_dims(anim.width, anim.height, opts.size, target_size);
                    let looping = opts.looping.unwrap_or(false);
                    let duration = (!looping).then_some(anim.duration);
                    Ok(OpenedOverlay {
                        fps: anim.fps,
                        kind: SourceKind::Apng(anim),
                        codec: "apng",
                        width: w,
                        height: h,
                        duration,
                        looping,
                    })
                }
                ResolvedAsset::IconifySvg {
                    width,
                    height,
                    body,
                } => {
                    let default_side = opts.size.unwrap_or(DEFAULT_ICON_SIZE);
                    let svg_doc = build_iconify_svg(width, height, &body, opts.color.as_deref());
                    let frame =
                        render_svg_bytes(svg_doc.as_bytes(), None, target_size, default_side, None)
                            .map_err(|e| fail(path, e))?;
                    let (w, h) = (frame.width(), frame.height());
                    Ok(OpenedOverlay {
                        kind: SourceKind::Svg { frame },
                        codec: "svg",
                        width: w,
                        height: h,
                        fps: FrameRate::new(Rational::from_int(25)),
                        duration: None,
                        looping: true,
                    })
                }
                ResolvedAsset::SvgBytes {
                    bytes,
                    resource_dir,
                    is_icon,
                } => {
                    let default_side =
                        opts.size
                            .unwrap_or(if is_icon { DEFAULT_ICON_SIZE } else { 1080 });
                    let color = opts
                        .color
                        .as_deref()
                        .or_else(|| is_icon.then_some("#ffffff"));
                    let frame = render_svg_bytes(
                        &bytes,
                        resource_dir.as_deref(),
                        target_size,
                        default_side,
                        color,
                    )
                    .map_err(|e| fail(path, e))?;
                    let (w, h) = (frame.width(), frame.height());
                    Ok(OpenedOverlay {
                        kind: SourceKind::Svg { frame },
                        codec: "svg",
                        width: w,
                        height: h,
                        fps: FrameRate::new(Rational::from_int(25)),
                        duration: None,
                        looping: true,
                    })
                }
                ResolvedAsset::SequencePath {
                    path: seq_path,
                    fps: stored_fps,
                } => {
                    let seq = ImageSequence::open(&seq_path, opts.fps.or(stored_fps))
                        .map_err(|e| fail(path, e))?;
                    let (w, h) = fit_raster_dims(seq.width, seq.height, opts.size, target_size);
                    let looping = opts.looping.unwrap_or(seq.default_looping);
                    let duration = (!looping).then_some(seq.duration);
                    Ok(OpenedOverlay {
                        fps: seq.fps,
                        kind: SourceKind::Sequence(seq),
                        codec: "image-sequence",
                        width: w,
                        height: h,
                        duration,
                        looping,
                    })
                }
            }
        }
        OverlayTarget::File(file_path) => open_local_file(&file_path, path, &opts, target_size),
    }
}

fn open_local_file(
    file_path: &Path,
    display_path: &Path,
    opts: &OverlayOptions,
    target_size: Option<(u32, u32)>,
) -> MediaResult<OpenedOverlay> {
    if is_sequence_path(file_path) {
        let seq = ImageSequence::open(file_path, opts.fps).map_err(|e| fail(display_path, e))?;
        let (w, h) = fit_raster_dims(seq.width, seq.height, opts.size, target_size);
        let looping = opts.looping.unwrap_or(seq.default_looping);
        let duration = (!looping).then_some(seq.duration);
        return Ok(OpenedOverlay {
            fps: seq.fps,
            kind: SourceKind::Sequence(seq),
            codec: "image-sequence",
            width: w,
            height: h,
            duration,
            looping,
        });
    }

    let ext = file_path
        .extension()
        .and_then(|e| e.to_str())
        .unwrap_or_default()
        .to_ascii_lowercase();

    if ext == "svg" || ext == "svgz" {
        let bytes = std::fs::read(file_path)
            .map_err(|e| fail(display_path, format!("could not read SVG: {e}")))?;
        let default_side = opts.size.unwrap_or(1080);
        let frame = render_svg_bytes(
            &bytes,
            file_path.parent(),
            target_size,
            default_side,
            opts.color.as_deref(),
        )
        .map_err(|e| fail(display_path, e))?;
        let (w, h) = (frame.width(), frame.height());
        return Ok(OpenedOverlay {
            kind: SourceKind::Svg { frame },
            codec: "svg",
            width: w,
            height: h,
            fps: FrameRate::new(Rational::from_int(25)),
            duration: None,
            looping: true,
        });
    }

    if ext == "apng" || (ext == "png" && is_apng_file(file_path)) {
        let bytes = std::fs::read(file_path)
            .map_err(|e| fail(display_path, format!("could not read APNG: {e}")))?;
        let anim = ApngAnimation::decode(&bytes).map_err(|e| fail(display_path, e))?;
        let (w, h) = fit_raster_dims(anim.width, anim.height, opts.size, target_size);
        let looping = opts.looping.unwrap_or(false);
        // For raw `.png` files without `overlay-file:`, keep finite duration so
        // `concat_host::media::classify` always classifies them as animated Video.
        let duration = (!looping).then_some(anim.duration);
        return Ok(OpenedOverlay {
            fps: anim.fps,
            kind: SourceKind::Apng(anim),
            codec: "apng",
            width: w,
            height: h,
            duration,
            looping,
        });
    }

    if is_lottie_file(file_path) {
        let bytes = std::fs::read(file_path)
            .map_err(|e| fail(display_path, format!("could not read Lottie: {e}")))?;
        let anim = LottieAnimation::from_slice(&bytes).map_err(|e| fail(display_path, e))?;
        let (w, h) = fit_vector_dims(anim.width, anim.height, opts.size, target_size);
        let looping = opts.looping.unwrap_or(false);
        let duration = (!looping).then_some(anim.duration);
        return Ok(OpenedOverlay {
            fps: anim.fps,
            kind: SourceKind::Lottie(anim),
            codec: "lottie",
            width: w,
            height: h,
            duration,
            looping,
        });
    }

    Err(fail(
        display_path,
        format!("unsupported overlay source {}", file_path.display()),
    ))
}

fn fit_vector_dims(
    src_w: u32,
    src_h: u32,
    size_opt: Option<u32>,
    target_size: Option<(u32, u32)>,
) -> (u32, u32) {
    if let Some((tw, th)) = target_size {
        return (tw.max(1), th.max(1));
    }
    if let Some(long_side) = size_opt {
        let max_dim = src_w.max(src_h).max(1) as f64;
        let scale = f64::from(long_side.max(1)) / max_dim;
        return (
            (f64::from(src_w) * scale).round().max(1.0) as u32,
            (f64::from(src_h) * scale).round().max(1.0) as u32,
        );
    }
    (src_w.max(1), src_h.max(1))
}

fn fit_raster_dims(
    src_w: u32,
    src_h: u32,
    size_opt: Option<u32>,
    target_size: Option<(u32, u32)>,
) -> (u32, u32) {
    fit_vector_dims(src_w, src_h, size_opt, target_size)
}

/// Frame-accurate, seekable overlay decoder implementing
/// [`concat_media::FrameSource`] and [`concat_media::SeekableSource`].
pub struct OverlayDecoder {
    path: PathBuf,
    opened: OpenedOverlay,
    /// Output dimensions (either `options.size` or natural overlay dimensions).
    width: u32,
    height: u32,
    /// Step rate (`options.frame_rate` during paced export, or overlay native fps).
    step_rate: FrameRate,
    /// Repeat last frame / wrap forever (`options.looping || opened.looping`).
    repeat_forever: bool,
    /// Origin timestamp for paced/unpaced iteration.
    origin: Rational,
    /// Next step index relative to `origin`.
    step: u64,
    /// Total frames emitted so far.
    produced: u64,
    /// Optional frame budget from `DecodeOptions::max_frames`.
    max_frames: Option<u64>,
    /// Presentation timestamp of the most recently returned frame.
    position: Option<Rational>,
    /// Single-frame cache for image sequence random/repeated reads.
    last_seq_frame: Option<(usize, Frame)>,
}

impl OverlayDecoder {
    fn open(path: &Path, options: &DecodeOptions) -> MediaResult<Self> {
        let opened = load_overlay(path, options.size)?;
        let (width, height) = options.size.unwrap_or((opened.width, opened.height));
        let width = width.max(1);
        let height = height.max(1);
        let step_rate = options.frame_rate.unwrap_or(opened.fps);
        let repeat_forever = options.looping || opened.looping;
        let origin = options.start.unwrap_or(Rational::ZERO).max(Rational::ZERO);

        Ok(Self {
            path: path.to_path_buf(),
            opened,
            width,
            height,
            step_rate,
            repeat_forever,
            origin,
            step: 0,
            produced: 0,
            max_frames: options.max_frames,
            position: None,
            last_seq_frame: None,
        })
    }
}

impl FrameSource for OverlayDecoder {
    fn width(&self) -> u32 {
        self.width
    }

    fn height(&self) -> u32 {
        self.height
    }

    fn position(&self) -> Option<Rational> {
        self.position
    }

    fn next_frame(&mut self) -> MediaResult<Option<Frame>> {
        if self.max_frames.is_some_and(|limit| self.produced >= limit) {
            return Ok(None);
        }

        let target_time =
            self.origin + self.step_rate.frame_duration() * Rational::from_int(self.step as i64);

        // Non-looping finite overlays stop once `target_time` passes their natural duration.
        if !self.repeat_forever
            && let Some(dur) = self.opened.duration
            && target_time >= dur
            && self.step > 0
        {
            return Ok(None);
        }

        let frame = match &self.opened.kind {
            SourceKind::Svg { frame } => frame.clone(),
            SourceKind::Apng(anim) => {
                anim.render_frame(target_time, self.width, self.height, self.opened.looping)
            }
            SourceKind::Lottie(anim) => anim
                .render_frame(target_time, self.width, self.height, self.opened.looping)
                .map_err(|e| fail(&self.path, e))?,
            SourceKind::Sequence(seq) => {
                let idx = seq.index_at(target_time, self.opened.looping);
                if let Some((cached_idx, cached)) = &self.last_seq_frame
                    && *cached_idx == idx
                {
                    cached.clone()
                } else {
                    let loaded = seq
                        .load_frame(idx, self.width, self.height)
                        .map_err(|e| fail(&self.path, e))?;
                    self.last_seq_frame = Some((idx, loaded.clone()));
                    loaded
                }
            }
        };

        self.position = Some(target_time);
        self.step += 1;
        self.produced += 1;
        Ok(Some(frame))
    }
}

impl SeekableSource for OverlayDecoder {
    fn seek(&mut self, to: Rational) -> MediaResult<()> {
        self.origin = to.max(Rational::ZERO);
        self.step = 0;
        self.position = None;
        Ok(())
    }
}

/// [`concat_media::MediaProvider`] implementation servicing Lottie, APNG,
/// image sequences, tinted SVGs, and `overlay:` catalogue URIs.
pub struct OverlayProvider;

impl OverlayProvider {
    /// Checks whether `path` should be handled by `agentcut-overlay`.
    pub fn handles_path(path: &Path) -> bool {
        let s = path.to_string_lossy();
        if s.starts_with(OVERLAY_CATALOGUE_PREFIX) || s.starts_with(OVERLAY_FILE_PREFIX) {
            return true;
        }
        if is_sequence_path(path) {
            return true;
        }
        if is_apng_file(path) {
            return true;
        }
        if is_lottie_file(path) {
            return true;
        }
        false
    }
}

impl MediaProvider for OverlayProvider {
    fn id(&self) -> &'static str {
        "agentcut-overlay"
    }

    fn handles(&self, path: &Path) -> bool {
        Self::handles_path(path)
    }

    fn probe(&self, path: &Path) -> MediaResult<MediaInfo> {
        // Fast path for SVG probe (avoid full rasterization when only probing metadata).
        let raw_str = path.to_string_lossy();
        if let Ok(Some((OverlayTarget::Catalogue(id), opts))) = parse_overlay_uri(&raw_str)
            && let Ok((_info, asset)) = resolve_catalogue_asset(&id)
            && let ResolvedAsset::IconifySvg { width, height, .. } = asset
        {
            let long_side = opts.size.unwrap_or(DEFAULT_ICON_SIZE);
            let (w, h) = fit_vector_dims(width, height, Some(long_side), None);
            return Ok(MediaInfo {
                path: path.to_path_buf(),
                duration: None,
                video: Some(VideoStream {
                    index: 0,
                    codec: "svg".to_owned(),
                    width: w,
                    height: h,
                    frame_rate: FrameRate::new(Rational::from_int(25)),
                    cadence: FrameRate::new(Rational::from_int(25)),
                    color_range: Some(ColorRange::Full),
                    signal: Signal::Sdr,
                    keyframes: Arc::from([]),
                }),
                audio: None,
                audio_streams: Vec::new(),
            });
        }
        if let Ok(Some((OverlayTarget::File(file_path), opts))) = parse_overlay_uri(&raw_str)
            && file_path
                .extension()
                .and_then(|e| e.to_str())
                .is_some_and(|e| e.eq_ignore_ascii_case("svg") || e.eq_ignore_ascii_case("svgz"))
        {
            let bytes = std::fs::read(&file_path)
                .map_err(|e| fail(path, format!("could not read SVG: {e}")))?;
            let (w, h) = probe_svg_bytes(&bytes, file_path.parent(), opts.size.unwrap_or(1080))
                .map_err(|e| fail(path, e))?;
            return Ok(MediaInfo {
                path: path.to_path_buf(),
                duration: None,
                video: Some(VideoStream {
                    index: 0,
                    codec: "svg".to_owned(),
                    width: w,
                    height: h,
                    frame_rate: FrameRate::new(Rational::from_int(25)),
                    cadence: FrameRate::new(Rational::from_int(25)),
                    color_range: Some(ColorRange::Full),
                    signal: Signal::Sdr,
                    keyframes: Arc::from([]),
                }),
                audio: None,
                audio_streams: Vec::new(),
            });
        }

        let opened = load_overlay(path, None)?;
        Ok(MediaInfo {
            path: path.to_path_buf(),
            duration: opened.duration,
            video: Some(VideoStream {
                index: 0,
                codec: opened.codec.to_owned(),
                width: opened.width,
                height: opened.height,
                frame_rate: opened.fps,
                cadence: opened.fps,
                color_range: Some(ColorRange::Full),
                signal: Signal::Sdr,
                keyframes: Arc::from([]),
            }),
            audio: None,
            audio_streams: Vec::new(),
        })
    }

    fn open(&self, path: &Path, options: &DecodeOptions) -> MediaResult<ProvidedDecoder> {
        let decoder = OverlayDecoder::open(path, options)?;
        let codec = decoder.opened.codec.to_owned();
        Ok(ProvidedDecoder {
            codec,
            source: Box::new(decoder),
        })
    }
}

/// Registers [`OverlayProvider`] with `concat-media` so `probe()`, `Decoder`,
/// and `ReaderPool` support Lottie, APNG, image sequences, and tinted SVGs.
pub fn register() {
    concat_media::register_provider(Arc::new(OverlayProvider));
}
