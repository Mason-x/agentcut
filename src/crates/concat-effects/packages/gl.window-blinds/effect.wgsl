// Adapted from gl-transitions@3.7.0 (WindowBlinds)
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

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var t: f32;
    var param: vec2<f32>;
    var param_1: vec2<f32>;

    let _e20 = uniforms.progress;
    t = _e20;
    let _e22 = (*uv_2)[1u];
    let _e25 = uniforms.progress;
    let _e27 = floor(((_e22 * 100f) * _e25));
    if ((_e27 - (floor((_e27 / 2f)) * 2f)) == 0f) {
        let _e33 = t;
        t = (_e33 * 1.5f);
    }
    let _e35 = (*uv_2);
    param = _e35;
    let _e36 = getFromColor((&param));
    let _e37 = (*uv_2);
    param_1 = _e37;
    let _e38 = getToColor((&param_1));
    let _e39 = t;
    let _e41 = uniforms.progress;
    let _e43 = uniforms.progress;
    return mix(_e36, _e38, vec4(mix(_e39, _e41, smoothstep(0.8f, 1f, _e43))));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
