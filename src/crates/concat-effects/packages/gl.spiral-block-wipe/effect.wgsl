// Adapted from gl-transitions@3.7.0 (SpiralBlockWipe)
struct Params {
    grid_x: f32,
    grid_y: f32,
    inward: f32,
    clockwise: f32,
    smoothness: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    grid: vec2<i32>,
    inward: i32,
    clockwise: i32,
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

fn spiralIndex(c: ptr<function, vec2<f32>>, n: ptr<function, vec2<f32>>) -> f32 {
    var k: f32;
    var s: vec2<f32>;
    var l: vec2<f32>;
    var before: f32;
    var along: f32;

    let _e29 = (*c)[0u];
    let _e31 = (*c)[1u];
    let _e34 = (*n)[0u];
    let _e37 = (*c)[0u];
    let _e40 = (*n)[1u];
    let _e43 = (*c)[1u];
    k = min(min(_e29, _e31), min(((_e34 - 1f) - _e37), ((_e40 - 1f) - _e43)));
    let _e47 = (*n);
    let _e48 = k;
    s = (_e47 - vec2((2f * _e48)));
    let _e52 = (*c);
    let _e53 = k;
    l = (_e52 - vec2(_e53));
    let _e57 = (*n)[0u];
    let _e59 = (*n)[1u];
    let _e62 = s[0u];
    let _e64 = s[1u];
    before = ((_e57 * _e59) - (_e62 * _e64));
    let _e68 = l[1u];
    if (_e68 == 0f) {
        let _e71 = l[0u];
        along = _e71;
    } else {
        let _e73 = l[0u];
        let _e75 = s[0u];
        if (_e73 == (_e75 - 1f)) {
            let _e79 = s[0u];
            let _e82 = l[1u];
            along = ((_e79 - 1f) + _e82);
        } else {
            let _e85 = l[1u];
            let _e87 = s[1u];
            if (_e85 == (_e87 - 1f)) {
                let _e91 = s[0u];
                let _e94 = s[1u];
                let _e98 = l[0u];
                along = ((((2f * _e91) + _e94) - 3f) - _e98);
            } else {
                let _e101 = s[0u];
                let _e105 = s[1u];
                let _e110 = l[1u];
                along = (((2f * (_e101 - 1f)) + (2f * (_e105 - 1f))) - _e110);
            }
        }
    }
    let _e112 = before;
    let _e113 = along;
    return (_e112 + _e113);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var n_1: vec2<f32>;
    var c_1: vec2<f32>;
    var count: f32;
    var i: f32;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var w: f32;
    var o: f32;
    var x: f32;
    var m: f32;
    var local: f32;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var a: vec4<f32>;
    var param_4: vec2<f32>;
    var b: vec4<f32>;
    var param_5: vec2<f32>;
    var col: vec4<f32>;
    var local_1: vec4<f32>;

    let _e42 = uniforms.grid;
    n_1 = max(vec2<f32>(_e42), vec2<f32>(1f, 1f));
    let _e46 = (*uv_2)[0u];
    let _e48 = (*uv_2)[1u];
    let _e51 = n_1;
    let _e54 = n_1;
    c_1 = min(floor((vec2<f32>(_e46, (1f - _e48)) * _e51)), (_e54 - vec2(1f)));
    let _e59 = uniforms.clockwise;
    let _e62 = uniforms.inward;
    if ((_e59 != 0i) != (_e62 != 0i)) {
        let _e65 = c_1;
        c_1 = _e65.yx;
        let _e67 = n_1;
        n_1 = _e67.yx;
    }
    let _e70 = n_1[0u];
    let _e72 = n_1[1u];
    count = (_e70 * _e72);
    let _e74 = c_1;
    param = _e74;
    let _e75 = n_1;
    param_1 = _e75;
    let _e76 = spiralIndex((&param), (&param_1));
    i = _e76;
    let _e78 = uniforms.inward;
    if !((_e78 != 0i)) {
        let _e81 = count;
        let _e83 = i;
        i = ((_e81 - 1f) - _e83);
    }
    let _e86 = uniforms.smoothness;
    let _e88 = count;
    w = (max(_e86, 0f) * _e88);
    let _e90 = w;
    o = max((0.5f * (1f - _e90)), 0f);
    let _e95 = uniforms.progress;
    let _e96 = count;
    let _e98 = o;
    let _e101 = w;
    let _e104 = i;
    let _e106 = o;
    x = (((_e95 * (((_e96 - 1f) + (2f * _e98)) + _e101)) - _e104) - _e106);
    let _e108 = w;
    if (_e108 > 0f) {
        let _e110 = w;
        let _e111 = x;
        local = smoothstep(0f, _e110, _e111);
    } else {
        let _e113 = x;
        local = step(0f, _e113);
    }
    let _e115 = local;
    m = _e115;
    let _e116 = m;
    if (_e116 <= 0f) {
        let _e118 = (*uv_2);
        param_2 = _e118;
        let _e119 = getFromColor((&param_2));
        return _e119;
    }
    let _e120 = m;
    if (_e120 >= 1f) {
        let _e122 = (*uv_2);
        param_3 = _e122;
        let _e123 = getToColor((&param_3));
        return _e123;
    }
    let _e124 = (*uv_2);
    param_4 = _e124;
    let _e125 = getFromColor((&param_4));
    a = _e125;
    let _e126 = (*uv_2);
    param_5 = _e126;
    let _e127 = getToColor((&param_5));
    b = _e127;
    let _e128 = a;
    let _e131 = a[3u];
    let _e132 = (_e128.xyz * _e131);
    let _e134 = a[3u];
    let _e139 = b;
    let _e142 = b[3u];
    let _e143 = (_e139.xyz * _e142);
    let _e145 = b[3u];
    let _e150 = m;
    col = mix(vec4<f32>(_e132.x, _e132.y, _e132.z, _e134), vec4<f32>(_e143.x, _e143.y, _e143.z, _e145), vec4(_e150));
    let _e154 = col[3u];
    if (_e154 > 0f) {
        let _e156 = col;
        let _e159 = col[3u];
        let _e161 = (_e156.xyz / vec3(_e159));
        let _e163 = col[3u];
        local_1 = vec4<f32>(_e161.x, _e161.y, _e161.z, _e163);
    } else {
        local_1 = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e168 = local_1;
    return _e168;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.grid = vec2<i32>(i32(round(params.grid_x)), i32(round(params.grid_y)));
    uniforms.inward = select(0i, 1i, params.inward >= 0.5);
    uniforms.clockwise = select(0i, 1i, params.clockwise >= 0.5);
    uniforms.smoothness = params.smoothness;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
