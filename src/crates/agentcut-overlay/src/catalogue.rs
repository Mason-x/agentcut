// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 agentcut contributors

//! Built-in and user-imported overlay catalogue with commercial-use licence
//! enforcement (reusing `concat_effects::licence::check_licence`).

use std::collections::{BTreeMap, HashMap};
use std::path::{Path, PathBuf};
use std::sync::{OnceLock, RwLock};

use concat_effects::licence::check_licence;
use serde::{Deserialize, Serialize};

use crate::apng::{ApngAnimation, is_apng_bytes, is_apng_file};
use crate::lottie::{LottieAnimation, is_lottie_bytes};
use crate::sequence::{ImageSequence, SequenceManifest, is_sequence_path};
use crate::svg::{DEFAULT_ICON_SIZE, build_iconify_svg, probe_svg_bytes};
use crate::types::{
    OverlayAssetInfo, OverlayError, OverlayImportOptions, OverlayKind, OverlayLicence,
};

mod embedded {
    include!(concat!(env!("OUT_DIR"), "/builtin_assets.rs"));
}

#[derive(Deserialize)]
struct BuiltinManifest {
    entries: Vec<BuiltinEntry>,
}

#[derive(Clone, Deserialize)]
struct BuiltinEntry {
    id: String,
    name: String,
    kind: OverlayKind,
    collection: String,
    #[serde(default)]
    tags: Vec<String>,
    asset: String,
    width: u32,
    height: u32,
    #[serde(default)]
    fps: Option<f64>,
    frames: u32,
    #[serde(default)]
    duration: Option<f64>,
    licence: OverlayLicence,
}

#[derive(Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
struct UserEntry {
    info: OverlayAssetInfo,
    /// Relative path under the user overlays directory (`files/...`), or
    /// `files/iconify/<prefix>.json#<icon>` for imported Iconify icons, or
    /// absolute path for linked external sequences.
    asset: String,
}

#[derive(Default, Serialize, Deserialize)]
struct UserIndex {
    #[serde(default)]
    entries: Vec<UserEntry>,
}

#[derive(Deserialize)]
struct IconifyBundle {
    prefix: String,
    #[serde(default = "default_icon_dim")]
    width: u32,
    #[serde(default = "default_icon_dim")]
    height: u32,
    #[serde(default)]
    info: Option<IconifyInfo>,
    icons: BTreeMap<String, IconifyIcon>,
    #[serde(default)]
    aliases: BTreeMap<String, IconifyAlias>,
}

fn default_icon_dim() -> u32 {
    24
}

#[derive(Deserialize)]
struct IconifyInfo {
    #[serde(default)]
    author: Option<IconifyAuthor>,
    #[serde(default)]
    license: Option<IconifyLicense>,
}

#[derive(Deserialize)]
struct IconifyAuthor {
    #[serde(default)]
    name: String,
    #[serde(default)]
    url: String,
}

#[derive(Deserialize)]
struct IconifyLicense {
    #[serde(default)]
    spdx: String,
    #[serde(default)]
    url: String,
}

#[derive(Clone, Deserialize)]
struct IconifyIcon {
    body: String,
    #[serde(default)]
    width: Option<u32>,
    #[serde(default)]
    height: Option<u32>,
}

#[derive(Deserialize)]
struct IconifyAlias {
    parent: String,
    #[serde(default)]
    width: Option<u32>,
    #[serde(default)]
    height: Option<u32>,
}

/// Resolved payload for a catalogue overlay asset.
#[derive(Clone)]
pub enum ResolvedAsset {
    /// Lottie JSON bytes.
    LottieBytes(Vec<u8>),
    /// APNG bytes.
    ApngBytes(Vec<u8>),
    /// Standalone SVG bytes + optional resource directory.
    SvgBytes {
        /// UTF-8 SVG document bytes.
        bytes: Vec<u8>,
        /// Resource folder for relative `<image href="...">` references.
        resource_dir: Option<PathBuf>,
        /// True for Iconify monochrome icons (`currentColor` defaults to white).
        is_icon: bool,
    },
    /// Iconify SVG icon snippet (width, height, body).
    IconifySvg {
        /// Icon viewBox width.
        width: u32,
        /// Icon viewBox height.
        height: u32,
        /// Inner SVG markup.
        body: String,
    },
    /// On-disk image sequence (manifest, pattern, or directory).
    SequencePath {
        /// Path to manifest, pattern, or directory.
        path: PathBuf,
        /// Optional default fps stored at import time.
        fps: Option<f64>,
    },
}

struct BuiltinStore {
    entries: Vec<BuiltinEntry>,
    by_id: HashMap<String, usize>,
    iconify: HashMap<String, IconifyBundle>,
}

fn builtin_store() -> &'static BuiltinStore {
    static STORE: OnceLock<BuiltinStore> = OnceLock::new();
    STORE.get_or_init(|| {
        let manifest: BuiltinManifest = serde_json::from_str(embedded::MANIFEST_JSON)
            .expect("built-in overlay manifest.json is valid JSON");
        let mut by_id = HashMap::with_capacity(manifest.entries.len());
        let mut iconify = HashMap::new();
        for (idx, entry) in manifest.entries.iter().enumerate() {
            by_id.insert(entry.id.clone(), idx);
            if let Some((rel, _frag)) = entry.asset.split_once('#')
                && !iconify.contains_key(rel)
                && let Some(raw) = embedded::builtin_bytes(rel)
                && let Ok(bundle) = serde_json::from_slice::<IconifyBundle>(raw)
            {
                iconify.insert(rel.to_owned(), bundle);
            }
        }
        BuiltinStore {
            entries: manifest.entries,
            by_id,
            iconify,
        }
    })
}

fn user_dir_lock() -> &'static RwLock<Option<PathBuf>> {
    static USER_DIR: OnceLock<RwLock<Option<PathBuf>>> = OnceLock::new();
    USER_DIR.get_or_init(|| RwLock::new(None))
}

/// Configures the directory where user-imported overlays are persisted
/// (typically `AppDirs::data.join("overlays")`).
pub fn set_user_dir(dir: PathBuf) {
    let mut guard = user_dir_lock()
        .write()
        .unwrap_or_else(|poisoned| poisoned.into_inner());
    *guard = Some(dir);
}

/// Returns the configured user overlay directory, if any.
pub fn user_dir() -> Option<PathBuf> {
    user_dir_lock()
        .read()
        .unwrap_or_else(|poisoned| poisoned.into_inner())
        .clone()
}

fn load_user_index(dir: &Path) -> UserIndex {
    let idx_path = dir.join("index.json");
    let Ok(text) = std::fs::read_to_string(&idx_path) else {
        return UserIndex::default();
    };
    serde_json::from_str(&text).unwrap_or_default()
}

fn save_user_index(dir: &Path, index: &UserIndex) -> Result<(), OverlayError> {
    std::fs::create_dir_all(dir)
        .map_err(|e| OverlayError::Failed(format!("could not create {}: {e}", dir.display())))?;
    let text = serde_json::to_string_pretty(index)
        .map_err(|e| OverlayError::Failed(format!("could not serialize overlay index: {e}")))?;
    let idx_path = dir.join("index.json");
    let tmp_path = dir.join(format!("index.{}.part", std::process::id()));
    std::fs::write(&tmp_path, text)
        .map_err(|e| OverlayError::Failed(format!("could not write overlay index: {e}")))?;
    std::fs::rename(&tmp_path, &idx_path)
        .map_err(|e| OverlayError::Failed(format!("could not save overlay index: {e}")))?;
    Ok(())
}

impl BuiltinEntry {
    fn to_info(&self) -> OverlayAssetInfo {
        OverlayAssetInfo {
            id: self.id.clone(),
            name: self.name.clone(),
            kind: self.kind,
            collection: self.collection.clone(),
            tags: self.tags.clone(),
            width: self.width,
            height: self.height,
            fps: self.fps,
            frames: self.frames,
            duration: self.duration,
            licence: self.licence.clone(),
            builtin: true,
        }
    }
}

/// Lists built-in and user-imported overlays, optionally filtered by `kind`,
/// `collection`, and substring `query` (matching id, name, collection, or tags).
pub fn list_overlays(
    kind: Option<OverlayKind>,
    collection: Option<&str>,
    query: Option<&str>,
) -> Vec<OverlayAssetInfo> {
    let store = builtin_store();
    let mut all: Vec<OverlayAssetInfo> = store.entries.iter().map(BuiltinEntry::to_info).collect();

    if let Some(dir) = user_dir() {
        let user = load_user_index(&dir);
        for u in user.entries {
            if let Some(pos) = all.iter().position(|e| e.id == u.info.id) {
                all[pos] = u.info;
            } else {
                all.push(u.info);
            }
        }
    }

    let col_filter = collection.map(|s| s.trim().to_ascii_lowercase());
    let q_filter = query
        .map(|s| s.trim().to_ascii_lowercase())
        .filter(|s| !s.is_empty());

    all.retain(|item| {
        if let Some(k) = kind
            && item.kind != k
        {
            return false;
        }
        if let Some(col) = &col_filter
            && !col.is_empty()
            && item.collection.to_ascii_lowercase() != *col
        {
            return false;
        }
        if let Some(q) = &q_filter {
            let hit = item.id.to_ascii_lowercase().contains(q)
                || item.name.to_ascii_lowercase().contains(q)
                || item.collection.to_ascii_lowercase().contains(q)
                || item.tags.iter().any(|t| t.to_ascii_lowercase().contains(q));
            if !hit {
                return false;
            }
        }
        true
    });

    all
}

/// Resolves an overlay catalogue `id` into its [`OverlayAssetInfo`] and
/// [`ResolvedAsset`] payload. Checks user-imported assets first, then built-ins.
pub fn resolve_catalogue_asset(
    id: &str,
) -> Result<(OverlayAssetInfo, ResolvedAsset), OverlayError> {
    if let Some(dir) = user_dir() {
        let user = load_user_index(&dir);
        if let Some(entry) = user.entries.into_iter().find(|e| e.info.id == id) {
            let payload = load_user_payload(&dir, &entry)?;
            return Ok((entry.info, payload));
        }
    }

    let store = builtin_store();
    let &idx = store
        .by_id
        .get(id)
        .ok_or_else(|| OverlayError::NotFound(id.to_owned()))?;
    let entry = &store.entries[idx];
    let info = entry.to_info();

    let payload = match entry.kind {
        OverlayKind::Lottie => {
            let bytes = embedded::builtin_bytes(&entry.asset)
                .ok_or_else(|| OverlayError::Failed(format!("missing built-in asset `{id}`")))?;
            ResolvedAsset::LottieBytes(bytes.to_vec())
        }
        OverlayKind::Apng => {
            let bytes = embedded::builtin_bytes(&entry.asset)
                .ok_or_else(|| OverlayError::Failed(format!("missing built-in asset `{id}`")))?;
            ResolvedAsset::ApngBytes(bytes.to_vec())
        }
        OverlayKind::Svg => {
            if let Some((rel, icon_name)) = entry.asset.split_once('#') {
                let bundle = store.iconify.get(rel).ok_or_else(|| {
                    OverlayError::Failed(format!("missing built-in iconify bundle `{rel}`"))
                })?;
                let (w, h, body) = lookup_iconify_icon(bundle, icon_name).ok_or_else(|| {
                    OverlayError::Failed(format!("missing icon `{icon_name}` in `{rel}`"))
                })?;
                ResolvedAsset::IconifySvg {
                    width: w,
                    height: h,
                    body,
                }
            } else {
                let bytes = embedded::builtin_bytes(&entry.asset).ok_or_else(|| {
                    OverlayError::Failed(format!("missing built-in asset `{id}`"))
                })?;
                ResolvedAsset::SvgBytes {
                    bytes: bytes.to_vec(),
                    resource_dir: None,
                    is_icon: true,
                }
            }
        }
        OverlayKind::Sequence => {
            return Err(OverlayError::Failed(format!(
                "built-in sequence `{id}` has no disk path"
            )));
        }
    };

    Ok((info, payload))
}

fn load_user_payload(dir: &Path, entry: &UserEntry) -> Result<ResolvedAsset, OverlayError> {
    if let Some((rel, icon_name)) = entry.asset.split_once('#') {
        let bundle_path = dir.join(rel);
        let raw = std::fs::read(&bundle_path).map_err(|e| {
            OverlayError::Failed(format!("could not read {}: {e}", bundle_path.display()))
        })?;
        let bundle: IconifyBundle = serde_json::from_slice(&raw)
            .map_err(|e| OverlayError::Failed(format!("invalid iconify bundle: {e}")))?;
        let (w, h, body) = lookup_iconify_icon(&bundle, icon_name).ok_or_else(|| {
            OverlayError::Failed(format!("icon `{icon_name}` missing from bundle"))
        })?;
        return Ok(ResolvedAsset::IconifySvg {
            width: w,
            height: h,
            body,
        });
    }
    let path = {
        let p = PathBuf::from(&entry.asset);
        if p.is_absolute() { p } else { dir.join(p) }
    };
    match entry.info.kind {
        OverlayKind::Lottie => {
            let bytes = std::fs::read(&path).map_err(|e| {
                OverlayError::Failed(format!("could not read {}: {e}", path.display()))
            })?;
            Ok(ResolvedAsset::LottieBytes(bytes))
        }
        OverlayKind::Apng => {
            let bytes = std::fs::read(&path).map_err(|e| {
                OverlayError::Failed(format!("could not read {}: {e}", path.display()))
            })?;
            Ok(ResolvedAsset::ApngBytes(bytes))
        }
        OverlayKind::Svg => {
            let bytes = std::fs::read(&path).map_err(|e| {
                OverlayError::Failed(format!("could not read {}: {e}", path.display()))
            })?;
            Ok(ResolvedAsset::SvgBytes {
                bytes,
                resource_dir: path.parent().map(Path::to_path_buf),
                is_icon: false,
            })
        }
        OverlayKind::Sequence => Ok(ResolvedAsset::SequencePath {
            path,
            fps: entry.info.fps,
        }),
    }
}

fn lookup_iconify_icon(bundle: &IconifyBundle, name: &str) -> Option<(u32, u32, String)> {
    if let Some(icon) = bundle.icons.get(name) {
        return Some((
            icon.width.unwrap_or(bundle.width),
            icon.height.unwrap_or(bundle.height),
            icon.body.clone(),
        ));
    }
    let alias = bundle.aliases.get(name)?;
    let parent = bundle.icons.get(&alias.parent)?;
    Some((
        alias.width.or(parent.width).unwrap_or(bundle.width),
        alias.height.or(parent.height).unwrap_or(bundle.height),
        parent.body.clone(),
    ))
}

fn slugify(input: &str) -> String {
    let mut out = String::with_capacity(input.len());
    let mut last_dash = false;
    for ch in input.chars() {
        if ch.is_ascii_alphanumeric() {
            out.push(ch.to_ascii_lowercase());
            last_dash = false;
        } else if !last_dash && !out.is_empty() {
            out.push('-');
            last_dash = true;
        }
    }
    out.trim_matches('-').to_owned()
}

/// Imports a local overlay asset into `dest_dir` (usually [`user_dir`]):
/// - Lottie `.json`
/// - APNG (`.apng` or animated `.png`)
/// - SVG icon (`.svg`)
/// - Image sequence (`.seq.json`, printf pattern, or directory)
/// - Iconify JSON icon set (`{ "prefix", "icons", ... }`)
///
/// Enforces the commercial-use licence policy (`concat_effects::licence::check_licence`)
/// whenever licence metadata is supplied or embedded in an Iconify set, rejecting
/// NC, ND, SA, GPL, MPL, and unknown SPDX identifiers.
pub fn import_overlay(
    dest_dir: &Path,
    file: &Path,
    options: &OverlayImportOptions,
) -> Result<Vec<OverlayAssetInfo>, OverlayError> {
    if let Some(lic) = &options.licence {
        check_licence(
            options.name.as_deref().unwrap_or(&file.to_string_lossy()),
            &lic.to_engine_licence(),
        )
        .map_err(|e| OverlayError::Invalid(e.to_string()))?;
    }

    let files_dir = dest_dir.join("files");
    std::fs::create_dir_all(&files_dir).map_err(|e| {
        OverlayError::Failed(format!("could not create {}: {e}", files_dir.display()))
    })?;

    let mut index = load_user_index(dest_dir);

    // 1. Image sequence (directory, printf pattern, or .seq.json).
    if is_sequence_path(file) {
        let seq = ImageSequence::open(file, options.fps).map_err(OverlayError::Invalid)?;
        let stem = options
            .name
            .as_deref()
            .filter(|s| !s.trim().is_empty())
            .map(str::to_owned)
            .unwrap_or_else(|| {
                file.file_stem()
                    .map(|s| s.to_string_lossy().into_owned())
                    .unwrap_or_else(|| "sequence".to_owned())
            });
        let slug = slugify(&stem);
        if slug.is_empty() {
            return Err(OverlayError::Invalid(
                "overlay name produced an empty slug".to_owned(),
            ));
        }
        let collection = options
            .collection
            .as_deref()
            .filter(|s| !s.trim().is_empty())
            .map(slugify)
            .filter(|s| !s.is_empty())
            .unwrap_or_else(|| "user".to_owned());
        let id = format!("{collection}.{slug}");

        // Store a canonical `.seq.json` referencing the resolved absolute frame paths.
        let manifest = SequenceManifest {
            frames: seq
                .frames
                .iter()
                .map(|p| {
                    std::fs::canonicalize(p)
                        .unwrap_or_else(|_| p.clone())
                        .to_string_lossy()
                        .into_owned()
                })
                .collect(),
            pattern: None,
            dir: None,
            fps: Some(seq.fps.fps().as_f64()),
            looping: Some(seq.default_looping),
        };
        let rel = format!("files/{collection}_{slug}.seq.json");
        let dest = dest_dir.join(&rel);
        let text = serde_json::to_string_pretty(&manifest)
            .map_err(|e| OverlayError::Failed(format!("serialize sequence manifest: {e}")))?;
        std::fs::write(&dest, text)
            .map_err(|e| OverlayError::Failed(format!("write {}: {e}", dest.display())))?;

        let info = OverlayAssetInfo {
            id: id.clone(),
            name: stem,
            kind: OverlayKind::Sequence,
            collection,
            tags: options.tags.clone(),
            width: seq.width,
            height: seq.height,
            fps: Some(seq.fps.fps().as_f64()),
            frames: seq.frames.len() as u32,
            duration: Some(seq.duration.as_f64()),
            licence: options.licence.clone().unwrap_or_default(),
            builtin: false,
        };
        upsert_user_entry(
            &mut index,
            UserEntry {
                info: info.clone(),
                asset: rel,
            },
        );
        save_user_index(dest_dir, &index)?;
        return Ok(vec![info]);
    }

    if !file.is_file() {
        return Err(OverlayError::Invalid(format!(
            "overlay file does not exist: {}",
            file.display()
        )));
    }
    let bytes = std::fs::read(file)
        .map_err(|e| OverlayError::Invalid(format!("could not read {}: {e}", file.display())))?;

    let ext = file
        .extension()
        .and_then(|e| e.to_str())
        .unwrap_or_default()
        .to_ascii_lowercase();

    // 2. JSON: either Lottie animation or Iconify JSON icon set.
    if ext == "json" {
        if is_lottie_bytes(&bytes) {
            let anim = LottieAnimation::from_slice(&bytes).map_err(OverlayError::Invalid)?;
            let stem = options
                .name
                .as_deref()
                .filter(|s| !s.trim().is_empty())
                .map(str::to_owned)
                .unwrap_or_else(|| {
                    file.file_stem()
                        .map(|s| s.to_string_lossy().into_owned())
                        .unwrap_or_else(|| "lottie".to_owned())
                });
            let slug = slugify(&stem);
            if slug.is_empty() {
                return Err(OverlayError::Invalid(
                    "overlay name produced an empty slug".to_owned(),
                ));
            }
            let collection = options
                .collection
                .as_deref()
                .filter(|s| !s.trim().is_empty())
                .map(slugify)
                .filter(|s| !s.is_empty())
                .unwrap_or_else(|| "user".to_owned());
            let id = format!("{collection}.{slug}");
            let rel = format!("files/{collection}_{slug}.json");
            std::fs::write(dest_dir.join(&rel), &bytes)
                .map_err(|e| OverlayError::Failed(format!("write Lottie asset: {e}")))?;

            let info = OverlayAssetInfo {
                id,
                name: stem,
                kind: OverlayKind::Lottie,
                collection,
                tags: options.tags.clone(),
                width: anim.width,
                height: anim.height,
                fps: Some(anim.fps.fps().as_f64()),
                frames: anim.frames,
                duration: Some(anim.duration.as_f64()),
                licence: options.licence.clone().unwrap_or_default(),
                builtin: false,
            };
            upsert_user_entry(
                &mut index,
                UserEntry {
                    info: info.clone(),
                    asset: rel,
                },
            );
            save_user_index(dest_dir, &index)?;
            return Ok(vec![info]);
        }

        if let Ok(bundle) = serde_json::from_slice::<IconifyBundle>(&bytes)
            && !bundle.prefix.trim().is_empty()
            && !bundle.icons.is_empty()
        {
            // Derive licence from `options.licence` or Iconify `info.license`, and
            // strictly validate against the commercial-use licence policy.
            let licence = if let Some(lic) = &options.licence {
                lic.clone()
            } else if let Some(info) = &bundle.info
                && let Some(lic) = &info.license
                && !lic.spdx.trim().is_empty()
            {
                let author = info
                    .author
                    .as_ref()
                    .map(|a| a.name.clone())
                    .unwrap_or_default();
                let source = info
                    .author
                    .as_ref()
                    .map(|a| a.url.clone())
                    .filter(|s| !s.is_empty())
                    .or_else(|| (!lic.url.is_empty()).then(|| lic.url.clone()))
                    .unwrap_or_else(|| format!("iconify:{}", bundle.prefix));
                let evidence = if lic.url.is_empty() {
                    "info.license.spdx".to_owned()
                } else {
                    lic.url.clone()
                };
                let derived = OverlayLicence {
                    spdx: lic.spdx.clone(),
                    author,
                    source,
                    evidence,
                    checked: today_ymd(),
                };
                check_licence(&bundle.prefix, &derived.to_engine_licence())
                    .map_err(|e| OverlayError::Invalid(e.to_string()))?;
                derived
            } else {
                return Err(OverlayError::Invalid(
                    "Iconify icon set import requires an allowed commercial licence in `licence` or `info.license.spdx`"
                        .to_owned(),
                ));
            };

            let collection = options
                .collection
                .as_deref()
                .filter(|s| !s.trim().is_empty())
                .map(slugify)
                .filter(|s| !s.is_empty())
                .unwrap_or_else(|| slugify(&bundle.prefix));
            if collection.is_empty() {
                return Err(OverlayError::Invalid("Iconify prefix is empty".to_owned()));
            }

            let rel_bundle = format!("files/iconify_{collection}.json");
            std::fs::write(dest_dir.join(&rel_bundle), &bytes)
                .map_err(|e| OverlayError::Failed(format!("write iconify bundle: {e}")))?;

            let mut imported = Vec::with_capacity(bundle.icons.len());
            for (icon_name, icon) in &bundle.icons {
                let w = icon.width.unwrap_or(bundle.width).max(1);
                let h = icon.height.unwrap_or(bundle.height).max(1);
                // Validate at least SVG parsing of each icon body via resvg on import?
                // For large sets, verify the first icon parses cleanly so malformed sets fail fast.
                if imported.is_empty() {
                    let svg = build_iconify_svg(w, h, &icon.body, None);
                    probe_svg_bytes(svg.as_bytes(), None, DEFAULT_ICON_SIZE)
                        .map_err(OverlayError::Invalid)?;
                }
                let id = format!("{collection}.{icon_name}");
                let mut tags = vec!["icon".to_owned(), collection.clone()];
                tags.extend(options.tags.iter().cloned());
                let info = OverlayAssetInfo {
                    id,
                    name: format!("{collection} {icon_name}"),
                    kind: OverlayKind::Svg,
                    collection: collection.clone(),
                    tags,
                    width: w,
                    height: h,
                    fps: None,
                    frames: 1,
                    duration: None,
                    licence: licence.clone(),
                    builtin: false,
                };
                upsert_user_entry(
                    &mut index,
                    UserEntry {
                        info: info.clone(),
                        asset: format!("{rel_bundle}#{icon_name}"),
                    },
                );
                imported.push(info);
            }
            save_user_index(dest_dir, &index)?;
            return Ok(imported);
        }

        return Err(OverlayError::Invalid(format!(
            "{} is neither a valid Lottie animation nor an Iconify JSON icon set",
            file.display()
        )));
    }

    // 3. APNG (.apng or animated .png).
    if ext == "apng" || (ext == "png" && (is_apng_bytes(&bytes) || is_apng_file(file))) {
        let anim = ApngAnimation::decode(&bytes).map_err(OverlayError::Invalid)?;
        let stem = options
            .name
            .as_deref()
            .filter(|s| !s.trim().is_empty())
            .map(str::to_owned)
            .unwrap_or_else(|| {
                file.file_stem()
                    .map(|s| s.to_string_lossy().into_owned())
                    .unwrap_or_else(|| "apng".to_owned())
            });
        let slug = slugify(&stem);
        if slug.is_empty() {
            return Err(OverlayError::Invalid(
                "overlay name produced an empty slug".to_owned(),
            ));
        }
        let collection = options
            .collection
            .as_deref()
            .filter(|s| !s.trim().is_empty())
            .map(slugify)
            .filter(|s| !s.is_empty())
            .unwrap_or_else(|| "user".to_owned());
        let id = format!("{collection}.{slug}");
        let rel = format!("files/{collection}_{slug}.apng");
        std::fs::write(dest_dir.join(&rel), &bytes)
            .map_err(|e| OverlayError::Failed(format!("write APNG asset: {e}")))?;

        let info = OverlayAssetInfo {
            id,
            name: stem,
            kind: OverlayKind::Apng,
            collection,
            tags: options.tags.clone(),
            width: anim.width,
            height: anim.height,
            fps: Some(anim.fps.fps().as_f64()),
            frames: anim.frames.len() as u32,
            duration: Some(anim.duration.as_f64()),
            licence: options.licence.clone().unwrap_or_default(),
            builtin: false,
        };
        upsert_user_entry(
            &mut index,
            UserEntry {
                info: info.clone(),
                asset: rel,
            },
        );
        save_user_index(dest_dir, &index)?;
        return Ok(vec![info]);
    }

    // 4. SVG icon/graphic (.svg).
    if ext == "svg" || ext == "svgz" {
        let (w, h) = probe_svg_bytes(&bytes, file.parent(), DEFAULT_ICON_SIZE)
            .map_err(OverlayError::Invalid)?;
        let stem = options
            .name
            .as_deref()
            .filter(|s| !s.trim().is_empty())
            .map(str::to_owned)
            .unwrap_or_else(|| {
                file.file_stem()
                    .map(|s| s.to_string_lossy().into_owned())
                    .unwrap_or_else(|| "icon".to_owned())
            });
        let slug = slugify(&stem);
        if slug.is_empty() {
            return Err(OverlayError::Invalid(
                "overlay name produced an empty slug".to_owned(),
            ));
        }
        let collection = options
            .collection
            .as_deref()
            .filter(|s| !s.trim().is_empty())
            .map(slugify)
            .filter(|s| !s.is_empty())
            .unwrap_or_else(|| "user".to_owned());
        let id = format!("{collection}.{slug}");
        let rel = format!("files/{collection}_{slug}.{ext}");
        std::fs::write(dest_dir.join(&rel), &bytes)
            .map_err(|e| OverlayError::Failed(format!("write SVG asset: {e}")))?;

        let info = OverlayAssetInfo {
            id,
            name: stem,
            kind: OverlayKind::Svg,
            collection,
            tags: options.tags.clone(),
            width: w,
            height: h,
            fps: None,
            frames: 1,
            duration: None,
            licence: options.licence.clone().unwrap_or_default(),
            builtin: false,
        };
        upsert_user_entry(
            &mut index,
            UserEntry {
                info: info.clone(),
                asset: rel,
            },
        );
        save_user_index(dest_dir, &index)?;
        return Ok(vec![info]);
    }

    Err(OverlayError::Invalid(format!(
        "unsupported overlay file `{}`: expected Lottie .json, Iconify .json, .apng / animated .png, .svg, or an image sequence",
        file.display()
    )))
}

fn upsert_user_entry(index: &mut UserIndex, entry: UserEntry) {
    if let Some(existing) = index
        .entries
        .iter_mut()
        .find(|e| e.info.id == entry.info.id)
    {
        *existing = entry;
    } else {
        index.entries.push(entry);
    }
}

/// Formats today's UTC date as `YYYY-MM-DD` (Howard Hinnant's civil-from-days).
fn today_ymd() -> String {
    let secs = std::time::SystemTime::now()
        .duration_since(std::time::UNIX_EPOCH)
        .map(|d| d.as_secs() as i64)
        .unwrap_or(0);
    let z = secs.div_euclid(86_400) + 719_468;
    let era = z.div_euclid(146_097);
    let doe = (z - era * 146_097) as u64;
    let yoe = (doe - doe / 1460 + doe / 36_524 - doe / 146_096) / 365;
    let y = yoe as i64 + era * 400;
    let doy = doe - (365 * yoe + yoe / 4 - yoe / 100);
    let mp = (5 * doy + 2) / 153;
    let d = doy - (153 * mp + 2) / 5 + 1;
    let m = if mp < 10 { mp + 3 } else { mp - 9 };
    let year = y + i64::from(m <= 2);
    format!("{year:04}-{m:02}-{d:02}")
}
