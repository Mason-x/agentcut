// Adapted from gl-transitions@3.7.0 (TidalBands)
struct Params {
    stripes: f32,
    swing: f32,
    vivid: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    stripes: f32,
    swing: f32,
    vivid: f32,
}

var<private> uniforms: GlUniforms;


fn gl_luma(c: ptr<function, vec3<f32>>) -> f32 {
    let _e69 = (*c);
    return dot(_e69, vec3<f32>(0.299f, 0.587f, 0.114f));
}

fn weight(c_1: ptr<function, vec4<f32>>, stats: ptr<function, vec2<f32>>, tint: ptr<function, vec3<f32>>, z: ptr<function, f32>) -> f32 {
    var l: f32;
    var param: vec3<f32>;
    var d: f32;
    var s: f32;
    var w: f32;

    let _e77 = (*c_1);
    param = _e77.xyz;
    let _e79 = gl_luma((&param));
    l = _e79;
    let _e80 = l;
    let _e82 = (*stats)[0u];
    let _e85 = (*stats)[1u];
    let _e87 = (*z);
    d = (((_e80 - _e82) / _e85) - _e87);
    let _e89 = (*c_1);
    let _e91 = l;
    let _e96 = (*c_1);
    let _e98 = l;
    let _e101 = (*tint);
    s = ((0.4f * length((_e89.xyz - vec3(_e91)))) + length(((_e96.xyz - vec3(_e98)) - _e101)));
    let _e105 = d;
    let _e107 = d;
    let _e110 = s;
    w = (exp(((-4f * _e105) * _e107)) * (0.1f + _e110));
    let _e113 = w;
    let _e114 = w;
    let _e116 = w;
    w = (_e116 * (_e113 * _e114));
    let _e119 = (*c_1)[3u];
    let _e120 = w;
    let _e122 = w;
    return (((_e119 * _e120) * _e122) + 0.0000001f);
}

fn fold(p: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e69 = (*p);
    let _e70 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e69 - (floor((_e69 / _e70)) * _e70)))));
}

fn spot(i: ptr<function, i32>) -> vec2<f32> {
    let _e69 = (*i);
    return fract(((vec2<f32>(0.754878f, 0.56984f) * f32(_e69)) + vec2(0.4f)));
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
    var p_1: vec2<f32>;
    var stream: f32;
    var when: f32;
    var local_2: f32;
    var bend: f32;
    var y: f32;
    var melt: f32;
    var acc: vec2<f32>;
    var param_9: vec3<f32>;
    var broad: vec2<f32>;
    var local_3: f32;
    var soft: f32;
    var i_2: i32;
    var r: f32;
    var g: f32;
    var q: vec2<f32>;
    var param_10: vec2<f32>;
    var c_2: vec4<f32>;
    var local_4: vec4<f32>;
    var param_11: vec2<f32>;
    var param_12: vec2<f32>;
    var param_13: vec3<f32>;
    var i_3: i32;
    var q_1: vec2<f32>;
    var param_14: i32;
    var c_3: vec4<f32>;
    var local_5: vec4<f32>;
    var param_15: i32;
    var param_16: vec2<f32>;
    var param_17: i32;
    var param_18: vec2<f32>;
    var param_19: vec3<f32>;
    var local_6: f32;
    var local_7: f32;
    var s_1: f32;
    var g_1: f32;
    var wave: f32;
    var aa: f32;
    var col: vec3<f32>;
    var left: f32;
    var j: i32;
    var k: f32;
    var z_1: f32;
    var h: f32;
    var cover: f32;
    var local_8: f32;
    var turn: f32;
    var pa: vec4<f32>;
    var pb: vec4<f32>;
    var i_4: i32;
    var q_2: vec4<f32>;
    var param_20: i32;
    var param_21: vec2<f32>;
    var param_22: vec4<f32>;
    var param_23: vec2<f32>;
    var param_24: vec3<f32>;
    var param_25: f32;
    var q_3: vec4<f32>;
    var param_26: i32;
    var param_27: vec2<f32>;
    var param_28: vec4<f32>;
    var param_29: vec2<f32>;
    var param_30: vec3<f32>;
    var param_31: f32;
    var c_4: vec3<f32>;
    var goal: f32;
    var param_32: vec3<f32>;
    var flatness: f32;

    let _e160 = (*uv_2);
    param_1 = _e160;
    let _e161 = getFromColor((&param_1));
    a = _e161;
    let _e162 = (*uv_2);
    param_2 = _e162;
    let _e163 = getToColor((&param_2));
    b = _e163;
    let _e165 = uniforms.progress;
    late = (_e165 > 0.5f);
    ma = vec2<f32>(0f, 0f);
    mb = vec2<f32>(0f, 0f);
    ta = vec3<f32>(0f, 0f, 0f);
    tb = vec3<f32>(0f, 0f, 0f);
    sum = vec2<f32>(0.0001f, 0.0001f);
    i_1 = 0i;
    loop {
        let _e167 = i_1;
        if (_e167 < 14i) {
            let _e170 = uniforms.progress;
            if (_e170 < 0.64f) {
                let _e172 = i_1;
                param_3 = _e172;
                let _e173 = spot((&param_3));
                param_4 = _e173;
                let _e174 = getFromColor((&param_4));
                local = _e174;
            } else {
                local = vec4<f32>(0f, 0f, 0f, 0f);
            }
            let _e175 = local;
            ca = _e175;
            let _e177 = uniforms.progress;
            if (_e177 > 0.36f) {
                let _e179 = i_1;
                param_5 = _e179;
                let _e180 = spot((&param_5));
                param_6 = _e180;
                let _e181 = getToColor((&param_6));
                local_1 = _e181;
            } else {
                local_1 = vec4<f32>(0f, 0f, 0f, 0f);
            }
            let _e182 = local_1;
            cb = _e182;
            let _e183 = ca;
            param_7 = _e183.xyz;
            let _e185 = gl_luma((&param_7));
            let _e186 = cb;
            param_8 = _e186.xyz;
            let _e188 = gl_luma((&param_8));
            l_1 = vec2<f32>(_e185, _e188);
            let _e191 = ca[3u];
            let _e193 = cb[3u];
            let _e195 = sum;
            sum = (_e195 + vec2<f32>(_e191, _e193));
            let _e198 = l_1[0u];
            let _e200 = l_1[0u];
            let _e202 = l_1[0u];
            let _e206 = ca[3u];
            let _e208 = ma;
            ma = (_e208 + (vec2<f32>(_e198, (_e200 * _e202)) * _e206));
            let _e211 = l_1[1u];
            let _e213 = l_1[1u];
            let _e215 = l_1[1u];
            let _e219 = cb[3u];
            let _e221 = mb;
            mb = (_e221 + (vec2<f32>(_e211, (_e213 * _e215)) * _e219));
            let _e223 = ca;
            let _e226 = l_1[0u];
            let _e230 = ca[3u];
            let _e232 = ta;
            ta = (_e232 + ((_e223.xyz - vec3(_e226)) * _e230));
            let _e234 = cb;
            let _e237 = l_1[1u];
            let _e241 = cb[3u];
            let _e243 = tb;
            tb = (_e243 + ((_e234.xyz - vec3(_e237)) * _e241));
            continue;
        } else {
            break;
        }
        continuing {
            let _e245 = i_1;
            i_1 = (_e245 + 1i);
        }
    }
    let _e248 = sum[0u];
    let _e249 = ma;
    ma = (_e249 / vec2(_e248));
    let _e253 = sum[1u];
    let _e254 = mb;
    mb = (_e254 / vec2(_e253));
    let _e258 = sum[0u];
    let _e259 = ta;
    ta = (_e259 / vec3(_e258));
    let _e263 = sum[1u];
    let _e264 = tb;
    tb = (_e264 / vec3(_e263));
    let _e268 = ma[1u];
    let _e270 = ma[0u];
    let _e272 = ma[0u];
    ma[1u] = (sqrt(max((_e268 - (_e270 * _e272)), 0f)) + 0.03f);
    let _e280 = mb[1u];
    let _e282 = mb[0u];
    let _e284 = mb[0u];
    mb[1u] = (sqrt(max((_e280 - (_e282 * _e284)), 0f)) + 0.03f);
    let _e291 = late;
    let _e292 = b;
    let _e293 = a;
    here = select(_e293, _e292, vec4(_e291));
    let _e296 = (*uv_2);
    let _e300 = uniforms.ratio;
    p_1 = ((_e296 - vec2(0.5f)) * vec2<f32>(_e300, 1f));
    let _e304 = p_1[1u];
    let _e306 = p_1[0u];
    let _e310 = uniforms.ratio;
    stream = clamp((0.5f + ((_e304 + (0.45f * _e306)) / (1f + (0.45f * _e310)))), 0f, 1f);
    let _e316 = late;
    if _e316 {
        let _e317 = stream;
        let _e321 = uniforms.progress;
        local_2 = ((0.84f + (0.12f * _e317)) - _e321);
    } else {
        let _e324 = uniforms.progress;
        let _e326 = stream;
        local_2 = ((_e324 - 0.04f) - (0.12f * _e326));
    }
    let _e329 = local_2;
    when = _e329;
    let _e330 = when;
    bend = smoothstep(0f, 1f, (_e330 / 0.2f));
    y = 0f;
    let _e333 = bend;
    if (_e333 < 1f) {
        let _e335 = bend;
        melt = smoothstep(0f, 0.55f, _e335);
        let _e337 = here;
        param_9 = _e337.xyz;
        let _e339 = gl_luma((&param_9));
        let _e341 = here[3u];
        let _e344 = here[3u];
        acc = vec2<f32>((_e339 * _e341), _e344);
        let _e346 = late;
        if _e346 {
            let _e348 = mb[0u];
            local_3 = _e348;
        } else {
            let _e350 = ma[0u];
            local_3 = _e350;
        }
        let _e351 = local_3;
        broad = (vec2<f32>(_e351, 1f) * 0.001f);
        let _e354 = melt;
        if (_e354 < 1f) {
            let _e357 = uniforms.progress;
            let _e360 = uniforms.progress;
            soft = (smoothstep(0f, 0.2f, _e357) * (1f - smoothstep(0.8f, 1f, _e360)));
            i_2 = 0i;
            loop {
                let _e364 = i_2;
                if (_e364 < 14i) {
                    let _e366 = soft;
                    let _e368 = i_2;
                    r = ((0.055f * _e366) * sqrt(((f32(_e368) + 0.5f) / 14f)));
                    let _e374 = i_2;
                    g = (2.39996f * f32(_e374));
                    let _e377 = (*uv_2);
                    let _e378 = r;
                    let _e379 = g;
                    let _e381 = g;
                    let _e386 = uniforms.ratio;
                    param_10 = (_e377 + ((vec2<f32>(cos(_e379), sin(_e381)) * _e378) / vec2<f32>(_e386, 1f)));
                    let _e390 = fold((&param_10));
                    q = _e390;
                    let _e391 = late;
                    if _e391 {
                        let _e392 = q;
                        param_11 = _e392;
                        let _e393 = getToColor((&param_11));
                        local_4 = _e393;
                    } else {
                        let _e394 = q;
                        param_12 = _e394;
                        let _e395 = getFromColor((&param_12));
                        local_4 = _e395;
                    }
                    let _e396 = local_4;
                    c_2 = _e396;
                    let _e397 = c_2;
                    param_13 = _e397.xyz;
                    let _e399 = gl_luma((&param_13));
                    let _e401 = c_2[3u];
                    let _e404 = c_2[3u];
                    let _e406 = acc;
                    acc = (_e406 + vec2<f32>((_e399 * _e401), _e404));
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e408 = i_2;
                    i_2 = (_e408 + 1i);
                }
            }
        }
        let _e410 = melt;
        if (_e410 > 0f) {
            i_3 = 0i;
            loop {
                let _e412 = i_3;
                if (_e412 < 14i) {
                    let _e414 = (*uv_2);
                    let _e415 = i_3;
                    param_14 = _e415;
                    let _e416 = spot((&param_14));
                    let _e419 = uniforms.ratio;
                    q_1 = ((_e414 - _e416) * vec2<f32>(_e419, 1f));
                    let _e422 = late;
                    if _e422 {
                        let _e423 = i_3;
                        param_15 = _e423;
                        let _e424 = spot((&param_15));
                        param_16 = _e424;
                        let _e425 = getToColor((&param_16));
                        local_5 = _e425;
                    } else {
                        let _e426 = i_3;
                        param_17 = _e426;
                        let _e427 = spot((&param_17));
                        param_18 = _e427;
                        let _e428 = getFromColor((&param_18));
                        local_5 = _e428;
                    }
                    let _e429 = local_5;
                    c_3 = _e429;
                    let _e430 = c_3;
                    param_19 = _e430.xyz;
                    let _e432 = gl_luma((&param_19));
                    let _e435 = c_3[3u];
                    let _e437 = q_1;
                    let _e438 = q_1;
                    let _e443 = broad;
                    broad = (_e443 + ((vec2<f32>(_e432, 1f) * _e435) * exp((-26f * dot(_e437, _e438)))));
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e445 = i_3;
                    i_3 = (_e445 + 1i);
                }
            }
        }
        let _e448 = acc[0u];
        let _e450 = acc[1u];
        let _e454 = broad[0u];
        let _e456 = broad[1u];
        let _e458 = melt;
        y = mix((_e448 / max(_e450, 0.0001f)), (_e454 / _e456), _e458);
        let _e460 = y;
        let _e461 = late;
        if _e461 {
            let _e463 = mb[0u];
            local_6 = _e463;
        } else {
            let _e465 = ma[0u];
            local_6 = _e465;
        }
        let _e466 = local_6;
        let _e468 = late;
        if _e468 {
            let _e470 = mb[1u];
            local_7 = _e470;
        } else {
            let _e472 = ma[1u];
            local_7 = _e472;
        }
        let _e473 = local_7;
        y = ((_e460 - _e466) / _e473);
    }
    let _e476 = p_1[1u];
    let _e478 = p_1[0u];
    let _e482 = uniforms.swing;
    let _e484 = p_1[0u];
    let _e487 = p_1[1u];
    let _e491 = uniforms.progress;
    let _e498 = uniforms.progress;
    s_1 = (((_e476 + (0.45f * _e478)) + (_e482 * sin((((4.2f * _e484) - (1.6f * _e487)) + (7f * _e491))))) - (1.1f * _e498));
    let _e501 = s_1;
    let _e503 = uniforms.stripes;
    g_1 = fract((_e501 * _e503));
    let _e506 = g_1;
    let _e508 = g_1;
    wave = min((_e506 / 0.93f), ((1f - _e508) / 0.07f));
    let _e513 = uniforms.stripes;
    let _e515 = g_1;
    let _e519 = bend;
    aa = mix(0.03f, ((0.002f * _e513) * select(1f, 13f, (_e515 > 0.93f))), _e519);
    col = vec3<f32>(0f, 0f, 0f);
    left = 1f;
    j = 4i;
    loop {
        let _e521 = j;
        if (_e521 >= 0i) {
            let _e523 = j;
            k = f32(_e523);
            let _e525 = k;
            z_1 = ((_e525 - 2f) * 0.62f);
            let _e528 = y;
            let _e529 = z_1;
            let _e533 = wave;
            let _e534 = k;
            let _e537 = bend;
            h = mix((0.22f * ((_e528 - _e529) + 0.31f)), (_e533 - (0.2f * _e534)), _e537);
            let _e539 = j;
            if (_e539 == 0i) {
                local_8 = 1f;
            } else {
                let _e541 = aa;
                let _e543 = aa;
                let _e544 = h;
                local_8 = smoothstep(-(_e541), _e543, _e544);
            }
            let _e546 = local_8;
            cover = _e546;
            let _e547 = cover;
            if (_e547 <= 0f) {
                continue;
            }
            let _e550 = uniforms.progress;
            let _e551 = k;
            turn = smoothstep(0f, 1f, ((_e550 - (0.44f - (0.02f * _e551))) / 0.18f));
            pa = vec4<f32>(0f, 0f, 0f, 0f);
            pb = vec4<f32>(0f, 0f, 0f, 0f);
            i_4 = 0i;
            loop {
                let _e557 = i_4;
                if (_e557 < 14i) {
                    let _e559 = turn;
                    if (_e559 < 1f) {
                        let _e561 = i_4;
                        param_20 = _e561;
                        let _e562 = spot((&param_20));
                        param_21 = _e562;
                        let _e563 = getFromColor((&param_21));
                        q_2 = _e563;
                        let _e564 = q_2;
                        let _e565 = _e564.xyz;
                        let _e570 = q_2;
                        param_22 = _e570;
                        let _e571 = ma;
                        param_23 = _e571;
                        let _e572 = ta;
                        param_24 = _e572;
                        let _e573 = z_1;
                        param_25 = _e573;
                        let _e574 = weight((&param_22), (&param_23), (&param_24), (&param_25));
                        let _e576 = pa;
                        pa = (_e576 + (vec4<f32>(_e565.x, _e565.y, _e565.z, 1f) * _e574));
                    }
                    let _e578 = turn;
                    if (_e578 > 0f) {
                        let _e580 = i_4;
                        param_26 = _e580;
                        let _e581 = spot((&param_26));
                        param_27 = _e581;
                        let _e582 = getToColor((&param_27));
                        q_3 = _e582;
                        let _e583 = q_3;
                        let _e584 = _e583.xyz;
                        let _e589 = q_3;
                        param_28 = _e589;
                        let _e590 = mb;
                        param_29 = _e590;
                        let _e591 = tb;
                        param_30 = _e591;
                        let _e592 = z_1;
                        param_31 = _e592;
                        let _e593 = weight((&param_28), (&param_29), (&param_30), (&param_31));
                        let _e595 = pb;
                        pb = (_e595 + (vec4<f32>(_e584.x, _e584.y, _e584.z, 1f) * _e593));
                    }
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e597 = i_4;
                    i_4 = (_e597 + 1i);
                }
            }
            let _e599 = pa;
            let _e602 = pa[3u];
            let _e606 = pb;
            let _e609 = pb[3u];
            let _e613 = turn;
            c_4 = mix((_e599.xyz / vec3(max(_e602, 0.0000001f))), (_e606.xyz / vec3(max(_e609, 0.0000001f))), vec3(_e613));
            let _e617 = ma[0u];
            let _e618 = z_1;
            let _e621 = ma[1u];
            let _e625 = mb[0u];
            let _e626 = z_1;
            let _e629 = mb[1u];
            let _e632 = turn;
            goal = mix((_e617 + ((1.2f * _e618) * _e621)), (_e625 + ((1.2f * _e626) * _e629)), _e632);
            let _e634 = goal;
            let _e635 = c_4;
            let _e636 = c_4;
            param_32 = _e636;
            let _e637 = gl_luma((&param_32));
            let _e641 = uniforms.vivid;
            c_4 = clamp((vec3(_e634) + ((_e635 - vec3(_e637)) * _e641)), vec3(0f), vec3(1f));
            let _e648 = left;
            let _e649 = cover;
            let _e651 = c_4;
            let _e653 = col;
            col = (_e653 + (_e651 * (_e648 * _e649)));
            let _e655 = cover;
            let _e657 = left;
            left = (_e657 * (1f - _e655));
            let _e659 = left;
            if (_e659 <= 0f) {
                break;
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e661 = j;
            j = (_e661 - 1i);
        }
    }
    let _e664 = uniforms.progress;
    let _e667 = uniforms.progress;
    flatness = (smoothstep(0f, 0.16f, _e664) * (1f - smoothstep(0.84f, 1f, _e667)));
    let _e671 = here;
    let _e673 = col;
    let _e674 = flatness;
    let _e676 = mix(_e671.xyz, _e673, vec3(_e674));
    let _e678 = a[3u];
    let _e680 = b[3u];
    let _e682 = uniforms.progress;
    return vec4<f32>(_e676.x, _e676.y, _e676.z, mix(_e678, _e680, smoothstep(0.34f, 0.66f, _e682)));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.stripes = params.stripes;
    uniforms.swing = params.swing;
    uniforms.vivid = params.vivid;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
