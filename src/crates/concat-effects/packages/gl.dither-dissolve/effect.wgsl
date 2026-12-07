// Adapted from gl-transitions@3.7.0 (DitherDissolve)
struct Params {
    dot_size: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    dotSize: f32,
}

var<private> uniforms: GlUniforms;


fn getToColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn getFromColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn bayer(c: ptr<function, vec2<f32>>) -> f32 {
    var v: f32;
    var scale: f32;
    var i: i32;
    var bit: vec2<f32>;

    v = 0f;
    scale = 16f;
    i = 0i;
    loop {
        let _e24 = i;
        if (_e24 < 3i) {
            let _e26 = (*c);
            let _e27 = floor(_e26);
            let _e28 = vec2(2f);
            bit = (_e27 - (floor((_e27 / _e28)) * _e28));
            let _e33 = scale;
            let _e35 = bit[0u];
            let _e37 = bit[1u];
            let _e42 = bit[1u];
            let _e45 = v;
            v = (_e45 + (_e33 * ((2f * abs((_e35 - _e37))) + _e42)));
            let _e47 = (*c);
            (*c) = (_e47 * 0.5f);
            let _e49 = scale;
            scale = (_e49 * 0.25f);
            continue;
        } else {
            break;
        }
        continuing {
            let _e51 = i;
            i = (_e51 + 1i);
        }
    }
    let _e53 = v;
    return ((_e53 + 0.5f) / 64f);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var cell: vec2<f32>;
    var param: vec2<f32>;
    var local: vec4<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;

    let _e25 = (*uv_2);
    let _e27 = uniforms.ratio;
    let _e31 = uniforms.dotSize;
    cell = floor(((_e25 * vec2<f32>(_e27, 1f)) / vec2(_e31)));
    let _e36 = uniforms.progress;
    let _e37 = cell;
    param = _e37;
    let _e38 = bayer((&param));
    if (_e36 < _e38) {
        let _e40 = (*uv_2);
        param_1 = _e40;
        let _e41 = getFromColor((&param_1));
        local = _e41;
    } else {
        let _e42 = (*uv_2);
        param_2 = _e42;
        let _e43 = getToColor((&param_2));
        local = _e43;
    }
    let _e44 = local;
    return _e44;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.dotSize = params.dot_size;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
