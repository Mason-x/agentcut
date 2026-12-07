// Adapted from gl-transitions@3.7.0 (CircleOpen)
struct Params {
    smoothness: f32,
    opening: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    smoothness: f32,
    opening: i32,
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
    var x: f32;
    var local: f32;
    var m: f32;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var local_1: f32;

    let _e24 = uniforms.opening;
    if (_e24 != 0i) {
        let _e27 = uniforms.progress;
        local = _e27;
    } else {
        let _e29 = uniforms.progress;
        local = (1f - _e29);
    }
    let _e31 = local;
    x = _e31;
    let _e33 = uniforms.smoothness;
    let _e35 = (*uv_2);
    let _e38 = x;
    let _e40 = uniforms.smoothness;
    m = smoothstep(-(_e33), 0f, ((1.4142135f * distance(vec2<f32>(0.5f, 0.5f), _e35)) - (_e38 * (1f + _e40))));
    let _e45 = (*uv_2);
    param = _e45;
    let _e46 = getFromColor((&param));
    let _e47 = (*uv_2);
    param_1 = _e47;
    let _e48 = getToColor((&param_1));
    let _e50 = uniforms.opening;
    if (_e50 != 0i) {
        let _e52 = m;
        local_1 = (1f - _e52);
    } else {
        let _e54 = m;
        local_1 = _e54;
    }
    let _e55 = local_1;
    return mix(_e46, _e48, vec4(_e55));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.smoothness = params.smoothness;
    uniforms.opening = select(0i, 1i, params.opening >= 0.5);
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
