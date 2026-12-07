// Adapted from gl-transitions@3.7.0 (GalacticYear)
struct Params {
    lean: f32,
    stars: f32,
    glow: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    lean: f32,
    stars: f32,
    glow: f32,
}

var<private> uniforms: GlUniforms;


fn gl_hash(p: ptr<function, vec2<f32>>) -> vec2<f32> {
    var a: vec3<f32>;

    let _e58 = (*p);
    a = fract((_e58.xyx * vec3<f32>(0.1031f, 0.103f, 0.0973f)));
    let _e62 = a;
    let _e63 = a;
    let _e68 = a;
    a = (_e68 + vec3(dot(_e62, (_e63.yzx + vec3(33.33f)))));
    let _e71 = a;
    let _e73 = a;
    let _e76 = a;
    return fract(((_e71.xx + _e73.yz) * _e76.zy));
}

fn getToColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn pm(c: ptr<function, vec4<f32>>) -> vec4<f32> {
    let _e57 = (*c);
    let _e60 = (*c)[3u];
    let _e61 = (_e57.xyz * _e60);
    let _e63 = (*c)[3u];
    return vec4<f32>(_e61.x, _e61.y, _e61.z, _e63);
}

fn getFromColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn mirror(v: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e57 = (*v);
    let _e58 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e57 - (floor((_e57 / _e58)) * _e58)))));
}

fn turn(v_1: ptr<function, vec2<f32>>, a_1: ptr<function, f32>) -> vec2<f32> {
    var c_1: f32;
    var s: f32;

    let _e60 = (*a_1);
    c_1 = cos(_e60);
    let _e62 = (*a_1);
    s = sin(_e62);
    let _e64 = c_1;
    let _e66 = (*v_1)[0u];
    let _e68 = s;
    let _e70 = (*v_1)[1u];
    let _e73 = c_1;
    let _e75 = (*v_1)[1u];
    let _e77 = s;
    let _e79 = (*v_1)[0u];
    return vec2<f32>(((_e64 * _e66) + (_e68 * _e70)), ((_e73 * _e75) - (_e77 * _e79)));
}

fn gl_look(p_1: ptr<function, vec2<f32>>, k: ptr<function, f32>) -> vec4<f32> {
    var q: vec2<f32>;
    var param: vec2<f32>;
    var param_1: f32;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var param_4: vec4<f32>;
    var param_5: vec2<f32>;
    var param_6: vec4<f32>;

    let _e66 = (*k);
    let _e68 = (*p_1);
    param = _e68;
    param_1 = (6.2831855f * _e66);
    let _e69 = turn((&param), (&param_1));
    let _e71 = uniforms.ratio;
    param_2 = ((_e69 / vec2<f32>(_e71, 1f)) + vec2(0.5f));
    let _e76 = mirror((&param_2));
    q = _e76;
    let _e77 = q;
    param_3 = _e77;
    let _e78 = getFromColor((&param_3));
    param_4 = _e78;
    let _e79 = pm((&param_4));
    let _e80 = q;
    param_5 = _e80;
    let _e81 = getToColor((&param_5));
    param_6 = _e81;
    let _e82 = pm((&param_6));
    let _e83 = (*k);
    return mix(_e79, _e82, vec4(smoothstep(0.3f, 0.6f, _e83)));
}

fn lap(r: ptr<function, f32>, t: ptr<function, f32>) -> f32 {
    var x: f32;

    let _e59 = (*t);
    let _e60 = (*r);
    x = clamp(((_e59 - (0.3f * sqrt(_e60))) / 0.7f), 0f, 1f);
    let _e66 = x;
    let _e67 = x;
    return smoothstep(0f, 1f, (_e66 * (1.35f - (0.35f * _e67))));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var e: f32;
    var asp: vec2<f32>;
    var p_2: vec2<f32>;
    var param_7: vec2<f32>;
    var param_8: f32;
    var param_9: vec2<f32>;
    var param_10: f32;
    var r_1: f32;
    var rr: f32;
    var c_2: vec4<f32>;
    var i: i32;
    var param_11: f32;
    var param_12: f32;
    var param_13: vec2<f32>;
    var param_14: f32;
    var k_1: f32;
    var param_15: f32;
    var param_16: f32;
    var g: vec2<f32>;
    var param_17: vec2<f32>;
    var param_18: f32;
    var sky: f32;
    var i_1: i32;
    var fi: f32;
    var v_2: vec2<f32>;
    var id: vec2<f32>;
    var h: vec2<f32>;
    var param_19: vec2<f32>;
    var mag: f32;
    var lum: f32;
    var lit: f32;

    let _e89 = uniforms.progress;
    e = sin((3.1415927f * _e89));
    let _e92 = e;
    let _e93 = e;
    e = (_e93 * _e92);
    let _e96 = uniforms.ratio;
    asp = vec2<f32>(_e96, 1f);
    let _e98 = (*uv_2);
    let _e101 = asp;
    let _e104 = uniforms.progress;
    param_7 = ((_e98 - vec2(0.5f)) * _e101);
    param_8 = (1.2f - (1.8f * _e104));
    let _e107 = turn((&param_7), (&param_8));
    p_2 = _e107;
    let _e109 = uniforms.lean;
    let _e110 = e;
    let _e115 = uniforms.lean;
    let _e116 = e;
    let _e120 = p_2;
    p_2 = (_e120 * vec2<f32>((1f / (1f + (_e109 * _e110))), (1f + (_e115 * _e116))));
    let _e123 = uniforms.progress;
    let _e126 = p_2;
    param_9 = _e126;
    param_10 = ((1.8f * _e123) - 1.2f);
    let _e127 = turn((&param_9), (&param_10));
    p_2 = _e127;
    let _e128 = p_2;
    r_1 = length(_e128);
    let _e130 = r_1;
    let _e132 = asp;
    rr = min(((2f * _e130) / length(_e132)), 1f);
    c_2 = vec4<f32>(0f, 0f, 0f, 0f);
    i = 0i;
    loop {
        let _e136 = i;
        if (_e136 < 14i) {
            let _e139 = uniforms.progress;
            let _e140 = i;
            let _e146 = e;
            let _e149 = rr;
            param_11 = _e149;
            param_12 = (_e139 + (((((f32(_e140) + 0.5f) / 14f) - 0.5f) * 0.04f) * _e146));
            let _e150 = lap((&param_11), (&param_12));
            let _e151 = p_2;
            param_13 = _e151;
            param_14 = _e150;
            let _e152 = gl_look((&param_13), (&param_14));
            let _e153 = c_2;
            c_2 = (_e153 + _e152);
            continue;
        } else {
            break;
        }
        continuing {
            let _e155 = i;
            i = (_e155 + 1i);
        }
    }
    let _e157 = c_2;
    c_2 = (_e157 / vec4(14f));
    let _e161 = c_2[3u];
    if (_e161 <= 0f) {
        return vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e164 = c_2[3u];
    let _e165 = c_2;
    let _e168 = (_e165.xyz / vec3(_e164));
    c_2[0u] = _e168.x;
    c_2[1u] = _e168.y;
    c_2[2u] = _e168.z;
    let _e175 = rr;
    param_15 = _e175;
    let _e177 = uniforms.progress;
    param_16 = _e177;
    let _e178 = lap((&param_15), (&param_16));
    k_1 = _e178;
    let _e179 = k_1;
    let _e181 = p_2;
    param_17 = _e181;
    param_18 = (6.2831855f * _e179);
    let _e182 = turn((&param_17), (&param_18));
    g = _e182;
    sky = 0f;
    i_1 = 0i;
    loop {
        let _e183 = i_1;
        if (_e183 < 2i) {
            let _e185 = i_1;
            fi = f32(_e185);
            let _e187 = g;
            let _e188 = fi;
            v_2 = (_e187 * (48f + (40f * _e188)));
            let _e192 = v_2;
            id = floor(_e192);
            let _e194 = id;
            let _e195 = fi;
            param_19 = (_e194 + vec2((17f * _e195)));
            let _e199 = gl_hash((&param_19));
            h = _e199;
            let _e200 = r_1;
            let _e207 = h[1u];
            mag = smoothstep((0.8f - (0.5f * exp((-(_e200) * 5f)))), 1f, _e207);
            let _e209 = mag;
            let _e210 = v_2;
            let _e211 = id;
            let _e215 = h;
            let _e222 = sky;
            sky = (_e222 + (_e209 * (1f - smoothstep(0f, 0.3f, length((((_e210 - _e211) - vec2(0.3f)) - (_e215 * 0.4f)))))));
            continue;
        } else {
            break;
        }
        continuing {
            let _e224 = i_1;
            i_1 = (_e224 + 1i);
        }
    }
    let _e226 = c_2;
    lum = dot(_e226.xyz, vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e229 = e;
    let _e231 = rr;
    let _e234 = lum;
    let _e238 = c_2;
    let _e240 = (_e238.xyz * (1f - (((0.4f * _e229) * smoothstep(0.1f, 0.9f, _e231)) * (1f - _e234))));
    c_2[0u] = _e240.x;
    c_2[1u] = _e240.y;
    c_2[2u] = _e240.z;
    let _e248 = uniforms.stars;
    let _e249 = sky;
    let _e252 = k_1;
    let _e254 = k_1;
    let _e257 = lum;
    let _e261 = lum;
    lit = ((((((_e248 * _e249) * 4f) * _e252) * (1f - _e254)) * (0.5f + (2.5f * _e257))) * (1f - smoothstep(0.35f, 0.75f, _e261)));
    let _e265 = e;
    let _e266 = lit;
    let _e267 = c_2;
    let _e271 = uniforms.glow;
    let _e273 = r_1;
    let _e281 = c_2;
    let _e283 = (_e281.xyz + (((_e267.xyz * _e266) + (vec3<f32>(1f, 0.86f, 0.62f) * ((_e271 * 0.6f) * exp((-(_e273) * 8f))))) * _e265));
    c_2[0u] = _e283.x;
    c_2[1u] = _e283.y;
    c_2[2u] = _e283.z;
    let _e290 = c_2;
    let _e293 = min(_e290.xyz, vec3(1f));
    let _e295 = c_2[3u];
    return vec4<f32>(_e293.x, _e293.y, _e293.z, _e295);
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.lean = params.lean;
    uniforms.stars = params.stars;
    uniforms.glow = params.glow;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
