// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 agentcut contributors

//! Deterministic seeding utilities for agentcut.

/// Deterministic 64-bit SplitMix64 PRNG.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct SplitMix64 {
    state: u64,
}

impl SplitMix64 {
    /// Creates a generator initialized with `seed`.
    pub const fn new(seed: u64) -> Self {
        Self { state: seed }
    }

    /// Advances the state and returns the next pseudo-random `u64`.
    pub fn next_u64(&mut self) -> u64 {
        self.state = self.state.wrapping_add(0x9e37_79b9_7f4a_7c15);
        let mut z = self.state;
        z = (z ^ (z >> 30)).wrapping_mul(0xbf58_476d_1ce4_e5b9);
        z = (z ^ (z >> 27)).wrapping_mul(0x94d0_49bb_1331_11eb);
        z ^ (z >> 31)
    }

    /// Returns a deterministic uniform `f64` in `[0.0, 1.0)`.
    pub fn next_f64(&mut self) -> f64 {
        let bits = self.next_u64() >> 11;
        (bits as f64) * (1.0 / ((1u64 << 53) as f64))
    }
}

/// Converts a 64-bit timeline seed into a finite `f32` uniform value for GPU
/// shaders (`frame.seed`).
///
/// - `seed == 0` maps strictly to `0.0_f32` so shaders without a seed produce
///   bit-identical output to upstream Concat.
/// - Non-zero seeds mix all 64 bits via SplitMix64 into a distinct, normal,
///   finite value in `[1.0, 2.0)` with 23 bits of mantissa entropy.
pub fn seed_to_f32(seed: u64) -> f32 {
    if seed == 0 {
        return 0.0;
    }
    let mixed = SplitMix64::new(seed).next_u64();
    let mantissa = ((mixed >> 41) as u32) | 1; // 23 bits, guaranteed non-zero
    1.0 + (mantissa as f32) / 8_388_608.0
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn zero_seed_is_exact_zero_and_nonzero_seeds_are_distinct_and_stable() {
        assert_eq!(seed_to_f32(0), 0.0);
        assert_eq!(seed_to_f32(0).to_bits(), 0);
        let a = seed_to_f32(42);
        let b = seed_to_f32(42);
        let c = seed_to_f32(43);
        assert_eq!(a.to_bits(), b.to_bits());
        assert_ne!(a.to_bits(), c.to_bits());
        assert!(a.is_finite() && (1.0..2.0).contains(&a));
        assert!(c.is_finite() && (1.0..2.0).contains(&c));
    }
}
