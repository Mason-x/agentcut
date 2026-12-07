// Adapted from gl-transitions@3.7.0 (Ripple)
struct Params {
    amplitude: f32,
    speed: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    amplitude: f32,
    speed: f32,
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
    var dir: vec2<f32>;
    var dist: f32;
    var offset: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;

    let _e23 = (*uv_2);
    dir = (_e23 - vec2<f32>(0.5f, 0.5f));
    let _e25 = dir;
    dist = length(_e25);
    let _e27 = dir;
    let _e29 = uniforms.progress;
    let _e30 = dist;
    let _e33 = uniforms.amplitude;
    let _e36 = uniforms.progress;
    let _e38 = uniforms.speed;
    let _e47 = uniforms.progress;
    offset = (((_e27 * (sin((((_e29 * _e30) * _e33) - (_e36 * _e38))) + 0.5f)) / vec2(30f)) * _e47);
    let _e49 = (*uv_2);
    let _e50 = offset;
    param = (_e49 + _e50);
    let _e52 = getFromColor((&param));
    let _e53 = (*uv_2);
    param_1 = _e53;
    let _e54 = getToColor((&param_1));
    let _e56 = uniforms.progress;
    return mix(_e52, _e54, vec4(smoothstep(0.2f, 1f, _e56)));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.amplitude = params.amplitude;
    uniforms.speed = params.speed;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
