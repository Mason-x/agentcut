// Adapted from gl-transitions@3.7.0 (Linkup)
struct Params {
    pitch: f32,
    vivid: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    pitch: f32,
    vivid: f32,
}

var<private> uniforms: GlUniforms;


fn gl_luma(c: ptr<function, vec3<f32>>) -> f32 {
    let _e89 = (*c);
    return dot(_e89, vec3<f32>(0.299f, 0.587f, 0.114f));
}

fn paint(sum: ptr<function, vec4<f32>>, level: ptr<function, f32>) -> vec3<f32> {
    var c_1: vec3<f32>;
    var l: f32;
    var param: vec3<f32>;

    let _e93 = (*sum);
    let _e96 = (*sum)[3u];
    c_1 = (_e93.xyz / vec3(_e96));
    let _e99 = c_1;
    param = _e99;
    let _e100 = gl_luma((&param));
    l = _e100;
    let _e101 = l;
    let _e102 = c_1;
    let _e103 = l;
    let _e107 = uniforms.vivid;
    let _e111 = (*level);
    return clamp(((vec3(_e101) + ((_e102 - vec3(_e103)) * _e107)) + vec3((0.06f * (_e111 - 1.5f)))), vec3(0f), vec3(1f));
}

fn rank(best: ptr<function, vec4<f32>>, k: ptr<function, f32>, score: ptr<function, f32>) -> vec4<f32> {
    var local: vec4<f32>;
    var local_1: vec4<f32>;

    let _e93 = (*score);
    let _e95 = (*best)[2u];
    if (_e93 > _e95) {
        let _e97 = (*k);
        let _e99 = (*best)[0u];
        let _e100 = (*score);
        let _e102 = (*best)[2u];
        local = vec4<f32>(_e97, _e99, _e100, _e102);
    } else {
        let _e104 = (*score);
        let _e106 = (*best)[3u];
        if (_e104 > _e106) {
            let _e109 = (*best)[0u];
            let _e110 = (*k);
            let _e112 = (*best)[2u];
            let _e113 = (*score);
            local_1 = vec4<f32>(_e109, _e110, _e112, _e113);
        } else {
            let _e115 = (*best);
            local_1 = _e115;
        }
        let _e116 = local_1;
        local = _e116;
    }
    let _e117 = local;
    return _e117;
}

fn toneOf(k_1: ptr<function, f32>, z: ptr<function, f32>, late: ptr<function, bool>) -> f32 {
    var local_2: f32;

    let _e92 = (*k_1);
    let _e94 = (*late);
    if ((_e92 > 3.5f) == _e94) {
        let _e96 = (*z);
        let _e97 = (*k_1);
        local_2 = (0.5f - abs((_e96 - (_e97 - (floor((_e97 / 4f)) * 4f)))));
    } else {
        local_2 = -9f;
    }
    let _e105 = local_2;
    return _e105;
}

fn linked(same: ptr<function, vec3<f32>>, d: ptr<function, vec3<f32>>) -> f32 {
    let _e90 = (*d);
    let _e91 = (*same);
    (*d) = mix(vec3<f32>(-9f, -9f, -9f), _e90, _e91);
    let _e94 = (*d)[0u];
    let _e96 = (*d)[1u];
    let _e98 = (*d)[2u];
    return max(_e94, max(_e96, _e98));
}

fn bent(a: ptr<function, vec4<f32>>, b: ptr<function, vec4<f32>>) -> vec4<f32> {
    var h: vec4<f32>;

    let _e91 = (*a);
    let _e92 = (*b);
    h = max((vec4(0.3f) - abs((_e91 - _e92))), vec4(0f));
    let _e99 = (*a);
    let _e100 = (*b);
    let _e102 = h;
    let _e103 = h;
    return (max(_e99, _e100) + ((_e102 * _e103) / vec4(1.2f)));
}

fn halfPill(p: ptr<function, vec2<f32>>, d_1: ptr<function, vec2<f32>>, len: ptr<function, f32>) -> f32 {
    let _e91 = (*p);
    let _e92 = (*d_1);
    let _e93 = (*p);
    let _e94 = (*d_1);
    let _e96 = (*d_1);
    let _e97 = (*d_1);
    let _e100 = (*len);
    return length((_e91 - (_e92 * clamp((dot(_e93, _e94) / dot(_e96, _e97)), 0f, (0.5f * _e100)))));
}

fn link(p_1: ptr<function, vec2<f32>>, d_2: ptr<function, vec2<f32>>, len_1: ptr<function, f32>, r: ptr<function, f32>) -> f32 {
    var m: f32;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: f32;
    var param_4: vec2<f32>;
    var param_5: vec2<f32>;
    var param_6: f32;
    var local_3: f32;

    let _e100 = (*p_1);
    param_1 = _e100;
    let _e101 = (*d_2);
    param_2 = _e101;
    let _e102 = (*len_1);
    param_3 = _e102;
    let _e103 = halfPill((&param_1), (&param_2), (&param_3));
    let _e104 = (*p_1);
    let _e105 = (*d_2);
    let _e107 = (*d_2);
    param_4 = (_e104 - _e105);
    param_5 = -(_e107);
    let _e109 = (*len_1);
    param_6 = _e109;
    let _e110 = halfPill((&param_4), (&param_5), (&param_6));
    m = min(_e103, _e110);
    let _e112 = (*len_1);
    if (_e112 > 0f) {
        let _e114 = (*r);
        let _e115 = m;
        local_3 = (_e114 - _e115);
    } else {
        local_3 = -9f;
    }
    let _e117 = local_3;
    return _e117;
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

fn pixel(p_2: ptr<function, vec2<f32>>, late_1: ptr<function, bool>) -> vec4<f32> {
    var local_4: vec4<f32>;
    var param_7: vec2<f32>;
    var param_8: vec2<f32>;

    let _e93 = (*late_1);
    if _e93 {
        let _e94 = (*p_2);
        param_7 = _e94;
        let _e95 = getToColor((&param_7));
        local_4 = _e95;
    } else {
        let _e96 = (*p_2);
        param_8 = _e96;
        let _e97 = getFromColor((&param_8));
        local_4 = _e97;
    }
    let _e98 = local_4;
    return _e98;
}

fn fold(p_3: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e89 = (*p_3);
    let _e90 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e89 - (floor((_e89 / _e90)) * _e90)))));
}

fn gl_hash(p_4: ptr<function, vec2<f32>>) -> f32 {
    var q: vec3<f32>;

    let _e90 = (*p_4);
    q = fract((_e90.xyx * 0.1031f));
    let _e94 = q;
    let _e95 = q;
    let _e100 = q;
    q = (_e100 + vec3(dot(_e94, (_e95.yzx + vec3(33.33f)))));
    let _e104 = q[0u];
    let _e106 = q[1u];
    let _e109 = q[2u];
    return fract(((_e104 + _e106) * _e109));
}

fn during(a_1: ptr<function, f32>, b_1: ptr<function, f32>) -> f32 {
    let _e90 = (*a_1);
    let _e91 = (*b_1);
    let _e93 = uniforms.progress;
    return smoothstep(_e90, _e91, _e93);
}

fn spot(i: ptr<function, i32>) -> vec2<f32> {
    let _e89 = (*i);
    return fract(((vec2<f32>(0.754878f, 0.56984f) * f32(_e89)) + vec2(0.4f)));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var a_2: vec4<f32>;
    var param_9: vec2<f32>;
    var b_2: vec4<f32>;
    var param_10: vec2<f32>;
    var late_2: bool;
    var frame: vec2<f32>;
    var own: vec3<f32>;
    var sum_1: vec2<f32>;
    var ma: vec2<f32>;
    var param_11: vec3<f32>;
    var param_12: vec3<f32>;
    var param_13: vec3<f32>;
    var mb: vec2<f32>;
    var ga: vec3<f32>;
    var gb: vec3<f32>;
    var i_1: i32;
    var ca: vec4<f32>;
    var local_5: vec4<f32>;
    var param_14: i32;
    var param_15: vec2<f32>;
    var cb: vec4<f32>;
    var local_6: vec4<f32>;
    var param_16: i32;
    var param_17: vec2<f32>;
    var l_1: vec2<f32>;
    var param_18: vec3<f32>;
    var param_19: vec3<f32>;
    var ground: vec3<f32>;
    var param_20: f32;
    var param_21: f32;
    var param_22: f32;
    var param_23: f32;
    var g: vec2<f32>;
    var cell: vec2<f32>;
    var f: vec2<f32>;
    var i_2: i32;
    var n: vec2<f32>;
    var id: vec2<f32>;
    var t: f32;
    var param_24: vec2<f32>;
    var turned: bool;
    var q_1: vec2<f32>;
    var param_25: vec2<f32>;
    var l_2: f32;
    var param_26: vec2<f32>;
    var param_27: bool;
    var param_28: vec3<f32>;
    var y: f32;
    var local_7: f32;
    var k_2: f32;
    var s: f32;
    var ink: vec4<f32>;
    var size: vec4<f32>;
    var same_1: vec4<f32>;
    var diag: vec2<f32>;
    var grow: f32;
    var param_29: f32;
    var param_30: f32;
    var param_31: f32;
    var param_32: f32;
    var radius: f32;
    var w: vec4<f32>;
    var len_2: vec4<f32>;
    var param_33: f32;
    var param_34: f32;
    var param_35: f32;
    var param_36: f32;
    var wd: vec2<f32>;
    var lend: vec2<f32>;
    var param_37: f32;
    var param_38: f32;
    var X: vec2<f32>;
    var Y: vec2<f32>;
    var dots: vec4<f32>;
    var l_3: vec4<f32>;
    var param_39: vec2<f32>;
    var param_40: vec2<f32>;
    var param_41: f32;
    var param_42: f32;
    var param_43: vec2<f32>;
    var param_44: vec2<f32>;
    var param_45: f32;
    var param_46: f32;
    var param_47: vec2<f32>;
    var param_48: vec2<f32>;
    var param_49: f32;
    var param_50: f32;
    var param_51: vec2<f32>;
    var param_52: vec2<f32>;
    var param_53: f32;
    var param_54: f32;
    var ld: vec2<f32>;
    var param_55: vec2<f32>;
    var param_56: vec2<f32>;
    var param_57: f32;
    var param_58: f32;
    var param_59: vec2<f32>;
    var param_60: vec2<f32>;
    var param_61: f32;
    var param_62: f32;
    var sd: vec4<f32>;
    var param_63: vec4<f32>;
    var param_64: vec4<f32>;
    var param_65: vec3<f32>;
    var param_66: vec3<f32>;
    var param_67: vec3<f32>;
    var param_68: vec3<f32>;
    var param_69: vec3<f32>;
    var param_70: vec3<f32>;
    var param_71: vec3<f32>;
    var param_72: vec3<f32>;
    var bend: f32;
    var local_8: f32;
    var param_73: f32;
    var param_74: f32;
    var param_75: f32;
    var param_76: f32;
    var here: vec4<f32>;
    var acc: vec2<f32>;
    var param_77: vec3<f32>;
    var soft: f32;
    var local_9: f32;
    var param_78: f32;
    var param_79: f32;
    var param_80: f32;
    var param_81: f32;
    var i_3: i32;
    var n_1: f32;
    var c_2: vec4<f32>;
    var param_82: vec2<f32>;
    var param_83: vec2<f32>;
    var param_84: bool;
    var param_85: vec3<f32>;
    var z_1: f32;
    var local_10: f32;
    var local_11: f32;
    var dup: vec4<f32>;
    var tone: vec4<f32>;
    var param_86: f32;
    var param_87: f32;
    var param_88: bool;
    var param_89: f32;
    var param_90: f32;
    var param_91: bool;
    var param_92: f32;
    var param_93: f32;
    var param_94: bool;
    var param_95: f32;
    var param_96: f32;
    var param_97: bool;
    var score_1: vec4<f32>;
    var best_1: vec4<f32>;
    var param_98: vec4<f32>;
    var param_99: f32;
    var param_100: f32;
    var param_101: vec4<f32>;
    var param_102: f32;
    var param_103: f32;
    var param_104: vec4<f32>;
    var param_105: f32;
    var param_106: f32;
    var param_107: vec4<f32>;
    var param_108: f32;
    var param_109: f32;
    var k_3: f32;
    var i_4: i32;
    var known: f32;
    var param_110: f32;
    var param_111: f32;
    var param_112: bool;
    var param_113: vec4<f32>;
    var param_114: f32;
    var param_115: f32;
    var level_1: vec2<f32>;
    var second: vec2<f32>;
    var local_12: f32;
    var local_13: f32;
    var s0_: vec4<f32>;
    var s1_: vec4<f32>;
    var i_5: i32;
    var c_3: vec4<f32>;
    var param_116: i32;
    var param_117: vec2<f32>;
    var d_3: vec2<f32>;
    var param_118: vec3<f32>;
    var w_1: vec2<f32>;
    var c_4: vec4<f32>;
    var param_119: i32;
    var param_120: vec2<f32>;
    var d_4: vec2<f32>;
    var param_121: vec3<f32>;
    var w_2: vec2<f32>;
    var c0_: vec3<f32>;
    var local_14: vec3<f32>;
    var param_122: vec4<f32>;
    var param_123: f32;
    var c1_: vec3<f32>;
    var local_15: vec3<f32>;
    var param_124: vec4<f32>;
    var param_125: f32;
    var aa: f32;
    var col: vec3<f32>;
    var light: f32;
    var param_126: vec3<f32>;
    var on: f32;
    var param_127: f32;
    var param_128: f32;
    var phi_1084_: bool;
    var phi_1382_: bool;

    let _e296 = (*uv_2);
    param_9 = _e296;
    let _e297 = getFromColor((&param_9));
    a_2 = _e297;
    let _e298 = (*uv_2);
    param_10 = _e298;
    let _e299 = getToColor((&param_10));
    b_2 = _e299;
    let _e301 = uniforms.progress;
    late_2 = (_e301 > 0.5f);
    let _e304 = uniforms.ratio;
    let _e307 = uniforms.ratio;
    frame = (vec2<f32>(_e304, 1f) / vec2(min(_e307, 1f)));
    let _e311 = a_2;
    let _e314 = a_2[3u];
    let _e316 = b_2;
    let _e319 = b_2[3u];
    let _e323 = a_2[3u];
    let _e325 = b_2[3u];
    own = (((_e311.xyz * _e314) + (_e316.xyz * _e319)) / vec3(max((_e323 + _e325), 0.0001f)));
    sum_1 = vec2<f32>(0.0001f, 0.0001f);
    let _e330 = own;
    param_11 = _e330;
    let _e331 = gl_luma((&param_11));
    let _e332 = own;
    param_12 = _e332;
    let _e333 = gl_luma((&param_12));
    let _e334 = own;
    param_13 = _e334;
    let _e335 = gl_luma((&param_13));
    ma = (vec2<f32>(_e331, (_e333 * _e335)) * 0.0001f);
    let _e339 = ma;
    mb = _e339;
    let _e340 = own;
    ga = (_e340 * 0.0001f);
    let _e342 = ga;
    gb = _e342;
    i_1 = 0i;
    loop {
        let _e343 = i_1;
        if (_e343 < 8i) {
            let _e346 = uniforms.progress;
            if (_e346 < 0.78f) {
                let _e348 = i_1;
                param_14 = _e348;
                let _e349 = spot((&param_14));
                param_15 = _e349;
                let _e350 = getFromColor((&param_15));
                local_5 = _e350;
            } else {
                local_5 = vec4<f32>(0f, 0f, 0f, 0f);
            }
            let _e351 = local_5;
            ca = _e351;
            let _e353 = uniforms.progress;
            if (_e353 > 0.22f) {
                let _e355 = i_1;
                param_16 = _e355;
                let _e356 = spot((&param_16));
                param_17 = _e356;
                let _e357 = getToColor((&param_17));
                local_6 = _e357;
            } else {
                local_6 = vec4<f32>(0f, 0f, 0f, 0f);
            }
            let _e358 = local_6;
            cb = _e358;
            let _e359 = ca;
            param_18 = _e359.xyz;
            let _e361 = gl_luma((&param_18));
            let _e362 = cb;
            param_19 = _e362.xyz;
            let _e364 = gl_luma((&param_19));
            l_1 = vec2<f32>(_e361, _e364);
            let _e367 = ca[3u];
            let _e369 = cb[3u];
            let _e371 = sum_1;
            sum_1 = (_e371 + vec2<f32>(_e367, _e369));
            let _e374 = l_1[0u];
            let _e376 = l_1[0u];
            let _e378 = l_1[0u];
            let _e382 = ca[3u];
            let _e384 = ma;
            ma = (_e384 + (vec2<f32>(_e374, (_e376 * _e378)) * _e382));
            let _e387 = l_1[1u];
            let _e389 = l_1[1u];
            let _e391 = l_1[1u];
            let _e395 = cb[3u];
            let _e397 = mb;
            mb = (_e397 + (vec2<f32>(_e387, (_e389 * _e391)) * _e395));
            let _e399 = ca;
            let _e402 = ca[3u];
            let _e404 = ga;
            ga = (_e404 + (_e399.xyz * _e402));
            let _e406 = cb;
            let _e409 = cb[3u];
            let _e411 = gb;
            gb = (_e411 + (_e406.xyz * _e409));
            continue;
        } else {
            break;
        }
        continuing {
            let _e413 = i_1;
            i_1 = (_e413 + 1i);
        }
    }
    let _e415 = ga;
    let _e416 = gb;
    param_20 = 0.36f;
    param_21 = 0.64f;
    let _e417 = during((&param_20), (&param_21));
    let _e421 = sum_1[0u];
    let _e423 = sum_1[1u];
    param_22 = 0.36f;
    param_23 = 0.64f;
    let _e424 = during((&param_22), (&param_23));
    ground = mix((mix(_e415, _e416, vec3(_e417)) / vec3(mix(_e421, _e423, _e424))), vec3<f32>(1f, 1f, 1f), vec3(0.75f));
    let _e431 = sum_1[0u];
    let _e432 = ma;
    ma = (_e432 / vec2(_e431));
    let _e436 = sum_1[1u];
    let _e437 = mb;
    mb = (_e437 / vec2(_e436));
    let _e441 = ma[1u];
    let _e443 = ma[0u];
    let _e445 = ma[0u];
    ma[1u] = (sqrt(max((_e441 - (_e443 * _e445)), 0f)) + 0.03f);
    let _e453 = mb[1u];
    let _e455 = mb[0u];
    let _e457 = mb[0u];
    mb[1u] = (sqrt(max((_e453 - (_e455 * _e457)), 0f)) + 0.03f);
    let _e464 = (*uv_2);
    let _e467 = frame;
    let _e470 = uniforms.pitch;
    g = ((((_e464 - vec2(0.5f)) * _e467) / vec2(_e470)) + vec2(0.5f));
    let _e475 = g;
    cell = floor(_e475);
    let _e477 = g;
    let _e478 = cell;
    f = (_e477 - _e478);
    i_2 = 0i;
    loop {
        let _e480 = i_2;
        if (_e480 < 4i) {
            let _e482 = i_2;
            let _e483 = f32(_e482);
            let _e488 = i_2;
            n = vec2<f32>((_e483 - (floor((_e483 / 2f)) * 2f)), floor((0.5f * f32(_e488))));
            let _e493 = cell;
            let _e494 = n;
            id = (_e493 + _e494);
            let _e497 = uniforms.progress;
            let _e499 = id;
            param_24 = (_e499 + vec2(50f));
            let _e502 = gl_hash((&param_24));
            t = (((_e497 - 0.38f) - (0.24f * _e502)) / 0.08f);
            let _e506 = t;
            turned = (_e506 > 0f);
            let _e508 = id;
            let _e512 = uniforms.pitch;
            let _e514 = frame;
            param_25 = ((((_e508 - vec2(0.5f)) * _e512) / _e514) + vec2(0.5f));
            let _e518 = fold((&param_25));
            q_1 = _e518;
            let _e519 = q_1;
            param_26 = _e519;
            let _e520 = turned;
            param_27 = _e520;
            let _e521 = pixel((&param_26), (&param_27));
            param_28 = _e521.xyz;
            let _e523 = gl_luma((&param_28));
            l_2 = _e523;
            let _e524 = turned;
            if _e524 {
                let _e525 = l_2;
                let _e527 = mb[0u];
                let _e530 = mb[1u];
                local_7 = ((_e525 - _e527) / _e530);
            } else {
                let _e532 = l_2;
                let _e534 = ma[0u];
                let _e537 = ma[1u];
                local_7 = ((_e532 - _e534) / _e537);
            }
            let _e539 = local_7;
            y = _e539;
            let _e540 = y;
            let _e545 = turned;
            k_2 = (floor(clamp(((_e540 / 0.8f) + 2f), 0f, 3.99f)) + select(0f, 4f, _e545));
            let _e548 = t;
            s = smoothstep(0f, 1f, abs(_e548));
            let _e551 = i_2;
            if (_e551 == 0i) {
                let _e553 = k_2;
                ink[0u] = _e553;
                let _e555 = s;
                size[0u] = _e555;
            } else {
                let _e557 = i_2;
                if (_e557 == 1i) {
                    let _e559 = k_2;
                    ink[1u] = _e559;
                    let _e561 = s;
                    size[1u] = _e561;
                } else {
                    let _e563 = i_2;
                    if (_e563 == 2i) {
                        let _e565 = k_2;
                        ink[2u] = _e565;
                        let _e567 = s;
                        size[2u] = _e567;
                    } else {
                        let _e569 = k_2;
                        ink[3u] = _e569;
                        let _e571 = s;
                        size[3u] = _e571;
                    }
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e573 = i_2;
            i_2 = (_e573 + 1i);
        }
    }
    let _e575 = ink;
    let _e577 = ink;
    same_1 = step(abs((_e575.xzxy - _e577.ywzw)), vec4<f32>(0.5f, 0.5f, 0.5f, 0.5f));
    let _e582 = ink;
    let _e584 = ink;
    diag = step(abs((_e582.xy - _e584.wz)), vec2<f32>(0.5f, 0.5f));
    param_29 = 0.06f;
    param_30 = 0.32f;
    let _e589 = during((&param_29), (&param_30));
    param_31 = 0.68f;
    param_32 = 0.92f;
    let _e591 = during((&param_31), (&param_32));
    grow = ((1f - _e589) + _e591);
    let _e593 = grow;
    radius = mix(0.35f, 0.78f, _e593);
    let _e595 = size;
    let _e597 = size;
    w = min(_e595.xzxy, _e597.ywzw);
    let _e600 = same_1;
    let _e601 = w;
    param_33 = 0.2f;
    param_34 = 0.34f;
    let _e606 = during((&param_33), (&param_34));
    param_35 = 0.26f;
    param_36 = 0.42f;
    let _e607 = during((&param_35), (&param_36));
    len_2 = ((_e600 * smoothstep(vec4(0.2f), vec4(0.8f), _e601)) * vec2<f32>(_e606, _e607).xxyy);
    let _e611 = size;
    let _e613 = size;
    wd = min(_e611.xy, _e613.wz);
    let _e617 = same_1[0u];
    let _e619 = same_1[1u];
    let _e622 = same_1[2u];
    param_37 = 0.3f;
    param_38 = 0.5f;
    let _e624 = during((&param_37), (&param_38));
    let _e626 = wd;
    lend = (smoothstep(vec2(0.2f), vec2(0.8f), _e626) * (((_e617 * _e619) * _e622) * _e624));
    X = vec2<f32>(1f, 0f);
    let _e631 = X;
    Y = _e631.yx;
    let _e633 = radius;
    let _e635 = size;
    let _e639 = f;
    let _e641 = f;
    let _e642 = X;
    let _e645 = f;
    let _e646 = Y;
    let _e649 = f;
    dots = (((_e635 * (_e633 + 0.03f)) - vec4(0.03f)) - vec4<f32>(length(_e639), length((_e641 - _e642)), length((_e645 - _e646)), length((_e649 - vec2(1f)))));
    let _e655 = radius;
    let _e657 = w[0u];
    let _e659 = f;
    param_39 = _e659;
    let _e660 = X;
    param_40 = _e660;
    let _e662 = len_2[0u];
    param_41 = _e662;
    param_42 = (_e655 * _e657);
    let _e663 = link((&param_39), (&param_40), (&param_41), (&param_42));
    let _e664 = f;
    let _e665 = Y;
    let _e667 = radius;
    let _e669 = w[1u];
    param_43 = (_e664 - _e665);
    let _e671 = X;
    param_44 = _e671;
    let _e673 = len_2[1u];
    param_45 = _e673;
    param_46 = (_e667 * _e669);
    let _e674 = link((&param_43), (&param_44), (&param_45), (&param_46));
    let _e675 = radius;
    let _e677 = w[2u];
    let _e679 = f;
    param_47 = _e679;
    let _e680 = Y;
    param_48 = _e680;
    let _e682 = len_2[2u];
    param_49 = _e682;
    param_50 = (_e675 * _e677);
    let _e683 = link((&param_47), (&param_48), (&param_49), (&param_50));
    let _e684 = f;
    let _e685 = X;
    let _e687 = radius;
    let _e689 = w[3u];
    param_51 = (_e684 - _e685);
    let _e691 = Y;
    param_52 = _e691;
    let _e693 = len_2[3u];
    param_53 = _e693;
    param_54 = (_e687 * _e689);
    let _e694 = link((&param_51), (&param_52), (&param_53), (&param_54));
    l_3 = vec4<f32>(_e663, _e674, _e683, _e694);
    let _e696 = X;
    let _e697 = Y;
    let _e699 = radius;
    let _e701 = wd[0u];
    let _e703 = f;
    param_55 = _e703;
    param_56 = (_e696 + _e697);
    let _e705 = lend[0u];
    param_57 = _e705;
    param_58 = (_e699 * _e701);
    let _e706 = link((&param_55), (&param_56), (&param_57), (&param_58));
    let _e707 = f;
    let _e708 = X;
    let _e710 = Y;
    let _e711 = X;
    let _e713 = radius;
    let _e715 = wd[1u];
    param_59 = (_e707 - _e708);
    param_60 = (_e710 - _e711);
    let _e718 = lend[1u];
    param_61 = _e718;
    param_62 = (_e713 * _e715);
    let _e719 = link((&param_59), (&param_60), (&param_61), (&param_62));
    ld = vec2<f32>(_e706, _e719);
    let _e721 = dots;
    let _e722 = ld;
    let _e725 = l_3;
    param_63 = _e725.xxyy;
    let _e727 = l_3;
    param_64 = _e727.zwzw;
    let _e729 = bent((&param_63), (&param_64));
    sd = max(max(_e721, _e722.xyyx), _e729);
    let _e731 = sd;
    let _e732 = same_1;
    let _e733 = _e732.xz;
    let _e735 = diag[0u];
    param_65 = vec3<f32>(_e733.x, _e733.y, _e735);
    let _e739 = sd;
    param_66 = _e739.yzw;
    let _e741 = linked((&param_65), (&param_66));
    let _e743 = same_1[0u];
    let _e745 = diag[1u];
    let _e747 = same_1[3u];
    param_67 = vec3<f32>(_e743, _e745, _e747);
    let _e749 = sd;
    param_68 = _e749.xzw;
    let _e751 = linked((&param_67), (&param_68));
    let _e753 = same_1[2u];
    let _e755 = diag[1u];
    let _e757 = same_1[1u];
    param_69 = vec3<f32>(_e753, _e755, _e757);
    let _e759 = sd;
    param_70 = _e759.xyw;
    let _e761 = linked((&param_69), (&param_70));
    let _e763 = diag[0u];
    let _e764 = same_1;
    let _e765 = _e764.wy;
    param_71 = vec3<f32>(_e763, _e765.x, _e765.y);
    let _e769 = sd;
    param_72 = _e769.xyz;
    let _e771 = linked((&param_71), (&param_72));
    sd = max(_e731, vec4<f32>(_e741, _e751, _e761, _e771));
    let _e774 = sd;
    sd = max(_e774, vec4(-1.5f));
    let _e777 = late_2;
    if _e777 {
        param_73 = 0.78f;
        param_74 = 0.96f;
        let _e778 = during((&param_73), (&param_74));
        local_8 = (1f - _e778);
    } else {
        param_75 = 0.04f;
        param_76 = 0.2f;
        let _e780 = during((&param_75), (&param_76));
        local_8 = _e780;
    }
    let _e781 = local_8;
    bend = _e781;
    let _e782 = late_2;
    let _e783 = b_2;
    let _e784 = a_2;
    here = select(_e784, _e783, vec4(_e782));
    let _e787 = here;
    param_77 = _e787.xyz;
    let _e789 = gl_luma((&param_77));
    let _e792 = here[3u];
    acc = ((vec2<f32>(_e789, 1f) * _e792) + vec2<f32>(0f, 0.00001f));
    let _e796 = uniforms.progress;
    let _e797 = (_e796 < 0.22f);
    phi_1084_ = _e797;
    if !(_e797) {
        let _e800 = uniforms.progress;
        phi_1084_ = (_e800 > 0.78f);
    }
    let _e803 = phi_1084_;
    if _e803 {
        let _e804 = late_2;
        if _e804 {
            param_78 = 0.8f;
            param_79 = 1f;
            let _e805 = during((&param_78), (&param_79));
            local_9 = (1f - _e805);
        } else {
            param_80 = 0f;
            param_81 = 0.2f;
            let _e807 = during((&param_80), (&param_81));
            local_9 = _e807;
        }
        let _e808 = local_9;
        soft = (0.035f * _e808);
        i_3 = 0i;
        loop {
            let _e810 = i_3;
            if (_e810 < 8i) {
                let _e812 = i_3;
                n_1 = (2.39996f * f32(_e812));
                let _e815 = (*uv_2);
                let _e816 = soft;
                let _e817 = i_3;
                let _e823 = n_1;
                let _e825 = n_1;
                let _e829 = frame;
                param_82 = (_e815 + ((vec2<f32>(cos(_e823), sin(_e825)) * (_e816 * sqrt(((f32(_e817) + 0.5f) / 8f)))) / _e829));
                let _e832 = fold((&param_82));
                param_83 = _e832;
                let _e833 = late_2;
                param_84 = _e833;
                let _e834 = pixel((&param_83), (&param_84));
                c_2 = _e834;
                let _e835 = c_2;
                param_85 = _e835.xyz;
                let _e837 = gl_luma((&param_85));
                let _e840 = c_2[3u];
                let _e842 = acc;
                acc = (_e842 + (vec2<f32>(_e837, 1f) * _e840));
                continue;
            } else {
                break;
            }
            continuing {
                let _e844 = i_3;
                i_3 = (_e844 + 1i);
            }
        }
    }
    let _e847 = acc[0u];
    let _e849 = acc[1u];
    let _e851 = late_2;
    if _e851 {
        let _e853 = mb[0u];
        local_10 = _e853;
    } else {
        let _e855 = ma[0u];
        local_10 = _e855;
    }
    let _e856 = local_10;
    let _e858 = late_2;
    if _e858 {
        let _e860 = mb[1u];
        local_11 = _e860;
    } else {
        let _e862 = ma[1u];
        local_11 = _e862;
    }
    let _e863 = local_11;
    z_1 = (((_e847 / _e849) - _e856) / _e863);
    let _e865 = z_1;
    z_1 = clamp(((_e865 / 0.8f) + 1.5f), -0.5f, 3.5f);
    let _e870 = same_1[0u];
    let _e872 = same_1[2u];
    let _e874 = diag[1u];
    let _e877 = diag[0u];
    let _e879 = same_1[3u];
    let _e881 = same_1[1u];
    dup = vec4<f32>(0f, _e870, max(_e872, _e874), max(_e877, max(_e879, _e881)));
    let _e886 = ink[0u];
    param_86 = _e886;
    let _e887 = z_1;
    param_87 = _e887;
    let _e888 = late_2;
    param_88 = _e888;
    let _e889 = toneOf((&param_86), (&param_87), (&param_88));
    let _e891 = ink[1u];
    param_89 = _e891;
    let _e892 = z_1;
    param_90 = _e892;
    let _e893 = late_2;
    param_91 = _e893;
    let _e894 = toneOf((&param_89), (&param_90), (&param_91));
    let _e896 = ink[2u];
    param_92 = _e896;
    let _e897 = z_1;
    param_93 = _e897;
    let _e898 = late_2;
    param_94 = _e898;
    let _e899 = toneOf((&param_92), (&param_93), (&param_94));
    let _e901 = ink[3u];
    param_95 = _e901;
    let _e902 = z_1;
    param_96 = _e902;
    let _e903 = late_2;
    param_97 = _e903;
    let _e904 = toneOf((&param_95), (&param_96), (&param_97));
    tone = vec4<f32>(_e889, _e894, _e899, _e904);
    let _e906 = tone;
    let _e908 = sd;
    let _e909 = bend;
    let _e912 = dup;
    score_1 = (mix((_e906 * 0.3f), _e908, vec4(_e909)) - (_e912 * 99f));
    let _e915 = bend;
    let _e917 = grow;
    best_1 = vec4<f32>(-1f, -1f, (mix(-0.2f, 0f, _e915) - (0.2f * _e917)), -99f);
    let _e921 = best_1;
    param_98 = _e921;
    let _e923 = ink[0u];
    param_99 = _e923;
    let _e925 = score_1[0u];
    param_100 = _e925;
    let _e926 = rank((&param_98), (&param_99), (&param_100));
    best_1 = _e926;
    let _e927 = best_1;
    param_101 = _e927;
    let _e929 = ink[1u];
    param_102 = _e929;
    let _e931 = score_1[1u];
    param_103 = _e931;
    let _e932 = rank((&param_101), (&param_102), (&param_103));
    best_1 = _e932;
    let _e933 = best_1;
    param_104 = _e933;
    let _e935 = ink[2u];
    param_105 = _e935;
    let _e937 = score_1[2u];
    param_106 = _e937;
    let _e938 = rank((&param_104), (&param_105), (&param_106));
    best_1 = _e938;
    let _e939 = best_1;
    param_107 = _e939;
    let _e941 = ink[3u];
    param_108 = _e941;
    let _e943 = score_1[3u];
    param_109 = _e943;
    let _e944 = rank((&param_107), (&param_108), (&param_109));
    best_1 = _e944;
    let _e945 = z_1;
    let _e948 = late_2;
    k_3 = (clamp(floor(_e945), 0f, 2f) + select(0f, 4f, _e948));
    i_4 = 0i;
    loop {
        let _e951 = i_4;
        if (_e951 < 2i) {
            let _e953 = ink;
            let _e954 = k_3;
            known = dot(step(abs((_e953 - vec4(_e954))), vec4<f32>(0.5f, 0.5f, 0.5f, 0.5f)), vec4<f32>(1f, 1f, 1f, 1f));
            let _e960 = k_3;
            param_110 = _e960;
            let _e961 = z_1;
            param_111 = _e961;
            let _e962 = late_2;
            param_112 = _e962;
            let _e963 = toneOf((&param_110), (&param_111), (&param_112));
            let _e965 = bend;
            let _e967 = known;
            let _e970 = best_1;
            param_113 = _e970;
            let _e971 = k_3;
            param_114 = _e971;
            param_115 = (mix((0.3f * _e963), -1.5f, _e965) - (99f * _e967));
            let _e972 = rank((&param_113), (&param_114), (&param_115));
            best_1 = _e972;
            let _e973 = k_3;
            k_3 = (_e973 + 1f);
            continue;
        } else {
            break;
        }
        continuing {
            let _e975 = i_4;
            i_4 = (_e975 + 1i);
        }
    }
    let _e977 = best_1;
    let _e978 = _e977.xy;
    let _e979 = vec2(4f);
    level_1 = (_e978 - (floor((_e978 / _e979)) * _e979));
    let _e984 = best_1;
    second = step(vec2(3.5f), _e984.xy);
    let _e989 = best_1[0u];
    if (_e989 < 0f) {
        let _e992 = second[1u];
        local_12 = _e992;
    } else {
        let _e994 = second[0u];
        local_12 = _e994;
    }
    let _e995 = local_12;
    second[0u] = _e995;
    let _e998 = best_1[1u];
    let _e999 = (_e998 < 0f);
    phi_1382_ = _e999;
    if !(_e999) {
        let _e1002 = best_1[2u];
        let _e1004 = best_1[3u];
        let _e1007 = uniforms.pitch;
        phi_1382_ = ((_e1002 - _e1004) > (0.02f + (0.0025f / _e1007)));
    }
    let _e1012 = phi_1382_;
    if _e1012 {
        let _e1014 = second[0u];
        local_13 = _e1014;
    } else {
        let _e1016 = second[1u];
        local_13 = _e1016;
    }
    let _e1017 = local_13;
    second[1u] = _e1017;
    let _e1019 = own;
    s0_ = (vec4<f32>(_e1019.x, _e1019.y, _e1019.z, 1f) * 0.000001f);
    let _e1025 = s0_;
    s1_ = _e1025;
    i_5 = 0i;
    loop {
        let _e1026 = i_5;
        if (_e1026 < 8i) {
            let _e1029 = second[0u];
            let _e1031 = second[1u];
            if ((_e1029 + _e1031) < 1.5f) {
                let _e1034 = i_5;
                param_116 = _e1034;
                let _e1035 = spot((&param_116));
                param_117 = _e1035;
                let _e1036 = getFromColor((&param_117));
                c_3 = _e1036;
                let _e1037 = c_3;
                param_118 = _e1037.xyz;
                let _e1039 = gl_luma((&param_118));
                let _e1041 = ma[0u];
                let _e1044 = ma[1u];
                let _e1048 = level_1;
                d_3 = (vec2(((((_e1039 - _e1041) / _e1044) / 0.8f) + 1.5f)) - _e1048);
                let _e1051 = second;
                let _e1055 = c_3[3u];
                let _e1057 = d_3;
                let _e1059 = d_3;
                w_1 = (((vec2(1f) - _e1051) * _e1055) * (exp(((_e1057 * -4f) * _e1059)) + vec2(0.001f)));
                let _e1065 = c_3;
                let _e1066 = _e1065.xyz;
                let _e1072 = w_1[0u];
                let _e1074 = s0_;
                s0_ = (_e1074 + (vec4<f32>(_e1066.x, _e1066.y, _e1066.z, 1f) * _e1072));
                let _e1076 = c_3;
                let _e1077 = _e1076.xyz;
                let _e1083 = w_1[1u];
                let _e1085 = s1_;
                s1_ = (_e1085 + (vec4<f32>(_e1077.x, _e1077.y, _e1077.z, 1f) * _e1083));
            }
            let _e1088 = second[0u];
            let _e1090 = second[1u];
            if ((_e1088 + _e1090) > 0.5f) {
                let _e1093 = i_5;
                param_119 = _e1093;
                let _e1094 = spot((&param_119));
                param_120 = _e1094;
                let _e1095 = getToColor((&param_120));
                c_4 = _e1095;
                let _e1096 = c_4;
                param_121 = _e1096.xyz;
                let _e1098 = gl_luma((&param_121));
                let _e1100 = mb[0u];
                let _e1103 = mb[1u];
                let _e1107 = level_1;
                d_4 = (vec2(((((_e1098 - _e1100) / _e1103) / 0.8f) + 1.5f)) - _e1107);
                let _e1110 = second;
                let _e1112 = c_4[3u];
                let _e1114 = d_4;
                let _e1116 = d_4;
                w_2 = ((_e1110 * _e1112) * (exp(((_e1114 * -4f) * _e1116)) + vec2(0.001f)));
                let _e1122 = c_4;
                let _e1123 = _e1122.xyz;
                let _e1129 = w_2[0u];
                let _e1131 = s0_;
                s0_ = (_e1131 + (vec4<f32>(_e1123.x, _e1123.y, _e1123.z, 1f) * _e1129));
                let _e1133 = c_4;
                let _e1134 = _e1133.xyz;
                let _e1140 = w_2[1u];
                let _e1142 = s1_;
                s1_ = (_e1142 + (vec4<f32>(_e1134.x, _e1134.y, _e1134.z, 1f) * _e1140));
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e1144 = i_5;
            i_5 = (_e1144 + 1i);
        }
    }
    let _e1147 = best_1[0u];
    if (_e1147 < 0f) {
        let _e1149 = ground;
        local_14 = _e1149;
    } else {
        let _e1150 = s0_;
        param_122 = _e1150;
        let _e1152 = level_1[0u];
        param_123 = _e1152;
        let _e1153 = paint((&param_122), (&param_123));
        local_14 = _e1153;
    }
    let _e1154 = local_14;
    c0_ = _e1154;
    let _e1156 = best_1[1u];
    if (_e1156 < 0f) {
        let _e1158 = ground;
        local_15 = _e1158;
    } else {
        let _e1159 = s1_;
        param_124 = _e1159;
        let _e1161 = level_1[1u];
        param_125 = _e1161;
        let _e1162 = paint((&param_124), (&param_125));
        local_15 = _e1162;
    }
    let _e1163 = local_15;
    c1_ = _e1163;
    let _e1165 = uniforms.pitch;
    let _e1167 = bend;
    aa = mix(0.015f, (0.0025f / _e1165), _e1167);
    let _e1169 = c1_;
    let _e1170 = c0_;
    let _e1171 = aa;
    let _e1173 = aa;
    let _e1175 = best_1[2u];
    let _e1177 = best_1[3u];
    col = mix(_e1169, _e1170, vec3(smoothstep(-(_e1171), _e1173, (_e1175 - _e1177))));
    let _e1182 = here;
    param_126 = _e1182.xyz;
    let _e1184 = gl_luma((&param_126));
    light = _e1184;
    let _e1186 = uniforms.progress;
    let _e1187 = light;
    let _e1191 = light;
    let _e1195 = uniforms.progress;
    on = (smoothstep(0f, 0.12f, (_e1186 - (0.06f * _e1187))) * smoothstep(0f, 0.14f, ((1f - (0.06f * _e1191)) - _e1195)));
    let _e1199 = here;
    let _e1201 = col;
    let _e1202 = on;
    let _e1204 = mix(_e1199.xyz, _e1201, vec3(_e1202));
    let _e1206 = a_2[3u];
    let _e1208 = b_2[3u];
    param_127 = 0.35f;
    param_128 = 0.65f;
    let _e1209 = during((&param_127), (&param_128));
    return vec4<f32>(_e1204.x, _e1204.y, _e1204.z, mix(_e1206, _e1208, _e1209));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.pitch = params.pitch;
    uniforms.vivid = params.vivid;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
