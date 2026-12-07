// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 agentcut contributors

//! SVG icon and vector overlay rasterization via `resvg`, with `currentColor`
//! tinting and alpha-correct straight RGBA8 output.

use std::path::Path;

use concat_core::frame::Frame;

use crate::util::{parse_hex_color, unpremultiply_rgba8};

/// Default long-side pixel resolution for built-in Iconify SVG icons when no
/// explicit `size` is requested (sharp up to 1080p callouts and badges).
pub const DEFAULT_ICON_SIZE: u32 = 512;

/// Wraps an Iconify icon body snippet (`<path .../>` etc.) into a standalone
/// SVG document with `viewBox` and optional colour tint.
///
/// When `color` is `None`, `currentColor` defaults to `#ffffff` so monochrome
/// icons remain visible over dark video canvases unless tinted otherwise.
pub fn build_iconify_svg(width: u32, height: u32, body: &str, color: Option<&str>) -> String {
    let raw_svg = format!(
        r#"<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {width} {height}" width="{width}" height="{height}">{body}</svg>"#
    );
    let tint = color.unwrap_or("#ffffff");
    apply_svg_color(&raw_svg, tint).unwrap_or(raw_svg)
}

/// Replaces `currentColor` occurrences (case-insensitive) in an SVG document
/// with the requested `#rrggbb` / `#rrggbbaa` colour.
pub fn apply_svg_color(svg_text: &str, color_hex: &str) -> Result<String, String> {
    let [r, g, b, a] =
        parse_hex_color(color_hex).ok_or_else(|| format!("invalid SVG colour `{color_hex}`"))?;
    let rgb = format!("#{r:02x}{g:02x}{b:02x}");
    let mut out = replace_ascii_case_insensitive(svg_text, "currentcolor", &rgb);
    if a < 255 {
        let opacity = f64::from(a) / 255.0;
        // Wrap inner children in a translucent group to apply alpha cleanly.
        if let Some(open_end) = out
            .find("<svg")
            .and_then(|s| out[s..].find('>').map(|o| s + o))
            && let Some(close_start) = out.rfind("</svg>")
            && open_end < close_start
        {
            let before = &out[..=open_end];
            let inner = &out[open_end + 1..close_start];
            let after = &out[close_start..];
            out = format!(r#"{before}<g opacity="{opacity:.4}">{inner}</g>{after}"#);
        }
    }
    Ok(out)
}

fn replace_ascii_case_insensitive(haystack: &str, needle_lower: &str, replacement: &str) -> String {
    let lower = haystack.to_ascii_lowercase();
    let mut result = String::with_capacity(haystack.len());
    let mut last = 0usize;
    let nlen = needle_lower.len();
    for (idx, _) in lower.match_indices(needle_lower) {
        result.push_str(&haystack[last..idx]);
        result.push_str(replacement);
        last = idx + nlen;
    }
    result.push_str(&haystack[last..]);
    result
}

/// Probes an SVG document's natural raster dimensions when fitted to
/// `long_side` pixels on its longer edge.
pub fn probe_svg_bytes(
    svg_bytes: &[u8],
    resource_dir: Option<&Path>,
    long_side: u32,
) -> Result<(u32, u32), String> {
    let tree = parse_svg_tree(svg_bytes, resource_dir)?;
    let size = tree.size();
    let max_dim = size.width().max(size.height()).max(1e-3);
    let scale = (long_side.max(1) as f32) / max_dim;
    let w = (size.width() * scale).round().max(1.0) as u32;
    let h = (size.height() * scale).round().max(1.0) as u32;
    Ok((w, h))
}

/// Rasterizes an SVG document into a straight-RGBA8 [`Frame`] via `resvg`.
///
/// - When `target_size` is `Some((w, h))`, renders directly at `w × h` with
///   aspect-preserving centred fit.
/// - Otherwise scales so the longer side equals `default_long_side`.
pub fn render_svg_bytes(
    svg_bytes: &[u8],
    resource_dir: Option<&Path>,
    target_size: Option<(u32, u32)>,
    default_long_side: u32,
    color: Option<&str>,
) -> Result<Frame, String> {
    let owned_colored;
    let effective_bytes = if let Some(hex) = color {
        let text = std::str::from_utf8(svg_bytes)
            .map_err(|_| "cannot tint binary/non-UTF-8 SVG".to_owned())?;
        owned_colored = apply_svg_color(text, hex)?;
        owned_colored.as_bytes()
    } else {
        svg_bytes
    };

    let tree = parse_svg_tree(effective_bytes, resource_dir)?;
    let size = tree.size();
    let src_w = size.width().max(1e-3);
    let src_h = size.height().max(1e-3);

    let (dst_w, dst_h, sx, sy, tx, ty) = match target_size {
        Some((w, h)) => {
            let w = w.max(1);
            let h = h.max(1);
            let scale = (w as f32 / src_w).min(h as f32 / src_h);
            let drawn_w = src_w * scale;
            let drawn_h = src_h * scale;
            let tx = (w as f32 - drawn_w) * 0.5;
            let ty = (h as f32 - drawn_h) * 0.5;
            (w, h, scale, scale, tx, ty)
        }
        None => {
            let scale = (default_long_side.max(1) as f32) / src_w.max(src_h);
            let w = (src_w * scale).round().max(1.0) as u32;
            let h = (src_h * scale).round().max(1.0) as u32;
            (w, h, scale, scale, 0.0, 0.0)
        }
    };

    let mut pixmap = resvg::tiny_skia::Pixmap::new(dst_w, dst_h)
        .ok_or_else(|| format!("SVG raster size {dst_w}x{dst_h} is invalid or too large"))?;
    let transform = resvg::tiny_skia::Transform::from_scale(sx, sy).post_translate(tx, ty);
    resvg::render(&tree, transform, &mut pixmap.as_mut());

    let mut pixels = pixmap.take();
    unpremultiply_rgba8(&mut pixels);
    Frame::from_rgba(dst_w, dst_h, pixels)
        .ok_or_else(|| format!("SVG buffer size mismatch for {dst_w}x{dst_h}"))
}

fn parse_svg_tree(
    svg_bytes: &[u8],
    resource_dir: Option<&Path>,
) -> Result<resvg::usvg::Tree, String> {
    let mut options = resvg::usvg::Options {
        resources_dir: resource_dir.map(Path::to_path_buf),
        ..resvg::usvg::Options::default()
    };
    options.fontdb_mut().load_system_fonts();
    resvg::usvg::Tree::from_data(svg_bytes, &options)
        .map_err(|e| format!("could not parse SVG overlay: {e}"))
}
