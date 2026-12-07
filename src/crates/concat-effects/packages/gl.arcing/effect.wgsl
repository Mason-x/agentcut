// Adapted from gl-transitions@3.7.0 (Arcing)
struct Params {
    gap: f32,
    crackle: f32,
    glow_color: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    gap: f32,
    crackle: f32,
    glowColor: vec4<f32>,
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

fn acHash(p: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e88 = (*p);
    p3_ = fract((_e88.xyx * 0.1031f));
    let _e92 = p3_;
    let _e93 = p3_;
    let _e98 = p3_;
    p3_ = (_e98 + vec3(dot(_e92, (_e93.yzx + vec3(33.33f)))));
    let _e102 = p3_[0u];
    let _e104 = p3_[1u];
    let _e107 = p3_[2u];
    return fract(((_e102 + _e104) * _e107));
}

fn acZig(x: ptr<function, f32>, y: ptr<function, f32>) -> f32 {
    var i: f32;
    var param: vec2<f32>;
    var param_1: vec2<f32>;

    let _e91 = (*x);
    i = floor(_e91);
    let _e93 = i;
    let _e94 = (*y);
    param = vec2<f32>(_e93, _e94);
    let _e96 = acHash((&param));
    let _e97 = i;
    let _e99 = (*y);
    param_1 = vec2<f32>((_e97 + 1f), _e99);
    let _e101 = acHash((&param_1));
    let _e102 = (*x);
    let _e103 = i;
    return ((mix(_e96, _e101, (_e102 - _e103)) * 2f) - 1f);
}

fn acStrike(id: ptr<function, f32>) -> f32 {
    let _e87 = (*id);
    return (0.02f + (0.78f * _e87));
}

fn acHash3(p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
    var p3_1: vec3<f32>;

    let _e88 = (*p_1);
    p3_1 = fract((_e88.xyx * vec3<f32>(0.1031f, 0.103f, 0.0973f)));
    let _e92 = p3_1;
    let _e93 = p3_1;
    let _e98 = p3_1;
    p3_1 = (_e98 + vec3(dot(_e92, (_e93.yxz + vec3(33.33f)))));
    let _e101 = p3_1;
    let _e103 = p3_1;
    let _e106 = p3_1;
    return fract(((_e101.xxy + _e103.yzz) * _e106.zyx));
}

fn acNode(c: ptr<function, vec2<f32>>) -> vec3<f32> {
    var h: vec3<f32>;
    var param_2: vec2<f32>;

    let _e89 = (*c);
    param_2 = _e89;
    let _e90 = acHash3((&param_2));
    h = _e90;
    let _e91 = (*c);
    let _e94 = h;
    let _e99 = uniforms.gap;
    let _e100 = (((_e91 + vec2(0.3f)) + (_e94.xy * 0.4f)) * _e99);
    let _e102 = h[2u];
    return vec3<f32>(_e100.x, _e100.y, _e102);
}

fn acFlash(q: ptr<function, vec2<f32>>, cell: ptr<function, vec2<f32>>, key: ptr<function, f32>, t: ptr<function, f32>, f3_: ptr<function, f32>) -> vec2<f32> {
    var n: f32;
    var keep: f32;
    var j: f32;
    var i_1: f32;
    var k: f32;
    var c_1: vec2<f32>;
    var a: vec3<f32>;
    var param_3: vec2<f32>;
    var a1_: vec3<f32>;
    var param_4: vec2<f32>;
    var b: vec3<f32>;
    var param_5: vec2<f32>;
    var b1_: vec3<f32>;
    var param_6: vec2<f32>;
    var p0_: vec3<f32>;
    var p1_: vec3<f32>;
    var local: vec3<f32>;
    var local_1: vec3<f32>;
    var id_1: f32;
    var te: f32;
    var param_7: f32;
    var flash: f32;
    var e: vec2<f32>;
    var rel: vec2<f32>;
    var ee: f32;
    var len: f32;
    var sc: f32;
    var perp: f32;
    var st: f32;
    var off: f32;
    var param_8: f32;
    var param_9: f32;
    var param_10: f32;
    var param_11: f32;
    var dl: f32;
    var d: f32;
    var local_2: f32;
    var buzz: f32;
    var param_12: vec2<f32>;
    var phi_461_: bool;

    let _e130 = (*key);
    let _e131 = (*key);
    n = (_e130 - (32f * floor((_e131 / 32f))));
    let _e136 = (*f3_);
    let _e139 = (*key);
    keep = clamp(((floor((_e136 / 32f)) - floor((_e139 / 32f))) / 64f), 0f, 1f);
    let _e145 = n;
    j = floor(((_e145 + 0.5f) / 9f));
    let _e149 = n;
    let _e150 = j;
    i_1 = floor((((_e149 - (9f * _e150)) + 0.5f) / 3f));
    let _e156 = n;
    let _e157 = j;
    let _e160 = i_1;
    k = ((_e156 - (9f * _e157)) - (3f * _e160));
    let _e163 = (*cell);
    let _e164 = i_1;
    let _e165 = j;
    c_1 = (_e163 + vec2<f32>(_e164, _e165));
    let _e168 = c_1;
    param_3 = _e168;
    let _e169 = acNode((&param_3));
    a = _e169;
    let _e170 = c_1;
    param_4 = (_e170 + vec2<f32>(1f, 0f));
    let _e172 = acNode((&param_4));
    a1_ = _e172;
    let _e173 = c_1;
    param_5 = (_e173 + vec2<f32>(0f, 1f));
    let _e175 = acNode((&param_5));
    b = _e175;
    let _e176 = c_1;
    param_6 = (_e176 + vec2<f32>(1f, 1f));
    let _e178 = acNode((&param_6));
    b1_ = _e178;
    let _e179 = k;
    let _e180 = (_e179 > 1.5f);
    phi_461_ = _e180;
    if _e180 {
        let _e182 = a[2u];
        phi_461_ = (_e182 >= 0.5f);
    }
    let _e185 = phi_461_;
    let _e186 = a1_;
    let _e187 = a;
    p0_ = select(_e187, _e186, vec3(_e185));
    let _e190 = k;
    if (_e190 < 0.5f) {
        let _e192 = a1_;
        local = _e192;
    } else {
        let _e193 = k;
        if (_e193 < 1.5f) {
            let _e195 = b;
            local_1 = _e195;
        } else {
            let _e197 = a[2u];
            let _e199 = b1_;
            let _e200 = b;
            local_1 = select(_e200, _e199, vec3((_e197 < 0.5f)));
        }
        let _e203 = local_1;
        local = _e203;
    }
    let _e204 = local;
    p1_ = _e204;
    let _e206 = p0_[2u];
    let _e208 = p1_[2u];
    id_1 = fract((_e206 + (_e208 * 1.618f)));
    let _e212 = id_1;
    param_7 = _e212;
    let _e213 = acStrike((&param_7));
    te = _e213;
    let _e214 = te;
    let _e216 = te;
    let _e219 = uniforms.progress;
    let _e221 = te;
    let _e223 = te;
    let _e226 = uniforms.progress;
    flash = (smoothstep((_e214 - 0.004f), (_e216 + 0.004f), _e219) * (1f - smoothstep((_e221 + 0.03f), (_e223 + 0.11f), _e226)));
    let _e230 = p1_;
    let _e232 = p0_;
    e = (_e230.xy - _e232.xy);
    let _e235 = (*q);
    let _e236 = p0_;
    rel = (_e235 - _e236.xy);
    let _e239 = e;
    let _e240 = e;
    ee = dot(_e239, _e240);
    let _e242 = ee;
    len = sqrt(_e242);
    let _e244 = rel;
    let _e245 = e;
    let _e247 = ee;
    sc = (dot(_e244, _e245) / _e247);
    let _e250 = e[0u];
    let _e252 = rel[1u];
    let _e255 = e[1u];
    let _e257 = rel[0u];
    let _e260 = len;
    perp = (((_e250 * _e252) - (_e255 * _e257)) / _e260);
    let _e262 = (*t);
    let _e266 = c_1[0u];
    let _e270 = c_1[1u];
    let _e273 = k;
    st = ((((floor(_e262) * 37f) + (_e266 * 5f)) + (_e270 * 11f)) + _e273);
    let _e275 = len;
    let _e278 = uniforms.crackle;
    let _e280 = sc;
    let _e285 = sc;
    param_8 = (_e285 * 6f);
    let _e287 = st;
    param_9 = _e287;
    let _e288 = acZig((&param_8), (&param_9));
    let _e290 = sc;
    let _e292 = st;
    param_10 = (_e290 * 17f);
    param_11 = (_e292 + 19f);
    let _e294 = acZig((&param_10), (&param_11));
    off = ((((_e275 * 0.16f) * _e278) * sin((3.14159f * clamp(_e280, 0f, 1f)))) * ((0.65f * _e288) + (0.35f * _e294)));
    let _e298 = rel;
    let _e299 = e;
    let _e300 = sc;
    dl = length((_e298 - (_e299 * clamp(_e300, 0f, 1f))));
    let _e305 = sc;
    let _e307 = sc;
    if ((_e305 < 0f) || (_e307 > 1f)) {
        let _e310 = dl;
        local_2 = _e310;
    } else {
        let _e311 = perp;
        let _e312 = off;
        local_2 = abs((_e311 - _e312));
    }
    let _e315 = local_2;
    d = _e315;
    let _e316 = flash;
    let _e317 = st;
    param_12 = vec2<f32>(_e317, 7f);
    let _e319 = acHash((&param_12));
    let _e324 = uniforms.gap;
    let _e327 = uniforms.gap;
    let _e329 = dl;
    buzz = ((_e316 * (0.55f + (0.45f * _e319))) * (1f - smoothstep((0.5f * _e324), (0.78f * _e327), _e329)));
    let _e333 = keep;
    let _e334 = buzz;
    let _e336 = d;
    let _e339 = d;
    let _e345 = d;
    return (vec2<f32>(((1f - smoothstep(0f, 0.003f, _e336)) + (0.5f * exp((-(_e339) / 0.005f)))), exp((-(_e345) / 0.035f))) * (_e333 * _e334));
}

fn acSeg(q_1: ptr<function, vec2<f32>>, a_1: ptr<function, vec3<f32>>, b_1: ptr<function, vec3<f32>>, rag: ptr<function, f32>) -> vec2<f32> {
    var e_1: vec2<f32>;
    var rel_1: vec2<f32>;
    var dl_1: f32;
    var te_1: f32;
    var param_13: f32;
    var g: f32;
    var lit: f32;
    var late: f32;
    var rad: f32;
    var on: f32;

    let _e100 = (*b_1);
    let _e102 = (*a_1);
    e_1 = (_e100.xy - _e102.xy);
    let _e105 = (*q_1);
    let _e106 = (*a_1);
    rel_1 = (_e105 - _e106.xy);
    let _e109 = rel_1;
    let _e110 = e_1;
    let _e111 = rel_1;
    let _e112 = e_1;
    let _e114 = e_1;
    let _e115 = e_1;
    dl_1 = length((_e109 - (_e110 * clamp((dot(_e111, _e112) / dot(_e114, _e115)), 0f, 1f))));
    let _e122 = dl_1;
    let _e124 = uniforms.gap;
    if (_e122 > (0.78f * _e124)) {
        return vec2<f32>(1f, 1000f);
    }
    let _e128 = (*a_1)[2u];
    let _e130 = (*b_1)[2u];
    param_13 = fract((_e128 + (_e130 * 1.618f)));
    let _e134 = acStrike((&param_13));
    te_1 = _e134;
    let _e136 = uniforms.progress;
    let _e137 = te_1;
    let _e139 = te_1;
    g = clamp(((_e136 - _e137) / min(0.5f, (1f - _e139))), 0f, 1f);
    let _e144 = g;
    lit = min((_e144 * 20f), 1f);
    let _e148 = uniforms.progress;
    late = smoothstep(0.66f, 0.96f, _e148);
    let _e151 = uniforms.gap;
    let _e152 = g;
    let _e154 = g;
    let _e158 = late;
    let _e161 = lit;
    let _e166 = lit;
    rad = (((_e151 * (((0.5f * _e152) * (0.4f + (0.6f * _e154))) + ((0.03f + (0.17f * _e158)) * _e161))) - 0.006f) - (0.05f * (1f - _e166)));
    let _e171 = uniforms.progress;
    let _e172 = te_1;
    let _e177 = dl_1;
    on = select(1000f, _e177, (abs(((_e171 - _e172) - 0.053f)) < 0.058f));
    let _e179 = dl_1;
    let _e180 = (*rag);
    let _e181 = g;
    let _e185 = late;
    let _e190 = rad;
    let _e192 = on;
    return vec2<f32>(((_e179 + ((_e180 * min((_e181 * 4f), 1f)) * (1f - (0.5f * _e185)))) - _e190), _e192);
}

fn acNoise(p_2: ptr<function, vec2<f32>>) -> f32 {
    var i_2: vec2<f32>;
    var f: vec2<f32>;
    var param_14: vec2<f32>;
    var param_15: vec2<f32>;
    var param_16: vec2<f32>;
    var param_17: vec2<f32>;

    let _e93 = (*p_2);
    i_2 = floor(_e93);
    let _e95 = (*p_2);
    let _e96 = i_2;
    f = (_e95 - _e96);
    let _e98 = f;
    let _e99 = f;
    let _e101 = f;
    f = ((_e98 * _e99) * (vec2(3f) - (_e101 * 2f)));
    let _e106 = i_2;
    param_14 = _e106;
    let _e107 = acHash((&param_14));
    let _e108 = i_2;
    param_15 = (_e108 + vec2<f32>(1f, 0f));
    let _e110 = acHash((&param_15));
    let _e112 = f[0u];
    let _e114 = i_2;
    param_16 = (_e114 + vec2<f32>(0f, 1f));
    let _e116 = acHash((&param_16));
    let _e117 = i_2;
    param_17 = (_e117 + vec2<f32>(1f, 1f));
    let _e119 = acHash((&param_17));
    let _e121 = f[0u];
    let _e124 = f[1u];
    return ((mix(mix(_e107, _e110, _e112), mix(_e116, _e119, _e121), _e124) * 2f) - 1f);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var q_2: vec2<f32>;
    var cell_1: vec2<f32>;
    var rag_1: f32;
    var param_18: vec2<f32>;
    var param_19: vec2<f32>;
    var burn: f32;
    var f1_: f32;
    var f2_: f32;
    var f3_1: f32;
    var j_1: i32;
    var c_2: vec2<f32>;
    var a_2: vec3<f32>;
    var param_20: vec2<f32>;
    var b_2: vec3<f32>;
    var param_21: vec2<f32>;
    var i_3: i32;
    var a1_1: vec3<f32>;
    var param_22: vec2<f32>;
    var b1_1: vec3<f32>;
    var param_23: vec2<f32>;
    var d0_: vec3<f32>;
    var d1_: vec3<f32>;
    var k_1: i32;
    var r: vec2<f32>;
    var local_3: vec3<f32>;
    var param_24: vec2<f32>;
    var param_25: vec3<f32>;
    var param_26: vec3<f32>;
    var param_27: f32;
    var key_1: f32;
    var local_4: f32;
    var t_1: f32;
    var arc: vec2<f32>;
    var param_28: vec2<f32>;
    var param_29: vec2<f32>;
    var param_30: f32;
    var param_31: f32;
    var param_32: f32;
    var param_33: vec2<f32>;
    var param_34: vec2<f32>;
    var param_35: f32;
    var param_36: f32;
    var param_37: f32;
    var m: f32;
    var reveal: f32;
    var rim: f32;
    var col: vec4<f32>;
    var param_38: vec2<f32>;
    var param_39: vec2<f32>;
    var ga: f32;
    var halo: f32;
    var light: vec3<f32>;

    let _e139 = (*uv_2);
    let _e141 = uniforms.ratio;
    q_2 = (_e139 * vec2<f32>(_e141, 1f));
    let _e144 = q_2;
    let _e146 = uniforms.gap;
    cell_1 = (floor(((_e144 / vec2(_e146)) - vec2(2.5f))) + vec2(1f));
    let _e155 = uniforms.gap;
    let _e156 = q_2;
    param_18 = (_e156 * 9f);
    let _e158 = acNoise((&param_18));
    let _e160 = q_2;
    param_19 = ((_e160 * 40f) + vec2(5f));
    let _e164 = acNoise((&param_19));
    rag_1 = (_e155 * ((0.1f * _e158) + (0.04f * _e164)));
    burn = 1f;
    f1_ = 1000000f;
    f2_ = 1000000f;
    f3_1 = 1000000f;
    j_1 = 0i;
    loop {
        let _e168 = j_1;
        if (_e168 < 3i) {
            let _e170 = cell_1;
            let _e171 = j_1;
            c_2 = (_e170 + vec2<f32>(0f, f32(_e171)));
            let _e175 = c_2;
            param_20 = _e175;
            let _e176 = acNode((&param_20));
            a_2 = _e176;
            let _e177 = c_2;
            param_21 = (_e177 + vec2<f32>(0f, 1f));
            let _e179 = acNode((&param_21));
            b_2 = _e179;
            i_3 = 0i;
            loop {
                let _e180 = i_3;
                if (_e180 < 3i) {
                    let _e182 = c_2;
                    param_22 = (_e182 + vec2<f32>(1f, 0f));
                    let _e184 = acNode((&param_22));
                    a1_1 = _e184;
                    let _e185 = c_2;
                    param_23 = (_e185 + vec2<f32>(1f, 1f));
                    let _e187 = acNode((&param_23));
                    b1_1 = _e187;
                    let _e189 = a_2[2u];
                    let _e191 = a_2;
                    let _e192 = a1_1;
                    d0_ = select(_e192, _e191, vec3((_e189 < 0.5f)));
                    let _e196 = a_2[2u];
                    let _e198 = b1_1;
                    let _e199 = b_2;
                    d1_ = select(_e199, _e198, vec3((_e196 < 0.5f)));
                    k_1 = 0i;
                    loop {
                        let _e202 = k_1;
                        if (_e202 < 3i) {
                            let _e204 = k_1;
                            let _e206 = d0_;
                            let _e207 = a_2;
                            let _e210 = k_1;
                            if (_e210 == 0i) {
                                let _e212 = a1_1;
                                local_3 = _e212;
                            } else {
                                let _e213 = k_1;
                                let _e215 = b_2;
                                let _e216 = d1_;
                                local_3 = select(_e216, _e215, vec3((_e213 == 1i)));
                            }
                            let _e219 = q_2;
                            param_24 = _e219;
                            param_25 = select(_e207, _e206, vec3((_e204 == 2i)));
                            let _e220 = local_3;
                            param_26 = _e220;
                            let _e221 = rag_1;
                            param_27 = _e221;
                            let _e222 = acSeg((&param_24), (&param_25), (&param_26), (&param_27));
                            r = _e222;
                            let _e223 = burn;
                            let _e225 = r[0u];
                            burn = min(_e223, _e225);
                            let _e228 = r[1u];
                            if (_e228 < 100f) {
                                let _e231 = r[1u];
                                let _e235 = j_1;
                                let _e237 = i_3;
                                let _e240 = k_1;
                                local_4 = ((floor((_e231 * 4096f)) * 32f) + f32((((_e235 * 9i) + (_e237 * 3i)) + _e240)));
                            } else {
                                local_4 = 1000000f;
                            }
                            let _e244 = local_4;
                            key_1 = _e244;
                            let _e245 = f3_1;
                            let _e246 = f2_;
                            let _e247 = key_1;
                            f3_1 = min(_e245, max(_e246, _e247));
                            let _e250 = f2_;
                            let _e251 = f1_;
                            let _e252 = key_1;
                            f2_ = min(_e250, max(_e251, _e252));
                            let _e255 = f1_;
                            let _e256 = key_1;
                            f1_ = min(_e255, _e256);
                            continue;
                        } else {
                            break;
                        }
                        continuing {
                            let _e258 = k_1;
                            k_1 = (_e258 + 1i);
                        }
                    }
                    let _e260 = a1_1;
                    a_2 = _e260;
                    let _e261 = b1_1;
                    b_2 = _e261;
                    let _e263 = c_2[0u];
                    c_2[0u] = (_e263 + 1f);
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e266 = i_3;
                    i_3 = (_e266 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e268 = j_1;
            j_1 = (_e268 + 1i);
        }
    }
    let _e271 = uniforms.progress;
    t_1 = (_e271 * 47f);
    arc = vec2<f32>(0f, 0f);
    let _e273 = f1_;
    if (_e273 < 100000f) {
        let _e275 = q_2;
        param_28 = _e275;
        let _e276 = cell_1;
        param_29 = _e276;
        let _e277 = f1_;
        param_30 = _e277;
        let _e278 = t_1;
        param_31 = _e278;
        let _e279 = f3_1;
        param_32 = _e279;
        let _e280 = acFlash((&param_28), (&param_29), (&param_30), (&param_31), (&param_32));
        let _e281 = arc;
        arc = (_e281 + _e280);
    }
    let _e283 = f2_;
    if (_e283 < 100000f) {
        let _e285 = q_2;
        param_33 = _e285;
        let _e286 = cell_1;
        param_34 = _e286;
        let _e287 = f2_;
        param_35 = _e287;
        let _e288 = t_1;
        param_36 = _e288;
        let _e289 = f3_1;
        param_37 = _e289;
        let _e290 = acFlash((&param_33), (&param_34), (&param_35), (&param_36), (&param_37));
        let _e291 = arc;
        arc = (_e291 + _e290);
    }
    let _e293 = burn;
    m = _e293;
    let _e294 = m;
    reveal = (1f - smoothstep(-0.004f, 0.004f, _e294));
    let _e297 = m;
    let _e303 = uniforms.progress;
    let _e307 = uniforms.progress;
    rim = ((exp((-(abs(_e297)) / 0.007f)) * smoothstep(0f, 0.06f, _e303)) * (1f - smoothstep(0.7f, 1f, _e307)));
    let _e311 = (*uv_2);
    param_38 = _e311;
    let _e312 = getFromColor((&param_38));
    let _e313 = (*uv_2);
    param_39 = _e313;
    let _e314 = getToColor((&param_39));
    let _e315 = reveal;
    col = mix(_e312, _e314, vec4(_e315));
    let _e320 = uniforms.glowColor[3u];
    ga = _e320;
    let _e322 = arc[1u];
    let _e324 = ga;
    halo = (min(_e322, 2f) * _e324);
    let _e326 = col;
    let _e328 = halo;
    let _e332 = min((_e326.xyz * (1f + (0.4f * _e328))), vec3<f32>(1f, 1f, 1f));
    col[0u] = _e332.x;
    col[1u] = _e332.y;
    col[2u] = _e332.z;
    let _e340 = uniforms.glowColor;
    let _e342 = rim;
    let _e344 = ga;
    let _e346 = halo;
    let _e351 = uniforms.glowColor;
    let _e356 = arc[0u];
    let _e359 = ga;
    light = clamp(((_e340.xyz * (((_e342 * 1.2f) * _e344) + (_e346 * 0.4f))) + ((mix(_e351.xyz, vec3<f32>(1f, 1f, 1f), vec3(0.85f)) * min(_e356, 1.5f)) * _e359)), vec3(0f), vec3(1f));
    let _e365 = light;
    let _e366 = col;
    let _e371 = col;
    let _e373 = (_e371.xyz + (_e365 * (vec3(1f) - _e366.xyz)));
    col[0u] = _e373.x;
    col[1u] = _e373.y;
    col[2u] = _e373.z;
    let _e380 = col;
    return _e380;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.gap = params.gap;
    uniforms.crackle = params.crackle;
    uniforms.glowColor = params.glow_color;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
