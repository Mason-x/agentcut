// Adapted from gl-transitions@3.7.0 (ClockWipe)
struct Params {
    starting_angle: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    startingAngle: f32,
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
    var offset: f32;
    var angle: f32;
    var normalizedAngle: f32;
    var param: vec2<f32>;
    var param_1: vec2<f32>;

    let _e23 = uniforms.startingAngle;
    offset = ((_e23 * 3.1415927f) / 180f);
    let _e27 = (*uv_2)[1u];
    let _e30 = (*uv_2)[0u];
    let _e33 = offset;
    angle = (atan2((_e27 - 0.5f), (_e30 - 0.5f)) + _e33);
    let _e35 = angle;
    normalizedAngle = ((_e35 + 3.1415927f) / 6.2831855f);
    let _e38 = normalizedAngle;
    let _e39 = normalizedAngle;
    normalizedAngle = (_e38 - floor(_e39));
    let _e42 = (*uv_2);
    param = _e42;
    let _e43 = getFromColor((&param));
    let _e44 = (*uv_2);
    param_1 = _e44;
    let _e45 = getToColor((&param_1));
    let _e46 = normalizedAngle;
    let _e48 = uniforms.progress;
    return mix(_e43, _e45, vec4(step(_e46, _e48)));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.startingAngle = params.starting_angle;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
