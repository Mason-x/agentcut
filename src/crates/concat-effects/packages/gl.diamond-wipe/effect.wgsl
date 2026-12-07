// Adapted from gl-transitions@3.7.0 (DiamondWipe)
struct Params {
    center_x: f32,
    center_y: f32,
    smoothness: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    center: vec2<f32>,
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

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var d: vec2<f32>;
    var far: vec2<f32>;
    var dist: f32;
    var s: f32;
    var m: f32;
    var param: vec2<f32>;
    var param_1: vec2<f32>;

    let _e23 = (*uv_2);
    let _e25 = uniforms.center;
    let _e29 = uniforms.ratio;
    d = (abs((_e23 - _e25)) * vec2<f32>(_e29, 1f));
    let _e33 = uniforms.center;
    let _e35 = uniforms.center;
    let _e40 = uniforms.ratio;
    far = (max(_e33, (vec2(1f) - _e35)) * vec2<f32>(_e40, 1f));
    let _e44 = d[0u];
    let _e46 = d[1u];
    let _e49 = far[0u];
    let _e51 = far[1u];
    dist = ((_e44 + _e46) / (_e49 + _e51));
    let _e55 = uniforms.smoothness;
    s = max(_e55, 0.001f);
    let _e57 = s;
    let _e59 = uniforms.progress;
    let _e60 = s;
    let _e63 = dist;
    m = smoothstep(0f, _e57, ((_e59 * (1f + _e60)) - _e63));
    let _e66 = (*uv_2);
    param = _e66;
    let _e67 = getFromColor((&param));
    let _e68 = (*uv_2);
    param_1 = _e68;
    let _e69 = getToColor((&param_1));
    let _e70 = m;
    return mix(_e67, _e69, vec4(_e70));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.center = vec2<f32>(params.center_x, params.center_y);
    uniforms.smoothness = params.smoothness;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
