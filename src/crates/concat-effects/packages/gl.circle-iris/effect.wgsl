// Adapted from gl-transitions@3.7.0 (CircleIris)
struct Params {
    center_x: f32,
    center_y: f32,
    back_color: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    center: vec2<f32>,
    backColor: vec4<f32>,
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
    var distance_: f32;
    var radius: f32;
    var param: vec2<f32>;
    var param_1: vec2<f32>;

    let _e20 = (*uv_2);
    let _e22 = uniforms.center;
    distance_ = length((_e20 - _e22));
    let _e26 = uniforms.progress;
    radius = (2.828427f * abs((_e26 - 0.5f)));
    let _e30 = distance_;
    let _e31 = radius;
    if (_e30 > _e31) {
        let _e34 = uniforms.backColor;
        return _e34;
    } else {
        let _e36 = uniforms.progress;
        if (_e36 < 0.5f) {
            let _e38 = (*uv_2);
            param = _e38;
            let _e39 = getFromColor((&param));
            return _e39;
        } else {
            let _e40 = (*uv_2);
            param_1 = _e40;
            let _e41 = getToColor((&param_1));
            return _e41;
        }
    }
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.center = vec2<f32>(params.center_x, params.center_y);
    uniforms.backColor = params.back_color;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
