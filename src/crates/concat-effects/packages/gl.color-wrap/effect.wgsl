// Adapted from gl-transitions@3.7.0 (ColorWrap)
struct Params {
    r_strength: f32,
    g_strength: f32,
    b_strength: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    r_strength: f32,
    g_strength: f32,
    b_strength: f32,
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
    var from_: vec4<f32>;
    var param: vec2<f32>;
    var to: vec4<f32>;
    var param_1: vec2<f32>;
    var c: vec3<f32>;

    let _e22 = (*uv_2);
    param = _e22;
    let _e23 = getFromColor((&param));
    from_ = _e23;
    let _e24 = (*uv_2);
    param_1 = _e24;
    let _e25 = getToColor((&param_1));
    to = _e25;
    let _e26 = from_;
    let _e29 = uniforms.r_strength;
    let _e31 = uniforms.g_strength;
    let _e33 = uniforms.b_strength;
    let _e36 = uniforms.progress;
    c = (_e26.xyz + (vec3<f32>(_e29, _e31, _e33) * _e36));
    let _e39 = from_;
    let _e41 = c;
    let _e42 = vec3(1f);
    let _e48 = uniforms.progress;
    let _e51 = mix(_e39.xyz, (_e41 - (floor((_e41 / _e42)) * _e42)), vec3(smoothstep(0f, 0.1f, _e48)));
    from_[0u] = _e51.x;
    from_[1u] = _e51.y;
    from_[2u] = _e51.z;
    let _e58 = from_;
    let _e59 = to;
    let _e61 = uniforms.progress;
    return mix(_e58, _e59, vec4(_e61));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.r_strength = params.r_strength;
    uniforms.g_strength = params.g_strength;
    uniforms.b_strength = params.b_strength;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
