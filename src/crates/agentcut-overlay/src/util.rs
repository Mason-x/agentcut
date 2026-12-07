// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 agentcut contributors

//! Shared pixel, colour, and frame-rate helpers for overlay rendering.

use concat_core::time::FrameRate;

/// Converts premultiplied RGBA8 pixels in place to straight (unpremultiplied)
/// RGBA8, matching `concat-render`'s straight-alpha input convention.
pub fn unpremultiply_rgba8(pixels: &mut [u8]) {
    for px in pixels.chunks_exact_mut(4) {
        let a = u16::from(px[3]);
        if a == 0 {
            px[0] = 0;
            px[1] = 0;
            px[2] = 0;
        } else if a < 255 {
            let half = a / 2;
            px[0] = ((u16::from(px[0]) * 255 + half) / a).min(255) as u8;
            px[1] = ((u16::from(px[1]) * 255 + half) / a).min(255) as u8;
            px[2] = ((u16::from(px[2]) * 255 + half) / a).min(255) as u8;
        }
    }
}

/// Premultiplies straight RGBA8 into a fresh buffer (used before bilinear
/// resizing so transparent borders never bleed dark fringes into RGB).
fn premultiply_rgba8(src: &[u8]) -> Vec<u8> {
    let mut out = vec![0u8; src.len()];
    for (dst, px) in out.chunks_exact_mut(4).zip(src.chunks_exact(4)) {
        let a = u16::from(px[3]);
        dst[0] = ((u16::from(px[0]) * a + 127) / 255) as u8;
        dst[1] = ((u16::from(px[1]) * a + 127) / 255) as u8;
        dst[2] = ((u16::from(px[2]) * a + 127) / 255) as u8;
        dst[3] = px[3];
    }
    out
}

/// Resizes straight RGBA8 pixels from `(src_w, src_h)` to `(dst_w, dst_h)` in
/// premultiplied space so semi-transparent edges stay halo-free.
pub fn resize_straight_rgba8(
    src: &[u8],
    src_w: u32,
    src_h: u32,
    dst_w: u32,
    dst_h: u32,
) -> Vec<u8> {
    if src_w == dst_w && src_h == dst_h {
        return src.to_vec();
    }
    let premul = premultiply_rgba8(src);
    let Some(img) = image::RgbaImage::from_raw(src_w, src_h, premul) else {
        return vec![0u8; (dst_w * dst_h * 4) as usize];
    };
    let mut resized =
        image::imageops::resize(&img, dst_w, dst_h, image::imageops::FilterType::Triangle)
            .into_raw();
    unpremultiply_rgba8(&mut resized);
    resized
}

/// Parses `#rrggbb` or `#rrggbbaa` hex colour strings.
pub fn parse_hex_color(input: &str) -> Option<[u8; 4]> {
    let hex = input.trim().strip_prefix('#')?;
    match hex.len() {
        6 => {
            let r = u8::from_str_radix(&hex[0..2], 16).ok()?;
            let g = u8::from_str_radix(&hex[2..4], 16).ok()?;
            let b = u8::from_str_radix(&hex[4..6], 16).ok()?;
            Some([r, g, b, 255])
        }
        8 => {
            let r = u8::from_str_radix(&hex[0..2], 16).ok()?;
            let g = u8::from_str_radix(&hex[2..4], 16).ok()?;
            let b = u8::from_str_radix(&hex[4..6], 16).ok()?;
            let a = u8::from_str_radix(&hex[6..8], 16).ok()?;
            Some([r, g, b, a])
        }
        _ => None,
    }
}

/// Converts a floating-point frames-per-second value into an exact
/// [`FrameRate`], recognizing standard NTSC/broadcast rates.
pub fn fps_to_frame_rate(fps: f64) -> FrameRate {
    if !fps.is_finite() || fps <= 0.0 {
        return FrameRate::THIRTY;
    }
    for (target, num, den) in [
        (24000.0 / 1001.0, 24000, 1001),
        (30000.0 / 1001.0, 30000, 1001),
        (60000.0 / 1001.0, 60000, 1001),
    ] {
        if (fps - target).abs() < 0.01 {
            return FrameRate::checked(num, den).unwrap_or(FrameRate::THIRTY);
        }
    }
    let rounded = fps.round();
    if (fps - rounded).abs() < 1e-3 && (1.0..=240.0).contains(&rounded) {
        return FrameRate::checked(rounded as i64, 1).unwrap_or(FrameRate::THIRTY);
    }
    let scaled = (fps.clamp(0.1, 240.0) * 1000.0).round() as i64;
    FrameRate::checked(scaled.max(1), 1000).unwrap_or(FrameRate::THIRTY)
}
