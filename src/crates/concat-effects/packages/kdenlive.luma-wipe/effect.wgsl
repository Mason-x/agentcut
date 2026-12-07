// SPDX-License-Identifier: AGPL-3.0-or-later
// Luma map atlas: CC0-1.0 Massimo Stella (KDE Kdenlive data/lumas/HD)

struct Params {
    luma: f32,
    softness: f32,
    invert: f32,
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    let p = clamp(progress, 0.0, 1.0);
    let slices = 18.0;
    let idx = clamp(round(params.luma), 0.0, slices - 1.0);
    let slice_h = 144.0;
    let half_texel = 0.5 / slice_h;
    let local_y = clamp(uv.y, half_texel, 1.0 - half_texel);
    let atlas_uv = vec2<f32>(clamp(uv.x, 0.0, 1.0), (idx + local_y) / slices);
    var m = luma_at(atlas_uv);
    if (params.invert >= 0.5) {
        m = 1.0 - m;
    }
    let soft = clamp(params.softness, 0.0, 0.5);
    let edge = mix(-soft, 1.0 + soft, p);
    var w: f32;
    if (soft <= 1e-4) {
        w = select(0.0, 1.0, m < p);
    } else {
        w = 1.0 - smoothstep(edge - soft, edge + soft, m);
    }
    w = select(w, 0.0, p <= 0.0);
    w = select(w, 1.0, p >= 1.0);
    return mix(from_at(uv), to_at(uv), w);
}
