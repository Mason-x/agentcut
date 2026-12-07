// Adapted from gl-transitions@3.7.0 (FlyEye)
struct Params {
    size: f32,
    zoom: f32,
    color_separation: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    size: f32,
    zoom: f32,
    colorSeparation: f32,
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

fn gl_transition(p: ptr<function, vec2<f32>>) -> vec4<f32> {
    var inv: f32;
    var disp: vec2<f32>;
    var texTo: vec4<f32>;
    var param: vec2<f32>;
    var fromCenter: vec4<f32>;
    var param_1: vec2<f32>;
    var texFrom: vec4<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;

    let _e27 = uniforms.progress;
    inv = (1f - _e27);
    let _e30 = uniforms.size;
    let _e32 = uniforms.zoom;
    let _e34 = (*p)[0u];
    let _e38 = uniforms.zoom;
    let _e40 = (*p)[1u];
    disp = (vec2<f32>(cos((_e32 * _e34)), sin((_e38 * _e40))) * _e30);
    let _e45 = (*p);
    let _e46 = inv;
    let _e47 = disp;
    param = (_e45 + (_e47 * _e46));
    let _e50 = getToColor((&param));
    texTo = _e50;
    let _e51 = (*p);
    let _e53 = uniforms.progress;
    let _e54 = disp;
    param_1 = (_e51 + (_e54 * _e53));
    let _e57 = getFromColor((&param_1));
    fromCenter = _e57;
    let _e58 = (*p);
    let _e60 = uniforms.progress;
    let _e61 = disp;
    let _e64 = uniforms.colorSeparation;
    param_2 = (_e58 + ((_e61 * _e60) * (1f - _e64)));
    let _e68 = getFromColor((&param_2));
    let _e71 = fromCenter[1u];
    let _e72 = (*p);
    let _e74 = uniforms.progress;
    let _e75 = disp;
    let _e78 = uniforms.colorSeparation;
    param_3 = (_e72 + ((_e75 * _e74) * (1f + _e78)));
    let _e82 = getFromColor((&param_3));
    let _e85 = fromCenter[3u];
    texFrom = vec4<f32>(_e68.x, _e71, _e82.z, _e85);
    let _e87 = texTo;
    let _e89 = uniforms.progress;
    let _e91 = texFrom;
    let _e92 = inv;
    return ((_e87 * _e89) + (_e91 * _e92));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.size = params.size;
    uniforms.zoom = params.zoom;
    uniforms.colorSeparation = params.color_separation;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
