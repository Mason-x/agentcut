// Adapted from gl-transitions@3.7.0 (Braid)
struct Params {
    thick: f32,
    vivid: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    thick: f32,
    vivid: f32,
}

var<private> uniforms: GlUniforms;


fn gl_luma(c: ptr<function, vec3<f32>>) -> f32 {
    let _e77 = (*c);
    return dot(_e77, vec3<f32>(0.299f, 0.587f, 0.114f));
}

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

fn spot(i: ptr<function, i32>) -> vec2<f32> {
    let _e77 = (*i);
    return fract(((vec2<f32>(0.754878f, 0.56984f) * f32(_e77)) + vec2(0.4f)));
}

fn ink(k: ptr<function, f32>, stats: ptr<function, vec2<f32>>, incoming: ptr<function, bool>, own: ptr<function, vec3<f32>>) -> vec3<f32> {
    var z: f32;
    var sum: vec4<f32>;
    var i_1: i32;
    var c_1: vec4<f32>;
    var local: vec4<f32>;
    var param: i32;
    var param_1: vec2<f32>;
    var param_2: i32;
    var param_3: vec2<f32>;
    var d: f32;
    var param_4: vec3<f32>;
    var c_2: vec3<f32>;
    var param_5: vec3<f32>;

    let _e93 = (*k);
    z = ((_e93 - 2f) * 0.62f);
    let _e96 = (*own);
    sum = (vec4<f32>(_e96.x, _e96.y, _e96.z, 1f) * 0.000001f);
    i_1 = 0i;
    loop {
        let _e102 = i_1;
        if (_e102 < 12i) {
            let _e104 = (*incoming);
            if _e104 {
                let _e105 = i_1;
                param = _e105;
                let _e106 = spot((&param));
                param_1 = _e106;
                let _e107 = getToColor((&param_1));
                local = _e107;
            } else {
                let _e108 = i_1;
                param_2 = _e108;
                let _e109 = spot((&param_2));
                param_3 = _e109;
                let _e110 = getFromColor((&param_3));
                local = _e110;
            }
            let _e111 = local;
            c_1 = _e111;
            let _e112 = c_1;
            param_4 = _e112.xyz;
            let _e114 = gl_luma((&param_4));
            let _e116 = (*stats)[0u];
            let _e119 = (*stats)[1u];
            let _e121 = z;
            d = (((_e114 - _e116) / _e119) - _e121);
            let _e123 = c_1;
            let _e124 = _e123.xyz;
            let _e130 = c_1[3u];
            let _e131 = d;
            let _e133 = d;
            let _e139 = sum;
            sum = (_e139 + (vec4<f32>(_e124.x, _e124.y, _e124.z, 1f) * (_e130 * (exp(((-6f * _e131) * _e133)) + 0.001f))));
            continue;
        } else {
            break;
        }
        continuing {
            let _e141 = i_1;
            i_1 = (_e141 + 1i);
        }
    }
    let _e143 = sum;
    let _e146 = sum[3u];
    c_2 = (_e143.xyz / vec3(_e146));
    let _e150 = (*stats)[0u];
    let _e151 = z;
    let _e154 = (*stats)[1u];
    let _e157 = c_2;
    let _e158 = c_2;
    param_5 = _e158;
    let _e159 = gl_luma((&param_5));
    let _e163 = uniforms.vivid;
    return clamp((vec3((_e150 + ((1.2f * _e151) * _e154))) + ((_e157 - vec3(_e159)) * _e163)), vec3(0f), vec3(1f));
}

fn ease(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
    let _e79 = (*x);
    let _e80 = (*a);
    let _e82 = (*b);
    let _e83 = (*a);
    (*x) = clamp(((_e79 - _e80) / (_e82 - _e83)), 0f, 1f);
    let _e87 = (*x);
    let _e88 = (*x);
    let _e90 = (*x);
    let _e92 = (*x);
    let _e93 = (*x);
    return (((_e87 * _e88) * _e90) * ((_e92 * ((_e93 * 6f) - 15f)) + 10f));
}

fn fold(p: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e77 = (*p);
    let _e78 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e77 - (floor((_e77 / _e78)) * _e78)))));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var a_1: vec4<f32>;
    var param_6: vec2<f32>;
    var b_1: vec4<f32>;
    var param_7: vec2<f32>;
    var late: bool;
    var here: vec4<f32>;
    var bend: f32;
    var local_1: f32;
    var asp: vec2<f32>;
    var own_1: vec3<f32>;
    var sum_1: vec2<f32>;
    var ma: vec2<f32>;
    var param_8: vec3<f32>;
    var param_9: vec3<f32>;
    var param_10: vec3<f32>;
    var mb: vec2<f32>;
    var i_2: i32;
    var ca: vec4<f32>;
    var param_11: i32;
    var param_12: vec2<f32>;
    var cb: vec4<f32>;
    var param_13: i32;
    var param_14: vec2<f32>;
    var l: vec2<f32>;
    var param_15: vec3<f32>;
    var param_16: vec3<f32>;
    var acc: vec2<f32>;
    var param_17: vec3<f32>;
    var soft: f32;
    var i_3: i32;
    var n: f32;
    var q: vec2<f32>;
    var param_18: vec2<f32>;
    var c_3: vec4<f32>;
    var local_2: vec4<f32>;
    var param_19: vec2<f32>;
    var param_20: vec2<f32>;
    var param_21: vec3<f32>;
    var y: f32;
    var local_3: f32;
    var local_4: f32;
    var p_1: vec2<f32>;
    var aa: f32;
    var go: f32;
    var param_22: f32;
    var param_23: f32;
    var param_24: f32;
    var q_1: vec2<f32>;
    var th: f32;
    var showA: vec4<f32>;
    var showB: vec4<f32>;
    var turn: f32;
    var param_25: f32;
    var param_26: f32;
    var param_27: f32;
    var change: f32;
    var ground: vec2<f32>;
    var top: f32;
    var k_1: i32;
    var f: f32;
    var ph: f32;
    var away: f32;
    var dy: f32;
    var s: f32;
    var z_1: f32;
    var field: f32;
    var cover: f32;
    var rim: f32;
    var run: f32;
    var param_28: f32;
    var param_29: f32;
    var param_30: f32;
    var off: f32;
    var head: f32;
    var both: vec2<f32>;
    var mine: vec4<f32>;
    var keep: f32;
    var col: vec3<f32>;
    var k_2: i32;
    var one: vec4<f32>;
    var w: vec2<f32>;
    var local_5: vec2<f32>;
    var param_31: f32;
    var param_32: vec2<f32>;
    var param_33: bool;
    var param_34: vec3<f32>;
    var param_35: f32;
    var param_36: vec2<f32>;
    var param_37: bool;
    var param_38: vec3<f32>;
    var flatness: f32;

    let _e168 = (*uv_2);
    param_6 = _e168;
    let _e169 = getFromColor((&param_6));
    a_1 = _e169;
    let _e170 = (*uv_2);
    param_7 = _e170;
    let _e171 = getToColor((&param_7));
    b_1 = _e171;
    let _e173 = uniforms.progress;
    late = (_e173 > 0.5f);
    let _e175 = late;
    let _e176 = b_1;
    let _e177 = a_1;
    here = select(_e177, _e176, vec4(_e175));
    let _e180 = late;
    if _e180 {
        let _e182 = uniforms.progress;
        local_1 = (1f - smoothstep(0.64f, 0.97f, _e182));
    } else {
        let _e186 = uniforms.progress;
        local_1 = smoothstep(0.03f, 0.36f, _e186);
    }
    let _e188 = local_1;
    bend = _e188;
    let _e189 = bend;
    let _e190 = bend;
    bend = (_e190 * _e189);
    let _e193 = uniforms.ratio;
    asp = vec2<f32>(_e193, 1f);
    let _e195 = a_1;
    let _e198 = a_1[3u];
    let _e200 = b_1;
    let _e203 = b_1[3u];
    let _e207 = a_1[3u];
    let _e209 = b_1[3u];
    own_1 = (((_e195.xyz * _e198) + (_e200.xyz * _e203)) / vec3(max((_e207 + _e209), 0.0001f)));
    sum_1 = vec2<f32>(0.0001f, 0.0001f);
    let _e214 = own_1;
    param_8 = _e214;
    let _e215 = gl_luma((&param_8));
    let _e216 = own_1;
    param_9 = _e216;
    let _e217 = gl_luma((&param_9));
    let _e218 = own_1;
    param_10 = _e218;
    let _e219 = gl_luma((&param_10));
    ma = (vec2<f32>(_e215, (_e217 * _e219)) * 0.0001f);
    let _e223 = ma;
    mb = _e223;
    i_2 = 0i;
    loop {
        let _e224 = i_2;
        if (_e224 < 12i) {
            let _e226 = i_2;
            param_11 = _e226;
            let _e227 = spot((&param_11));
            param_12 = _e227;
            let _e228 = getFromColor((&param_12));
            ca = _e228;
            let _e229 = i_2;
            param_13 = _e229;
            let _e230 = spot((&param_13));
            param_14 = _e230;
            let _e231 = getToColor((&param_14));
            cb = _e231;
            let _e232 = ca;
            param_15 = _e232.xyz;
            let _e234 = gl_luma((&param_15));
            let _e235 = cb;
            param_16 = _e235.xyz;
            let _e237 = gl_luma((&param_16));
            l = vec2<f32>(_e234, _e237);
            let _e240 = ca[3u];
            let _e242 = cb[3u];
            let _e244 = sum_1;
            sum_1 = (_e244 + vec2<f32>(_e240, _e242));
            let _e247 = l[0u];
            let _e249 = l[0u];
            let _e251 = l[0u];
            let _e255 = ca[3u];
            let _e257 = ma;
            ma = (_e257 + (vec2<f32>(_e247, (_e249 * _e251)) * _e255));
            let _e260 = l[1u];
            let _e262 = l[1u];
            let _e264 = l[1u];
            let _e268 = cb[3u];
            let _e270 = mb;
            mb = (_e270 + (vec2<f32>(_e260, (_e262 * _e264)) * _e268));
            continue;
        } else {
            break;
        }
        continuing {
            let _e272 = i_2;
            i_2 = (_e272 + 1i);
        }
    }
    let _e275 = sum_1[0u];
    let _e276 = ma;
    ma = (_e276 / vec2(_e275));
    let _e280 = sum_1[1u];
    let _e281 = mb;
    mb = (_e281 / vec2(_e280));
    let _e285 = ma[1u];
    let _e287 = ma[0u];
    let _e289 = ma[0u];
    ma[1u] = (sqrt(max((_e285 - (_e287 * _e289)), 0f)) + 0.03f);
    let _e297 = mb[1u];
    let _e299 = mb[0u];
    let _e301 = mb[0u];
    mb[1u] = (sqrt(max((_e297 - (_e299 * _e301)), 0f)) + 0.03f);
    let _e308 = here;
    param_17 = _e308.xyz;
    let _e310 = gl_luma((&param_17));
    let _e313 = here[3u];
    acc = (vec2<f32>(_e310, 1f) * max(_e313, 0.0001f));
    let _e316 = bend;
    if (_e316 < 1f) {
        let _e319 = uniforms.progress;
        let _e322 = uniforms.progress;
        soft = (smoothstep(0f, 0.2f, _e319) * (1f - smoothstep(0.8f, 1f, _e322)));
        i_3 = 0i;
        loop {
            let _e326 = i_3;
            if (_e326 < 6i) {
                let _e328 = i_3;
                n = (f32(_e328) * 1.0472f);
                let _e331 = (*uv_2);
                let _e332 = i_3;
                let _e333 = f32(_e332);
                let _e340 = soft;
                let _e342 = n;
                let _e344 = n;
                let _e348 = asp;
                param_18 = (_e331 + ((vec2<f32>(cos(_e342), sin(_e344)) * ((0.02f + (0.015f * (_e333 - (floor((_e333 / 2f)) * 2f)))) * _e340)) / _e348));
                let _e351 = fold((&param_18));
                q = _e351;
                let _e352 = late;
                if _e352 {
                    let _e353 = q;
                    param_19 = _e353;
                    let _e354 = getToColor((&param_19));
                    local_2 = _e354;
                } else {
                    let _e355 = q;
                    param_20 = _e355;
                    let _e356 = getFromColor((&param_20));
                    local_2 = _e356;
                }
                let _e357 = local_2;
                c_3 = _e357;
                let _e358 = c_3;
                param_21 = _e358.xyz;
                let _e360 = gl_luma((&param_21));
                let _e363 = c_3[3u];
                let _e365 = acc;
                acc = (_e365 + (vec2<f32>(_e360, 1f) * _e363));
                continue;
            } else {
                break;
            }
            continuing {
                let _e367 = i_3;
                i_3 = (_e367 + 1i);
            }
        }
    }
    let _e370 = acc[0u];
    let _e372 = acc[1u];
    let _e374 = late;
    if _e374 {
        let _e376 = mb[0u];
        local_3 = _e376;
    } else {
        let _e378 = ma[0u];
        local_3 = _e378;
    }
    let _e379 = local_3;
    let _e381 = late;
    if _e381 {
        let _e383 = mb[1u];
        local_4 = _e383;
    } else {
        let _e385 = ma[1u];
        local_4 = _e385;
    }
    let _e386 = local_4;
    y = (((_e370 / _e372) - _e379) / _e386);
    let _e388 = (*uv_2);
    let _e391 = asp;
    p_1 = ((_e388 - vec2(0.5f)) * _e391);
    let _e393 = bend;
    aa = mix(0.012f, 0.0025f, _e393);
    let _e396 = uniforms.progress;
    param_22 = 0f;
    param_23 = 1f;
    let _e398 = uniforms.progress;
    param_24 = _e398;
    let _e399 = ease((&param_22), (&param_23), (&param_24));
    go = mix(_e396, _e399, 0.4f);
    let _e402 = p_1[0u];
    let _e405 = p_1[1u];
    let _e409 = p_1[1u];
    let _e412 = p_1[0u];
    q_1 = vec2<f32>(((_e402 * 0.985f) + (_e405 * 0.17f)), ((_e409 * 0.985f) - (_e412 * 0.17f)));
    let _e417 = q_1[0u];
    let _e419 = go;
    th = ((3f * _e417) - (8f * _e419));
    showA = vec4<f32>(0f, 0f, 0f, 0f);
    let _e422 = showA;
    showB = _e422;
    param_25 = 0.3f;
    param_26 = 0.7f;
    let _e424 = uniforms.progress;
    param_27 = _e424;
    let _e425 = ease((&param_25), (&param_26), (&param_27));
    turn = _e425;
    let _e426 = turn;
    let _e428 = uniforms.ratio;
    let _e432 = p_1;
    change = smoothstep(-0.002f, 0.002f, ((((_e426 * (_e428 + 1f)) * 0.5f) - (length(_e432) * 0.9f)) - 0.02f));
    let _e438 = change;
    let _e440 = change;
    ground = vec2<f32>((1f - _e438), _e440);
    top = -9f;
    k_1 = 0i;
    loop {
        let _e442 = k_1;
        if (_e442 < 4i) {
            let _e444 = k_1;
            f = f32(_e444);
            let _e446 = th;
            let _e447 = f;
            ph = (_e446 + (1.5708f * _e447));
            let _e451 = q_1[1u];
            let _e452 = ph;
            away = (_e451 - (0.3f * sin(_e452)));
            let _e456 = ph;
            dy = (0.9f * cos(_e456));
            let _e460 = uniforms.thick;
            let _e461 = away;
            let _e463 = dy;
            let _e464 = dy;
            s = max((_e460 - (abs(_e461) / sqrt((1f + (_e463 * _e464))))), -0.11f);
            let _e471 = f;
            let _e473 = ph;
            let _e477 = bend;
            z_1 = mix(-(_e471), sin(((2f * _e473) + 0.5f)), smoothstep(0.05f, 0.5f, _e477));
            let _e480 = z_1;
            let _e481 = top;
            if (_e480 > _e481) {
                let _e483 = f;
                let _e487 = y;
                let _e490 = s;
                let _e491 = bend;
                field = mix((0.22f * ((((_e483 - 2f) * 0.62f) + 0.31f) - _e487)), _e490, _e491);
                let _e493 = aa;
                let _e495 = aa;
                let _e496 = field;
                cover = smoothstep(-(_e493), _e495, _e496);
                let _e498 = aa;
                let _e500 = aa;
                let _e501 = field;
                let _e502 = bend;
                let _e506 = bend;
                rim = (smoothstep(-(_e498), _e500, (_e501 + (0.012f * _e502))) * _e506);
                let _e508 = f;
                let _e511 = f;
                param_28 = (0.3f + (0.05f * _e508));
                param_29 = (0.62f + (0.05f * _e511));
                let _e515 = uniforms.progress;
                param_30 = _e515;
                let _e516 = ease((&param_28), (&param_29), (&param_30));
                run = _e516;
                let _e518 = uniforms.thick;
                let _e520 = uniforms.thick;
                let _e522 = away;
                let _e523 = away;
                off = sqrt(max(((_e518 * _e520) - (_e522 * _e523)), 0f));
                let _e528 = run;
                let _e531 = uniforms.ratio;
                let _e536 = q_1[0u];
                let _e538 = off;
                head = smoothstep(-0.002f, 0.002f, (((mix(-1f, 1f, _e528) * ((0.5f * _e531) + 0.4f)) - _e536) + _e538));
                let _e541 = head;
                let _e543 = head;
                both = vec2<f32>((1f - _e541), _e543);
                let _e545 = f;
                mine = step(abs((vec4<f32>(0f, 1f, 2f, 3f) - vec4(_e545))), vec4<f32>(0.5f, 0.5f, 0.5f, 0.5f));
                let _e550 = rim;
                let _e552 = cover;
                keep = ((1f - _e550) * (1f - _e552));
                let _e555 = ground;
                let _e556 = keep;
                let _e558 = both;
                let _e559 = rim;
                let _e561 = cover;
                ground = ((_e555 * _e556) + ((_e558 * _e559) * (1f - _e561)));
                let _e565 = showA;
                let _e566 = keep;
                let _e568 = mine;
                let _e569 = cover;
                let _e571 = both[0u];
                showA = ((_e565 * _e566) + (_e568 * (_e569 * _e571)));
                let _e575 = showB;
                let _e576 = keep;
                let _e578 = mine;
                let _e579 = cover;
                let _e581 = both[1u];
                showB = ((_e575 * _e576) + (_e578 * (_e579 * _e581)));
                let _e585 = field;
                let _e586 = bend;
                if (_e585 > (-0.012f * smoothstep(0.8f, 1f, _e586))) {
                    let _e590 = z_1;
                    top = _e590;
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e591 = k_1;
            k_1 = (_e591 + 1i);
        }
    }
    col = vec3<f32>(0f, 0f, 0f);
    k_2 = 0i;
    loop {
        let _e593 = k_2;
        if (_e593 < 5i) {
            let _e595 = k_2;
            one = step(abs((vec4<f32>(0f, 1f, 2f, 3f) - vec4(f32(_e595)))), vec4<f32>(0.5f, 0.5f, 0.5f, 0.5f));
            let _e601 = k_2;
            if (_e601 == 4i) {
                let _e603 = ground;
                local_5 = _e603;
            } else {
                let _e604 = one;
                let _e605 = showA;
                let _e607 = one;
                let _e608 = showB;
                local_5 = vec2<f32>(dot(_e604, _e605), dot(_e607, _e608));
            }
            let _e611 = local_5;
            w = _e611;
            let _e613 = w[0u];
            if (_e613 > 0f) {
                let _e616 = w[0u];
                let _e617 = k_2;
                param_31 = f32(_e617);
                let _e619 = ma;
                param_32 = _e619;
                param_33 = false;
                let _e620 = own_1;
                param_34 = _e620;
                let _e621 = ink((&param_31), (&param_32), (&param_33), (&param_34));
                let _e623 = col;
                col = (_e623 + (_e621 * _e616));
            }
            let _e626 = w[1u];
            if (_e626 > 0f) {
                let _e629 = w[1u];
                let _e630 = k_2;
                param_35 = f32(_e630);
                let _e632 = mb;
                param_36 = _e632;
                param_37 = true;
                let _e633 = own_1;
                param_38 = _e633;
                let _e634 = ink((&param_35), (&param_36), (&param_37), (&param_38));
                let _e636 = col;
                col = (_e636 + (_e634 * _e629));
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e638 = k_2;
            k_2 = (_e638 + 1i);
        }
    }
    let _e641 = uniforms.progress;
    let _e644 = uniforms.progress;
    flatness = (smoothstep(0.02f, 0.2f, _e641) * (1f - smoothstep(0.8f, 0.98f, _e644)));
    let _e648 = here;
    let _e650 = col;
    let _e651 = flatness;
    let _e653 = mix(_e648.xyz, _e650, vec3(_e651));
    let _e655 = a_1[3u];
    let _e657 = b_1[3u];
    let _e659 = uniforms.progress;
    return vec4<f32>(_e653.x, _e653.y, _e653.z, mix(_e655, _e657, smoothstep(0.35f, 0.65f, _e659)));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.thick = params.thick;
    uniforms.vivid = params.vivid;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
