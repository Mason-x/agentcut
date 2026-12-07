// Adapted from gl-transitions@3.7.0 (CorePunch)
struct Params {
    thickness: f32,
    shading: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    thickness: f32,
    shading: f32,
}

var<private> uniforms: GlUniforms;


fn getFromColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn crossings(a: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>, r: ptr<function, f32>) -> vec2<f32> {
    var A: f32;
    var B: f32;
    var C: f32;
    var disc: f32;
    var sq: f32;
    var far: f32;
    var local: f32;
    var near: f32;
    var local_1: f32;

    let _e71 = (*a);
    let _e72 = (*a);
    A = dot(_e71, _e72);
    let _e74 = (*a);
    let _e75 = (*b);
    B = dot(_e74, _e75);
    let _e77 = (*b);
    let _e78 = (*b);
    let _e80 = (*r);
    let _e81 = (*r);
    C = (dot(_e77, _e78) - (_e80 * _e81));
    let _e84 = B;
    let _e85 = B;
    let _e87 = A;
    let _e88 = C;
    disc = ((_e84 * _e85) - (_e87 * _e88));
    let _e91 = A;
    let _e93 = disc;
    if ((_e91 < 0.000000001f) || (_e93 < 0f)) {
        return vec2<f32>(-1f, -1f);
    }
    let _e96 = disc;
    sq = sqrt(_e96);
    let _e98 = B;
    if (_e98 > 0f) {
        let _e100 = C;
        let _e102 = B;
        let _e103 = sq;
        local = (-(_e100) / (_e102 + _e103));
    } else {
        let _e106 = sq;
        let _e107 = B;
        let _e109 = A;
        local = ((_e106 - _e107) / _e109);
    }
    let _e111 = local;
    far = _e111;
    let _e112 = B;
    if (_e112 < 0f) {
        let _e114 = C;
        let _e115 = sq;
        let _e116 = B;
        local_1 = (_e114 / (_e115 - _e116));
    } else {
        let _e119 = B;
        let _e120 = sq;
        let _e123 = A;
        local_1 = (-((_e119 + _e120)) / _e123);
    }
    let _e125 = local_1;
    near = _e125;
    let _e126 = far;
    let _e127 = near;
    return vec2<f32>(_e126, _e127);
}

fn lit(n: ptr<function, vec3<f32>>) -> f32 {
    let _e60 = (*n);
    let _e67 = uniforms.shading;
    return mix(1f, ((0.3f + (0.7f * max(dot(_e60, vec3<f32>(-0.45f, 0.65f, 0.61f)), 0f))) / 0.727f), _e67);
}

fn outerR(k: ptr<function, i32>, hmin: ptr<function, f32>) -> f32 {
    var local_2: f32;

    let _e62 = (*k);
    if (_e62 >= 3i) {
        local_2 = 1000f;
    } else {
        let _e64 = (*hmin);
        let _e65 = (*k);
        local_2 = (_e64 * (0.3f + (0.28f * f32(_e65))));
    }
    let _e70 = local_2;
    return _e70;
}

fn localU(k_1: ptr<function, i32>) -> f32 {
    let _e61 = uniforms.progress;
    let _e62 = (*k_1);
    return ((_e61 - (f32(_e62) * 0.2173913f)) / 0.2173913f);
}

fn score(q: ptr<function, vec2<f32>>, hmin_1: ptr<function, f32>) -> f32 {
    var g: f32;
    var k_2: i32;
    var u: f32;
    var param: i32;
    var sc: f32;
    var param_1: i32;
    var param_2: f32;

    g = 1f;
    k_2 = 0i;
    loop {
        let _e68 = k_2;
        if (_e68 < 3i) {
            let _e70 = k_2;
            param = _e70;
            let _e71 = localU((&param));
            u = _e71;
            let _e72 = u;
            let _e74 = u;
            sc = (smoothstep(0f, 0.25f, _e72) * (1f - smoothstep(0.25f, 0.5f, _e74)));
            let _e78 = sc;
            let _e80 = (*q);
            let _e82 = k_2;
            param_1 = _e82;
            let _e83 = (*hmin_1);
            param_2 = _e83;
            let _e84 = outerR((&param_1), (&param_2));
            let _e91 = g;
            g = (_e91 * (1f - ((0.7f * _e78) * (1f - smoothstep(0.0015f, 0.004f, abs((length(_e80) - _e84)))))));
            continue;
        } else {
            break;
        }
        continuing {
            let _e93 = k_2;
            k_2 = (_e93 + 1i);
        }
    }
    let _e95 = g;
    return _e95;
}

fn rotX(v: ptr<function, vec3<f32>>, c: ptr<function, f32>, s: ptr<function, f32>) -> vec3<f32> {
    let _e63 = (*v)[0u];
    let _e64 = (*c);
    let _e66 = (*v)[1u];
    let _e68 = (*s);
    let _e70 = (*v)[2u];
    let _e73 = (*s);
    let _e75 = (*v)[1u];
    let _e77 = (*c);
    let _e79 = (*v)[2u];
    return vec3<f32>(_e63, ((_e64 * _e66) - (_e68 * _e70)), ((_e73 * _e75) + (_e77 * _e79)));
}

fn hitPiece(k_3: ptr<function, i32>, p: ptr<function, vec2<f32>>, T: ptr<function, f32>, hmin_2: ptr<function, f32>) -> vec4<f32> {
    var u_1: f32;
    var param_3: i32;
    var t: f32;
    var frame: bool;
    var w0_: f32;
    var w: f32;
    var s_1: f32;
    var drop: f32;
    var tilt: f32;
    var local_3: f32;
    var pv: vec3<f32>;
    var local_4: vec3<f32>;
    var c_1: f32;
    var sn: f32;
    var ol: vec3<f32>;
    var param_4: vec3<f32>;
    var param_5: f32;
    var param_6: f32;
    var dl: vec3<f32>;
    var param_7: vec3<f32>;
    var param_8: f32;
    var param_9: f32;
    var rin: f32;
    var local_5: f32;
    var param_10: i32;
    var param_11: f32;
    var rout: f32;
    var param_12: i32;
    var param_13: f32;
    var sink: f32;
    var hw: vec2<f32>;
    var best: vec4<f32>;
    var front: bool;
    var r_1: f32;
    var local_6: f32;
    var q_1: vec2<f32>;
    var rq: f32;
    var onFace: bool;
    var local_7: bool;
    var l: f32;
    var local_8: f32;
    var local_9: f32;
    var param_14: vec2<f32>;
    var param_15: f32;
    var param_16: vec3<f32>;
    var param_17: f32;
    var param_18: f32;
    var param_19: vec3<f32>;
    var r_2: f32;
    var param_20: vec2<f32>;
    var param_21: vec2<f32>;
    var param_22: f32;
    var z: f32;
    var q_2: vec2<f32>;
    var rim: f32;
    var l_1: f32;
    var param_23: vec3<f32>;
    var param_24: f32;
    var param_25: f32;
    var param_26: vec3<f32>;
    var r_3: f32;
    var param_27: vec2<f32>;
    var param_28: vec2<f32>;
    var param_29: f32;
    var z_1: f32;
    var q_3: vec2<f32>;
    var param_30: vec3<f32>;
    var param_31: f32;
    var param_32: f32;
    var param_33: vec3<f32>;
    var i: i32;
    var n_1: vec2<f32>;
    var local_10: vec2<f32>;
    var local_11: vec2<f32>;
    var dn: f32;
    var r_4: f32;
    var x: vec3<f32>;
    var off: vec2<f32>;
    var q_4: vec2<f32>;
    var param_34: vec3<f32>;
    var param_35: f32;
    var param_36: f32;
    var param_37: vec3<f32>;
    var phi_529_: bool;
    var phi_620_: bool;
    var phi_627_: bool;
    var phi_719_: bool;
    var phi_726_: bool;
    var phi_835_: bool;
    var phi_843_: bool;
    var phi_852_: bool;
    var phi_859_: bool;

    let _e146 = (*k_3);
    param_3 = _e146;
    let _e147 = localU((&param_3));
    u_1 = _e147;
    let _e148 = u_1;
    t = clamp(((_e148 - 0.25f) / 0.75f), 0f, 1f);
    let _e152 = (*k_3);
    frame = (_e152 == 3i);
    let _e154 = frame;
    w0_ = select(1f, 0.6f, _e154);
    let _e156 = u_1;
    let _e157 = w0_;
    let _e159 = w0_;
    w = clamp(((_e156 - _e157) / (1.6f - _e159)), 0f, 1f);
    let _e163 = w;
    if (_e163 >= 1f) {
        return vec4<f32>(10000f, 10000f, 10000f, 10000f);
    }
    let _e165 = (*T);
    let _e166 = t;
    let _e168 = t;
    let _e171 = t;
    let _e176 = w;
    s_1 = ((_e165 * (1f - (((1f - _e166) * (1f - _e168)) * (1f - _e171)))) + (0.3f * _e176));
    let _e179 = (*T);
    let _e182 = w;
    let _e184 = w;
    drop = (((1.3f + (1.2f * _e179)) * _e182) * _e184);
    let _e186 = frame;
    if _e186 {
        let _e187 = w;
        let _e189 = w;
        local_3 = ((-1.2f * _e187) * _e189);
    } else {
        let _e191 = w;
        local_3 = (-1.4f * _e191);
    }
    let _e193 = local_3;
    tilt = _e193;
    let _e194 = frame;
    if _e194 {
        let _e195 = (*T);
        local_4 = vec3<f32>(0f, -0.5f, -(_e195));
    } else {
        let _e198 = (*T);
        local_4 = vec3<f32>(0f, 0f, (-0.5f * _e198));
    }
    let _e201 = local_4;
    pv = _e201;
    let _e202 = tilt;
    c_1 = cos(_e202);
    let _e204 = tilt;
    sn = sin(_e204);
    let _e206 = drop;
    let _e207 = s_1;
    let _e210 = pv;
    let _e212 = sn;
    param_4 = (vec3<f32>(0f, _e206, (2.2f + _e207)) - _e210);
    let _e214 = c_1;
    param_5 = _e214;
    param_6 = -(_e212);
    let _e215 = rotX((&param_4), (&param_5), (&param_6));
    let _e216 = pv;
    ol = (_e215 + _e216);
    let _e218 = (*p);
    let _e222 = sn;
    param_7 = vec3<f32>(_e218.x, _e218.y, -2.2f);
    let _e224 = c_1;
    param_8 = _e224;
    param_9 = -(_e222);
    let _e225 = rotX((&param_7), (&param_8), (&param_9));
    dl = _e225;
    let _e226 = (*k_3);
    if (_e226 == 0i) {
        local_5 = 0f;
    } else {
        let _e228 = (*k_3);
        param_10 = (_e228 - 1i);
        let _e230 = (*hmin_2);
        param_11 = _e230;
        let _e231 = outerR((&param_10), (&param_11));
        local_5 = _e231;
    }
    let _e232 = local_5;
    rin = _e232;
    let _e233 = (*k_3);
    param_12 = _e233;
    let _e234 = (*hmin_2);
    param_13 = _e234;
    let _e235 = outerR((&param_12), (&param_13));
    rout = _e235;
    let _e236 = frame;
    let _e239 = uniforms.shading;
    let _e241 = (*T);
    let _e242 = s_1;
    sink = (1f - ((select(0.5f, 0.2f, _e236) * _e239) * smoothstep(0f, _e241, _e242)));
    let _e247 = uniforms.ratio;
    hw = vec2<f32>((0.5f * _e247), 0.5f);
    best = vec4<f32>(10000f, 10000f, 10000f, 10000f);
    let _e251 = dl[2u];
    if (abs(_e251) > 0.000001f) {
        let _e255 = dl[2u];
        front = (_e255 < 0f);
        let _e257 = front;
        if _e257 {
            local_6 = 0f;
        } else {
            let _e258 = (*T);
            local_6 = -(_e258);
        }
        let _e260 = local_6;
        let _e262 = ol[2u];
        let _e265 = dl[2u];
        r_1 = ((_e260 - _e262) / _e265);
        let _e267 = ol;
        let _e269 = r_1;
        let _e270 = dl;
        q_1 = (_e267.xy + (_e270.xy * _e269));
        let _e274 = q_1;
        rq = length(_e274);
        let _e276 = frame;
        if _e276 {
            let _e278 = q_1[0u];
            let _e281 = hw[0u];
            let _e282 = (abs(_e278) <= _e281);
            phi_529_ = _e282;
            if _e282 {
                let _e284 = q_1[1u];
                let _e287 = hw[1u];
                phi_529_ = (abs(_e284) <= _e287);
            }
            let _e290 = phi_529_;
            local_7 = _e290;
        } else {
            let _e291 = rq;
            let _e292 = rout;
            local_7 = (_e291 <= _e292);
        }
        let _e294 = local_7;
        onFace = _e294;
        let _e295 = r_1;
        let _e297 = rq;
        let _e298 = rin;
        let _e301 = onFace;
        if (((_e295 > 0f) && (_e297 >= _e298)) && _e301) {
            let _e303 = front;
            if _e303 {
                let _e304 = sink;
                let _e305 = t;
                if (_e305 > 0f) {
                    local_9 = 1f;
                } else {
                    let _e307 = q_1;
                    param_14 = _e307;
                    let _e308 = (*hmin_2);
                    param_15 = _e308;
                    let _e309 = score((&param_14), (&param_15));
                    local_9 = _e309;
                }
                let _e310 = local_9;
                local_8 = (_e304 * _e310);
            } else {
                let _e312 = sink;
                local_8 = (0.6f * _e312);
            }
            let _e314 = local_8;
            l = _e314;
            let _e315 = r_1;
            let _e316 = front;
            param_16 = vec3<f32>(0f, 0f, select(-1f, 1f, _e316));
            let _e319 = c_1;
            param_17 = _e319;
            let _e320 = sn;
            param_18 = _e320;
            let _e321 = rotX((&param_16), (&param_17), (&param_18));
            param_19 = _e321;
            let _e322 = lit((&param_19));
            let _e323 = l;
            let _e325 = q_1;
            best = vec4<f32>(_e315, (_e322 * _e323), _e325.x, _e325.y);
        }
    }
    let _e329 = (*k_3);
    if (_e329 > 0i) {
        let _e331 = dl;
        param_20 = _e331.xy;
        let _e333 = ol;
        param_21 = _e333.xy;
        let _e335 = rin;
        param_22 = _e335;
        let _e336 = crossings((&param_20), (&param_21), (&param_22));
        r_2 = _e336.x;
        let _e339 = ol[2u];
        let _e340 = r_2;
        let _e342 = dl[2u];
        z = (_e339 + (_e340 * _e342));
        let _e345 = r_2;
        let _e347 = z;
        let _e349 = ((_e345 > 0f) && (_e347 <= 0f));
        phi_620_ = _e349;
        if _e349 {
            let _e350 = z;
            let _e351 = (*T);
            phi_620_ = (_e350 >= -(_e351));
        }
        let _e355 = phi_620_;
        phi_627_ = _e355;
        if _e355 {
            let _e356 = r_2;
            let _e358 = best[0u];
            phi_627_ = (_e356 < _e358);
        }
        let _e361 = phi_627_;
        if _e361 {
            let _e362 = ol;
            let _e364 = r_2;
            let _e365 = dl;
            q_2 = (_e362.xy + (_e365.xy * _e364));
            let _e369 = z;
            rim = (1f - smoothstep(0f, 0.012f, -(_e369)));
            let _e373 = q_2;
            let _e375 = rin;
            let _e377 = (-(_e373) / vec2(_e375));
            param_23 = vec3<f32>(_e377.x, _e377.y, 0f);
            let _e381 = c_1;
            param_24 = _e381;
            let _e382 = sn;
            param_25 = _e382;
            let _e383 = rotX((&param_23), (&param_24), (&param_25));
            param_26 = _e383;
            let _e384 = lit((&param_26));
            let _e386 = uniforms.shading;
            let _e388 = z;
            let _e391 = (*T);
            let _e396 = uniforms.shading;
            let _e398 = rim;
            l_1 = ((_e384 * (1f - (((0.6f * _e386) * -(_e388)) / _e391))) + ((0.3f * _e396) * _e398));
            let _e401 = r_2;
            let _e402 = l_1;
            let _e403 = sink;
            let _e405 = q_2;
            best = vec4<f32>(_e401, (_e402 * _e403), _e405.x, _e405.y);
        }
    }
    let _e409 = frame;
    if !(_e409) {
        let _e411 = dl;
        param_27 = _e411.xy;
        let _e413 = ol;
        param_28 = _e413.xy;
        let _e415 = rout;
        param_29 = _e415;
        let _e416 = crossings((&param_27), (&param_28), (&param_29));
        r_3 = _e416.y;
        let _e419 = ol[2u];
        let _e420 = r_3;
        let _e422 = dl[2u];
        z_1 = (_e419 + (_e420 * _e422));
        let _e425 = r_3;
        let _e427 = z_1;
        let _e429 = ((_e425 > 0f) && (_e427 <= 0f));
        phi_719_ = _e429;
        if _e429 {
            let _e430 = z_1;
            let _e431 = (*T);
            phi_719_ = (_e430 >= -(_e431));
        }
        let _e435 = phi_719_;
        phi_726_ = _e435;
        if _e435 {
            let _e436 = r_3;
            let _e438 = best[0u];
            phi_726_ = (_e436 < _e438);
        }
        let _e441 = phi_726_;
        if _e441 {
            let _e442 = ol;
            let _e444 = r_3;
            let _e445 = dl;
            q_3 = (_e442.xy + (_e445.xy * _e444));
            let _e449 = r_3;
            let _e450 = q_3;
            let _e451 = rout;
            let _e453 = (_e450 / vec2(_e451));
            param_30 = vec3<f32>(_e453.x, _e453.y, 0f);
            let _e457 = c_1;
            param_31 = _e457;
            let _e458 = sn;
            param_32 = _e458;
            let _e459 = rotX((&param_30), (&param_31), (&param_32));
            param_33 = _e459;
            let _e460 = lit((&param_33));
            let _e461 = sink;
            let _e463 = q_3;
            best = vec4<f32>(_e449, (_e460 * _e461), _e463.x, _e463.y);
        }
    } else {
        i = 0i;
        loop {
            let _e467 = i;
            if (_e467 < 4i) {
                let _e469 = i;
                if (_e469 == 0i) {
                    local_10 = vec2<f32>(0f, 1f);
                } else {
                    let _e471 = i;
                    if (_e471 == 1i) {
                        local_11 = vec2<f32>(0f, -1f);
                    } else {
                        let _e473 = i;
                        local_11 = select(vec2<f32>(-1f, 0f), vec2<f32>(1f, 0f), vec2((_e473 == 2i)));
                    }
                    let _e477 = local_11;
                    local_10 = _e477;
                }
                let _e478 = local_10;
                n_1 = _e478;
                let _e479 = dl;
                let _e481 = n_1;
                dn = dot(_e479.xy, _e481);
                let _e483 = dn;
                if (_e483 >= 0f) {
                    continue;
                }
                let _e485 = hw;
                let _e486 = n_1;
                let _e489 = ol;
                let _e491 = n_1;
                let _e494 = dn;
                r_4 = ((dot(_e485, abs(_e486)) - dot(_e489.xy, _e491)) / _e494);
                let _e496 = ol;
                let _e497 = r_4;
                let _e498 = dl;
                x = (_e496 + (_e498 * _e497));
                let _e501 = x;
                let _e504 = hw;
                off = (abs(_e501.xy) - _e504);
                let _e506 = r_4;
                let _e507 = (_e506 > 0f);
                phi_835_ = _e507;
                if _e507 {
                    let _e509 = x[2u];
                    phi_835_ = (_e509 <= 0f);
                }
                let _e512 = phi_835_;
                phi_843_ = _e512;
                if _e512 {
                    let _e514 = x[2u];
                    let _e515 = (*T);
                    phi_843_ = (_e514 >= -(_e515));
                }
                let _e519 = phi_843_;
                phi_852_ = _e519;
                if _e519 {
                    let _e520 = off;
                    let _e521 = n_1;
                    phi_852_ = (dot(_e520, abs(_e521.yx)) <= 0f);
                }
                let _e527 = phi_852_;
                phi_859_ = _e527;
                if _e527 {
                    let _e528 = r_4;
                    let _e530 = best[0u];
                    phi_859_ = (_e528 < _e530);
                }
                let _e533 = phi_859_;
                if _e533 {
                    let _e534 = x;
                    let _e536 = n_1;
                    q_4 = (_e534.xy - (_e536 * 0.001f));
                    let _e539 = r_4;
                    let _e540 = n_1;
                    param_34 = vec3<f32>(_e540.x, _e540.y, 0f);
                    let _e544 = c_1;
                    param_35 = _e544;
                    let _e545 = sn;
                    param_36 = _e545;
                    let _e546 = rotX((&param_34), (&param_35), (&param_36));
                    param_37 = _e546;
                    let _e547 = lit((&param_37));
                    let _e549 = uniforms.shading;
                    let _e552 = x[2u];
                    let _e555 = (*T);
                    let _e559 = sink;
                    let _e561 = q_4;
                    best = vec4<f32>(_e539, ((_e547 * (1f - (((0.4f * _e549) * -(_e552)) / _e555))) * _e559), _e561.x, _e561.y);
                }
                continue;
            } else {
                break;
            }
            continuing {
                let _e565 = i;
                i = (_e565 + 1i);
            }
        }
    }
    let _e567 = best;
    return _e567;
}

fn scene(p_1: ptr<function, vec2<f32>>, back: ptr<function, vec4<f32>>, T_1: ptr<function, f32>, hmin_3: ptr<function, f32>) -> vec4<f32> {
    var best_1: vec4<f32>;
    var k_4: i32;
    var h: vec4<f32>;
    var param_38: i32;
    var param_39: vec2<f32>;
    var param_40: f32;
    var param_41: f32;
    var c_2: vec4<f32>;
    var param_42: vec2<f32>;

    best_1 = vec4<f32>(10000f, 10000f, 10000f, 10000f);
    k_4 = 0i;
    loop {
        let _e72 = k_4;
        if (_e72 < 4i) {
            let _e74 = k_4;
            param_38 = _e74;
            let _e75 = (*p_1);
            param_39 = _e75;
            let _e76 = (*T_1);
            param_40 = _e76;
            let _e77 = (*hmin_3);
            param_41 = _e77;
            let _e78 = hitPiece((&param_38), (&param_39), (&param_40), (&param_41));
            h = _e78;
            let _e80 = h[0u];
            let _e82 = best_1[0u];
            if (_e80 < _e82) {
                let _e84 = h;
                best_1 = _e84;
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e85 = k_4;
            k_4 = (_e85 + 1i);
        }
    }
    let _e88 = best_1[0u];
    if (_e88 > 1000f) {
        let _e90 = (*back);
        return _e90;
    }
    let _e91 = best_1;
    let _e94 = uniforms.ratio;
    param_42 = ((_e91.zw / vec2<f32>(_e94, 1f)) + vec2(0.5f));
    let _e99 = getFromColor((&param_42));
    c_2 = _e99;
    let _e100 = c_2;
    let _e103 = best_1[1u];
    let _e105 = (_e100.xyz * min(_e103, 1.15f));
    let _e107 = c_2[3u];
    return vec4<f32>(_e105.x, _e105.y, _e105.z, _e107);
}

fn getToColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p_2: vec2<f32>;
    var T_2: f32;
    var hmin_4: f32;
    var back_1: vec4<f32>;
    var param_43: vec2<f32>;
    var j: f32;
    var param_44: vec2<f32>;
    var param_45: vec4<f32>;
    var param_46: f32;
    var param_47: f32;
    var param_48: vec2<f32>;
    var param_49: vec4<f32>;
    var param_50: f32;
    var param_51: f32;
    var param_52: vec2<f32>;
    var param_53: vec4<f32>;
    var param_54: f32;
    var param_55: f32;
    var param_56: vec2<f32>;
    var param_57: vec4<f32>;
    var param_58: f32;
    var param_59: f32;

    let _e82 = (*uv_2);
    let _e86 = uniforms.ratio;
    p_2 = ((_e82 - vec2(0.5f)) * vec2<f32>(_e86, 1f));
    let _e90 = uniforms.thickness;
    T_2 = max(_e90, 0.01f);
    let _e93 = uniforms.ratio;
    hmin_4 = (0.5f * min(_e93, 1f));
    let _e96 = (*uv_2);
    param_43 = _e96;
    let _e97 = getToColor((&param_43));
    back_1 = _e97;
    let _e99 = uniforms.progress;
    j = (0.0012f * sin((3.1415927f * _e99)));
    let _e103 = p_2;
    let _e104 = j;
    let _e106 = j;
    param_44 = (_e103 + vec2<f32>(-(_e104), -(_e106)));
    let _e110 = back_1;
    param_45 = _e110;
    let _e111 = T_2;
    param_46 = _e111;
    let _e112 = hmin_4;
    param_47 = _e112;
    let _e113 = scene((&param_44), (&param_45), (&param_46), (&param_47));
    let _e114 = p_2;
    let _e115 = j;
    let _e116 = j;
    param_48 = (_e114 + vec2<f32>(_e115, -(_e116)));
    let _e120 = back_1;
    param_49 = _e120;
    let _e121 = T_2;
    param_50 = _e121;
    let _e122 = hmin_4;
    param_51 = _e122;
    let _e123 = scene((&param_48), (&param_49), (&param_50), (&param_51));
    let _e125 = p_2;
    let _e126 = j;
    let _e128 = j;
    param_52 = (_e125 + vec2<f32>(-(_e126), _e128));
    let _e131 = back_1;
    param_53 = _e131;
    let _e132 = T_2;
    param_54 = _e132;
    let _e133 = hmin_4;
    param_55 = _e133;
    let _e134 = scene((&param_52), (&param_53), (&param_54), (&param_55));
    let _e136 = p_2;
    let _e137 = j;
    param_56 = (_e136 + vec2(_e137));
    let _e140 = back_1;
    param_57 = _e140;
    let _e141 = T_2;
    param_58 = _e141;
    let _e142 = hmin_4;
    param_59 = _e142;
    let _e143 = scene((&param_56), (&param_57), (&param_58), (&param_59));
    return ((((_e113 + _e123) + _e134) + _e143) * 0.25f);
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.thickness = params.thickness;
    uniforms.shading = params.shading;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
