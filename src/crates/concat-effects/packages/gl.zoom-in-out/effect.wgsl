// Adapted from gl-transitions@3.7.0 (ZoomInOut)
struct GlUniforms {
    progress: f32,
    ratio: f32,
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
    let _e17 = (*uv_2);
    let _e20 = (*amount);
    return (vec2(0.5f) + ((_e17 - vec2(0.5f)) * (1f - _e20)));
}

fn gl_transition(uv_3: ptr<function, vec2<f32>>) -> vec4<f32> {
    var zoomFrom: f32;
    var zoomTo: f32;
    var crossfade: f32;
    var param: vec2<f32>;
    var param_1: f32;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var param_4: f32;
    var param_5: vec2<f32>;

    let _e26 = uniforms.progress;
    zoomFrom = smoothstep(0f, 1f, (_e26 * 2f));
    let _e30 = uniforms.progress;
    zoomTo = smoothstep(0f, 1f, ((1f - _e30) * 2f));
    let _e35 = uniforms.progress;
    crossfade = smoothstep(0.4f, 0.6f, _e35);
    let _e37 = (*uv_3);
    param = _e37;
    let _e38 = zoomFrom;
    param_1 = _e38;
    let _e39 = zoom((&param), (&param_1));
    param_2 = _e39;
    let _e40 = getFromColor((&param_2));
    let _e41 = (*uv_3);
    param_3 = _e41;
    let _e42 = zoomTo;
    param_4 = _e42;
    let _e43 = zoom((&param_3), (&param_4));
    param_5 = _e43;
    let _e44 = getToColor((&param_5));
    let _e45 = crossfade;
    return mix(_e40, _e44, vec4(_e45));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
