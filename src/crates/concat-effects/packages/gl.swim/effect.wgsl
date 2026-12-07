// Adapted from gl-transitions@3.7.0 (Swim)
struct Params {
    swing: f32,
    beats: f32,
    taper: f32,
    shading: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    swing: f32,
    beats: f32,
    taper: f32,
    shading: f32,
}

var<private> uniforms: GlUniforms;


fn getToColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn ddwave(u: ptr<function, f32>, amp: ptr<function, f32>, ph: ptr<function, f32>) -> f32 {
    var a: f32;

    let _e71 = (*u);
    let _e73 = (*ph);
    a = ((5.0265484f * _e71) - _e73);
    let _e75 = (*amp);
    let _e76 = a;
    let _e79 = (*u);
    let _e82 = a;
    let _e86 = (*u);
    let _e88 = (*u);
    let _e93 = a;
    return (_e75 * (((1.8f * sin(_e76)) + (((3.6f * _e79) * 5.0265484f) * cos(_e82))) - ((((0.1f + ((0.9f * _e86) * _e88)) * 5.0265484f) * 5.0265484f) * sin(_e93))));
}

fn dwave(u_1: ptr<function, f32>, amp_1: ptr<function, f32>, ph_1: ptr<function, f32>) -> f32 {
    let _e70 = (*amp_1);
    let _e71 = (*u_1);
    let _e73 = (*u_1);
    let _e75 = (*ph_1);
    let _e79 = (*u_1);
    let _e81 = (*u_1);
    let _e85 = (*u_1);
    let _e87 = (*ph_1);
    return (_e70 * (((1.8f * _e71) * sin(((5.0265484f * _e73) - _e75))) + (((0.1f + ((0.9f * _e79) * _e81)) * 5.0265484f) * cos(((5.0265484f * _e85) - _e87)))));
}

fn slope(u_2: ptr<function, f32>, amp_2: ptr<function, f32>, ph_2: ptr<function, f32>) -> f32 {
    var local: f32;
    var param: f32;
    var param_1: f32;
    var param_2: f32;

    let _e74 = (*u_2);
    if (_e74 < -0.1f) {
        local = 0f;
    } else {
        let _e76 = (*u_2);
        param = min(_e76, 0.8f);
        let _e78 = (*amp_2);
        param_1 = _e78;
        let _e79 = (*ph_2);
        param_2 = _e79;
        let _e80 = dwave((&param), (&param_1), (&param_2));
        local = _e80;
    }
    let _e81 = local;
    return _e81;
}

fn getFromColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn mirror(v: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e68 = (*v);
    let _e69 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e68 - (floor((_e68 / _e69)) * _e69)))));
}

fn trunk(u_3: ptr<function, f32>) -> f32 {
    let _e69 = uniforms.taper;
    let _e70 = (*u_3);
    return (1f - (_e69 * smoothstep(0.3f, 0.8f, _e70)));
}

fn profile(u_4: ptr<function, f32>, m: ptr<function, f32>) -> f32 {
    var h: f32;
    var body: f32;
    var param_3: f32;
    var fin: f32;
    var w: f32;
    var local_1: f32;

    let _e75 = (*u_4);
    h = pow(sin((1.5707964f * clamp((_e75 / 0.38f), 0f, 1f))), 0.6f);
    let _e81 = (*u_4);
    param_3 = _e81;
    let _e82 = trunk((&param_3));
    body = _e82;
    let _e84 = uniforms.taper;
    let _e86 = (*u_4);
    fin = mix((1f - _e84), 0.95f, smoothstep(0.8f, 0.97f, _e86));
    let _e89 = (*u_4);
    if (_e89 < 0.8f) {
        let _e91 = h;
        let _e92 = body;
        local_1 = (_e91 * _e92);
    } else {
        let _e94 = body;
        let _e95 = fin;
        local_1 = max(_e94, _e95);
    }
    let _e97 = local_1;
    w = _e97;
    let _e98 = w;
    let _e99 = (*m);
    return mix(1f, _e98, _e99);
}

fn fish(b: ptr<function, vec2<f32>>, len: ptr<function, f32>, hh: ptr<function, f32>, m_1: ptr<function, f32>) -> f32 {
    var e: f32;
    var hw: f32;
    var param_4: f32;
    var param_5: f32;
    var dw: f32;
    var param_6: f32;
    var param_7: f32;
    var param_8: f32;
    var param_9: f32;
    var side: f32;
    var tail: f32;
    var s: f32;

    e = 0.002f;
    let _e83 = (*hh);
    let _e85 = (*b)[0u];
    param_4 = _e85;
    let _e86 = (*m_1);
    param_5 = _e86;
    let _e87 = profile((&param_4), (&param_5));
    hw = (_e83 * _e87);
    let _e89 = (*hh);
    let _e91 = (*b)[0u];
    let _e92 = e;
    param_6 = (_e91 + _e92);
    let _e94 = (*m_1);
    param_7 = _e94;
    let _e95 = profile((&param_6), (&param_7));
    let _e97 = (*b)[0u];
    let _e98 = e;
    param_8 = (_e97 - _e98);
    let _e100 = (*m_1);
    param_9 = _e100;
    let _e101 = profile((&param_8), (&param_9));
    let _e104 = e;
    let _e106 = (*len);
    dw = clamp(((_e89 * (_e95 - _e101)) / ((2f * _e104) * _e106)), -4f, 4f);
    let _e111 = (*b)[1u];
    let _e113 = hw;
    let _e115 = dw;
    let _e116 = dw;
    side = ((abs(_e111) - _e113) / sqrt((1f + (_e115 * _e116))));
    let _e121 = (*len);
    let _e122 = (*m_1);
    let _e125 = (*b)[1u];
    let _e127 = hw;
    tail = (_e121 * (1f - ((_e122 * 0.17f) * (1f - min((abs(_e125) / max(_e127, 0.001f)), 1f)))));
    let _e136 = (*b)[0u];
    let _e137 = (*len);
    s = (_e136 * _e137);
    let _e139 = side;
    let _e140 = s;
    let _e143 = s;
    let _e144 = tail;
    let _e147 = (*m_1);
    return (max(max(_e139, -(_e140)), (_e143 - _e144)) - (0.006f * (1f - _e147)));
}

fn wave(u_5: ptr<function, f32>, amp_3: ptr<function, f32>, ph_3: ptr<function, f32>) -> f32 {
    let _e70 = (*amp_3);
    let _e71 = (*u_5);
    let _e73 = (*u_5);
    let _e77 = (*u_5);
    let _e79 = (*ph_3);
    return ((_e70 * (0.1f + ((0.9f * _e71) * _e73))) * sin(((5.0265484f * _e77) - _e79)));
}

fn centerline(u_6: ptr<function, f32>, amp_4: ptr<function, f32>, ph_4: ptr<function, f32>) -> f32 {
    var param_10: f32;
    var param_11: f32;
    var param_12: f32;
    var param_13: f32;
    var param_14: f32;
    var param_15: f32;

    let _e76 = (*u_6);
    param_10 = clamp(_e76, -0.1f, 0.8f);
    let _e78 = (*amp_4);
    param_11 = _e78;
    let _e79 = (*ph_4);
    param_12 = _e79;
    let _e80 = wave((&param_10), (&param_11), (&param_12));
    param_13 = 0.8f;
    let _e81 = (*amp_4);
    param_14 = _e81;
    let _e82 = (*ph_4);
    param_15 = _e82;
    let _e83 = dwave((&param_13), (&param_14), (&param_15));
    let _e84 = (*u_6);
    return (_e80 + (_e83 * max((_e84 - 0.8f), 0f)));
}

fn bodyCoords(P: ptr<function, vec2<f32>>, head: ptr<function, f32>, len_1: ptr<function, f32>, amp_5: ptr<function, f32>, ph_5: ptr<function, f32>) -> vec2<f32> {
    var u_7: f32;
    var i: i32;
    var T: vec2<f32>;
    var param_16: f32;
    var param_17: f32;
    var param_18: f32;
    var param_19: f32;
    var param_20: f32;
    var param_21: f32;
    var T_1: vec2<f32>;
    var param_22: f32;
    var param_23: f32;
    var param_24: f32;
    var param_25: f32;
    var param_26: f32;
    var param_27: f32;

    let _e89 = (*P)[0u];
    let _e90 = (*head);
    let _e92 = (*len_1);
    u_7 = ((_e89 - _e90) / _e92);
    i = 0i;
    loop {
        let _e94 = i;
        if (_e94 < 4i) {
            let _e96 = (*len_1);
            let _e97 = u_7;
            param_16 = _e97;
            let _e98 = (*amp_5);
            param_17 = _e98;
            let _e99 = (*ph_5);
            param_18 = _e99;
            let _e100 = slope((&param_16), (&param_17), (&param_18));
            T = normalize(vec2<f32>(_e96, _e100));
            let _e103 = (*P);
            let _e104 = (*head);
            let _e105 = u_7;
            let _e106 = (*len_1);
            let _e109 = u_7;
            param_19 = _e109;
            let _e110 = (*amp_5);
            param_20 = _e110;
            let _e111 = (*ph_5);
            param_21 = _e111;
            let _e112 = centerline((&param_19), (&param_20), (&param_21));
            let _e116 = T;
            let _e118 = (*len_1);
            let _e120 = u_7;
            u_7 = (_e120 + (dot((_e103 - vec2<f32>((_e104 + (_e105 * _e106)), (0.5f + _e112))), _e116) / _e118));
            continue;
        } else {
            break;
        }
        continuing {
            let _e122 = i;
            i = (_e122 + 1i);
        }
    }
    let _e124 = (*len_1);
    let _e125 = u_7;
    param_22 = _e125;
    let _e126 = (*amp_5);
    param_23 = _e126;
    let _e127 = (*ph_5);
    param_24 = _e127;
    let _e128 = slope((&param_22), (&param_23), (&param_24));
    T_1 = normalize(vec2<f32>(_e124, _e128));
    let _e131 = u_7;
    let _e132 = (*P);
    let _e133 = (*head);
    let _e134 = u_7;
    let _e135 = (*len_1);
    let _e138 = u_7;
    param_25 = _e138;
    let _e139 = (*amp_5);
    param_26 = _e139;
    let _e140 = (*ph_5);
    param_27 = _e140;
    let _e141 = centerline((&param_25), (&param_26), (&param_27));
    let _e146 = T_1[1u];
    let _e149 = T_1[0u];
    return vec2<f32>(_e131, dot((_e132 - vec2<f32>((_e133 + (_e134 * _e135)), (0.5f + _e141))), vec2<f32>(-(_e146), _e149)));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var t: f32;
    var tall: bool;
    var L: f32;
    var local_2: f32;
    var P_1: vec2<f32>;
    var local_3: vec2<f32>;
    var m_2: f32;
    var len_2: f32;
    var hh_1: f32;
    var amp_6: f32;
    var g: f32;
    var ph_6: f32;
    var travel: f32;
    var head_1: f32;
    var b_1: vec2<f32>;
    var param_28: vec2<f32>;
    var param_29: f32;
    var param_30: f32;
    var param_31: f32;
    var param_32: f32;
    var inBody: f32;
    var param_33: vec2<f32>;
    var param_34: f32;
    var param_35: f32;
    var param_36: f32;
    var u_8: f32;
    var hw_1: f32;
    var param_37: f32;
    var param_38: f32;
    var body_1: f32;
    var param_39: f32;
    var src: vec2<f32>;
    var param_40: vec2<f32>;
    var c: vec4<f32>;
    var local_4: vec2<f32>;
    var param_41: vec2<f32>;
    var T_2: vec2<f32>;
    var param_42: f32;
    var param_43: f32;
    var param_44: f32;
    var lat: vec2<f32>;
    var local_5: vec2<f32>;
    var vn: f32;
    var fin_1: f32;
    var N: vec3<f32>;
    var Ld: vec3<f32>;
    var diff: f32;
    var spec: f32;
    var k: f32;
    var curv: f32;
    var param_45: f32;
    var param_46: f32;
    var param_47: f32;
    var crease: f32;
    var off: vec2<f32>;
    var sd: f32;
    var param_48: vec2<f32>;
    var param_49: f32;
    var param_50: f32;
    var param_51: f32;
    var bg: vec4<f32>;
    var param_52: vec2<f32>;

    let _e131 = uniforms.progress;
    t = _e131;
    let _e133 = uniforms.ratio;
    tall = (_e133 < 1f);
    let _e135 = tall;
    if _e135 {
        let _e137 = uniforms.ratio;
        local_2 = (1f / _e137);
    } else {
        let _e140 = uniforms.ratio;
        local_2 = _e140;
    }
    let _e141 = local_2;
    L = _e141;
    let _e142 = tall;
    if _e142 {
        let _e144 = (*uv_2)[1u];
        let _e146 = L;
        let _e149 = (*uv_2)[0u];
        local_3 = vec2<f32>(((1f - _e144) * _e146), _e149);
    } else {
        let _e152 = (*uv_2)[0u];
        let _e153 = L;
        let _e156 = (*uv_2)[1u];
        local_3 = vec2<f32>((_e152 * _e153), _e156);
    }
    let _e158 = local_3;
    P_1 = _e158;
    let _e159 = t;
    m_2 = smoothstep(0f, 0.35f, _e159);
    let _e161 = L;
    let _e162 = m_2;
    len_2 = (_e161 * mix(1f, 0.6f, _e162));
    let _e165 = m_2;
    hh_1 = (0.5f * mix(1f, 0.6f, _e165));
    let _e169 = uniforms.swing;
    let _e170 = L;
    let _e174 = t;
    amp_6 = ((_e169 * min(1f, (_e170 / 1.6f))) * smoothstep(0f, 0.6f, _e174));
    let _e177 = t;
    let _e178 = t;
    g = (_e177 * (0.5f + (0.5f * _e178)));
    let _e183 = uniforms.beats;
    let _e185 = g;
    ph_6 = ((6.2831855f * _e183) * _e185);
    let _e187 = L;
    let _e191 = uniforms.swing;
    travel = (((0.6f * _e187) + 0.3f) + _e191);
    let _e193 = L;
    let _e195 = m_2;
    let _e197 = t;
    let _e200 = travel;
    let _e201 = t;
    let _e204 = uniforms.beats;
    let _e206 = g;
    let _e210 = t;
    let _e212 = t;
    head_1 = ((((0.12f * _e193) * _e195) * (1f - _e197)) - (_e200 * (pow(_e201, 2.4f) + (((0.012f * sin(((12.566371f * _e204) * _e206))) * _e210) * (1f - _e212)))));
    let _e218 = P_1;
    param_28 = _e218;
    let _e219 = head_1;
    param_29 = _e219;
    let _e220 = len_2;
    param_30 = _e220;
    let _e221 = amp_6;
    param_31 = _e221;
    let _e222 = ph_6;
    param_32 = _e222;
    let _e223 = bodyCoords((&param_28), (&param_29), (&param_30), (&param_31), (&param_32));
    b_1 = _e223;
    let _e224 = b_1;
    param_33 = _e224;
    let _e225 = len_2;
    param_34 = _e225;
    let _e226 = hh_1;
    param_35 = _e226;
    let _e227 = m_2;
    param_36 = _e227;
    let _e228 = fish((&param_33), (&param_34), (&param_35), (&param_36));
    inBody = (1f - smoothstep(-0.003f, 0.003f, _e228));
    let _e232 = b_1[0u];
    u_8 = _e232;
    let _e233 = hh_1;
    let _e234 = u_8;
    param_37 = _e234;
    let _e235 = m_2;
    param_38 = _e235;
    let _e236 = profile((&param_37), (&param_38));
    hw_1 = (_e233 * _e236);
    let _e238 = hh_1;
    let _e239 = u_8;
    param_39 = _e239;
    let _e240 = trunk((&param_39));
    let _e241 = m_2;
    body_1 = (_e238 * mix(1f, _e240, _e241));
    let _e244 = u_8;
    let _e246 = b_1[1u];
    let _e248 = hw_1;
    let _e249 = body_1;
    param_40 = vec2<f32>(_e244, (0.5f + ((0.5f * _e246) / max(_e248, (0.6f * _e249)))));
    let _e255 = mirror((&param_40));
    src = _e255;
    let _e256 = tall;
    if _e256 {
        let _e258 = src[1u];
        let _e260 = src[0u];
        local_4 = vec2<f32>(_e258, (1f - _e260));
    } else {
        let _e263 = src;
        local_4 = _e263;
    }
    let _e264 = local_4;
    param_41 = _e264;
    let _e265 = getFromColor((&param_41));
    c = _e265;
    let _e266 = len_2;
    let _e267 = u_8;
    param_42 = _e267;
    let _e268 = amp_6;
    param_43 = _e268;
    let _e269 = ph_6;
    param_44 = _e269;
    let _e270 = slope((&param_42), (&param_43), (&param_44));
    T_2 = normalize(vec2<f32>(_e266, _e270));
    let _e273 = tall;
    if _e273 {
        let _e275 = T_2[0u];
        let _e277 = T_2[1u];
        local_5 = vec2<f32>(_e275, _e277);
    } else {
        let _e280 = T_2[1u];
        let _e283 = T_2[0u];
        local_5 = vec2<f32>(-(_e280), _e283);
    }
    let _e285 = local_5;
    lat = _e285;
    let _e287 = b_1[1u];
    let _e288 = body_1;
    vn = clamp((_e287 / max(_e288, 0.001f)), -1f, 1f);
    let _e292 = u_8;
    fin_1 = smoothstep(0.75f, 0.85f, _e292);
    let _e294 = lat;
    let _e295 = vn;
    let _e297 = fin_1;
    let _e299 = ((_e294 * _e295) * (1f - _e297));
    let _e300 = vn;
    let _e301 = vn;
    let _e305 = fin_1;
    N = normalize(vec3<f32>(_e299.x, _e299.y, mix(sqrt((1f - (_e300 * _e301))), 1f, _e305)));
    Ld = vec3<f32>(-0.35220823f, 0.5534701f, 0.7547319f);
    let _e311 = N;
    let _e312 = Ld;
    let _e316 = Ld[2u];
    diff = (max(dot(_e311, _e312), 0f) / _e316);
    let _e318 = Ld;
    let _e320 = N;
    spec = pow(max(dot(reflect(-(_e318), _e320), vec3<f32>(0f, 0f, 1f)), 0f), 16f);
    let _e326 = uniforms.shading;
    let _e327 = m_2;
    k = (_e326 * _e327);
    let _e329 = u_8;
    param_45 = clamp(_e329, 0f, 0.8f);
    let _e331 = amp_6;
    param_46 = _e331;
    let _e332 = ph_6;
    param_47 = _e332;
    let _e333 = ddwave((&param_45), (&param_46), (&param_47));
    let _e334 = len_2;
    let _e335 = len_2;
    curv = (_e333 / (_e334 * _e335));
    let _e338 = curv;
    let _e340 = vn;
    let _e343 = fin_1;
    crease = (clamp(((0.25f * _e338) * _e340), -1f, 1f) * (1f - _e343));
    let _e346 = c;
    let _e348 = diff;
    let _e350 = crease;
    let _e354 = k;
    let _e358 = k;
    let _e360 = spec;
    let _e363 = c[3u];
    let _e366 = ((_e346.xyz * mix(1f, (min(_e348, 1.1f) * (1f - (0.3f * _e350))), (0.7f * _e354))) + vec3((((0.08f * _e358) * _e360) * _e363)));
    c[0u] = _e366.x;
    c[1u] = _e366.y;
    c[2u] = _e366.z;
    let _e373 = m_2;
    let _e375 = tall;
    off = (select(vec2<f32>(1f, -1f), vec2<f32>(1f, 1f), vec2(_e375)) * (0.06f * _e373));
    let _e379 = b_1;
    let _e380 = off;
    let _e381 = T_2;
    let _e383 = len_2;
    let _e385 = off;
    let _e387 = T_2[1u];
    let _e390 = T_2[0u];
    param_48 = (_e379 - vec2<f32>((dot(_e380, _e381) / _e383), dot(_e385, vec2<f32>(-(_e387), _e390))));
    let _e395 = len_2;
    param_49 = _e395;
    let _e396 = hh_1;
    param_50 = _e396;
    let _e397 = m_2;
    param_51 = _e397;
    let _e398 = fish((&param_48), (&param_49), (&param_50), (&param_51));
    sd = _e398;
    let _e399 = (*uv_2);
    param_52 = _e399;
    let _e400 = getToColor((&param_52));
    bg = _e400;
    let _e401 = k;
    let _e403 = sd;
    let _e408 = bg;
    let _e410 = (_e408.xyz * (1f - ((0.5f * _e401) * (1f - smoothstep(-0.04f, 0.08f, _e403)))));
    bg[0u] = _e410.x;
    bg[1u] = _e410.y;
    bg[2u] = _e410.z;
    let _e417 = bg;
    let _e418 = c;
    let _e419 = inBody;
    let _e420 = m_2;
    let _e422 = fin_1;
    return mix(_e417, _e418, vec4((_e419 * (1f - ((0.15f * _e420) * _e422)))));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.swing = params.swing;
    uniforms.beats = params.beats;
    uniforms.taper = params.taper;
    uniforms.shading = params.shading;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
