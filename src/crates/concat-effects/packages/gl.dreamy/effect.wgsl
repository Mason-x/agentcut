// Adapted from gl-transitions@3.7.0 (Dreamy)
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

fn offset(progress: ptr<function, f32>, x: ptr<function, f32>, theta: ptr<function, f32>) -> vec2<f32> {
    var phase: f32;
    var shifty: f32;

    let _e19 = (*progress);
    let _e20 = (*progress);
    let _e22 = (*progress);
    let _e24 = (*theta);
    phase = (((_e19 * _e20) + _e22) + _e24);
    let _e26 = (*progress);
    let _e28 = (*progress);
    let _e29 = (*x);
    shifty = ((0.03f * _e26) * cos((10f * (_e28 + _e29))));
    let _e34 = shifty;
    return vec2<f32>(0f, _e34);
}

fn gl_transition(p: ptr<function, vec2<f32>>) -> vec4<f32> {
    var param: f32;
    var param_1: f32;
    var param_2: f32;
    var param_3: vec2<f32>;
    var param_4: f32;
    var param_5: f32;
    var param_6: f32;
    var param_7: vec2<f32>;

    let _e23 = (*p);
    let _e25 = uniforms.progress;
    param = _e25;
    let _e27 = (*p)[0u];
    param_1 = _e27;
    param_2 = 0f;
    let _e28 = offset((&param), (&param_1), (&param_2));
    param_3 = (_e23 + _e28);
    let _e30 = getFromColor((&param_3));
    let _e31 = (*p);
    let _e33 = uniforms.progress;
    param_4 = (1f - _e33);
    let _e36 = (*p)[0u];
    param_5 = _e36;
    param_6 = 3.14f;
    let _e37 = offset((&param_4), (&param_5), (&param_6));
    param_7 = (_e31 + _e37);
    let _e39 = getToColor((&param_7));
    let _e41 = uniforms.progress;
    return mix(_e30, _e39, vec4(_e41));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
