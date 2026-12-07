// Adapted from gl-transitions@3.7.0 (ButterflyWaveScrawler)
struct Params {
    amplitude: f32,
    waves: f32,
    color_separation: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    amplitude: f32,
    waves: f32,
    colorSeparation: f32,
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

fn compute(p: ptr<function, vec2<f32>>, progress: ptr<function, f32>, center: ptr<function, vec2<f32>>) -> f32 {
    var o: vec2<f32>;
    var h: vec2<f32>;
    var theta: f32;
    var s: f32;
    var s2_: f32;

    let _e32 = (*p);
    let _e33 = (*progress);
    let _e35 = uniforms.amplitude;
    let _e39 = (*center);
    o = ((_e32 * sin((_e33 * _e35))) - _e39);
    h = vec2<f32>(1f, 0f);
    let _e41 = o;
    let _e42 = h;
    let _e46 = uniforms.waves;
    theta = (acos(dot(_e41, _e42)) * _e46);
    let _e48 = theta;
    s = sin((((2f * _e48) - 3.1415927f) / 24f));
    let _e53 = s;
    let _e54 = s;
    s2_ = (_e53 * _e54);
    let _e56 = theta;
    let _e59 = theta;
    let _e64 = s2_;
    let _e65 = s2_;
    let _e67 = s;
    return (((exp(cos(_e56)) - (2f * cos((4f * _e59)))) + ((_e64 * _e65) * _e67)) / 10f);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p_1: vec2<f32>;
    var inv: f32;
    var disp: f32;
    var param: vec2<f32>;
    var param_1: f32;
    var param_2: vec2<f32>;
    var texTo: vec4<f32>;
    var param_3: vec2<f32>;
    var fromCenter: vec4<f32>;
    var param_4: vec2<f32>;
    var texFrom: vec4<f32>;
    var param_5: vec2<f32>;
    var param_6: vec2<f32>;

    let _e38 = (*uv_2);
    p_1 = _e38;
    let _e40 = uniforms.progress;
    inv = (1f - _e40);
    let _e42 = p_1;
    param = _e42;
    let _e44 = uniforms.progress;
    param_1 = _e44;
    param_2 = vec2<f32>(0.5f, 0.5f);
    let _e45 = compute((&param), (&param_1), (&param_2));
    disp = _e45;
    let _e46 = p_1;
    let _e47 = inv;
    let _e48 = disp;
    param_3 = (_e46 + vec2((_e47 * _e48)));
    let _e52 = getToColor((&param_3));
    texTo = _e52;
    let _e53 = p_1;
    let _e55 = uniforms.progress;
    let _e56 = disp;
    param_4 = (_e53 + vec2((_e55 * _e56)));
    let _e60 = getFromColor((&param_4));
    fromCenter = _e60;
    let _e61 = p_1;
    let _e63 = uniforms.progress;
    let _e64 = disp;
    let _e67 = uniforms.colorSeparation;
    param_5 = (_e61 + vec2(((_e63 * _e64) * (1f - _e67))));
    let _e72 = getFromColor((&param_5));
    let _e75 = fromCenter[1u];
    let _e76 = p_1;
    let _e78 = uniforms.progress;
    let _e79 = disp;
    let _e82 = uniforms.colorSeparation;
    param_6 = (_e76 + vec2(((_e78 * _e79) * (1f + _e82))));
    let _e87 = getFromColor((&param_6));
    let _e90 = fromCenter[3u];
    texFrom = vec4<f32>(_e72.x, _e75, _e87.z, _e90);
    let _e92 = texTo;
    let _e94 = uniforms.progress;
    let _e96 = texFrom;
    let _e97 = inv;
    return ((_e92 * _e94) + (_e96 * _e97));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.amplitude = params.amplitude;
    uniforms.waves = params.waves;
    uniforms.colorSeparation = params.color_separation;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
