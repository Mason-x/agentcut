// Adapted from gl-transitions@3.7.0 (DirectionalScaled)
struct Params {
    direction_x: f32,
    direction_y: f32,
    scale: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    direction: vec2<f32>,
    scale: f32,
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

fn parabola(x: ptr<function, f32>) -> f32 {
    var y: f32;

    let _e19 = (*x);
    y = pow(sin((_e19 * 3.1415927f)), 1f);
    let _e23 = y;
    return _e23;
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var easedProgress: f32;
    var p: vec2<f32>;
    var f: vec2<f32>;
    var s: f32;
    var param: f32;
    var mixer: f32;
    var col: vec4<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var border: f32;

    let _e29 = uniforms.progress;
    easedProgress = pow(sin(((_e29 * 3.1415927f) / 2f)), 3f);
    let _e34 = (*uv_2);
    let _e35 = easedProgress;
    let _e37 = uniforms.direction;
    p = (_e34 + (sign(_e37) * _e35));
    let _e41 = p;
    f = fract(_e41);
    let _e44 = uniforms.scale;
    let _e48 = uniforms.progress;
    param = _e48;
    let _e49 = parabola((&param));
    s = (1f - ((1f - (1f / _e44)) * _e49));
    let _e52 = f;
    let _e55 = s;
    f = (((_e52 - vec2(0.5f)) * _e55) + vec2(0.5f));
    let _e60 = p[1u];
    let _e63 = p[1u];
    let _e67 = p[0u];
    let _e71 = p[0u];
    mixer = (((step(0f, _e60) * step(_e63, 1f)) * step(0f, _e67)) * step(_e71, 1f));
    let _e74 = f;
    param_1 = _e74;
    let _e75 = getToColor((&param_1));
    let _e76 = f;
    param_2 = _e76;
    let _e77 = getFromColor((&param_2));
    let _e78 = mixer;
    col = mix(_e75, _e77, vec4(_e78));
    let _e82 = f[0u];
    let _e85 = f[0u];
    let _e90 = f[1u];
    let _e94 = f[1u];
    border = (((step(0f, _e82) * step(0f, (1f - _e85))) * step(0f, _e90)) * step(0f, (1f - _e94)));
    let _e98 = border;
    let _e99 = col;
    col = (_e99 * _e98);
    let _e101 = col;
    return _e101;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.direction = vec2<f32>(params.direction_x, params.direction_y);
    uniforms.scale = params.scale;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
