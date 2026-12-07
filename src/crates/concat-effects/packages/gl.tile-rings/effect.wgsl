// Adapted from gl-transitions@3.7.0 (TileRings)
struct Params {
    rings: f32,
    stagger: f32,
    shadow: f32,
    back_color: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    rings: i32,
    stagger: f32,
    shadow: f32,
    backColor: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn getFromColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn getToColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn edge(d: ptr<function, f32>, px: ptr<function, f32>) -> f32 {
    let _e47 = (*d);
    let _e48 = (*px);
    return clamp((0.5f - (_e47 / _e48)), 0f, 1f);
}

fn smooth3(u: ptr<function, f32>) -> f32 {
    let _e46 = (*u);
    let _e47 = (*u);
    let _e49 = (*u);
    return ((_e46 * _e47) * (3f - (2f * _e49)));
}

fn cellAt(k: ptr<function, f32>, r: ptr<function, f32>, wh: ptr<function, vec2<f32>>) -> vec2<f32> {
    var L: f32;
    var q: vec2<f32>;
    var local: vec2<f32>;
    var local_1: vec2<f32>;
    var local_2: vec2<f32>;

    let _e54 = (*wh)[0u];
    let _e56 = (*wh)[1u];
    L = (2f * (_e54 + _e56));
    let _e59 = (*k);
    let _e60 = L;
    (*k) = (_e59 - (floor((_e59 / _e60)) * _e60));
    let _e65 = (*k);
    let _e67 = (*wh)[0u];
    if (_e65 < _e67) {
        let _e69 = (*k);
        local = vec2<f32>(_e69, 0f);
    } else {
        let _e71 = (*k);
        let _e73 = (*wh)[0u];
        let _e75 = (*wh)[1u];
        if (_e71 < (_e73 + _e75)) {
            let _e79 = (*wh)[0u];
            let _e80 = (*k);
            let _e82 = (*wh)[0u];
            local_1 = vec2<f32>(_e79, (_e80 - _e82));
        } else {
            let _e85 = (*k);
            let _e87 = (*wh)[0u];
            let _e90 = (*wh)[1u];
            if (_e85 < ((2f * _e87) + _e90)) {
                let _e94 = (*wh)[0u];
                let _e97 = (*wh)[1u];
                let _e99 = (*k);
                let _e102 = (*wh)[1u];
                local_2 = vec2<f32>((((2f * _e94) + _e97) - _e99), _e102);
            } else {
                let _e104 = L;
                let _e105 = (*k);
                local_2 = vec2<f32>(0f, (_e104 - _e105));
            }
            let _e108 = local_2;
            local_1 = _e108;
        }
        let _e109 = local_1;
        local = _e109;
    }
    let _e110 = local;
    q = _e110;
    let _e111 = q;
    let _e112 = (*r);
    return (_e111 + vec2(_e112));
}

fn indexOf(c: ptr<function, vec2<f32>>, r_1: ptr<function, f32>, wh_1: ptr<function, vec2<f32>>) -> f32 {
    var q_1: vec2<f32>;

    let _e49 = (*c);
    let _e50 = (*r_1);
    q_1 = (_e49 - vec2(_e50));
    let _e54 = q_1[1u];
    if (_e54 < 0.5f) {
        let _e57 = q_1[0u];
        return _e57;
    }
    let _e59 = q_1[0u];
    let _e61 = (*wh_1)[0u];
    if (_e59 > (_e61 - 0.5f)) {
        let _e65 = (*wh_1)[0u];
        let _e67 = q_1[1u];
        return (_e65 + _e67);
    }
    let _e70 = q_1[1u];
    let _e72 = (*wh_1)[1u];
    if (_e70 > (_e72 - 0.5f)) {
        let _e76 = (*wh_1)[0u];
        let _e79 = (*wh_1)[1u];
        let _e82 = q_1[0u];
        return (((2f * _e76) + _e79) - _e82);
    }
    let _e85 = (*wh_1)[0u];
    let _e87 = (*wh_1)[1u];
    let _e91 = q_1[1u];
    return ((2f * (_e85 + _e87)) - _e91);
}

fn ease(u_1: ptr<function, f32>) -> f32 {
    var s: f32;
    var param: f32;

    let _e48 = (*u_1);
    s = sin((3.1415927f * _e48));
    let _e51 = (*u_1);
    param = _e51;
    let _e52 = smooth3((&param));
    let _e53 = (*u_1);
    let _e55 = (*u_1);
    let _e57 = (*u_1);
    let _e59 = s;
    let _e61 = s;
    return (_e52 + (((((0.6f * _e53) * _e55) * _e57) * _e59) * _e61));
}

fn ringOf(c_1: ptr<function, vec2<f32>>, dims: ptr<function, vec2<f32>>) -> f32 {
    let _e48 = (*c_1)[0u];
    let _e50 = (*c_1)[1u];
    let _e53 = (*dims)[0u];
    let _e56 = (*c_1)[0u];
    let _e59 = (*dims)[1u];
    let _e62 = (*c_1)[1u];
    return min(min(_e48, _e50), min(((_e53 - 1f) - _e56), ((_e59 - 1f) - _e62)));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var R: f32;
    var sh: f32;
    var lg: f32;
    var dims_1: vec2<f32>;
    var local_3: vec2<f32>;
    var P: vec2<f32>;
    var here: vec2<f32>;
    var px_1: f32;
    var open: f32;
    var hs: f32;
    var st: f32;
    var z1_: f32;
    var z2_: f32;
    var cov1_: f32;
    var cov2_: f32;
    var a1_: f32;
    var a2_: f32;
    var s1_: vec2<f32>;
    var s2_: vec2<f32>;
    var shade: f32;
    var pass_: i32;
    var j: i32;
    var c_2: vec2<f32>;
    var r_2: f32;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var wh_2: vec2<f32>;
    var L_1: f32;
    var t: f32;
    var u1_: f32;
    var u2_: f32;
    var s_1: f32;
    var param_3: f32;
    var param_4: f32;
    var k_1: f32;
    var param_5: vec2<f32>;
    var param_6: f32;
    var param_7: vec2<f32>;
    var fs: f32;
    var h: f32;
    var home: vec2<f32>;
    var param_8: f32;
    var param_9: f32;
    var param_10: vec2<f32>;
    var ctr: vec2<f32>;
    var param_11: f32;
    var param_12: f32;
    var param_13: vec2<f32>;
    var a: f32;
    var param_14: f32;
    var param_15: f32;
    var sa: f32;
    var ca: f32;
    var ride: f32;
    var lift: f32;
    var sc: f32;
    var d_1: vec2<f32>;
    var den: f32;
    var x: f32;
    var lp: vec2<f32>;
    var ink: vec2<f32>;
    var e: vec2<f32>;
    var cv: f32;
    var local_4: f32;
    var param_16: f32;
    var param_17: f32;
    var param_18: f32;
    var param_19: f32;
    var z: f32;
    var src: vec2<f32>;
    var local_5: f32;
    var f: vec2<f32>;
    var under: f32;
    var local_6: f32;
    var param_20: f32;
    var param_21: f32;
    var param_22: f32;
    var param_23: f32;
    var m: i32;
    var cm: f32;
    var zm: f32;
    var am: f32;
    var sm: vec2<f32>;
    var local_7: vec2<f32>;
    var d_2: vec2<f32>;
    var b: vec2<f32>;
    var w: f32;
    var blur: f32;
    var col: vec4<f32>;
    var q_2: vec2<f32>;
    var c2_: vec4<f32>;
    var local_8: vec4<f32>;
    var param_24: vec2<f32>;
    var param_25: vec2<f32>;
    var sa_1: f32;
    var q_3: vec2<f32>;
    var c1_: vec4<f32>;
    var local_9: vec4<f32>;
    var param_26: vec2<f32>;
    var param_27: vec2<f32>;
    var sa_2: f32;
    var phi_418_: bool;
    var phi_426_: bool;
    var phi_434_: bool;
    var phi_667_: bool;

    let _e148 = uniforms.rings;
    R = clamp(f32(_e148), 2f, 4f);
    let _e151 = R;
    sh = (2f * _e151);
    let _e153 = sh;
    let _e154 = sh;
    let _e156 = uniforms.ratio;
    let _e158 = uniforms.ratio;
    lg = max(_e153, floor(((_e154 * max(_e156, (1f / _e158))) + 0.5f)));
    let _e166 = uniforms.ratio;
    if (_e166 >= 1f) {
        let _e168 = lg;
        let _e169 = sh;
        local_3 = vec2<f32>(_e168, _e169);
    } else {
        let _e171 = sh;
        let _e172 = lg;
        local_3 = vec2<f32>(_e171, _e172);
    }
    let _e174 = local_3;
    dims_1 = _e174;
    let _e175 = (*uv_2);
    let _e176 = dims_1;
    P = (_e175 * _e176);
    let _e178 = P;
    let _e180 = dims_1;
    here = clamp(floor(_e178), vec2<f32>(0f, 0f), (_e180 - vec2(1f)));
    let _e184 = sh;
    px_1 = (_e184 / 600f);
    let _e187 = uniforms.progress;
    open = sin((3.1415927f * _e187));
    let _e190 = open;
    let _e193 = px_1;
    let _e195 = open;
    hs = ((0.5f - (0.035f * _e190)) + ((2f * _e193) * (1f - smoothstep(0f, 0.1f, _e195))));
    let _e201 = uniforms.stagger;
    st = clamp(_e201, 0f, 0.4f);
    z1_ = -9f;
    z2_ = -9f;
    cov1_ = 0f;
    cov2_ = 0f;
    a1_ = 0f;
    a2_ = 0f;
    let _e203 = P;
    s1_ = _e203;
    let _e204 = P;
    s2_ = _e204;
    shade = 0f;
    pass_ = 0i;
    loop {
        let _e205 = pass_;
        if (_e205 < 2i) {
            j = 0i;
            loop {
                let _e207 = j;
                if (_e207 < 9i) {
                    let _e209 = here;
                    let _e210 = j;
                    let _e211 = f32(_e210);
                    let _e216 = j;
                    c_2 = ((_e209 + vec2<f32>((_e211 - (floor((_e211 / 3f)) * 3f)), floor((f32(_e216) / 3f)))) - vec2(1f));
                    let _e225 = c_2[0u];
                    let _e226 = (_e225 >= 0f);
                    phi_418_ = _e226;
                    if _e226 {
                        let _e228 = c_2[1u];
                        phi_418_ = (_e228 >= 0f);
                    }
                    let _e231 = phi_418_;
                    phi_426_ = _e231;
                    if _e231 {
                        let _e233 = c_2[0u];
                        let _e235 = dims_1[0u];
                        phi_426_ = (_e233 < _e235);
                    }
                    let _e238 = phi_426_;
                    phi_434_ = _e238;
                    if _e238 {
                        let _e240 = c_2[1u];
                        let _e242 = dims_1[1u];
                        phi_434_ = (_e240 < _e242);
                    }
                    let _e245 = phi_434_;
                    if _e245 {
                        let _e246 = c_2;
                        param_1 = _e246;
                        let _e247 = dims_1;
                        param_2 = _e247;
                        let _e248 = ringOf((&param_1), (&param_2));
                        r_2 = _e248;
                        let _e249 = dims_1;
                        let _e252 = r_2;
                        wh_2 = ((_e249 - vec2(1f)) - vec2((2f * _e252)));
                        let _e257 = wh_2[0u];
                        let _e259 = wh_2[1u];
                        L_1 = (2f * (_e257 + _e259));
                        let _e263 = uniforms.progress;
                        let _e264 = st;
                        let _e265 = R;
                        let _e267 = r_2;
                        let _e270 = R;
                        let _e274 = st;
                        t = clamp(((_e263 - ((_e264 * ((_e265 - 1f) - _e267)) / (_e270 - 1f))) / (1f - _e274)), 0f, 1f);
                        let _e278 = t;
                        u1_ = clamp((_e278 / 0.34f), 0f, 1f);
                        let _e281 = t;
                        u2_ = clamp(((_e281 - 0.66f) / 0.34f), 0f, 1f);
                        let _e285 = L_1;
                        let _e289 = r_2;
                        let _e297 = u1_;
                        param_3 = _e297;
                        let _e298 = ease((&param_3));
                        let _e299 = u2_;
                        param_4 = _e299;
                        let _e300 = ease((&param_4));
                        s_1 = ((floor(((0.25f * _e285) + 0.5f)) * select(-1f, 1f, ((_e289 - (floor((_e289 / 2f)) * 2f)) < 0.5f))) * (_e298 - _e300));
                        let _e303 = c_2;
                        param_5 = _e303;
                        let _e304 = r_2;
                        param_6 = _e304;
                        let _e305 = wh_2;
                        param_7 = _e305;
                        let _e306 = indexOf((&param_5), (&param_6), (&param_7));
                        k_1 = _e306;
                        let _e307 = s_1;
                        let _e308 = s_1;
                        fs = (_e307 - floor(_e308));
                        let _e311 = k_1;
                        let _e312 = s_1;
                        let _e314 = (_e311 - floor(_e312));
                        let _e315 = L_1;
                        h = (_e314 - (floor((_e314 / _e315)) * _e315));
                        let _e320 = h;
                        param_8 = _e320;
                        let _e321 = r_2;
                        param_9 = _e321;
                        let _e322 = wh_2;
                        param_10 = _e322;
                        let _e323 = cellAt((&param_8), (&param_9), (&param_10));
                        home = (_e323 + vec2(0.5f));
                        let _e326 = c_2;
                        let _e327 = k_1;
                        param_11 = (_e327 + 1f);
                        let _e329 = r_2;
                        param_12 = _e329;
                        let _e330 = wh_2;
                        param_13 = _e330;
                        let _e331 = cellAt((&param_11), (&param_12), (&param_13));
                        let _e332 = fs;
                        ctr = (mix(_e326, _e331, vec2(_e332)) + vec2(0.5f));
                        let _e337 = t;
                        let _e339 = h;
                        let _e341 = L_1;
                        param_14 = clamp((((_e337 - 0.34f) - ((0.2f * _e339) / _e341)) / 0.12f), 0f, 1f);
                        let _e346 = smooth3((&param_14));
                        param_15 = _e346;
                        let _e347 = smooth3((&param_15));
                        a = (3.1415927f * _e347);
                        let _e349 = a;
                        sa = max(sin(_e349), 0f);
                        let _e352 = a;
                        ca = cos(_e352);
                        let _e354 = u1_;
                        let _e357 = u2_;
                        ride = (0.5f * (sin((3.1415927f * _e354)) + sin((3.1415927f * _e357))));
                        let _e362 = ride;
                        let _e364 = sa;
                        lift = ((0.5f * _e362) + _e364);
                        let _e366 = ride;
                        let _e369 = sa;
                        sc = ((1f + (0.04f * _e366)) + (0.15f * _e369));
                        let _e372 = pass_;
                        if (_e372 == 0i) {
                            let _e374 = P;
                            let _e375 = ctr;
                            let _e377 = sc;
                            d_1 = ((_e374 - _e375) / vec2(_e377));
                            let _e380 = ca;
                            let _e383 = d_1[0u];
                            let _e384 = sa;
                            den = ((3f * _e380) + (_e383 * _e384));
                            let _e387 = den;
                            let _e390 = den;
                            den = select(_e390, 0.00001f, (abs(_e387) < 0.00001f));
                            let _e393 = d_1[0u];
                            let _e395 = den;
                            x = ((_e393 * 3f) / _e395);
                            let _e397 = x;
                            let _e399 = d_1[1u];
                            let _e400 = x;
                            let _e401 = sa;
                            lp = vec2<f32>(_e397, ((_e399 * (3f - (_e400 * _e401))) / 3f));
                            let _e407 = sc;
                            let _e408 = ca;
                            ink = (vec2<f32>(max(abs(_e408), 0.05f), 1f) * _e407);
                            let _e413 = lp;
                            let _e415 = hs;
                            let _e418 = ink;
                            e = ((abs(_e413) - vec2(_e415)) * _e418);
                            let _e420 = den;
                            let _e421 = ca;
                            let _e423 = ((_e420 * _e421) > 0f);
                            phi_667_ = _e423;
                            if !(_e423) {
                                let _e425 = ca;
                                phi_667_ = (abs(_e425) < 0.05f);
                            }
                            let _e429 = phi_667_;
                            if _e429 {
                                let _e431 = e[0u];
                                param_16 = _e431;
                                let _e432 = px_1;
                                param_17 = _e432;
                                let _e433 = edge((&param_16), (&param_17));
                                let _e435 = e[1u];
                                param_18 = _e435;
                                let _e436 = px_1;
                                param_19 = _e436;
                                let _e437 = edge((&param_18), (&param_19));
                                local_4 = (_e433 * _e437);
                            } else {
                                local_4 = 0f;
                            }
                            let _e439 = local_4;
                            cv = _e439;
                            let _e440 = lift;
                            let _e441 = cv;
                            z = (_e440 + (0.001f * _e441));
                            let _e444 = home;
                            let _e445 = ca;
                            if (_e445 < 0f) {
                                let _e448 = lp[0u];
                                local_5 = -(_e448);
                            } else {
                                let _e451 = lp[0u];
                                local_5 = _e451;
                            }
                            let _e452 = local_5;
                            let _e454 = lp[1u];
                            src = (_e444 + vec2<f32>(_e452, _e454));
                            let _e457 = P;
                            let _e458 = ctr;
                            let _e461 = hs;
                            f = (abs((_e457 - _e458)) - vec2(_e461));
                            let _e464 = sa;
                            if (_e464 > 0f) {
                                let _e467 = f[0u];
                                param_20 = _e467;
                                let _e468 = px_1;
                                param_21 = _e468;
                                let _e469 = edge((&param_20), (&param_21));
                                let _e471 = f[1u];
                                param_22 = _e471;
                                let _e472 = px_1;
                                param_23 = _e472;
                                let _e473 = edge((&param_22), (&param_23));
                                local_6 = (_e469 * _e473);
                            } else {
                                local_6 = 0f;
                            }
                            let _e475 = local_6;
                            under = _e475;
                            m = 0i;
                            loop {
                                let _e476 = m;
                                if (_e476 < 2i) {
                                    let _e478 = m;
                                    let _e480 = cv;
                                    let _e481 = under;
                                    cm = select(_e481, _e480, (_e478 == 0i));
                                    let _e483 = m;
                                    let _e485 = z;
                                    zm = select(-1f, _e485, (_e483 == 0i));
                                    let _e487 = m;
                                    let _e489 = a;
                                    am = select(3.1415927f, _e489, (_e487 == 0i));
                                    let _e491 = m;
                                    if (_e491 == 0i) {
                                        let _e493 = src;
                                        local_7 = _e493;
                                    } else {
                                        let _e494 = home;
                                        let _e495 = P;
                                        let _e497 = ctr;
                                        local_7 = ((_e494 + _e495) - _e497);
                                    }
                                    let _e499 = local_7;
                                    sm = _e499;
                                    let _e500 = cm;
                                    let _e502 = zm;
                                    let _e503 = z1_;
                                    if ((_e500 > 0f) && (_e502 > _e503)) {
                                        let _e506 = z1_;
                                        z2_ = _e506;
                                        let _e507 = cov1_;
                                        cov2_ = _e507;
                                        let _e508 = a1_;
                                        a2_ = _e508;
                                        let _e509 = s1_;
                                        s2_ = _e509;
                                        let _e510 = zm;
                                        z1_ = _e510;
                                        let _e511 = cm;
                                        cov1_ = _e511;
                                        let _e512 = am;
                                        a1_ = _e512;
                                        let _e513 = sm;
                                        s1_ = _e513;
                                    } else {
                                        let _e514 = cm;
                                        let _e516 = zm;
                                        let _e517 = z2_;
                                        if ((_e514 > 0f) && (_e516 > _e517)) {
                                            let _e520 = zm;
                                            z2_ = _e520;
                                            let _e521 = cm;
                                            cov2_ = _e521;
                                            let _e522 = am;
                                            a2_ = _e522;
                                            let _e523 = sm;
                                            s2_ = _e523;
                                        }
                                    }
                                    continue;
                                } else {
                                    break;
                                }
                                continuing {
                                    let _e524 = m;
                                    m = (_e524 + 1i);
                                }
                            }
                        } else {
                            let _e526 = lift;
                            let _e527 = z1_;
                            if (_e526 > (_e527 + 0.01f)) {
                                let _e530 = P;
                                let _e531 = ctr;
                                let _e533 = lift;
                                let _e536 = sc;
                                d_2 = (((_e530 - _e531) - (vec2<f32>(0.12f, -0.16f) * _e533)) / vec2(_e536));
                                let _e539 = d_2;
                                let _e540 = ca;
                                let _e547 = hs;
                                b = (abs((_e539 * vec2<f32>((1f / max(abs(_e540), 0.05f)), 1f))) - vec2(_e547));
                                let _e550 = b;
                                let _e555 = b[0u];
                                let _e557 = b[1u];
                                w = (length(max(_e550, vec2(0f))) + min(max(_e555, _e557), 0f));
                                let _e561 = lift;
                                blur = (0.04f + (0.12f * _e561));
                                let _e564 = shade;
                                let _e565 = lift;
                                let _e566 = z1_;
                                let _e570 = blur;
                                let _e572 = blur;
                                let _e573 = w;
                                shade = max(_e564, (min((_e565 - max(_e566, 0f)), 1f) * (1f - smoothstep(-(_e570), _e572, _e573))));
                            }
                        }
                    }
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e578 = j;
                    j = (_e578 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e580 = pass_;
            pass_ = (_e580 + 1i);
        }
    }
    let _e583 = uniforms.backColor;
    col = _e583;
    let _e584 = cov2_;
    if (_e584 > 0f) {
        let _e586 = s2_;
        let _e587 = dims_1;
        q_2 = clamp((_e586 / _e587), vec2(0f), vec2(1f));
        let _e592 = a2_;
        if (cos(_e592) < 0f) {
            let _e595 = q_2;
            param_24 = _e595;
            let _e596 = getToColor((&param_24));
            local_8 = _e596;
        } else {
            let _e597 = q_2;
            param_25 = _e597;
            let _e598 = getFromColor((&param_25));
            local_8 = _e598;
        }
        let _e599 = local_8;
        c2_ = _e599;
        let _e600 = a2_;
        sa_1 = sin(_e600);
        let _e602 = sa_1;
        let _e604 = sa_1;
        let _e607 = sa_1;
        let _e609 = a2_;
        let _e614 = c2_;
        let _e616 = (_e614.xyz * ((1f - ((0.45f * _e602) * _e604)) + ((0.2f * _e607) * abs(cos(_e609)))));
        c2_[0u] = _e616.x;
        c2_[1u] = _e616.y;
        c2_[2u] = _e616.z;
        let _e623 = col;
        let _e624 = c2_;
        let _e625 = cov2_;
        col = mix(_e623, _e624, vec4(_e625));
    }
    let _e628 = s1_;
    let _e629 = dims_1;
    q_3 = clamp((_e628 / _e629), vec2(0f), vec2(1f));
    let _e634 = a1_;
    if (cos(_e634) < 0f) {
        let _e637 = q_3;
        param_26 = _e637;
        let _e638 = getToColor((&param_26));
        local_9 = _e638;
    } else {
        let _e639 = q_3;
        param_27 = _e639;
        let _e640 = getFromColor((&param_27));
        local_9 = _e640;
    }
    let _e641 = local_9;
    c1_ = _e641;
    let _e642 = a1_;
    sa_2 = sin(_e642);
    let _e644 = sa_2;
    let _e646 = sa_2;
    let _e649 = sa_2;
    let _e651 = a1_;
    let _e656 = c1_;
    let _e658 = (_e656.xyz * ((1f - ((0.45f * _e644) * _e646)) + ((0.2f * _e649) * abs(cos(_e651)))));
    c1_[0u] = _e658.x;
    c1_[1u] = _e658.y;
    c1_[2u] = _e658.z;
    let _e665 = col;
    let _e666 = c1_;
    let _e667 = cov1_;
    col = mix(_e665, _e666, vec4(_e667));
    let _e671 = uniforms.shadow;
    let _e673 = shade;
    let _e676 = col;
    let _e678 = (_e676.xyz * (1f - ((0.6f * _e671) * _e673)));
    col[0u] = _e678.x;
    col[1u] = _e678.y;
    col[2u] = _e678.z;
    let _e685 = col;
    return _e685;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.rings = i32(round(params.rings));
    uniforms.stagger = params.stagger;
    uniforms.shadow = params.shadow;
    uniforms.backColor = params.back_color;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
