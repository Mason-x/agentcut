// Adapted from gl-transitions@3.7.0 (TopBottom)
struct GlUniforms {
    progress: f32,
    ratio: f32,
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

fn inBounds(p: ptr<function, vec2<f32>>) -> bool {
    var phi_74_: bool;

    let _e23 = (*p);
    let _e25 = all((vec2<f32>(0f, 0f) < _e23));
    phi_74_ = _e25;
    if _e25 {
        let _e26 = (*p);
        phi_74_ = all((_e26 < vec2<f32>(1f, 1f)));
    }
    let _e30 = phi_74_;
    return _e30;
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var spto: vec2<f32>;
    var size: f32;
    var spfr: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;

    spto = vec2<f32>(-1f, -1f);
    let _e31 = uniforms.progress;
    size = mix(1f, 3f, (_e31 * 0.2f));
    let _e34 = (*uv_2);
    let _e36 = size;
    spto = (((_e34 + vec2<f32>(-0.5f, -0.5f)) * vec2(_e36)) + vec2<f32>(0.5f, 0.5f));
    let _e40 = (*uv_2);
    let _e42 = uniforms.progress;
    spfr = (_e40 + vec2<f32>(0f, (1f - _e42)));
    let _e46 = spfr;
    param = _e46;
    let _e47 = inBounds((&param));
    if _e47 {
        let _e48 = spfr;
        param_1 = _e48;
        let _e49 = getToColor((&param_1));
        return _e49;
    } else {
        let _e50 = spto;
        param_2 = _e50;
        let _e51 = inBounds((&param_2));
        if _e51 {
            let _e52 = spto;
            param_3 = _e52;
            let _e53 = getFromColor((&param_3));
            let _e55 = uniforms.progress;
            return (_e53 * (1f - _e55));
        } else {
            return vec4<f32>(0f, 0f, 0f, 0f);
        }
    }
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
