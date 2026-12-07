// Adapted from gl-transitions@3.7.0 (MultiplyBlend)
struct GlUniforms {
    progress: f32,
    ratio: f32,
}

var<private> uniforms: GlUniforms;


fn blend(a: ptr<function, vec4<f32>>, b: ptr<function, vec4<f32>>) -> vec4<f32> {
    let _e15 = (*a);
    let _e16 = (*b);
    return (_e15 * _e16);
}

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
    var blended: vec4<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec4<f32>;
    var param_3: vec4<f32>;
    var param_4: vec2<f32>;
    var param_5: vec2<f32>;

    let _e21 = (*uv_2);
    param = _e21;
    let _e22 = getFromColor((&param));
    let _e23 = (*uv_2);
    param_1 = _e23;
    let _e24 = getToColor((&param_1));
    param_2 = _e22;
    param_3 = _e24;
    let _e25 = blend((&param_2), (&param_3));
    blended = _e25;
    let _e27 = uniforms.progress;
    if (_e27 < 0.5f) {
        let _e29 = (*uv_2);
        param_4 = _e29;
        let _e30 = getFromColor((&param_4));
        let _e31 = blended;
        let _e33 = uniforms.progress;
        return mix(_e30, _e31, vec4((2f * _e33)));
    } else {
        let _e37 = blended;
        let _e38 = (*uv_2);
        param_5 = _e38;
        let _e39 = getToColor((&param_5));
        let _e41 = uniforms.progress;
        return mix(_e37, _e39, vec4(((2f * _e41) - 1f)));
    }
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
