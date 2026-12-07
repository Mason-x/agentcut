// Adapted from gl-transitions@3.7.0 (WindowSlices)
struct Params {
    count: f32,
    smoothness: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    count: f32,
    smoothness: f32,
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

fn gl_transition(p: ptr<function, vec2<f32>>) -> vec4<f32> {
    var pr: f32;
    var s: f32;
    var param: vec2<f32>;
    var param_1: vec2<f32>;

    let _e19 = uniforms.smoothness;
    let _e22 = (*p)[0u];
    let _e24 = uniforms.progress;
    let _e26 = uniforms.smoothness;
    pr = smoothstep(-(_e19), 0f, (_e22 - (_e24 * (1f + _e26))));
    let _e31 = pr;
    let _e33 = uniforms.count;
    let _e35 = (*p)[0u];
    s = step(_e31, fract((_e33 * _e35)));
    let _e39 = (*p);
    param = _e39;
    let _e40 = getFromColor((&param));
    let _e41 = (*p);
    param_1 = _e41;
    let _e42 = getToColor((&param_1));
    let _e43 = s;
    return mix(_e40, _e42, vec4(_e43));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.count = params.count;
    uniforms.smoothness = params.smoothness;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
