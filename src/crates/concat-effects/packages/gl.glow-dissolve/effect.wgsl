// Adapted from gl-transitions@3.7.0 (GlowDissolve)
struct Params {
    u_line_width: f32,
    u_spread_clr: vec4<f32>,
    u_hot_clr: vec4<f32>,
    u_pow: f32,
    u_intensity: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    uLineWidth: f32,
    uSpreadClr: vec3<f32>,
    uHotClr: vec3<f32>,
    uPow: f32,
    uIntensity: f32,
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
    var burn: f32;
    var show: f32;
    var outColor: vec4<f32>;
    var factor: f32;
    var burnColor: vec3<f32>;
    var finalRGB: vec3<f32>;

    let _e35 = (*uv_2);
    param = _e35;
    let _e36 = getFromColor((&param));
    from_ = _e36;
    let _e37 = (*uv_2);
    param_1 = _e37;
    let _e38 = getToColor((&param_1));
    to = _e38;
    let _e40 = from_[0u];
    let _e43 = from_[1u];
    let _e47 = from_[2u];
    burn = (0.5f + (0.5f * (((0.299f * _e40) + (0.587f * _e43)) + (0.114f * _e47))));
    let _e52 = burn;
    let _e54 = uniforms.progress;
    show = (_e52 - _e54);
    let _e56 = show;
    if (_e56 < 0.001f) {
        let _e58 = to;
        outColor = _e58;
    } else {
        let _e60 = uniforms.uLineWidth;
        let _e61 = show;
        factor = (1f - smoothstep(0f, _e60, _e61));
        let _e65 = uniforms.uSpreadClr;
        let _e67 = uniforms.uHotClr;
        let _e68 = factor;
        burnColor = mix(_e65, _e67, vec3(_e68));
        let _e71 = burnColor;
        let _e73 = uniforms.uPow;
        let _e77 = uniforms.uIntensity;
        burnColor = (pow(_e71, vec3(_e73)) * _e77);
        let _e79 = from_;
        let _e81 = burnColor;
        let _e82 = factor;
        let _e84 = uniforms.progress;
        finalRGB = mix(_e79.xyz, _e81, vec3((_e82 * step(0.0001f, _e84))));
        let _e89 = finalRGB;
        let _e91 = from_[3u];
        outColor = vec4<f32>(_e89.x, _e89.y, _e89.z, _e91);
    }
    let _e96 = outColor;
    return _e96;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.uLineWidth = params.u_line_width;
    uniforms.uSpreadClr = params.u_spread_clr.rgb;
    uniforms.uHotClr = params.u_hot_clr.rgb;
    uniforms.uPow = params.u_pow;
    uniforms.uIntensity = params.u_intensity;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
