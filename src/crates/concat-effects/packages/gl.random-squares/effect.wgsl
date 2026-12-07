// Adapted from gl-transitions@3.7.0 (RandomSquares)
struct Params {
    size_x: f32,
    size_y: f32,
    smoothness: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    size: vec2<i32>,
    smoothness: f32,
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

fn rand(co: ptr<function, vec2<f32>>) -> f32 {
    let _e18 = (*co);
    return fract((sin(dot(_e18, vec2<f32>(12.9898f, 78.233f))) * 43758.547f));
}

fn gl_transition(p: ptr<function, vec2<f32>>) -> vec4<f32> {
    var r: f32;
    var param: vec2<f32>;
    var m: f32;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;

    let _e24 = uniforms.size;
    let _e26 = (*p);
    param = floor((vec2<f32>(_e24) * _e26));
    let _e29 = rand((&param));
    r = _e29;
    let _e31 = uniforms.smoothness;
    let _e33 = r;
    let _e35 = uniforms.progress;
    let _e37 = uniforms.smoothness;
    m = smoothstep(0f, -(_e31), (_e33 - (_e35 * (1f + _e37))));
    let _e42 = (*p);
    param_1 = _e42;
    let _e43 = getFromColor((&param_1));
    let _e44 = (*p);
    param_2 = _e44;
    let _e45 = getToColor((&param_2));
    let _e46 = m;
    return mix(_e43, _e45, vec4(_e46));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.size = vec2<i32>(i32(round(params.size_x)), i32(round(params.size_y)));
    uniforms.smoothness = params.smoothness;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
