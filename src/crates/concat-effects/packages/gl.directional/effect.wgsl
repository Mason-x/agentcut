// Adapted from gl-transitions@3.7.0 (Directional)
struct Params {
    direction_x: f32,
    direction_y: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    direction: vec2<f32>,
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

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p: vec2<f32>;
    var f: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;

    let _e17 = (*uv_2);
    let _e19 = uniforms.progress;
    let _e21 = uniforms.direction;
    p = (_e17 + (sign(_e21) * _e19));
    let _e25 = p;
    f = fract(_e25);
    let _e27 = f;
    param = _e27;
    let _e28 = getToColor((&param));
    let _e29 = f;
    param_1 = _e29;
    let _e30 = getFromColor((&param_1));
    let _e32 = p[1u];
    let _e35 = p[1u];
    let _e39 = p[0u];
    let _e43 = p[0u];
    return mix(_e28, _e30, vec4((((step(0f, _e32) * step(_e35, 1f)) * step(0f, _e39)) * step(_e43, 1f))));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.direction = vec2<f32>(params.direction_x, params.direction_y);
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
