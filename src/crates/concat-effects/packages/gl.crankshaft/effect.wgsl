// Adapted from gl-transitions@3.7.0 (Crankshaft)
struct Params {
    slats: f32,
    depth: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    slats: f32,
    depth: f32,
}

var<private> uniforms: GlUniforms;


fn depthOf(a: ptr<function, f32>) -> f32 {
    let _e45 = uniforms.depth;
    let _e47 = (*a);
    return (max(_e45, 0.05f) * (1f - cos(_e47)));
}

fn crankAngle(i: ptr<function, f32>, n: ptr<function, f32>) -> f32 {
    var c: f32;

    let _e47 = uniforms.progress;
    let _e49 = (*i);
    let _e51 = (*n);
    c = clamp(((_e47 * 1.6f) - ((0.6f * _e49) / (_e51 - 1f))), 0f, 1f);
    let _e56 = c;
    let _e58 = c;
    let _e60 = c;
    return (((3.1415927f * _e56) * _e58) * (3f - (2f * _e60)));
}

fn slatAt(P: ptr<function, vec2<f32>>, fi: ptr<function, f32>, k: ptr<function, f32>, n_1: ptr<function, f32>, w: ptr<function, f32>) -> vec4<f32> {
    var a_1: f32;
    var param: f32;
    var param_1: f32;
    var z: f32;
    var param_2: f32;
    var s: f32;
    var Q: vec2<f32>;
    var d: vec2<f32>;

    let _e56 = (*fi);
    param = _e56;
    let _e57 = (*n_1);
    param_1 = _e57;
    let _e58 = crankAngle((&param), (&param_1));
    let _e59 = (*k);
    a_1 = (_e58 + (3.1415927f * _e59));
    let _e62 = a_1;
    param_2 = _e62;
    let _e63 = depthOf((&param_2));
    z = _e63;
    let _e64 = z;
    s = (1f / (1f + (0.6f * _e64)));
    let _e68 = (*P);
    let _e69 = s;
    let _e72 = a_1;
    Q = ((_e68 / vec2(_e69)) - vec2<f32>(0f, (0.51f * sin(_e72))));
    let _e77 = Q;
    let _e78 = (*fi);
    let _e80 = (*w);
    let _e83 = uniforms.ratio;
    let _e89 = (*w);
    d = (abs((_e77 - vec2<f32>((((_e78 + 0.5f) * _e80) - (0.5f * _e83)), 0f))) - vec2<f32>((0.62f * _e89), 0.51f));
    let _e94 = d[0u];
    let _e96 = d[1u];
    let _e98 = s;
    let _e100 = z;
    let _e101 = Q;
    return vec4<f32>((max(_e94, _e96) * _e98), _e100, _e101.x, _e101.y);
}

fn shadowAt(P_1: ptr<function, vec2<f32>>, zr: ptr<function, f32>, n_2: ptr<function, f32>, w_1: ptr<function, f32>) -> f32 {
    var sh: f32;
    var i_1: i32;
    var fi_1: f32;
    var k_1: i32;
    var gap: f32;
    var param_3: f32;
    var param_4: f32;
    var param_5: f32;
    var c_1: vec4<f32>;
    var param_6: vec2<f32>;
    var param_7: f32;
    var param_8: f32;
    var param_9: f32;
    var param_10: f32;

    sh = 0f;
    i_1 = 0i;
    loop {
        let _e61 = i_1;
        if (_e61 < 16i) {
            let _e63 = i_1;
            fi_1 = f32(_e63);
            let _e65 = fi_1;
            let _e66 = (*n_2);
            if (_e65 >= _e66) {
                break;
            }
            k_1 = 0i;
            loop {
                let _e68 = k_1;
                if (_e68 < 2i) {
                    let _e70 = (*zr);
                    let _e71 = fi_1;
                    param_3 = _e71;
                    let _e72 = (*n_2);
                    param_4 = _e72;
                    let _e73 = crankAngle((&param_3), (&param_4));
                    let _e74 = k_1;
                    param_5 = (_e73 + (3.1415927f * f32(_e74)));
                    let _e78 = depthOf((&param_5));
                    gap = (_e70 - _e78);
                    let _e80 = gap;
                    if (_e80 < 0.001f) {
                        continue;
                    }
                    let _e82 = (*P_1);
                    let _e83 = gap;
                    let _e86 = k_1;
                    param_6 = (_e82 - (vec2<f32>(0.04f, -0.07f) * _e83));
                    let _e88 = fi_1;
                    param_7 = _e88;
                    param_8 = f32(_e86);
                    let _e89 = (*n_2);
                    param_9 = _e89;
                    let _e90 = (*w_1);
                    param_10 = _e90;
                    let _e91 = slatAt((&param_6), (&param_7), (&param_8), (&param_9), (&param_10));
                    c_1 = _e91;
                    let _e92 = sh;
                    let _e93 = gap;
                    let _e97 = c_1[0u];
                    let _e100 = gap;
                    let _e102 = uniforms.depth;
                    sh = max(_e92, ((1f - smoothstep(-0.01f, (0.02f + (0.08f * _e93)), _e97)) * min((_e100 / max(_e102, 0.05f)), 1f)));
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e108 = k_1;
                    k_1 = (_e108 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e110 = i_1;
            i_1 = (_e110 + 1i);
        }
    }
    let _e112 = sh;
    return _e112;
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

fn slatCount_u0028_() -> f32 {
    let _e44 = uniforms.slats;
    let _e46 = uniforms.ratio;
    return clamp(floor(((_e44 * sqrt((_e46 * 0.5625f))) + 0.5f)), 2f, 16f);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var P_2: vec2<f32>;
    var n_3: f32;
    var w_2: f32;
    var c1_: vec4<f32>;
    var c2_: vec4<f32>;
    var z1_: f32;
    var z2_: f32;
    var a1_: f32;
    var a2_: f32;
    var i_2: i32;
    var fi_2: f32;
    var k_2: i32;
    var sl: vec4<f32>;
    var param_11: vec2<f32>;
    var param_12: f32;
    var param_13: f32;
    var param_14: f32;
    var param_15: f32;
    var cov: f32;
    var z_1: f32;
    var q: vec2<f32>;
    var col: vec4<f32>;
    var local: vec4<f32>;
    var param_16: vec2<f32>;
    var param_17: vec2<f32>;
    var param_18: f32;
    var param_19: f32;
    var dz: f32;
    var m: f32;
    var front: vec4<f32>;
    var local_1: vec4<f32>;
    var bg: vec4<f32>;
    var param_20: vec2<f32>;
    var param_21: vec2<f32>;
    var param_22: f32;
    var param_23: f32;
    var param_24: f32;
    var param_25: vec2<f32>;
    var param_26: f32;
    var param_27: f32;
    var param_28: f32;

    let _e85 = (*uv_2);
    let _e89 = uniforms.ratio;
    P_2 = ((_e85 - vec2(0.5f)) * vec2<f32>(_e89, 1f));
    let _e92 = slatCount_u0028_();
    n_3 = _e92;
    let _e94 = uniforms.ratio;
    let _e95 = n_3;
    w_2 = (_e94 / _e95);
    c1_ = vec4<f32>(0f, 0f, 0f, 0f);
    c2_ = vec4<f32>(0f, 0f, 0f, 0f);
    z1_ = 1000f;
    z2_ = 1000f;
    a1_ = 0f;
    a2_ = 0f;
    i_2 = 0i;
    loop {
        let _e97 = i_2;
        if (_e97 < 16i) {
            let _e99 = i_2;
            fi_2 = f32(_e99);
            let _e101 = fi_2;
            let _e102 = n_3;
            if (_e101 >= _e102) {
                break;
            }
            k_2 = 0i;
            loop {
                let _e104 = k_2;
                if (_e104 < 2i) {
                    let _e106 = k_2;
                    let _e108 = P_2;
                    param_11 = _e108;
                    let _e109 = fi_2;
                    param_12 = _e109;
                    param_13 = f32(_e106);
                    let _e110 = n_3;
                    param_14 = _e110;
                    let _e111 = w_2;
                    param_15 = _e111;
                    let _e112 = slatAt((&param_11), (&param_12), (&param_13), (&param_14), (&param_15));
                    sl = _e112;
                    let _e114 = sl[0u];
                    cov = clamp((0.5f - (_e114 / 0.003f)), 0f, 1f);
                    let _e118 = cov;
                    if (_e118 <= 0f) {
                        continue;
                    }
                    let _e121 = sl[1u];
                    z_1 = _e121;
                    let _e122 = sl;
                    let _e125 = uniforms.ratio;
                    q = (vec2(1f) - abs((vec2(1f) - abs(((_e122.zw / vec2<f32>(_e125, 1f)) + vec2(0.5f))))));
                    let _e136 = k_2;
                    if (_e136 == 0i) {
                        let _e138 = q;
                        param_16 = _e138;
                        let _e139 = getFromColor((&param_16));
                        local = _e139;
                    } else {
                        let _e140 = q;
                        param_17 = _e140;
                        let _e141 = getToColor((&param_17));
                        local = _e141;
                    }
                    let _e142 = local;
                    col = _e142;
                    let _e143 = z_1;
                    let _e146 = uniforms.depth;
                    let _e152 = sl[0u];
                    let _e157 = fi_2;
                    param_18 = _e157;
                    let _e158 = n_3;
                    param_19 = _e158;
                    let _e159 = crankAngle((&param_18), (&param_19));
                    let _e163 = col;
                    let _e165 = (_e163.xyz * ((1f - ((0.45f * _e143) / (2f * max(_e146, 0.05f)))) - ((0.25f * (1f - smoothstep(0f, 0.01f, -(_e152)))) * sin(_e159))));
                    col[0u] = _e165.x;
                    col[1u] = _e165.y;
                    col[2u] = _e165.z;
                    let _e172 = z_1;
                    let _e173 = z1_;
                    dz = (_e172 - _e173);
                    let _e175 = dz;
                    if (abs(_e175) < 0.01f) {
                        let _e178 = dz;
                        m = (abs(_e178) / 0.01f);
                        let _e181 = dz;
                        if (_e181 < 0f) {
                            let _e183 = c1_;
                            let _e184 = col;
                            let _e185 = cov;
                            local_1 = mix(_e183, _e184, vec4(_e185));
                        } else {
                            let _e188 = col;
                            let _e189 = c1_;
                            let _e190 = a1_;
                            local_1 = mix(_e188, _e189, vec4(_e190));
                        }
                        let _e193 = local_1;
                        front = _e193;
                        let _e194 = c1_;
                        let _e195 = col;
                        let _e196 = cov;
                        let _e197 = a1_;
                        let _e198 = cov;
                        let _e204 = front;
                        let _e205 = m;
                        c1_ = mix(mix(_e194, _e195, vec4((_e196 / max((_e197 + _e198), 0.0001f)))), _e204, vec4(_e205));
                        let _e208 = a1_;
                        let _e209 = cov;
                        let _e212 = a1_;
                        let _e213 = cov;
                        let _e215 = a1_;
                        let _e216 = cov;
                        let _e219 = m;
                        a1_ = mix(min((_e208 + _e209), 1f), ((_e212 + _e213) - (_e215 * _e216)), _e219);
                        let _e221 = z1_;
                        let _e222 = z_1;
                        z1_ = min(_e221, _e222);
                    } else {
                        let _e224 = z_1;
                        let _e225 = z1_;
                        if (_e224 < _e225) {
                            let _e227 = z1_;
                            z2_ = _e227;
                            let _e228 = c1_;
                            c2_ = _e228;
                            let _e229 = a1_;
                            a2_ = _e229;
                            let _e230 = z_1;
                            z1_ = _e230;
                            let _e231 = col;
                            c1_ = _e231;
                            let _e232 = cov;
                            a1_ = _e232;
                        } else {
                            let _e233 = z_1;
                            let _e234 = z2_;
                            if (abs((_e233 - _e234)) < 0.0001f) {
                                let _e238 = c2_;
                                let _e239 = col;
                                let _e240 = cov;
                                let _e241 = a2_;
                                let _e242 = cov;
                                c2_ = mix(_e238, _e239, vec4((_e240 / max((_e241 + _e242), 0.0001f))));
                                let _e248 = a2_;
                                let _e249 = cov;
                                a2_ = min((_e248 + _e249), 1f);
                            } else {
                                let _e252 = z_1;
                                let _e253 = z2_;
                                if (_e252 < _e253) {
                                    let _e255 = z_1;
                                    z2_ = _e255;
                                    let _e256 = col;
                                    c2_ = _e256;
                                    let _e257 = cov;
                                    a2_ = _e257;
                                }
                            }
                        }
                    }
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e258 = k_2;
                    k_2 = (_e258 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e260 = i_2;
            i_2 = (_e260 + 1i);
        }
    }
    let _e262 = (*uv_2);
    param_20 = _e262;
    let _e263 = getToColor((&param_20));
    bg = _e263;
    let _e264 = bg;
    let _e266 = (_e264.xyz * 0.3f);
    bg[0u] = _e266.x;
    bg[1u] = _e266.y;
    bg[2u] = _e266.z;
    let _e273 = a2_;
    let _e275 = a1_;
    if ((_e273 > 0f) && (_e275 < 1f)) {
        let _e278 = P_2;
        param_21 = _e278;
        let _e279 = z2_;
        param_22 = _e279;
        let _e280 = n_3;
        param_23 = _e280;
        let _e281 = w_2;
        param_24 = _e281;
        let _e282 = shadowAt((&param_21), (&param_22), (&param_23), (&param_24));
        let _e285 = c2_;
        let _e287 = (_e285.xyz * (1f - (0.6f * _e282)));
        c2_[0u] = _e287.x;
        c2_[1u] = _e287.y;
        c2_[2u] = _e287.z;
    }
    let _e294 = a1_;
    if (_e294 > 0f) {
        let _e296 = P_2;
        param_25 = _e296;
        let _e297 = z1_;
        param_26 = _e297;
        let _e298 = n_3;
        param_27 = _e298;
        let _e299 = w_2;
        param_28 = _e299;
        let _e300 = shadowAt((&param_25), (&param_26), (&param_27), (&param_28));
        let _e303 = c1_;
        let _e305 = (_e303.xyz * (1f - (0.6f * _e300)));
        c1_[0u] = _e305.x;
        c1_[1u] = _e305.y;
        c1_[2u] = _e305.z;
    }
    let _e312 = bg;
    let _e313 = c2_;
    let _e314 = a2_;
    let _e317 = c1_;
    let _e318 = a1_;
    return mix(mix(_e312, _e313, vec4(_e314)), _e317, vec4(_e318));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.slats = params.slats;
    uniforms.depth = params.depth;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
