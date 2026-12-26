// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 Jareer Abdullah

//! Ordinary footage's own way to RGBA: eight-bit 4:2:0 in video range, read
//! at the size it is stored at.
//!
//! Most footage is that, and an export is as fast as its footage is read.
//! swscale gets such a picture to the nearest level only the slow way, and
//! into a buffer that then has to be copied into the frame's. Here each
//! pixel is worked out once, where it stays. What comes out is the
//! filtergraph's picture to within a level: the same matrices, the same
//! place for the chroma, and every value rounded to the nearest.

use ffmpeg_the_third::color::{Range, Space};
use ffmpeg_the_third::format::Pixel;
use ffmpeg_the_third::util::frame::video::Video;

/// What each plane adds to a channel, as factors for [`times`]: they take
/// luma in 128ths of a step and chroma in 256ths to 32nds of a level. No
/// finer, so that every sum stays within sixteen bits and a processor can
/// work on eight pixels at once.
#[derive(Clone, Copy)]
pub(crate) struct Matrix {
    luma: i16,
    /// Cr, the only chroma red has.
    red: i16,
    /// Cb and Cr, both of which green loses.
    green: [i16; 2],
    /// Cb, the only chroma blue has.
    blue: i16,
}

/// The pixels worth a thread of their own: a quarter of a 4K picture.
const BAND: usize = 1920 * 1080;

impl Matrix {
    /// The matrix whose luma is made of this much red and this much blue.
    fn weighing(red: f64, blue: f64) -> Self {
        let green = 1.0 - red - blue;
        let luma = 255.0 / 219.0 * 32.0 * 65536.0 / 128.0;
        let chroma = 255.0 / 224.0 * 32.0 * 65536.0 / 256.0;
        let (cr, cb) = (chroma * 2.0 * (1.0 - red), chroma * 2.0 * (1.0 - blue));
        let factor = |value: f64| value.round() as i16;
        Self {
            luma: factor(luma),
            red: factor(cr),
            green: [factor(cb * blue / green), factor(cr * red / green)],
            blue: factor(cb),
        }
    }

    /// The matrix `picture` is read by, as swscale picks it: BT.601 where it
    /// names none. `None` for a picture that is not ordinary footage.
    pub(crate) fn of(picture: &Video) -> Option<Self> {
        let ordinary = picture.format() == Pixel::YUV420P
            && picture.color_range() != Range::JPEG
            // A picture stored bottom up counts its rows backwards, which
            // the wrapper takes for a very long row.
            && (0..3).all(|plane| picture.stride(plane) <= i32::MAX as usize);
        match picture.color_space() {
            _ if !ordinary => None,
            Space::BT709 => Some(Self::weighing(0.2126, 0.0722)),
            Space::BT470BG | Space::SMPTE170M | Space::Unspecified => {
                Some(Self::weighing(0.299, 0.114))
            }
            _ => None,
        }
    }

    /// `picture` as packed RGBA, opaque.
    pub(crate) fn rgba(self, picture: &Video) -> Vec<u8> {
        let (width, height) = (picture.width() as usize, picture.height() as usize);
        let bands = (width * height).div_ceil(BAND).max(1);
        let rows = height.div_ceil(bands).max(1);
        let mut pixels = vec![0; width * height * 4];
        std::thread::scope(|scope| {
            for (band, out) in pixels.chunks_mut((width * rows * 4).max(1)).enumerate() {
                let mut fill = move || self.fill(picture, band * rows, out);
                // This thread takes the last band itself.
                if (band + 1) * rows < height {
                    scope.spawn(fill);
                } else {
                    fill();
                }
            }
        });
        pixels
    }

    /// Fills `out` with the picture's rows from `top` on.
    fn fill(self, picture: &Video, top: usize, out: &mut [u8]) {
        let width = picture.width() as usize;
        let (across, down) = (
            picture.plane_width(1) as usize,
            picture.plane_height(1) as usize,
        );
        let row = |plane: usize, y: usize, wide: usize| {
            &picture.data(plane)[y * picture.stride(plane)..][..wide]
        };
        let mut mixed = vec![0; across + 2];
        let mut chroma = [vec![0; across * 2], vec![0; across * 2]];
        for (y, out) in (top..).zip(out.chunks_exact_mut(width * 4)) {
            // A sample of chroma lies in the middle of its four pixels: a
            // row of them is three parts the samples of its own and one part
            // those of the next on its side.
            let near = y / 2;
            let far = match y % 2 {
                0 => near.saturating_sub(1),
                _ => (near + 1).min(down - 1),
            };
            for (plane, chroma) in (1..).zip(&mut chroma) {
                mix(
                    row(plane, near, across),
                    row(plane, far, across),
                    &mut mixed,
                );
                widen(&mixed, chroma);
            }
            self.row(row(0, y, width), [&chroma[0], &chroma[1]], out);
        }
    }

    /// One row, from its luma and its chroma as [`widen`] leaves it.
    fn row(self, luma: &[u8], [cb, cr]: [&[i16]; 2], out: &mut [u8]) {
        // To the nearest: half a level on top, and the fraction dropped.
        let level = |sum: i16| ((sum + 16) >> 5).clamp(0, 255) as u16;
        let [green_cb, green_cr] = self.green;
        for (((out, y), cb), cr) in out.chunks_exact_mut(4).zip(luma).zip(cb).zip(cr) {
            let y = times((i16::from(*y) - 16) * 128, self.luma);
            let red = level(y + times(*cr, self.red));
            let green = level(y - times(*cb, green_cb) - times(*cr, green_cr));
            let blue = level(y + times(*cb, self.blue));
            // Two channels at a time, which the compiler makes better code of.
            let (first, last) = out.split_at_mut(2);
            first.copy_from_slice(&(red | green << 8).to_le_bytes());
            last.copy_from_slice(&(blue | 0xff00).to_le_bytes());
        }
    }
}

/// The upper half of a product: one instruction for eight of them.
fn times(value: i16, factor: i16) -> i16 {
    ((i32::from(value) * i32::from(factor)) >> 16) as i16
}

/// Three parts of one row of chroma and one of another, in quarters of a
/// step from grey, with the sample at each end repeated past it.
fn mix(near: &[u8], far: &[u8], out: &mut [i16]) {
    for ((out, near), far) in out[1..].iter_mut().zip(near).zip(far) {
        *out = i16::from(*near) * 3 + i16::from(*far) - 4 * 128;
    }
    out[0] = out[1];
    out[near.len() + 1] = out[near.len()];
}

/// The two pixels over each sample of a row [`mix`] has made, in 256ths of a
/// step: three parts that sample, and one part the next on the pixel's side.
fn widen(mixed: &[i16], out: &mut [i16]) {
    for (out, around) in out.chunks_exact_mut(2).zip(mixed.windows(3)) {
        let own = around[1] * 3;
        out[0] = (own + around[0]) * 16;
        out[1] = (own + around[2]) * 16;
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    /// The matrices ordinary footage names, and the red and blue in their
    /// luma.
    const MATRICES: [(Space, [f64; 2]); 4] = [
        (Space::BT709, [0.2126, 0.0722]),
        (Space::BT470BG, [0.299, 0.114]),
        (Space::SMPTE170M, [0.299, 0.114]),
        (Space::Unspecified, [0.299, 0.114]),
    ];

    /// Ordinary footage of this size, with `level` for the sample at a
    /// plane's column and row.
    fn footage(width: u32, height: u32, level: impl Fn(usize, usize, usize) -> u8) -> Video {
        let mut picture = Video::new(Pixel::YUV420P, width, height);
        for plane in 0..3 {
            let stride = picture.stride(plane);
            for (at, sample) in picture.data_mut(plane).iter_mut().enumerate() {
                *sample = level(plane, at % stride, at / stride);
            }
        }
        picture
    }

    /// The channels at a pixel, worked out in full.
    fn exact(picture: &Video, [red, blue]: [f64; 2], x: usize, y: usize) -> [f64; 3] {
        let sample = |plane: usize, x: f64, y: f64| {
            let x = x.clamp(0.0, f64::from(picture.plane_width(plane) - 1)) as usize;
            let y = y.clamp(0.0, f64::from(picture.plane_height(plane) - 1)) as usize;
            f64::from(picture.data(plane)[y * picture.stride(plane) + x])
        };
        let chroma = |plane: usize| {
            let (across, down) = ((x as f64 - 0.5) / 2.0, (y as f64 - 0.5) / 2.0);
            let (left, above) = (across.floor(), down.floor());
            let (right, below) = (across - left, down - above);
            let row =
                |y| sample(plane, left, y) * (1.0 - right) + sample(plane, left + 1.0, y) * right;
            (row(above) * (1.0 - below) + row(above + 1.0) * below - 128.0) / 224.0
        };
        let luma = (sample(0, x as f64, y as f64) - 16.0) / 219.0;
        let (cb, cr) = (chroma(1), chroma(2));
        let (r, b) = (
            luma + 2.0 * (1.0 - red) * cr,
            luma + 2.0 * (1.0 - blue) * cb,
        );
        let g = (luma - red * r - blue * b) / (1.0 - red - blue);
        [r, g, b].map(|channel| channel.clamp(0.0, 1.0) * 255.0)
    }

    /// Holds every pixel of `picture` to what it is worked out in full.
    fn check(picture: &Video, weights: [f64; 2]) {
        let (width, height) = (picture.width() as usize, picture.height() as usize);
        let pixels = Matrix::of(picture).expect("ordinary").rgba(picture);
        assert_eq!(pixels.len(), width * height * 4);
        for (at, pixel) in pixels.chunks_exact(4).enumerate() {
            let (x, y) = (at % width, at / width);
            for (got, want) in pixel.iter().zip(exact(picture, weights, x, y)) {
                // Two products lose up to a 32nd each.
                assert!(
                    (f64::from(*got) - want).abs() <= 0.5 + 2.0 / 32.0 + 0.01,
                    "{width}x{height} at {x},{y}: {want:.3} came out as {got}"
                );
            }
            assert_eq!(pixel[3], 255);
        }
    }

    /// Every step of luma under a spread of chroma, by each matrix, comes
    /// out at its nearest level.
    #[test]
    fn a_colour_comes_out_at_its_level() {
        for (space, weights) in MATRICES {
            for cb in (0..=255).step_by(15) {
                for cr in (0..=255).step_by(15) {
                    let mut picture = footage(256, 2, |plane, x, _| [x as u8, cb, cr][plane]);
                    picture.set_color_space(space);
                    check(&picture, weights);
                }
            }
        }
    }

    /// A grey is a grey: no channel rounds another way.
    #[test]
    fn a_grey_has_no_colour() {
        for (space, _) in MATRICES {
            let mut picture = footage(256, 2, |plane, x, _| if plane == 0 { x as u8 } else { 128 });
            picture.set_color_space(space);
            let pixels = Matrix::of(&picture).expect("ordinary").rgba(&picture);
            for [r, g, b, _] in pixels.as_chunks::<4>().0 {
                assert!(r == g && g == b, "{r} {g} {b}");
            }
        }
    }

    /// Chroma lands on the pixels it belongs to, to every edge and at odd
    /// sizes, and across the seams of a picture done in bands.
    #[test]
    fn chroma_lands_where_it_lies() {
        let noise = |plane: usize, x: usize, y: usize| {
            let mixed = (plane + 1) * 7_919 + x * 104_729 + y * 1_299_709;
            (mixed.wrapping_mul(0x9e37_79b9) >> 16) as u8
        };
        for (width, height) in [(1, 1), (2, 2), (37, 23), (64, 36), (1920, 1201)] {
            let mut picture = footage(width, height, noise);
            picture.set_color_space(Space::BT709);
            check(&picture, MATRICES[0].1);
        }
    }

    /// Everything else is left to the graph.
    #[test]
    fn only_ordinary_footage_is_read_here() {
        let mut picture = footage(16, 16, |_, _, _| 128);
        assert!(Matrix::of(&picture).is_some());
        picture.set_color_range(Range::JPEG);
        assert!(Matrix::of(&picture).is_none(), "full range");
        picture.set_color_range(Range::MPEG);
        assert!(Matrix::of(&picture).is_some());
        picture.set_color_space(Space::BT2020NCL);
        assert!(Matrix::of(&picture).is_none(), "another matrix");
        for format in [Pixel::YUV422P, Pixel::NV12, Pixel::YUV420P10LE] {
            assert!(Matrix::of(&Video::new(format, 16, 16)).is_none());
        }
    }
}
