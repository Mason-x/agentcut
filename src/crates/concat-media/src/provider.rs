// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 agentcut contributors

//! Pluggable media providers for formats FFmpeg does not decode natively
//! (such as Lottie animations, frame-exact APNGs, image sequences, and tinted
//! SVG icons).
//!
//! External crates register a [`MediaProvider`] once via [`register_provider`]
//! so `concat-media` stays free of GPU and vector-rendering dependencies while
//! [`crate::probe`], [`crate::Decoder`], and [`crate::ReaderPool`] handle
//! overlays transparently.

use std::path::Path;
use std::sync::{Arc, OnceLock, RwLock};

use crate::decode::{DecodeOptions, SeekableSource};
use crate::error::Result;
use crate::probe::MediaInfo;

/// An opened custom media decoder returned by [`MediaProvider::open`].
pub struct ProvidedDecoder {
    /// Short codec name reported by [`crate::Decoder::codec_name`]
    /// (for example `"lottie"`, `"apng"`, `"image-sequence"`, or `"svg"`).
    pub codec: String,
    /// Seekable straight-RGBA8 frame source.
    pub source: Box<dyn SeekableSource + Send>,
}

/// Extension hook allowing external crates to probe and decode media paths or
/// virtual URIs without adding vector or GPU dependencies to `concat-media`.
pub trait MediaProvider: Send + Sync {
    /// Stable unique provider identifier used to deduplicate registrations.
    fn id(&self) -> &'static str;

    /// Returns `true` when this provider owns `path` (by URI prefix, extension,
    /// directory/sequence pattern, or fast header sniff).
    fn handles(&self, path: &Path) -> bool;

    /// Probes metadata (dimensions, frame rate, duration, codec) for `path`.
    fn probe(&self, path: &Path) -> Result<MediaInfo>;

    /// Opens a frame-accurate, seekable RGBA8 decoder for `path`.
    fn open(&self, path: &Path, options: &DecodeOptions) -> Result<ProvidedDecoder>;
}

fn registry() -> &'static RwLock<Vec<Arc<dyn MediaProvider>>> {
    static PROVIDERS: OnceLock<RwLock<Vec<Arc<dyn MediaProvider>>>> = OnceLock::new();
    PROVIDERS.get_or_init(|| RwLock::new(Vec::new()))
}

/// Registers a [`MediaProvider`]. Calling this again with the same
/// [`MediaProvider::id`] replaces the existing provider in place.
pub fn register_provider(provider: Arc<dyn MediaProvider>) {
    let mut guard = registry()
        .write()
        .unwrap_or_else(|poisoned| poisoned.into_inner());
    let id = provider.id();
    if let Some(slot) = guard.iter_mut().find(|existing| existing.id() == id) {
        *slot = provider;
    } else {
        guard.push(provider);
    }
}

/// Returns the first registered provider claiming `path`, if any.
pub(crate) fn find_provider(path: &Path) -> Option<Arc<dyn MediaProvider>> {
    let guard = registry()
        .read()
        .unwrap_or_else(|poisoned| poisoned.into_inner());
    guard
        .iter()
        .find(|provider| provider.handles(path))
        .cloned()
}

/// Probes `path` via a registered [`MediaProvider`] when one claims it.
pub(crate) fn probe_handled(path: &Path) -> Option<Result<MediaInfo>> {
    find_provider(path).map(|provider| provider.probe(path))
}

/// Opens `path` via a registered [`MediaProvider`] when one claims it.
pub(crate) fn open_handled(
    path: &Path,
    options: &DecodeOptions,
) -> Option<Result<ProvidedDecoder>> {
    find_provider(path).map(|provider| provider.open(path, options))
}
