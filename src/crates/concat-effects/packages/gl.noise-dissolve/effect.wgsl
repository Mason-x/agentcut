// Adapted from gl-transitions@3.7.0 (NoiseDissolve)
struct GlUniforms {
    progress: f32,
    ratio: f32,
}

var<private> uniforms: GlUniforms;


fn random(st: ptr<function, vec2<f32>>) -> f32 {
    let _e18 = (*st);
    return fract((sin(dot(_e18, vec2<f32>(12.9898f, 78.233f))) * 43758.547f));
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
    var leftSide: vec4<f32>;
    var param: vec2<f32>;
    var rightSide: vec4<f32>;
    var param_1: vec2<f32>;
    var uvz: f32;
    var param_2: vec2<f32>;

    let _e24 = (*uv_2);
    param = _e24;
    let _e25 = getFromColor((&param));
    leftSide = _e25;
    let _e26 = (*uv_2);
    param_1 = _e26;
    let _e27 = getToColor((&param_1));
    rightSide = _e27;
    let _e28 = (*uv_2);
    param_2 = _e28;
    let _e29 = random((&param_2));
    let _e33 = uniforms.progress;
    uvz = step((0.001f + (0.998f * _e29)), _e33);
    let _e35 = leftSide;
    let _e36 = rightSide;
    let _e37 = uvz;
    return mix(_e35, _e36, vec4(_e37));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
