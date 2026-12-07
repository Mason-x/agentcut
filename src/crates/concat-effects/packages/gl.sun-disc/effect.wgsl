// Adapted from gl-transitions@3.7.0 (SunDisc)
struct Params {
    size: f32,
    vivid: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    size: f32,
    vivid: f32,
}

var<private> uniforms: GlUniforms;


fn gl_luma(c: ptr<function, vec3<f32>>) -> f32 {
    let _e78 = (*c);
    return dot(_e78, vec3<f32>(0.299f, 0.587f, 0.114f));
}

fn weight(c_1: ptr<function, vec4<f32>>, stats: ptr<function, vec2<f32>>, tint: ptr<function, vec3<f32>>, z: ptr<function, f32>) -> f32 {
    var l: f32;
    var param: vec3<f32>;
    var d: f32;
    var s: f32;
    var w: f32;

    let _e86 = (*c_1);
    param = _e86.xyz;
    let _e88 = gl_luma((&param));
    l = _e88;
    let _e89 = l;
    let _e91 = (*stats)[0u];
    let _e94 = (*stats)[1u];
    let _e96 = (*z);
    d = (((_e89 - _e91) / _e94) - _e96);
    let _e98 = (*c_1);
    let _e100 = l;
    let _e105 = (*c_1);
    let _e107 = l;
    let _e110 = (*tint);
    s = ((0.4f * length((_e98.xyz - vec3(_e100)))) + length(((_e105.xyz - vec3(_e107)) - _e110)));
    let _e114 = d;
    let _e116 = d;
    let _e119 = s;
    w = (exp(((-4f * _e114) * _e116)) * (0.1f + _e119));
    let _e122 = w;
    let _e123 = w;
    let _e125 = w;
    w = (_e125 * (_e122 * _e123));
    let _e128 = (*c_1)[3u];
    let _e129 = w;
    let _e131 = w;
    return (((_e128 * _e129) * _e131) + 0.0000001f);
}

fn fold(p: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e78 = (*p);
    let _e79 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e78 - (floor((_e78 / _e79)) * _e79)))));
}

fn spot(i: ptr<function, i32>) -> vec2<f32> {
    let _e78 = (*i);
    return fract(((vec2<f32>(0.754878f, 0.56984f) * f32(_e78)) + vec2(0.4f)));
}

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
    var param_1: vec2<f32>;
    var b: vec4<f32>;
    var param_2: vec2<f32>;
    var late: bool;
    var ma: vec2<f32>;
    var mb: vec2<f32>;
    var ta: vec3<f32>;
    var tb: vec3<f32>;
    var sum: vec2<f32>;
    var i_1: i32;
    var ca: vec4<f32>;
    var local: vec4<f32>;
    var param_3: i32;
    var param_4: vec2<f32>;
    var cb: vec4<f32>;
    var local_1: vec4<f32>;
    var param_5: i32;
    var param_6: vec2<f32>;
    var l_1: vec2<f32>;
    var param_7: vec3<f32>;
    var param_8: vec3<f32>;
    var here: vec4<f32>;
    var ha: vec3<f32>;
    var hb: vec3<f32>;
    var zs: vec4<f32>;
    var shareA: vec4<f32>;
    var shareB: vec4<f32>;
    var i_2: i32;
    var at: vec3<f32>;
    var param_9: i32;
    var q: vec4<f32>;
    var param_10: vec2<f32>;
    var d_1: f32;
    var param_11: vec3<f32>;
    var q_1: vec4<f32>;
    var param_12: vec2<f32>;
    var d_2: f32;
    var param_13: vec3<f32>;
    var asp: vec2<f32>;
    var sun: vec2<f32>;
    var p_1: vec2<f32>;
    var away: f32;
    var when: f32;
    var local_2: f32;
    var bend: f32;
    var y: f32;
    var melt: f32;
    var acc: vec2<f32>;
    var param_14: vec3<f32>;
    var broad: vec2<f32>;
    var local_3: f32;
    var soft: f32;
    var i_3: i32;
    var r: f32;
    var g: f32;
    var q_2: vec2<f32>;
    var param_15: vec2<f32>;
    var c_2: vec4<f32>;
    var local_4: vec4<f32>;
    var param_16: vec2<f32>;
    var param_17: vec2<f32>;
    var param_18: vec3<f32>;
    var i_4: i32;
    var q_3: vec2<f32>;
    var param_19: i32;
    var c_3: vec4<f32>;
    var local_5: vec4<f32>;
    var param_20: i32;
    var param_21: vec2<f32>;
    var param_22: i32;
    var param_23: vec2<f32>;
    var param_24: vec3<f32>;
    var local_6: f32;
    var local_7: f32;
    var aa: f32;
    var swing: f32;
    var col: vec3<f32>;
    var left: f32;
    var j: i32;
    var k: f32;
    var z_1: f32;
    var turn: f32;
    var cover: f32;
    var share: vec2<f32>;
    var local_8: vec2<f32>;
    var local_9: vec2<f32>;
    var local_10: vec2<f32>;
    var r_1: f32;
    var c0_: vec2<f32>;
    var pa: vec4<f32>;
    var pb: vec4<f32>;
    var i_5: i32;
    var q_4: vec4<f32>;
    var param_25: i32;
    var param_26: vec2<f32>;
    var param_27: vec4<f32>;
    var param_28: vec2<f32>;
    var param_29: vec3<f32>;
    var param_30: f32;
    var q_5: vec4<f32>;
    var param_31: i32;
    var param_32: vec2<f32>;
    var param_33: vec4<f32>;
    var param_34: vec2<f32>;
    var param_35: vec3<f32>;
    var param_36: f32;
    var c_4: vec3<f32>;
    var goal: f32;
    var param_37: vec3<f32>;
    var flatness: f32;

    let _e189 = (*uv_2);
    param_1 = _e189;
    let _e190 = getFromColor((&param_1));
    a = _e190;
    let _e191 = (*uv_2);
    param_2 = _e191;
    let _e192 = getToColor((&param_2));
    b = _e192;
    let _e194 = uniforms.progress;
    late = (_e194 > 0.5f);
    ma = vec2<f32>(0f, 0f);
    mb = vec2<f32>(0f, 0f);
    ta = vec3<f32>(0f, 0f, 0f);
    tb = vec3<f32>(0f, 0f, 0f);
    sum = vec2<f32>(0.0001f, 0.0001f);
    i_1 = 0i;
    loop {
        let _e196 = i_1;
        if (_e196 < 14i) {
            let _e199 = uniforms.progress;
            if (_e199 < 0.64f) {
                let _e201 = i_1;
                param_3 = _e201;
                let _e202 = spot((&param_3));
                param_4 = _e202;
                let _e203 = getFromColor((&param_4));
                local = _e203;
            } else {
                local = vec4<f32>(0f, 0f, 0f, 0f);
            }
            let _e204 = local;
            ca = _e204;
            let _e206 = uniforms.progress;
            if (_e206 > 0.36f) {
                let _e208 = i_1;
                param_5 = _e208;
                let _e209 = spot((&param_5));
                param_6 = _e209;
                let _e210 = getToColor((&param_6));
                local_1 = _e210;
            } else {
                local_1 = vec4<f32>(0f, 0f, 0f, 0f);
            }
            let _e211 = local_1;
            cb = _e211;
            let _e212 = ca;
            param_7 = _e212.xyz;
            let _e214 = gl_luma((&param_7));
            let _e215 = cb;
            param_8 = _e215.xyz;
            let _e217 = gl_luma((&param_8));
            l_1 = vec2<f32>(_e214, _e217);
            let _e220 = ca[3u];
            let _e222 = cb[3u];
            let _e224 = sum;
            sum = (_e224 + vec2<f32>(_e220, _e222));
            let _e227 = l_1[0u];
            let _e229 = l_1[0u];
            let _e231 = l_1[0u];
            let _e235 = ca[3u];
            let _e237 = ma;
            ma = (_e237 + (vec2<f32>(_e227, (_e229 * _e231)) * _e235));
            let _e240 = l_1[1u];
            let _e242 = l_1[1u];
            let _e244 = l_1[1u];
            let _e248 = cb[3u];
            let _e250 = mb;
            mb = (_e250 + (vec2<f32>(_e240, (_e242 * _e244)) * _e248));
            let _e252 = ca;
            let _e255 = l_1[0u];
            let _e259 = ca[3u];
            let _e261 = ta;
            ta = (_e261 + ((_e252.xyz - vec3(_e255)) * _e259));
            let _e263 = cb;
            let _e266 = l_1[1u];
            let _e270 = cb[3u];
            let _e272 = tb;
            tb = (_e272 + ((_e263.xyz - vec3(_e266)) * _e270));
            continue;
        } else {
            break;
        }
        continuing {
            let _e274 = i_1;
            i_1 = (_e274 + 1i);
        }
    }
    let _e277 = sum[0u];
    let _e278 = ma;
    ma = (_e278 / vec2(_e277));
    let _e282 = sum[1u];
    let _e283 = mb;
    mb = (_e283 / vec2(_e282));
    let _e287 = sum[0u];
    let _e288 = ta;
    ta = (_e288 / vec3(_e287));
    let _e292 = sum[1u];
    let _e293 = tb;
    tb = (_e293 / vec3(_e292));
    let _e297 = ma[1u];
    let _e299 = ma[0u];
    let _e301 = ma[0u];
    ma[1u] = (sqrt(max((_e297 - (_e299 * _e301)), 0f)) + 0.03f);
    let _e309 = mb[1u];
    let _e311 = mb[0u];
    let _e313 = mb[0u];
    mb[1u] = (sqrt(max((_e309 - (_e311 * _e313)), 0f)) + 0.03f);
    let _e320 = late;
    let _e321 = b;
    let _e322 = a;
    here = select(_e322, _e321, vec4(_e320));
    ha = vec3<f32>(0.00005f, 0.00005f, 0.0001f);
    let _e325 = ha;
    hb = _e325;
    zs = vec4<f32>(-0.93f, -0.31f, 0.31f, 0.93f);
    shareA = vec4<f32>(0f, 0f, 0f, 0f);
    shareB = vec4<f32>(0f, 0f, 0f, 0f);
    i_2 = 0i;
    loop {
        let _e326 = i_2;
        if (_e326 < 14i) {
            let _e328 = i_2;
            param_9 = _e328;
            let _e329 = spot((&param_9));
            at = vec3<f32>(_e329.x, _e329.y, 1f);
            let _e334 = uniforms.progress;
            if (_e334 < 0.64f) {
                let _e336 = at;
                param_10 = _e336.xy;
                let _e338 = getFromColor((&param_10));
                q = _e338;
                let _e339 = q;
                param_11 = _e339.xyz;
                let _e341 = gl_luma((&param_11));
                let _e343 = ma[0u];
                let _e346 = ma[1u];
                d_1 = ((_e341 - _e343) / _e346);
                let _e348 = at;
                let _e350 = q[3u];
                let _e352 = d_1;
                let _e356 = ha;
                ha = (_e356 + ((_e348 * _e350) * exp((2.5f * _e352))));
                let _e358 = d_1;
                let _e359 = zs;
                let _e366 = q[3u];
                let _e369 = sum[0u];
                let _e372 = shareA;
                shareA = (_e372 + ((smoothstep(vec4(-0.5f), vec4(0.5f), (vec4(_e358) - _e359)) * _e366) / vec4(_e369)));
            }
            let _e375 = uniforms.progress;
            if (_e375 > 0.36f) {
                let _e377 = at;
                param_12 = _e377.xy;
                let _e379 = getToColor((&param_12));
                q_1 = _e379;
                let _e380 = q_1;
                param_13 = _e380.xyz;
                let _e382 = gl_luma((&param_13));
                let _e384 = mb[0u];
                let _e387 = mb[1u];
                d_2 = ((_e382 - _e384) / _e387);
                let _e389 = at;
                let _e391 = q_1[3u];
                let _e393 = d_2;
                let _e397 = hb;
                hb = (_e397 + ((_e389 * _e391) * exp((2.5f * _e393))));
                let _e399 = d_2;
                let _e400 = zs;
                let _e407 = q_1[3u];
                let _e410 = sum[1u];
                let _e413 = shareB;
                shareB = (_e413 + ((smoothstep(vec4(-0.5f), vec4(0.5f), (vec4(_e399) - _e400)) * _e407) / vec4(_e410)));
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e415 = i_2;
            i_2 = (_e415 + 1i);
        }
    }
    let _e418 = uniforms.ratio;
    asp = vec2<f32>(_e418, 1f);
    let _e420 = asp;
    let _e422 = ha;
    let _e425 = ha[2u];
    let _e428 = hb;
    let _e431 = hb[2u];
    let _e435 = uniforms.progress;
    sun = ((_e420 * 0.8f) * (mix((_e422.xy / vec2(_e425)), (_e428.xy / vec2(_e431)), vec2(smoothstep(0.36f, 0.64f, _e435))) - vec2(0.5f)));
    let _e443 = uniforms.progress;
    let _e447 = uniforms.progress;
    let _e452 = sun[1u];
    sun[1u] = (_e452 + ((0.14f * smoothstep(0.36f, 0.5f, _e443)) * (1f - smoothstep(0.5f, 0.64f, _e447))));
    let _e455 = (*uv_2);
    let _e458 = asp;
    p_1 = ((_e455 - vec2(0.5f)) * _e458);
    let _e460 = p_1;
    let _e461 = sun;
    let _e464 = asp;
    away = clamp((length((_e460 - _e461)) / (0.6f * length(_e464))), 0f, 1f);
    let _e469 = late;
    if _e469 {
        let _e470 = away;
        let _e474 = uniforms.progress;
        local_2 = ((0.84f + (0.12f * _e470)) - _e474);
    } else {
        let _e477 = uniforms.progress;
        let _e479 = away;
        local_2 = ((_e477 - 0.04f) - (0.12f * (1f - _e479)));
    }
    let _e483 = local_2;
    when = _e483;
    let _e484 = when;
    bend = smoothstep(0f, 1f, (_e484 / 0.2f));
    y = 0f;
    let _e487 = bend;
    if (_e487 < 1f) {
        let _e489 = bend;
        melt = smoothstep(0f, 0.55f, _e489);
        let _e491 = here;
        param_14 = _e491.xyz;
        let _e493 = gl_luma((&param_14));
        let _e495 = here[3u];
        let _e498 = here[3u];
        acc = vec2<f32>((_e493 * _e495), _e498);
        let _e500 = late;
        if _e500 {
            let _e502 = mb[0u];
            local_3 = _e502;
        } else {
            let _e504 = ma[0u];
            local_3 = _e504;
        }
        let _e505 = local_3;
        broad = (vec2<f32>(_e505, 1f) * 0.001f);
        let _e508 = melt;
        if (_e508 < 1f) {
            let _e511 = uniforms.progress;
            let _e514 = uniforms.progress;
            soft = (smoothstep(0f, 0.2f, _e511) * (1f - smoothstep(0.8f, 1f, _e514)));
            i_3 = 0i;
            loop {
                let _e518 = i_3;
                if (_e518 < 14i) {
                    let _e520 = soft;
                    let _e522 = i_3;
                    r = ((0.055f * _e520) * sqrt(((f32(_e522) + 0.5f) / 14f)));
                    let _e528 = i_3;
                    g = (2.39996f * f32(_e528));
                    let _e531 = (*uv_2);
                    let _e532 = r;
                    let _e533 = g;
                    let _e535 = g;
                    let _e540 = uniforms.ratio;
                    param_15 = (_e531 + ((vec2<f32>(cos(_e533), sin(_e535)) * _e532) / vec2<f32>(_e540, 1f)));
                    let _e544 = fold((&param_15));
                    q_2 = _e544;
                    let _e545 = late;
                    if _e545 {
                        let _e546 = q_2;
                        param_16 = _e546;
                        let _e547 = getToColor((&param_16));
                        local_4 = _e547;
                    } else {
                        let _e548 = q_2;
                        param_17 = _e548;
                        let _e549 = getFromColor((&param_17));
                        local_4 = _e549;
                    }
                    let _e550 = local_4;
                    c_2 = _e550;
                    let _e551 = c_2;
                    param_18 = _e551.xyz;
                    let _e553 = gl_luma((&param_18));
                    let _e555 = c_2[3u];
                    let _e558 = c_2[3u];
                    let _e560 = acc;
                    acc = (_e560 + vec2<f32>((_e553 * _e555), _e558));
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e562 = i_3;
                    i_3 = (_e562 + 1i);
                }
            }
        }
        let _e564 = melt;
        if (_e564 > 0f) {
            i_4 = 0i;
            loop {
                let _e566 = i_4;
                if (_e566 < 14i) {
                    let _e568 = (*uv_2);
                    let _e569 = i_4;
                    param_19 = _e569;
                    let _e570 = spot((&param_19));
                    let _e573 = uniforms.ratio;
                    q_3 = ((_e568 - _e570) * vec2<f32>(_e573, 1f));
                    let _e576 = late;
                    if _e576 {
                        let _e577 = i_4;
                        param_20 = _e577;
                        let _e578 = spot((&param_20));
                        param_21 = _e578;
                        let _e579 = getToColor((&param_21));
                        local_5 = _e579;
                    } else {
                        let _e580 = i_4;
                        param_22 = _e580;
                        let _e581 = spot((&param_22));
                        param_23 = _e581;
                        let _e582 = getFromColor((&param_23));
                        local_5 = _e582;
                    }
                    let _e583 = local_5;
                    c_3 = _e583;
                    let _e584 = c_3;
                    param_24 = _e584.xyz;
                    let _e586 = gl_luma((&param_24));
                    let _e589 = c_3[3u];
                    let _e591 = q_3;
                    let _e592 = q_3;
                    let _e597 = broad;
                    broad = (_e597 + ((vec2<f32>(_e586, 1f) * _e589) * exp((-26f * dot(_e591, _e592)))));
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e599 = i_4;
                    i_4 = (_e599 + 1i);
                }
            }
        }
        let _e602 = acc[0u];
        let _e604 = acc[1u];
        let _e608 = broad[0u];
        let _e610 = broad[1u];
        let _e612 = melt;
        y = mix((_e602 / max(_e604, 0.0001f)), (_e608 / _e610), _e612);
        let _e614 = y;
        let _e615 = late;
        if _e615 {
            let _e617 = mb[0u];
            local_6 = _e617;
        } else {
            let _e619 = ma[0u];
            local_6 = _e619;
        }
        let _e620 = local_6;
        let _e622 = late;
        if _e622 {
            let _e624 = mb[1u];
            local_7 = _e624;
        } else {
            let _e626 = ma[1u];
            local_7 = _e626;
        }
        let _e627 = local_7;
        y = ((_e614 - _e620) / _e627);
    }
    let _e629 = bend;
    aa = mix(0.03f, 0.002f, _e629);
    let _e632 = uniforms.progress;
    swing = (2.4f - (4f * _e632));
    col = vec3<f32>(0f, 0f, 0f);
    left = 1f;
    j = 4i;
    loop {
        let _e635 = j;
        if (_e635 >= 0i) {
            let _e637 = j;
            k = f32(_e637);
            let _e639 = k;
            z_1 = ((_e639 - 2f) * 0.62f);
            let _e643 = uniforms.progress;
            let _e644 = k;
            turn = smoothstep(0f, 1f, ((_e643 - (0.45f - (0.02f * _e644))) / 0.18f));
            cover = 1f;
            let _e650 = j;
            if (_e650 > 0i) {
                let _e652 = j;
                if (_e652 == 4i) {
                    let _e655 = shareA[3u];
                    let _e657 = shareB[3u];
                    local_8 = vec2<f32>(_e655, _e657);
                } else {
                    let _e659 = j;
                    if (_e659 == 3i) {
                        let _e662 = shareA[2u];
                        let _e664 = shareB[2u];
                        local_9 = vec2<f32>(_e662, _e664);
                    } else {
                        let _e666 = j;
                        if (_e666 == 2i) {
                            let _e669 = shareA[1u];
                            let _e671 = shareB[1u];
                            local_10 = vec2<f32>(_e669, _e671);
                        } else {
                            let _e674 = shareA[0u];
                            let _e676 = shareB[0u];
                            local_10 = vec2<f32>(_e674, _e676);
                        }
                        let _e678 = local_10;
                        local_9 = _e678;
                    }
                    let _e679 = local_9;
                    local_8 = _e679;
                }
                let _e680 = local_8;
                share = _e680;
                let _e682 = uniforms.size;
                let _e684 = share[0u];
                let _e686 = share[1u];
                let _e687 = turn;
                let _e690 = uniforms.ratio;
                let _e695 = k;
                r_1 = ((_e682 * sqrt(((mix(_e684, _e686, _e687) * _e690) / 2.4f))) + (0.025f * (5f - _e695)));
                let _e699 = sun;
                let _e700 = k;
                let _e704 = k;
                let _e706 = swing;
                let _e708 = swing;
                c0_ = ((_e699 * (0.4f + (0.15f * _e700))) + (vec2<f32>(cos(_e706), sin(_e708)) * (0.035f * _e704)));
                let _e713 = aa;
                let _e715 = aa;
                let _e716 = y;
                let _e717 = z_1;
                let _e721 = r_1;
                let _e722 = p_1;
                let _e723 = c0_;
                let _e727 = bend;
                cover = smoothstep(-(_e713), _e715, mix((0.22f * ((_e716 - _e717) + 0.31f)), (_e721 - length((_e722 - _e723))), _e727));
            }
            let _e730 = cover;
            if (_e730 <= 0f) {
                continue;
            }
            pa = vec4<f32>(0f, 0f, 0f, 0f);
            pb = vec4<f32>(0f, 0f, 0f, 0f);
            i_5 = 0i;
            loop {
                let _e732 = i_5;
                if (_e732 < 14i) {
                    let _e734 = turn;
                    if (_e734 < 1f) {
                        let _e736 = i_5;
                        param_25 = _e736;
                        let _e737 = spot((&param_25));
                        param_26 = _e737;
                        let _e738 = getFromColor((&param_26));
                        q_4 = _e738;
                        let _e739 = q_4;
                        let _e740 = _e739.xyz;
                        let _e745 = q_4;
                        param_27 = _e745;
                        let _e746 = ma;
                        param_28 = _e746;
                        let _e747 = ta;
                        param_29 = _e747;
                        let _e748 = z_1;
                        param_30 = _e748;
                        let _e749 = weight((&param_27), (&param_28), (&param_29), (&param_30));
                        let _e751 = pa;
                        pa = (_e751 + (vec4<f32>(_e740.x, _e740.y, _e740.z, 1f) * _e749));
                    }
                    let _e753 = turn;
                    if (_e753 > 0f) {
                        let _e755 = i_5;
                        param_31 = _e755;
                        let _e756 = spot((&param_31));
                        param_32 = _e756;
                        let _e757 = getToColor((&param_32));
                        q_5 = _e757;
                        let _e758 = q_5;
                        let _e759 = _e758.xyz;
                        let _e764 = q_5;
                        param_33 = _e764;
                        let _e765 = mb;
                        param_34 = _e765;
                        let _e766 = tb;
                        param_35 = _e766;
                        let _e767 = z_1;
                        param_36 = _e767;
                        let _e768 = weight((&param_33), (&param_34), (&param_35), (&param_36));
                        let _e770 = pb;
                        pb = (_e770 + (vec4<f32>(_e759.x, _e759.y, _e759.z, 1f) * _e768));
                    }
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e772 = i_5;
                    i_5 = (_e772 + 1i);
                }
            }
            let _e774 = pa;
            let _e777 = pa[3u];
            let _e781 = pb;
            let _e784 = pb[3u];
            let _e788 = turn;
            c_4 = mix((_e774.xyz / vec3(max(_e777, 0.0000001f))), (_e781.xyz / vec3(max(_e784, 0.0000001f))), vec3(_e788));
            let _e792 = ma[0u];
            let _e793 = z_1;
            let _e796 = ma[1u];
            let _e800 = mb[0u];
            let _e801 = z_1;
            let _e804 = mb[1u];
            let _e807 = turn;
            goal = mix((_e792 + ((1.2f * _e793) * _e796)), (_e800 + ((1.2f * _e801) * _e804)), _e807);
            let _e809 = goal;
            let _e810 = c_4;
            let _e811 = c_4;
            param_37 = _e811;
            let _e812 = gl_luma((&param_37));
            let _e816 = uniforms.vivid;
            c_4 = clamp((vec3(_e809) + ((_e810 - vec3(_e812)) * _e816)), vec3(0f), vec3(1f));
            let _e823 = left;
            let _e824 = cover;
            let _e826 = c_4;
            let _e828 = col;
            col = (_e828 + (_e826 * (_e823 * _e824)));
            let _e830 = cover;
            let _e832 = left;
            left = (_e832 * (1f - _e830));
            let _e834 = left;
            if (_e834 <= 0f) {
                break;
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e836 = j;
            j = (_e836 - 1i);
        }
    }
    let _e839 = uniforms.progress;
    let _e842 = uniforms.progress;
    flatness = (smoothstep(0f, 0.16f, _e839) * (1f - smoothstep(0.84f, 1f, _e842)));
    let _e846 = here;
    let _e848 = col;
    let _e849 = flatness;
    let _e851 = mix(_e846.xyz, _e848, vec3(_e849));
    let _e853 = a[3u];
    let _e855 = b[3u];
    let _e857 = uniforms.progress;
    return vec4<f32>(_e851.x, _e851.y, _e851.z, mix(_e853, _e855, smoothstep(0.34f, 0.66f, _e857)));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.size = params.size;
    uniforms.vivid = params.vivid;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
