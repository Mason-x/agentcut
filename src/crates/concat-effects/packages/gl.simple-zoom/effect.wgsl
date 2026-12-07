// Adapted from gl-transitions@3.7.0 (SimpleZoom)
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
    let _e16 = (*uv_2);
    let _e19 = (*amount);
    return (vec2(0.5f) + ((_e16 - vec2(0.5f)) * (1f - _e19)));
}

fn gl_transition(uv_3: ptr<function, vec2<f32>>) -> vec4<f32> {
    var nQuick: f32;
    var param: vec2<f32>;
    var param_1: f32;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;

    let _e21 = uniforms.zoom_quickness;
    nQuick = clamp(_e21, 0.2f, 1f);
    let _e23 = nQuick;
    let _e25 = uniforms.progress;
    let _e27 = (*uv_3);
    param = _e27;
    param_1 = smoothstep(0f, _e23, _e25);
    let _e28 = zoom((&param), (&param_1));
    param_2 = _e28;
    let _e29 = getFromColor((&param_2));
    let _e30 = (*uv_3);
    param_3 = _e30;
    let _e31 = getToColor((&param_3));
    let _e32 = nQuick;
    let _e35 = uniforms.progress;
    return mix(_e29, _e31, vec4(smoothstep((_e32 - 0.2f), 1f, _e35)));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.zoom_quickness = params.zoom_quickness;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
