// Adapted from gl-transitions@3.7.0 (SnakeBlockWipe)
struct Params {
    grid_x: f32,
    grid_y: f32,
    vertical: f32,
    smoothness: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    grid: vec2<i32>,
    vertical: i32,
    smoothness: f32,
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
    var a: vec4<f32>;
    var param: vec2<f32>;
    var b: vec4<f32>;
    var param_1: vec2<f32>;
    var g: vec2<f32>;
    var cell: vec2<f32>;
    var lines: f32;
    var local: f32;
    var len: f32;
    var local_1: f32;
    var line: f32;
    var local_2: f32;
    var pos: f32;
    var local_3: f32;
    var order: f32;
    var n: f32;
    var w: f32;
    var m: f32;
    var c: vec4<f32>;
    var local_4: vec4<f32>;

    let _e40 = (*uv_2);
    param = _e40;
    let _e41 = getFromColor((&param));
    a = _e41;
    let _e42 = (*uv_2);
    param_1 = _e42;
    let _e43 = getToColor((&param_1));
    b = _e43;
    let _e45 = uniforms.grid;
    g = max(vec2<f32>(_e45), vec2(1f));
    let _e50 = (*uv_2)[0u];
    let _e52 = (*uv_2)[1u];
    let _e55 = g;
    let _e58 = g;
    cell = min(floor((vec2<f32>(_e50, (1f - _e52)) * _e55)), (_e58 - vec2(1f)));
    let _e63 = uniforms.vertical;
    if (_e63 != 0i) {
        let _e66 = g[0u];
        local = _e66;
    } else {
        let _e68 = g[1u];
        local = _e68;
    }
    let _e69 = local;
    lines = _e69;
    let _e71 = uniforms.vertical;
    if (_e71 != 0i) {
        let _e74 = g[1u];
        local_1 = _e74;
    } else {
        let _e76 = g[0u];
        local_1 = _e76;
    }
    let _e77 = local_1;
    len = _e77;
    let _e79 = uniforms.vertical;
    if (_e79 != 0i) {
        let _e82 = cell[0u];
        local_2 = _e82;
    } else {
        let _e84 = cell[1u];
        local_2 = _e84;
    }
    let _e85 = local_2;
    line = _e85;
    let _e87 = uniforms.vertical;
    if (_e87 != 0i) {
        let _e90 = cell[1u];
        local_3 = _e90;
    } else {
        let _e92 = cell[0u];
        local_3 = _e92;
    }
    let _e93 = local_3;
    pos = _e93;
    let _e94 = line;
    if ((_e94 - (floor((_e94 / 2f)) * 2f)) > 0.5f) {
        let _e100 = len;
        let _e102 = pos;
        pos = ((_e100 - 1f) - _e102);
    }
    let _e104 = line;
    let _e105 = len;
    let _e107 = pos;
    order = ((_e104 * _e105) + _e107);
    let _e109 = lines;
    let _e110 = len;
    n = (_e109 * _e110);
    let _e113 = uniforms.smoothness;
    w = max(_e113, 0.001f);
    let _e116 = uniforms.progress;
    let _e117 = n;
    let _e119 = w;
    let _e122 = order;
    let _e124 = w;
    m = clamp((((_e116 * ((_e117 - 1f) + _e119)) - _e122) / _e124), 0f, 1f);
    let _e127 = a;
    let _e130 = a[3u];
    let _e131 = (_e127.xyz * _e130);
    let _e133 = a[3u];
    let _e138 = b;
    let _e141 = b[3u];
    let _e142 = (_e138.xyz * _e141);
    let _e144 = b[3u];
    let _e149 = m;
    c = mix(vec4<f32>(_e131.x, _e131.y, _e131.z, _e133), vec4<f32>(_e142.x, _e142.y, _e142.z, _e144), vec4(_e149));
    let _e153 = c[3u];
    if (_e153 > 0f) {
        let _e155 = c;
        let _e158 = c[3u];
        let _e160 = (_e155.xyz / vec3(_e158));
        let _e162 = c[3u];
        local_4 = vec4<f32>(_e160.x, _e160.y, _e160.z, _e162);
    } else {
        local_4 = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e167 = local_4;
    return _e167;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.grid = vec2<i32>(i32(round(params.grid_x)), i32(round(params.grid_y)));
    uniforms.vertical = select(0i, 1i, params.vertical >= 0.5);
    uniforms.smoothness = params.smoothness;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
