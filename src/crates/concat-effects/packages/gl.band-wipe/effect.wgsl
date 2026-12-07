// Adapted from gl-transitions@3.7.0 (BandWipe)
struct Params {
    bands: f32,
    vertical: f32,
    smoothness: f32,
    stagger: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    bands: i32,
    vertical: i32,
    smoothness: f32,
    stagger: f32,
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

fn bandMask(i: ptr<function, f32>, n: ptr<function, f32>, a: ptr<function, f32>, l: ptr<function, f32>, s: ptr<function, f32>) -> f32 {
    var k: f32;
    var local: f32;
    var g: f32;
    var t: f32;
    var x: f32;
    var local_1: f32;
    var c: f32;

    let _e36 = uniforms.vertical;
    if (_e36 != 0i) {
        let _e38 = (*i);
        local = _e38;
    } else {
        let _e39 = (*n);
        let _e41 = (*i);
        local = ((_e39 - 1f) - _e41);
    }
    let _e43 = local;
    k = _e43;
    let _e45 = uniforms.stagger;
    g = clamp(_e45, 0f, 0.95f);
    let _e48 = uniforms.progress;
    let _e49 = g;
    let _e50 = k;
    let _e52 = (*n);
    let _e57 = g;
    t = clamp(((_e48 - ((_e49 * _e50) / max((_e52 - 1f), 1f))) / (1f - _e57)), 0f, 1f);
    let _e61 = t;
    let _e62 = t;
    let _e63 = t;
    let _e65 = t;
    t = mix(_e61, ((_e62 * _e63) * (3f - (2f * _e65))), 0.5f);
    let _e70 = (*i);
    if ((_e70 - (floor((_e70 / 2f)) * 2f)) > 0.5f) {
        let _e76 = (*l);
        let _e77 = (*a);
        local_1 = (_e76 - _e77);
    } else {
        let _e79 = (*a);
        local_1 = _e79;
    }
    let _e80 = local_1;
    x = _e80;
    let _e81 = (*s);
    let _e83 = (*l);
    let _e84 = (*s);
    let _e86 = t;
    c = mix(-(_e81), (_e83 + _e84), _e86);
    let _e88 = c;
    let _e89 = (*s);
    let _e91 = c;
    let _e92 = (*s);
    let _e94 = x;
    return (1f - smoothstep((_e88 - _e89), (_e91 + _e92), _e94));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var n_1: f32;
    var local_2: i32;
    var along: f32;
    var local_3: f32;
    var across: f32;
    var local_4: f32;
    var l_1: f32;
    var local_5: f32;
    var aaAcross: f32;
    var local_6: f32;
    var s_1: f32;
    var f: f32;
    var i_1: f32;
    var m: f32;
    var param: f32;
    var param_1: f32;
    var param_2: f32;
    var param_3: f32;
    var param_4: f32;
    var fr: f32;
    var edge: f32;
    var j: f32;
    var local_7: f32;
    var param_5: f32;
    var param_6: f32;
    var param_7: f32;
    var param_8: f32;
    var param_9: f32;
    var param_10: vec2<f32>;
    var param_11: vec2<f32>;
    var a_1: vec4<f32>;
    var param_12: vec2<f32>;
    var b: vec4<f32>;
    var param_13: vec2<f32>;
    var c_1: vec4<f32>;
    var local_8: vec4<f32>;

    let _e61 = uniforms.bands;
    if (_e61 < 1i) {
        local_2 = 1i;
    } else {
        let _e64 = uniforms.bands;
        local_2 = _e64;
    }
    let _e65 = local_2;
    n_1 = f32(_e65);
    let _e68 = uniforms.vertical;
    if (_e68 != 0i) {
        let _e71 = (*uv_2)[1u];
        local_3 = _e71;
    } else {
        let _e73 = (*uv_2)[0u];
        let _e75 = uniforms.ratio;
        local_3 = (_e73 * _e75);
    }
    let _e77 = local_3;
    along = _e77;
    let _e79 = uniforms.vertical;
    if (_e79 != 0i) {
        let _e82 = (*uv_2)[0u];
        local_4 = _e82;
    } else {
        let _e84 = (*uv_2)[1u];
        local_4 = _e84;
    }
    let _e85 = local_4;
    across = _e85;
    let _e87 = uniforms.vertical;
    if (_e87 != 0i) {
        local_5 = 1f;
    } else {
        let _e90 = uniforms.ratio;
        local_5 = _e90;
    }
    let _e91 = local_5;
    l_1 = _e91;
    let _e93 = uniforms.vertical;
    if (_e93 != 0i) {
        let _e96 = uniforms.ratio;
        local_6 = (0.0015f / _e96);
    } else {
        local_6 = 0.0015f;
    }
    let _e98 = local_6;
    aaAcross = _e98;
    let _e100 = uniforms.smoothness;
    s_1 = max(_e100, 0.0015f);
    let _e102 = across;
    let _e103 = n_1;
    f = (_e102 * _e103);
    let _e105 = f;
    let _e107 = n_1;
    i_1 = clamp(floor(_e105), 0f, (_e107 - 1f));
    let _e110 = i_1;
    param = _e110;
    let _e111 = n_1;
    param_1 = _e111;
    let _e112 = along;
    param_2 = _e112;
    let _e113 = l_1;
    param_3 = _e113;
    let _e114 = s_1;
    param_4 = _e114;
    let _e115 = bandMask((&param), (&param_1), (&param_2), (&param_3), (&param_4));
    m = _e115;
    let _e116 = f;
    let _e117 = i_1;
    fr = (_e116 - _e117);
    let _e119 = fr;
    let _e120 = fr;
    let _e123 = n_1;
    edge = (min(_e119, (1f - _e120)) / _e123);
    let _e125 = edge;
    let _e126 = aaAcross;
    if (_e125 < _e126) {
        let _e128 = fr;
        if (_e128 < 0.5f) {
            let _e130 = i_1;
            local_7 = (_e130 - 1f);
        } else {
            let _e132 = i_1;
            local_7 = (_e132 + 1f);
        }
        let _e134 = local_7;
        let _e135 = n_1;
        j = clamp(_e134, 0f, (_e135 - 1f));
        let _e138 = j;
        param_5 = _e138;
        let _e139 = n_1;
        param_6 = _e139;
        let _e140 = along;
        param_7 = _e140;
        let _e141 = l_1;
        param_8 = _e141;
        let _e142 = s_1;
        param_9 = _e142;
        let _e143 = bandMask((&param_5), (&param_6), (&param_7), (&param_8), (&param_9));
        let _e144 = m;
        let _e145 = aaAcross;
        let _e146 = edge;
        m = mix(_e143, _e144, (0.5f + (0.5f * smoothstep(0f, _e145, _e146))));
    }
    let _e151 = m;
    if (_e151 <= 0f) {
        let _e153 = (*uv_2);
        param_10 = _e153;
        let _e154 = getFromColor((&param_10));
        return _e154;
    }
    let _e155 = m;
    if (_e155 >= 1f) {
        let _e157 = (*uv_2);
        param_11 = _e157;
        let _e158 = getToColor((&param_11));
        return _e158;
    }
    let _e159 = (*uv_2);
    param_12 = _e159;
    let _e160 = getFromColor((&param_12));
    a_1 = _e160;
    let _e161 = (*uv_2);
    param_13 = _e161;
    let _e162 = getToColor((&param_13));
    b = _e162;
    let _e163 = a_1;
    let _e166 = a_1[3u];
    let _e167 = (_e163.xyz * _e166);
    let _e169 = a_1[3u];
    let _e174 = b;
    let _e177 = b[3u];
    let _e178 = (_e174.xyz * _e177);
    let _e180 = b[3u];
    let _e185 = m;
    c_1 = mix(vec4<f32>(_e167.x, _e167.y, _e167.z, _e169), vec4<f32>(_e178.x, _e178.y, _e178.z, _e180), vec4(_e185));
    let _e189 = c_1[3u];
    if (_e189 > 0f) {
        let _e191 = c_1;
        let _e194 = c_1[3u];
        let _e196 = (_e191.xyz / vec3(_e194));
        let _e198 = c_1[3u];
        local_8 = vec4<f32>(_e196.x, _e196.y, _e196.z, _e198);
    } else {
        local_8 = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e203 = local_8;
    return _e203;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.bands = i32(round(params.bands));
    uniforms.vertical = select(0i, 1i, params.vertical >= 0.5);
    uniforms.smoothness = params.smoothness;
    uniforms.stagger = params.stagger;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
