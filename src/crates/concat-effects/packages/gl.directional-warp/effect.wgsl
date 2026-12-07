// Adapted from gl-transitions@3.7.0 (DirectionalWarp)
struct Params {
    smoothness: f32,
    direction_x: f32,
    direction_y: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    smoothness: f32,
    direction: vec2<f32>,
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
    var v: vec2<f32>;
    var d: f32;
    var m: f32;
    var param: vec2<f32>;
    var param_1: vec2<f32>;

    let _e22 = uniforms.direction;
    v = normalize(_e22);
    let _e25 = v[0u];
    let _e28 = v[1u];
    let _e31 = v;
    v = (_e31 / vec2((abs(_e25) + abs(_e28))));
    let _e35 = v[0u];
    let _e38 = v[1u];
    d = ((_e35 * 0.5f) + (_e38 * 0.5f));
    let _e42 = uniforms.smoothness;
    let _e45 = v[0u];
    let _e47 = (*uv_2)[0u];
    let _e50 = v[1u];
    let _e52 = (*uv_2)[1u];
    let _e55 = d;
    let _e58 = uniforms.progress;
    let _e60 = uniforms.smoothness;
    m = (1f - smoothstep(-(_e42), 0f, (((_e45 * _e47) + (_e50 * _e52)) - ((_e55 - 0.5f) + (_e58 * (1f + _e60))))));
    let _e67 = (*uv_2);
    let _e70 = m;
    param = (((_e67 - vec2(0.5f)) * (1f - _e70)) + vec2(0.5f));
    let _e75 = getFromColor((&param));
    let _e76 = (*uv_2);
    let _e79 = m;
    param_1 = (((_e76 - vec2(0.5f)) * _e79) + vec2(0.5f));
    let _e83 = getToColor((&param_1));
    let _e84 = m;
    return mix(_e75, _e83, vec4(_e84));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.smoothness = params.smoothness;
    uniforms.direction = vec2<f32>(params.direction_x, params.direction_y);
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
