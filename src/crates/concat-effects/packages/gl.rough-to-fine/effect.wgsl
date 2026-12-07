// Adapted from gl-transitions@3.7.0 (RoughToFine)
struct Params {
    big: f32,
    kick: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    big: f32,
    kick: f32,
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

fn flatColor(square: ptr<function, vec3<f32>>) -> vec4<f32> {
    var s: vec4<f32>;
    var i: i32;
    var f: f32;
    var o: vec2<f32>;
    var c: vec4<f32>;
    var param: vec2<f32>;

    s = vec4<f32>(0f, 0f, 0f, 0f);
    i = 0i;
    loop {
        let _e54 = i;
        if (_e54 < 8i) {
            let _e56 = i;
            f = f32(_e56);
            let _e59 = (*square)[2u];
            let _e61 = f;
            let _e66 = f;
            let _e69 = f;
            o = (vec2<f32>(cos((_e66 * 2.4f)), sin((_e69 * 2.4f))) * ((0.35f * _e59) * sqrt(((_e61 + 0.5f) / 8f))));
            let _e74 = (*square);
            let _e76 = o;
            let _e79 = uniforms.ratio;
            param = clamp((((_e74.xy + _e76) / vec2<f32>(_e79, 1f)) + vec2(0.5f)), vec2(0f), vec2(1f));
            let _e87 = getToColor((&param));
            c = _e87;
            let _e88 = c;
            let _e91 = c[3u];
            let _e92 = (_e88.xyz * _e91);
            let _e94 = c[3u];
            let _e99 = s;
            s = (_e99 + vec4<f32>(_e92.x, _e92.y, _e92.z, _e94));
            continue;
        } else {
            break;
        }
        continuing {
            let _e101 = i;
            i = (_e101 + 1i);
        }
    }
    let _e103 = s;
    let _e106 = s[3u];
    let _e109 = (_e103.xyz / vec3(max(_e106, 0.0001f)));
    let _e111 = s[3u];
    return vec4<f32>(_e109.x, _e109.y, _e109.z, (_e111 / 8f));
}

fn hash3(p: ptr<function, vec3<f32>>) -> vec3<f32> {
    let _e48 = (*p);
    (*p) = fract((_e48 * vec3<f32>(0.1031f, 0.103f, 0.0973f)));
    let _e51 = (*p);
    let _e52 = (*p);
    let _e57 = (*p);
    (*p) = (_e57 + vec3(dot(_e51, (_e52.yxz + vec3(33.33f)))));
    let _e60 = (*p);
    let _e62 = (*p);
    let _e65 = (*p);
    return fract(((_e60.xxy + _e62.yxx) * _e65.zyx));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p_1: vec2<f32>;
    var top: vec3<f32>;
    var under: vec3<f32>;
    var edge: f32;
    var l: i32;
    var L: f32;
    var age: f32;
    var n: f32;
    var turn: f32;
    var r: vec2<f32>;
    var g: vec2<f32>;
    var c_1: vec2<f32>;
    var z1_: f32;
    var z2_: f32;
    var cov: f32;
    var e1_: vec2<f32>;
    var e2_: vec2<f32>;
    var i_1: i32;
    var o_1: vec2<f32>;
    var h: vec3<f32>;
    var param_1: vec3<f32>;
    var t: f32;
    var b: f32;
    var size: f32;
    var e: vec2<f32>;
    var v: vec2<f32>;
    var cv: f32;
    var s1_: vec3<f32>;
    var s2_: vec3<f32>;
    var c1_: vec4<f32>;
    var local: vec4<f32>;
    var param_2: vec3<f32>;
    var param_3: vec2<f32>;
    var c0_: vec4<f32>;
    var local_1: vec4<f32>;
    var param_4: vec3<f32>;
    var param_5: vec2<f32>;
    var param_6: vec2<f32>;
    var phi_397_: bool;
    var phi_415_: bool;

    let _e86 = (*uv_2);
    let _e90 = uniforms.ratio;
    p_1 = ((_e86 - vec2(0.5f)) * vec2<f32>(_e90, 1f));
    top = vec3<f32>(0f, 0f, 0f);
    under = vec3<f32>(0f, 0f, 0f);
    edge = 1f;
    l = 0i;
    loop {
        let _e93 = l;
        if (_e93 < 7i) {
            let _e95 = l;
            L = (6f - f32(_e95));
            let _e99 = uniforms.progress;
            let _e101 = L;
            age = ((_e99 - 0.01f) - (0.105f * _e101));
            let _e104 = age;
            if (_e104 <= 0f) {
                continue;
            }
            let _e107 = uniforms.big;
            let _e108 = L;
            n = (_e107 * pow(1.8f, _e108));
            let _e111 = L;
            turn = (0.42f + (0.9f * _e111));
            let _e114 = turn;
            let _e116 = turn;
            r = vec2<f32>(cos(_e114), sin(_e116));
            let _e120 = r[0u];
            let _e122 = p_1[0u];
            let _e125 = r[1u];
            let _e127 = p_1[1u];
            let _e131 = r[1u];
            let _e133 = p_1[0u];
            let _e136 = r[0u];
            let _e138 = p_1[1u];
            let _e142 = n;
            let _e144 = L;
            g = ((vec2<f32>(((_e120 * _e122) - (_e125 * _e127)), ((_e131 * _e133) + (_e136 * _e138))) * _e142) + vec2((_e144 * 7.31f)));
            let _e148 = g;
            c_1 = floor(_e148);
            z1_ = -1f;
            z2_ = -1f;
            cov = 0f;
            e1_ = vec2<f32>(0f, 0f);
            e2_ = vec2<f32>(0f, 0f);
            i_1 = 0i;
            loop {
                let _e150 = i_1;
                if (_e150 < 9i) {
                    let _e152 = c_1;
                    let _e153 = i_1;
                    let _e154 = f32(_e153);
                    let _e160 = i_1;
                    o_1 = (_e152 + vec2<f32>(((_e154 - (floor((_e154 / 3f)) * 3f)) - 1f), (floor((f32(_e160) / 3f)) - 1f)));
                    let _e167 = o_1;
                    let _e168 = L;
                    param_1 = vec3<f32>(_e167.x, _e167.y, (_e168 + 3f));
                    let _e173 = hash3((&param_1));
                    h = _e173;
                    let _e174 = age;
                    let _e176 = h[2u];
                    t = clamp(((_e174 - (0.13f * _e176)) / 0.13f), 0f, 1f);
                    let _e181 = t;
                    b = (_e181 - 1f);
                    let _e183 = b;
                    let _e184 = b;
                    let _e187 = uniforms.kick;
                    let _e190 = b;
                    let _e193 = uniforms.kick;
                    size = (0.86f * (1f + ((_e183 * _e184) * ((((_e187 * 2f) + 1f) * _e190) + (_e193 * 2f)))));
                    let _e199 = o_1;
                    let _e202 = h;
                    e = ((_e199 + vec2(0.5f)) + ((_e202.xy - vec2(0.5f)) * 0.7f));
                    let _e208 = g;
                    let _e209 = e;
                    v = abs((_e208 - _e209));
                    let _e213 = v[0u];
                    let _e215 = v[1u];
                    let _e217 = size;
                    let _e219 = n;
                    let _e224 = t;
                    cv = (clamp((0.5f - (((max(_e213, _e215) - _e217) / _e219) * 500f)), 0f, 1f) * step(0.0001f, _e224));
                    let _e227 = cv;
                    let _e228 = (_e227 > 0f);
                    phi_397_ = _e228;
                    if _e228 {
                        let _e230 = h[2u];
                        let _e231 = z1_;
                        phi_397_ = (_e230 > _e231);
                    }
                    let _e234 = phi_397_;
                    if _e234 {
                        let _e235 = z1_;
                        z2_ = _e235;
                        let _e236 = e1_;
                        e2_ = _e236;
                        let _e238 = h[2u];
                        z1_ = _e238;
                        let _e239 = e;
                        e1_ = _e239;
                        let _e240 = cv;
                        cov = _e240;
                    } else {
                        let _e241 = cv;
                        let _e242 = (_e241 > 0f);
                        phi_415_ = _e242;
                        if _e242 {
                            let _e244 = h[2u];
                            let _e245 = z2_;
                            phi_415_ = (_e244 > _e245);
                        }
                        let _e248 = phi_415_;
                        if _e248 {
                            let _e250 = h[2u];
                            z2_ = _e250;
                            let _e251 = e;
                            e2_ = _e251;
                        }
                    }
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e252 = i_1;
                    i_1 = (_e252 + 1i);
                }
            }
            let _e254 = z1_;
            if (_e254 >= 0f) {
                let _e256 = e1_;
                let _e257 = L;
                let _e261 = n;
                e1_ = ((_e256 - vec2((_e257 * 7.31f))) / vec2(_e261));
                let _e264 = e2_;
                let _e265 = L;
                let _e269 = n;
                e2_ = ((_e264 - vec2((_e265 * 7.31f))) / vec2(_e269));
                let _e273 = r[0u];
                let _e275 = e1_[0u];
                let _e278 = r[1u];
                let _e280 = e1_[1u];
                let _e284 = r[0u];
                let _e286 = e1_[1u];
                let _e289 = r[1u];
                let _e291 = e1_[0u];
                let _e294 = n;
                s1_ = vec3<f32>(((_e273 * _e275) + (_e278 * _e280)), ((_e284 * _e286) - (_e289 * _e291)), (1f / _e294));
                let _e298 = r[0u];
                let _e300 = e2_[0u];
                let _e303 = r[1u];
                let _e305 = e2_[1u];
                let _e309 = r[0u];
                let _e311 = e2_[1u];
                let _e314 = r[1u];
                let _e316 = e2_[0u];
                let _e319 = n;
                s2_ = vec3<f32>(((_e298 * _e300) + (_e303 * _e305)), ((_e309 * _e311) - (_e314 * _e316)), (1f / _e319));
                let _e323 = top[2u];
                if (_e323 > 0f) {
                    let _e325 = s1_;
                    under = _e325;
                    break;
                }
                let _e326 = s1_;
                top = _e326;
                let _e327 = cov;
                edge = _e327;
                let _e328 = z2_;
                if (_e328 >= 0f) {
                    let _e330 = s2_;
                    under = _e330;
                }
                let _e331 = z2_;
                let _e333 = cov;
                if ((_e331 >= 0f) || (_e333 >= 1f)) {
                    break;
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e336 = l;
            l = (_e336 + 1i);
        }
    }
    let _e339 = top[2u];
    if (_e339 > 0f) {
        let _e341 = top;
        param_2 = _e341;
        let _e342 = flatColor((&param_2));
        local = _e342;
    } else {
        let _e343 = (*uv_2);
        param_3 = _e343;
        let _e344 = getFromColor((&param_3));
        local = _e344;
    }
    let _e345 = local;
    c1_ = _e345;
    let _e346 = c1_;
    c0_ = _e346;
    let _e347 = edge;
    if (_e347 < 1f) {
        let _e350 = under[2u];
        if (_e350 > 0f) {
            let _e352 = under;
            param_4 = _e352;
            let _e353 = flatColor((&param_4));
            local_1 = _e353;
        } else {
            let _e354 = (*uv_2);
            param_5 = _e354;
            let _e355 = getFromColor((&param_5));
            local_1 = _e355;
        }
        let _e356 = local_1;
        c0_ = _e356;
    }
    let _e357 = c0_;
    let _e358 = c1_;
    let _e359 = edge;
    let _e362 = (*uv_2);
    param_6 = _e362;
    let _e363 = getToColor((&param_6));
    let _e365 = uniforms.progress;
    return mix(mix(_e357, _e358, vec4(_e359)), _e363, vec4(smoothstep(0.82f, 1f, _e365)));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.big = params.big;
    uniforms.kick = params.kick;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
