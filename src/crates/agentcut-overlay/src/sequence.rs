// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 agentcut contributors

//! Numbered image sequence overlays:
//! - Printf patterns (`frames/frame_%04d.png`, `frames/shot_%d.webp`)
//! - Directories containing numbered image files (`frames/`)
//! - Sequence manifests (`*.seq.json`) with optional explicit frame list,
//!   pattern, directory, `fps`, and `loop` flags.

use std::path::{Path, PathBuf};

use concat_core::frame::Frame;
use concat_core::time::{FrameRate, Rational};
use serde::{Deserialize, Serialize};

use crate::util::{fps_to_frame_rate, resize_straight_rgba8};

/// Supported raster image extensions for sequence frames.
const SEQ_IMAGE_EXTS: &[&str] = &["png", "webp", "jpg", "jpeg", "bmp", "tif", "tiff"];

/// JSON manifest describing an image sequence (`*.seq.json`).
#[derive(Clone, Debug, Default, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct SequenceManifest {
    /// Explicit ordered list of frame file paths (relative to manifest dir or absolute).
    #[serde(default)]
    pub frames: Vec<String>,
    /// Printf pattern (e.g. `"frame_%04d.png"`), resolved relative to manifest dir.
    #[serde(default)]
    pub pattern: Option<String>,
    /// Directory containing numbered frames, resolved relative to manifest dir.
    #[serde(default)]
    pub dir: Option<String>,
    /// Frames per second (default `30.0`).
    #[serde(default)]
    pub fps: Option<f64>,
    /// Loop sequence cleanly when clip duration exceeds natural duration.
    #[serde(default, rename = "loop")]
    pub looping: Option<bool>,
}

fn is_seq_image_ext(path: &Path) -> bool {
    path.extension()
        .and_then(|e| e.to_str())
        .is_some_and(|e| SEQ_IMAGE_EXTS.iter().any(|ext| e.eq_ignore_ascii_case(ext)))
}

/// Parses a printf integer placeholder (`%d`, `%04d`, etc.) inside a filename,
/// returning `(prefix, suffix)` around the numeric specifier.
pub fn parse_printf_pattern(file_name: &str) -> Option<(&str, &str)> {
    let pct = file_name.find('%')?;
    let rest = &file_name[pct + 1..];
    let mut digits_end = 0usize;
    for (i, ch) in rest.char_indices() {
        if ch.is_ascii_digit() {
            digits_end = i + ch.len_utf8();
        } else if ch == 'd' || ch == 'i' || ch == 'u' {
            let prefix = &file_name[..pct];
            let suffix = &rest[i + 1..];
            let _ = digits_end;
            return Some((prefix, suffix));
        } else {
            return None;
        }
    }
    None
}

/// Returns `true` when `path` addresses an image sequence:
/// - a `*.seq.json` manifest file,
/// - a printf pattern path (`frame_%04d.png`) with a supported image extension, or
/// - an existing directory containing at least one image frame file.
pub fn is_sequence_path(path: &Path) -> bool {
    if let Some(name) = path.file_name().and_then(|n| n.to_str()) {
        if name.to_ascii_lowercase().ends_with(".seq.json") {
            return true;
        }
        if parse_printf_pattern(name).is_some() && is_seq_image_ext(path) {
            return true;
        }
    }
    if path.is_dir()
        && let Ok(entries) = std::fs::read_dir(path)
    {
        return entries
            .flatten()
            .any(|e| e.path().is_file() && is_seq_image_ext(&e.path()));
    }
    false
}

/// Resolved image sequence metadata and ordered frame paths.
#[derive(Clone, Debug)]
pub struct ImageSequence {
    /// Ordered frame file paths.
    pub frames: Vec<PathBuf>,
    /// Width of the first frame in pixels.
    pub width: u32,
    /// Height of the first frame in pixels.
    pub height: u32,
    /// Playback frame rate.
    pub fps: FrameRate,
    /// Total duration of one pass (`frames.len() / fps`).
    pub duration: Rational,
    /// Default looping flag from manifest (when present).
    pub default_looping: bool,
}

impl ImageSequence {
    /// Resolves `path` (manifest, printf pattern, or directory) and probes the
    /// first frame's dimensions.
    pub fn open(path: &Path, fps_override: Option<f64>) -> Result<Self, String> {
        let mut manifest_fps: Option<f64> = None;
        let mut default_looping = false;

        let frames = if path
            .file_name()
            .and_then(|n| n.to_str())
            .is_some_and(|n| n.to_ascii_lowercase().ends_with(".seq.json"))
        {
            let raw = std::fs::read_to_string(path)
                .map_err(|e| format!("could not read sequence manifest {}: {e}", path.display()))?;
            let manifest: SequenceManifest = serde_json::from_str(&raw)
                .map_err(|e| format!("invalid sequence manifest {}: {e}", path.display()))?;
            manifest_fps = manifest.fps;
            default_looping = manifest.looping.unwrap_or(false);
            let base = path.parent().unwrap_or_else(|| Path::new("."));
            if !manifest.frames.is_empty() {
                manifest
                    .frames
                    .iter()
                    .map(|f| {
                        let p = PathBuf::from(f);
                        if p.is_absolute() { p } else { base.join(p) }
                    })
                    .collect()
            } else if let Some(pat) = &manifest.pattern {
                let p = PathBuf::from(pat);
                let full = if p.is_absolute() { p } else { base.join(p) };
                collect_pattern_frames(&full)?
            } else if let Some(dir) = &manifest.dir {
                let p = PathBuf::from(dir);
                let full = if p.is_absolute() { p } else { base.join(p) };
                collect_dir_frames(&full)?
            } else {
                return Err(format!(
                    "sequence manifest {} must specify `frames`, `pattern`, or `dir`",
                    path.display()
                ));
            }
        } else if path
            .file_name()
            .and_then(|n| n.to_str())
            .and_then(parse_printf_pattern)
            .is_some()
        {
            collect_pattern_frames(path)?
        } else if path.is_dir() {
            collect_dir_frames(path)?
        } else {
            return Err(format!(
                "{} is not an image sequence (directory, printf pattern, or .seq.json)",
                path.display()
            ));
        };

        if frames.is_empty() {
            return Err(format!(
                "image sequence {} matched zero image frames",
                path.display()
            ));
        }
        for frame_path in &frames {
            if !frame_path.is_file() {
                return Err(format!(
                    "image sequence frame does not exist: {}",
                    frame_path.display()
                ));
            }
        }

        let (width, height) = image::image_dimensions(&frames[0]).map_err(|e| {
            format!(
                "could not read dimensions of first sequence frame {}: {e}",
                frames[0].display()
            )
        })?;
        if width == 0 || height == 0 {
            return Err(format!(
                "first sequence frame {} has zero dimensions",
                frames[0].display()
            ));
        }

        let fps_val = fps_override.or(manifest_fps).unwrap_or(30.0);
        if !fps_val.is_finite() || fps_val <= 0.0 || fps_val > 240.0 {
            return Err(format!("sequence fps {fps_val} must be in (0, 240]"));
        }
        let fps = fps_to_frame_rate(fps_val);
        let duration = fps.frame_duration() * Rational::from_int(frames.len() as i64);

        Ok(Self {
            frames,
            width,
            height,
            fps,
            duration,
            default_looping,
        })
    }

    /// Returns the 0-based frame index for timeline instant `time`.
    pub fn index_at(&self, time: Rational, looping: bool) -> usize {
        let len = self.frames.len();
        let raw = (time.as_f64() * self.fps.fps().as_f64() + 1e-6).floor() as i64;
        if looping {
            raw.rem_euclid(len as i64) as usize
        } else {
            raw.clamp(0, (len - 1) as i64) as usize
        }
    }

    /// Loads and resizes frame `index` to `(target_w, target_h)` straight RGBA8.
    pub fn load_frame(&self, index: usize, target_w: u32, target_h: u32) -> Result<Frame, String> {
        let path = &self.frames[index.min(self.frames.len() - 1)];
        let img = image::open(path)
            .map_err(|e| format!("could not decode sequence frame {}: {e}", path.display()))?
            .to_rgba8();
        let (sw, sh) = img.dimensions();
        let pixels = resize_straight_rgba8(img.as_raw(), sw, sh, target_w, target_h);
        Frame::from_rgba(target_w, target_h, pixels)
            .ok_or_else(|| format!("sequence frame buffer size mismatch for {target_w}x{target_h}"))
    }
}

fn collect_pattern_frames(pattern_path: &Path) -> Result<Vec<PathBuf>, String> {
    let dir = pattern_path.parent().unwrap_or_else(|| Path::new("."));
    let file_name = pattern_path
        .file_name()
        .and_then(|n| n.to_str())
        .ok_or_else(|| format!("invalid sequence pattern {}", pattern_path.display()))?;
    let (prefix, suffix) = parse_printf_pattern(file_name)
        .ok_or_else(|| format!("invalid printf pattern `{file_name}`"))?;
    let entries = std::fs::read_dir(dir)
        .map_err(|e| format!("could not read sequence directory {}: {e}", dir.display()))?;

    let mut matched: Vec<(u64, String, PathBuf)> = Vec::new();
    for entry in entries.flatten() {
        let path = entry.path();
        if !path.is_file() {
            continue;
        }
        let Some(name) = path.file_name().and_then(|n| n.to_str()) else {
            continue;
        };
        if let Some(mid) = name
            .strip_prefix(prefix)
            .and_then(|r| r.strip_suffix(suffix))
            && !mid.is_empty()
            && mid.bytes().all(|b| b.is_ascii_digit())
            && let Ok(num) = mid.parse::<u64>()
        {
            matched.push((num, name.to_owned(), path));
        }
    }
    matched.sort_by(|a, b| a.0.cmp(&b.0).then_with(|| a.1.cmp(&b.1)));
    Ok(matched.into_iter().map(|(_, _, p)| p).collect())
}

fn collect_dir_frames(dir: &Path) -> Result<Vec<PathBuf>, String> {
    let entries = std::fs::read_dir(dir)
        .map_err(|e| format!("could not read sequence directory {}: {e}", dir.display()))?;
    let mut paths: Vec<PathBuf> = entries
        .flatten()
        .map(|e| e.path())
        .filter(|p| p.is_file() && is_seq_image_ext(p))
        .collect();
    paths.sort_by(|a, b| {
        let na = a.file_name().and_then(|n| n.to_str()).unwrap_or("");
        let nb = b.file_name().and_then(|n| n.to_str()).unwrap_or("");
        natural_cmp(na, nb)
    });
    Ok(paths)
}

/// Natural numeric-aware filename comparison (`frame_2.png` < `frame_10.png`).
fn natural_cmp(a: &str, b: &str) -> std::cmp::Ordering {
    let (mut ia, mut ib) = (0usize, 0usize);
    let (ba, bb) = (a.as_bytes(), b.as_bytes());
    while ia < ba.len() && ib < bb.len() {
        if ba[ia].is_ascii_digit() && bb[ib].is_ascii_digit() {
            let sa = ia;
            while ia < ba.len() && ba[ia].is_ascii_digit() {
                ia += 1;
            }
            let sb = ib;
            while ib < bb.len() && bb[ib].is_ascii_digit() {
                ib += 1;
            }
            let na: u128 = a[sa..ia].parse().unwrap_or(0);
            let nb: u128 = b[sb..ib].parse().unwrap_or(0);
            match na.cmp(&nb) {
                std::cmp::Ordering::Equal => {
                    // Break ties by digit length then continue.
                    match (ia - sa).cmp(&(ib - sb)) {
                        std::cmp::Ordering::Equal => continue,
                        ord => return ord,
                    }
                }
                ord => return ord,
            }
        } else {
            let ca = ba[ia].to_ascii_lowercase();
            let cb = bb[ib].to_ascii_lowercase();
            match ca.cmp(&cb) {
                std::cmp::Ordering::Equal => {
                    ia += 1;
                    ib += 1;
                }
                ord => return ord,
            }
        }
    }
    ba.len().cmp(&bb.len())
}
