// Adapted from gl-transitions@3.7.0 (HorizontalOpen)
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
    var regress: f32;
    var s: f32;
    var param: vec2<f32>;
    var param_1: vec2<f32>;

    let _e19 = uniforms.progress;
    regress = (1f - _e19);
    let _e22 = (*uv_2)[1u];
    let _e24 = regress;
    let _e29 = regress;
    s = ((2f - abs(((_e22 - 0.5f) / (_e24 - 1f)))) - (2f * _e29));
    let _e32 = (*uv_2);
    param = _e32;
    let _e33 = getFromColor((&param));
    let _e34 = (*uv_2);
    param_1 = _e34;
    let _e35 = getToColor((&param_1));
    let _e36 = s;
    return mix(_e33, _e35, vec4(smoothstep(0f, 0.5f, _e36)));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
