// Adapted from gl-transitions@3.7.0 (CrossWarp)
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

fn gl_transition(p: ptr<function, vec2<f32>>) -> vec4<f32> {
    var x: f32;
    var param: vec2<f32>;
    var param_1: vec2<f32>;

    let _e18 = uniforms.progress;
    x = _e18;
    let _e19 = x;
    let _e22 = (*p)[0u];
    x = smoothstep(0f, 1f, (((_e19 * 2f) + _e22) - 1f));
    let _e26 = (*p);
    let _e29 = x;
    param = (((_e26 - vec2(0.5f)) * (1f - _e29)) + vec2(0.5f));
    let _e34 = getFromColor((&param));
    let _e35 = (*p);
    let _e38 = x;
    param_1 = (((_e35 - vec2(0.5f)) * _e38) + vec2(0.5f));
    let _e42 = getToColor((&param_1));
    let _e43 = x;
    return mix(_e34, _e42, vec4(_e43));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
