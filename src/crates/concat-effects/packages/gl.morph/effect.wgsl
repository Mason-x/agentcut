// Adapted from gl-transitions@3.7.0 (Morph)
struct Params {
    strength: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    strength: f32,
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

fn gl_transition(p: ptr<function, vec2<f32>>) -> vec4<f32> {
    var ca: vec4<f32>;
    var param: vec2<f32>;
    var cb: vec4<f32>;
    var param_1: vec2<f32>;
    var oa: vec2<f32>;
    var ob: vec2<f32>;
    var oc: vec2<f32>;
    var w0_: f32;
    var w1_: f32;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;

    let _e27 = (*p);
    param = _e27;
    let _e28 = getFromColor((&param));
    ca = _e28;
    let _e29 = (*p);
    param_1 = _e29;
    let _e30 = getToColor((&param_1));
    cb = _e30;
    let _e31 = ca;
    let _e34 = ca[2u];
    oa = ((((_e31.xy + vec2(_e34)) * 0.5f) * 2f) - vec2(1f));
    let _e41 = cb;
    let _e44 = cb[2u];
    ob = ((((_e41.xy + vec2(_e44)) * 0.5f) * 2f) - vec2(1f));
    let _e51 = oa;
    let _e52 = ob;
    let _e56 = uniforms.strength;
    oc = (mix(_e51, _e52, vec2(0.5f)) * _e56);
    let _e59 = uniforms.progress;
    w0_ = _e59;
    let _e60 = w0_;
    w1_ = (1f - _e60);
    let _e62 = (*p);
    let _e63 = oc;
    let _e64 = w0_;
    param_2 = (_e62 + (_e63 * _e64));
    let _e67 = getFromColor((&param_2));
    let _e68 = (*p);
    let _e69 = oc;
    let _e70 = w1_;
    param_3 = (_e68 - (_e69 * _e70));
    let _e73 = getToColor((&param_3));
    let _e75 = uniforms.progress;
    return mix(_e67, _e73, vec4(_e75));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.strength = params.strength;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
