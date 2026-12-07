// Adapted from gl-transitions@3.7.0 (DirectionalWipe)
struct Params {
    direction_x: f32,
    direction_y: f32,
    smoothness: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    direction: vec2<f32>,
    smoothness: f32,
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

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var v: vec2<f32>;
    var d: f32;
    var m: f32;
    var param: vec2<f32>;
    var param_1: vec2<f32>;

    let _e22 = uniforms.direction;
    v = normalize(_e22);
    let _e25 = v[0u];
    let _e28 = v[1u];
    let _e31 = v;
    v = (_e31 / vec2((abs(_e25) + abs(_e28))));
    let _e35 = v[0u];
    let _e38 = v[1u];
    d = ((_e35 * 0.5f) + (_e38 * 0.5f));
    let _e42 = uniforms.progress;
    let _e46 = uniforms.smoothness;
    let _e49 = v[0u];
    let _e51 = (*uv_2)[0u];
    let _e54 = v[1u];
    let _e56 = (*uv_2)[1u];
    let _e59 = d;
    let _e62 = uniforms.progress;
    let _e64 = uniforms.smoothness;
    m = ((1f - step(_e42, 0f)) * (1f - smoothstep(-(_e46), 0f, (((_e49 * _e51) + (_e54 * _e56)) - ((_e59 - 0.5f) + (_e62 * (1f + _e64)))))));
    let _e72 = (*uv_2);
    param = _e72;
    let _e73 = getFromColor((&param));
    let _e74 = (*uv_2);
    param_1 = _e74;
    let _e75 = getToColor((&param_1));
    let _e76 = m;
    return mix(_e73, _e75, vec4(_e76));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.direction = vec2<f32>(params.direction_x, params.direction_y);
    uniforms.smoothness = params.smoothness;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
