// Adapted from gl-transitions@3.7.0 (FiveTriangles)
struct GlUniforms {
    progress: f32,
    ratio: f32,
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

fn fold(p: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e54 = (*p);
    let _e55 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e54 - (floor((_e54 / _e55)) * _e55)))));
}

fn cross2(a: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>) -> f32 {
    let _e56 = (*a)[0u];
    let _e58 = (*b)[1u];
    let _e61 = (*a)[1u];
    let _e63 = (*b)[0u];
    return ((_e56 * _e58) - (_e61 * _e63));
}

fn inside(p_1: ptr<function, vec2<f32>>, r: ptr<function, vec2<f32>>, l: ptr<function, vec2<f32>>, s: ptr<function, vec2<f32>>) -> bool {
    var d: vec3<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<f32>;
    var param_5: vec2<f32>;
    var param_6: vec2<f32>;
    var param_7: vec2<f32>;

    let _e66 = (*l);
    let _e67 = (*r);
    let _e69 = (*p_1);
    let _e70 = (*r);
    param = (_e66 - _e67);
    param_1 = (_e69 - _e70);
    let _e72 = cross2((&param), (&param_1));
    let _e73 = (*s);
    let _e74 = (*l);
    let _e76 = (*p_1);
    let _e77 = (*l);
    param_2 = (_e73 - _e74);
    param_3 = (_e76 - _e77);
    let _e79 = cross2((&param_2), (&param_3));
    let _e80 = (*r);
    let _e81 = (*s);
    let _e83 = (*p_1);
    let _e84 = (*s);
    param_4 = (_e80 - _e81);
    param_5 = (_e83 - _e84);
    let _e86 = cross2((&param_4), (&param_5));
    let _e88 = (*l);
    let _e89 = (*r);
    let _e91 = (*s);
    let _e92 = (*r);
    param_6 = (_e88 - _e89);
    param_7 = (_e91 - _e92);
    let _e94 = cross2((&param_6), (&param_7));
    d = (vec3<f32>(_e72, _e79, _e86) * _e94);
    let _e97 = d[0u];
    let _e99 = d[1u];
    let _e101 = d[2u];
    return (min(_e97, min(_e99, _e101)) >= 0f);
}

fn tri(p_2: ptr<function, vec2<f32>>, r_1: ptr<function, vec2<f32>>, l_1: ptr<function, vec2<f32>>, s_1: ptr<function, vec2<f32>>, k: ptr<function, f32>) -> f32 {
    var d_1: vec3<f32>;
    var param_8: vec2<f32>;
    var param_9: vec2<f32>;
    var param_10: vec2<f32>;
    var param_11: vec2<f32>;
    var param_12: vec2<f32>;
    var param_13: vec2<f32>;
    var param_14: vec2<f32>;
    var param_15: vec2<f32>;

    let _e67 = (*l_1);
    let _e68 = (*r_1);
    let _e70 = (*p_2);
    let _e71 = (*r_1);
    param_8 = (_e67 - _e68);
    param_9 = (_e70 - _e71);
    let _e73 = cross2((&param_8), (&param_9));
    let _e75 = (*s_1);
    let _e76 = (*l_1);
    let _e78 = (*p_2);
    let _e79 = (*l_1);
    param_10 = (_e75 - _e76);
    param_11 = (_e78 - _e79);
    let _e81 = cross2((&param_10), (&param_11));
    let _e83 = (*r_1);
    let _e84 = (*s_1);
    let _e86 = (*p_2);
    let _e87 = (*s_1);
    param_12 = (_e83 - _e84);
    param_13 = (_e86 - _e87);
    let _e89 = cross2((&param_12), (&param_13));
    let _e91 = (*k);
    d_1 = (vec3<f32>((_e73 * 0.5f), (_e81 * 0.4472136f), _e89) / vec3(_e91));
    let _e94 = (*l_1);
    let _e95 = (*r_1);
    let _e97 = (*s_1);
    let _e98 = (*r_1);
    param_14 = (_e94 - _e95);
    param_15 = (_e97 - _e98);
    let _e100 = cross2((&param_14), (&param_15));
    let _e103 = d_1;
    d_1 = (_e103 * -(sign(_e100)));
    let _e106 = d_1[0u];
    let _e108 = d_1[1u];
    let _e110 = d_1[2u];
    return max(_e106, max(_e108, _e110));
}

fn gl_hash(p_3: ptr<function, vec2<f32>>) -> f32 {
    var q: vec3<f32>;

    let _e55 = (*p_3);
    q = fract((_e55.xyx * vec3<f32>(0.1031f, 0.103f, 0.0973f)));
    let _e59 = q;
    let _e60 = q;
    let _e65 = q;
    q = (_e65 + vec3(dot(_e59, (_e60.yzx + vec3(33.33f)))));
    let _e69 = q[0u];
    let _e71 = q[1u];
    let _e74 = q[2u];
    return fract(((_e69 + _e71) * _e74));
}

fn tile(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var asp: vec2<f32>;
    var big: f32;
    var p_4: vec2<f32>;
    var ang: f32;
    var r_2: vec2<f32>;
    var l_2: vec2<f32>;
    var s_2: vec2<f32>;
    var size: f32;
    var q_1: vec2<f32>;
    var id: f32;
    var late: bool;
    var i: i32;
    var f: f32;
    var h: f32;
    var param_16: vec2<f32>;
    var H: vec2<f32>;
    var a_1: vec2<f32>;
    var b_1: vec2<f32>;
    var c: vec2<f32>;
    var off: f32;
    var param_17: vec2<f32>;
    var param_18: vec2<f32>;
    var param_19: vec2<f32>;
    var param_20: vec2<f32>;
    var param_21: f32;
    var lev: f32;
    var m: f32;
    var R: vec2<f32>;
    var L: vec2<f32>;
    var S: vec2<f32>;
    var child: f32;
    var param_22: vec2<f32>;
    var param_23: vec2<f32>;
    var param_24: vec2<f32>;
    var param_25: vec2<f32>;
    var param_26: vec2<f32>;
    var param_27: vec2<f32>;
    var param_28: vec2<f32>;
    var param_29: vec2<f32>;
    var param_30: vec2<f32>;
    var param_31: vec2<f32>;
    var param_32: vec2<f32>;
    var param_33: vec2<f32>;
    var param_34: vec2<f32>;
    var param_35: vec2<f32>;
    var param_36: vec2<f32>;
    var param_37: vec2<f32>;
    var m_1: f32;
    var param_38: vec2<f32>;
    var param_39: vec2<f32>;
    var k_1: vec2<f32>;
    var param_40: vec2<f32>;
    var c_1: vec4<f32>;
    var local: vec4<f32>;
    var param_41: vec2<f32>;
    var param_42: vec2<f32>;

    let _e111 = uniforms.ratio;
    asp = vec2<f32>(_e111, 1f);
    let _e114 = uniforms.ratio;
    big = max(_e114, 1f);
    let _e116 = (*uv_2);
    let _e119 = asp;
    let _e121 = big;
    p_4 = (((_e116 - vec2(0.5f)) * _e119) / vec2(_e121));
    ang = 0.5f;
    let _e124 = ang;
    let _e126 = ang;
    let _e128 = ang;
    let _e131 = ang;
    let _e136 = p_4;
    p_4 = (mat2x2<f32>(vec2<f32>(cos(_e124), sin(_e126)), vec2<f32>(-(sin(_e128)), cos(_e131))) * _e136);
    r_2 = vec2<f32>(-0.9f, -0.75f);
    let _e138 = r_2;
    l_2 = (_e138 + vec2<f32>(4f, 0f));
    let _e140 = r_2;
    s_2 = (_e140 + vec2<f32>(0f, 2f));
    size = 2f;
    q_1 = vec2<f32>(0f, 0f);
    id = 0f;
    late = false;
    i = 0i;
    loop {
        let _e142 = i;
        if (_e142 < 8i) {
            let _e144 = i;
            f = f32(_e144);
            let _e146 = r_2;
            let _e148 = l_2;
            let _e151 = s_2;
            q_1 = (((_e146 * 0.375f) + (_e148 * 0.375f)) + (_e151 * 0.25f));
            let _e154 = id;
            let _e155 = f;
            param_16 = vec2<f32>(_e154, _e155);
            let _e157 = gl_hash((&param_16));
            h = _e157;
            let _e158 = s_2;
            let _e159 = l_2;
            H = mix(_e158, _e159, vec2(0.2f));
            let _e162 = H;
            let _e163 = l_2;
            a_1 = ((_e162 + _e163) * 0.5f);
            let _e166 = H;
            let _e167 = r_2;
            b_1 = ((_e166 + _e167) * 0.5f);
            let _e170 = l_2;
            let _e171 = r_2;
            c = ((_e170 + _e171) * 0.5f);
            let _e174 = size;
            let _e176 = p_4;
            param_17 = _e176;
            let _e177 = c;
            param_18 = _e177;
            let _e178 = b_1;
            param_19 = _e178;
            let _e179 = a_1;
            param_20 = _e179;
            param_21 = (_e174 * 0.4472136f);
            let _e180 = tri((&param_17), (&param_18), (&param_19), (&param_20), (&param_21));
            off = _e180;
            let _e181 = i;
            if (_e181 == 2i) {
                let _e183 = off;
                let _e184 = size;
                let _e186 = uniforms.progress;
                let _e188 = h;
                late = (_e183 < (_e184 * ((1.3f * smoothstep(0f, 0.16f, ((_e186 - 0.38f) - (0.12f * _e188)))) - 0.2f)));
            }
            let _e196 = f;
            lev = (7f - _e196);
            let _e198 = late;
            let _e200 = i;
            if (!(_e198) && (_e200 > 1i)) {
                let _e204 = uniforms.progress;
                let _e206 = lev;
                let _e209 = h;
                m = smoothstep(0f, 1f, ((((_e204 - 0.02f) - (0.062f * _e206)) - (0.05f * _e209)) / 0.07f));
                let _e214 = off;
                let _e215 = size;
                let _e216 = m;
                if (_e214 < (_e215 * ((1.3f * _e216) - 0.2f))) {
                    break;
                }
            }
            let _e221 = c;
            R = _e221;
            let _e222 = b_1;
            L = _e222;
            let _e223 = a_1;
            S = _e223;
            child = 4f;
            let _e224 = p_4;
            param_22 = _e224;
            let _e225 = H;
            param_23 = _e225;
            let _e226 = r_2;
            param_24 = _e226;
            let _e227 = s_2;
            param_25 = _e227;
            let _e228 = inside((&param_22), (&param_23), (&param_24), (&param_25));
            if _e228 {
                let _e229 = H;
                R = _e229;
                let _e230 = r_2;
                L = _e230;
                let _e231 = s_2;
                S = _e231;
                child = 0f;
            } else {
                let _e232 = p_4;
                param_26 = _e232;
                let _e233 = H;
                param_27 = _e233;
                let _e234 = a_1;
                param_28 = _e234;
                let _e235 = b_1;
                param_29 = _e235;
                let _e236 = inside((&param_26), (&param_27), (&param_28), (&param_29));
                if _e236 {
                    let _e237 = H;
                    R = _e237;
                    let _e238 = a_1;
                    L = _e238;
                    let _e239 = b_1;
                    S = _e239;
                    child = 1f;
                } else {
                    let _e240 = p_4;
                    param_30 = _e240;
                    let _e241 = a_1;
                    param_31 = _e241;
                    let _e242 = l_2;
                    param_32 = _e242;
                    let _e243 = c;
                    param_33 = _e243;
                    let _e244 = inside((&param_30), (&param_31), (&param_32), (&param_33));
                    if _e244 {
                        let _e245 = a_1;
                        R = _e245;
                        let _e246 = l_2;
                        L = _e246;
                        let _e247 = c;
                        S = _e247;
                        child = 2f;
                    } else {
                        let _e248 = p_4;
                        param_34 = _e248;
                        let _e249 = b_1;
                        param_35 = _e249;
                        let _e250 = c;
                        param_36 = _e250;
                        let _e251 = r_2;
                        param_37 = _e251;
                        let _e252 = inside((&param_34), (&param_35), (&param_36), (&param_37));
                        if _e252 {
                            let _e253 = b_1;
                            R = _e253;
                            let _e254 = c;
                            L = _e254;
                            let _e255 = r_2;
                            S = _e255;
                            child = 3f;
                        }
                    }
                }
            }
            let _e256 = R;
            r_2 = _e256;
            let _e257 = L;
            l_2 = _e257;
            let _e258 = S;
            s_2 = _e258;
            let _e259 = id;
            let _e261 = child;
            id = ((_e259 * 5f) + _e261);
            let _e263 = size;
            size = (_e263 * 0.4472136f);
            let _e265 = late;
            if _e265 {
                let _e267 = uniforms.progress;
                let _e269 = lev;
                let _e272 = h;
                m_1 = smoothstep(0f, 1f, ((((_e267 - 0.92f) + (0.062f * _e269)) - (0.05f * _e272)) / 0.08f));
                let _e277 = s_2;
                let _e278 = l_2;
                let _e280 = p_4;
                let _e281 = l_2;
                param_38 = (_e277 - _e278);
                param_39 = (_e280 - _e281);
                let _e283 = cross2((&param_38), (&param_39));
                let _e286 = size;
                let _e288 = size;
                let _e290 = m_1;
                if ((abs(_e283) * 0.4472136f) > (((0.9f * _e286) * _e288) * _e290)) {
                    break;
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e293 = i;
            i = (_e293 + 1i);
        }
    }
    let _e295 = ang;
    let _e297 = ang;
    let _e300 = ang;
    let _e302 = ang;
    let _e307 = q_1;
    q_1 = (mat2x2<f32>(vec2<f32>(cos(_e295), -(sin(_e297))), vec2<f32>(sin(_e300), cos(_e302))) * _e307);
    let _e309 = q_1;
    let _e310 = big;
    let _e312 = asp;
    param_40 = (((_e309 * _e310) / _e312) + vec2(0.5f));
    let _e316 = fold((&param_40));
    k_1 = _e316;
    let _e317 = late;
    if _e317 {
        let _e318 = k_1;
        param_41 = _e318;
        let _e319 = getToColor((&param_41));
        local = _e319;
    } else {
        let _e320 = k_1;
        param_42 = _e320;
        let _e321 = getFromColor((&param_42));
        local = _e321;
    }
    let _e322 = local;
    c_1 = _e322;
    let _e323 = c_1;
    let _e326 = c_1[3u];
    let _e327 = (_e323.xyz * _e326);
    let _e329 = c_1[3u];
    return vec4<f32>(_e327.x, _e327.y, _e327.z, _e329);
}

fn gl_transition(uv_3: ptr<function, vec2<f32>>) -> vec4<f32> {
    var e: vec2<f32>;
    var c_2: vec4<f32>;
    var param_43: vec2<f32>;
    var param_44: vec2<f32>;
    var u: f32;
    var local_1: vec4<f32>;
    var param_45: vec2<f32>;
    var param_46: vec2<f32>;

    let _e63 = uniforms.ratio;
    e = (vec2<f32>((1f / _e63), 1f) * 0.0004f);
    let _e67 = (*uv_3);
    let _e68 = e;
    param_43 = (_e67 + (_e68 * vec2<f32>(0.5f, 1f)));
    let _e71 = tile((&param_43));
    let _e72 = (*uv_3);
    let _e73 = e;
    param_44 = (_e72 - (_e73 * vec2<f32>(0.5f, 1f)));
    let _e76 = tile((&param_44));
    c_2 = (_e71 + _e76);
    let _e78 = c_2;
    let _e81 = c_2[3u];
    let _e84 = (_e78.xyz / vec3(max(_e81, 0.00001f)));
    let _e86 = c_2[3u];
    c_2 = vec4<f32>(_e84.x, _e84.y, _e84.z, (0.5f * _e86));
    let _e93 = uniforms.progress;
    u = (1f - abs(((2f * _e93) - 1f)));
    let _e99 = uniforms.progress;
    if (_e99 < 0.5f) {
        let _e101 = (*uv_3);
        param_45 = _e101;
        let _e102 = getFromColor((&param_45));
        local_1 = _e102;
    } else {
        let _e103 = (*uv_3);
        param_46 = _e103;
        let _e104 = getToColor((&param_46));
        local_1 = _e104;
    }
    let _e105 = local_1;
    let _e106 = c_2;
    let _e107 = u;
    return mix(_e105, _e106, vec4(smoothstep(0f, 0.1f, _e107)));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
