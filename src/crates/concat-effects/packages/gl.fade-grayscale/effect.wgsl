// Adapted from gl-transitions@3.7.0 (FadeGrayscale)
struct Params {
    strength: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    intensity: f32,
}

var<private> uniforms: GlUniforms;


fn grayscale(color: ptr<function, vec3<f32>>) -> vec3<f32> {
    let _e19 = (*color)[0u];
    let _e22 = (*color)[1u];
    let _e26 = (*color)[2u];
    return vec3((((0.2126f * _e19) + (0.7152f * _e22)) + (0.0722f * _e26)));
}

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
    var fc: vec4<f32>;
    var param: vec2<f32>;
    var tc: vec4<f32>;
    var param_1: vec2<f32>;
    var param_2: vec3<f32>;
    var param_3: vec3<f32>;

    let _e24 = (*uv_2);
    param = _e24;
    let _e25 = getFromColor((&param));
    fc = _e25;
    let _e26 = (*uv_2);
    param_1 = _e26;
    let _e27 = getToColor((&param_1));
    tc = _e27;
    let _e28 = fc;
    param_2 = _e28.xyz;
    let _e30 = grayscale((&param_2));
    let _e32 = fc[3u];
    let _e37 = fc;
    let _e39 = uniforms.intensity;
    let _e42 = uniforms.progress;
    let _e46 = tc;
    param_3 = _e46.xyz;
    let _e48 = grayscale((&param_3));
    let _e50 = tc[3u];
    let _e55 = tc;
    let _e57 = uniforms.intensity;
    let _e59 = uniforms.progress;
    let _e64 = uniforms.progress;
    return mix(mix(vec4<f32>(_e30.x, _e30.y, _e30.z, _e32), _e37, vec4(smoothstep((1f - _e39), 0f, _e42))), mix(vec4<f32>(_e48.x, _e48.y, _e48.z, _e50), _e55, vec4(smoothstep(_e57, 1f, _e59))), vec4(_e64));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.intensity = params.strength;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
