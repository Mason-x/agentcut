// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 agentcut contributors

//! Persistent mapping between agent-authored symbolic names and internal
//! Concat document ids, stored in `Model::residual` so upstream Concat files,
//! saves, and undo/redo preserve it untouched.

use std::collections::BTreeMap;

use agentcut_finish::{AudioFinishSpec, DuckingSpec, TrackRole};
use concat_doc::model::{Model, Raw, Residual, SequenceId};
use serde::{Deserialize, Serialize};

/// Residual field key on the root document holding the symbol map JSON.
pub const SYMBOLS_RESIDUAL_KEY: &str = "agentcutSpecSymbols";
/// Residual field key holding the deterministic render seed (`u64`).
pub const SEED_RESIDUAL_KEY: &str = "agentcutSpecSeed";
/// Residual field key holding timeline-level audio finishing settings.
pub const AUDIO_FINISH_RESIDUAL_KEY: &str = "agentcutSpecAudio";
/// Residual field key holding per-lane editorial track roles (`LaneId -> TrackRole`).
pub const TRACK_ROLES_RESIDUAL_KEY: &str = "agentcutSpecTrackRoles";

/// Bijective-by-kind mapping from agent symbolic names to internal Concat ids.
#[derive(Clone, PartialEq, Eq, Default, Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct SymbolMap {
    /// Agent media key -> internal `MediaId` string (e.g. `"m1"`).
    #[serde(default, skip_serializing_if = "BTreeMap::is_empty")]
    pub media: BTreeMap<String, String>,
    /// Agent track id -> internal `LaneId` string (e.g. `"t1"`).
    #[serde(default, skip_serializing_if = "BTreeMap::is_empty")]
    pub tracks: BTreeMap<String, String>,
    /// Agent item id -> internal `ItemId` string (e.g. `"c1"`).
    #[serde(default, skip_serializing_if = "BTreeMap::is_empty")]
    pub items: BTreeMap<String, String>,
    /// Scoped effect symbol (`"<item_id>/<effect_id>"`) -> internal `EffectId` string.
    #[serde(default, skip_serializing_if = "BTreeMap::is_empty")]
    pub effects: BTreeMap<String, String>,
}

impl SymbolMap {
    /// Whether no symbols are stored.
    pub fn is_empty(&self) -> bool {
        self.media.is_empty()
            && self.tracks.is_empty()
            && self.items.is_empty()
            && self.effects.is_empty()
    }

    /// Reads the symbol map from a model's root residual, or returns an empty
    /// map when none is stored or the stored text is unreadable.
    pub fn load(model: &Model) -> Self {
        model
            .residual
            .fields
            .iter()
            .rev()
            .find(|(key, _)| key == SYMBOLS_RESIDUAL_KEY)
            .and_then(|(_, raw)| serde_json::from_str::<SymbolMap>(raw.as_str()).ok())
            .unwrap_or_default()
    }

    /// Writes this symbol map into `residual` only if the serialized JSON
    /// differs from what is already stored, returning whether `residual` changed.
    pub fn store(&self, residual: &mut Residual) -> bool {
        if self.is_empty() {
            let before = residual.fields.len();
            residual
                .fields
                .retain(|(key, _)| key != SYMBOLS_RESIDUAL_KEY);
            return residual.fields.len() != before;
        }
        let encoded = serde_json::to_string(self).unwrap_or_else(|_| "{}".to_owned());
        if let Some((_, existing)) = residual
            .fields
            .iter_mut()
            .find(|(key, _)| key == SYMBOLS_RESIDUAL_KEY)
        {
            if existing.0 == encoded {
                return false;
            }
            existing.0 = encoded;
            return true;
        }
        residual
            .fields
            .push((SYMBOLS_RESIDUAL_KEY.to_owned(), Raw(encoded)));
        true
    }

    /// Builds reverse lookup maps (`internal_id -> agent_symbol`) for reading a
    /// document back into a spec.
    pub fn reverse_media(&self) -> BTreeMap<String, String> {
        self.media
            .iter()
            .map(|(sym, id)| (id.clone(), sym.clone()))
            .collect()
    }

    /// Reverse lookup (`LaneId -> track symbol`).
    pub fn reverse_tracks(&self) -> BTreeMap<String, String> {
        self.tracks
            .iter()
            .map(|(sym, id)| (id.clone(), sym.clone()))
            .collect()
    }

    /// Reverse lookup (`ItemId -> item symbol`).
    pub fn reverse_items(&self) -> BTreeMap<String, String> {
        self.items
            .iter()
            .map(|(sym, id)| (id.clone(), sym.clone()))
            .collect()
    }

    /// Reverse lookup (`EffectId -> local effect symbol`, stripped of `<item>/`).
    pub fn reverse_effects(&self) -> BTreeMap<String, String> {
        self.effects
            .iter()
            .map(|(scoped, id)| {
                let local = scoped
                    .split_once('/')
                    .map_or(scoped.as_str(), |(_, rest)| rest);
                (id.clone(), local.to_owned())
            })
            .collect()
    }
}

/// Builds the scoped effect symbol key stored in [`SymbolMap::effects`].
pub fn scoped_effect_key(item_symbol: &str, effect_symbol: &str) -> String {
    format!("{item_symbol}/{effect_symbol}")
}

fn load_residual_json<T: for<'de> Deserialize<'de>>(model: &Model, key: &str) -> Option<T> {
    model
        .residual
        .fields
        .iter()
        .rev()
        .find(|(k, _)| k == key)
        .and_then(|(_, raw)| serde_json::from_str::<T>(raw.as_str()).ok())
}

fn store_residual_json<T: Serialize>(
    residual: &mut Residual,
    key: &str,
    value: Option<&T>,
) -> bool {
    let Some(value) = value else {
        let before = residual.fields.len();
        residual.fields.retain(|(k, _)| k != key);
        return residual.fields.len() != before;
    };
    let Ok(encoded) = serde_json::to_string(value) else {
        return false;
    };
    if let Some((_, existing)) = residual.fields.iter_mut().find(|(k, _)| k == key) {
        if existing.0 == encoded {
            return false;
        }
        existing.0 = encoded;
        return true;
    }
    residual.fields.push((key.to_owned(), Raw(encoded)));
    true
}

/// Loads the persisted timeline seed from `model`'s residual metadata.
pub fn load_seed(model: &Model) -> Option<u64> {
    load_residual_json(model, SEED_RESIDUAL_KEY)
}

/// Persists (or clears) the timeline seed in `residual`, returning whether it changed.
pub fn store_seed(residual: &mut Residual, seed: Option<u64>) -> bool {
    store_residual_json(residual, SEED_RESIDUAL_KEY, seed.as_ref())
}

/// Loads persisted timeline-level audio finishing settings from `model`.
pub fn load_audio_finish(model: &Model) -> Option<AudioFinishSpec> {
    load_residual_json(model, AUDIO_FINISH_RESIDUAL_KEY)
}

/// Persists (or clears) timeline-level audio finishing settings in `residual`.
pub fn store_audio_finish(residual: &mut Residual, audio: Option<&AudioFinishSpec>) -> bool {
    store_residual_json(residual, AUDIO_FINISH_RESIDUAL_KEY, audio)
}

/// Loads persisted per-lane editorial track roles (`LaneId` string -> [`TrackRole`]).
pub fn load_track_roles(model: &Model) -> BTreeMap<String, TrackRole> {
    load_residual_json(model, TRACK_ROLES_RESIDUAL_KEY).unwrap_or_default()
}

/// Persists (or clears) per-lane editorial track roles in `residual`.
pub fn store_track_roles(residual: &mut Residual, roles: &BTreeMap<String, TrackRole>) -> bool {
    if roles.is_empty() {
        store_residual_json::<BTreeMap<String, TrackRole>>(residual, TRACK_ROLES_RESIDUAL_KEY, None)
    } else {
        store_residual_json(residual, TRACK_ROLES_RESIDUAL_KEY, Some(roles))
    }
}

/// Resolves `duck` against `model`'s `sequence` lanes into 0-based flattened
/// track indices `(speech_indices, ducked_indices)` matching `ExportClip::track`.
pub fn resolve_ducking_track_indices(
    model: &Model,
    sequence: SequenceId,
    duck: &DuckingSpec,
) -> (Vec<usize>, Vec<usize>) {
    let symbols = SymbolMap::load(model);
    let rev_tracks = symbols.reverse_tracks();
    let roles = load_track_roles(model);

    let lanes: Vec<(usize, String, Option<String>, Option<TrackRole>)> = model
        .lanes
        .index()
        .of(sequence)
        .enumerate()
        .map(|(index, (lane_id, _))| {
            let id_str = lane_id.to_string();
            let sym = rev_tracks.get(&id_str).cloned();
            let role = roles.get(&id_str).copied();
            (index, id_str, sym, role)
        })
        .collect();

    let matches_list = |list: &[String], id_str: &str, sym: Option<&str>| -> bool {
        list.iter()
            .any(|wanted| wanted == id_str || sym.is_some_and(|s| s == wanted))
    };

    let speech_indices: Vec<usize> = if !duck.speech_tracks.is_empty() {
        lanes
            .iter()
            .filter(|(_, id, sym, _)| matches_list(&duck.speech_tracks, id, sym.as_deref()))
            .map(|(idx, ..)| *idx)
            .collect()
    } else {
        lanes
            .iter()
            .filter(|(_, _, _, role)| *role == Some(TrackRole::Speech))
            .map(|(idx, ..)| *idx)
            .collect()
    };

    let ducked_indices: Vec<usize> = if !duck.ducked_tracks.is_empty() {
        lanes
            .iter()
            .filter(|(idx, id, sym, _)| {
                !speech_indices.contains(idx)
                    && matches_list(&duck.ducked_tracks, id, sym.as_deref())
            })
            .map(|(idx, ..)| *idx)
            .collect()
    } else {
        let role_matched: Vec<usize> = lanes
            .iter()
            .filter(|(idx, _, _, role)| {
                !speech_indices.contains(idx)
                    && matches!(role, Some(TrackRole::Music | TrackRole::Ambience))
            })
            .map(|(idx, ..)| *idx)
            .collect();
        if !role_matched.is_empty() {
            role_matched
        } else {
            // Fallback when speech tracks were identified without music/ambience roles:
            // duck every audible non-speech track.
            lanes
                .iter()
                .filter(|(idx, ..)| !speech_indices.contains(idx))
                .map(|(idx, ..)| *idx)
                .collect()
        }
    };

    (speech_indices, ducked_indices)
}
