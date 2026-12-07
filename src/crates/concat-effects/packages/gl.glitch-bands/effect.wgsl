// Adapted from gl-transitions@3.7.0 (GlitchBands)
struct Params {
    ampx: f32,
    ampy: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    ampx: f32,
    ampy: f32,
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
    var from_: vec4<f32>;
    var param: vec2<f32>;
    var to: vec4<f32>;
    var param_1: vec2<f32>;
    var r: f32;
    var g: f32;
    var b: f32;
    var sphere: f32;
    var spiralX: f32;
    var spiralY: f32;
    var st: vec2<f32>;
    var diff: vec2<f32>;
    var param_2: vec2<f32>;

    let _e29 = (*uv_2);
    param = _e29;
    let _e30 = getFromColor((&param));
    from_ = _e30;
    let _e31 = (*uv_2);
    param_1 = _e31;
    let _e32 = getToColor((&param_1));
    to = _e32;
    let _e34 = from_[0u];
    r = _e34;
    let _e36 = from_[1u];
    g = _e36;
    let _e38 = from_[2u];
    b = _e38;
    let _e39 = r;
    let _e40 = r;
    let _e42 = g;
    let _e43 = g;
    let _e46 = b;
    let _e47 = b;
    sphere = ((((_e39 * _e40) + (_e42 * _e43)) + (_e46 * _e47)) - 1f);
    let _e51 = sphere;
    let _e53 = (*uv_2)[0u];
    let _e55 = uniforms.progress;
    spiralX = cos((_e51 - (_e53 / (_e55 + 0.01f))));
    let _e60 = sphere;
    let _e62 = (*uv_2)[1u];
    let _e64 = uniforms.progress;
    spiralY = sin((_e60 - (_e62 / (_e64 + 0.01f))));
    let _e69 = (*uv_2);
    st = _e69;
    let _e71 = uniforms.ampx;
    let _e73 = st[0u];
    let _e75 = spiralX;
    st[0u] = fract(((_e71 * _e73) * _e75));
    let _e80 = uniforms.ampy;
    let _e82 = st[1u];
    let _e84 = spiralY;
    st[1u] = fract(((_e80 * _e82) * _e84));
    let _e88 = (*uv_2);
    let _e89 = st;
    diff = (_e88 - _e89);
    let _e91 = (*uv_2);
    let _e93 = uniforms.progress;
    let _e94 = diff;
    param_2 = (_e91 + (_e94 * _e93));
    let _e97 = getFromColor((&param_2));
    from_ = _e97;
    let _e98 = from_;
    let _e99 = to;
    let _e101 = uniforms.progress;
    return mix(_e98, _e99, vec4(_e101));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.ampx = params.ampx;
    uniforms.ampy = params.ampy;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
