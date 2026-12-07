// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 agentcut contributors

//! Self-contained RGBA canvas drawing, crisp 5×7 ASCII bitmap labels, and PNG
//! encoding for contact sheets and cut filmstrips.

use std::path::Path;

use base64::Engine as _;

use crate::types::InspectError;

/// An in-memory RGBA8 canvas (`width * height * 4` bytes, row-major).
pub struct Canvas {
    /// Width in pixels.
    pub width: u32,
    /// Height in pixels.
    pub height: u32,
    /// RGBA pixels.
    pub pixels: Vec<u8>,
}

impl Canvas {
    /// Creates a new canvas filled with `bg` (`[r, g, b, a]`).
    pub fn filled(width: u32, height: u32, bg: [u8; 4]) -> Self {
        let count = width as usize * height as usize;
        let mut pixels = Vec::with_capacity(count * 4);
        for _ in 0..count {
            pixels.extend_from_slice(&bg);
        }
        Self {
            width,
            height,
            pixels,
        }
    }

    /// Blits an opaque or alpha RGBA buffer of size `src_w × src_h` at
    /// `(dst_x, dst_y)`, clipping cleanly to the canvas bounds.
    pub fn blit(&mut self, dst_x: u32, dst_y: u32, src_w: u32, src_h: u32, src: &[u8]) {
        let max_w = src_w.min(self.width.saturating_sub(dst_x)) as usize;
        let max_h = src_h.min(self.height.saturating_sub(dst_y)) as usize;
        let src_stride = src_w as usize * 4;
        let dst_stride = self.width as usize * 4;
        for row in 0..max_h {
            let s_off = row * src_stride;
            let d_off = (dst_y as usize + row) * dst_stride + dst_x as usize * 4;
            if s_off + max_w * 4 <= src.len() && d_off + max_w * 4 <= self.pixels.len() {
                self.pixels[d_off..d_off + max_w * 4]
                    .copy_from_slice(&src[s_off..s_off + max_w * 4]);
            }
        }
    }

    /// Alpha-blends a filled rectangle `[x, x + w) × [y, y + h)` in `color`.
    pub fn fill_rect(&mut self, x: u32, y: u32, w: u32, h: u32, color: [u8; 4]) {
        let x1 = x.saturating_add(w).min(self.width);
        let y1 = y.saturating_add(h).min(self.height);
        let a = u32::from(color[3]);
        if a == 0 {
            return;
        }
        let inv = 255 - a;
        let stride = self.width as usize * 4;
        for py in y.min(self.height)..y1 {
            let row = py as usize * stride;
            for px in x.min(self.width)..x1 {
                let off = row + px as usize * 4;
                if a == 255 {
                    self.pixels[off..off + 4].copy_from_slice(&color);
                } else {
                    for (c, &src_c) in color.iter().enumerate().take(3) {
                        let blended =
                            (u32::from(src_c) * a + u32::from(self.pixels[off + c]) * inv + 127)
                                / 255;
                        self.pixels[off + c] = blended as u8;
                    }
                    self.pixels[off + 3] = 255;
                }
            }
        }
    }

    /// Draws an ASCII string with our built-in 5×7 bitmap font at `(x, y)`
    /// with integer pixel `scale` (`1` = 5×7 px per glyph, `2` = 10×14 px).
    pub fn draw_text(&mut self, x: u32, y: u32, text: &str, color: [u8; 4], scale: u32) {
        let scale = scale.max(1);
        let advance = 6 * scale;
        let mut cursor = x;
        for ch in text.chars() {
            if cursor >= self.width {
                break;
            }
            let glyph = glyph_5x7(ch);
            for (row, &bits) in glyph.iter().enumerate() {
                for col in 0..5u32 {
                    if (bits >> (4 - col)) & 1 != 0 {
                        self.fill_rect(
                            cursor + col * scale,
                            y + row as u32 * scale,
                            scale,
                            scale,
                            color,
                        );
                    }
                }
            }
            cursor = cursor.saturating_add(advance);
        }
    }

    /// Draws a compact dark translucent pill badge with crisp text inside it.
    pub fn draw_pill(&mut self, x: u32, y: u32, text: &str, bg: [u8; 4], fg: [u8; 4], scale: u32) {
        let scale = scale.max(1);
        let pad_x = 4 * scale;
        let pad_y = 2 * scale;
        let text_w = (text.chars().count() as u32).saturating_mul(6 * scale);
        let text_h = 7 * scale;
        self.fill_rect(x, y, text_w + pad_x * 2, text_h + pad_y * 2, bg);
        self.draw_text(x + pad_x, y + pad_y, text, fg, scale);
    }

    /// Encodes the canvas to PNG bytes.
    pub fn encode_png(&self) -> Result<Vec<u8>, InspectError> {
        let mut out = Vec::new();
        let mut encoder = png::Encoder::new(&mut out, self.width, self.height);
        encoder.set_color(png::ColorType::Rgba);
        encoder.set_depth(png::BitDepth::Eight);
        let mut writer = encoder
            .write_header()
            .map_err(|e| InspectError::Failed(format!("could not write PNG header: {e}")))?;
        writer
            .write_image_data(&self.pixels)
            .map_err(|e| InspectError::Failed(format!("could not write PNG pixels: {e}")))?;
        writer
            .finish()
            .map_err(|e| InspectError::Failed(format!("could not finish PNG: {e}")))?;
        Ok(out)
    }

    /// Encodes the canvas as standard base64 PNG text.
    pub fn encode_png_base64(&self) -> Result<String, InspectError> {
        let bytes = self.encode_png()?;
        Ok(base64::engine::general_purpose::STANDARD.encode(bytes))
    }

    /// Writes the canvas as a PNG file, creating missing parent directories.
    pub fn write_png(&self, path: &Path) -> Result<(), InspectError> {
        let bytes = self.encode_png()?;
        if let Some(parent) = path.parent()
            && !parent.as_os_str().is_empty()
        {
            std::fs::create_dir_all(parent).map_err(|e| {
                InspectError::Failed(format!("could not create {}: {e}", parent.display()))
            })?;
        }
        std::fs::write(path, bytes)
            .map_err(|e| InspectError::Failed(format!("could not write {}: {e}", path.display())))
    }
}

/// Formats seconds as `MM:SS.mmm` (or `HH:MM:SS.mmm` for >= 1 hour).
pub fn format_timecode(seconds: f64) -> String {
    let clamped = seconds.max(0.0);
    let total_ms = (clamped * 1000.0).round() as u64;
    let ms = total_ms % 1000;
    let total_s = total_ms / 1000;
    let s = total_s % 60;
    let total_m = total_s / 60;
    let m = total_m % 60;
    let h = total_m / 60;
    if h > 0 {
        format!("{h:02}:{m:02}:{s:02}.{ms:03}")
    } else {
        format!("{m:02}:{s:02}.{ms:03}")
    }
}

/// Built-in 5×7 uppercase/lowercase/digit/symbol bitmap glyphs. Lowercase
/// letters map to crisp uppercase glyphs so small 1× labels stay legible.
fn glyph_5x7(ch: char) -> [u8; 7] {
    match ch.to_ascii_uppercase() {
        '0' => [0x0E, 0x11, 0x13, 0x15, 0x19, 0x11, 0x0E],
        '1' => [0x04, 0x0C, 0x04, 0x04, 0x04, 0x04, 0x0E],
        '2' => [0x0E, 0x11, 0x01, 0x06, 0x08, 0x10, 0x1F],
        '3' => [0x1F, 0x02, 0x04, 0x02, 0x01, 0x11, 0x0E],
        '4' => [0x02, 0x06, 0x0A, 0x12, 0x1F, 0x02, 0x02],
        '5' => [0x1F, 0x10, 0x1E, 0x01, 0x01, 0x11, 0x0E],
        '6' => [0x06, 0x08, 0x10, 0x1E, 0x11, 0x11, 0x0E],
        '7' => [0x1F, 0x01, 0x02, 0x04, 0x08, 0x08, 0x08],
        '8' => [0x0E, 0x11, 0x11, 0x0E, 0x11, 0x11, 0x0E],
        '9' => [0x0E, 0x11, 0x11, 0x0F, 0x01, 0x02, 0x0C],
        'A' => [0x0E, 0x11, 0x11, 0x1F, 0x11, 0x11, 0x11],
        'B' => [0x1E, 0x11, 0x11, 0x1E, 0x11, 0x11, 0x1E],
        'C' => [0x0E, 0x11, 0x10, 0x10, 0x10, 0x11, 0x0E],
        'D' => [0x1C, 0x12, 0x11, 0x11, 0x11, 0x12, 0x1C],
        'E' => [0x1F, 0x10, 0x10, 0x1E, 0x10, 0x10, 0x1F],
        'F' => [0x1F, 0x10, 0x10, 0x1E, 0x10, 0x10, 0x10],
        'G' => [0x0E, 0x11, 0x10, 0x17, 0x11, 0x11, 0x0F],
        'H' => [0x11, 0x11, 0x11, 0x1F, 0x11, 0x11, 0x11],
        'I' => [0x0E, 0x04, 0x04, 0x04, 0x04, 0x04, 0x0E],
        'J' => [0x07, 0x02, 0x02, 0x02, 0x02, 0x12, 0x0C],
        'K' => [0x11, 0x12, 0x14, 0x18, 0x14, 0x12, 0x11],
        'L' => [0x10, 0x10, 0x10, 0x10, 0x10, 0x10, 0x1F],
        'M' => [0x11, 0x1B, 0x15, 0x15, 0x11, 0x11, 0x11],
        'N' => [0x11, 0x19, 0x15, 0x13, 0x11, 0x11, 0x11],
        'O' => [0x0E, 0x11, 0x11, 0x11, 0x11, 0x11, 0x0E],
        'P' => [0x1E, 0x11, 0x11, 0x1E, 0x10, 0x10, 0x10],
        'Q' => [0x0E, 0x11, 0x11, 0x11, 0x15, 0x12, 0x0D],
        'R' => [0x1E, 0x11, 0x11, 0x1E, 0x14, 0x12, 0x11],
        'S' => [0x0F, 0x10, 0x10, 0x0E, 0x01, 0x01, 0x1E],
        'T' => [0x1F, 0x04, 0x04, 0x04, 0x04, 0x04, 0x04],
        'U' => [0x11, 0x11, 0x11, 0x11, 0x11, 0x11, 0x0E],
        'V' => [0x11, 0x11, 0x11, 0x11, 0x11, 0x0A, 0x04],
        'W' => [0x11, 0x11, 0x11, 0x15, 0x15, 0x1B, 0x11],
        'X' => [0x11, 0x11, 0x0A, 0x04, 0x0A, 0x11, 0x11],
        'Y' => [0x11, 0x11, 0x0A, 0x04, 0x04, 0x04, 0x04],
        'Z' => [0x1F, 0x01, 0x02, 0x04, 0x08, 0x10, 0x1F],
        ':' => [0x00, 0x04, 0x04, 0x00, 0x04, 0x04, 0x00],
        '.' => [0x00, 0x00, 0x00, 0x00, 0x00, 0x0C, 0x0C],
        ',' => [0x00, 0x00, 0x00, 0x00, 0x04, 0x04, 0x08],
        '-' => [0x00, 0x00, 0x00, 0x1F, 0x00, 0x00, 0x00],
        '+' => [0x00, 0x04, 0x04, 0x1F, 0x04, 0x04, 0x00],
        '_' => [0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x1F],
        '/' => [0x01, 0x02, 0x02, 0x04, 0x08, 0x08, 0x10],
        '(' => [0x02, 0x04, 0x08, 0x08, 0x08, 0x04, 0x02],
        ')' => [0x08, 0x04, 0x02, 0x02, 0x02, 0x04, 0x08],
        '[' => [0x0E, 0x08, 0x08, 0x08, 0x08, 0x08, 0x0E],
        ']' => [0x0E, 0x02, 0x02, 0x02, 0x02, 0x02, 0x0E],
        '#' => [0x0A, 0x0A, 0x1F, 0x0A, 0x1F, 0x0A, 0x0A],
        '>' => [0x10, 0x08, 0x04, 0x02, 0x04, 0x08, 0x10],
        '<' => [0x02, 0x04, 0x08, 0x10, 0x08, 0x04, 0x02],
        '|' => [0x04, 0x04, 0x04, 0x04, 0x04, 0x04, 0x04],
        '=' => [0x00, 0x00, 0x1F, 0x00, 0x1F, 0x00, 0x00],
        ' ' => [0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00],
        _ => [0x0E, 0x11, 0x01, 0x06, 0x04, 0x00, 0x04], // '?'
    }
}
