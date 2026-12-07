// Adapted from gl-transitions@3.7.0 (CrazyParametricFun)
struct Params {
    a: f32,
    b: f32,
    amplitude: f32,
    smoothness: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    a: f32,
    b: f32,
    amplitude: f32,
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
    var p: vec2<f32>;
    var dir: vec2<f32>;
    var dist: f32;
    var x: f32;
    var y: f32;
    var offset: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;

    let _e28 = (*uv_2);
    p = (_e28 / vec2<f32>(1f, 1f));
    let _e30 = p;
    dir = (_e30 - vec2<f32>(0.5f, 0.5f));
    let _e32 = dir;
    dist = length(_e32);
    let _e35 = uniforms.a;
    let _e37 = uniforms.b;
    let _e40 = uniforms.progress;
    let _e44 = uniforms.b;
    let _e46 = uniforms.progress;
    let _e48 = uniforms.a;
    let _e50 = uniforms.b;
    x = (((_e35 - _e37) * cos(_e40)) + (_e44 * cos((_e46 * ((_e48 / _e50) - 1f)))));
    let _e58 = uniforms.a;
    let _e60 = uniforms.b;
    let _e63 = uniforms.progress;
    let _e67 = uniforms.b;
    let _e69 = uniforms.progress;
    let _e71 = uniforms.a;
    let _e73 = uniforms.b;
    y = (((_e58 - _e60) * sin(_e63)) - (_e67 * sin((_e69 * ((_e71 / _e73) - 1f)))));
    let _e80 = dir;
    let _e82 = uniforms.progress;
    let _e83 = dist;
    let _e86 = uniforms.amplitude;
    let _e88 = x;
    let _e92 = uniforms.progress;
    let _e93 = dist;
    let _e96 = uniforms.amplitude;
    let _e98 = y;
    let _e104 = uniforms.smoothness;
    offset = ((_e80 * vec2<f32>(sin((((_e82 * _e83) * _e86) * _e88)), sin((((_e92 * _e93) * _e96) * _e98)))) / vec2(_e104));
    let _e107 = p;
    let _e108 = offset;
    param = (_e107 + _e108);
    let _e110 = getFromColor((&param));
    let _e111 = p;
    param_1 = _e111;
    let _e112 = getToColor((&param_1));
    let _e114 = uniforms.progress;
    return mix(_e110, _e112, vec4(smoothstep(0.2f, 1f, _e114)));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.a = params.a;
    uniforms.b = params.b;
    uniforms.amplitude = params.amplitude;
    uniforms.smoothness = params.smoothness;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
