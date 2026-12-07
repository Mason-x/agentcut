// Adapted from gl-transitions@3.7.0 (Chessboard)
struct Params {
    grid_num: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    grid_num: f32,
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
    var st: vec2<f32>;
    var idx: vec2<f32>;
    var grid: vec2<f32>;
    var a: vec4<f32>;
    var param: vec2<f32>;
    var b: vec4<f32>;
    var param_1: vec2<f32>;
    var checker: f32;
    var mixFactor: f32;
    var local: f32;
    var local_1: f32;

    let _e26 = (*uv_2);
    let _e28 = uniforms.grid_num;
    st = (_e26 * _e28);
    let _e30 = st;
    idx = floor(_e30);
    let _e32 = st;
    grid = fract(_e32);
    let _e34 = (*uv_2);
    param = _e34;
    let _e35 = getFromColor((&param));
    a = _e35;
    let _e36 = (*uv_2);
    param_1 = _e36;
    let _e37 = getToColor((&param_1));
    b = _e37;
    let _e39 = idx[0u];
    let _e41 = idx[1u];
    let _e42 = (_e39 + _e41);
    checker = (_e42 - (floor((_e42 / 2f)) * 2f));
    let _e48 = uniforms.progress;
    if (_e48 <= 0.5f) {
        let _e50 = checker;
        if (_e50 > 0.5f) {
            let _e53 = grid[0u];
            let _e55 = uniforms.progress;
            local = step(_e53, (_e55 * 2f));
        } else {
            local = 0f;
        }
        let _e58 = local;
        mixFactor = _e58;
    } else {
        let _e59 = checker;
        if (_e59 < 0.5f) {
            let _e62 = grid[0u];
            let _e64 = uniforms.progress;
            local_1 = step(_e62, ((_e64 - 0.5f) * 2f));
        } else {
            local_1 = 1f;
        }
        let _e68 = local_1;
        mixFactor = _e68;
    }
    let _e69 = a;
    let _e70 = b;
    let _e71 = mixFactor;
    return mix(_e69, _e70, vec4(_e71));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.grid_num = params.grid_num;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
