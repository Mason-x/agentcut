// Adapted from gl-transitions@3.7.0 (SplitSlideInOutHorizontal)
struct Params {
    reverse: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    reverse: i32,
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
    var fromP: vec2<f32>;
    var toP: vec2<f32>;
    var param: vec2<f32>;
    var local: vec4<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;

    let _e25 = (*uv_2)[1u];
    let _e29 = uniforms.reverse;
    modifier = (select(-1f, 1f, (_e25 > 0.5f)) * select(1f, -1f, (_e29 != 0i)));
    let _e34 = (*uv_2)[0u];
    let _e36 = uniforms.progress;
    let _e37 = modifier;
    let _e41 = (*uv_2)[1u];
    fromP = vec2<f32>((_e34 + (_e36 * _e37)), _e41);
    let _e44 = (*uv_2)[0u];
    let _e46 = uniforms.progress;
    let _e47 = modifier;
    let _e50 = modifier;
    let _e53 = (*uv_2)[1u];
    toP = vec2<f32>(((_e44 + (_e46 * _e47)) - _e50), _e53);
    let _e55 = fromP;
    param = _e55;
    let _e56 = inBounds((&param));
    if _e56 {
        let _e57 = fromP;
        param_1 = _e57;
        let _e58 = getFromColor((&param_1));
        local = _e58;
    } else {
        let _e59 = toP;
        param_2 = _e59;
        let _e60 = getToColor((&param_2));
        local = _e60;
    }
    let _e61 = local;
    return _e61;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.reverse = select(0i, 1i, params.reverse >= 0.5);
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
