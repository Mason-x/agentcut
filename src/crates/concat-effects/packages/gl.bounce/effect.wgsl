// Adapted from gl-transitions@3.7.0 (Bounce)
struct Params {
    shadow_colour: vec4<f32>,
    shadow_height: f32,
    bounces: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    shadow_colour: vec4<f32>,
    shadow_height: f32,
    bounces: f32,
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

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var time: f32;
    var stime: f32;
    var phase: f32;
    var y: f32;
    var d: f32;
    var to: vec4<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;

    let _e28 = uniforms.progress;
    time = _e28;
    let _e29 = time;
    stime = sin(((_e29 * 3.1415927f) / 2f));
    let _e33 = time;
    let _e36 = uniforms.bounces;
    phase = ((_e33 * 3.1415927f) * _e36);
    let _e38 = phase;
    let _e41 = stime;
    y = (abs(cos(_e38)) * (1f - _e41));
    let _e45 = (*uv_2)[1u];
    let _e46 = y;
    d = (_e45 - _e46);
    let _e48 = (*uv_2);
    param = _e48;
    let _e49 = getToColor((&param));
    to = _e49;
    let _e50 = to;
    let _e52 = uniforms.shadow_colour;
    let _e53 = _e52.xyz;
    let _e58 = d;
    let _e60 = uniforms.shadow_height;
    let _e62 = d;
    let _e64 = uniforms.shadow_height;
    let _e68 = uniforms.shadow_colour[3u];
    let _e72 = uniforms.shadow_colour[3u];
    let _e76 = uniforms.progress;
    let _e82 = to[3u];
    let _e87 = (*uv_2)[0u];
    let _e89 = (*uv_2)[1u];
    let _e90 = y;
    param_1 = vec2<f32>(_e87, (_e89 + (1f - _e90)));
    let _e94 = getFromColor((&param_1));
    let _e95 = d;
    return mix(mix(_e50, vec4<f32>(_e53.x, _e53.y, _e53.z, 1f), vec4(((step(_e58, _e60) * (1f - mix((((_e62 / _e64) * _e68) + (1f - _e72)), 1f, smoothstep(0.95f, 1f, _e76)))) * _e82))), _e94, vec4(step(_e95, 0f)));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.shadow_colour = params.shadow_colour;
    uniforms.shadow_height = params.shadow_height;
    uniforms.bounces = params.bounces;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
