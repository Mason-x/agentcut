// Adapted from gl-transitions@3.7.0 (SplitSlideInHorizontal)
struct Params {
    reverse: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    reverse: i32,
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

    let _e17 = (*p);
    let _e19 = all((vec2<f32>(0f, 0f) < _e17));
    phi_74_ = _e19;
    if _e19 {
        let _e20 = (*p);
        phi_74_ = all((_e20 < vec2<f32>(1f, 1f)));
    }
    let _e24 = phi_74_;
    return _e24;
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var modifier: f32;
    var toP: vec2<f32>;
    var local: vec2<f32>;
    var fromP: vec2<f32>;
    var param: vec2<f32>;
    var local_1: vec4<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;

    let _e26 = uniforms.reverse;
    modifier = select(1f, -1f, (_e26 != 0i));
    let _e30 = (*uv_2)[1u];
    if (_e30 > 0.5f) {
        let _e33 = (*uv_2)[0u];
        let _e35 = uniforms.progress;
        let _e36 = modifier;
        let _e39 = modifier;
        let _e42 = (*uv_2)[1u];
        local = vec2<f32>(((_e33 - (_e35 * _e36)) + _e39), _e42);
    } else {
        let _e45 = (*uv_2)[0u];
        let _e47 = uniforms.progress;
        let _e48 = modifier;
        let _e51 = modifier;
        let _e54 = (*uv_2)[1u];
        local = vec2<f32>(((_e45 + (_e47 * _e48)) - _e51), _e54);
    }
    let _e56 = local;
    toP = _e56;
    let _e57 = (*uv_2);
    fromP = _e57;
    let _e58 = toP;
    param = _e58;
    let _e59 = inBounds((&param));
    if _e59 {
        let _e60 = toP;
        param_1 = _e60;
        let _e61 = getToColor((&param_1));
        local_1 = _e61;
    } else {
        let _e62 = fromP;
        param_2 = _e62;
        let _e63 = getFromColor((&param_2));
        local_1 = _e63;
    }
    let _e64 = local_1;
    return _e64;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.reverse = select(0i, 1i, params.reverse >= 0.5);
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
