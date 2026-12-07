// Adapted from gl-transitions@3.7.0 (OutlineCrumble)
struct Params {
    cells: f32,
    follow: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    cells: f32,
    follow: f32,
}

var<private> uniforms: GlUniforms;


fn hash22(p: ptr<function, vec2<f32>>) -> vec2<f32> {
    var p3_: vec3<f32>;

    let _e53 = (*p);
    p3_ = fract((_e53.xyx * vec3<f32>(0.1031f, 0.103f, 0.0973f)));
    let _e57 = p3_;
    let _e58 = p3_;
    let _e63 = p3_;
    p3_ = (_e63 + vec3(dot(_e57, (_e58.yzx + vec3(33.33f)))));
    let _e66 = p3_;
    let _e68 = p3_;
    let _e71 = p3_;
    return fract(((_e66.xx + _e68.yz) * _e71.zy));
}

fn seedOf(c: ptr<function, vec2<f32>>) -> vec2<f32> {
    var param: vec2<f32>;

    let _e53 = (*c);
    let _e56 = (*c);
    param = _e56;
    let _e57 = hash22((&param));
    return ((_e53 + vec2(0.5f)) + ((_e57 - vec2(0.5f)) * 0.6f));
}

fn mayOwn(q: ptr<function, vec2<f32>>, c_1: ptr<function, vec2<f32>>) -> bool {
    var base: vec2<f32>;
    var dmin: f32;
    var j: i32;
    var i: i32;
    var dq: vec2<f32>;
    var param_1: vec2<f32>;
    var dc: vec2<f32>;
    var param_2: vec2<f32>;
    var phi_350_: bool;

    let _e61 = (*q);
    base = floor(_e61);
    let _e64 = (*c_1)[0u];
    let _e66 = base[0u];
    let _e69 = (abs((_e64 - _e66)) > 1f);
    phi_350_ = _e69;
    if !(_e69) {
        let _e72 = (*c_1)[1u];
        let _e74 = base[1u];
        phi_350_ = (abs((_e72 - _e74)) > 1f);
    }
    let _e79 = phi_350_;
    if _e79 {
        return false;
    }
    dmin = 1000000000f;
    j = -1i;
    loop {
        let _e80 = j;
        if (_e80 <= 1i) {
            i = -1i;
            loop {
                let _e82 = i;
                if (_e82 <= 1i) {
                    let _e84 = (*q);
                    let _e85 = base;
                    let _e86 = i;
                    let _e88 = j;
                    param_1 = (_e85 + vec2<f32>(f32(_e86), f32(_e88)));
                    let _e92 = seedOf((&param_1));
                    dq = (_e84 - _e92);
                    let _e94 = dmin;
                    let _e95 = dq;
                    let _e96 = dq;
                    dmin = min(_e94, dot(_e95, _e96));
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e99 = i;
                    i = (_e99 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e101 = j;
            j = (_e101 + 1i);
        }
    }
    let _e103 = (*q);
    let _e104 = (*c_1);
    param_2 = _e104;
    let _e105 = seedOf((&param_2));
    dc = (_e103 - _e105);
    let _e107 = dc;
    let _e108 = dc;
    let _e110 = dmin;
    let _e112 = uniforms.follow;
    return (dot(_e107, _e108) <= (_e110 + (_e112 * 0.04f)));
}

fn toUV(q_1: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e53 = (*q_1)[0u];
    let _e55 = uniforms.ratio;
    let _e58 = (*q_1)[1u];
    let _e61 = uniforms.cells;
    return (vec2<f32>((_e53 / _e55), _e58) / vec2(_e61));
}

fn rot(a: ptr<function, f32>) -> mat2x2<f32> {
    let _e52 = (*a);
    let _e54 = (*a);
    let _e57 = (*a);
    let _e59 = (*a);
    return mat2x2<f32>(vec2<f32>(cos(_e52), -(sin(_e54))), vec2<f32>(sin(_e57), cos(_e59)));
}

fn getToColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn localTime(c_2: ptr<function, vec2<f32>>, s: ptr<function, vec2<f32>>) -> f32 {
    var y: f32;
    var d: f32;
    var param_3: vec2<f32>;

    let _e57 = (*s)[1u];
    let _e59 = uniforms.cells;
    y = clamp((_e57 / _e59), 0f, 1f);
    let _e62 = y;
    let _e65 = (*c_2);
    param_3 = (_e65 + vec2(7f));
    let _e68 = hash22((&param_3));
    d = ((0.75f * (1f - _e62)) + (0.25f * _e68.x));
    let _e73 = uniforms.progress;
    let _e75 = d;
    return (((_e73 - 0.2f) - (0.46f * _e75)) / 0.32f);
}

fn getFromColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn soft(q_2: ptr<function, vec2<f32>>, r: ptr<function, f32>) -> vec3<f32> {
    var u: vec2<f32>;
    var param_4: vec2<f32>;
    var ex: vec2<f32>;
    var ey: vec2<f32>;
    var param_5: vec2<f32>;
    var param_6: vec2<f32>;
    var param_7: vec2<f32>;
    var param_8: vec2<f32>;

    let _e61 = (*q_2);
    param_4 = _e61;
    let _e62 = toUV((&param_4));
    u = clamp(_e62, vec2(0f), vec2(1f));
    let _e66 = (*r);
    let _e68 = uniforms.cells;
    let _e70 = uniforms.ratio;
    ex = vec2<f32>((_e66 / (_e68 * _e70)), 0f);
    let _e74 = (*r);
    let _e76 = uniforms.cells;
    ey = vec2<f32>(0f, (_e74 / _e76));
    let _e79 = u;
    let _e80 = ex;
    param_5 = (_e79 + _e80);
    let _e82 = getFromColor((&param_5));
    let _e84 = u;
    let _e85 = ex;
    param_6 = (_e84 - _e85);
    let _e87 = getFromColor((&param_6));
    let _e90 = u;
    let _e91 = ey;
    param_7 = (_e90 + _e91);
    let _e93 = getFromColor((&param_7));
    let _e96 = u;
    let _e97 = ey;
    param_8 = (_e96 - _e97);
    let _e99 = getFromColor((&param_8));
    return ((((_e82.xyz + _e87.xyz) + _e93.xyz) + _e99.xyz) * 0.25f);
}

fn owner(q_3: ptr<function, vec2<f32>>) -> vec3<f32> {
    var col: vec3<f32>;
    var param_9: vec2<f32>;
    var param_10: f32;
    var base_1: vec2<f32>;
    var best: vec2<f32>;
    var s1_: vec2<f32>;
    var s2_: vec2<f32>;
    var d1_: f32;
    var d2_: f32;
    var j_1: i32;
    var i_1: i32;
    var c_3: vec2<f32>;
    var s_1: vec2<f32>;
    var param_11: vec2<f32>;
    var dq_1: vec2<f32>;
    var dc_1: vec3<f32>;
    var param_12: vec2<f32>;
    var param_13: vec2<f32>;
    var d_1: f32;

    let _e71 = (*q_3);
    param_9 = _e71;
    param_10 = 0.25f;
    let _e72 = soft((&param_9), (&param_10));
    col = _e72;
    let _e73 = (*q_3);
    base_1 = floor(_e73);
    let _e75 = base_1;
    best = _e75;
    let _e76 = (*q_3);
    s1_ = _e76;
    let _e77 = (*q_3);
    s2_ = _e77;
    d1_ = 1000000000f;
    d2_ = 1000000000f;
    j_1 = -1i;
    loop {
        let _e78 = j_1;
        if (_e78 <= 1i) {
            i_1 = -1i;
            loop {
                let _e80 = i_1;
                if (_e80 <= 1i) {
                    let _e82 = base_1;
                    let _e83 = i_1;
                    let _e85 = j_1;
                    c_3 = (_e82 + vec2<f32>(f32(_e83), f32(_e85)));
                    let _e89 = c_3;
                    param_11 = _e89;
                    let _e90 = seedOf((&param_11));
                    s_1 = _e90;
                    let _e91 = (*q_3);
                    let _e92 = s_1;
                    dq_1 = (_e91 - _e92);
                    let _e94 = col;
                    let _e95 = s_1;
                    param_12 = _e95;
                    let _e96 = toUV((&param_12));
                    param_13 = clamp(_e96, vec2(0f), vec2(1f));
                    let _e100 = getFromColor((&param_13));
                    dc_1 = (_e94 - _e100.xyz);
                    let _e103 = dq_1;
                    let _e104 = dq_1;
                    let _e107 = uniforms.follow;
                    let _e108 = dc_1;
                    let _e109 = dc_1;
                    d_1 = (dot(_e103, _e104) + (_e107 * min(dot(_e108, _e109), 0.04f)));
                    let _e114 = d_1;
                    let _e115 = d1_;
                    if (_e114 < _e115) {
                        let _e117 = d1_;
                        d2_ = _e117;
                        let _e118 = s1_;
                        s2_ = _e118;
                        let _e119 = d_1;
                        d1_ = _e119;
                        let _e120 = s_1;
                        s1_ = _e120;
                        let _e121 = c_3;
                        best = _e121;
                    } else {
                        let _e122 = d_1;
                        let _e123 = d2_;
                        if (_e122 < _e123) {
                            let _e125 = d_1;
                            d2_ = _e125;
                            let _e126 = s_1;
                            s2_ = _e126;
                        }
                    }
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e127 = i_1;
                    i_1 = (_e127 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e129 = j_1;
            j_1 = (_e129 + 1i);
        }
    }
    let _e131 = best;
    let _e132 = d2_;
    let _e133 = d1_;
    let _e135 = s2_;
    let _e136 = s1_;
    return vec3<f32>(_e131.x, _e131.y, ((_e132 - _e133) / ((2f * length((_e135 - _e136))) + 0.001f)));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var P: vec2<f32>;
    var own: vec3<f32>;
    var param_14: vec2<f32>;
    var px: f32;
    var crack: f32;
    var core: f32;
    var rim: f32;
    var from_: vec4<f32>;
    var param_15: vec2<f32>;
    var col_1: vec4<f32>;
    var param_16: vec2<f32>;
    var param_17: vec2<f32>;
    var param_18: vec2<f32>;
    var to: vec4<f32>;
    var param_19: vec2<f32>;
    var top: f32;
    var j_2: i32;
    var i_2: i32;
    var c_4: vec2<f32>;
    var s_2: vec2<f32>;
    var param_20: vec2<f32>;
    var t: f32;
    var param_21: vec2<f32>;
    var param_22: vec2<f32>;
    var loose: f32;
    var f: f32;
    var g: f32;
    var spin: f32;
    var param_23: vec2<f32>;
    var a_1: f32;
    var scale: f32;
    var d_2: vec2<f32>;
    var param_24: f32;
    var q_4: vec2<f32>;
    var qu: vec2<f32>;
    var param_25: vec2<f32>;
    var param_26: vec2<f32>;
    var param_27: vec2<f32>;
    var o: vec3<f32>;
    var param_28: vec2<f32>;
    var bev: f32;
    var n: vec2<f32>;
    var param_29: f32;
    var fc: vec4<f32>;
    var param_30: vec2<f32>;
    var pc: vec3<f32>;
    var edge: f32;
    var phi_693_: bool;
    var phi_700_: bool;
    var phi_707_: bool;
    var phi_717_: bool;

    let _e100 = (*uv_2)[0u];
    let _e102 = uniforms.ratio;
    let _e105 = (*uv_2)[1u];
    let _e108 = uniforms.cells;
    P = (vec2<f32>((_e100 * _e102), _e105) * _e108);
    let _e110 = P;
    param_14 = _e110;
    let _e111 = owner((&param_14));
    own = _e111;
    let _e113 = uniforms.cells;
    px = (_e113 / 200f);
    let _e116 = uniforms.progress;
    let _e118 = (*uv_2)[1u];
    crack = smoothstep(0f, 0.1f, (_e116 - (0.1f * (1f - _e118))));
    let _e123 = px;
    let _e125 = px;
    let _e128 = own[2u];
    core = (1f - smoothstep((0.6f * _e123), (1.6f * _e125), _e128));
    let _e131 = px;
    let _e133 = px;
    let _e136 = own[2u];
    let _e139 = core;
    rim = ((1f - smoothstep((1.6f * _e131), (3.2f * _e133), _e136)) - _e139);
    let _e141 = (*uv_2);
    param_15 = _e141;
    let _e142 = getFromColor((&param_15));
    from_ = _e142;
    let _e143 = from_;
    let _e145 = core;
    let _e147 = crack;
    let _e151 = rim;
    let _e153 = crack;
    let _e156 = ((_e143.xyz * (1f - ((0.85f * _e145) * _e147))) * (1f + ((0.2f * _e151) * _e153)));
    let _e158 = from_[3u];
    col_1 = vec4<f32>(_e156.x, _e156.y, _e156.z, _e158);
    let _e163 = own;
    param_16 = _e163.xy;
    let _e165 = seedOf((&param_16));
    let _e166 = own;
    param_17 = _e166.xy;
    param_18 = _e165;
    let _e168 = localTime((&param_17), (&param_18));
    if (_e168 > 0f) {
        let _e170 = (*uv_2);
        param_19 = _e170;
        let _e171 = getToColor((&param_19));
        to = _e171;
        let _e172 = to;
        let _e175 = uniforms.progress;
        let _e180 = (_e172.xyz * (1f - (0.5f * (1f - smoothstep(0.45f, 1f, _e175)))));
        let _e182 = to[3u];
        col_1 = vec4<f32>(_e180.x, _e180.y, _e180.z, _e182);
    }
    top = 2f;
    j_2 = -1i;
    loop {
        let _e187 = j_2;
        if (_e187 <= 3i) {
            i_2 = -1i;
            loop {
                let _e189 = i_2;
                if (_e189 <= 1i) {
                    let _e191 = P;
                    let _e193 = i_2;
                    let _e195 = j_2;
                    c_4 = (floor(_e191) + vec2<f32>(f32(_e193), f32(_e195)));
                    let _e199 = c_4;
                    param_20 = _e199;
                    let _e200 = seedOf((&param_20));
                    s_2 = _e200;
                    let _e201 = c_4;
                    param_21 = _e201;
                    let _e202 = s_2;
                    param_22 = _e202;
                    let _e203 = localTime((&param_21), (&param_22));
                    t = _e203;
                    let _e204 = t;
                    let _e206 = t;
                    let _e209 = t;
                    let _e210 = top;
                    if (((_e204 <= 0f) || (_e206 >= 1f)) || (_e209 >= _e210)) {
                        continue;
                    }
                    let _e213 = t;
                    loose = smoothstep(0f, 0.18f, _e213);
                    let _e215 = t;
                    f = (max((_e215 - 0.15f), 0f) / 0.85f);
                    let _e219 = f;
                    let _e220 = f;
                    g = (_e219 * _e220);
                    let _e222 = c_4;
                    param_23 = (_e222 + vec2(3f));
                    let _e225 = hash22((&param_23));
                    spin = (_e225.x - 0.5f);
                    let _e228 = spin;
                    let _e229 = loose;
                    let _e231 = g;
                    a_1 = (_e228 * ((0.12f * _e229) + (1.6f * _e231)));
                    let _e235 = g;
                    scale = (1f - (0.6f * _e235));
                    let _e238 = a_1;
                    param_24 = _e238;
                    let _e239 = rot((&param_24));
                    let _e240 = P;
                    let _e241 = s_2;
                    let _e243 = loose;
                    let _e245 = g;
                    let _e251 = scale;
                    d_2 = ((_e239 * ((_e240 - _e241) - vec2<f32>(0f, ((-0.06f * _e243) - (1.7f * _e245))))) / vec2(_e251));
                    let _e254 = s_2;
                    let _e255 = d_2;
                    q_4 = (_e254 + _e255);
                    let _e257 = q_4;
                    param_25 = _e257;
                    let _e258 = toUV((&param_25));
                    qu = _e258;
                    let _e260 = qu[0u];
                    let _e261 = (_e260 < 0f);
                    phi_693_ = _e261;
                    if !(_e261) {
                        let _e264 = qu[0u];
                        phi_693_ = (_e264 > 1f);
                    }
                    let _e267 = phi_693_;
                    phi_700_ = _e267;
                    if !(_e267) {
                        let _e270 = qu[1u];
                        phi_700_ = (_e270 < 0f);
                    }
                    let _e273 = phi_700_;
                    phi_707_ = _e273;
                    if !(_e273) {
                        let _e276 = qu[1u];
                        phi_707_ = (_e276 > 1f);
                    }
                    let _e279 = phi_707_;
                    phi_717_ = _e279;
                    if !(_e279) {
                        let _e281 = q_4;
                        param_26 = _e281;
                        let _e282 = c_4;
                        param_27 = _e282;
                        let _e283 = mayOwn((&param_26), (&param_27));
                        phi_717_ = !(_e283);
                    }
                    let _e286 = phi_717_;
                    if _e286 {
                        continue;
                    }
                    let _e287 = q_4;
                    param_28 = _e287;
                    let _e288 = owner((&param_28));
                    o = _e288;
                    let _e289 = o;
                    let _e291 = c_4;
                    if any((_e289.xy != _e291)) {
                        continue;
                    }
                    let _e295 = o[2u];
                    bev = (1f - smoothstep(0f, 0.1f, _e295));
                    let _e298 = a_1;
                    param_29 = -(_e298);
                    let _e300 = rot((&param_29));
                    let _e301 = q_4;
                    let _e302 = s_2;
                    n = (_e300 * normalize(((_e301 - _e302) + vec2(0.0001f))));
                    let _e308 = qu;
                    param_30 = _e308;
                    let _e309 = getFromColor((&param_30));
                    fc = _e309;
                    let _e310 = fc;
                    let _e312 = bev;
                    let _e315 = n[1u];
                    let _e319 = g;
                    pc = ((_e310.xyz * (1f + ((_e312 * 0.35f) * _e315))) * (1f - (0.5f * _e319)));
                    let _e323 = px;
                    let _e325 = scale;
                    let _e328 = o[2u];
                    edge = smoothstep(0f, ((1.5f * _e323) / _e325), _e328);
                    let _e330 = col_1;
                    let _e331 = pc;
                    let _e333 = fc[3u];
                    let _e338 = t;
                    let _e341 = edge;
                    col_1 = mix(_e330, vec4<f32>(_e331.x, _e331.y, _e331.z, _e333), vec4(((1f - smoothstep(0.8f, 1f, _e338)) * _e341)));
                    let _e345 = edge;
                    if (_e345 > 0.5f) {
                        let _e347 = t;
                        top = _e347;
                    }
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e348 = i_2;
                    i_2 = (_e348 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e350 = j_2;
            j_2 = (_e350 + 1i);
        }
    }
    let _e352 = col_1;
    return _e352;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.cells = params.cells;
    uniforms.follow = params.follow;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
