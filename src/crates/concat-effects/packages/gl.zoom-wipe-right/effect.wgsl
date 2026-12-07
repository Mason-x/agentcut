// Adapted from gl-transitions@3.7.0 (ZoomWipeRight)
struct Params {
    zoom_quickness: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    zoom_quickness: f32,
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

fn zoom(uv_2: ptr<function, vec2<f32>>, amount: ptr<function, f32>) -> vec2<f32> {
    let _e17 = (*amount);
    if (_e17 < 0.5f) {
        let _e19 = (*uv_2);
        let _e22 = (*amount);
        return (vec2(0.5f) + ((_e19 - vec2(0.5f)) * (1f - _e22)));
    } else {
        let _e27 = (*uv_2);
        let _e30 = (*amount);
        return (vec2(0.5f) + ((_e27 - vec2(0.5f)) * _e30));
    }
}

fn gl_transition(uv_3: ptr<function, vec2<f32>>) -> vec4<f32> {
    var nQuick: f32;
    var c: vec4<f32>;
    var param: vec2<f32>;
    var param_1: f32;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var p: vec2<f32>;
    var d: vec4<f32>;
    var param_4: vec2<f32>;
    var e: vec4<f32>;
    var param_5: vec2<f32>;
    var f: vec4<f32>;

    let _e29 = uniforms.zoom_quickness;
    nQuick = clamp(_e29, 0f, 0.5f);
    let _e32 = uniforms.progress;
    if (_e32 < 0.5f) {
        let _e34 = nQuick;
        let _e36 = uniforms.progress;
        let _e38 = (*uv_3);
        param = _e38;
        param_1 = smoothstep(0f, _e34, _e36);
        let _e39 = zoom((&param), (&param_1));
        param_2 = _e39;
        let _e40 = getFromColor((&param_2));
        let _e41 = (*uv_3);
        param_3 = _e41;
        let _e42 = getToColor((&param_3));
        let _e44 = uniforms.progress;
        c = mix(_e40, _e42, vec4(step(0.5f, _e44)));
        let _e48 = c;
        return _e48;
    } else {
        let _e49 = (*uv_3);
        p = (_e49 / vec2<f32>(1f, 1f));
        let _e51 = p;
        param_4 = _e51;
        let _e52 = getFromColor((&param_4));
        d = _e52;
        let _e53 = p;
        param_5 = _e53;
        let _e54 = getToColor((&param_5));
        e = _e54;
        let _e55 = d;
        let _e56 = e;
        let _e58 = p[0u];
        let _e61 = uniforms.progress;
        f = mix(_e55, _e56, vec4(step((0f + _e58), ((_e61 - 0.5f) * 2f))));
        let _e67 = f;
        return _e67;
    }
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.zoom_quickness = params.zoom_quickness;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
