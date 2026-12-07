// Adapted from gl-transitions@3.7.0 (FlowerWipe)
struct Params {
    segments: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    segments: i32,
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
    var angle: f32;
    var normalized: f32;
    var radius: f32;
    var difference: f32;
    var param: vec2<f32>;
    var param_1: vec2<f32>;

    let _e26 = (*uv_2)[1u];
    let _e29 = (*uv_2)[0u];
    angle = (atan2((_e26 - 0.5f), (_e29 - 0.5f)) - 1.5707964f);
    let _e33 = angle;
    normalized = ((_e33 + 4.712389f) * 6.2831855f);
    let _e37 = uniforms.segments;
    let _e39 = angle;
    radius = ((cos((f32(_e37) * _e39)) + 4f) / 4f);
    let _e44 = (*uv_2);
    difference = length((_e44 - vec2<f32>(0.5f, 0.5f)));
    let _e47 = difference;
    let _e48 = radius;
    let _e50 = uniforms.progress;
    if (_e47 > (_e48 * _e50)) {
        let _e53 = (*uv_2);
        param = _e53;
        let _e54 = getFromColor((&param));
        return _e54;
    } else {
        let _e55 = (*uv_2);
        param_1 = _e55;
        let _e56 = getToColor((&param_1));
        return _e56;
    }
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.segments = i32(round(params.segments));
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
