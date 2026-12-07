// Adapted from gl-transitions@3.7.0 (Squeeze)
struct Params {
    color_separation: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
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

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var y: f32;
    var param: vec2<f32>;
    var fp: vec2<f32>;
    var off: vec2<f32>;
    var c: vec4<f32>;
    var param_1: vec2<f32>;
    var cn: vec4<f32>;
    var param_2: vec2<f32>;
    var cp: vec4<f32>;
    var param_3: vec2<f32>;

    let _e27 = (*uv_2)[1u];
    let _e30 = uniforms.progress;
    y = (0.5f + ((_e27 - 0.5f) / (1f - _e30)));
    let _e34 = y;
    let _e36 = y;
    if ((_e34 < 0f) || (_e36 > 1f)) {
        let _e39 = (*uv_2);
        param = _e39;
        let _e40 = getToColor((&param));
        return _e40;
    } else {
        let _e42 = (*uv_2)[0u];
        let _e43 = y;
        fp = vec2<f32>(_e42, _e43);
        let _e46 = uniforms.progress;
        let _e48 = uniforms.colorSeparation;
        off = (vec2<f32>(0f, _e48) * _e46);
        let _e51 = fp;
        param_1 = _e51;
        let _e52 = getFromColor((&param_1));
        c = _e52;
        let _e53 = fp;
        let _e54 = off;
        param_2 = (_e53 - _e54);
        let _e56 = getFromColor((&param_2));
        cn = _e56;
        let _e57 = fp;
        let _e58 = off;
        param_3 = (_e57 + _e58);
        let _e60 = getFromColor((&param_3));
        cp = _e60;
        let _e62 = cn[0u];
        let _e64 = c[1u];
        let _e66 = cp[2u];
        let _e68 = c[3u];
        return vec4<f32>(_e62, _e64, _e66, _e68);
    }
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.colorSeparation = params.color_separation;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
