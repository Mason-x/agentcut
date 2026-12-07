// Adapted from gl-transitions@3.7.0 (SequinStroke)
struct Params {
    rows: f32,
    sparkle: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    rows: f32,
    sparkle: f32,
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

fn centerOf(id: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e71 = (*id)[0u];
    let _e74 = (*id)[1u];
    let _e83 = (*id)[1u];
    return vec2<f32>((((_e71 + 0.5f) + (0.5f * (_e74 - (floor((_e74 / 2f)) * 2f)))) * 1.25f), (_e83 + 0.5f));
}

fn poseOf(p: ptr<function, vec2<f32>>, id_1: ptr<function, vec2<f32>>, a: ptr<function, f32>) -> vec2<f32> {
    var sa: f32;
    var s: vec2<f32>;
    var param: vec2<f32>;

    let _e75 = (*a);
    sa = sin(_e75);
    let _e77 = (*p);
    let _e78 = (*id_1);
    param = _e78;
    let _e79 = centerOf((&param));
    let _e81 = sa;
    s = ((_e77 - _e79) - vec2<f32>((0.25f * _e81), 0f));
    let _e86 = s[0u];
    let _e87 = (*a);
    let _e93 = s[1u];
    let _e95 = sa;
    return (vec2<f32>((_e86 / max(abs(cos(_e87)), 0.02f)), _e93) / vec2((1f + (0.25f * abs(_e95)))));
}

fn shadeSequin(uv_2: ptr<function, vec2<f32>>, p_1: ptr<function, vec2<f32>>, id_2: ptr<function, vec2<f32>>, a_1: ptr<function, f32>, e: ptr<function, f32>) -> vec4<f32> {
    var q: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: f32;
    var ca: f32;
    var sa_1: f32;
    var back: bool;
    var src: vec2<f32>;
    var param_4: vec2<f32>;
    var col: vec4<f32>;
    var local: vec4<f32>;
    var param_5: vec2<f32>;
    var param_6: vec2<f32>;
    var face: f32;
    var nrm: vec3<f32>;
    var dif: f32;
    var spec: f32;
    var c: vec3<f32>;

    let _e92 = (*p_1);
    param_1 = _e92;
    let _e93 = (*id_2);
    param_2 = _e93;
    let _e94 = (*a_1);
    param_3 = _e94;
    let _e95 = poseOf((&param_1), (&param_2), (&param_3));
    q = _e95;
    let _e96 = (*a_1);
    ca = cos(_e96);
    let _e98 = (*a_1);
    sa_1 = sin(_e98);
    let _e100 = ca;
    back = (_e100 < 0f);
    let _e102 = (*uv_2);
    let _e103 = (*e);
    let _e104 = q;
    let _e105 = (*p_1);
    let _e106 = (*id_2);
    param_4 = _e106;
    let _e107 = centerOf((&param_4));
    let _e112 = uniforms.rows;
    let _e116 = uniforms.ratio;
    src = (_e102 + ((((_e104 - (_e105 - _e107)) * _e103) / vec2(_e112)) / vec2<f32>(_e116, 1f)));
    let _e120 = src;
    src = (vec2(1f) - abs((vec2(1f) - abs(_e120))));
    let _e127 = back;
    if _e127 {
        let _e128 = src;
        param_5 = _e128;
        let _e129 = getToColor((&param_5));
        local = _e129;
    } else {
        let _e130 = src;
        param_6 = _e130;
        let _e131 = getFromColor((&param_6));
        local = _e131;
    }
    let _e132 = local;
    col = _e132;
    let _e133 = back;
    face = select(1f, -1f, _e133);
    let _e135 = face;
    let _e136 = sa_1;
    let _e139 = q[0u];
    let _e143 = q[1u];
    let _e145 = ca;
    nrm = normalize(vec3<f32>(((_e135 * _e136) + (0.45f * _e139)), (0.45f * _e143), abs(_e145)));
    let _e149 = nrm;
    let _e153 = q;
    dif = ((0.85f + (0.3f * dot(_e149, vec3<f32>(-0.4504f, 0.6006f, 0.6606f)))) - (0.25f * smoothstep(0.75f, 1f, (length(_e153) / 0.75f))));
    let _e159 = nrm;
    let _e163 = sa_1;
    spec = (pow(max(dot(_e159, vec3<f32>(-0.2472f, 0.3295f, 0.9112f)), 0f), 40f) + (0.6f * pow(abs(_e163), 6f)));
    let _e168 = col;
    let _e170 = dif;
    let _e171 = (*e);
    let _e175 = uniforms.sparkle;
    let _e176 = (*e);
    let _e178 = spec;
    c = ((_e168.xyz * mix(1f, _e170, _e171)) + ((vec3<f32>(1f, 0.96f, 0.88f) * ((_e175 * _e176) * _e178)) * 0.7f));
    let _e183 = c;
    let _e185 = col[3u];
    return vec4<f32>(_e183.x, _e183.y, _e183.z, _e185);
}

fn depthOf(id_3: ptr<function, vec2<f32>>, a_2: ptr<function, f32>) -> f32 {
    let _e71 = (*a_2);
    let _e76 = (*id_3)[1u];
    return ((2f * abs(sin(_e71))) + (0.01f * _e76));
}

fn ease(t: ptr<function, f32>) -> f32 {
    let _e70 = (*t);
    (*t) = clamp(_e70, 0f, 1f);
    let _e72 = (*t);
    let _e73 = (*t);
    let _e75 = (*t);
    return ((_e72 * _e73) * (3f - (2f * _e75)));
}

fn laneDist(c_1: ptr<function, vec2<f32>>, k: ptr<function, f32>) -> f32 {
    let _e72 = (*c_1)[1u];
    let _e74 = (*k);
    let _e79 = (*c_1)[0u];
    let _e81 = (*k);
    return (abs((((_e72 - 1f) + ((_e74 + 0.5f) / 3f)) - (0.03f * sin(((6f * _e79) + (2f * _e81)))))) * 3f);
}

fn turnAt(c_2: ptr<function, vec2<f32>>, jitter: ptr<function, f32>) -> f32 {
    var own: f32;
    var best: f32;
    var i: i32;
    var m: f32;
    var param_7: vec2<f32>;
    var param_8: f32;
    var a_3: f32;
    var i_1: i32;
    var k_1: f32;
    var d: f32;
    var along: f32;
    var local_1: f32;
    var m_1: f32;
    var param_9: vec2<f32>;
    var param_10: f32;
    var t_1: f32;
    var f: f32;
    var param_11: f32;

    own = 0f;
    best = 1000f;
    i = 0i;
    loop {
        let _e89 = i;
        if (_e89 < 3i) {
            let _e91 = i;
            let _e93 = (*c_2);
            param_7 = _e93;
            param_8 = f32(_e91);
            let _e94 = laneDist((&param_7), (&param_8));
            m = _e94;
            let _e95 = m;
            let _e96 = best;
            if (_e95 < _e96) {
                let _e98 = m;
                best = _e98;
                let _e99 = i;
                own = f32(_e99);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e101 = i;
            i = (_e101 + 1i);
        }
    }
    a_3 = 0f;
    i_1 = 0i;
    loop {
        let _e103 = i_1;
        if (_e103 < 3i) {
            let _e105 = i_1;
            k_1 = f32(_e105);
            let _e107 = k_1;
            d = select(-1f, 1f, ((_e107 - (floor((_e107 / 2f)) * 2f)) < 0.5f));
            let _e114 = d;
            if (_e114 > 0f) {
                let _e117 = (*c_2)[0u];
                let _e119 = uniforms.ratio;
                local_1 = (_e117 / _e119);
            } else {
                let _e122 = (*c_2)[0u];
                let _e124 = uniforms.ratio;
                local_1 = (1f - (_e122 / _e124));
            }
            let _e127 = local_1;
            along = _e127;
            let _e128 = (*c_2);
            param_9 = _e128;
            let _e129 = k_1;
            param_10 = _e129;
            let _e130 = laneDist((&param_9), (&param_10));
            m_1 = _e130;
            let _e131 = k_1;
            let _e132 = along;
            let _e135 = m_1;
            let _e137 = m_1;
            let _e142 = (*jitter);
            t_1 = ((0.06f + ((((_e131 + _e132) / 3f) + ((0.05f * _e135) * _e137)) * 0.62f)) + _e142);
            let _e145 = uniforms.progress;
            let _e146 = t_1;
            f = ((_e145 - _e146) / 0.16f);
            let _e149 = k_1;
            let _e150 = own;
            if (_e149 == _e150) {
                let _e152 = d;
                let _e154 = f;
                param_11 = _e154;
                let _e155 = ease((&param_11));
                let _e157 = a_3;
                a_3 = (_e157 + ((_e152 * 3.1415927f) * _e155));
            } else {
                let _e159 = d;
                let _e161 = m_1;
                let _e167 = f;
                let _e173 = a_3;
                a_3 = (_e173 + (((_e159 * 0.8f) * clamp((1f - (2.5f * (_e161 - 0.5f))), 0f, 1f)) * sin((3.1415927f * clamp((_e167 * 0.8f), 0f, 1f)))));
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e175 = i_1;
            i_1 = (_e175 + 1i);
        }
    }
    let _e177 = a_3;
    return _e177;
}

fn hash12(p_2: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e71 = (*p_2);
    p3_ = fract((_e71.xyx * 0.1031f));
    let _e75 = p3_;
    let _e76 = p3_;
    let _e81 = p3_;
    p3_ = (_e81 + vec3(dot(_e75, (_e76.yzx + vec3(33.33f)))));
    let _e85 = p3_[0u];
    let _e87 = p3_[1u];
    let _e90 = p3_[2u];
    return fract(((_e85 + _e87) * _e90));
}

fn angleOf(id_4: ptr<function, vec2<f32>>) -> f32 {
    var param_12: vec2<f32>;
    var param_13: vec2<f32>;
    var param_14: vec2<f32>;
    var param_15: f32;

    let _e74 = (*id_4);
    param_12 = _e74;
    let _e75 = centerOf((&param_12));
    let _e77 = uniforms.rows;
    let _e80 = (*id_4);
    param_13 = _e80;
    let _e81 = hash12((&param_13));
    param_14 = (_e75 / vec2(_e77));
    param_15 = (0.02f * _e81);
    let _e83 = turnAt((&param_14), (&param_15));
    return _e83;
}

fn gl_transition(uv_3: ptr<function, vec2<f32>>) -> vec4<f32> {
    var e_1: f32;
    var param_16: f32;
    var param_17: f32;
    var p_3: vec2<f32>;
    var aaw: f32;
    var j0_: f32;
    var z1_: f32;
    var z2_: f32;
    var a1_: f32;
    var a2_: f32;
    var ang1_: f32;
    var ang2_: f32;
    var id1_: vec2<f32>;
    var id2_: vec2<f32>;
    var near: f32;
    var aHome: f32;
    var dj: i32;
    var j: f32;
    var i0_: f32;
    var di: i32;
    var id_5: vec2<f32>;
    var a_4: f32;
    var param_18: vec2<f32>;
    var dc: f32;
    var param_19: vec2<f32>;
    var q_1: vec2<f32>;
    var param_20: vec2<f32>;
    var param_21: vec2<f32>;
    var param_22: f32;
    var r: f32;
    var squash: f32;
    var cov: f32;
    var z: f32;
    var param_23: vec2<f32>;
    var param_24: f32;
    var sh1_: f32;
    var sh2_: f32;
    var dj_1: i32;
    var j_1: f32;
    var i0_1: f32;
    var di_1: i32;
    var id_6: vec2<f32>;
    var a_5: f32;
    var param_25: vec2<f32>;
    var z_1: f32;
    var param_26: vec2<f32>;
    var param_27: f32;
    var l: i32;
    var zl: f32;
    var gap: f32;
    var q_2: vec2<f32>;
    var param_28: vec2<f32>;
    var param_29: vec2<f32>;
    var param_30: f32;
    var s_1: f32;
    var under: vec4<f32>;
    var local_2: vec4<f32>;
    var param_31: vec2<f32>;
    var param_32: vec2<f32>;
    var c_3: vec4<f32>;
    var c2_: vec4<f32>;
    var param_33: vec2<f32>;
    var param_34: vec2<f32>;
    var param_35: vec2<f32>;
    var param_36: f32;
    var param_37: f32;
    var c1_: vec4<f32>;
    var param_38: vec2<f32>;
    var param_39: vec2<f32>;
    var param_40: vec2<f32>;
    var param_41: f32;
    var param_42: f32;

    let _e143 = uniforms.progress;
    param_16 = (_e143 / 0.08f);
    let _e145 = ease((&param_16));
    let _e147 = uniforms.progress;
    param_17 = ((1f - _e147) / 0.08f);
    let _e150 = ease((&param_17));
    e_1 = (_e145 * _e150);
    let _e152 = (*uv_3);
    let _e154 = uniforms.ratio;
    let _e158 = uniforms.rows;
    p_3 = ((_e152 * vec2<f32>(_e154, 1f)) * _e158);
    let _e161 = uniforms.rows;
    aaw = (_e161 / 260f);
    let _e164 = p_3[1u];
    j0_ = floor(_e164);
    z1_ = -1000f;
    z2_ = -1000f;
    a1_ = 0f;
    a2_ = 0f;
    ang1_ = 0f;
    ang2_ = 0f;
    id1_ = vec2<f32>(0f, 0f);
    id2_ = vec2<f32>(0f, 0f);
    near = 1000f;
    aHome = 0f;
    dj = -1i;
    loop {
        let _e166 = dj;
        if (_e166 <= 1i) {
            let _e168 = j0_;
            let _e169 = dj;
            j = (_e168 + f32(_e169));
            let _e173 = p_3[0u];
            let _e175 = j;
            i0_ = floor(((_e173 / 1.25f) - (0.5f * (_e175 - (floor((_e175 / 2f)) * 2f)))));
            di = -1i;
            loop {
                let _e183 = di;
                if (_e183 <= 1i) {
                    let _e185 = i0_;
                    let _e186 = di;
                    let _e189 = j;
                    id_5 = vec2<f32>((_e185 + f32(_e186)), _e189);
                    let _e191 = id_5;
                    param_18 = _e191;
                    let _e192 = angleOf((&param_18));
                    a_4 = _e192;
                    let _e193 = p_3;
                    let _e194 = id_5;
                    param_19 = _e194;
                    let _e195 = centerOf((&param_19));
                    dc = length((_e193 - _e195));
                    let _e198 = dc;
                    let _e199 = near;
                    if (_e198 < _e199) {
                        let _e201 = dc;
                        near = _e201;
                        let _e202 = a_4;
                        aHome = _e202;
                    }
                    let _e203 = p_3;
                    param_20 = _e203;
                    let _e204 = id_5;
                    param_21 = _e204;
                    let _e205 = a_4;
                    param_22 = _e205;
                    let _e206 = poseOf((&param_20), (&param_21), (&param_22));
                    q_1 = _e206;
                    let _e207 = q_1;
                    r = length(_e207);
                    let _e209 = a_4;
                    let _e214 = q_1[0u];
                    let _e216 = q_1[0u];
                    let _e218 = r;
                    let _e219 = r;
                    squash = mix(1f, max(abs(cos(_e209)), 0.02f), ((_e214 * _e216) / max((_e218 * _e219), 0.000001f)));
                    let _e224 = r;
                    let _e226 = a_4;
                    let _e232 = squash;
                    let _e234 = aaw;
                    cov = clamp((((((0.75f - _e224) * (1f + (0.25f * abs(sin(_e226))))) * _e232) / _e234) + 0.5f), 0f, 1f);
                    let _e238 = cov;
                    if (_e238 <= 0f) {
                        continue;
                    }
                    let _e240 = id_5;
                    param_23 = _e240;
                    let _e241 = a_4;
                    param_24 = _e241;
                    let _e242 = depthOf((&param_23), (&param_24));
                    z = _e242;
                    let _e243 = z;
                    let _e244 = z1_;
                    if (_e243 > _e244) {
                        let _e246 = z1_;
                        z2_ = _e246;
                        let _e247 = a1_;
                        a2_ = _e247;
                        let _e248 = id1_;
                        id2_ = _e248;
                        let _e249 = ang1_;
                        ang2_ = _e249;
                        let _e250 = z;
                        z1_ = _e250;
                        let _e251 = cov;
                        a1_ = _e251;
                        let _e252 = id_5;
                        id1_ = _e252;
                        let _e253 = a_4;
                        ang1_ = _e253;
                    } else {
                        let _e254 = z;
                        let _e255 = z2_;
                        if (_e254 > _e255) {
                            let _e257 = z;
                            z2_ = _e257;
                            let _e258 = cov;
                            a2_ = _e258;
                            let _e259 = id_5;
                            id2_ = _e259;
                            let _e260 = a_4;
                            ang2_ = _e260;
                        }
                    }
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e261 = di;
                    di = (_e261 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e263 = dj;
            dj = (_e263 + 1i);
        }
    }
    sh1_ = 0f;
    sh2_ = 0f;
    dj_1 = -1i;
    loop {
        let _e265 = dj_1;
        if (_e265 <= 1i) {
            let _e267 = j0_;
            let _e268 = dj_1;
            j_1 = (_e267 + f32(_e268));
            let _e272 = p_3[0u];
            let _e274 = j_1;
            i0_1 = floor(((_e272 / 1.25f) - (0.5f * (_e274 - (floor((_e274 / 2f)) * 2f)))));
            di_1 = -1i;
            loop {
                let _e282 = di_1;
                if (_e282 <= 1i) {
                    let _e284 = i0_1;
                    let _e285 = di_1;
                    let _e288 = j_1;
                    id_6 = vec2<f32>((_e284 + f32(_e285)), _e288);
                    let _e290 = id_6;
                    param_25 = _e290;
                    let _e291 = angleOf((&param_25));
                    a_5 = _e291;
                    let _e292 = id_6;
                    param_26 = _e292;
                    let _e293 = a_5;
                    param_27 = _e293;
                    let _e294 = depthOf((&param_26), (&param_27));
                    z_1 = _e294;
                    l = 0i;
                    loop {
                        let _e295 = l;
                        if (_e295 < 2i) {
                            let _e297 = l;
                            let _e299 = z1_;
                            let _e300 = z2_;
                            zl = select(_e300, _e299, (_e297 == 0i));
                            let _e302 = z_1;
                            let _e303 = zl;
                            gap = (_e302 - _e303);
                            let _e305 = zl;
                            let _e307 = gap;
                            if ((_e305 < -100f) || (_e307 <= 0.0001f)) {
                                continue;
                            }
                            let _e310 = p_3;
                            let _e311 = gap;
                            param_28 = (_e310 - (vec2<f32>(0.08f, -0.1f) * (1f + (2.5f * _e311))));
                            let _e316 = id_6;
                            param_29 = _e316;
                            let _e317 = a_5;
                            param_30 = _e317;
                            let _e318 = poseOf((&param_28), (&param_29), (&param_30));
                            q_2 = _e318;
                            let _e319 = gap;
                            let _e322 = q_2;
                            s_1 = (1f - smoothstep(0.65f, (0.87f + (0.1f * _e319)), length(_e322)));
                            let _e326 = l;
                            if (_e326 == 0i) {
                                let _e328 = sh1_;
                                let _e329 = s_1;
                                sh1_ = max(_e328, _e329);
                            } else {
                                let _e331 = sh2_;
                                let _e332 = s_1;
                                sh2_ = max(_e331, _e332);
                            }
                            continue;
                        } else {
                            break;
                        }
                        continuing {
                            let _e334 = l;
                            l = (_e334 + 1i);
                        }
                    }
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e336 = di_1;
                    di_1 = (_e336 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e338 = dj_1;
            dj_1 = (_e338 + 1i);
        }
    }
    let _e340 = aHome;
    if (abs(_e340) > 1.5707964f) {
        let _e343 = (*uv_3);
        param_31 = _e343;
        let _e344 = getToColor((&param_31));
        local_2 = _e344;
    } else {
        let _e345 = (*uv_3);
        param_32 = _e345;
        let _e346 = getFromColor((&param_32));
        local_2 = _e346;
    }
    let _e347 = local_2;
    under = _e347;
    let _e348 = e_1;
    let _e351 = under;
    let _e353 = (_e351.xyz * (1f - (0.45f * _e348)));
    under[0u] = _e353.x;
    under[1u] = _e353.y;
    under[2u] = _e353.z;
    let _e360 = under;
    c_3 = _e360;
    let _e361 = a2_;
    if (_e361 > 0f) {
        let _e363 = (*uv_3);
        param_33 = _e363;
        let _e364 = p_3;
        param_34 = _e364;
        let _e365 = id2_;
        param_35 = _e365;
        let _e366 = ang2_;
        param_36 = _e366;
        let _e367 = e_1;
        param_37 = _e367;
        let _e368 = shadeSequin((&param_33), (&param_34), (&param_35), (&param_36), (&param_37));
        c2_ = _e368;
        let _e369 = e_1;
        let _e371 = sh2_;
        let _e374 = c2_;
        let _e376 = (_e374.xyz * (1f - ((0.4f * _e369) * _e371)));
        c2_[0u] = _e376.x;
        c2_[1u] = _e376.y;
        c2_[2u] = _e376.z;
        let _e383 = c_3;
        let _e384 = c2_;
        let _e385 = a2_;
        c_3 = mix(_e383, _e384, vec4(_e385));
    }
    let _e388 = a1_;
    if (_e388 > 0f) {
        let _e390 = (*uv_3);
        param_38 = _e390;
        let _e391 = p_3;
        param_39 = _e391;
        let _e392 = id1_;
        param_40 = _e392;
        let _e393 = ang1_;
        param_41 = _e393;
        let _e394 = e_1;
        param_42 = _e394;
        let _e395 = shadeSequin((&param_38), (&param_39), (&param_40), (&param_41), (&param_42));
        c1_ = _e395;
        let _e396 = e_1;
        let _e398 = sh1_;
        let _e401 = c1_;
        let _e403 = (_e401.xyz * (1f - ((0.4f * _e396) * _e398)));
        c1_[0u] = _e403.x;
        c1_[1u] = _e403.y;
        c1_[2u] = _e403.z;
        let _e410 = c_3;
        let _e411 = c1_;
        let _e412 = a1_;
        c_3 = mix(_e410, _e411, vec4(_e412));
    }
    let _e415 = c_3;
    return _e415;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.rows = params.rows;
    uniforms.sparkle = params.sparkle;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
