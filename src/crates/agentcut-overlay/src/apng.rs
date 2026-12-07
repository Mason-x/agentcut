// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 agentcut contributors

//! Pure-Rust frame-accurate APNG decoder with full `DisposeOp` / `BlendOp`
//! canvas compositing and O(log N) random-access timestamp lookup.
//!
//! Recognises both `.apng` and animated `.png` files (such as Microsoft Fluent
//! UI Animated Emoji) by scanning PNG chunks up to the first `IDAT` for an
//! `acTL` chunk with `num_frames > 1`.

use std::fs::File;
use std::io::{Cursor, Read};
use std::path::Path;
use std::sync::Arc;

use concat_core::frame::Frame;
use concat_core::time::{FrameRate, Rational};
use png::{BlendOp, ColorType, DisposeOp, Transformations};

use crate::util::{fps_to_frame_rate, resize_straight_rgba8};

const PNG_SIG: [u8; 8] = [0x89, b'P', b'N', b'G', 0x0d, 0x0a, 0x1a, 0x0a];

/// Fast header sniff returning `true` when `bytes` is a valid PNG containing an
/// `acTL` animation control chunk with `num_frames > 1`.
pub fn is_apng_bytes(bytes: &[u8]) -> bool {
    if bytes.len() < 33 || bytes[..8] != PNG_SIG {
        return false;
    }
    let mut pos = 8usize;
    while pos + 8 <= bytes.len() {
        let len = u32::from_be_bytes([bytes[pos], bytes[pos + 1], bytes[pos + 2], bytes[pos + 3]])
            as usize;
        let ctype = &bytes[pos + 4..pos + 8];
        if ctype == b"acTL" && len >= 8 && pos + 8 + 4 <= bytes.len() {
            let num_frames = u32::from_be_bytes([
                bytes[pos + 8],
                bytes[pos + 9],
                bytes[pos + 10],
                bytes[pos + 11],
            ]);
            return num_frames > 1;
        }
        if ctype == b"IDAT" || ctype == b"IEND" {
            return false;
        }
        pos = match pos.checked_add(12).and_then(|p| p.checked_add(len)) {
            Some(next) => next,
            None => return false,
        };
    }
    false
}

/// Fast on-disk sniff returning `true` when `path` is a PNG file containing an
/// `acTL` chunk with `num_frames > 1`. Non-animated PNGs return `false` after
/// reading only the first few chunk headers.
pub fn is_apng_file(path: &Path) -> bool {
    let ext_ok = path
        .extension()
        .and_then(|e| e.to_str())
        .is_some_and(|e| e.eq_ignore_ascii_case("apng") || e.eq_ignore_ascii_case("png"));
    if !ext_ok {
        return false;
    }
    let Ok(mut file) = File::open(path) else {
        return false;
    };
    let mut sig = [0u8; 8];
    if file.read_exact(&mut sig).is_err() || sig != PNG_SIG {
        return false;
    }
    let mut hdr = [0u8; 8];
    for _ in 0..64 {
        if file.read_exact(&mut hdr).is_err() {
            return false;
        }
        let len = u32::from_be_bytes([hdr[0], hdr[1], hdr[2], hdr[3]]) as u64;
        let ctype = &hdr[4..8];
        if ctype == b"acTL" && len >= 8 {
            let mut body = [0u8; 8];
            if file.read_exact(&mut body).is_ok() {
                let num_frames = u32::from_be_bytes([body[0], body[1], body[2], body[3]]);
                return num_frames > 1;
            }
            return false;
        }
        if ctype == b"IDAT" || ctype == b"IEND" {
            return false;
        }
        let skip = len.saturating_add(4);
        if std::io::copy(&mut file.by_ref().take(skip), &mut std::io::sink()).is_err() {
            return false;
        }
    }
    false
}

/// One composited full-canvas APNG frame with its exact presentation span.
#[derive(Clone, Debug)]
pub struct ApngFrame {
    /// Straight RGBA8 pixels (`width * height * 4`).
    pub rgba: Arc<Vec<u8>>,
    /// Inclusive presentation start time in seconds.
    pub start: Rational,
    /// Exclusive presentation end time in seconds.
    pub end: Rational,
}

/// Decoded APNG animation holding every composited frame and its exact timeline.
#[derive(Clone, Debug)]
pub struct ApngAnimation {
    /// Canvas width in pixels.
    pub width: u32,
    /// Canvas height in pixels.
    pub height: u32,
    /// Number of plays declared in `acTL` (`0` means infinite looping).
    pub num_plays: u32,
    /// Composited animation frames in presentation order.
    pub frames: Vec<ApngFrame>,
    /// Total duration of one full pass.
    pub duration: Rational,
    /// Representative frame rate.
    pub fps: FrameRate,
}

impl ApngAnimation {
    /// Decodes an APNG from raw file bytes into full-canvas straight RGBA8 frames.
    pub fn decode(bytes: &[u8]) -> Result<Self, String> {
        let mut decoder = png::Decoder::new(Cursor::new(bytes));
        decoder.set_transformations(Transformations::EXPAND | Transformations::STRIP_16);
        let mut reader = decoder
            .read_info()
            .map_err(|e| format!("could not read APNG header: {e}"))?;

        let width = reader.info().width;
        let height = reader.info().height;
        if width == 0 || height == 0 {
            return Err("APNG has zero dimensions".to_owned());
        }
        let actl = reader
            .info()
            .animation_control()
            .copied()
            .ok_or_else(|| "PNG does not contain an APNG acTL animation chunk".to_owned())?;
        if actl.num_frames == 0 {
            return Err("APNG declares zero frames".to_owned());
        }

        let buf_len = reader
            .output_buffer_size()
            .ok_or_else(|| "APNG output buffer size overflow".to_owned())?;
        let mut scratch = vec![0u8; buf_len.max((width as usize) * (height as usize) * 4)];

        // Per APNG spec: if no fcTL precedes IDAT, IDAT is a non-animated
        // default fallback image that must be skipped before animation frames.
        if reader.info().frame_control().is_none() {
            reader
                .next_frame(&mut scratch)
                .map_err(|e| format!("could not skip APNG default image: {e}"))?;
        }

        let canvas_bytes = (width as usize) * (height as usize) * 4;
        let mut canvas = vec![0u8; canvas_bytes];
        let mut frames = Vec::with_capacity(actl.num_frames as usize);
        let mut clock = Rational::ZERO;

        for idx in 0..actl.num_frames {
            let out_info = reader
                .next_frame(&mut scratch)
                .map_err(|e| format!("could not decode APNG frame {idx}: {e}"))?;
            let fc = reader.info().frame_control().copied();

            let (fx, fy, fw, fh, delay_num, delay_den, dispose_op, blend_op) = match fc {
                Some(fc) => (
                    fc.x_offset,
                    fc.y_offset,
                    fc.width,
                    fc.height,
                    fc.delay_num,
                    if fc.delay_den == 0 { 100 } else { fc.delay_den },
                    fc.dispose_op,
                    fc.blend_op,
                ),
                None => (
                    0,
                    0,
                    out_info.width,
                    out_info.height,
                    1,
                    30,
                    DisposeOp::None,
                    BlendOp::Source,
                ),
            };

            let prev_canvas = (dispose_op == DisposeOp::Previous).then(|| canvas.clone());

            let src_rgba = to_straight_rgba8(
                &scratch[..out_info.buffer_size()],
                out_info.width,
                out_info.height,
                out_info.color_type,
            );
            composite_subframe(
                &mut canvas,
                width,
                height,
                &src_rgba,
                fx,
                fy,
                fw.min(out_info.width),
                fh.min(out_info.height),
                blend_op,
            );

            let delay = if delay_num == 0 {
                // APNG spec: delay_num == 0 means shortest displayable delay (use 10 ms).
                Rational::new(1, 100)
            } else {
                Rational::new(i64::from(delay_num), i64::from(delay_den))
            };
            let start = clock;
            let end = start + delay;
            clock = end;

            frames.push(ApngFrame {
                rgba: Arc::new(canvas.clone()),
                start,
                end,
            });

            match dispose_op {
                DisposeOp::None => {}
                DisposeOp::Background => clear_rect(&mut canvas, width, height, fx, fy, fw, fh),
                DisposeOp::Previous => {
                    if let Some(prev) = prev_canvas {
                        canvas = prev;
                    }
                }
            }
        }

        let duration = if clock > Rational::ZERO {
            clock
        } else {
            Rational::new(frames.len() as i64, 30)
        };
        let min_delay = frames
            .iter()
            .map(|f| (f.end - f.start).as_f64())
            .filter(|d| *d > 1e-6)
            .fold(f64::INFINITY, f64::min);
        let max_delay = frames
            .iter()
            .map(|f| (f.end - f.start).as_f64())
            .filter(|d| *d > 1e-6)
            .fold(0.0_f64, f64::max);
        let eff_fps = if min_delay.is_finite() && (max_delay - min_delay).abs() > 1e-4 {
            // Variable-delay APNG: report cadence fast enough for the shortest
            // frame delay (capped at 120 fps) so `ReaderPool` never drops a
            // short frame.
            (1.0 / min_delay).clamp(1.0, 120.0)
        } else {
            (frames.len() as f64) / duration.as_f64().max(1e-6)
        };
        let fps = fps_to_frame_rate(eff_fps);

        Ok(Self {
            width,
            height,
            num_plays: actl.num_plays,
            frames,
            duration,
            fps,
        })
    }

    /// Returns the exact frame shown at `time`, wrapping modulo `duration` when
    /// `looping` is enabled or clamping to the last frame otherwise.
    pub fn frame_at(&self, time: Rational, looping: bool) -> &ApngFrame {
        debug_assert!(!self.frames.is_empty());
        let dur_s = self.duration.as_f64();
        let t_s = if looping && dur_s > 0.0 {
            time.as_f64().rem_euclid(dur_s)
        } else {
            time.as_f64().clamp(0.0, (dur_s - 1e-9).max(0.0))
        };
        let idx = self
            .frames
            .partition_point(|f| f.end.as_f64() <= t_s + 1e-9)
            .min(self.frames.len() - 1);
        &self.frames[idx]
    }

    /// Renders the frame at `time` resized cleanly to `(target_w, target_h)`.
    pub fn render_frame(
        &self,
        time: Rational,
        target_w: u32,
        target_h: u32,
        looping: bool,
    ) -> Frame {
        let f = self.frame_at(time, looping);
        let pixels = resize_straight_rgba8(&f.rgba, self.width, self.height, target_w, target_h);
        Frame::from_rgba(target_w, target_h, pixels)
            .expect("resized APNG buffer matches target dimensions")
    }
}

fn to_straight_rgba8(raw: &[u8], width: u32, height: u32, color_type: ColorType) -> Vec<u8> {
    let count = (width as usize) * (height as usize);
    let mut out = vec![0u8; count * 4];
    match color_type {
        ColorType::Rgba => {
            let n = raw.len().min(out.len());
            out[..n].copy_from_slice(&raw[..n]);
        }
        ColorType::Rgb => {
            for (dst, src) in out.chunks_exact_mut(4).zip(raw.chunks_exact(3)) {
                dst[0] = src[0];
                dst[1] = src[1];
                dst[2] = src[2];
                dst[3] = 255;
            }
        }
        ColorType::GrayscaleAlpha => {
            for (dst, src) in out.chunks_exact_mut(4).zip(raw.chunks_exact(2)) {
                dst[0] = src[0];
                dst[1] = src[0];
                dst[2] = src[0];
                dst[3] = src[1];
            }
        }
        ColorType::Grayscale => {
            for (dst, &g) in out.chunks_exact_mut(4).zip(raw.iter()) {
                dst[0] = g;
                dst[1] = g;
                dst[2] = g;
                dst[3] = 255;
            }
        }
        ColorType::Indexed => {
            // `Transformations::EXPAND` already expands indexed palettes to RGB/RGBA.
            let n = raw.len().min(out.len());
            out[..n].copy_from_slice(&raw[..n]);
        }
    }
    out
}

fn composite_subframe(
    canvas: &mut [u8],
    canvas_w: u32,
    canvas_h: u32,
    sub: &[u8],
    fx: u32,
    fy: u32,
    fw: u32,
    fh: u32,
    blend_op: BlendOp,
) {
    for y in 0..fh {
        let dy = fy + y;
        if dy >= canvas_h {
            break;
        }
        for x in 0..fw {
            let dx = fx + x;
            if dx >= canvas_w {
                break;
            }
            let si = ((y as usize) * (fw as usize) + (x as usize)) * 4;
            let di = ((dy as usize) * (canvas_w as usize) + (dx as usize)) * 4;
            let sr = sub[si];
            let sg = sub[si + 1];
            let sb = sub[si + 2];
            let sa = sub[si + 3];

            match blend_op {
                BlendOp::Source => {
                    canvas[di] = sr;
                    canvas[di + 1] = sg;
                    canvas[di + 2] = sb;
                    canvas[di + 3] = sa;
                }
                BlendOp::Over => {
                    if sa == 255 {
                        canvas[di] = sr;
                        canvas[di + 1] = sg;
                        canvas[di + 2] = sb;
                        canvas[di + 3] = 255;
                    } else if sa > 0 {
                        let dr = u32::from(canvas[di]);
                        let dg = u32::from(canvas[di + 1]);
                        let db = u32::from(canvas[di + 2]);
                        let da = u32::from(canvas[di + 3]);
                        let sa32 = u32::from(sa);
                        let inv_sa = 255 - sa32;
                        let out_a = sa32 * 255 + da * inv_sa;
                        if out_a == 0 {
                            canvas[di..di + 4].fill(0);
                        } else {
                            let r =
                                (u32::from(sr) * sa32 * 255 + dr * da * inv_sa + out_a / 2) / out_a;
                            let g =
                                (u32::from(sg) * sa32 * 255 + dg * da * inv_sa + out_a / 2) / out_a;
                            let b =
                                (u32::from(sb) * sa32 * 255 + db * da * inv_sa + out_a / 2) / out_a;
                            let a = (out_a + 127) / 255;
                            canvas[di] = r.min(255) as u8;
                            canvas[di + 1] = g.min(255) as u8;
                            canvas[di + 2] = b.min(255) as u8;
                            canvas[di + 3] = a.min(255) as u8;
                        }
                    }
                }
            }
        }
    }
}

fn clear_rect(canvas: &mut [u8], canvas_w: u32, canvas_h: u32, fx: u32, fy: u32, fw: u32, fh: u32) {
    for y in 0..fh {
        let dy = fy + y;
        if dy >= canvas_h {
            break;
        }
        let x_end = (fx + fw).min(canvas_w);
        if fx >= x_end {
            continue;
        }
        let row_start = ((dy as usize) * (canvas_w as usize) + (fx as usize)) * 4;
        let row_end = ((dy as usize) * (canvas_w as usize) + (x_end as usize)) * 4;
        canvas[row_start..row_end].fill(0);
    }
}
