// Adapted from gl-transitions@3.7.0 (RectangleCover)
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

fn gl_transition(p: ptr<function, vec2<f32>>) -> vec4<f32> {
    var s: f32;
    var sq: vec2<f32>;
    var bl: vec2<f32>;
    var dist: f32;
    var tr: vec2<f32>;
    var local: vec4<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;

    let _e28 = uniforms.progress;
    s = pow((2f * abs((_e28 - 0.5f))), 3f);
    let _e33 = (*p);
    sq = (_e33 / vec2<f32>(1f, 1f));
    let _e36 = uniforms.progress;
    let _e41 = sq;
    bl = step(vec2(abs((1f - (2f * _e36)))), (_e41 + vec2(0.25f)));
    let _e46 = bl[0u];
    let _e48 = bl[1u];
    dist = (_e46 * _e48);
    let _e51 = uniforms.progress;
    let _e56 = sq;
    tr = step(vec2(abs((1f - (2f * _e51)))), (vec2(1.25f) - _e56));
    let _e61 = tr[0u];
    let _e64 = tr[1u];
    let _e66 = dist;
    dist = (_e66 * ((1f * _e61) * _e64));
    let _e69 = uniforms.progress;
    if (_e69 < 0.5f) {
        let _e71 = (*p);
        param = _e71;
        let _e72 = getFromColor((&param));
        local = _e72;
    } else {
        let _e73 = (*p);
        param_1 = _e73;
        let _e74 = getToColor((&param_1));
        local = _e74;
    }
    let _e75 = local;
    let _e77 = uniforms.bgcolor;
    let _e78 = s;
    let _e79 = dist;
    return mix(_e75, _e77, vec4(step(_e78, _e79)));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.bgcolor = params.bgcolor;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
