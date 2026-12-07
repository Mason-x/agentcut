// Adapted from gl-transitions@3.7.0 (Overexposure)
struct Params {
    strength: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    strength: f32,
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
    var from_: vec4<f32>;
    var param: vec2<f32>;
    var to: vec4<f32>;
    var param_1: vec2<f32>;
    var from_m: f32;
    var to_m: f32;

    let _e22 = (*uv_2);
    param = _e22;
    let _e23 = getFromColor((&param));
    from_ = _e23;
    let _e24 = (*uv_2);
    param_1 = _e24;
    let _e25 = getToColor((&param_1));
    to = _e25;
    let _e27 = uniforms.progress;
    let _e30 = uniforms.progress;
    let _e34 = uniforms.strength;
    from_m = ((1f - _e27) + (sin((3.1415927f * _e30)) * _e34));
    let _e38 = uniforms.progress;
    let _e40 = uniforms.progress;
    let _e44 = uniforms.strength;
    to_m = (_e38 + (sin((3.1415927f * _e40)) * _e44));
    let _e48 = from_[0u];
    let _e50 = from_[3u];
    let _e52 = from_m;
    let _e55 = to[0u];
    let _e57 = to[3u];
    let _e59 = to_m;
    let _e63 = from_[1u];
    let _e65 = from_[3u];
    let _e67 = from_m;
    let _e70 = to[1u];
    let _e72 = to[3u];
    let _e74 = to_m;
    let _e78 = from_[2u];
    let _e80 = from_[3u];
    let _e82 = from_m;
    let _e85 = to[2u];
    let _e87 = to[3u];
    let _e89 = to_m;
    let _e93 = from_[3u];
    let _e95 = to[3u];
    let _e97 = uniforms.progress;
    return vec4<f32>((((_e48 * _e50) * _e52) + ((_e55 * _e57) * _e59)), (((_e63 * _e65) * _e67) + ((_e70 * _e72) * _e74)), (((_e78 * _e80) * _e82) + ((_e85 * _e87) * _e89)), mix(_e93, _e95, _e97));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.strength = params.strength;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
