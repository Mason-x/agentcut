// Adapted from gl-transitions@3.7.0 (ColorCoords)
struct GlUniforms {
    progress: f32,
    ratio: f32,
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
    var coordTo: vec4<f32>;
    var param: vec2<f32>;
    var coordFrom: vec4<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;

    let _e18 = (*uv_2);
    param = _e18;
    let _e19 = getToColor((&param));
    coordTo = _e19;
    let _e20 = (*uv_2);
    param_1 = _e20;
    let _e21 = getFromColor((&param_1));
    coordFrom = _e21;
    let _e22 = (*uv_2);
    let _e23 = coordTo;
    let _e26 = uniforms.progress;
    param_2 = mix(_e22, _e23.xy, vec2(_e26));
    let _e29 = getFromColor((&param_2));
    let _e30 = coordFrom;
    let _e32 = (*uv_2);
    let _e34 = uniforms.progress;
    param_3 = mix(_e30.xy, _e32, vec2(_e34));
    let _e37 = getToColor((&param_3));
    let _e39 = uniforms.progress;
    return mix(_e29, _e37, vec4(_e39));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
