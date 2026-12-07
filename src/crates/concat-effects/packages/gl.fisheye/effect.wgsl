// Adapted from gl-transitions@3.7.0 (Fisheye)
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

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var h: f32;
    var k: f32;
    var aspect: vec2<f32>;
    var c: vec2<f32>;
    var r: f32;
    var q: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;

    let _e28 = uniforms.progress;
    h = smoothstep(0f, 1f, (1f - abs(((2f * _e28) - 1f))));
    let _e35 = uniforms.strength;
    let _e38 = h;
    k = (1f - pow(max((1f - _e35), 0.01f), _e38));
    let _e42 = uniforms.ratio;
    aspect = vec2<f32>(_e42, 1f);
    let _e44 = (*uv_2);
    let _e47 = aspect;
    c = ((_e44 - vec2(0.5f)) * _e47);
    let _e49 = c;
    let _e51 = aspect;
    r = (length(_e49) / length((_e51 * 0.5f)));
    let _e55 = (*uv_2);
    let _e58 = k;
    let _e60 = k;
    let _e61 = r;
    let _e63 = r;
    q = (vec2(0.5f) + ((_e55 - vec2(0.5f)) * ((1f - _e58) + ((_e60 * _e61) * _e63))));
    let _e69 = q;
    param = _e69;
    let _e70 = getFromColor((&param));
    let _e71 = q;
    param_1 = _e71;
    let _e72 = getToColor((&param_1));
    let _e74 = uniforms.progress;
    return mix(_e70, _e72, vec4(smoothstep(0.38f, 0.62f, _e74)));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.strength = params.strength;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
