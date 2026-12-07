// Adapted from gl-transitions@3.7.0 (RectangleIris)
struct Params {
    bgcolor: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    bgcolor: vec4<f32>,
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
    var s: f32;
    var q: vec2<f32>;
    var bl: vec2<f32>;
    var tr: vec2<f32>;
    var dist: f32;
    var local: vec4<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;

    let _e28 = uniforms.progress;
    s = pow((2f * abs((_e28 - 0.5f))), 3f);
    let _e33 = (*uv_2);
    q = (_e33 / vec2<f32>(1f, 1f));
    let _e36 = uniforms.progress;
    let _e42 = q;
    bl = step(vec2((1f - (2f * abs((_e36 - 0.5f))))), (_e42 + vec2(0.25f)));
    let _e47 = uniforms.progress;
    let _e53 = q;
    tr = step(vec2((1f - (2f * abs((_e47 - 0.5f))))), (vec2(1.25f) - _e53));
    let _e58 = bl[0u];
    let _e60 = bl[1u];
    let _e63 = tr[0u];
    let _e66 = tr[1u];
    dist = length((1f - (((_e58 * _e60) * _e63) * _e66)));
    let _e71 = uniforms.progress;
    if (_e71 < 0.5f) {
        let _e73 = (*uv_2);
        param = _e73;
        let _e74 = getFromColor((&param));
        local = _e74;
    } else {
        let _e75 = (*uv_2);
        param_1 = _e75;
        let _e76 = getToColor((&param_1));
        local = _e76;
    }
    let _e77 = local;
    let _e79 = uniforms.bgcolor;
    let _e80 = s;
    let _e81 = dist;
    return mix(_e77, _e79, vec4(step(_e80, _e81)));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.bgcolor = params.bgcolor;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
