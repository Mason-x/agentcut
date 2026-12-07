// Adapted from gl-transitions@3.7.0 (TonalHills)
struct Params {
    waves: f32,
    travel: f32,
    vivid: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    waves: f32,
    travel: f32,
    vivid: f32,
}

var<private> uniforms: GlUniforms;


fn gl_luma(c: ptr<function, vec3<f32>>) -> f32 {
    let _e74 = (*c);
    return dot(_e74, vec3<f32>(0.299f, 0.587f, 0.114f));
}

fn weight(c_1: ptr<function, vec4<f32>>, stats: ptr<function, vec2<f32>>, tint: ptr<function, vec3<f32>>, z: ptr<function, f32>) -> f32 {
    var l: f32;
    var param: vec3<f32>;
    var d: f32;
    var s: f32;
    var w: f32;

    let _e82 = (*c_1);
    param = _e82.xyz;
    let _e84 = gl_luma((&param));
    l = _e84;
    let _e85 = l;
    let _e87 = (*stats)[0u];
    let _e90 = (*stats)[1u];
    let _e92 = (*z);
    d = (((_e85 - _e87) / _e90) - _e92);
    let _e94 = (*c_1);
    let _e96 = l;
    let _e101 = (*c_1);
    let _e103 = l;
    let _e106 = (*tint);
    s = ((0.4f * length((_e94.xyz - vec3(_e96)))) + length(((_e101.xyz - vec3(_e103)) - _e106)));
    let _e110 = d;
    let _e112 = d;
    let _e115 = s;
    w = (exp(((-4f * _e110) * _e112)) * (0.1f + _e115));
    let _e118 = w;
    let _e119 = w;
    let _e121 = w;
    w = (_e121 * (_e118 * _e119));
    let _e124 = (*c_1)[3u];
    let _e125 = w;
    let _e127 = w;
    return (((_e124 * _e125) * _e127) + 0.0000001f);
}

fn fold(p: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e74 = (*p);
    let _e75 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e74 - (floor((_e74 / _e75)) * _e75)))));
}

fn spot(i: ptr<function, i32>) -> vec2<f32> {
    let _e74 = (*i);
    return fract(((vec2<f32>(0.754878f, 0.56984f) * f32(_e74)) + vec2(0.4f)));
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
    var aa: f32;
    var nears: vec4<f32>;
    var ks: vec4<f32>;
    var zc: vec4<f32>;
    var turns: vec4<f32>;
    var top: vec4<f32>;
    var grownA: vec4<f32>;
    var grownB: vec4<f32>;
    var totalA: vec4<f32>;
    var totalB: vec4<f32>;
    var xa: vec4<f32>;
    var xb: vec4<f32>;
    var i_4: i32;
    var c_4: vec4<f32>;
    var param_20: i32;
    var param_21: vec2<f32>;
    var dx: vec4<f32>;
    var param_22: i32;
    var w_1: vec4<f32>;
    var param_23: vec3<f32>;
    var c_5: vec4<f32>;
    var param_24: i32;
    var param_25: vec2<f32>;
    var dx_1: vec4<f32>;
    var param_26: i32;
    var w_2: vec4<f32>;
    var param_27: vec3<f32>;
    var covers: vec4<f32>;
    var col: vec3<f32>;
    var left: f32;
    var j: i32;
    var cover: f32;
    var local_8: f32;
    var local_9: f32;
    var local_10: f32;
    var local_11: f32;
    var k: f32;
    var z_1: f32;
    var turn: f32;
    var pa: vec4<f32>;
    var pb: vec4<f32>;
    var i_5: i32;
    var q_2: vec4<f32>;
    var param_28: i32;
    var param_29: vec2<f32>;
    var param_30: vec4<f32>;
    var param_31: vec2<f32>;
    var param_32: vec3<f32>;
    var param_33: f32;
    var q_3: vec4<f32>;
    var param_34: i32;
    var param_35: vec2<f32>;
    var param_36: vec4<f32>;
    var param_37: vec2<f32>;
    var param_38: vec3<f32>;
    var param_39: f32;
    var c_6: vec3<f32>;
    var goal: f32;
    var param_40: vec3<f32>;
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
    let _e325 = late;
    if _e325 {
        let _e327 = (*uv_2)[1u];
        let _e331 = uniforms.progress;
        local_2 = ((0.84f + (0.12f * _e327)) - _e331);
    } else {
        let _e334 = uniforms.progress;
        let _e337 = (*uv_2)[1u];
        local_2 = ((_e334 - 0.04f) - (0.12f * (1f - _e337)));
    }
    let _e341 = local_2;
    when = _e341;
    let _e342 = when;
    bend = smoothstep(0f, 1f, (_e342 / 0.2f));
    y = 0f;
    let _e345 = bend;
    if (_e345 < 1f) {
        let _e347 = bend;
        melt = smoothstep(0f, 0.55f, _e347);
        let _e349 = here;
        param_9 = _e349.xyz;
        let _e351 = gl_luma((&param_9));
        let _e353 = here[3u];
        let _e356 = here[3u];
        acc = vec2<f32>((_e351 * _e353), _e356);
        let _e358 = late;
        if _e358 {
            let _e360 = mb[0u];
            local_3 = _e360;
        } else {
            let _e362 = ma[0u];
            local_3 = _e362;
        }
        let _e363 = local_3;
        broad = (vec2<f32>(_e363, 1f) * 0.001f);
        let _e366 = melt;
        if (_e366 < 1f) {
            let _e369 = uniforms.progress;
            let _e372 = uniforms.progress;
            soft = (smoothstep(0f, 0.2f, _e369) * (1f - smoothstep(0.8f, 1f, _e372)));
            i_2 = 0i;
            loop {
                let _e376 = i_2;
                if (_e376 < 14i) {
                    let _e378 = soft;
                    let _e380 = i_2;
                    r = ((0.055f * _e378) * sqrt(((f32(_e380) + 0.5f) / 14f)));
                    let _e386 = i_2;
                    g = (2.39996f * f32(_e386));
                    let _e389 = (*uv_2);
                    let _e390 = r;
                    let _e391 = g;
                    let _e393 = g;
                    let _e398 = uniforms.ratio;
                    param_10 = (_e389 + ((vec2<f32>(cos(_e391), sin(_e393)) * _e390) / vec2<f32>(_e398, 1f)));
                    let _e402 = fold((&param_10));
                    q = _e402;
                    let _e403 = late;
                    if _e403 {
                        let _e404 = q;
                        param_11 = _e404;
                        let _e405 = getToColor((&param_11));
                        local_4 = _e405;
                    } else {
                        let _e406 = q;
                        param_12 = _e406;
                        let _e407 = getFromColor((&param_12));
                        local_4 = _e407;
                    }
                    let _e408 = local_4;
                    c_2 = _e408;
                    let _e409 = c_2;
                    param_13 = _e409.xyz;
                    let _e411 = gl_luma((&param_13));
                    let _e413 = c_2[3u];
                    let _e416 = c_2[3u];
                    let _e418 = acc;
                    acc = (_e418 + vec2<f32>((_e411 * _e413), _e416));
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e420 = i_2;
                    i_2 = (_e420 + 1i);
                }
            }
        }
        let _e422 = melt;
        if (_e422 > 0f) {
            i_3 = 0i;
            loop {
                let _e424 = i_3;
                if (_e424 < 14i) {
                    let _e426 = (*uv_2);
                    let _e427 = i_3;
                    param_14 = _e427;
                    let _e428 = spot((&param_14));
                    let _e431 = uniforms.ratio;
                    q_1 = ((_e426 - _e428) * vec2<f32>(_e431, 1f));
                    let _e434 = late;
                    if _e434 {
                        let _e435 = i_3;
                        param_15 = _e435;
                        let _e436 = spot((&param_15));
                        param_16 = _e436;
                        let _e437 = getToColor((&param_16));
                        local_5 = _e437;
                    } else {
                        let _e438 = i_3;
                        param_17 = _e438;
                        let _e439 = spot((&param_17));
                        param_18 = _e439;
                        let _e440 = getFromColor((&param_18));
                        local_5 = _e440;
                    }
                    let _e441 = local_5;
                    c_3 = _e441;
                    let _e442 = c_3;
                    param_19 = _e442.xyz;
                    let _e444 = gl_luma((&param_19));
                    let _e447 = c_3[3u];
                    let _e449 = q_1;
                    let _e450 = q_1;
                    let _e455 = broad;
                    broad = (_e455 + ((vec2<f32>(_e444, 1f) * _e447) * exp((-26f * dot(_e449, _e450)))));
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e457 = i_3;
                    i_3 = (_e457 + 1i);
                }
            }
        }
        let _e460 = acc[0u];
        let _e462 = acc[1u];
        let _e466 = broad[0u];
        let _e468 = broad[1u];
        let _e470 = melt;
        y = mix((_e460 / max(_e462, 0.0001f)), (_e466 / _e468), _e470);
        let _e472 = y;
        let _e473 = late;
        if _e473 {
            let _e475 = mb[0u];
            local_6 = _e475;
        } else {
            let _e477 = ma[0u];
            local_6 = _e477;
        }
        let _e478 = local_6;
        let _e480 = late;
        if _e480 {
            let _e482 = mb[1u];
            local_7 = _e482;
        } else {
            let _e484 = ma[1u];
            local_7 = _e484;
        }
        let _e485 = local_7;
        y = ((_e472 - _e478) / _e485);
    }
    let _e487 = bend;
    aa = mix(0.03f, 0.002f, _e487);
    nears = vec4<f32>(0.25f, 0.5f, 0.75f, 1f);
    ks = vec4<f32>(3f, 2f, 1f, 0f);
    let _e489 = ks;
    zc = (((_e489 - vec4(2f)) * 0.62f) + vec4(0.31f));
    let _e496 = uniforms.progress;
    let _e497 = ks;
    turns = smoothstep(vec4(0f), vec4(1f), ((vec4(_e496) - (vec4(0.36f) - ((_e497 - vec4(4f)) * 0.02f))) / vec4(0.18f)));
    top = vec4<f32>(0f, 0f, 0f, 0f);
    let _e510 = bend;
    if (_e510 > 0f) {
        grownA = vec4<f32>(0f, 0f, 0f, 0f);
        grownB = vec4<f32>(0f, 0f, 0f, 0f);
        totalA = vec4<f32>(0.0001f, 0.0001f, 0.0001f, 0.0001f);
        totalB = vec4<f32>(0.0001f, 0.0001f, 0.0001f, 0.0001f);
        let _e513 = (*uv_2)[0u];
        let _e515 = uniforms.travel;
        let _e517 = nears;
        let _e520 = uniforms.progress;
        xa = (vec4(_e513) + ((_e517 * (0.5f * _e515)) * _e520));
        let _e525 = (*uv_2)[0u];
        let _e527 = uniforms.travel;
        let _e529 = nears;
        let _e532 = uniforms.progress;
        xb = (vec4(_e525) + ((_e529 * (0.5f * _e527)) * (_e532 - 1f)));
        i_4 = 0i;
        loop {
            let _e537 = i_4;
            if (_e537 < 14i) {
                let _e540 = uniforms.progress;
                if (_e540 < 0.64f) {
                    let _e542 = i_4;
                    param_20 = _e542;
                    let _e543 = spot((&param_20));
                    param_21 = _e543;
                    let _e544 = getFromColor((&param_21));
                    c_4 = _e544;
                    let _e545 = i_4;
                    param_22 = _e545;
                    let _e546 = spot((&param_22));
                    let _e548 = xa;
                    dx = (fract(((vec4(_e546.x) - _e548) + vec4(0.5f))) - vec4(0.5f));
                    let _e556 = dx;
                    let _e558 = dx;
                    let _e562 = c_4[3u];
                    w_1 = (exp(((_e556 * -16f) * _e558)) * _e562);
                    let _e564 = w_1;
                    let _e565 = totalA;
                    totalA = (_e565 + _e564);
                    let _e567 = w_1;
                    let _e568 = zc;
                    let _e569 = c_4;
                    param_23 = _e569.xyz;
                    let _e571 = gl_luma((&param_23));
                    let _e573 = ma[0u];
                    let _e576 = ma[1u];
                    let _e584 = grownA;
                    grownA = (_e584 + (_e567 * smoothstep(vec4(-0.5f), vec4(0.5f), (_e568 - vec4(((_e571 - _e573) / _e576))))));
                }
                let _e587 = uniforms.progress;
                if (_e587 > 0.36f) {
                    let _e589 = i_4;
                    param_24 = _e589;
                    let _e590 = spot((&param_24));
                    param_25 = _e590;
                    let _e591 = getToColor((&param_25));
                    c_5 = _e591;
                    let _e592 = i_4;
                    param_26 = _e592;
                    let _e593 = spot((&param_26));
                    let _e595 = xb;
                    dx_1 = (fract(((vec4(_e593.x) - _e595) + vec4(0.5f))) - vec4(0.5f));
                    let _e603 = dx_1;
                    let _e605 = dx_1;
                    let _e609 = c_5[3u];
                    w_2 = (exp(((_e603 * -16f) * _e605)) * _e609);
                    let _e611 = w_2;
                    let _e612 = totalB;
                    totalB = (_e612 + _e611);
                    let _e614 = w_2;
                    let _e615 = zc;
                    let _e616 = c_5;
                    param_27 = _e616.xyz;
                    let _e618 = gl_luma((&param_27));
                    let _e620 = mb[0u];
                    let _e623 = mb[1u];
                    let _e631 = grownB;
                    grownB = (_e631 + (_e614 * smoothstep(vec4(-0.5f), vec4(0.5f), (_e615 - vec4(((_e618 - _e620) / _e623))))));
                }
                continue;
            } else {
                break;
            }
            continuing {
                let _e633 = i_4;
                i_4 = (_e633 + 1i);
            }
        }
        let _e635 = grownA;
        let _e636 = totalA;
        let _e638 = grownB;
        let _e639 = totalB;
        let _e641 = turns;
        let _e646 = ks;
        top = ((vec4(0.04f) + (mix((_e635 / _e636), (_e638 / _e639), _e641) * 0.78f)) + (_e646 * 0.02f));
        let _e650 = uniforms.waves;
        let _e652 = (*uv_2)[0u];
        let _e654 = uniforms.ratio;
        let _e656 = nears;
        let _e661 = nears;
        let _e665 = uniforms.travel;
        let _e667 = uniforms.progress;
        let _e669 = nears;
        let _e677 = top;
        top = (_e677 + (sin(((((vec4(3f) + (_e656 * 1.6f)) * (_e652 * _e654)) + (_e661 * 9.6f)) + ((vec4(4f) + (_e669 * 9f)) * (_e665 * _e667)))) * _e650));
    }
    let _e679 = aa;
    let _e681 = aa;
    let _e682 = zc;
    let _e683 = y;
    let _e687 = top;
    let _e689 = (*uv_2)[1u];
    let _e692 = bend;
    covers = smoothstep(vec4(-(_e679)), vec4(_e681), mix(((_e682 - vec4(_e683)) * 0.22f), (_e687 - vec4(_e689)), vec4(_e692)));
    col = vec3<f32>(0f, 0f, 0f);
    left = 1f;
    j = 4i;
    loop {
        let _e698 = j;
        if (_e698 >= 0i) {
            let _e700 = j;
            if (_e700 == 4i) {
                let _e703 = covers[3u];
                local_8 = _e703;
            } else {
                let _e704 = j;
                if (_e704 == 3i) {
                    let _e707 = covers[2u];
                    local_9 = _e707;
                } else {
                    let _e708 = j;
                    if (_e708 == 2i) {
                        let _e711 = covers[1u];
                        local_10 = _e711;
                    } else {
                        let _e712 = j;
                        if (_e712 == 1i) {
                            let _e715 = covers[0u];
                            local_11 = _e715;
                        } else {
                            local_11 = 1f;
                        }
                        let _e716 = local_11;
                        local_10 = _e716;
                    }
                    let _e717 = local_10;
                    local_9 = _e717;
                }
                let _e718 = local_9;
                local_8 = _e718;
            }
            let _e719 = local_8;
            cover = _e719;
            let _e720 = cover;
            if (_e720 <= 0f) {
                continue;
            }
            let _e722 = j;
            k = (4f - f32(_e722));
            let _e725 = k;
            z_1 = ((_e725 - 2f) * 0.62f);
            let _e729 = uniforms.progress;
            let _e730 = k;
            turn = smoothstep(0f, 1f, ((_e729 - (0.36f - (0.02f * (_e730 - 4f)))) / 0.18f));
            pa = vec4<f32>(0f, 0f, 0f, 0f);
            pb = vec4<f32>(0f, 0f, 0f, 0f);
            i_5 = 0i;
            loop {
                let _e737 = i_5;
                if (_e737 < 14i) {
                    let _e739 = turn;
                    if (_e739 < 1f) {
                        let _e741 = i_5;
                        param_28 = _e741;
                        let _e742 = spot((&param_28));
                        param_29 = _e742;
                        let _e743 = getFromColor((&param_29));
                        q_2 = _e743;
                        let _e744 = q_2;
                        let _e745 = _e744.xyz;
                        let _e750 = q_2;
                        param_30 = _e750;
                        let _e751 = ma;
                        param_31 = _e751;
                        let _e752 = ta;
                        param_32 = _e752;
                        let _e753 = z_1;
                        param_33 = _e753;
                        let _e754 = weight((&param_30), (&param_31), (&param_32), (&param_33));
                        let _e756 = pa;
                        pa = (_e756 + (vec4<f32>(_e745.x, _e745.y, _e745.z, 1f) * _e754));
                    }
                    let _e758 = turn;
                    if (_e758 > 0f) {
                        let _e760 = i_5;
                        param_34 = _e760;
                        let _e761 = spot((&param_34));
                        param_35 = _e761;
                        let _e762 = getToColor((&param_35));
                        q_3 = _e762;
                        let _e763 = q_3;
                        let _e764 = _e763.xyz;
                        let _e769 = q_3;
                        param_36 = _e769;
                        let _e770 = mb;
                        param_37 = _e770;
                        let _e771 = tb;
                        param_38 = _e771;
                        let _e772 = z_1;
                        param_39 = _e772;
                        let _e773 = weight((&param_36), (&param_37), (&param_38), (&param_39));
                        let _e775 = pb;
                        pb = (_e775 + (vec4<f32>(_e764.x, _e764.y, _e764.z, 1f) * _e773));
                    }
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e777 = i_5;
                    i_5 = (_e777 + 1i);
                }
            }
            let _e779 = pa;
            let _e782 = pa[3u];
            let _e786 = pb;
            let _e789 = pb[3u];
            let _e793 = turn;
            c_6 = mix((_e779.xyz / vec3(max(_e782, 0.0000001f))), (_e786.xyz / vec3(max(_e789, 0.0000001f))), vec3(_e793));
            let _e797 = ma[0u];
            let _e798 = z_1;
            let _e801 = ma[1u];
            let _e805 = mb[0u];
            let _e806 = z_1;
            let _e809 = mb[1u];
            let _e812 = turn;
            goal = mix((_e797 + ((1.2f * _e798) * _e801)), (_e805 + ((1.2f * _e806) * _e809)), _e812);
            let _e814 = goal;
            let _e815 = c_6;
            let _e816 = c_6;
            param_40 = _e816;
            let _e817 = gl_luma((&param_40));
            let _e821 = uniforms.vivid;
            c_6 = clamp((vec3(_e814) + ((_e815 - vec3(_e817)) * _e821)), vec3(0f), vec3(1f));
            let _e828 = left;
            let _e829 = cover;
            let _e831 = c_6;
            let _e833 = col;
            col = (_e833 + (_e831 * (_e828 * _e829)));
            let _e835 = cover;
            let _e837 = left;
            left = (_e837 * (1f - _e835));
            let _e839 = left;
            if (_e839 <= 0f) {
                break;
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e841 = j;
            j = (_e841 - 1i);
        }
    }
    let _e844 = uniforms.progress;
    let _e847 = uniforms.progress;
    flatness = (smoothstep(0f, 0.16f, _e844) * (1f - smoothstep(0.84f, 1f, _e847)));
    let _e851 = here;
    let _e853 = col;
    let _e854 = flatness;
    let _e856 = mix(_e851.xyz, _e853, vec3(_e854));
    let _e858 = a[3u];
    let _e860 = b[3u];
    let _e862 = uniforms.progress;
    return vec4<f32>(_e856.x, _e856.y, _e856.z, mix(_e858, _e860, smoothstep(0.34f, 0.66f, _e862)));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.waves = params.waves;
    uniforms.travel = params.travel;
    uniforms.vivid = params.vivid;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
