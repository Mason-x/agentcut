// Adapted from gl-transitions@3.7.0 (QuadTurn)
struct Params {
    tiles: f32,
    stagger: f32,
    shadow: f32,
    back_color: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    tiles: i32,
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

fn rot(v: ptr<function, vec2<f32>>, a: ptr<function, f32>) -> vec2<f32> {
    var c: f32;
    var s: f32;

    let _e55 = (*a);
    c = cos(_e55);
    let _e57 = (*a);
    s = sin(_e57);
    let _e59 = c;
    let _e61 = (*v)[0u];
    let _e63 = s;
    let _e65 = (*v)[1u];
    let _e68 = s;
    let _e70 = (*v)[0u];
    let _e72 = c;
    let _e74 = (*v)[1u];
    return vec2<f32>(((_e59 * _e61) - (_e63 * _e65)), ((_e68 * _e70) + (_e72 * _e74)));
}

fn dirOf(i: ptr<function, f32>) -> f32 {
    let _e52 = (*i);
    return select(-1f, 1f, (_e52 < 2.5f));
}

fn inside(lo: ptr<function, vec2<f32>>, size: ptr<function, f32>, dims: ptr<function, vec2<f32>>) -> bool {
    var phi_185_: bool;

    let _e54 = (*lo);
    let _e56 = all((_e54 >= vec2<f32>(0f, 0f)));
    phi_185_ = _e56;
    if _e56 {
        let _e57 = (*lo);
        let _e58 = (*size);
        let _e61 = (*dims);
        phi_185_ = all(((_e57 + vec2(_e58)) <= _e61));
    }
    let _e65 = phi_185_;
    return _e65;
}

fn offsetOf(i_1: ptr<function, f32>) -> f32 {
    var local: f32;

    let _e53 = (*i_1);
    if (_e53 < 2.5f) {
        let _e55 = (*i_1);
        local = _e55;
    } else {
        let _e56 = (*i_1);
        local = (4f - _e56);
    }
    let _e58 = local;
    return (_e58 - (floor((_e58 / 2f)) * 2f));
}

fn turn(p: ptr<function, vec2<f32>>, i_2: ptr<function, f32>, way: ptr<function, f32>, dims_1: ptr<function, vec2<f32>>) -> vec2<f32> {
    var o: f32;
    var param: f32;
    var lo_1: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: f32;
    var param_3: vec2<f32>;
    var c_1: vec2<f32>;
    var param_4: f32;
    var param_5: vec2<f32>;
    var param_6: f32;

    let _e65 = (*i_2);
    param = _e65;
    let _e66 = offsetOf((&param));
    o = _e66;
    let _e67 = o;
    let _e68 = (*p);
    let _e69 = o;
    lo_1 = (vec2(_e67) + (floor(((_e68 - vec2(_e69)) / vec2(2f))) * 2f));
    let _e78 = lo_1;
    param_1 = _e78;
    param_2 = 2f;
    let _e79 = (*dims_1);
    param_3 = _e79;
    let _e80 = inside((&param_1), (&param_2), (&param_3));
    if !(_e80) {
        let _e82 = (*p);
        return _e82;
    }
    let _e83 = lo_1;
    c_1 = (_e83 + vec2(1f));
    let _e86 = c_1;
    let _e87 = (*p);
    let _e88 = c_1;
    let _e90 = (*way);
    let _e91 = (*i_2);
    param_4 = _e91;
    let _e92 = dirOf((&param_4));
    param_5 = (_e87 - _e88);
    param_6 = (((_e90 * _e92) * 0.5f) * 3.1415927f);
    let _e96 = rot((&param_5), (&param_6));
    return (_e86 + _e96);
}

fn layer(Q: ptr<function, vec2<f32>>, a_1: ptr<function, f32>, flip: ptr<function, bool>, beat: ptr<function, f32>, dims_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var incoming: bool;
    var local_1: bool;
    var H: vec2<f32>;
    var i_3: i32;
    var param_7: vec2<f32>;
    var param_8: f32;
    var param_9: f32;
    var param_10: vec2<f32>;
    var i_4: i32;
    var param_11: vec2<f32>;
    var param_12: f32;
    var param_13: f32;
    var param_14: vec2<f32>;
    var st: vec2<f32>;
    var col: vec4<f32>;
    var local_2: vec4<f32>;
    var param_15: vec2<f32>;
    var param_16: vec2<f32>;
    var env: f32;
    var tf: vec2<f32>;
    var seam: f32;
    var light: f32;
    var sa: f32;
    var ca: f32;

    let _e80 = (*flip);
    if _e80 {
        let _e81 = (*a_1);
        local_1 = (cos(_e81) < 0f);
    } else {
        let _e84 = (*beat);
        local_1 = (_e84 > 2.5f);
    }
    let _e86 = local_1;
    incoming = _e86;
    let _e87 = (*Q);
    H = _e87;
    let _e88 = incoming;
    if _e88 {
        i_3 = 3i;
        loop {
            let _e89 = i_3;
            if (_e89 < 5i) {
                let _e91 = i_3;
                let _e93 = (*beat);
                if (f32(_e91) >= _e93) {
                    let _e95 = i_3;
                    let _e97 = H;
                    param_7 = _e97;
                    param_8 = f32(_e95);
                    param_9 = 1f;
                    let _e98 = (*dims_2);
                    param_10 = _e98;
                    let _e99 = turn((&param_7), (&param_8), (&param_9), (&param_10));
                    H = _e99;
                }
                continue;
            } else {
                break;
            }
            continuing {
                let _e100 = i_3;
                i_3 = (_e100 + 1i);
            }
        }
    } else {
        i_4 = 1i;
        loop {
            let _e102 = i_4;
            if (_e102 >= 0i) {
                let _e104 = i_4;
                let _e106 = (*beat);
                if (f32(_e104) < _e106) {
                    let _e108 = i_4;
                    let _e110 = H;
                    param_11 = _e110;
                    param_12 = f32(_e108);
                    param_13 = -1f;
                    let _e111 = (*dims_2);
                    param_14 = _e111;
                    let _e112 = turn((&param_11), (&param_12), (&param_13), (&param_14));
                    H = _e112;
                }
                continue;
            } else {
                break;
            }
            continuing {
                let _e113 = i_4;
                i_4 = (_e113 - 1i);
            }
        }
    }
    let _e115 = H;
    let _e116 = (*dims_2);
    st = clamp((_e115 / _e116), vec2(0f), vec2(1f));
    let _e121 = incoming;
    if _e121 {
        let _e122 = st;
        param_15 = _e122;
        let _e123 = getToColor((&param_15));
        local_2 = _e123;
    } else {
        let _e124 = st;
        param_16 = _e124;
        let _e125 = getFromColor((&param_16));
        local_2 = _e125;
    }
    let _e126 = local_2;
    col = _e126;
    let _e128 = uniforms.progress;
    env = sin((3.1415927f * clamp(_e128, 0f, 1f)));
    let _e132 = (*Q);
    tf = abs((fract(_e132) - vec2(0.5f)));
    let _e138 = tf[0u];
    let _e140 = tf[1u];
    let _e143 = env;
    seam = (smoothstep(0.485f, 0.5f, max(_e138, _e140)) * _e143);
    light = 1f;
    let _e145 = (*flip);
    if _e145 {
        let _e146 = (*a_1);
        sa = sin(_e146);
        let _e148 = (*a_1);
        ca = cos(_e148);
        let _e150 = sa;
        let _e152 = sa;
        let _e155 = ca;
        let _e158 = sa;
        light = ((1f - ((0.5f * _e150) * _e152)) + ((0.2f * abs(_e155)) * _e158));
    }
    let _e161 = seam;
    let _e164 = light;
    let _e166 = col;
    let _e168 = (_e166.xyz * ((1f - (0.5f * _e161)) * _e164));
    col[0u] = _e168.x;
    col[1u] = _e168.y;
    col[2u] = _e168.z;
    let _e175 = col;
    return _e175;
}

fn liftOf(a_2: ptr<function, f32>, flip_1: ptr<function, bool>) -> f32 {
    var local_3: f32;

    let _e54 = (*flip_1);
    if _e54 {
        let _e55 = (*a_2);
        local_3 = sin(_e55);
    } else {
        let _e57 = (*a_2);
        local_3 = sin((2f * _e57));
    }
    let _e60 = local_3;
    return max(_e60, 0f);
}

fn card(P: ptr<function, vec2<f32>>, c_2: ptr<function, vec2<f32>>, a_3: ptr<function, f32>, flip_2: ptr<function, bool>, dir: ptr<function, f32>) -> vec4<f32> {
    var sa_1: f32;
    var ca_1: f32;
    var s_1: f32;
    var d: vec2<f32>;
    var den: f32;
    var local_4: f32;
    var x: f32;
    var y: f32;
    var u0_: f32;
    var u1_: f32;
    var wx: f32;
    var local_5: f32;
    var param_17: f32;
    var param_18: bool;
    var lift: f32;
    var param_19: f32;
    var param_20: bool;
    var s_2: f32;
    var l: vec2<f32>;
    var param_21: vec2<f32>;
    var param_22: f32;

    let _e77 = (*flip_2);
    if _e77 {
        let _e78 = (*a_3);
        sa_1 = sin(_e78);
        let _e80 = (*a_3);
        ca_1 = cos(_e80);
        let _e82 = sa_1;
        s_1 = (1f + (0.2f * _e82));
        let _e85 = (*P);
        let _e86 = (*c_2);
        let _e88 = s_1;
        d = ((_e85 - _e86) / vec2(_e88));
        let _e91 = ca_1;
        let _e94 = d[0u];
        let _e95 = sa_1;
        den = ((3f * _e91) + (_e94 * _e95));
        let _e98 = den;
        if (abs(_e98) < 0.00001f) {
            let _e101 = den;
            local_4 = select(0.00001f, -0.00001f, (_e101 < 0f));
        } else {
            let _e104 = den;
            local_4 = _e104;
        }
        let _e105 = local_4;
        den = _e105;
        let _e107 = d[0u];
        let _e109 = den;
        x = clamp(((_e107 * 3f) / _e109), -0.5f, 0.5f);
        let _e113 = d[1u];
        let _e114 = x;
        let _e115 = sa_1;
        y = ((_e113 * (3f - (_e114 * _e115))) / 3f);
        let _e120 = ca_1;
        let _e123 = sa_1;
        u0_ = (((-0.5f * _e120) * 3f) / (3f + (0.5f * _e123)));
        let _e127 = ca_1;
        let _e130 = sa_1;
        u1_ = (((0.5f * _e127) * 3f) / (3f - (0.5f * _e130)));
        let _e135 = d[0u];
        let _e136 = u0_;
        let _e137 = u1_;
        let _e140 = u0_;
        let _e141 = u1_;
        let _e144 = d[0u];
        wx = min((_e135 - min(_e136, _e137)), (max(_e140, _e141) - _e144));
        let _e147 = ca_1;
        if (_e147 < 0f) {
            let _e149 = x;
            local_5 = -(_e149);
        } else {
            let _e151 = x;
            local_5 = _e151;
        }
        let _e152 = local_5;
        let _e153 = y;
        let _e154 = (*a_3);
        param_17 = _e154;
        param_18 = true;
        let _e155 = liftOf((&param_17), (&param_18));
        let _e156 = s_1;
        let _e157 = wx;
        let _e158 = y;
        return vec4<f32>(_e152, _e153, _e155, (_e156 * min(_e157, (0.5f - abs(_e158)))));
    }
    let _e164 = (*a_3);
    param_19 = _e164;
    param_20 = false;
    let _e165 = liftOf((&param_19), (&param_20));
    lift = _e165;
    let _e166 = lift;
    s_2 = (1f + (0.06f * _e166));
    let _e169 = (*P);
    let _e170 = (*c_2);
    let _e172 = (*dir);
    let _e174 = (*a_3);
    param_21 = (_e169 - _e170);
    param_22 = (-(_e172) * _e174);
    let _e176 = rot((&param_21), (&param_22));
    let _e177 = s_2;
    l = (_e176 / vec2(_e177));
    let _e180 = l;
    let _e181 = lift;
    let _e182 = s_2;
    let _e184 = l[0u];
    let _e187 = l[1u];
    return vec4<f32>(_e180.x, _e180.y, _e181, (_e182 * (1f - max(abs(_e184), abs(_e187)))));
}

fn smooth3(f: ptr<function, f32>) -> f32 {
    let _e52 = (*f);
    let _e53 = (*f);
    let _e55 = (*f);
    return ((_e52 * _e53) * (3f - (2f * _e55)));
}

fn turnAngle(f_1: ptr<function, f32>, c_3: ptr<function, vec2<f32>>, o_1: ptr<function, f32>, dims_3: ptr<function, vec2<f32>>) -> f32 {
    var last: vec2<f32>;
    var k: f32;
    var d_1: f32;
    var param_23: f32;

    let _e59 = (*o_1);
    let _e60 = (*dims_3);
    let _e61 = (*o_1);
    last = ((vec2(_e59) + (floor(((_e60 - vec2(_e61)) / vec2(2f))) * 2f)) - vec2(1f));
    let _e73 = (*c_3)[0u];
    let _e75 = (*c_3)[1u];
    let _e78 = (*o_1);
    k = ((_e73 + (0.3f * _e75)) - (1.3f * (_e78 + 1f)));
    let _e83 = uniforms.stagger;
    let _e84 = k;
    let _e87 = last[0u];
    let _e89 = last[1u];
    let _e92 = (*o_1);
    d_1 = ((_e83 * _e84) / max(((_e87 + (0.3f * _e89)) - (1.3f * (_e92 + 1f))), 1f));
    let _e98 = (*f_1);
    let _e99 = d_1;
    let _e102 = uniforms.stagger;
    param_23 = clamp(((_e98 - _e99) / (1f - _e102)), 0f, 1f);
    let _e106 = smooth3((&param_23));
    return (1.5707964f * _e106);
}

fn flipAngle(f_2: ptr<function, f32>, c_4: ptr<function, vec2<f32>>, dims_4: ptr<function, vec2<f32>>) -> f32 {
    var d_2: f32;
    var param_24: f32;
    var param_25: f32;

    let _e58 = (*c_4)[0u];
    let _e60 = (*c_4)[1u];
    let _e65 = (*dims_4)[0u];
    let _e67 = (*dims_4)[1u];
    d_2 = ((0.8f * ((_e58 + _e60) - 1f)) / max(((_e65 + _e67) - 2f), 1f));
    let _e72 = (*f_2);
    let _e73 = d_2;
    param_24 = clamp(((_e72 - _e73) / 0.2f), 0f, 1f);
    let _e77 = smooth3((&param_24));
    param_25 = _e77;
    let _e78 = smooth3((&param_25));
    return (3.1415927f * _e78);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var n: f32;
    var dims_5: vec2<f32>;
    var local_6: vec2<f32>;
    var P_1: vec2<f32>;
    var t: f32;
    var beat_1: f32;
    var local_7: f32;
    var local_8: f32;
    var start: f32;
    var local_9: f32;
    var flip_3: bool;
    var f_3: f32;
    var size_1: f32;
    var org: vec2<f32>;
    var local_10: f32;
    var param_26: f32;
    var b0_: vec2<f32>;
    var dir_1: f32;
    var param_27: f32;
    var q1_: vec2<f32>;
    var q2_: vec2<f32>;
    var a1_: f32;
    var a2_: f32;
    var lift1_: f32;
    var lift2_: f32;
    var cov1_: f32;
    var cov2_: f32;
    var j: i32;
    var lo_2: vec2<f32>;
    var param_28: vec2<f32>;
    var param_29: f32;
    var param_30: vec2<f32>;
    var c_5: vec2<f32>;
    var a_4: f32;
    var local_11: f32;
    var param_31: f32;
    var param_32: vec2<f32>;
    var param_33: vec2<f32>;
    var param_34: f32;
    var param_35: vec2<f32>;
    var param_36: f32;
    var param_37: vec2<f32>;
    var k_1: vec4<f32>;
    var param_38: vec2<f32>;
    var param_39: vec2<f32>;
    var param_40: f32;
    var param_41: bool;
    var param_42: f32;
    var cov: f32;
    var local_12: f32;
    var param_43: vec2<f32>;
    var param_44: f32;
    var param_45: vec2<f32>;
    var shade: f32;
    var j_1: i32;
    var lo_3: vec2<f32>;
    var param_46: vec2<f32>;
    var param_47: f32;
    var param_48: vec2<f32>;
    var c_6: vec2<f32>;
    var a_5: f32;
    var local_13: f32;
    var param_49: f32;
    var param_50: vec2<f32>;
    var param_51: vec2<f32>;
    var param_52: f32;
    var param_53: vec2<f32>;
    var param_54: f32;
    var param_55: vec2<f32>;
    var lift_1: f32;
    var param_56: f32;
    var param_57: bool;
    var k_2: vec4<f32>;
    var param_58: vec2<f32>;
    var param_59: vec2<f32>;
    var param_60: f32;
    var param_61: bool;
    var param_62: f32;
    var col_1: vec4<f32>;
    var local_14: vec4<f32>;
    var param_63: vec2<f32>;
    var param_64: f32;
    var param_65: bool;
    var param_66: f32;
    var param_67: vec2<f32>;
    var param_68: vec2<f32>;
    var param_69: f32;
    var param_70: bool;
    var param_71: f32;
    var param_72: vec2<f32>;
    var param_73: vec2<f32>;
    var param_74: f32;
    var param_75: bool;
    var param_76: f32;
    var param_77: vec2<f32>;
    var phi_936_: bool;

    let _e148 = uniforms.tiles;
    n = f32(_e148);
    let _e151 = uniforms.ratio;
    if (_e151 >= 1f) {
        let _e153 = n;
        let _e155 = uniforms.ratio;
        let _e159 = n;
        local_6 = vec2<f32>(floor(((_e153 * _e155) + 0.5f)), _e159);
    } else {
        let _e161 = n;
        let _e162 = n;
        let _e164 = uniforms.ratio;
        local_6 = vec2<f32>(_e161, floor(((_e162 / _e164) + 0.5f)));
    }
    let _e169 = local_6;
    dims_5 = _e169;
    let _e170 = (*uv_2);
    let _e171 = dims_5;
    P_1 = (_e170 * _e171);
    let _e174 = uniforms.progress;
    t = (_e174 * 5.3f);
    let _e176 = t;
    if (_e176 < 2f) {
        let _e178 = t;
        local_7 = floor(_e178);
    } else {
        let _e180 = t;
        if (_e180 < 3.3f) {
            local_8 = 2f;
        } else {
            let _e182 = t;
            local_8 = min((floor((_e182 - 1.3f)) + 1f), 4f);
        }
        let _e187 = local_8;
        local_7 = _e187;
    }
    let _e188 = local_7;
    beat_1 = _e188;
    let _e189 = beat_1;
    if (_e189 < 2.5f) {
        let _e191 = beat_1;
        local_9 = _e191;
    } else {
        let _e192 = beat_1;
        local_9 = ((_e192 - 1f) + 1.3f);
    }
    let _e195 = local_9;
    start = _e195;
    let _e196 = beat_1;
    flip_3 = (_e196 == 2f);
    let _e198 = t;
    let _e199 = start;
    let _e201 = flip_3;
    f_3 = clamp(((_e198 - _e199) / select(1f, 1.3f, _e201)), 0f, 1f);
    let _e205 = flip_3;
    size_1 = select(2f, 1f, _e205);
    let _e207 = flip_3;
    if _e207 {
        local_10 = 0f;
    } else {
        let _e208 = beat_1;
        param_26 = _e208;
        let _e209 = offsetOf((&param_26));
        local_10 = _e209;
    }
    let _e210 = local_10;
    org = vec2(_e210);
    let _e212 = P_1;
    let _e213 = org;
    let _e215 = size_1;
    b0_ = floor(((_e212 - _e213) / vec2(_e215)));
    let _e219 = beat_1;
    param_27 = _e219;
    let _e220 = dirOf((&param_27));
    dir_1 = _e220;
    let _e221 = P_1;
    q1_ = _e221;
    let _e222 = P_1;
    q2_ = _e222;
    a1_ = 0f;
    a2_ = 0f;
    lift1_ = -1f;
    lift2_ = -1f;
    cov1_ = 0f;
    cov2_ = 0f;
    j = 0i;
    loop {
        let _e223 = j;
        if (_e223 < 9i) {
            let _e225 = org;
            let _e226 = size_1;
            let _e227 = b0_;
            let _e228 = j;
            let _e229 = f32(_e228);
            let _e234 = j;
            lo_2 = (_e225 + (((_e227 + vec2<f32>((_e229 - (floor((_e229 / 3f)) * 3f)), floor((f32(_e234) / 3f)))) - vec2(1f)) * _e226));
            let _e244 = lo_2;
            param_28 = _e244;
            let _e245 = size_1;
            param_29 = _e245;
            let _e246 = dims_5;
            param_30 = _e246;
            let _e247 = inside((&param_28), (&param_29), (&param_30));
            if _e247 {
                let _e248 = lo_2;
                let _e249 = size_1;
                c_5 = (_e248 + vec2((0.5f * _e249)));
                let _e253 = flip_3;
                if _e253 {
                    let _e254 = f_3;
                    param_31 = _e254;
                    let _e255 = c_5;
                    param_32 = _e255;
                    let _e256 = dims_5;
                    param_33 = _e256;
                    let _e257 = flipAngle((&param_31), (&param_32), (&param_33));
                    local_11 = _e257;
                } else {
                    let _e258 = f_3;
                    param_34 = _e258;
                    let _e259 = c_5;
                    param_35 = _e259;
                    let _e261 = org[0u];
                    param_36 = _e261;
                    let _e262 = dims_5;
                    param_37 = _e262;
                    let _e263 = turnAngle((&param_34), (&param_35), (&param_36), (&param_37));
                    local_11 = _e263;
                }
                let _e264 = local_11;
                a_4 = _e264;
                let _e265 = P_1;
                param_38 = _e265;
                let _e266 = c_5;
                param_39 = _e266;
                let _e267 = a_4;
                param_40 = _e267;
                let _e268 = flip_3;
                param_41 = _e268;
                let _e269 = dir_1;
                param_42 = _e269;
                let _e270 = card((&param_38), (&param_39), (&param_40), (&param_41), (&param_42));
                k_1 = _e270;
                let _e272 = k_1[3u];
                if (_e272 >= 0f) {
                    let _e275 = k_1[2u];
                    if (_e275 > 0.001f) {
                        let _e278 = k_1[3u];
                        local_12 = clamp((_e278 / 0.015f), 0f, 1f);
                    } else {
                        local_12 = 1f;
                    }
                    let _e281 = local_12;
                    cov = _e281;
                    let _e283 = k_1[2u];
                    let _e284 = lift1_;
                    if (_e283 > _e284) {
                        let _e286 = q1_;
                        q2_ = _e286;
                        let _e287 = a1_;
                        a2_ = _e287;
                        let _e288 = lift1_;
                        lift2_ = _e288;
                        let _e289 = cov1_;
                        cov2_ = _e289;
                        let _e290 = c_5;
                        let _e291 = k_1;
                        q1_ = (_e290 + _e291.xy);
                        let _e294 = a_4;
                        a1_ = _e294;
                        let _e296 = k_1[2u];
                        lift1_ = _e296;
                        let _e297 = cov;
                        cov1_ = _e297;
                    } else {
                        let _e299 = k_1[2u];
                        let _e300 = lift2_;
                        if (_e299 > _e300) {
                            let _e302 = c_5;
                            let _e303 = k_1;
                            q2_ = (_e302 + _e303.xy);
                            let _e306 = a_4;
                            a2_ = _e306;
                            let _e308 = k_1[2u];
                            lift2_ = _e308;
                            let _e309 = cov;
                            cov2_ = _e309;
                        }
                    }
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e310 = j;
            j = (_e310 + 1i);
        }
    }
    let _e312 = flip_3;
    let _e313 = !(_e312);
    phi_936_ = _e313;
    if _e313 {
        let _e314 = org;
        let _e315 = b0_;
        param_43 = (_e314 + (_e315 * 2f));
        param_44 = 2f;
        let _e318 = dims_5;
        param_45 = _e318;
        let _e319 = inside((&param_43), (&param_44), (&param_45));
        phi_936_ = !(_e319);
    }
    let _e322 = phi_936_;
    if _e322 {
        let _e323 = lift1_;
        if (_e323 < 0f) {
            let _e325 = P_1;
            q1_ = _e325;
            a1_ = 0f;
            lift1_ = 0f;
            cov1_ = 1f;
        } else {
            let _e326 = lift2_;
            if (_e326 < 0f) {
                let _e328 = P_1;
                q2_ = _e328;
                a2_ = 0f;
                lift2_ = 0f;
                cov2_ = 1f;
            }
        }
    }
    shade = 0f;
    j_1 = 0i;
    loop {
        let _e329 = j_1;
        if (_e329 < 9i) {
            let _e331 = org;
            let _e332 = size_1;
            let _e333 = b0_;
            let _e334 = j_1;
            let _e335 = f32(_e334);
            let _e340 = j_1;
            lo_3 = (_e331 + (((_e333 + vec2<f32>((_e335 - (floor((_e335 / 3f)) * 3f)), floor((f32(_e340) / 3f)))) - vec2(1f)) * _e332));
            let _e350 = lo_3;
            param_46 = _e350;
            let _e351 = size_1;
            param_47 = _e351;
            let _e352 = dims_5;
            param_48 = _e352;
            let _e353 = inside((&param_46), (&param_47), (&param_48));
            if _e353 {
                let _e354 = lo_3;
                let _e355 = size_1;
                c_6 = (_e354 + vec2((0.5f * _e355)));
                let _e359 = flip_3;
                if _e359 {
                    let _e360 = f_3;
                    param_49 = _e360;
                    let _e361 = c_6;
                    param_50 = _e361;
                    let _e362 = dims_5;
                    param_51 = _e362;
                    let _e363 = flipAngle((&param_49), (&param_50), (&param_51));
                    local_13 = _e363;
                } else {
                    let _e364 = f_3;
                    param_52 = _e364;
                    let _e365 = c_6;
                    param_53 = _e365;
                    let _e367 = org[0u];
                    param_54 = _e367;
                    let _e368 = dims_5;
                    param_55 = _e368;
                    let _e369 = turnAngle((&param_52), (&param_53), (&param_54), (&param_55));
                    local_13 = _e369;
                }
                let _e370 = local_13;
                a_5 = _e370;
                let _e371 = a_5;
                param_56 = _e371;
                let _e372 = flip_3;
                param_57 = _e372;
                let _e373 = liftOf((&param_56), (&param_57));
                lift_1 = _e373;
                let _e374 = lift_1;
                let _e375 = lift1_;
                if (_e374 > (_e375 + 0.01f)) {
                    let _e378 = P_1;
                    let _e379 = lift_1;
                    param_58 = (_e378 - (vec2<f32>(0.1f, -0.14f) * _e379));
                    let _e382 = c_6;
                    param_59 = _e382;
                    let _e383 = a_5;
                    param_60 = _e383;
                    let _e384 = flip_3;
                    param_61 = _e384;
                    let _e385 = dir_1;
                    param_62 = _e385;
                    let _e386 = card((&param_58), (&param_59), (&param_60), (&param_61), (&param_62));
                    k_2 = _e386;
                    let _e387 = shade;
                    let _e388 = lift_1;
                    let _e389 = lift1_;
                    let _e392 = flip_3;
                    let _e395 = k_2[3u];
                    shade = max(_e387, ((_e388 - max(_e389, 0f)) * smoothstep(select(-0.25f, -0.08f, _e392), 0.04f, _e395)));
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e399 = j_1;
            j_1 = (_e399 + 1i);
        }
    }
    let _e401 = flip_3;
    if _e401 {
        let _e402 = P_1;
        param_63 = _e402;
        param_64 = 3.1415927f;
        param_65 = true;
        let _e403 = beat_1;
        param_66 = _e403;
        let _e404 = dims_5;
        param_67 = _e404;
        let _e405 = layer((&param_63), (&param_64), (&param_65), (&param_66), (&param_67));
        local_14 = _e405;
    } else {
        let _e407 = uniforms.backColor;
        local_14 = _e407;
    }
    let _e408 = local_14;
    col_1 = _e408;
    let _e409 = lift2_;
    if (_e409 >= 0f) {
        let _e411 = col_1;
        let _e412 = q2_;
        param_68 = _e412;
        let _e413 = a2_;
        param_69 = _e413;
        let _e414 = flip_3;
        param_70 = _e414;
        let _e415 = beat_1;
        param_71 = _e415;
        let _e416 = dims_5;
        param_72 = _e416;
        let _e417 = layer((&param_68), (&param_69), (&param_70), (&param_71), (&param_72));
        let _e418 = cov2_;
        col_1 = mix(_e411, _e417, vec4(_e418));
    }
    let _e421 = lift1_;
    if (_e421 >= 0f) {
        let _e423 = col_1;
        let _e424 = q1_;
        param_73 = _e424;
        let _e425 = a1_;
        param_74 = _e425;
        let _e426 = flip_3;
        param_75 = _e426;
        let _e427 = beat_1;
        param_76 = _e427;
        let _e428 = dims_5;
        param_77 = _e428;
        let _e429 = layer((&param_73), (&param_74), (&param_75), (&param_76), (&param_77));
        let _e430 = cov1_;
        col_1 = mix(_e423, _e429, vec4(_e430));
    }
    let _e434 = uniforms.shadow;
    let _e436 = shade;
    let _e439 = col_1;
    let _e441 = (_e439.xyz * (1f - ((_e434 * 0.7f) * _e436)));
    col_1[0u] = _e441.x;
    col_1[1u] = _e441.y;
    col_1[2u] = _e441.z;
    let _e448 = col_1;
    return _e448;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.tiles = i32(round(params.tiles));
    uniforms.stagger = params.stagger;
    uniforms.shadow = params.shadow;
    uniforms.backColor = params.back_color;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
