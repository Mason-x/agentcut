// Adapted from gl-transitions@3.7.0 (Comb)
struct Params {
    strips: f32,
    vertical: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    strips: i32,
    vertical: i32,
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
    var a: f32;
    var local: f32;
    var b: f32;
    var local_1: f32;
    var dir: f32;
    var t: f32;
    var fa: f32;
    var local_2: vec2<f32>;
    var param: vec2<f32>;
    var ta: f32;
    var local_3: vec2<f32>;
    var param_1: vec2<f32>;

    let _e32 = uniforms.vertical;
    if (_e32 != 0i) {
        let _e35 = (*uv_2)[1u];
        local = _e35;
    } else {
        let _e37 = (*uv_2)[0u];
        local = _e37;
    }
    let _e38 = local;
    a = _e38;
    let _e40 = uniforms.vertical;
    if (_e40 != 0i) {
        let _e43 = (*uv_2)[0u];
        local_1 = _e43;
    } else {
        let _e45 = (*uv_2)[1u];
        local_1 = _e45;
    }
    let _e46 = local_1;
    b = _e46;
    let _e47 = b;
    let _e49 = uniforms.strips;
    let _e52 = floor((_e47 * f32(_e49)));
    dir = select(-1f, 1f, ((_e52 - (floor((_e52 / 2f)) * 2f)) < 0.5f));
    let _e60 = uniforms.progress;
    let _e62 = uniforms.progress;
    let _e64 = uniforms.progress;
    let _e67 = uniforms.progress;
    t = mix(_e60, ((_e62 * _e64) * (3f - (2f * _e67))), 0.6f);
    let _e72 = a;
    let _e73 = dir;
    let _e74 = t;
    fa = (_e72 - (_e73 * _e74));
    let _e77 = fa;
    let _e79 = fa;
    if ((_e77 >= 0f) && (_e79 <= 1f)) {
        let _e83 = uniforms.vertical;
        if (_e83 != 0i) {
            let _e85 = b;
            let _e86 = fa;
            local_2 = vec2<f32>(_e85, _e86);
        } else {
            let _e88 = fa;
            let _e89 = b;
            local_2 = vec2<f32>(_e88, _e89);
        }
        let _e91 = local_2;
        param = _e91;
        let _e92 = getFromColor((&param));
        return _e92;
    }
    let _e93 = fa;
    let _e94 = dir;
    ta = (_e93 + _e94);
    let _e97 = uniforms.vertical;
    if (_e97 != 0i) {
        let _e99 = b;
        let _e100 = ta;
        local_3 = vec2<f32>(_e99, _e100);
    } else {
        let _e102 = ta;
        let _e103 = b;
        local_3 = vec2<f32>(_e102, _e103);
    }
    let _e105 = local_3;
    param_1 = _e105;
    let _e106 = getToColor((&param_1));
    return _e106;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.strips = i32(round(params.strips));
    uniforms.vertical = select(0i, 1i, params.vertical >= 0.5);
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
