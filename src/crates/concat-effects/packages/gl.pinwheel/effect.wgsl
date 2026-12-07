// Adapted from gl-transitions@3.7.0 (Pinwheel)
struct Params {
    speed: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    speed: f32,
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
    var p: vec2<f32>;
    var circPos: f32;
    var modPos: f32;
    var signed: f32;
    var param: vec2<f32>;
    var param_1: vec2<f32>;

    let _e24 = (*uv_2);
    p = (_e24 / vec2<f32>(1f, 1f));
    let _e27 = p[1u];
    let _e30 = p[0u];
    let _e34 = uniforms.progress;
    let _e36 = uniforms.speed;
    circPos = (atan2((_e27 - 0.5f), (_e30 - 0.5f)) + (_e34 * _e36));
    let _e39 = circPos;
    modPos = (_e39 - (floor((_e39 / 0.785375f)) * 0.785375f));
    let _e45 = uniforms.progress;
    let _e48 = modPos;
    signed = sign((((_e45 * 0.795375f) - 0.01f) - _e48));
    let _e51 = p;
    param = _e51;
    let _e52 = getToColor((&param));
    let _e53 = p;
    param_1 = _e53;
    let _e54 = getFromColor((&param_1));
    let _e55 = signed;
    return mix(_e52, _e54, vec4(step(_e55, 0.5f)));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.speed = params.speed;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
