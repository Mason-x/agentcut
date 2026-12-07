// Adapted from gl-transitions@3.7.0 (Choppy)
struct Params {
    waves: f32,
    size: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    waves: f32,
    size: f32,
}

var<private> uniforms: GlUniforms;


fn getToColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn pm(c: ptr<function, vec4<f32>>) -> vec4<f32> {
    let _e60 = (*c);
    let _e63 = (*c)[3u];
    let _e64 = (_e60.xyz * _e63);
    let _e66 = (*c)[3u];
    return vec4<f32>(_e64.x, _e64.y, _e64.z, _e66);
}

fn getFromColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn mirror(v: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e60 = (*v);
    let _e61 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e60 - (floor((_e60 / _e61)) * _e61)))));
}

fn gl_hash(p: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e61 = (*p);
    p3_ = fract((_e61.xyx * 0.1031f));
    let _e65 = p3_;
    let _e66 = p3_;
    let _e71 = p3_;
    p3_ = (_e71 + vec3(dot(_e65, (_e66.yzx + vec3(33.33f)))));
    let _e75 = p3_[0u];
    let _e77 = p3_[1u];
    let _e80 = p3_[2u];
    return fract(((_e75 + _e77) * _e80));
}

fn noiseSlope(p_1: ptr<function, vec2<f32>>) -> vec2<f32> {
    var i: vec2<f32>;
    var f: vec2<f32>;
    var u: vec2<f32>;
    var du: vec2<f32>;
    var a: f32;
    var param: vec2<f32>;
    var b: f32;
    var param_1: vec2<f32>;
    var c_1: f32;
    var param_2: vec2<f32>;
    var d: f32;
    var param_3: vec2<f32>;

    let _e72 = (*p_1);
    i = floor(_e72);
    let _e74 = (*p_1);
    let _e75 = i;
    f = (_e74 - _e75);
    let _e77 = f;
    let _e78 = f;
    let _e80 = f;
    let _e82 = f;
    let _e83 = f;
    u = (((_e77 * _e78) * _e80) * ((_e82 * ((_e83 * 6f) - vec2(15f))) + vec2(10f)));
    let _e91 = f;
    let _e93 = f;
    let _e95 = f;
    let _e99 = f;
    du = ((((_e91 * 24f) * _e93) * (vec2(1f) - _e95)) * (vec2(1f) - _e99));
    let _e103 = i;
    param = _e103;
    let _e104 = gl_hash((&param));
    a = _e104;
    let _e105 = i;
    param_1 = (_e105 + vec2<f32>(1f, 0f));
    let _e107 = gl_hash((&param_1));
    b = _e107;
    let _e108 = i;
    param_2 = (_e108 + vec2<f32>(0f, 1f));
    let _e110 = gl_hash((&param_2));
    c_1 = _e110;
    let _e111 = i;
    param_3 = (_e111 + vec2(1f));
    let _e114 = gl_hash((&param_3));
    d = _e114;
    let _e115 = du;
    let _e116 = b;
    let _e117 = a;
    let _e119 = d;
    let _e120 = c_1;
    let _e123 = u[1u];
    let _e125 = c_1;
    let _e126 = a;
    let _e128 = d;
    let _e129 = b;
    let _e132 = u[0u];
    return (_e115 * vec2<f32>(mix((_e116 - _e117), (_e119 - _e120), _e123), mix((_e125 - _e126), (_e128 - _e129), _e132)));
}

fn swell(w: ptr<function, vec2<f32>>, chop: ptr<function, f32>) -> vec2<f32> {
    var param_4: vec2<f32>;
    var param_5: vec2<f32>;

    let _e63 = (*w);
    let _e64 = (*w);
    param_4 = (_e63 + (vec2<f32>(0.35f, 0.08f) * _e64.yx));
    let _e68 = noiseSlope((&param_4));
    let _e69 = (*chop);
    let _e70 = (*w);
    let _e71 = (*w);
    param_5 = (((_e70 + (vec2<f32>(-0.4f, -0.1f) * _e71.yx)) * 2.1f) + vec2(5f));
    let _e78 = noiseSlope((&param_5));
    return (_e68 + (_e78 * _e69));
}

fn gl_look(uv_2: ptr<function, vec2<f32>>, e: ptr<function, f32>) -> vec4<f32> {
    var p_2: f32;
    var z: f32;
    var w_1: vec2<f32>;
    var chop_1: f32;
    var t: f32;
    var g: vec2<f32>;
    var param_6: vec2<f32>;
    var param_7: f32;
    var s: f32;
    var param_8: vec2<f32>;
    var param_9: f32;
    var o: vec2<f32>;
    var h: f32;
    var h2_: f32;
    var m: f32;
    var c_2: vec4<f32>;
    var param_10: vec2<f32>;
    var param_11: vec2<f32>;
    var param_12: vec4<f32>;
    var param_13: vec2<f32>;
    var param_14: vec2<f32>;
    var param_15: vec4<f32>;

    let _e84 = uniforms.progress;
    p_2 = _e84;
    let _e86 = (*uv_2)[1u];
    z = (1.35f - _e86);
    let _e89 = (*uv_2)[0u];
    let _e92 = uniforms.ratio;
    let _e94 = z;
    let _e98 = z;
    let _e104 = uniforms.size;
    w_1 = (vec2<f32>(((((_e89 - 0.5f) * _e92) / (_e94 + 0.1f)) * 3.2f), (-11f * log((_e98 + 0.4f)))) / vec2(max(_e104, 0.1f)));
    let _e108 = z;
    chop_1 = (0.95f * smoothstep(0.2f, 0.7f, _e108));
    let _e111 = p_2;
    t = (_e111 * 3.5f);
    let _e113 = w_1;
    let _e114 = t;
    let _e116 = t;
    param_6 = (_e113 + vec2<f32>((0.4f * _e114), -(_e116)));
    let _e120 = chop_1;
    param_7 = _e120;
    let _e121 = swell((&param_6), (&param_7));
    g = _e121;
    let _e123 = g[1u];
    let _e124 = w_1;
    let _e126 = t;
    let _e128 = t;
    param_8 = (((_e124 * 1.17f) + vec2<f32>((-0.5f * _e126), (-0.6f * _e128))) + vec2(11f));
    let _e134 = chop_1;
    param_9 = _e134;
    let _e135 = swell((&param_8), (&param_9));
    s = (_e123 + _e135.y);
    let _e139 = uniforms.waves;
    let _e140 = (*e);
    let _e143 = g[0u];
    let _e145 = s;
    let _e147 = z;
    o = (vec2<f32>((0.012f * _e143), ((0.075f * _e145) * (0.6f + (0.5f * _e147)))) * (_e139 * _e140));
    let _e153 = p_2;
    h = (_e153 - 0.5f);
    let _e155 = h;
    let _e156 = h;
    h2_ = (_e155 * _e156);
    let _e158 = s;
    let _e159 = h;
    let _e162 = h;
    let _e164 = h2_;
    let _e166 = h2_;
    m = smoothstep(-0.1f, 0.1f, ((_e158 + (8.6f * _e159)) + (((60f * _e162) * _e164) * _e166)));
    let _e170 = (*uv_2);
    let _e171 = o;
    param_10 = (_e170 + _e171);
    let _e173 = mirror((&param_10));
    param_11 = _e173;
    let _e174 = getFromColor((&param_11));
    param_12 = _e174;
    let _e175 = pm((&param_12));
    let _e176 = (*uv_2);
    let _e177 = o;
    let _e179 = (*e);
    param_13 = ((_e176 + _e177) + vec2<f32>(0f, (0.04f * _e179)));
    let _e183 = mirror((&param_13));
    param_14 = _e183;
    let _e184 = getToColor((&param_14));
    param_15 = _e184;
    let _e185 = pm((&param_15));
    let _e186 = m;
    c_2 = mix(_e175, _e185, vec4(_e186));
    let _e189 = (*e);
    let _e191 = s;
    let _e195 = c_2;
    let _e197 = (_e195.xyz * (1f + ((0.1f * _e189) * clamp(_e191, -2f, 2f))));
    c_2[0u] = _e197.x;
    c_2[1u] = _e197.y;
    c_2[2u] = _e197.z;
    let _e204 = c_2;
    return _e204;
}

fn gl_transition(uv_3: ptr<function, vec2<f32>>) -> vec4<f32> {
    var e_1: f32;
    var c_3: vec4<f32>;
    var i_1: i32;
    var k: f32;
    var param_16: vec2<f32>;
    var param_17: f32;
    var local: vec4<f32>;

    let _e68 = uniforms.progress;
    let _e71 = uniforms.progress;
    e_1 = (smoothstep(0f, 0.4f, _e68) * (1f - smoothstep(0.55f, 1f, _e71)));
    c_3 = vec4<f32>(0f, 0f, 0f, 0f);
    i_1 = 0i;
    loop {
        let _e75 = i_1;
        if (_e75 < 4i) {
            let _e77 = i_1;
            k = (((f32(_e77) + 0.5f) / 4f) - 0.5f);
            let _e82 = (*uv_3);
            let _e83 = e_1;
            let _e87 = k;
            let _e90 = uniforms.ratio;
            let _e92 = k;
            param_16 = (_e82 + (vec2<f32>(((0.4f * _e87) / _e90), _e92) * (0.0018f * min((6f * _e83), 1f))));
            let _e96 = e_1;
            param_17 = _e96;
            let _e97 = gl_look((&param_16), (&param_17));
            let _e98 = c_3;
            c_3 = (_e98 + _e97);
            continue;
        } else {
            break;
        }
        continuing {
            let _e100 = i_1;
            i_1 = (_e100 + 1i);
        }
    }
    let _e103 = c_3[3u];
    if (_e103 > 0f) {
        let _e105 = c_3;
        let _e108 = c_3[3u];
        let _e112 = min((_e105.xyz / vec3(_e108)), vec3(1f));
        let _e114 = c_3[3u];
        local = vec4<f32>(_e112.x, _e112.y, _e112.z, (_e114 / 4f));
    } else {
        local = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e120 = local;
    return _e120;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.waves = params.waves;
    uniforms.size = params.size;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
