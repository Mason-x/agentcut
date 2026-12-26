// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 Jareer Abdullah

//! Sixteen-bit levels, into and out of swscale.
//!
//! A deep frame's white is 65535. swscale's is not: it gets from ten or
//! twelve bits to sixteen by shifting them up, so the white of a picture in
//! video range is 255 * 256 there, and that of one in full range its own
//! highest level shifted, 1023 * 64 at ten bits. Taken at its word a
//! ten-bit white is drawn a whole eight-bit level under an eight-bit one,
//! and handed ours it writes white three ten-bit levels over the top of
//! video range. Written and read back the two cancel, which is how they
//! hide. [`Gain`] is what each way has to be multiplied by.

use ffmpeg_the_third as ffmpeg;
use ffmpeg_the_third::format::Pixel;

/// What a row of sixteen-bit RGBA is multiplied by on its way between a
/// frame and swscale: its colour and its alpha, in 1/32768ths.
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub(crate) struct Gain {
    colour: u32,
    alpha: u32,
}

/// A gain of one.
const ONE: u32 = 1 << 15;

/// The gain that takes `from` to `to`, to the nearest.
const fn gain(from: u32, to: u32) -> u32 {
    (to * ONE + from / 2) / from
}

/// The white of video range in swscale's sixteen-bit RGB, at any depth.
const VIDEO_WHITE: u32 = 255 * 256;

impl Gain {
    /// For what swscale made of a picture stored as `format`, in full range
    /// or in video range. RGB it copies level for level, over all sixteen
    /// bits; grey has no range to it there, and alpha never has one.
    pub(crate) fn from_swscale(format: Pixel, full_range: bool) -> Self {
        let Some(descriptor) = format.descriptor() else {
            return Self {
                colour: ONE,
                alpha: ONE,
            };
        };
        // SAFETY: a descriptor points into libavutil's static table, and
        // every pixel format has at least one component.
        let (flags, components, depth) = unsafe {
            let raw = descriptor.as_ptr();
            ((*raw).flags, (*raw).nb_components, (*raw).comp[0].depth)
        };
        if flags & ffmpeg::sys::AV_PIX_FMT_FLAG_RGB as u64 != 0 {
            return Self {
                colour: ONE,
                alpha: ONE,
            };
        }
        let depth = depth.clamp(1, 16) as u32;
        let top = gain(((1 << depth) - 1) << (16 - depth), 65_535);
        let video = components >= 3 && !full_range;
        Self {
            colour: if video {
                gain(VIDEO_WHITE, 65_535)
            } else {
                top
            },
            alpha: top,
        }
    }

    /// For a frame about to be converted by swscale to YUV, in either
    /// range: the alpha it takes whole.
    pub(crate) const TO_SWSCALE: Self = Self {
        colour: gain(65_535, VIDEO_WHITE),
        alpha: ONE,
    };

    /// Copies `from`, whole little-endian RGBA pixels, over `to`, which is
    /// as long.
    pub(crate) fn copy(self, from: &[u8], to: &mut [u8]) {
        if self.colour == ONE && self.alpha == ONE {
            to.copy_from_slice(from);
            return;
        }
        let gains = [self.colour, self.colour, self.colour, self.alpha];
        for (to, from) in to.chunks_exact_mut(8).zip(from.chunks_exact(8)) {
            for (channel, gain) in gains.into_iter().enumerate() {
                let at = channel * 2;
                let level = u32::from(u16::from_le_bytes([from[at], from[at + 1]]));
                let level = ((level * gain + ONE / 2) / ONE).min(65_535) as u16;
                to[at..at + 2].copy_from_slice(&level.to_le_bytes());
            }
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    /// `level` in every channel, after `gain`.
    fn through(gain: Gain, level: u32) -> [u16; 4] {
        let from = (level as u16).to_le_bytes().repeat(4);
        let mut to = [0u8; 8];
        gain.copy(&from, &mut to);
        [0, 2, 4, 6].map(|at| u16::from_le_bytes([to[at], to[at + 1]]))
    }

    /// Each kind of source's own white, as swscale hands it over, comes out
    /// at 65535, and nothing wraps past it.
    #[test]
    fn a_sources_white_is_the_whole_of_sixteen_bits() {
        for (format, full_range, white) in [
            (Pixel::YUV420P10LE, false, 255 * 256),
            (Pixel::P010LE, false, 255 * 256),
            (Pixel::YUV444P12LE, false, 255 * 256),
            (Pixel::YUV420P, false, 255 * 256),
            (Pixel::YUV420P10LE, true, 1023 * 64),
            (Pixel::YUV444P12LE, true, 4095 * 16),
            (Pixel::YUV420P, true, 255 * 256),
            (Pixel::GRAY10LE, false, 1023 * 64),
            (Pixel::GRAY16LE, false, 65_535),
            (Pixel::GBRP10LE, true, 65_535),
            (Pixel::RGB48LE, false, 65_535),
        ] {
            let gain = Gain::from_swscale(format, full_range);
            let [r, g, b, _] = through(gain, white);
            for channel in [r, g, b] {
                assert!(channel >= 65_534, "{format:?} {full_range}: {channel}");
            }
            assert_eq!(through(gain, 65_535), [65_535; 4], "{format:?}");
            assert_eq!(through(gain, 0), [0; 4], "{format:?}");
        }
        // An opaque ProRes 4444 is opaque, at either of its depths.
        for (format, opaque) in [
            (Pixel::YUVA444P10LE, 1023 * 64),
            (Pixel::YUVA444P12LE, 4095 * 16),
        ] {
            let [.., alpha] = through(Gain::from_swscale(format, false), opaque);
            assert!(alpha >= 65_534, "{format:?}: {alpha}");
        }
    }

    /// The way out is the way in, undone, for the colour; the alpha goes as
    /// it is.
    #[test]
    fn the_two_ways_undo_each_other() {
        let back = Gain::from_swscale(Pixel::YUV420P10LE, false);
        assert_eq!(through(Gain::TO_SWSCALE, 65_535)[3], 65_535);
        for level in (0..=65_535).step_by(257) {
            let [out, .., alpha] = through(Gain::TO_SWSCALE, level);
            assert_eq!(u32::from(alpha), level);
            let [level_again, ..] = through(back, u32::from(out));
            assert!(
                u32::from(level_again).abs_diff(level) <= 2,
                "{level} came back as {level_again}"
            );
        }
    }
}
