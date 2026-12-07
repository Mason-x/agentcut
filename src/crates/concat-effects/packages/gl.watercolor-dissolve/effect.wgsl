// Adapted from gl-transitions@3.7.0 (WatercolorDissolve)
struct Params {
    edges: f32,
    blooms: f32,
    granulation: f32,
    paper: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    edges: f32,
    blooms: f32,
    granulation: f32,
    paper: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn wcHash(p: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e121 = (*p);
    p3_ = fract((_e121.xyx * 0.1031f));
    let _e125 = p3_;
    let _e126 = p3_;
    let _e127 = p3_;
    p3_ = fract((_e125 + vec3(dot(_e126, (_e127.yzx + vec3(33.33f))))));
    let _e136 = p3_[0u];
    let _e138 = p3_[1u];
    let _e141 = p3_[2u];
    return fract((((_e136 + _e138) * _e141) * 37f));
}

fn wcLuma(c: ptr<function, vec3<f32>>) -> f32 {
    let _e120 = (*c);
    return dot(_e120, vec3<f32>(0.299f, 0.587f, 0.114f));
}

fn wcRim(d: ptr<function, f32>, w: ptr<function, f32>) -> f32 {
    var r: f32;

    let _e122 = (*w);
    let _e123 = (*d);
    r = (1f - smoothstep(0f, _e122, _e123));
    let _e126 = (*d);
    let _e128 = r;
    let _e130 = r;
    return ((smoothstep(-0.006f, 0.004f, _e126) * _e128) * _e130);
}

fn wcNoise(p_1: ptr<function, vec2<f32>>) -> f32 {
    var i: vec2<f32>;
    var f: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;

    let _e126 = (*p_1);
    i = floor(_e126);
    let _e128 = (*p_1);
    f = fract(_e128);
    let _e130 = f;
    let _e131 = f;
    let _e133 = f;
    f = ((_e130 * _e131) * (vec2(3f) - (_e133 * 2f)));
    let _e138 = i;
    param = _e138;
    let _e139 = wcHash((&param));
    let _e140 = i;
    param_1 = (_e140 + vec2<f32>(1f, 0f));
    let _e142 = wcHash((&param_1));
    let _e144 = f[0u];
    let _e146 = i;
    param_2 = (_e146 + vec2<f32>(0f, 1f));
    let _e148 = wcHash((&param_2));
    let _e149 = i;
    param_3 = (_e149 + vec2<f32>(1f, 1f));
    let _e151 = wcHash((&param_3));
    let _e153 = f[0u];
    let _e156 = f[1u];
    return mix(mix(_e139, _e142, _e144), mix(_e148, _e151, _e153), _e156);
}

fn wcFbm(p_2: ptr<function, vec2<f32>>) -> f32 {
    var v: f32;
    var a: f32;
    var i_1: i32;
    var param_4: vec2<f32>;
    var z: f32;

    v = 0f;
    a = 0.5f;
    i_1 = 0i;
    loop {
        let _e125 = i_1;
        if (_e125 < 4i) {
            let _e127 = a;
            let _e128 = (*p_2);
            param_4 = _e128;
            let _e129 = wcNoise((&param_4));
            let _e131 = v;
            v = (_e131 + (_e127 * _e129));
            let _e133 = (*p_2);
            (*p_2) = ((mat2x2<f32>(vec2<f32>(1.6f, 1.2f), vec2<f32>(-1.2f, 1.6f)) * _e133) + vec2(5.7f));
            let _e137 = a;
            a = (_e137 * 0.5f);
            continue;
        } else {
            break;
        }
        continuing {
            let _e139 = i_1;
            i_1 = (_e139 + 1i);
        }
    }
    let _e141 = v;
    z = (((_e141 / 0.9375f) - 0.5f) / 0.11f);
    let _e145 = z;
    let _e147 = z;
    let _e148 = z;
    return (0.5f + ((0.5f * _e145) / sqrt((1f + (_e147 * _e148)))));
}

fn wcFront(start: ptr<function, f32>, dur: ptr<function, f32>, margin: ptr<function, f32>) -> f32 {
    var s: f32;

    let _e124 = uniforms.progress;
    let _e125 = (*start);
    let _e127 = (*dur);
    s = clamp(((_e124 - _e125) / _e127), 0f, 1f);
    let _e130 = s;
    let _e131 = s;
    let _e132 = s;
    let _e134 = s;
    s = mix(_e130, ((_e131 * _e132) * (3f - (2f * _e134))), 0.5f);
    let _e139 = s;
    let _e140 = (*margin);
    let _e144 = (*margin);
    return ((_e139 * (1f + (2f * _e140))) - _e144);
}

fn wcFold(p_3: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e120 = (*p_3);
    let _e121 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e120 - (floor((_e120 / _e121)) * _e121)))));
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

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var param_5: vec2<f32>;
    var q: vec2<f32>;
    var px: vec2<f32>;
    var from_: vec4<f32>;
    var param_6: vec2<f32>;
    var gq: vec2<f32>;
    var grain: f32;
    var param_7: vec2<f32>;
    var param_8: vec2<f32>;
    var tooth: f32;
    var w_1: vec2<f32>;
    var param_9: vec2<f32>;
    var param_10: vec2<f32>;
    var run: vec4<f32>;
    var i_2: i32;
    var a_1: f32;
    var f_1: vec4<f32>;
    var param_11: vec2<f32>;
    var param_12: vec2<f32>;
    var fromRun: vec3<f32>;
    var local: vec3<f32>;
    var d0_: f32;
    var param_13: f32;
    var param_14: f32;
    var param_15: f32;
    var param_16: vec2<f32>;
    var lift: f32;
    var stain: vec3<f32>;
    var c_1: vec3<f32>;
    var param_17: f32;
    var param_18: f32;
    var param_19: vec3<f32>;
    var alpha: f32;
    var hand: vec2<f32>;
    var broad: vec4<f32>;
    var fine: vec4<f32>;
    var i_3: i32;
    var a_2: f32;
    var b: vec4<f32>;
    var param_20: vec2<f32>;
    var param_21: vec2<f32>;
    var f_2: vec4<f32>;
    var param_22: vec2<f32>;
    var param_23: vec2<f32>;
    var broadC: vec3<f32>;
    var fineC: vec3<f32>;
    var pool: f32;
    var param_24: vec2<f32>;
    var d1_: f32;
    var param_25: f32;
    var param_26: f32;
    var param_27: f32;
    var param_28: vec2<f32>;
    var cov1_: f32;
    var k1_: f32;
    var g1_: vec3<f32>;
    var bq: vec2<f32>;
    var bc: vec2<f32>;
    var frill: f32;
    var param_29: vec2<f32>;
    var param_30: vec2<f32>;
    var param_31: vec2<f32>;
    var inBloom: f32;
    var bloomRim: f32;
    var j: i32;
    var i_4: i32;
    var cell: vec2<f32>;
    var param_32: vec2<f32>;
    var ctr: vec2<f32>;
    var param_33: vec2<f32>;
    var param_34: vec2<f32>;
    var g: f32;
    var param_35: vec2<f32>;
    var r_1: f32;
    var param_36: vec2<f32>;
    var d_1: f32;
    var inside: f32;
    var param_37: f32;
    var param_38: f32;
    var t2_: f32;
    var param_39: vec2<f32>;
    var param_40: vec3<f32>;
    var d2_: f32;
    var param_41: f32;
    var param_42: f32;
    var param_43: f32;
    var cov2_: f32;
    var g2_: vec3<f32>;
    var param_44: f32;
    var param_45: f32;
    var wash: vec3<f32>;
    var settle: f32;
    var param_46: vec2<f32>;
    var param_47: vec3<f32>;
    var a1_: f32;
    var to: vec4<f32>;
    var param_48: vec2<f32>;
    var t3_: f32;
    var param_49: vec2<f32>;
    var param_50: vec3<f32>;
    var d3_: f32;
    var param_51: f32;
    var param_52: f32;
    var param_53: f32;
    var cov3_: f32;
    var last: vec3<f32>;
    var param_54: f32;
    var param_55: f32;

    let _e229 = uniforms.progress;
    if (_e229 >= 0.98f) {
        let _e231 = (*uv_2);
        param_5 = _e231;
        let _e232 = getToColor((&param_5));
        return _e232;
    }
    let _e234 = (*uv_2)[0u];
    let _e236 = uniforms.ratio;
    let _e239 = (*uv_2)[1u];
    q = vec2<f32>((_e234 * _e236), _e239);
    let _e242 = uniforms.ratio;
    px = vec2<f32>((1f / _e242), 1f);
    let _e245 = (*uv_2);
    param_6 = _e245;
    let _e246 = getFromColor((&param_6));
    from_ = _e246;
    let _e247 = q;
    gq = (mat2x2<f32>(vec2<f32>(0.8f, 0.6f), vec2<f32>(-0.6f, 0.8f)) * _e247);
    let _e249 = gq;
    param_7 = (_e249 * 120f);
    let _e251 = wcNoise((&param_7));
    let _e253 = gq;
    param_8 = ((_e253 * 50f) + vec2(3.1f));
    let _e257 = wcNoise((&param_8));
    grain = ((0.55f * _e251) + (0.45f * _e257));
    let _e260 = grain;
    tooth = (0.03f * (_e260 - 0.5f));
    let _e263 = q;
    param_9 = ((_e263 * 2.5f) + vec2(1.3f));
    let _e267 = wcNoise((&param_9));
    let _e268 = q;
    param_10 = ((_e268 * 2.5f) + vec2(8.1f));
    let _e272 = wcNoise((&param_10));
    w_1 = (vec2<f32>(_e267, _e272) - vec2(0.5f));
    let _e276 = from_;
    let _e279 = from_[3u];
    let _e280 = (_e276.xyz * _e279);
    let _e282 = from_[3u];
    run = vec4<f32>(_e280.x, _e280.y, _e280.z, _e282);
    i_2 = 0i;
    loop {
        let _e287 = i_2;
        if (_e287 < 4i) {
            let _e289 = i_2;
            a_1 = ((f32(_e289) * 1.570796f) + 0.8f);
            let _e293 = (*uv_2);
            let _e294 = a_1;
            let _e296 = a_1;
            let _e300 = px;
            param_11 = (_e293 + ((vec2<f32>(cos(_e294), sin(_e296)) * 0.007f) * _e300));
            let _e303 = wcFold((&param_11));
            param_12 = _e303;
            let _e304 = getFromColor((&param_12));
            f_1 = _e304;
            let _e305 = f_1;
            let _e308 = f_1[3u];
            let _e309 = (_e305.xyz * _e308);
            let _e311 = f_1[3u];
            let _e316 = run;
            run = (_e316 + vec4<f32>(_e309.x, _e309.y, _e309.z, _e311));
            continue;
        } else {
            break;
        }
        continuing {
            let _e318 = i_2;
            i_2 = (_e318 + 1i);
        }
    }
    let _e321 = run[3u];
    if (_e321 > 0f) {
        let _e323 = run;
        let _e326 = run[3u];
        local = (_e323.xyz / vec3(_e326));
    } else {
        let _e329 = from_;
        local = _e329.xyz;
    }
    let _e331 = local;
    fromRun = _e331;
    param_13 = 0f;
    param_14 = 0.4f;
    param_15 = 0.1f;
    let _e332 = wcFront((&param_13), (&param_14), (&param_15));
    let _e333 = q;
    let _e335 = w_1;
    param_16 = (((_e333 * 2.8f) + (_e335 * 0.9f)) + vec2(11f));
    let _e340 = wcFbm((&param_16));
    d0_ = (_e332 - _e340);
    let _e342 = d0_;
    lift = smoothstep(-0.03f, 0.06f, _e342);
    let _e345 = uniforms.paper;
    let _e348 = uniforms.paper;
    let _e350 = fromRun;
    stain = mix(_e345.xyz, (_e348.xyz * _e350), vec3(0.12f));
    let _e354 = from_;
    let _e356 = fromRun;
    let _e357 = stain;
    let _e358 = d0_;
    let _e362 = lift;
    c_1 = mix(_e354.xyz, mix(_e356, _e357, vec3(smoothstep(0f, 0.1f, _e358))), vec3(_e362));
    let _e365 = d0_;
    param_17 = _e365;
    param_18 = 0.05f;
    let _e366 = wcRim((&param_17), (&param_18));
    let _e368 = fromRun;
    param_19 = _e368;
    let _e369 = wcLuma((&param_19));
    let _e372 = lift;
    let _e375 = c_1;
    c_1 = (_e375 * (1f - (((0.18f * _e366) * (1f - _e369)) * _e372)));
    let _e377 = lift;
    let _e379 = d0_;
    let _e384 = uniforms.progress;
    let _e389 = grain;
    let _e392 = lift;
    let _e396 = c_1;
    c_1 = (_e396 * ((1f - (((0.06f * _e377) * (1f - smoothstep(0.05f, 0.4f, _e379))) * (1f - smoothstep(0.35f, 0.6f, _e384)))) * (1f - ((0.05f * (_e389 - 0.5f)) * _e392))));
    let _e399 = from_[3u];
    let _e402 = uniforms.paper[3u];
    let _e403 = lift;
    alpha = mix(_e399, _e402, _e403);
    let _e406 = uniforms.progress;
    if (_e406 <= 0.07f) {
        let _e408 = c_1;
        let _e409 = alpha;
        return vec4<f32>(_e408.x, _e408.y, _e408.z, _e409);
    }
    let _e414 = (*uv_2);
    let _e415 = w_1;
    let _e417 = px;
    hand = (_e414 + ((_e415 * 0.012f) * _e417));
    broad = vec4<f32>(0f, 0f, 0f, 0f);
    fine = vec4<f32>(0f, 0f, 0f, 0f);
    i_3 = 0i;
    loop {
        let _e420 = i_3;
        if (_e420 < 8i) {
            let _e422 = i_3;
            a_2 = ((f32(_e422) * 0.785398f) + 0.3f);
            let _e426 = hand;
            let _e427 = a_2;
            let _e429 = a_2;
            let _e433 = px;
            param_20 = (_e426 + ((vec2<f32>(cos(_e427), sin(_e429)) * 0.035f) * _e433));
            let _e436 = wcFold((&param_20));
            param_21 = _e436;
            let _e437 = getToColor((&param_21));
            b = _e437;
            let _e438 = hand;
            let _e439 = a_2;
            let _e442 = a_2;
            let _e446 = px;
            param_22 = (_e438 + ((vec2<f32>(-(sin(_e439)), cos(_e442)) * 0.012f) * _e446));
            let _e449 = wcFold((&param_22));
            param_23 = _e449;
            let _e450 = getToColor((&param_23));
            f_2 = _e450;
            let _e451 = b;
            let _e454 = b[3u];
            let _e455 = (_e451.xyz * _e454);
            let _e457 = b[3u];
            let _e462 = broad;
            broad = (_e462 + vec4<f32>(_e455.x, _e455.y, _e455.z, _e457));
            let _e464 = f_2;
            let _e467 = f_2[3u];
            let _e468 = (_e464.xyz * _e467);
            let _e470 = f_2[3u];
            let _e475 = fine;
            fine = (_e475 + vec4<f32>(_e468.x, _e468.y, _e468.z, _e470));
            continue;
        } else {
            break;
        }
        continuing {
            let _e477 = i_3;
            i_3 = (_e477 + 1i);
        }
    }
    let _e479 = broad;
    let _e482 = broad[3u];
    broadC = (_e479.xyz / vec3(max(_e482, 0.001f)));
    let _e486 = fine;
    let _e489 = fine[3u];
    fineC = (_e486.xyz / vec3(max(_e489, 0.001f)));
    let _e494 = broad[3u];
    broad[3u] = (_e494 / 8f);
    let _e498 = fine[3u];
    fine[3u] = (_e498 / 8f);
    let _e501 = q;
    let _e503 = w_1;
    param_24 = (((_e501 * 4f) + (_e503 * 2f)) + vec2(31f));
    let _e508 = wcNoise((&param_24));
    pool = _e508;
    param_25 = 0.07f;
    param_26 = 0.43f;
    param_27 = 0.12f;
    let _e509 = wcFront((&param_25), (&param_26), (&param_27));
    let _e510 = q;
    let _e512 = w_1;
    param_28 = (((_e510 * 3f) + (_e512 * 1.2f)) + vec2(2f));
    let _e517 = wcFbm((&param_28));
    d1_ = (_e509 - _e517);
    let _e519 = d1_;
    let _e521 = lift;
    cov1_ = (smoothstep(-0.05f, 0.03f, _e519) * _e521);
    let _e524 = broad[3u];
    k1_ = (0.55f * _e524);
    let _e526 = broadC;
    let _e527 = pool;
    let _e531 = broad[3u];
    g1_ = mix(vec3<f32>(1f, 1f, 1f), _e526, vec3(((0.4f + (0.3f * _e527)) * _e531)));
    let _e535 = q;
    bq = (_e535 / vec2(0.3f));
    let _e538 = bq;
    bc = floor(_e538);
    let _e540 = q;
    param_29 = (_e540 * 14f);
    let _e542 = wcNoise((&param_29));
    let _e544 = q;
    param_30 = ((_e544 * 33f) + vec2(4f));
    let _e548 = wcNoise((&param_30));
    let _e551 = q;
    param_31 = ((_e551 * 80f) + vec2(9f));
    let _e555 = wcNoise((&param_31));
    frill = (((0.5f * _e542) + (0.3f * _e548)) + (0.2f * _e555));
    inBloom = 0f;
    bloomRim = 0f;
    j = -1i;
    loop {
        let _e558 = j;
        if (_e558 <= 1i) {
            i_4 = -1i;
            loop {
                let _e560 = i_4;
                if (_e560 <= 1i) {
                    let _e562 = bc;
                    let _e563 = i_4;
                    let _e565 = j;
                    cell = (_e562 + vec2<f32>(f32(_e563), f32(_e565)));
                    let _e569 = cell;
                    param_32 = (_e569 + vec2<f32>(17f, 53f));
                    let _e571 = wcHash((&param_32));
                    let _e573 = uniforms.blooms;
                    if (_e571 < _e573) {
                        let _e575 = cell;
                        let _e578 = cell;
                        param_33 = (_e578 + vec2<f32>(3f, 71f));
                        let _e580 = wcHash((&param_33));
                        let _e581 = cell;
                        param_34 = (_e581 + vec2<f32>(89f, 9f));
                        let _e583 = wcHash((&param_34));
                        ctr = ((_e575 + vec2(0.3f)) + (vec2<f32>(_e580, _e583) * 0.4f));
                        let _e587 = d1_;
                        let _e589 = cell;
                        param_35 = (_e589 + vec2<f32>(5f, 37f));
                        let _e591 = wcHash((&param_35));
                        g = clamp((((_e587 - 0.08f) - (0.2f * _e591)) / 0.3f), 0f, 1f);
                        let _e596 = g;
                        let _e598 = g;
                        let _e601 = g;
                        g = (1f - (((1f - _e596) * (1f - _e598)) * (1f - _e601)));
                        let _e605 = g;
                        let _e606 = cell;
                        param_36 = (_e606 + vec2<f32>(61f, 7f));
                        let _e608 = wcHash((&param_36));
                        let _e612 = frill;
                        r_1 = ((_e605 * (0.18f + (0.14f * _e608))) * (0.45f + (1.1f * _e612)));
                        let _e616 = r_1;
                        let _e617 = bq;
                        let _e618 = ctr;
                        d_1 = (_e616 - length((_e617 - _e618)));
                        let _e622 = d_1;
                        inside = smoothstep(-0.015f, 0.015f, _e622);
                        let _e624 = inBloom;
                        let _e625 = inside;
                        let _e626 = r_1;
                        inBloom = max(_e624, (_e625 * smoothstep(0f, 0.25f, _e626)));
                        let _e630 = bloomRim;
                        let _e631 = inside;
                        let _e632 = d_1;
                        let _e636 = r_1;
                        bloomRim = max(_e630, ((_e631 * (1f - smoothstep(0f, 0.05f, _e632))) * smoothstep(0f, 0.1f, _e636)));
                    }
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e640 = i_4;
                    i_4 = (_e640 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e642 = j;
            j = (_e642 + 1i);
        }
    }
    let _e644 = g1_;
    let _e645 = g1_;
    let _e648 = inBloom;
    g1_ = mix(_e644, mix(vec3<f32>(1f, 1f, 1f), _e645, vec3(0.55f)), vec3(_e648));
    let _e651 = g1_;
    let _e652 = g1_;
    let _e655 = bloomRim;
    let _e658 = g1_;
    g1_ = (_e658 * mix(vec3<f32>(1f, 1f, 1f), ((_e651 * _e652) * 0.9f), vec3(_e655)));
    let _e660 = g1_;
    let _e662 = uniforms.edges;
    let _e664 = d1_;
    param_37 = _e664;
    param_38 = 0.06f;
    let _e665 = wcRim((&param_37), (&param_38));
    let _e669 = g1_;
    g1_ = (_e669 * mix(vec3<f32>(1f, 1f, 1f), _e660, vec3(((_e662 * 0.8f) * _e665))));
    let _e671 = q;
    let _e673 = w_1;
    param_39 = (((_e671 * 3.2f) - (_e673 * 1f)) + vec2(7f));
    let _e678 = wcFbm((&param_39));
    let _e679 = fineC;
    param_40 = _e679;
    let _e680 = wcLuma((&param_40));
    let _e682 = fine[3u];
    let _e685 = tooth;
    t2_ = clamp((mix(_e678, mix(1f, _e680, _e682), 0.55f) + _e685), 0f, 1f);
    param_41 = 0.25f;
    param_42 = 0.42f;
    param_43 = 0.1f;
    let _e688 = wcFront((&param_41), (&param_42), (&param_43));
    let _e689 = t2_;
    d2_ = (_e688 - _e689);
    let _e691 = d2_;
    let _e693 = cov1_;
    cov2_ = (smoothstep(-0.006f, 0.004f, _e691) * _e693);
    let _e695 = fineC;
    let _e696 = pool;
    let _e701 = fine[3u];
    let _e705 = broadC;
    let _e707 = broad[3u];
    g2_ = clamp((mix(vec3<f32>(1f, 1f, 1f), _e695, vec3(((0.75f + (0.2f * (1f - _e696))) * _e701))) / mix(vec3<f32>(1f, 1f, 1f), _e705, vec3((0.55f * _e707)))), vec3(0f), vec3(1f));
    let _e715 = g2_;
    let _e716 = g2_;
    let _e720 = uniforms.edges;
    let _e721 = d2_;
    param_44 = _e721;
    param_45 = 0.07f;
    let _e722 = wcRim((&param_44), (&param_45));
    let _e726 = g2_;
    g2_ = (_e726 * mix(vec3<f32>(1f, 1f, 1f), ((_e715 * _e716) * 0.92f), vec3((_e720 * _e722))));
    let _e728 = g1_;
    let _e729 = cov1_;
    let _e732 = g2_;
    let _e733 = cov2_;
    wash = (mix(vec3<f32>(1f, 1f, 1f), _e728, vec3(_e729)) * mix(vec3<f32>(1f, 1f, 1f), _e732, vec3(_e733)));
    let _e737 = grain;
    let _e740 = q;
    param_46 = ((_e740 * 18f) + vec2(9f));
    let _e744 = wcNoise((&param_46));
    settle = clamp((((_e737 - 0.5f) * 2f) + (0.5f * (_e744 - 0.5f))), -0.4f, 1f);
    let _e749 = wash;
    let _e751 = uniforms.granulation;
    let _e753 = settle;
    let _e755 = wash;
    param_47 = _e755;
    let _e756 = wcLuma((&param_47));
    wash = min((_e749 * (1f - (((_e751 * 0.45f) * _e753) * (1f - _e756)))), vec3(1f));
    let _e763 = alpha;
    let _e764 = alpha;
    let _e766 = cov1_;
    let _e767 = k1_;
    let _e769 = cov2_;
    let _e772 = fine[3u];
    a1_ = (_e763 + ((1f - _e764) * clamp(((_e766 * _e767) + ((_e769 * 0.35f) * _e772)), 0f, 1f)));
    let _e778 = c_1;
    let _e779 = wash;
    let _e781 = wash;
    let _e782 = a1_;
    let _e783 = alpha;
    let _e785 = a1_;
    c_1 = mix((_e778 * _e779), _e781, vec3(((_e782 - _e783) / max(_e785, 0.001f))));
    let _e790 = a1_;
    alpha = _e790;
    let _e791 = (*uv_2);
    param_48 = _e791;
    let _e792 = getToColor((&param_48));
    to = _e792;
    let _e793 = q;
    let _e795 = w_1;
    param_49 = (((_e793 * 3.6f) + (_e795 * 0.8f)) + vec2(19f));
    let _e800 = wcFbm((&param_49));
    let _e801 = fineC;
    param_50 = _e801;
    let _e802 = wcLuma((&param_50));
    let _e804 = fine[3u];
    let _e807 = tooth;
    t3_ = clamp((mix(_e800, mix(1f, _e802, _e804), 0.45f) + _e807), 0f, 1f);
    param_51 = 0.45f;
    param_52 = 0.53f;
    param_53 = 0.1f;
    let _e810 = wcFront((&param_51), (&param_52), (&param_53));
    let _e811 = t3_;
    d3_ = (_e810 - _e811);
    let _e813 = d3_;
    cov3_ = smoothstep(-0.006f, 0.004f, _e813);
    let _e815 = to;
    let _e817 = to;
    let _e821 = uniforms.edges;
    let _e823 = d3_;
    param_54 = _e823;
    param_55 = 0.05f;
    let _e824 = wcRim((&param_54), (&param_55));
    last = (_e815.xyz * mix(vec3<f32>(1f, 1f, 1f), (_e817.xyz * 0.9f), vec3(((_e821 * 0.7f) * _e824))));
    let _e829 = c_1;
    let _e830 = last;
    let _e831 = cov3_;
    let _e833 = mix(_e829, _e830, vec3(_e831));
    let _e834 = alpha;
    let _e836 = to[3u];
    let _e837 = cov3_;
    return vec4<f32>(_e833.x, _e833.y, _e833.z, mix(_e834, _e836, _e837));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.edges = params.edges;
    uniforms.blooms = params.blooms;
    uniforms.granulation = params.granulation;
    uniforms.paper = params.paper;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
