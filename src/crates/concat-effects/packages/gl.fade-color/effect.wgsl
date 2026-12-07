// Adapted from gl-transitions@3.7.0 (FadeColor)
struct Params {
    color: vec4<f32>,
    color_phase: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    color: vec4<f32>,
    colorPhase: f32,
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
    var param: vec2<f32>;
    var param_1: vec2<f32>;

    let _e17 = uniforms.color;
    let _e18 = (*uv_2);
    param = _e18;
    let _e19 = getFromColor((&param));
    let _e21 = uniforms.colorPhase;
    let _e24 = uniforms.progress;
    let _e29 = uniforms.color;
    let _e30 = (*uv_2);
    param_1 = _e30;
    let _e31 = getToColor((&param_1));
    let _e33 = uniforms.colorPhase;
    let _e35 = uniforms.progress;
    let _e40 = uniforms.progress;
    return mix(mix(_e17, _e19, vec4(smoothstep((1f - _e21), 0f, _e24))), mix(_e29, _e31, vec4(smoothstep(_e33, 1f, _e35))), vec4(_e40));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.color = params.color;
    uniforms.colorPhase = params.color_phase;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
