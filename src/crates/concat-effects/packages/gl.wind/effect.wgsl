// Adapted from gl-transitions@3.7.0 (Wind)
struct Params {
    size: f32,
    reversed: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    size: f32,
    reversed: i32,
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

fn rand(co: ptr<function, vec2<f32>>) -> f32 {
    let _e18 = (*co);
    return fract((sin(dot(_e18, vec2<f32>(12.9898f, 78.233f))) * 43758.547f));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var x: f32;
    var local: f32;
    var r: f32;
    var param: vec2<f32>;
    var m: f32;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;

    let _e26 = uniforms.reversed;
    if (_e26 != 0i) {
        let _e29 = (*uv_2)[0u];
        local = (1f - _e29);
    } else {
        let _e32 = (*uv_2)[0u];
        local = _e32;
    }
    let _e33 = local;
    x = _e33;
    let _e35 = (*uv_2)[1u];
    param = vec2<f32>(0f, _e35);
    let _e37 = rand((&param));
    r = _e37;
    let _e39 = uniforms.size;
    let _e41 = x;
    let _e43 = uniforms.size;
    let _e47 = uniforms.size;
    let _e48 = r;
    let _e52 = uniforms.progress;
    let _e54 = uniforms.size;
    m = smoothstep(0f, -(_e39), (((_e41 * (1f - _e43)) + (_e47 * _e48)) - (_e52 * (1f + _e54))));
    let _e59 = (*uv_2);
    param_1 = _e59;
    let _e60 = getFromColor((&param_1));
    let _e61 = (*uv_2);
    param_2 = _e61;
    let _e62 = getToColor((&param_2));
    let _e63 = m;
    return mix(_e60, _e62, vec4(_e63));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.size = params.size;
    uniforms.reversed = select(0i, 1i, params.reversed >= 0.5);
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
