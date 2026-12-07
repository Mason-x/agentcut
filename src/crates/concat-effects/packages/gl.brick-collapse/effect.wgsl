// Adapted from gl-transitions@3.7.0 (BrickCollapse)
struct Params {
    rows: f32,
    origin: f32,
    shading: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    rows: i32,
    origin: f32,
    shading: f32,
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

fn rectCover(q: ptr<function, vec2<f32>>, halfSize: ptr<function, vec2<f32>>, soft: ptr<function, f32>) -> f32 {
    var d: vec2<f32>;

    let _e61 = (*halfSize);
    let _e62 = (*q);
    d = (_e61 - abs(_e62));
    let _e66 = d[0u];
    let _e68 = d[1u];
    let _e70 = (*soft);
    return clamp(((min(_e66, _e68) / _e70) + 0.5f), 0f, 1f);
}

fn rot(a: ptr<function, f32>) -> mat2x2<f32> {
    var c: f32;
    var s: f32;

    let _e60 = (*a);
    c = cos(_e60);
    let _e62 = (*a);
    s = sin(_e62);
    let _e64 = c;
    let _e65 = s;
    let _e67 = s;
    let _e68 = c;
    return mat2x2<f32>(vec2<f32>(_e64, -(_e65)), vec2<f32>(_e67, _e68));
}

fn gl_hash(p: ptr<function, vec2<f32>>) -> f32 {
    var q_1: vec3<f32>;

    let _e59 = (*p);
    q_1 = fract((_e59.xyx * 0.1031f));
    let _e63 = q_1;
    let _e64 = q_1;
    let _e69 = q_1;
    q_1 = (_e69 + vec3(dot(_e63, (_e64.yzx + vec3(33.33f)))));
    let _e73 = q_1[0u];
    let _e75 = q_1[1u];
    let _e78 = q_1[2u];
    return fract(((_e73 + _e75) * _e78));
}

fn courseOffset(r: ptr<function, f32>, bw: ptr<function, f32>) -> f32 {
    let _e59 = (*r);
    let _e65 = (*bw);
    return (((_e59 - (floor((_e59 / 2f)) * 2f)) * 0.5f) * _e65);
}

fn fallStart(r_1: ptr<function, f32>, i: ptr<function, f32>, bh: ptr<function, f32>, bw_1: ptr<function, f32>, x0_: ptr<function, f32>, reach: ptr<function, f32>) -> f32 {
    var d_1: f32;
    var param: f32;
    var param_1: f32;
    var v: f32;
    var far: f32;
    var deadline: f32;
    var excess: f32;
    var jitter: f32;
    var param_2: vec2<f32>;
    var phi_165_: bool;

    let _e72 = (*i);
    let _e74 = (*bw_1);
    let _e76 = (*r_1);
    param = _e76;
    let _e77 = (*bw_1);
    param_1 = _e77;
    let _e78 = courseOffset((&param), (&param_1));
    let _e80 = (*x0_);
    d_1 = abs(((((_e72 + 0.5f) * _e74) + _e78) - _e80));
    let _e83 = (*r_1);
    let _e84 = (_e83 < 0.5f);
    phi_165_ = _e84;
    if _e84 {
        let _e85 = d_1;
        let _e86 = (*bw_1);
        phi_165_ = (_e85 < (0.5f * _e86));
    }
    let _e90 = phi_165_;
    if _e90 {
        return -1f;
    }
    let _e91 = (*bw_1);
    let _e93 = (*r_1);
    let _e95 = (*bh);
    let _e98 = uniforms.ratio;
    v = ((0.5f * _e91) + (((0.3f * _e93) * _e95) * min(_e98, 1f)));
    let _e102 = (*reach);
    let _e103 = v;
    let _e105 = (*bw_1);
    far = max((_e102 - _e103), _e105);
    let _e107 = (*r_1);
    let _e109 = (*bh);
    deadline = (0.95f - sqrt((((_e107 + 3f) * _e109) / 14f)));
    let _e114 = d_1;
    let _e115 = v;
    excess = max((_e114 - _e115), 0f);
    let _e118 = (*i);
    let _e119 = (*r_1);
    param_2 = (vec2<f32>(_e118, _e119) + vec2(3.7f));
    let _e123 = gl_hash((&param_2));
    let _e126 = excess;
    jitter = ((0.05f * (_e123 - 0.5f)) * step(0.001f, _e126));
    let _e129 = (*r_1);
    let _e130 = (*bh);
    let _e134 = deadline;
    let _e135 = excess;
    let _e136 = far;
    let _e138 = jitter;
    return mix((0.112f + ((_e129 * _e130) * 0.2f)), _e134, clamp(((_e135 / _e136) + _e138), 0f, 1f));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var bh_1: f32;
    var bw_2: f32;
    var hs: vec2<f32>;
    var P: vec2<f32>;
    var x0_1: f32;
    var reach_1: f32;
    var k: f32;
    var appear: f32;
    var ao: f32;
    var shadow: f32;
    var wall: vec4<f32>;
    var wallCov: f32;
    var fall: vec4<f32>;
    var fallCov: f32;
    var fallGrow: f32;
    var j: i32;
    var r_2: f32;
    var off: f32;
    var param_3: f32;
    var param_4: f32;
    var n: i32;
    var i_1: f32;
    var t0_: f32;
    var param_5: f32;
    var param_6: f32;
    var param_7: f32;
    var param_8: f32;
    var param_9: f32;
    var param_10: f32;
    var home: vec2<f32>;
    var grow: f32;
    var shadowOffset: vec2<f32>;
    var s_1: f32;
    var q_2: vec2<f32>;
    var spin: f32;
    var param_11: vec2<f32>;
    var drift: f32;
    var m: mat2x2<f32>;
    var param_12: f32;
    var falling: f32;
    var moving: f32;
    var e: f32;
    var soft_1: f32;
    var param_13: vec2<f32>;
    var param_14: vec2<f32>;
    var param_15: f32;
    var src: vec2<f32>;
    var b: vec4<f32>;
    var local: vec2<f32>;
    var param_16: vec2<f32>;
    var inFrame: vec2<f32>;
    var l: vec2<f32>;
    var lit: f32;
    var joint: f32;
    var a_1: f32;
    var nc: f32;
    var w: f32;
    var c_1: vec4<f32>;
    var param_17: vec2<f32>;

    let _e118 = uniforms.ratio;
    let _e121 = uniforms.rows;
    bh_1 = (min(_e118, 1f) / clamp(f32(_e121), 1f, 12f));
    let _e125 = bh_1;
    bw_2 = (2.1f * _e125);
    let _e127 = bw_2;
    let _e129 = bh_1;
    hs = vec2<f32>((0.5f * _e127), (0.5f * _e129));
    let _e133 = (*uv_2)[0u];
    let _e135 = uniforms.ratio;
    let _e138 = (*uv_2)[1u];
    P = vec2<f32>((_e133 * _e135), _e138);
    let _e141 = uniforms.origin;
    let _e144 = uniforms.ratio;
    let _e146 = bw_2;
    let _e150 = uniforms.ratio;
    let _e151 = bw_2;
    let _e158 = bw_2;
    x0_1 = ((clamp(floor(((clamp(_e141, 0f, 1f) * _e144) / _e146)), 0f, max(floor(((_e150 / _e151) - 0.5f)), 0f)) + 0.5f) * _e158);
    let _e160 = x0_1;
    let _e162 = uniforms.ratio;
    let _e163 = x0_1;
    reach_1 = max(_e160, (_e162 - _e163));
    let _e167 = uniforms.shading;
    k = clamp(_e167, 0f, 1f);
    let _e170 = uniforms.progress;
    appear = smoothstep(0f, 0.06f, _e170);
    ao = 0f;
    shadow = 0f;
    wall = vec4<f32>(0f, 0f, 0f, 0f);
    wallCov = 0f;
    fall = vec4<f32>(0f, 0f, 0f, 0f);
    fallCov = 0f;
    fallGrow = 0f;
    j = 0i;
    loop {
        let _e172 = j;
        if (_e172 < 48i) {
            let _e174 = j;
            r_2 = f32(_e174);
            let _e176 = r_2;
            let _e177 = bh_1;
            if ((_e176 * _e177) >= 1f) {
                break;
            }
            let _e181 = P[1u];
            let _e182 = r_2;
            let _e184 = bh_1;
            let _e187 = bw_2;
            if ((_e181 - ((_e182 + 0.5f) * _e184)) > _e187) {
                continue;
            }
            let _e189 = r_2;
            param_3 = _e189;
            let _e190 = bw_2;
            param_4 = _e190;
            let _e191 = courseOffset((&param_3), (&param_4));
            off = _e191;
            n = -1i;
            loop {
                let _e192 = n;
                if (_e192 < 2i) {
                    let _e195 = P[0u];
                    let _e196 = off;
                    let _e198 = bw_2;
                    let _e201 = n;
                    i_1 = (floor(((_e195 - _e196) / _e198)) + f32(_e201));
                    let _e204 = r_2;
                    param_5 = _e204;
                    let _e205 = i_1;
                    param_6 = _e205;
                    let _e206 = bh_1;
                    param_7 = _e206;
                    let _e207 = bw_2;
                    param_8 = _e207;
                    let _e208 = x0_1;
                    param_9 = _e208;
                    let _e209 = reach_1;
                    param_10 = _e209;
                    let _e210 = fallStart((&param_5), (&param_6), (&param_7), (&param_8), (&param_9), (&param_10));
                    t0_ = _e210;
                    let _e211 = i_1;
                    let _e213 = bw_2;
                    let _e215 = off;
                    let _e217 = r_2;
                    let _e219 = bh_1;
                    home = vec2<f32>((((_e211 + 0.5f) * _e213) + _e215), ((_e217 + 0.5f) * _e219));
                    grow = 1f;
                    shadowOffset = vec2<f32>(0f, 0f);
                    let _e222 = t0_;
                    if (_e222 < 0f) {
                        let _e225 = uniforms.progress;
                        s_1 = clamp((_e225 / 0.16f), 0f, 1f);
                        let _e228 = P;
                        let _e229 = home;
                        let _e231 = bh_1;
                        let _e233 = s_1;
                        let _e235 = s_1;
                        q_2 = ((_e228 - _e229) + vec2<f32>(0f, (((1.1f * _e231) * _e233) * _e235)));
                    } else {
                        let _e240 = uniforms.progress;
                        let _e241 = t0_;
                        s_1 = max((_e240 - _e241), 0f);
                        let _e244 = i_1;
                        let _e245 = r_2;
                        param_11 = (vec2<f32>(_e244, _e245) + vec2(1.3f));
                        let _e249 = gl_hash((&param_11));
                        let _e253 = s_1;
                        let _e255 = s_1;
                        spin = (((((_e249 - 0.5f) * 2.2f) * 14f) * _e253) * _e255);
                        let _e257 = x0_1;
                        let _e259 = home[0u];
                        let _e264 = s_1;
                        let _e266 = s_1;
                        let _e268 = bh_1;
                        drift = (((((sign((_e257 - _e259)) * 0.25f) * 14f) * _e264) * _e266) * _e268);
                        let _e270 = s_1;
                        grow = (1f + (0.7f * _e270));
                        let _e273 = spin;
                        param_12 = _e273;
                        let _e274 = rot((&param_12));
                        m = _e274;
                        let _e275 = m;
                        let _e276 = P;
                        let _e277 = home;
                        let _e279 = drift;
                        let _e280 = s_1;
                        let _e282 = s_1;
                        let _e287 = grow;
                        q_2 = ((_e275 * ((_e276 - _e277) - vec2<f32>(_e279, ((-14f * _e280) * _e282)))) / vec2(_e287));
                        let _e290 = m;
                        let _e292 = bh_1;
                        let _e294 = s_1;
                        let _e298 = grow;
                        shadowOffset = ((((_e290 * vec2<f32>(0.25f, -0.45f)) * _e292) * min((4f * _e294), 1f)) / vec2(_e298));
                    }
                    let _e301 = s_1;
                    falling = step(0.0001f, _e301);
                    let _e303 = s_1;
                    moving = smoothstep(0f, 0.05f, _e303);
                    let _e306 = hs[0u];
                    let _e308 = q_2[0u];
                    let _e312 = hs[1u];
                    let _e314 = q_2[1u];
                    e = min((_e306 - abs(_e308)), (_e312 - abs(_e314)));
                    let _e318 = falling;
                    if (_e318 > 0f) {
                        let _e320 = bh_1;
                        let _e322 = s_1;
                        soft_1 = (((0.15f * _e320) * min((4f * _e322), 1f)) + 0.0012f);
                        let _e327 = shadow;
                        let _e328 = q_2;
                        let _e329 = shadowOffset;
                        let _e331 = soft_1;
                        let _e332 = grow;
                        param_13 = (_e328 - _e329);
                        let _e334 = hs;
                        param_14 = _e334;
                        param_15 = (_e331 / _e332);
                        let _e335 = rectCover((&param_13), (&param_14), (&param_15));
                        let _e336 = s_1;
                        shadow = max(_e327, (_e335 * min((8f * _e336), 1f)));
                    }
                    let _e341 = e;
                    let _e342 = moving;
                    let _e344 = grow;
                    if (_e341 < (-0.0001f - ((0.0006f * _e342) / _e344))) {
                        let _e348 = ao;
                        let _e349 = e;
                        let _e350 = bh_1;
                        let _e354 = appear;
                        let _e356 = moving;
                        ao = max(_e348, ((exp((_e349 / (0.25f * _e350))) * _e354) * (1f - _e356)));
                        continue;
                    }
                    let _e360 = home;
                    let _e361 = q_2;
                    src = (_e360 + _e361);
                    let _e363 = falling;
                    if (_e363 > 0f) {
                        let _e366 = src[0u];
                        let _e368 = uniforms.ratio;
                        let _e371 = src[1u];
                        local = vec2<f32>((_e366 / _e368), _e371);
                    } else {
                        let _e373 = (*uv_2);
                        local = _e373;
                    }
                    let _e374 = local;
                    param_16 = _e374;
                    let _e375 = getFromColor((&param_16));
                    b = _e375;
                    let _e376 = src;
                    let _e378 = uniforms.ratio;
                    let _e380 = src;
                    let _e383 = grow;
                    inFrame = clamp((((min(_e376, (vec2<f32>(_e378, 1f) - _e380)) * _e383) / vec2(0.0012f)) + vec2(1f)), vec2(0f), vec2(1f));
                    let _e392 = q_2;
                    let _e393 = bw_2;
                    let _e394 = bh_1;
                    l = ((_e392 / vec2<f32>(_e393, _e394)) + vec2(0.5f));
                    let _e399 = s_1;
                    lit = min((_e399 * 8f), 1f);
                    let _e402 = lit;
                    let _e405 = e;
                    joint = (1f - smoothstep(0f, (0.004f + (0.004f * _e402)), _e405));
                    let _e408 = k;
                    let _e410 = joint;
                    let _e412 = appear;
                    let _e415 = b;
                    let _e417 = (_e415.xyz * (1f - (((0.45f * _e408) * _e410) * _e412)));
                    b[0u] = _e417.x;
                    b[1u] = _e417.y;
                    b[2u] = _e417.z;
                    let _e424 = k;
                    let _e426 = lit;
                    let _e429 = l[1u];
                    let _e431 = l[0u];
                    let _e435 = b;
                    let _e437 = (_e435.xyz * (1f + (((0.25f * _e424) * _e426) * (_e429 - _e431))));
                    b[0u] = _e437.x;
                    b[1u] = _e437.y;
                    b[2u] = _e437.z;
                    let _e444 = k;
                    let _e446 = falling;
                    let _e448 = s_1;
                    let _e453 = l[1u];
                    let _e457 = b;
                    let _e459 = (_e457.xyz * (1f - ((((0.35f * _e444) * _e446) * min((_e448 * 4f), 1f)) * (1f - _e453))));
                    b[0u] = _e459.x;
                    b[1u] = _e459.y;
                    b[2u] = _e459.z;
                    let _e466 = falling;
                    if (_e466 > 0f) {
                        let _e468 = e;
                        let _e469 = grow;
                        let _e474 = moving;
                        let _e477 = inFrame[0u];
                        let _e480 = inFrame[1u];
                        a_1 = ((mix(1f, clamp((((_e468 * _e469) / 0.0012f) + 0.5f), 0f, 1f), _e474) * _e477) * _e480);
                        let _e482 = grow;
                        let _e483 = fallGrow;
                        if (_e482 > _e483) {
                            let _e485 = a_1;
                            let _e486 = fallCov;
                            let _e487 = a_1;
                            nc = (_e485 + (_e486 * (1f - _e487)));
                            let _e491 = nc;
                            if (_e491 > 0f) {
                                let _e493 = fall;
                                let _e494 = b;
                                let _e495 = a_1;
                                let _e496 = nc;
                                fall = mix(_e493, _e494, vec4((_e495 / _e496)));
                            }
                            let _e500 = nc;
                            fallCov = _e500;
                            let _e501 = grow;
                            fallGrow = _e501;
                        } else {
                            let _e502 = a_1;
                            let _e503 = fallCov;
                            w = (_e502 * (1f - _e503));
                            let _e506 = w;
                            let _e507 = fallCov;
                            fallCov = (_e507 + _e506);
                            let _e509 = w;
                            if (_e509 > 0f) {
                                let _e511 = fall;
                                let _e512 = b;
                                let _e513 = w;
                                let _e514 = fallCov;
                                fall = mix(_e511, _e512, vec4((_e513 / _e514)));
                            }
                        }
                    } else {
                        let _e518 = b;
                        wall = _e518;
                        wallCov = 1f;
                    }
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e519 = n;
                    n = (_e519 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e521 = j;
            j = (_e521 + 1i);
        }
    }
    let _e523 = (*uv_2);
    param_17 = _e523;
    let _e524 = getToColor((&param_17));
    c_1 = _e524;
    let _e525 = k;
    let _e527 = ao;
    let _e530 = c_1;
    let _e532 = (_e530.xyz * (1f - ((0.55f * _e525) * _e527)));
    c_1[0u] = _e532.x;
    c_1[1u] = _e532.y;
    c_1[2u] = _e532.z;
    let _e539 = c_1;
    let _e540 = wall;
    let _e541 = wallCov;
    c_1 = mix(_e539, _e540, vec4(_e541));
    let _e544 = k;
    let _e546 = shadow;
    let _e549 = c_1;
    let _e551 = (_e549.xyz * (1f - ((0.45f * _e544) * _e546)));
    c_1[0u] = _e551.x;
    c_1[1u] = _e551.y;
    c_1[2u] = _e551.z;
    let _e558 = c_1;
    let _e559 = fall;
    let _e560 = fallCov;
    return mix(_e558, _e559, vec4(_e560));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.rows = i32(round(params.rows));
    uniforms.origin = params.origin;
    uniforms.shading = params.shading;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
