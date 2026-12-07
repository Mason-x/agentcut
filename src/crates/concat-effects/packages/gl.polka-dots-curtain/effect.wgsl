// Adapted from gl-transitions@3.7.0 (PolkaDotsCurtain)
struct Params {
    dots: f32,
    center_x: f32,
    center_y: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    dots: f32,
    center: vec2<f32>,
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
    var nextImage: bool;
    var local: vec4<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;

    let _e21 = (*uv_2);
    let _e23 = uniforms.dots;
    let _e28 = uniforms.progress;
    let _e29 = (*uv_2);
    let _e31 = uniforms.center;
    nextImage = (distance(fract((_e21 * _e23)), vec2<f32>(0.5f, 0.5f)) < (_e28 / distance(_e29, _e31)));
    let _e35 = nextImage;
    if _e35 {
        let _e36 = (*uv_2);
        param = _e36;
        let _e37 = getToColor((&param));
        local = _e37;
    } else {
        let _e38 = (*uv_2);
        param_1 = _e38;
        let _e39 = getFromColor((&param_1));
        local = _e39;
    }
    let _e40 = local;
    return _e40;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.dots = params.dots;
    uniforms.center = vec2<f32>(params.center_x, params.center_y);
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
