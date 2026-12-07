// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 agentcut contributors

//! Persistent mapping between agent-authored symbolic names and internal
//! Concat document ids, stored in `Model::residual` so upstream Concat files,
//! saves, and undo/redo preserve it untouched.

use std::collections::BTreeMap;

use concat_doc::model::{Model, Raw, Residual};
use serde::{Deserialize, Serialize};

/// Residual field key on the root document holding the symbol map JSON.
pub const SYMBOLS_RESIDUAL_KEY: &str = "agentcutSpecSymbols";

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
