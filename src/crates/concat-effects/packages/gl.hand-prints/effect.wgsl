// Adapted from gl-transitions@3.7.0 (HandPrints)
struct Params {
    size: f32,
    warmth: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    size: f32,
    warmth: vec4<f32>,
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

fn smin(a: ptr<function, f32>, b: ptr<function, f32>) -> f32 {
    var h: f32;

    let _e109 = (*a);
    let _e110 = (*b);
    h = (max((0.03f - abs((_e109 - _e110))), 0f) / 0.03f);
    let _e116 = (*a);
    let _e117 = (*b);
    let _e119 = h;
    let _e120 = h;
    return (min(_e116, _e117) - ((_e119 * _e120) * 0.0075f));
}

fn finger(p: ptr<function, vec2<f32>>, a_1: ptr<function, vec2<f32>>, b_1: ptr<function, vec2<f32>>, r: ptr<function, f32>) -> f32 {
    var t: f32;

    let _e111 = (*a_1);
    let _e112 = (*p);
    (*p) = (_e112 - _e111);
    let _e114 = (*p);
    let _e115 = (*b_1);
    let _e117 = (*b_1);
    let _e118 = (*b_1);
    t = clamp((dot(_e114, _e115) / dot(_e117, _e118)), 0f, 1f);
    let _e122 = (*p);
    let _e123 = (*b_1);
    let _e124 = t;
    let _e128 = (*r);
    let _e129 = t;
    return (length((_e122 - (_e123 * _e124))) - (_e128 * (1.08f - (0.22f * _e129))));
}

fn hand(p_1: ptr<function, vec2<f32>>, pose: ptr<function, vec3<f32>>) -> f32 {
    var k: vec2<f32>;
    var lean: f32;
    var f: f32;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: f32;
    var param_4: vec2<f32>;
    var param_5: vec2<f32>;
    var param_6: vec2<f32>;
    var param_7: f32;
    var param_8: vec2<f32>;
    var param_9: vec2<f32>;
    var param_10: vec2<f32>;
    var param_11: f32;
    var param_12: vec2<f32>;
    var param_13: vec2<f32>;
    var param_14: vec2<f32>;
    var param_15: f32;
    var param_16: vec2<f32>;
    var param_17: vec2<f32>;
    var param_18: vec2<f32>;
    var param_19: f32;
    var param_20: f32;
    var param_21: f32;
    var param_22: vec2<f32>;
    var param_23: vec2<f32>;
    var param_24: vec2<f32>;
    var param_25: f32;
    var param_26: f32;
    var param_27: f32;

    let _e140 = (*pose)[0u];
    let _e144 = (*pose)[1u];
    k = vec2<f32>((0.6f + (0.6f * _e140)), (0.92f + (0.16f * _e144)));
    let _e149 = (*pose)[2u];
    lean = (0.03f * (_e149 - 0.5f));
    let _e152 = lean;
    let _e155 = k;
    let _e157 = (*p_1);
    param = _e157;
    param_1 = vec2<f32>(-0.06f, 0.05f);
    param_2 = (vec2<f32>((-0.06f + _e152), 0.135f) * _e155);
    param_3 = 0.023f;
    let _e158 = finger((&param), (&param_1), (&param_2), (&param_3));
    f = _e158;
    let _e159 = f;
    let _e160 = lean;
    let _e163 = k;
    let _e165 = (*p_1);
    param_4 = _e165;
    param_5 = vec2<f32>(-0.02f, 0.06f);
    param_6 = (vec2<f32>((-0.018f + _e160), 0.185f) * _e163);
    param_7 = 0.026f;
    let _e166 = finger((&param_4), (&param_5), (&param_6), (&param_7));
    f = min(_e159, _e166);
    let _e168 = f;
    let _e169 = lean;
    let _e172 = k;
    let _e174 = (*p_1);
    param_8 = _e174;
    param_9 = vec2<f32>(0.025f, 0.06f);
    param_10 = (vec2<f32>((0.022f + _e169), 0.18f) * _e172);
    param_11 = 0.026f;
    let _e175 = finger((&param_8), (&param_9), (&param_10), (&param_11));
    f = min(_e168, _e175);
    let _e177 = f;
    let _e178 = lean;
    let _e181 = k;
    let _e183 = (*p_1);
    param_12 = _e183;
    param_13 = vec2<f32>(0.065f, 0.03f);
    param_14 = (vec2<f32>((0.06f + _e178), 0.135f) * _e181);
    param_15 = 0.022f;
    let _e184 = finger((&param_12), (&param_13), (&param_14), (&param_15));
    f = min(_e177, _e184);
    let _e187 = (*pose)[1u];
    let _e191 = (*pose)[2u];
    let _e195 = (*p_1);
    param_16 = _e195;
    param_17 = vec2<f32>(-0.05f, -0.08f);
    param_18 = vec2<f32>((-0.125f + (0.03f * _e187)), (0.095f + (0.04f * _e191)));
    param_19 = 0.03f;
    let _e196 = finger((&param_16), (&param_17), (&param_18), (&param_19));
    let _e197 = f;
    param_20 = _e197;
    param_21 = _e196;
    let _e198 = smin((&param_20), (&param_21));
    f = _e198;
    let _e199 = (*p_1);
    param_22 = _e199;
    param_23 = vec2<f32>(-0.015f, -0.085f);
    param_24 = vec2<f32>(0.03f, 0.09f);
    param_25 = 0.084f;
    let _e200 = finger((&param_22), (&param_23), (&param_24), (&param_25));
    let _e201 = f;
    param_26 = _e201;
    param_27 = _e200;
    let _e202 = smin((&param_26), (&param_27));
    return _e202;
}

fn hash3(p_2: ptr<function, vec2<f32>>) -> vec3<f32> {
    var q: vec3<f32>;

    let _e108 = (*p_2);
    q = fract((_e108.xyx * vec3<f32>(0.1031f, 0.103f, 0.0973f)));
    let _e112 = q;
    let _e113 = q;
    let _e118 = q;
    q = (_e118 + vec3(dot(_e112, (_e113.yxz + vec3(33.33f)))));
    let _e121 = q;
    let _e123 = q;
    let _e126 = q;
    return fract(((_e121.xxy + _e123.yzz) * _e126.zyx));
}

fn noise(p_3: ptr<function, vec2<f32>>) -> f32 {
    var i: vec2<f32>;
    var f_1: vec2<f32>;
    var param_28: vec2<f32>;
    var param_29: vec2<f32>;
    var param_30: vec2<f32>;
    var param_31: vec2<f32>;

    let _e113 = (*p_3);
    i = floor(_e113);
    let _e115 = (*p_3);
    let _e116 = i;
    f_1 = (_e115 - _e116);
    let _e118 = f_1;
    let _e119 = f_1;
    let _e121 = f_1;
    f_1 = ((_e118 * _e119) * (vec2(3f) - (_e121 * 2f)));
    let _e126 = i;
    param_28 = _e126;
    let _e127 = hash3((&param_28));
    let _e129 = i;
    param_29 = (_e129 + vec2<f32>(1f, 0f));
    let _e131 = hash3((&param_29));
    let _e134 = f_1[0u];
    let _e136 = i;
    param_30 = (_e136 + vec2<f32>(0f, 1f));
    let _e138 = hash3((&param_30));
    let _e140 = i;
    param_31 = (_e140 + vec2(1f));
    let _e143 = hash3((&param_31));
    let _e146 = f_1[0u];
    let _e149 = f_1[1u];
    return mix(mix(_e127.x, _e131.x, _e134), mix(_e138.x, _e143.x, _e146), _e149);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p_4: f32;
    var asp: vec2<f32>;
    var q_1: vec2<f32>;
    var s: f32;
    var n: f32;
    var param_32: vec2<f32>;
    var param_33: vec2<f32>;
    var flood: f32;
    var cold: f32;
    var halo: f32;
    var hot: f32;
    var press: f32;
    var i_1: i32;
    var fi: f32;
    var age: f32;
    var h_1: vec3<f32>;
    var param_34: vec2<f32>;
    var c: vec2<f32>;
    var d: vec2<f32>;
    var old: f32;
    var spread: f32;
    var an: f32;
    var f_2: f32;
    var param_35: vec2<f32>;
    var param_36: vec3<f32>;
    var on: f32;
    var edge: f32;
    var w: f32;
    var g: f32;
    var m: f32;
    var a_2: vec4<f32>;
    var param_37: vec2<f32>;
    var b_2: vec4<f32>;
    var param_38: vec2<f32>;
    var o: vec4<f32>;
    var calm: f32;
    var glow: f32;
    var local: vec4<f32>;

    let _e146 = uniforms.progress;
    p_4 = _e146;
    let _e148 = uniforms.ratio;
    asp = vec2<f32>(_e148, 1f);
    let _e150 = (*uv_2);
    let _e153 = asp;
    q_1 = ((_e150 - vec2(0.5f)) * _e153);
    let _e156 = uniforms.size;
    let _e158 = uniforms.ratio;
    s = (_e156 * min(_e158, 1f));
    let _e161 = q_1;
    param_32 = (_e161 * 7f);
    let _e163 = noise((&param_32));
    let _e164 = q_1;
    param_33 = (_e164 * 16f);
    let _e166 = noise((&param_33));
    n = ((_e163 + (0.5f * _e166)) - 0.75f);
    let _e170 = p_4;
    flood = clamp(((_e170 - 0.4f) / 0.6f), 0f, 1f);
    let _e174 = flood;
    let _e176 = asp[0u];
    let _e178 = asp[1u];
    let _e181 = s;
    let _e187 = flood;
    flood = (_e187 * (_e174 * ((0.27f * max(_e176, _e178)) + (0.25f * max((1.2f - _e181), 0f)))));
    cold = 1f;
    halo = 0f;
    hot = 0f;
    press = 0f;
    i_1 = 0i;
    loop {
        let _e189 = i_1;
        if (_e189 < 9i) {
            let _e191 = i_1;
            fi = f32(_e191);
            let _e193 = p_4;
            let _e195 = fi;
            age = (((_e193 - 0.02f) - (0.062f * _e195)) / 0.1f);
            let _e199 = age;
            if (_e199 <= 0f) {
                continue;
            }
            let _e201 = fi;
            param_34 = vec2<f32>(_e201, 3f);
            let _e203 = hash3((&param_34));
            h_1 = _e203;
            let _e204 = fi;
            let _e210 = asp;
            let _e213 = s;
            c = ((((fract(((vec2<f32>(0.7549f, 0.5698f) * _e204) + vec2<f32>(0.37f, 0.47f))) - vec2(0.5f)) * _e210) * vec2<f32>(0.92f, 0.76f)) - vec2<f32>(0f, (0.03f * _e213)));
            let _e217 = q_1;
            let _e218 = c;
            let _e220 = s;
            d = ((_e217 - _e218) / vec2(_e220));
            let _e223 = age;
            old = max((_e223 - 1.6f), 0f);
            let _e226 = old;
            let _e228 = old;
            let _e230 = flood;
            let _e232 = s;
            let _e234 = age;
            spread = ((((0.004f * _e226) * _e228) + _e230) - ((0.011f * _e232) * exp((-6f * _e234))));
            let _e239 = d;
            let _e242 = s;
            let _e244 = spread;
            if ((((length(_e239) - 0.34f) * _e242) - _e244) > 0.4f) {
                continue;
            }
            let _e248 = h_1[0u];
            let _e252 = c[0u];
            let _e255 = uniforms.ratio;
            an = (((_e248 - 0.5f) * 1.1f) - ((0.25f * _e252) / max(_e255, 1f)));
            let _e260 = d[0u];
            let _e261 = an;
            let _e265 = d[1u];
            let _e266 = an;
            let _e271 = d[1u];
            let _e272 = an;
            let _e276 = d[0u];
            let _e277 = an;
            d = vec2<f32>(((_e260 * cos(_e261)) + (_e265 * sin(_e266))), ((_e271 * cos(_e272)) - (_e276 * sin(_e277))));
            let _e283 = c[0u];
            let _e285 = uniforms.ratio;
            let _e288 = h_1[1u];
            let _e294 = d[0u];
            d[0u] = (_e294 * select(1f, -1f, ((_e283 / _e285) < (0.3f * (_e288 - 0.5f)))));
            let _e297 = d;
            param_35 = _e297;
            let _e298 = h_1;
            param_36 = _e298.yzx;
            let _e300 = hand((&param_35), (&param_36));
            let _e301 = s;
            f_2 = (_e300 * _e301);
            let _e303 = age;
            on = smoothstep(0f, 0.55f, _e303);
            let _e305 = f_2;
            let _e306 = spread;
            let _e308 = s;
            let _e310 = n;
            let _e312 = old;
            edge = ((_e305 - _e306) + (((0.037f * _e308) * _e310) * min(_e312, 1f)));
            let _e316 = s;
            let _e317 = old;
            w = (_e316 * (0.006f + (0.0045f * min(_e317, 2.5f))));
            let _e322 = on;
            let _e323 = edge;
            let _e324 = w;
            g = (_e322 / (1f + exp(clamp((_e323 / _e324), -20f, 20f))));
            let _e330 = g;
            let _e332 = cold;
            cold = (_e332 * (1f - _e330));
            let _e334 = halo;
            let _e335 = on;
            let _e336 = edge;
            let _e339 = s;
            let _e344 = age;
            halo = max(_e334, ((_e335 * exp((-(max(_e336, 0f)) / (0.026f * _e339)))) * (0.35f + (0.65f * exp((-0.8f * _e344))))));
            let _e351 = hot;
            let _e352 = g;
            let _e353 = age;
            hot = max(_e351, (_e352 * exp((-0.7f * _e353))));
            let _e358 = press;
            let _e359 = s;
            let _e361 = f_2;
            let _e364 = age;
            let _e367 = age;
            press = max(_e358, (((1f - smoothstep(0f, (0.034f * _e359), _e361)) * smoothstep(0.1f, 0.5f, _e364)) * (1f - smoothstep(0.5f, 1.4f, _e367))));
            continue;
        } else {
            break;
        }
        continuing {
            let _e372 = i_1;
            i_1 = (_e372 + 1i);
        }
    }
    let _e374 = cold;
    m = smoothstep(0.25f, 0.75f, (1f - _e374));
    let _e377 = (*uv_2);
    param_37 = _e377;
    let _e378 = getFromColor((&param_37));
    a_2 = _e378;
    let _e379 = (*uv_2);
    param_38 = _e379;
    let _e380 = getToColor((&param_38));
    b_2 = _e380;
    let _e381 = a_2;
    let _e384 = a_2[3u];
    let _e385 = (_e381.xyz * _e384);
    let _e387 = a_2[3u];
    let _e392 = b_2;
    let _e395 = b_2[3u];
    let _e396 = (_e392.xyz * _e395);
    let _e398 = b_2[3u];
    let _e403 = m;
    o = mix(vec4<f32>(_e385.x, _e385.y, _e385.z, _e387), vec4<f32>(_e396.x, _e396.y, _e396.z, _e398), vec4(_e403));
    let _e406 = press;
    let _e408 = m;
    let _e412 = o;
    let _e414 = (_e412.xyz * (1f - ((0.3f * _e406) * (1f - _e408))));
    o[0u] = _e414.x;
    o[1u] = _e414.y;
    o[2u] = _e414.z;
    let _e421 = p_4;
    calm = (1f - smoothstep(0.8f, 1f, _e421));
    let _e424 = m;
    let _e426 = m;
    let _e429 = halo;
    let _e431 = m;
    let _e435 = hot;
    let _e437 = m;
    let _e439 = calm;
    glow = ((((2.6f * _e424) * (1f - _e426)) + ((0.55f * _e429) * (1f - _e431))) + (((0.45f * _e435) * _e437) * _e439));
    let _e443 = o[3u];
    let _e446 = uniforms.warmth[3u];
    let _e448 = glow;
    let _e451 = uniforms.warmth;
    let _e454 = o;
    let _e456 = (_e454.xyz + (_e451.xyz * ((_e443 * _e446) * _e448)));
    o[0u] = _e456.x;
    o[1u] = _e456.y;
    o[2u] = _e456.z;
    let _e464 = o[3u];
    if (_e464 > 0f) {
        let _e466 = o;
        let _e469 = o[3u];
        let _e473 = min((_e466.xyz / vec3(_e469)), vec3(1f));
        let _e475 = o[3u];
        local = vec4<f32>(_e473.x, _e473.y, _e473.z, _e475);
    } else {
        local = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e480 = local;
    return _e480;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.size = params.size;
    uniforms.warmth = params.warmth;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
