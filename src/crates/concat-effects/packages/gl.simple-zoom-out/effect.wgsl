// Adapted from gl-transitions@3.7.0 (SimpleZoomOut)
struct Params {
    zoom_quickness: f32,
    fade: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    zoom_quickness: f32,
    fade: i32,
}

var<private> uniforms: GlUniforms;


fn getToColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn zoom(uv_1: ptr<function, vec2<f32>>, amount: ptr<function, f32>) -> vec2<f32> {
    let _e17 = (*uv_1);
    let _e20 = (*amount);
    return (vec2(0.5f) + ((_e17 - vec2(0.5f)) * (1f - _e20)));
}

fn getFromColor(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_2);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn gl_transition(uv_3: ptr<function, vec2<f32>>) -> vec4<f32> {
    var nQuick: f32;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: f32;
    var param_3: vec2<f32>;
    var local: f32;

    let _e23 = uniforms.zoom_quickness;
    nQuick = clamp(_e23, 0.2f, 1f);
    let _e25 = (*uv_3);
    param = _e25;
    let _e26 = getFromColor((&param));
    let _e27 = nQuick;
    let _e30 = uniforms.progress;
    let _e33 = (*uv_3);
    param_1 = _e33;
    param_2 = (1f - smoothstep((1f - _e27), 1f, _e30));
    let _e34 = zoom((&param_1), (&param_2));
    param_3 = _e34;
    let _e35 = getToColor((&param_3));
    let _e37 = uniforms.fade;
    if (_e37 != 0i) {
        let _e39 = nQuick;
        let _e42 = uniforms.progress;
        local = smoothstep((1f - _e39), 1f, _e42);
    } else {
        let _e45 = uniforms.progress;
        let _e46 = nQuick;
        local = select(1f, 0f, (_e45 < (1f - _e46)));
    }
    let _e50 = local;
    return mix(_e26, _e35, vec4(_e50));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.zoom_quickness = params.zoom_quickness;
    uniforms.fade = select(0i, 1i, params.fade >= 0.5);
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
