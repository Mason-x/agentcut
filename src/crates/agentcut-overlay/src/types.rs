// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 agentcut contributors

//! Public overlay metadata, URI encoding/parsing, import options, and error types.

use std::path::PathBuf;

use concat_effects::Licence;
use serde::{Deserialize, Serialize};
use thiserror::Error;

/// URI prefix addressing an overlay in the built-in or user overlay catalogue.
pub const OVERLAY_CATALOGUE_PREFIX: &str = "overlay:";
/// URI prefix addressing a local file/sequence with explicit overlay options.
pub const OVERLAY_FILE_PREFIX: &str = "overlay-file:";

/// Kind of overlay media.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, Debug, Serialize, Deserialize)]
#[serde(rename_all = "lowercase")]
pub enum OverlayKind {
    /// Lottie vector animation (`.json`), rendered via `velato` + `vello`.
    Lottie,
    /// Animated PNG (`.apng` or animated `.png`), decoded frame-accurately.
    Apng,
    /// Numbered image sequence (directory, printf pattern, or `.seq.json`).
    Sequence,
    /// Vector SVG icon or graphic, rasterized via `resvg` with `currentColor` tinting.
    Svg,
}

impl OverlayKind {
    /// Short lowercase wire name.
    pub fn as_str(self) -> &'static str {
        match self {
            Self::Lottie => "lottie",
            Self::Apng => "apng",
            Self::Sequence => "sequence",
            Self::Svg => "svg",
        }
    }

    /// Parses a wire kind string (`"lottie"`, `"apng"`, `"sequence"`, `"svg"`).
    pub fn parse(s: &str) -> Option<Self> {
        match s.trim().to_ascii_lowercase().as_str() {
            "lottie" => Some(Self::Lottie),
            "apng" => Some(Self::Apng),
            "sequence" | "image-sequence" => Some(Self::Sequence),
            "svg" | "icon" => Some(Self::Svg),
            _ => None,
        }
    }
}

/// Commercial licence provenance attached to an overlay asset.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Eq, Debug, Default, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct OverlayLicence {
    /// SPDX licence identifier (e.g. `"CC0-1.0"`, `"MIT"`, `"ISC"`, `"Apache-2.0"`, `"CC-BY-4.0"`).
    pub spdx: String,
    /// Rights holder or author name (required for attribution licences like `CC-BY-4.0`).
    #[serde(default)]
    pub author: String,
    /// Upstream source URL or package identifier.
    #[serde(default)]
    pub source: String,
    /// Licence evidence (file, notice, or upstream link).
    #[serde(default)]
    pub evidence: String,
    /// ISO date (`YYYY-MM-DD`) when the licence was verified.
    #[serde(default)]
    pub checked: String,
}

impl OverlayLicence {
    /// Converts into `concat_effects::Licence` for shared policy validation.
    pub fn to_engine_licence(&self) -> Licence {
        Licence {
            spdx: self.spdx.clone(),
            author: self.author.clone(),
            source: self.source.clone(),
            evidence: self.evidence.clone(),
            checked: self.checked.clone(),
        }
    }
}

/// Catalogue summary for one built-in or user-imported overlay asset.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct OverlayAssetInfo {
    /// Unique overlay id (use as `overlay:<id>` in media paths or specs).
    pub id: String,
    /// Human-readable display name.
    pub name: String,
    /// Overlay format kind.
    pub kind: OverlayKind,
    /// Collection or pack name (e.g. `"noto"`, `"fluent"`, `"lucide"`, `"tabler"`, `"mdi"`, `"user"`).
    pub collection: String,
    /// Searchable semantic tags.
    #[serde(default)]
    pub tags: Vec<String>,
    /// Natural width in pixels.
    pub width: u32,
    /// Natural height in pixels.
    pub height: u32,
    /// Native frame rate for animated overlays; absent for static SVGs.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub fps: Option<f64>,
    /// Number of frames (1 for static SVGs).
    pub frames: u32,
    /// Natural animation duration in seconds; absent for static SVGs.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub duration: Option<f64>,
    /// Commercial licence provenance.
    pub licence: OverlayLicence,
    /// True for assets bundled with agentcut; false for user-imported assets.
    pub builtin: bool,
}

/// Options accepted when importing a local overlay file, image sequence, or
/// Iconify JSON icon set into the user overlay catalogue.
#[cfg_attr(feature = "schema", derive(schemars::JsonSchema))]
#[derive(Clone, PartialEq, Debug, Default, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct OverlayImportOptions {
    /// Optional display name / slug base (defaults to file stem).
    #[serde(default)]
    pub name: Option<String>,
    /// Collection name (defaults to `"user"`, or Iconify `prefix` for icon sets).
    #[serde(default)]
    pub collection: Option<String>,
    /// Search tags attached to imported assets.
    #[serde(default)]
    pub tags: Vec<String>,
    /// Override frame rate in fps when importing an image sequence (default 30).
    #[serde(default)]
    pub fps: Option<f64>,
    /// Commercial licence provenance (validated against the commercial-use policy).
    #[serde(default)]
    pub licence: Option<OverlayLicence>,
}

/// Errors raised while parsing, importing, probing, or rendering overlays.
#[derive(Debug, Error)]
pub enum OverlayError {
    /// Caller-supplied path, URI, option, or licence metadata is invalid.
    #[error("{0}")]
    Invalid(String),
    /// Named overlay id does not exist in the built-in or user catalogue.
    #[error("unknown overlay `{0}`")]
    NotFound(String),
    /// Decoding or rendering failed.
    #[error("{0}")]
    Failed(String),
}

/// Per-clip overlay rendering options carried via URI query parameters or `MediaSpec`.
#[derive(Clone, PartialEq, Debug, Default)]
pub struct OverlayOptions {
    /// Hex colour (`#rrggbb` or `#rrggbbaa`) replacing SVG `currentColor`.
    pub color: Option<String>,
    /// Frame rate override for image sequences (fps).
    pub fps: Option<f64>,
    /// Target long-side pixel size for vector overlays (SVG / Lottie).
    pub size: Option<u32>,
    /// Whether an animated overlay loops cleanly past its natural duration.
    pub looping: Option<bool>,
}

impl OverlayOptions {
    /// True when no option is set.
    pub fn is_empty(&self) -> bool {
        self.color.is_none() && self.fps.is_none() && self.size.is_none() && self.looping.is_none()
    }
}

/// Resolved target of an overlay URI.
#[derive(Clone, PartialEq, Eq, Debug)]
pub enum OverlayTarget {
    /// Built-in or user-imported overlay catalogue asset id (e.g. `noto.fire`).
    Catalogue(String),
    /// Local file, printf pattern, sequence manifest, or directory path.
    File(PathBuf),
}

/// Percent-encodes a query value or path component cleanly (RFC 3986 unreserved + `/`).
pub fn percent_encode(input: &str) -> String {
    let mut out = String::with_capacity(input.len());
    for byte in input.bytes() {
        let keep =
            byte.is_ascii_alphanumeric() || matches!(byte, b'-' | b'_' | b'.' | b'~' | b'/' | b':');
        if keep {
            out.push(byte as char);
        } else {
            out.push_str(&format!("%{byte:02X}"));
        }
    }
    out
}

/// Decodes `%XX` escapes in a URI path or query component.
pub fn percent_decode(input: &str) -> Result<String, String> {
    let bytes = input.as_bytes();
    let mut out = Vec::with_capacity(bytes.len());
    let mut i = 0;
    while i < bytes.len() {
        if bytes[i] == b'%' {
            if i + 2 >= bytes.len() {
                return Err(format!("truncated percent-escape in `{input}`"));
            }
            let hi = hex_nibble(bytes[i + 1])
                .ok_or_else(|| format!("invalid percent-escape in `{input}`"))?;
            let lo = hex_nibble(bytes[i + 2])
                .ok_or_else(|| format!("invalid percent-escape in `{input}`"))?;
            out.push((hi << 4) | lo);
            i += 3;
        } else {
            out.push(bytes[i]);
            i += 1;
        }
    }
    String::from_utf8(out).map_err(|e| format!("invalid UTF-8 in overlay URI: {e}"))
}

fn hex_nibble(b: u8) -> Option<u8> {
    match b {
        b'0'..=b'9' => Some(b - b'0'),
        b'a'..=b'f' => Some(b - b'a' + 10),
        b'A'..=b'F' => Some(b - b'A' + 10),
        _ => None,
    }
}

/// Parses `overlay:<id>[?query]` or `overlay-file:<path>[?query]`.
/// Returns `None` for plain filesystem paths without either prefix.
pub fn parse_overlay_uri(input: &str) -> Result<Option<(OverlayTarget, OverlayOptions)>, String> {
    let (is_cat, rest) = if let Some(r) = input.strip_prefix(OVERLAY_CATALOGUE_PREFIX) {
        (true, r)
    } else if let Some(r) = input.strip_prefix(OVERLAY_FILE_PREFIX) {
        (false, r)
    } else {
        return Ok(None);
    };

    let (base, query) = match rest.split_once('?') {
        Some((b, q)) => (b, Some(q)),
        None => (rest, None),
    };
    let decoded_base = percent_decode(base)?;
    if decoded_base.trim().is_empty() {
        return Err(format!("empty overlay target in `{input}`"));
    }

    let mut opts = OverlayOptions::default();
    if let Some(q) = query {
        for pair in q.split('&').filter(|p| !p.is_empty()) {
            let (k, v) = pair
                .split_once('=')
                .ok_or_else(|| format!("malformed overlay query parameter `{pair}`"))?;
            let val = percent_decode(v)?;
            match k {
                "color" => opts.color = Some(val),
                "fps" => {
                    let fps: f64 = val
                        .parse()
                        .map_err(|_| format!("invalid overlay fps `{val}`"))?;
                    if !fps.is_finite() || fps <= 0.0 || fps > 240.0 {
                        return Err(format!("overlay fps `{fps}` must be in (0, 240]"));
                    }
                    opts.fps = Some(fps);
                }
                "size" => {
                    let size: u32 = val
                        .parse()
                        .map_err(|_| format!("invalid overlay size `{val}`"))?;
                    if size == 0 || size > concat_core::frame::MAX_SIDE {
                        return Err(format!(
                            "overlay size `{size}` must be in 1..={}",
                            concat_core::frame::MAX_SIDE
                        ));
                    }
                    opts.size = Some(size);
                }
                "loop" => {
                    let b = match val.as_str() {
                        "true" | "1" => true,
                        "false" | "0" => false,
                        _ => return Err(format!("invalid overlay loop `{val}` (true or false)")),
                    };
                    opts.looping = Some(b);
                }
                other => {
                    return Err(format!("unknown overlay query parameter `{other}`"));
                }
            }
        }
    }

    let target = if is_cat {
        OverlayTarget::Catalogue(decoded_base)
    } else {
        OverlayTarget::File(PathBuf::from(decoded_base))
    };
    Ok(Some((target, opts)))
}

/// Formats an [`OverlayTarget`] and [`OverlayOptions`] into a canonical URI string.
pub fn format_overlay_uri(target: &OverlayTarget, opts: &OverlayOptions) -> String {
    let mut out = match target {
        OverlayTarget::Catalogue(id) => format!("{OVERLAY_CATALOGUE_PREFIX}{id}"),
        OverlayTarget::File(path) => {
            let s = path.to_string_lossy();
            if opts.is_empty() {
                return s.into_owned();
            }
            format!("{OVERLAY_FILE_PREFIX}{}", percent_encode(&s))
        }
    };
    let mut params = Vec::new();
    if let Some(color) = &opts.color {
        params.push(format!("color={}", percent_encode(color)));
    }
    if let Some(fps) = opts.fps {
        params.push(format!("fps={fps}"));
    }
    if let Some(looping) = opts.looping {
        params.push(format!("loop={looping}"));
    }
    if let Some(size) = opts.size {
        params.push(format!("size={size}"));
    }
    if !params.is_empty() {
        out.push('?');
        out.push_str(&params.join("&"));
    }
    out
}
