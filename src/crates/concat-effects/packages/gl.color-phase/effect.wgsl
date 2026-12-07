// Adapted from gl-transitions@3.7.0 (ColorPhase)
struct Params {
    from_step_x: f32,
    from_step_y: f32,
    from_step_z: f32,
    from_step_w: f32,
    to_step_x: f32,
    to_step_y: f32,
    to_step_z: f32,
    to_step_w: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    fromStep: vec4<f32>,
    toStep: vec4<f32>,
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
    var a: vec4<f32>;
    var param: vec2<f32>;
    var b: vec4<f32>;
    var param_1: vec2<f32>;

    let _e18 = (*uv_2);
    param = _e18;
    let _e19 = getFromColor((&param));
    a = _e19;
    let _e20 = (*uv_2);
    param_1 = _e20;
    let _e21 = getToColor((&param_1));
    b = _e21;
    let _e22 = a;
    let _e23 = b;
    let _e25 = uniforms.fromStep;
    let _e27 = uniforms.toStep;
    let _e29 = uniforms.progress;
    return mix(_e22, _e23, smoothstep(_e25, _e27, vec4(_e29)));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.fromStep = vec4<f32>(params.from_step_x, params.from_step_y, params.from_step_z, params.from_step_w);
    uniforms.toStep = vec4<f32>(params.to_step_x, params.to_step_y, params.to_step_z, params.to_step_w);
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
