// Adapted from gl-transitions@3.7.0 (TileShuffle)
struct Params {
    tiles: f32,
    gap: f32,
    shadow: f32,
    tray: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    tiles: i32,
    gap: f32,
    shadow: f32,
    tray: vec4<f32>,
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

fn mirror(v: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e69 = (*v);
    return (vec2(1f) - abs((vec2(1f) - abs(_e69))));
}

fn tileColor(src: ptr<function, vec4<f32>>, w: ptr<function, f32>, lift: ptr<function, f32>, e: ptr<function, f32>, sh: ptr<function, f32>) -> vec4<f32> {
    var c: vec4<f32>;
    var local: vec4<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var local_1: vec4<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<f32>;
    var param_5: vec2<f32>;
    var param_6: vec2<f32>;
    var param_7: vec2<f32>;
    var up: f32;
    var rim: f32;

    let _e86 = (*w);
    if (_e86 <= 0f) {
        let _e88 = (*src);
        param = _e88.xy;
        let _e90 = mirror((&param));
        param_1 = _e90;
        let _e91 = getFromColor((&param_1));
        local = _e91;
    } else {
        let _e92 = (*w);
        if (_e92 >= 1f) {
            let _e94 = (*src);
            param_2 = _e94.zw;
            let _e96 = mirror((&param_2));
            param_3 = _e96;
            let _e97 = getToColor((&param_3));
            local_1 = _e97;
        } else {
            let _e98 = (*src);
            param_4 = _e98.xy;
            let _e100 = mirror((&param_4));
            param_5 = _e100;
            let _e101 = getFromColor((&param_5));
            let _e102 = (*src);
            param_6 = _e102.zw;
            let _e104 = mirror((&param_6));
            param_7 = _e104;
            let _e105 = getToColor((&param_7));
            let _e106 = (*w);
            local_1 = mix(_e101, _e105, vec4(_e106));
        }
        let _e109 = local_1;
        local = _e109;
    }
    let _e110 = local;
    c = _e110;
    let _e111 = (*lift);
    up = max(_e111, 0f);
    let _e113 = up;
    let _e115 = (*e);
    rim = ((0.2f * _e113) * (1f - smoothstep(0f, 0.006f, _e115)));
    let _e119 = c;
    let _e121 = up;
    let _e124 = (*lift);
    let _e129 = (*sh);
    let _e135 = rim;
    let _e137 = mix(clamp(((_e119.xyz * ((1f + (0.06f * _e121)) + (0.1f * min(_e124, 0f)))) * (1f - _e129)), vec3(0f), vec3(1f)), vec3<f32>(1f, 1f, 1f), vec3(_e135));
    c[0u] = _e137.x;
    c[1u] = _e137.y;
    c[2u] = _e137.z;
    let _e144 = c;
    return _e144;
}

fn shadowOn(h: ptr<function, vec2<f32>>, z: ptr<function, f32>) -> f32 {
    var local_2: f32;

    let _e72 = (*h)[0u];
    let _e73 = (*z);
    if (_e72 > (_e73 + 0.01f)) {
        let _e77 = (*h)[1u];
        local_2 = _e77;
    } else {
        local_2 = 0f;
    }
    let _e78 = local_2;
    return _e78;
}

fn hash12(p: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e70 = (*p);
    p3_ = fract((_e70.xyx * 0.1031f));
    let _e74 = p3_;
    let _e75 = p3_;
    let _e80 = p3_;
    p3_ = (_e80 + vec3(dot(_e74, (_e75.yzx + vec3(33.33f)))));
    let _e84 = p3_[0u];
    let _e86 = p3_[1u];
    let _e89 = p3_[2u];
    return fract(((_e84 + _e86) * _e89));
}

fn differ(a: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>) -> bool {
    let _e71 = (*a)[0u];
    let _e73 = (*b)[0u];
    let _e77 = (*a)[1u];
    let _e79 = (*b)[1u];
    return ((abs((_e71 - _e73)) + abs((_e77 - _e79))) > 0.5f);
}

fn partner(c_1: ptr<function, vec2<f32>>, k: ptr<function, f32>, n: ptr<function, vec2<f32>>) -> vec2<f32> {
    var rows: bool;
    var a_1: f32;
    var local_3: f32;
    var len: f32;
    var local_4: f32;
    var line: f32;
    var local_5: f32;
    var par: f32;
    var local_6: f32;
    var param_8: vec2<f32>;
    var b_1: f32;
    var local_7: f32;
    var local_8: vec2<f32>;

    let _e84 = (*k);
    rows = ((_e84 - (floor((_e84 / 2f)) * 2f)) < 0.5f);
    let _e90 = rows;
    if _e90 {
        let _e92 = (*c_1)[0u];
        local_3 = _e92;
    } else {
        let _e94 = (*c_1)[1u];
        local_3 = _e94;
    }
    let _e95 = local_3;
    a_1 = _e95;
    let _e96 = rows;
    if _e96 {
        let _e98 = (*n)[0u];
        local_4 = _e98;
    } else {
        let _e100 = (*n)[1u];
        local_4 = _e100;
    }
    let _e101 = local_4;
    len = _e101;
    let _e102 = rows;
    if _e102 {
        let _e104 = (*c_1)[1u];
        local_5 = _e104;
    } else {
        let _e106 = (*c_1)[0u];
        local_5 = _e106;
    }
    let _e107 = local_5;
    line = _e107;
    let _e108 = len;
    if (_e108 < 2.5f) {
        let _e110 = line;
        let _e111 = (*k);
        let _e114 = (_e110 + floor((0.5f * _e111)));
        local_6 = (_e114 - (floor((_e114 / 2f)) * 2f));
    } else {
        let _e119 = line;
        let _e120 = (*k);
        param_8 = vec2<f32>(_e119, ((7f * _e120) + 1f));
        let _e124 = hash12((&param_8));
        local_6 = step(0.5f, _e124);
    }
    let _e126 = local_6;
    par = _e126;
    let _e127 = a_1;
    let _e128 = par;
    let _e129 = (_e127 - _e128);
    if ((_e129 - (floor((_e129 / 2f)) * 2f)) < 0.5f) {
        let _e135 = a_1;
        local_7 = (_e135 + 1f);
    } else {
        let _e137 = a_1;
        local_7 = (_e137 - 1f);
    }
    let _e139 = local_7;
    b_1 = _e139;
    let _e140 = a_1;
    let _e141 = par;
    let _e143 = b_1;
    let _e144 = len;
    if ((_e140 < _e141) || (_e143 >= _e144)) {
        let _e147 = a_1;
        b_1 = _e147;
    }
    let _e148 = rows;
    if _e148 {
        let _e149 = b_1;
        let _e151 = (*c_1)[1u];
        local_8 = vec2<f32>(_e149, _e151);
    } else {
        let _e154 = (*c_1)[0u];
        let _e155 = b_1;
        local_8 = vec2<f32>(_e154, _e155);
    }
    let _e157 = local_8;
    return _e157;
}

fn above(a_2: ptr<function, vec2<f32>>, b_2: ptr<function, vec2<f32>>) -> bool {
    let _e71 = (*a_2)[0u];
    let _e73 = (*a_2)[1u];
    let _e77 = (*b_2)[0u];
    let _e79 = (*b_2)[1u];
    return ((_e71 + (0.001f * _e73)) > (_e77 + (0.001f * _e79)));
}

fn boxDist(p_1: ptr<function, vec2<f32>>, b_3: ptr<function, vec2<f32>>, r: ptr<function, f32>) -> f32 {
    var d: vec2<f32>;

    let _e72 = (*p_1);
    let _e74 = (*b_3);
    let _e76 = (*r);
    d = ((abs(_e72) - _e74) + vec2(_e76));
    let _e79 = d;
    let _e84 = d[0u];
    let _e86 = d[1u];
    let _e90 = (*r);
    return ((length(max(_e79, vec2(0f))) + min(max(_e84, _e86), 0f)) - _e90);
}

fn swapPos(c_2: ptr<function, vec2<f32>>, cur: ptr<function, vec4<f32>>, lift_1: ptr<function, f32>) -> vec2<f32> {
    var u: f32;
    var e_1: f32;
    var side: vec2<f32>;
    var param_9: vec2<f32>;

    let _e76 = (*cur)[1u];
    u = _e76;
    let _e77 = u;
    let _e78 = u;
    let _e80 = u;
    let _e82 = u;
    let _e83 = u;
    e_1 = (((_e77 * _e78) * _e80) * ((_e82 * ((6f * _e83) - 15f)) + 10f));
    let _e89 = (*cur);
    let _e91 = (*c_2);
    let _e94 = (*cur);
    let _e96 = (*c_2);
    let _e99 = (*cur)[0u];
    param_9 = ((_e94.zw + _e96) + vec2((1.9f * _e99)));
    let _e103 = hash12((&param_9));
    side = ((_e89.zw - _e91).yx * select(-1f, 1f, (_e103 < 0.5f)));
    let _e107 = (*c_2);
    let _e108 = (*cur);
    let _e110 = e_1;
    let _e115 = (*lift_1);
    let _e118 = side;
    return ((mix(_e107, _e108.zw, vec2(_e110)) + vec2(0.5f)) + (_e118 * (0.2f * max(_e115, 0f))));
}

fn swapLift(c_3: ptr<function, vec2<f32>>, cur_1: ptr<function, vec4<f32>>) -> f32 {
    var u_1: f32;
    var bell: f32;
    var over: bool;
    var param_10: vec2<f32>;
    var local_9: f32;

    let _e76 = (*cur_1)[0u];
    if (_e76 >= 4f) {
        return 0f;
    }
    let _e79 = (*cur_1)[1u];
    u_1 = _e79;
    let _e80 = u_1;
    let _e82 = u_1;
    let _e84 = u_1;
    let _e87 = u_1;
    bell = ((((16f * _e80) * _e82) * (1f - _e84)) * (1f - _e87));
    let _e90 = (*c_3);
    let _e91 = (*cur_1);
    let _e95 = (*cur_1)[0u];
    param_10 = ((min(_e90, _e91.zw) + vec2((13f * _e95))) + vec2(3.7f));
    let _e101 = hash12((&param_10));
    let _e104 = (*c_3)[0u];
    let _e106 = (*c_3)[1u];
    let _e109 = (*cur_1)[2u];
    let _e111 = (*cur_1)[3u];
    over = ((_e101 < 0.5f) == ((_e104 + _e106) < (_e109 + _e111)));
    let _e115 = over;
    if _e115 {
        let _e116 = bell;
        local_9 = _e116;
    } else {
        let _e117 = bell;
        local_9 = -(_e117);
    }
    let _e119 = local_9;
    return _e119;
}

fn swapTime(c_4: ptr<function, vec2<f32>>, b_4: ptr<function, vec2<f32>>, k_1: ptr<function, f32>, n_1: ptr<function, vec2<f32>>, sw: ptr<function, vec2<f32>>) -> f32 {
    var m: vec2<f32>;
    var t0_: f32;
    var param_11: vec2<f32>;

    let _e76 = (*c_4);
    let _e77 = (*b_4);
    m = ((_e76 + _e77) * 0.5f);
    let _e80 = (*k_1);
    let _e82 = (*sw)[1u];
    let _e86 = (*sw)[0u];
    let _e88 = m[0u];
    let _e90 = (*n_1)[1u];
    let _e94 = m[1u];
    let _e97 = (*c_4);
    let _e98 = (*b_4);
    let _e100 = (*k_1);
    param_11 = (min(_e97, _e98) + vec2((13f * _e100)));
    let _e104 = hash12((&param_11));
    t0_ = ((0.07f + (_e80 * _e82)) + (_e86 * ((0.4f * (((_e88 + _e90) - 1f) - _e94)) + (0.15f * _e104))));
    let _e110 = uniforms.progress;
    let _e111 = t0_;
    let _e114 = (*sw)[0u];
    return ((_e110 - _e111) / _e114);
}

fn currentSwap(c_5: ptr<function, vec2<f32>>, n_2: ptr<function, vec2<f32>>, sw_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    var i: i32;
    var k_2: f32;
    var b_5: vec2<f32>;
    var param_12: vec2<f32>;
    var param_13: f32;
    var param_14: vec2<f32>;
    var param_15: vec2<f32>;
    var param_16: vec2<f32>;
    var u_2: f32;
    var param_17: vec2<f32>;
    var param_18: vec2<f32>;
    var param_19: f32;
    var param_20: vec2<f32>;
    var param_21: vec2<f32>;

    i = 0i;
    loop {
        let _e85 = i;
        if (_e85 < 4i) {
            let _e87 = i;
            k_2 = f32(_e87);
            let _e89 = (*c_5);
            param_12 = _e89;
            let _e90 = k_2;
            param_13 = _e90;
            let _e91 = (*n_2);
            param_14 = _e91;
            let _e92 = partner((&param_12), (&param_13), (&param_14));
            b_5 = _e92;
            let _e93 = b_5;
            param_15 = _e93;
            let _e94 = (*c_5);
            param_16 = _e94;
            let _e95 = differ((&param_15), (&param_16));
            if _e95 {
                let _e96 = (*c_5);
                param_17 = _e96;
                let _e97 = b_5;
                param_18 = _e97;
                let _e98 = k_2;
                param_19 = _e98;
                let _e99 = (*n_2);
                param_20 = _e99;
                let _e100 = (*sw_1);
                param_21 = _e100;
                let _e101 = swapTime((&param_17), (&param_18), (&param_19), (&param_20), (&param_21));
                u_2 = _e101;
                let _e102 = u_2;
                if (_e102 < 1f) {
                    let _e104 = k_2;
                    let _e105 = u_2;
                    let _e107 = b_5;
                    return vec4<f32>(_e104, max(_e105, 0f), _e107.x, _e107.y);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e111 = i;
            i = (_e111 + 1i);
        }
    }
    let _e113 = (*c_5);
    return vec4<f32>(4f, 0f, _e113.x, _e113.y);
}

fn outOfReach(d_1: ptr<function, vec2<f32>>, reach: ptr<function, f32>) -> bool {
    var phi_563_: bool;

    let _e70 = (*d_1);
    (*d_1) = abs(_e70);
    let _e73 = (*d_1)[0u];
    let _e75 = (*d_1)[1u];
    let _e77 = (*reach);
    let _e79 = (max(_e73, _e75) > (1f + _e77));
    phi_563_ = _e79;
    if !(_e79) {
        let _e82 = (*d_1)[0u];
        let _e84 = (*d_1)[1u];
        let _e86 = (*reach);
        phi_563_ = (min(_e82, _e84) > (0.2f + _e86));
    }
    let _e90 = phi_563_;
    return _e90;
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var nl: f32;
    var n_3: vec2<f32>;
    var local_10: vec2<f32>;
    var cell: vec2<f32>;
    var x: vec2<f32>;
    var here: vec2<f32>;
    var open: f32;
    var g: f32;
    var hb: vec2<f32>;
    var rad: f32;
    var gapK: f32;
    var sd: f32;
    var sw_2: vec2<f32>;
    var reach_1: f32;
    var z1_: f32;
    var z2_: f32;
    var m1_: f32;
    var m2_: f32;
    var l1_: f32;
    var l2_: f32;
    var w1_: f32;
    var w2_: f32;
    var e1_: f32;
    var e2_: f32;
    var s1_: vec4<f32>;
    var s2_: vec4<f32>;
    var h1_: vec2<f32>;
    var h2_: vec2<f32>;
    var h3_: vec2<f32>;
    var sh0_: f32;
    var light: vec2<f32>;
    var j: i32;
    var i_1: i32;
    var o: vec2<f32>;
    var c_6: vec2<f32>;
    var param_22: vec2<f32>;
    var param_23: f32;
    var cur_2: vec4<f32>;
    var param_24: vec2<f32>;
    var param_25: vec2<f32>;
    var param_26: vec2<f32>;
    var lift_2: f32;
    var param_27: vec2<f32>;
    var param_28: vec4<f32>;
    var up_1: f32;
    var sc: f32;
    var away: vec2<f32>;
    var param_29: vec2<f32>;
    var param_30: vec4<f32>;
    var param_31: f32;
    var q: vec2<f32>;
    var e_2: f32;
    var param_32: vec2<f32>;
    var param_33: vec2<f32>;
    var param_34: f32;
    var d_2: vec2<f32>;
    var blur: f32;
    var sdist: f32;
    var param_35: vec2<f32>;
    var param_36: vec2<f32>;
    var param_37: f32;
    var cs: vec2<f32>;
    var param_38: vec2<f32>;
    var param_39: vec2<f32>;
    var param_40: vec2<f32>;
    var param_41: vec2<f32>;
    var param_42: vec2<f32>;
    var param_43: vec2<f32>;
    var cov: f32;
    var z_1: f32;
    var s: vec2<f32>;
    var h_1: vec2<f32>;
    var before: f32;
    var after: f32;
    var k_3: i32;
    var b_6: vec2<f32>;
    var param_44: vec2<f32>;
    var param_45: f32;
    var param_46: vec2<f32>;
    var param_47: vec2<f32>;
    var param_48: vec2<f32>;
    var k_4: i32;
    var b_7: vec2<f32>;
    var param_49: vec2<f32>;
    var param_50: f32;
    var param_51: vec2<f32>;
    var param_52: vec2<f32>;
    var param_53: vec2<f32>;
    var turn: f32;
    var param_54: vec2<f32>;
    var w_1: f32;
    var local_11: f32;
    var local_12: f32;
    var local_13: f32;
    var l: vec2<f32>;
    var src_1: vec4<f32>;
    var sh1_: f32;
    var param_55: vec2<f32>;
    var param_56: f32;
    var sh2_: f32;
    var param_57: vec2<f32>;
    var param_58: f32;
    var param_59: vec2<f32>;
    var param_60: f32;
    var param_61: vec2<f32>;
    var param_62: f32;
    var param_63: vec2<f32>;
    var param_64: f32;
    var param_65: vec2<f32>;
    var param_66: f32;
    var k_5: f32;
    var col: vec4<f32>;
    var param_67: vec4<f32>;
    var param_68: f32;
    var param_69: f32;
    var param_70: f32;
    var param_71: f32;
    var param_72: vec4<f32>;
    var param_73: f32;
    var param_74: f32;
    var param_75: f32;
    var param_76: f32;
    var phi_892_: bool;
    var phi_901_: bool;
    var phi_910_: bool;
    var phi_925_: bool;

    let _e192 = uniforms.tiles;
    nl = clamp(f32(_e192), 2f, 8f);
    let _e196 = uniforms.ratio;
    if (_e196 >= 1f) {
        let _e198 = nl;
        let _e199 = nl;
        let _e201 = uniforms.ratio;
        local_10 = vec2<f32>(_e198, clamp(floor(((_e199 / _e201) + 0.5f)), 2f, 8f));
    } else {
        let _e207 = nl;
        let _e209 = uniforms.ratio;
        let _e214 = nl;
        local_10 = vec2<f32>(clamp(floor(((_e207 * _e209) + 0.5f)), 2f, 8f), _e214);
    }
    let _e216 = local_10;
    n_3 = _e216;
    let _e218 = uniforms.ratio;
    let _e220 = n_3;
    cell = (vec2<f32>(_e218, 1f) / _e220);
    let _e222 = (*uv_2);
    let _e224 = uniforms.ratio;
    x = (_e222 * vec2<f32>(_e224, 1f));
    let _e227 = (*uv_2);
    let _e228 = n_3;
    let _e231 = n_3;
    here = clamp(floor((_e227 * _e228)), vec2<f32>(0f, 0f), (_e231 - vec2(1f)));
    let _e236 = uniforms.progress;
    let _e239 = uniforms.progress;
    open = (smoothstep(0f, 0.15f, _e236) * (1f - smoothstep(0.85f, 1f, _e239)));
    let _e244 = uniforms.gap;
    let _e246 = open;
    let _e249 = cell[0u];
    let _e251 = cell[1u];
    g = ((clamp(_e244, 0f, 0.15f) * _e246) * min(_e249, _e251));
    let _e254 = cell;
    let _e256 = g;
    let _e260 = g;
    hb = (((_e254 * 0.5f) - vec2((0.5f * _e256))) + vec2((0.0015f * max((1f - ((0.5f * _e260) / 0.0015f)), 0f))));
    let _e268 = g;
    rad = (0.6f * _e268);
    gapK = 1.55f;
    let _e270 = gapK;
    let _e274 = n_3[0u];
    let _e276 = n_3[1u];
    sd = (0.86f / ((((3f * _e270) + 1f) + (0.4f * ((_e274 + _e276) - 2f))) + 0.15f));
    let _e283 = sd;
    let _e284 = sd;
    let _e285 = gapK;
    sw_2 = vec2<f32>(_e283, (_e284 * _e285));
    let _e289 = cell[0u];
    let _e291 = cell[1u];
    reach_1 = (0.7f + (0.006f / min(_e289, _e291)));
    z1_ = -9f;
    z2_ = -9f;
    m1_ = 0f;
    m2_ = 0f;
    l1_ = 0f;
    l2_ = 0f;
    w1_ = 0f;
    w2_ = 0f;
    e1_ = 0f;
    e2_ = 0f;
    s1_ = vec4<f32>(0f, 0f, 0f, 0f);
    s2_ = vec4<f32>(0f, 0f, 0f, 0f);
    h1_ = vec2<f32>(-9f, 0f);
    let _e295 = h1_;
    h2_ = _e295;
    let _e296 = h1_;
    h3_ = _e296;
    sh0_ = 0f;
    let _e298 = cell[0u];
    let _e300 = cell[1u];
    light = (vec2<f32>(0.45f, -0.75f) * min(_e298, _e300));
    j = 0i;
    loop {
        let _e303 = j;
        if (_e303 < 5i) {
            i_1 = 0i;
            loop {
                let _e305 = i_1;
                if (_e305 < 5i) {
                    let _e307 = i_1;
                    let _e310 = j;
                    o = vec2<f32>((f32(_e307) - 2f), (f32(_e310) - 2f));
                    let _e314 = here;
                    let _e315 = o;
                    c_6 = (_e314 + _e315);
                    let _e318 = c_6[0u];
                    let _e319 = (_e318 < 0f);
                    phi_892_ = _e319;
                    if !(_e319) {
                        let _e322 = c_6[1u];
                        phi_892_ = (_e322 < 0f);
                    }
                    let _e325 = phi_892_;
                    phi_901_ = _e325;
                    if !(_e325) {
                        let _e328 = c_6[0u];
                        let _e330 = n_3[0u];
                        phi_901_ = (_e328 >= _e330);
                    }
                    let _e333 = phi_901_;
                    phi_910_ = _e333;
                    if !(_e333) {
                        let _e336 = c_6[1u];
                        let _e338 = n_3[1u];
                        phi_910_ = (_e336 >= _e338);
                    }
                    let _e341 = phi_910_;
                    phi_925_ = _e341;
                    if !(_e341) {
                        let _e343 = (*uv_2);
                        let _e344 = n_3;
                        let _e346 = c_6;
                        param_22 = (((_e343 * _e344) - _e346) - vec2(0.5f));
                        let _e350 = reach_1;
                        param_23 = _e350;
                        let _e351 = outOfReach((&param_22), (&param_23));
                        phi_925_ = _e351;
                    }
                    let _e353 = phi_925_;
                    if _e353 {
                        continue;
                    }
                    let _e354 = c_6;
                    param_24 = _e354;
                    let _e355 = n_3;
                    param_25 = _e355;
                    let _e356 = sw_2;
                    param_26 = _e356;
                    let _e357 = currentSwap((&param_24), (&param_25), (&param_26));
                    cur_2 = _e357;
                    let _e358 = c_6;
                    param_27 = _e358;
                    let _e359 = cur_2;
                    param_28 = _e359;
                    let _e360 = swapLift((&param_27), (&param_28));
                    lift_2 = _e360;
                    let _e361 = lift_2;
                    up_1 = max(_e361, 0f);
                    let _e363 = up_1;
                    let _e366 = lift_2;
                    sc = ((1f + (0.08f * _e363)) - (0.03f * max(-(_e366), 0f)));
                    let _e371 = x;
                    let _e372 = c_6;
                    param_29 = _e372;
                    let _e373 = cur_2;
                    param_30 = _e373;
                    let _e374 = lift_2;
                    param_31 = _e374;
                    let _e375 = swapPos((&param_29), (&param_30), (&param_31));
                    let _e376 = cell;
                    away = (_e371 - (_e375 * _e376));
                    let _e379 = away;
                    let _e380 = sc;
                    q = (_e379 / vec2(_e380));
                    let _e383 = q;
                    param_32 = _e383;
                    let _e384 = hb;
                    param_33 = _e384;
                    let _e385 = rad;
                    param_34 = _e385;
                    let _e386 = boxDist((&param_32), (&param_33), (&param_34));
                    let _e388 = sc;
                    e_2 = (-(_e386) * _e388);
                    let _e390 = away;
                    let _e391 = light;
                    let _e392 = g;
                    let _e395 = cell[0u];
                    let _e397 = cell[1u];
                    let _e400 = up_1;
                    d_2 = (_e390 - (_e391 * (((0.15f * _e392) / min(_e395, _e397)) + (0.06f * _e400))));
                    let _e405 = g;
                    let _e408 = up_1;
                    let _e411 = cell[0u];
                    let _e413 = cell[1u];
                    blur = ((0.003f + (0.25f * _e405)) + ((0.04f * _e408) * min(_e411, _e413)));
                    let _e417 = hb;
                    let _e418 = sc;
                    let _e420 = d_2;
                    param_35 = _e420;
                    param_36 = (_e417 * _e418);
                    let _e421 = rad;
                    param_37 = _e421;
                    let _e422 = boxDist((&param_35), (&param_36), (&param_37));
                    sdist = _e422;
                    let _e423 = lift_2;
                    let _e424 = blur;
                    let _e426 = blur;
                    let _e427 = sdist;
                    let _e430 = up_1;
                    cs = vec2<f32>(_e423, ((1f - smoothstep(-(_e424), _e426, _e427)) * (0.75f - (0.25f * _e430))));
                    let _e435 = sh0_;
                    let _e437 = cs[1u];
                    sh0_ = max(_e435, _e437);
                    let _e440 = cs[1u];
                    if (_e440 > 0f) {
                        let _e442 = cs;
                        param_38 = _e442;
                        let _e443 = h1_;
                        param_39 = _e443;
                        let _e444 = above((&param_38), (&param_39));
                        if _e444 {
                            let _e445 = h2_;
                            h3_ = _e445;
                            let _e446 = h1_;
                            h2_ = _e446;
                            let _e447 = cs;
                            h1_ = _e447;
                        } else {
                            let _e448 = cs;
                            param_40 = _e448;
                            let _e449 = h2_;
                            param_41 = _e449;
                            let _e450 = above((&param_40), (&param_41));
                            if _e450 {
                                let _e451 = h2_;
                                h3_ = _e451;
                                let _e452 = cs;
                                h2_ = _e452;
                            } else {
                                let _e453 = cs;
                                param_42 = _e453;
                                let _e454 = h3_;
                                param_43 = _e454;
                                let _e455 = above((&param_42), (&param_43));
                                if _e455 {
                                    let _e456 = cs;
                                    h3_ = _e456;
                                }
                            }
                        }
                    }
                    let _e457 = e_2;
                    cov = clamp(((_e457 / 0.0015f) + 0.5f), 0f, 1f);
                    let _e461 = lift_2;
                    let _e462 = cov;
                    z_1 = (_e461 + (0.001f * _e462));
                    let _e465 = cov;
                    let _e467 = z_1;
                    let _e468 = z2_;
                    if ((_e465 <= 0f) || (_e467 <= _e468)) {
                        continue;
                    }
                    let _e471 = c_6;
                    s = _e471;
                    let _e472 = c_6;
                    h_1 = _e472;
                    before = 0f;
                    after = 0f;
                    k_3 = 3i;
                    loop {
                        let _e473 = k_3;
                        if (_e473 >= 0i) {
                            let _e475 = k_3;
                            let _e478 = cur_2[0u];
                            if (f32(_e475) < _e478) {
                                let _e480 = k_3;
                                let _e482 = s;
                                param_44 = _e482;
                                param_45 = f32(_e480);
                                let _e483 = n_3;
                                param_46 = _e483;
                                let _e484 = partner((&param_44), (&param_45), (&param_46));
                                b_6 = _e484;
                                let _e485 = b_6;
                                param_47 = _e485;
                                let _e486 = s;
                                param_48 = _e486;
                                let _e487 = differ((&param_47), (&param_48));
                                if _e487 {
                                    let _e488 = before;
                                    before = (_e488 + 1f);
                                }
                                let _e490 = b_6;
                                s = _e490;
                            }
                            continue;
                        } else {
                            break;
                        }
                        continuing {
                            let _e491 = k_3;
                            k_3 = (_e491 - 1i);
                        }
                    }
                    k_4 = 0i;
                    loop {
                        let _e493 = k_4;
                        if (_e493 < 4i) {
                            let _e495 = k_4;
                            let _e498 = cur_2[0u];
                            if (f32(_e495) >= _e498) {
                                let _e500 = k_4;
                                let _e502 = h_1;
                                param_49 = _e502;
                                param_50 = f32(_e500);
                                let _e503 = n_3;
                                param_51 = _e503;
                                let _e504 = partner((&param_49), (&param_50), (&param_51));
                                b_7 = _e504;
                                let _e505 = b_7;
                                param_52 = _e505;
                                let _e506 = h_1;
                                param_53 = _e506;
                                let _e507 = differ((&param_52), (&param_53));
                                if _e507 {
                                    let _e508 = after;
                                    after = (_e508 + 1f);
                                }
                                let _e510 = b_7;
                                h_1 = _e510;
                            }
                            continue;
                        } else {
                            break;
                        }
                        continuing {
                            let _e511 = k_4;
                            k_4 = (_e511 + 1i);
                        }
                    }
                    let _e513 = h_1;
                    param_54 = (_e513 + vec2(21.3f));
                    let _e516 = hash12((&param_54));
                    let _e517 = before;
                    let _e518 = after;
                    turn = floor((_e516 * (_e517 + _e518)));
                    let _e522 = before;
                    let _e523 = after;
                    if ((_e522 + _e523) < 0.5f) {
                        let _e527 = uniforms.progress;
                        local_11 = smoothstep(0.7f, 0.93f, _e527);
                    } else {
                        let _e529 = before;
                        let _e530 = turn;
                        if (_e529 > _e530) {
                            local_12 = 1f;
                        } else {
                            let _e532 = before;
                            let _e533 = turn;
                            if (_e532 == _e533) {
                                let _e536 = cur_2[1u];
                                local_13 = smoothstep(0.35f, 0.65f, _e536);
                            } else {
                                local_13 = 0f;
                            }
                            let _e538 = local_13;
                            local_12 = _e538;
                        }
                        let _e539 = local_12;
                        local_11 = _e539;
                    }
                    let _e540 = local_11;
                    w_1 = _e540;
                    let _e541 = q;
                    let _e542 = cell;
                    l = ((_e541 / _e542) + vec2(0.5f));
                    let _e546 = s;
                    let _e547 = l;
                    let _e549 = n_3;
                    let _e550 = ((_e546 + _e547) / _e549);
                    let _e551 = h_1;
                    let _e552 = l;
                    let _e554 = n_3;
                    let _e555 = ((_e551 + _e552) / _e554);
                    src_1 = vec4<f32>(_e550.x, _e550.y, _e555.x, _e555.y);
                    let _e561 = z_1;
                    let _e562 = z1_;
                    if (_e561 > _e562) {
                        let _e564 = z1_;
                        z2_ = _e564;
                        let _e565 = m1_;
                        m2_ = _e565;
                        let _e566 = l1_;
                        l2_ = _e566;
                        let _e567 = w1_;
                        w2_ = _e567;
                        let _e568 = e1_;
                        e2_ = _e568;
                        let _e569 = s1_;
                        s2_ = _e569;
                        let _e570 = z_1;
                        z1_ = _e570;
                        let _e571 = cov;
                        m1_ = _e571;
                        let _e572 = lift_2;
                        l1_ = _e572;
                        let _e573 = w_1;
                        w1_ = _e573;
                        let _e574 = e_2;
                        e1_ = _e574;
                        let _e575 = src_1;
                        s1_ = _e575;
                    } else {
                        let _e576 = z_1;
                        z2_ = _e576;
                        let _e577 = cov;
                        m2_ = _e577;
                        let _e578 = lift_2;
                        l2_ = _e578;
                        let _e579 = w_1;
                        w2_ = _e579;
                        let _e580 = e_2;
                        e2_ = _e580;
                        let _e581 = src_1;
                        s2_ = _e581;
                    }
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e582 = i_1;
                    i_1 = (_e582 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e584 = j;
            j = (_e584 + 1i);
        }
    }
    let _e586 = h1_;
    param_55 = _e586;
    let _e587 = z1_;
    param_56 = _e587;
    let _e588 = shadowOn((&param_55), (&param_56));
    sh1_ = _e588;
    let _e589 = h1_;
    param_57 = _e589;
    let _e590 = z2_;
    param_58 = _e590;
    let _e591 = shadowOn((&param_57), (&param_58));
    sh2_ = _e591;
    let _e592 = sh1_;
    let _e593 = h2_;
    param_59 = _e593;
    let _e594 = z1_;
    param_60 = _e594;
    let _e595 = shadowOn((&param_59), (&param_60));
    let _e596 = h3_;
    param_61 = _e596;
    let _e597 = z1_;
    param_62 = _e597;
    let _e598 = shadowOn((&param_61), (&param_62));
    sh1_ = max(_e592, max(_e595, _e598));
    let _e601 = sh2_;
    let _e602 = h2_;
    param_63 = _e602;
    let _e603 = z2_;
    param_64 = _e603;
    let _e604 = shadowOn((&param_63), (&param_64));
    let _e605 = h3_;
    param_65 = _e605;
    let _e606 = z2_;
    param_66 = _e606;
    let _e607 = shadowOn((&param_65), (&param_66));
    sh2_ = max(_e601, max(_e604, _e607));
    let _e611 = uniforms.shadow;
    k_5 = clamp(_e611, 0f, 1f);
    let _e614 = uniforms.tray;
    let _e616 = k_5;
    let _e617 = sh0_;
    let _e620 = (_e614.xyz * (1f - (_e616 * _e617)));
    let _e623 = uniforms.tray[3u];
    col = vec4<f32>(_e620.x, _e620.y, _e620.z, _e623);
    let _e628 = m2_;
    let _e630 = m1_;
    if ((_e628 > 0f) && (_e630 < 1f)) {
        let _e633 = col;
        let _e634 = k_5;
        let _e635 = sh2_;
        let _e637 = s2_;
        param_67 = _e637;
        let _e638 = w2_;
        param_68 = _e638;
        let _e639 = l2_;
        param_69 = _e639;
        let _e640 = e2_;
        param_70 = _e640;
        param_71 = (_e634 * _e635);
        let _e641 = tileColor((&param_67), (&param_68), (&param_69), (&param_70), (&param_71));
        let _e642 = m2_;
        col = mix(_e633, _e641, vec4(_e642));
    }
    let _e645 = m1_;
    if (_e645 > 0f) {
        let _e647 = col;
        let _e648 = k_5;
        let _e649 = sh1_;
        let _e651 = s1_;
        param_72 = _e651;
        let _e652 = w1_;
        param_73 = _e652;
        let _e653 = l1_;
        param_74 = _e653;
        let _e654 = e1_;
        param_75 = _e654;
        param_76 = (_e648 * _e649);
        let _e655 = tileColor((&param_72), (&param_73), (&param_74), (&param_75), (&param_76));
        let _e656 = m1_;
        col = mix(_e647, _e655, vec4(_e656));
    }
    let _e659 = col;
    return _e659;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.tiles = i32(round(params.tiles));
    uniforms.gap = params.gap;
    uniforms.shadow = params.shadow;
    uniforms.tray = params.tray;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
