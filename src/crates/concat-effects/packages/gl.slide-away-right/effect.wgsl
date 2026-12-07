// Adapted from gl-transitions@3.7.0 (SlideAwayRight)
struct GlUniforms {
    progress: f32,
    ratio: f32,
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
    var newUV: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;

    let _e16 = (*uv_2);
    newUV = _e16;
    let _e18 = uniforms.progress;
    let _e20 = newUV[0u];
    newUV[0u] = (_e20 - _e18);
    let _e24 = (*uv_2)[0u];
    let _e26 = uniforms.progress;
    if (_e24 >= _e26) {
        let _e28 = newUV;
        param = _e28;
        let _e29 = getFromColor((&param));
        return _e29;
    }
    let _e30 = (*uv_2);
    param_1 = _e30;
    let _e31 = getFromColor((&param_1));
    let _e32 = (*uv_2);
    param_2 = _e32;
    let _e33 = getToColor((&param_2));
    let _e35 = uniforms.progress;
    return mix(_e31, _e33, vec4(_e35));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
