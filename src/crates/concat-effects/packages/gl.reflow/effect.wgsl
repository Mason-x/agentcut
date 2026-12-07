// Adapted from gl-transitions@3.7.0 (Reflow)
struct Params {
    lines: f32,
    paper: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    lines: i32,
    paper: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn getFromColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn getToColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn box(uv_2: ptr<function, vec2<f32>>, x0_: ptr<function, f32>, w: ptr<function, f32>, env: ptr<function, f32>, incoming: ptr<function, bool>) -> vec4<f32> {
    var n: f32;
    var row: f32;
    var line: f32;
    var yin: f32;
    var space: f32;
    var q: f32;
    var src: f32;
    var xin: f32;
    var s: vec2<f32>;
    var c: vec4<f32>;
    var local: vec4<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var lead: f32;
    var d: f32;
    var ink: f32;
    var inBox: f32;
    var below: f32;
    var local_1: f32;
    var bg: vec4<f32>;

    let _e50 = uniforms.lines;
    n = max(f32(_e50), 1f);
    let _e54 = (*uv_2)[1u];
    let _e56 = n;
    row = ((1f - _e54) * _e56);
    let _e58 = row;
    line = floor(_e58);
    let _e60 = row;
    let _e61 = line;
    yin = (_e60 - _e61);
    let _e63 = (*env);
    space = (0.04f * _e63);
    let _e65 = line;
    let _e66 = (*w);
    let _e69 = (*uv_2)[0u];
    let _e70 = (*x0_);
    let _e72 = (*w);
    q = ((_e65 * _e66) + clamp((_e69 - _e70), 0f, _e72));
    let _e75 = q;
    let _e76 = space;
    src = floor((_e75 / (1f + _e76)));
    let _e80 = q;
    let _e81 = src;
    let _e82 = space;
    xin = (_e80 - (_e81 * (1f + _e82)));
    let _e86 = xin;
    let _e87 = space;
    if (_e86 > (1f + (0.5f * _e87))) {
        let _e91 = src;
        src = (_e91 + 1f);
        let _e93 = space;
        let _e95 = xin;
        xin = (_e95 - (1f + _e93));
    }
    let _e97 = xin;
    let _e99 = src;
    let _e100 = yin;
    let _e102 = n;
    s = vec2<f32>(clamp(_e97, 0f, 1f), (1f - ((_e99 + _e100) / _e102)));
    let _e106 = (*incoming);
    if _e106 {
        let _e107 = s;
        param = _e107;
        let _e108 = getToColor((&param));
        local = _e108;
    } else {
        let _e109 = s;
        param_1 = _e109;
        let _e110 = getFromColor((&param_1));
        local = _e110;
    }
    let _e111 = local;
    c = _e111;
    let _e112 = (*env);
    lead = (0.06f * _e112);
    let _e114 = yin;
    let _e115 = yin;
    d = min(_e114, (1f - _e115));
    let _e118 = d;
    let _e119 = lead;
    let _e121 = n;
    ink = clamp((((_e118 - _e119) / (0.002f * _e121)) + 1f), 0f, 1f);
    let _e126 = xin;
    let _e127 = xin;
    let _e133 = ink;
    ink = (_e133 * clamp(((min(_e126, (1f - _e127)) / 0.002f) + 1f), 0f, 1f));
    let _e136 = (*uv_2)[0u];
    let _e137 = (*x0_);
    let _e139 = (*x0_);
    let _e140 = (*w);
    let _e143 = (*uv_2)[0u];
    inBox = clamp(((min((_e136 - _e137), ((_e139 + _e140) - _e143)) / 0.002f) + 1f), 0f, 1f);
    let _e149 = inBox;
    let _e150 = ink;
    ink = (_e150 * _e149);
    let _e152 = (*env);
    let _e154 = d;
    let _e159 = c;
    let _e161 = (_e159.xyz * (1f - ((0.2f * _e152) * (1f - smoothstep(0f, 0.2f, _e154)))));
    c[0u] = _e161.x;
    c[1u] = _e161.y;
    c[2u] = _e161.z;
    let _e168 = yin;
    if (_e168 < 0.5f) {
        let _e170 = yin;
        let _e171 = lead;
        local_1 = (_e170 + _e171);
    } else {
        let _e173 = yin;
        let _e174 = lead;
        local_1 = (_e173 - (1f - _e174));
    }
    let _e177 = local_1;
    below = _e177;
    let _e179 = uniforms.paper;
    bg = _e179;
    let _e180 = (*env);
    let _e182 = inBox;
    let _e184 = below;
    let _e187 = row;
    let _e190 = below;
    let _e196 = bg;
    let _e198 = (_e196.xyz * (1f - (((((0.3f * _e180) * _e182) * step(0f, _e184)) * step(0.5f, _e187)) * exp((-(_e190) / 0.04f)))));
    bg[0u] = _e198.x;
    bg[1u] = _e198.y;
    bg[2u] = _e198.z;
    let _e205 = bg;
    let _e206 = c;
    let _e207 = ink;
    return mix(_e205, _e206, vec4(_e207));
}

fn ease(x: ptr<function, f32>) -> f32 {
    var local_2: f32;

    let _e26 = (*x);
    if (_e26 < 0.5f) {
        let _e28 = (*x);
        let _e30 = (*x);
        let _e32 = (*x);
        local_2 = (((4f * _e28) * _e30) * _e32);
    } else {
        let _e34 = (*x);
        let _e37 = (*x);
        let _e40 = (*x);
        local_2 = (1f - (((4f * (1f - _e34)) * (1f - _e37)) * (1f - _e40)));
    }
    let _e44 = local_2;
    return _e44;
}

fn gl_transition(uv_3: ptr<function, vec2<f32>>) -> vec4<f32> {
    var w_1: f32;
    var param_2: f32;
    var env_1: f32;
    var g: f32;
    var local_3: vec4<f32>;
    var param_3: vec2<f32>;
    var param_4: f32;
    var param_5: f32;
    var param_6: f32;
    var param_7: bool;
    var param_8: vec2<f32>;
    var param_9: f32;
    var param_10: f32;
    var param_11: f32;
    var param_12: bool;

    let _e41 = uniforms.progress;
    param_2 = _e41;
    let _e42 = ease((&param_2));
    w_1 = (1f - _e42);
    let _e44 = w_1;
    let _e46 = w_1;
    env_1 = ((4f * _e44) * (1f - _e46));
    let _e49 = env_1;
    g = (0.012f * _e49);
    let _e52 = (*uv_3)[0u];
    let _e53 = w_1;
    if (_e52 < _e53) {
        let _e55 = w_1;
        let _e56 = g;
        let _e58 = (*uv_3);
        param_3 = _e58;
        param_4 = 0f;
        param_5 = (_e55 - _e56);
        let _e59 = env_1;
        param_6 = _e59;
        param_7 = false;
        let _e60 = box((&param_3), (&param_4), (&param_5), (&param_6), (&param_7));
        local_3 = _e60;
    } else {
        let _e61 = w_1;
        let _e62 = g;
        let _e64 = w_1;
        let _e66 = g;
        let _e68 = (*uv_3);
        param_8 = _e68;
        param_9 = (_e61 + _e62);
        param_10 = ((1f - _e64) - _e66);
        let _e69 = env_1;
        param_11 = _e69;
        param_12 = true;
        let _e70 = box((&param_8), (&param_9), (&param_10), (&param_11), (&param_12));
        local_3 = _e70;
    }
    let _e71 = local_3;
    return _e71;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.lines = i32(round(params.lines));
    uniforms.paper = params.paper;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
