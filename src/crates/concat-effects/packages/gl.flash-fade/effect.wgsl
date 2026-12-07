// Adapted from gl-transitions@3.7.0 (FlashFade)
struct Params {
    color: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    color: vec3<f32>,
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

    let _e15 = (*uv_2);
    param = _e15;
    let _e16 = getFromColor((&param));
    let _e18 = uniforms.progress;
    let _e20 = uniforms.color;
    let _e21 = (_e20 * _e18);
    let _e27 = (*uv_2);
    param_1 = _e27;
    let _e28 = getToColor((&param_1));
    let _e30 = uniforms.progress;
    let _e33 = uniforms.color;
    let _e34 = (_e33 * (1f - _e30));
    let _e41 = uniforms.progress;
    return mix((_e16 + vec4<f32>(_e21.x, _e21.y, _e21.z, 0f)), (_e28 + vec4<f32>(_e34.x, _e34.y, _e34.z, 0f)), vec4(_e41));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.color = params.color.rgb;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
