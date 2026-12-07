// Adapted from gl-transitions@3.7.0 (DirectionalEased)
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
    var easing: f32;
    var p: vec2<f32>;
    var f: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;

    let _e20 = uniforms.progress;
    let _e23 = uniforms.progress;
    easing = sqrt(((2f - _e20) * _e23));
    let _e26 = (*uv_2);
    let _e27 = easing;
    let _e29 = uniforms.direction;
    p = (_e26 + (sign(_e29) * _e27));
    let _e33 = p;
    f = fract(_e33);
    let _e35 = f;
    param = _e35;
    let _e36 = getToColor((&param));
    let _e37 = f;
    param_1 = _e37;
    let _e38 = getFromColor((&param_1));
    let _e40 = p[1u];
    let _e43 = p[1u];
    let _e47 = p[0u];
    let _e51 = p[0u];
    return mix(_e36, _e38, vec4((((step(0f, _e40) * step(_e43, 1f)) * step(0f, _e47)) * step(_e51, 1f))));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.direction = vec2<f32>(params.direction_x, params.direction_y);
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
