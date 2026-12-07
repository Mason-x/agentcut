// Adapted from gl-transitions@3.7.0 (Slipstream)
struct Params {
    lanes: f32,
    radius: f32,
    vivid: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    lanes: f32,
    radius: f32,
    vivid: f32,
}

var<private> uniforms: GlUniforms;


fn gl_luma(c: ptr<function, vec3<f32>>) -> f32 {
    let _e77 = (*c);
    return dot(_e77, vec3<f32>(0.299f, 0.587f, 0.114f));
}

fn paint(sum: ptr<function, vec4<f32>>, stats: ptr<function, vec2<f32>>, z: ptr<function, f32>) -> vec3<f32> {
    var c_1: vec3<f32>;
    var param: vec3<f32>;

    let _e81 = (*sum);
    let _e84 = (*sum)[3u];
    c_1 = (_e81.xyz / vec3(_e84));
    let _e88 = (*stats)[0u];
    let _e89 = (*z);
    let _e92 = (*stats)[1u];
    let _e95 = c_1;
    let _e96 = c_1;
    param = _e96;
    let _e97 = gl_luma((&param));
    let _e101 = uniforms.vivid;
    return clamp((vec3((_e88 + ((1.2f * _e89) * _e92))) + ((_e95 - vec3(_e97)) * _e101)), vec3(0f), vec3(1f));
}

fn wakeOf(k: ptr<function, f32>, u: ptr<function, f32>, x: ptr<function, f32>, px: ptr<function, f32>, width: ptr<function, f32>) -> f32 {
    var v: f32;
    var local: f32;
    var local_1: f32;
    var cap: f32;
    var way: f32;

    let _e86 = (*u);
    let _e87 = (*k);
    v = ((_e86 - _e87) + 2f);
    let _e90 = (*k);
    if (_e90 < 0.5f) {
        let _e92 = v;
        local = max(_e92, 0f);
    } else {
        let _e94 = (*k);
        if (_e94 > 3.5f) {
            let _e96 = v;
            local_1 = min(_e96, 0f);
        } else {
            let _e98 = v;
            local_1 = _e98;
        }
        let _e99 = local_1;
        local = _e99;
    }
    let _e100 = local;
    v = _e100;
    let _e101 = (*width);
    let _e102 = v;
    let _e103 = v;
    cap = (_e101 * sqrt(max((0.25f - (_e102 * _e103)), 0f)));
    let _e109 = (*k);
    way = select(1f, -1f, (_e109 > 1.5f));
    let _e112 = (*x);
    let _e114 = (*k);
    let _e119 = way;
    let _e120 = (*px);
    let _e123 = cap;
    return smoothstep(-0.002f, 0.002f, ((((_e112 - 0.06f) - (0.09f * abs((_e114 - 2f)))) - (_e119 * _e120)) + _e123));
}

fn ease(a: ptr<function, f32>, b: ptr<function, f32>, x_1: ptr<function, f32>) -> f32 {
    let _e79 = (*x_1);
    let _e80 = (*a);
    let _e82 = (*b);
    let _e83 = (*a);
    (*x_1) = clamp(((_e79 - _e80) / (_e82 - _e83)), 0f, 1f);
    let _e87 = (*x_1);
    let _e88 = (*x_1);
    let _e90 = (*x_1);
    let _e92 = (*x_1);
    let _e93 = (*x_1);
    return (((_e87 * _e88) * _e90) * ((_e92 * ((_e93 * 6f) - 15f)) + 10f));
}

fn fold(p: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e77 = (*p);
    let _e78 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e77 - (floor((_e77 / _e78)) * _e78)))));
}

fn spot(i: ptr<function, i32>) -> vec2<f32> {
    let _e77 = (*i);
    return fract(((vec2<f32>(0.754878f, 0.56984f) * f32(_e77)) + vec2(0.4f)));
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

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var a_1: vec4<f32>;
    var param_1: vec2<f32>;
    var b_1: vec4<f32>;
    var param_2: vec2<f32>;
    var late: bool;
    var bend: f32;
    var local_2: f32;
    var asp: vec2<f32>;
    var own: vec3<f32>;
    var sum_1: vec2<f32>;
    var ma: vec2<f32>;
    var param_3: vec3<f32>;
    var param_4: vec3<f32>;
    var param_5: vec3<f32>;
    var mb: vec2<f32>;
    var broad: vec4<f32>;
    var i_1: i32;
    var ca: vec4<f32>;
    var local_3: vec4<f32>;
    var param_6: i32;
    var param_7: vec2<f32>;
    var cb: vec4<f32>;
    var local_4: vec4<f32>;
    var param_8: i32;
    var param_9: vec2<f32>;
    var l: vec2<f32>;
    var param_10: vec3<f32>;
    var param_11: vec3<f32>;
    var q: vec2<f32>;
    var param_12: i32;
    var here: vec4<f32>;
    var acc: vec2<f32>;
    var param_13: vec3<f32>;
    var soft: f32;
    var local_5: f32;
    var i_2: i32;
    var g: f32;
    var q_1: vec2<f32>;
    var param_14: vec2<f32>;
    var c_2: vec4<f32>;
    var local_6: vec4<f32>;
    var param_15: vec2<f32>;
    var param_16: vec2<f32>;
    var param_17: vec3<f32>;
    var melted: vec2<f32>;
    var local_7: vec2<f32>;
    var y: f32;
    var local_8: f32;
    var local_9: f32;
    var p_1: vec2<f32>;
    var width_1: f32;
    var x_2: f32;
    var param_18: f32;
    var param_19: f32;
    var param_20: f32;
    var bob: f32;
    var d1_: vec2<f32>;
    var d2_: vec2<f32>;
    var r2_: f32;
    var psi: f32;
    var u_1: f32;
    var l1_: f32;
    var l2_: f32;
    var inside: f32;
    var field: f32;
    var k_1: f32;
    var z_1: vec2<f32>;
    var n: vec2<f32>;
    var head: vec2<f32>;
    var param_21: f32;
    var param_22: f32;
    var param_23: f32;
    var param_24: f32;
    var param_25: f32;
    var local_10: f32;
    var param_26: f32;
    var param_27: f32;
    var param_28: f32;
    var param_29: f32;
    var param_30: f32;
    var aa: f32;
    var top: f32;
    var local_11: f32;
    var share: vec2<f32>;
    var showA: f32;
    var showB: f32;
    var a0_: vec4<f32>;
    var a1_: vec4<f32>;
    var b0_: vec4<f32>;
    var b1_: vec4<f32>;
    var i_3: i32;
    var c_3: vec4<f32>;
    var param_31: i32;
    var param_32: vec2<f32>;
    var d: vec2<f32>;
    var param_33: vec3<f32>;
    var w: vec2<f32>;
    var c_4: vec4<f32>;
    var param_34: i32;
    var param_35: vec2<f32>;
    var d_1: vec2<f32>;
    var param_36: vec3<f32>;
    var w_1: vec2<f32>;
    var c0_: vec3<f32>;
    var param_37: vec4<f32>;
    var param_38: vec2<f32>;
    var param_39: f32;
    var param_40: vec4<f32>;
    var param_41: vec2<f32>;
    var param_42: f32;
    var c1_: vec3<f32>;
    var param_43: vec4<f32>;
    var param_44: vec2<f32>;
    var param_45: f32;
    var param_46: vec4<f32>;
    var param_47: vec2<f32>;
    var param_48: f32;
    var col: vec3<f32>;
    var flatness: f32;
    var phi_512_: bool;

    let _e196 = (*uv_2);
    param_1 = _e196;
    let _e197 = getFromColor((&param_1));
    a_1 = _e197;
    let _e198 = (*uv_2);
    param_2 = _e198;
    let _e199 = getToColor((&param_2));
    b_1 = _e199;
    let _e201 = uniforms.progress;
    late = (_e201 > 0.5f);
    let _e203 = late;
    if _e203 {
        let _e205 = uniforms.progress;
        local_2 = (0.98f - _e205);
    } else {
        let _e208 = uniforms.progress;
        local_2 = (_e208 - 0.02f);
    }
    let _e210 = local_2;
    bend = smoothstep(0f, 1f, (_e210 / 0.36f));
    let _e213 = bend;
    let _e214 = bend;
    bend = (_e214 * _e213);
    let _e217 = uniforms.ratio;
    asp = vec2<f32>(_e217, 1f);
    let _e219 = a_1;
    let _e222 = a_1[3u];
    let _e224 = b_1;
    let _e227 = b_1[3u];
    let _e231 = a_1[3u];
    let _e233 = b_1[3u];
    own = (((_e219.xyz * _e222) + (_e224.xyz * _e227)) / vec3(max((_e231 + _e233), 0.0001f)));
    sum_1 = vec2<f32>(0.0001f, 0.0001f);
    let _e238 = own;
    param_3 = _e238;
    let _e239 = gl_luma((&param_3));
    let _e240 = own;
    param_4 = _e240;
    let _e241 = gl_luma((&param_4));
    let _e242 = own;
    param_5 = _e242;
    let _e243 = gl_luma((&param_5));
    ma = (vec2<f32>(_e239, (_e241 * _e243)) * 0.0001f);
    let _e247 = ma;
    mb = _e247;
    broad = vec4<f32>(0.000001f, 0.000001f, 0.000001f, 0.000001f);
    i_1 = 0i;
    loop {
        let _e248 = i_1;
        if (_e248 < 9i) {
            let _e251 = uniforms.progress;
            if (_e251 < 0.74f) {
                let _e253 = i_1;
                param_6 = _e253;
                let _e254 = spot((&param_6));
                param_7 = _e254;
                let _e255 = getFromColor((&param_7));
                local_3 = _e255;
            } else {
                local_3 = vec4<f32>(0f, 0f, 0f, 0f);
            }
            let _e256 = local_3;
            ca = _e256;
            let _e258 = uniforms.progress;
            if (_e258 > 0.26f) {
                let _e260 = i_1;
                param_8 = _e260;
                let _e261 = spot((&param_8));
                param_9 = _e261;
                let _e262 = getToColor((&param_9));
                local_4 = _e262;
            } else {
                local_4 = vec4<f32>(0f, 0f, 0f, 0f);
            }
            let _e263 = local_4;
            cb = _e263;
            let _e264 = ca;
            param_10 = _e264.xyz;
            let _e266 = gl_luma((&param_10));
            let _e267 = cb;
            param_11 = _e267.xyz;
            let _e269 = gl_luma((&param_11));
            l = vec2<f32>(_e266, _e269);
            let _e272 = ca[3u];
            let _e274 = cb[3u];
            let _e276 = sum_1;
            sum_1 = (_e276 + vec2<f32>(_e272, _e274));
            let _e279 = l[0u];
            let _e281 = l[0u];
            let _e283 = l[0u];
            let _e287 = ca[3u];
            let _e289 = ma;
            ma = (_e289 + (vec2<f32>(_e279, (_e281 * _e283)) * _e287));
            let _e292 = l[1u];
            let _e294 = l[1u];
            let _e296 = l[1u];
            let _e300 = cb[3u];
            let _e302 = mb;
            mb = (_e302 + (vec2<f32>(_e292, (_e294 * _e296)) * _e300));
            let _e304 = (*uv_2);
            let _e305 = i_1;
            param_12 = _e305;
            let _e306 = spot((&param_12));
            let _e308 = asp;
            q = ((_e304 - _e306) * _e308);
            let _e311 = l[0u];
            let _e314 = ca[3u];
            let _e315 = (vec2<f32>(_e311, 1f) * _e314);
            let _e317 = l[1u];
            let _e320 = cb[3u];
            let _e321 = (vec2<f32>(_e317, 1f) * _e320);
            let _e327 = q;
            let _e328 = q;
            let _e333 = broad;
            broad = (_e333 + (vec4<f32>(_e315.x, _e315.y, _e321.x, _e321.y) * exp((-26f * dot(_e327, _e328)))));
            continue;
        } else {
            break;
        }
        continuing {
            let _e335 = i_1;
            i_1 = (_e335 + 1i);
        }
    }
    let _e338 = sum_1[0u];
    let _e339 = ma;
    ma = (_e339 / vec2(_e338));
    let _e343 = sum_1[1u];
    let _e344 = mb;
    mb = (_e344 / vec2(_e343));
    let _e348 = ma[1u];
    let _e350 = ma[0u];
    let _e352 = ma[0u];
    ma[1u] = (sqrt(max((_e348 - (_e350 * _e352)), 0f)) + 0.03f);
    let _e360 = mb[1u];
    let _e362 = mb[0u];
    let _e364 = mb[0u];
    mb[1u] = (sqrt(max((_e360 - (_e362 * _e364)), 0f)) + 0.03f);
    let _e371 = late;
    let _e372 = b_1;
    let _e373 = a_1;
    here = select(_e373, _e372, vec4(_e371));
    let _e376 = here;
    param_13 = _e376.xyz;
    let _e378 = gl_luma((&param_13));
    let _e381 = here[3u];
    acc = (vec2<f32>(_e378, 1f) * _e381);
    let _e384 = uniforms.progress;
    let _e385 = (_e384 < 0.26f);
    phi_512_ = _e385;
    if !(_e385) {
        let _e388 = uniforms.progress;
        phi_512_ = (_e388 > 0.74f);
    }
    let _e391 = phi_512_;
    if _e391 {
        let _e392 = late;
        if _e392 {
            let _e394 = uniforms.progress;
            local_5 = (1f - _e394);
        } else {
            let _e397 = uniforms.progress;
            local_5 = _e397;
        }
        let _e398 = local_5;
        soft = (0.045f * smoothstep(0f, 0.2f, _e398));
        i_2 = 0i;
        loop {
            let _e401 = i_2;
            if (_e401 < 14i) {
                let _e403 = i_2;
                g = (2.39996f * f32(_e403));
                let _e406 = (*uv_2);
                let _e407 = soft;
                let _e408 = i_2;
                let _e414 = g;
                let _e416 = g;
                let _e420 = asp;
                param_14 = (_e406 + ((vec2<f32>(cos(_e414), sin(_e416)) * (_e407 * sqrt(((f32(_e408) + 0.5f) / 14f)))) / _e420));
                let _e423 = fold((&param_14));
                q_1 = _e423;
                let _e424 = late;
                if _e424 {
                    let _e425 = q_1;
                    param_15 = _e425;
                    let _e426 = getToColor((&param_15));
                    local_6 = _e426;
                } else {
                    let _e427 = q_1;
                    param_16 = _e427;
                    let _e428 = getFromColor((&param_16));
                    local_6 = _e428;
                }
                let _e429 = local_6;
                c_2 = _e429;
                let _e430 = c_2;
                param_17 = _e430.xyz;
                let _e432 = gl_luma((&param_17));
                let _e435 = c_2[3u];
                let _e437 = acc;
                acc = (_e437 + (vec2<f32>(_e432, 1f) * _e435));
                continue;
            } else {
                break;
            }
            continuing {
                let _e439 = i_2;
                i_2 = (_e439 + 1i);
            }
        }
    }
    let _e441 = late;
    if _e441 {
        let _e442 = broad;
        local_7 = _e442.zw;
    } else {
        let _e444 = broad;
        local_7 = _e444.xy;
    }
    let _e446 = local_7;
    melted = _e446;
    let _e448 = acc[0u];
    let _e450 = acc[1u];
    let _e454 = melted[0u];
    let _e456 = melted[1u];
    let _e458 = bend;
    y = mix((_e448 / max(_e450, 0.0001f)), (_e454 / _e456), smoothstep(0f, 0.54f, _e458));
    let _e461 = y;
    let _e462 = late;
    if _e462 {
        let _e464 = mb[0u];
        local_8 = _e464;
    } else {
        let _e466 = ma[0u];
        local_8 = _e466;
    }
    let _e467 = local_8;
    let _e469 = late;
    if _e469 {
        let _e471 = mb[1u];
        local_9 = _e471;
    } else {
        let _e473 = ma[1u];
        local_9 = _e473;
    }
    let _e474 = local_9;
    y = ((_e461 - _e467) / _e474);
    let _e476 = (*uv_2);
    let _e479 = asp;
    p_1 = ((_e476 - vec2(0.5f)) * _e479);
    let _e482 = uniforms.lanes;
    width_1 = (0.14f * _e482);
    let _e485 = uniforms.progress;
    param_18 = 0f;
    param_19 = 1f;
    let _e487 = uniforms.progress;
    param_20 = _e487;
    let _e488 = ease((&param_18), (&param_19), (&param_20));
    let _e493 = uniforms.ratio;
    x_2 = (((2f * mix(_e485, _e488, 0.5f)) - 1f) * (_e493 + 0.5f));
    let _e497 = uniforms.progress;
    bob = (0.07f * sin((9f * _e497)));
    let _e501 = p_1;
    let _e502 = x_2;
    let _e503 = bob;
    d1_ = (_e501 - vec2<f32>(_e502, (_e503 - 0.23f)));
    let _e507 = p_1;
    let _e508 = x_2;
    let _e510 = bob;
    d2_ = (_e507 - vec2<f32>(-(_e508), (_e510 + 0.23f)));
    let _e515 = uniforms.radius;
    let _e517 = uniforms.radius;
    r2_ = (_e515 * _e517);
    let _e520 = p_1[1u];
    let _e522 = p_1[0u];
    let _e525 = uniforms.progress;
    psi = (_e520 + (0.02f * sin(((5f * _e522) + (6f * _e525)))));
    let _e531 = r2_;
    let _e533 = d1_[1u];
    let _e534 = d1_;
    let _e535 = d1_;
    let _e537 = r2_;
    let _e541 = d2_[1u];
    let _e542 = d2_;
    let _e543 = d2_;
    let _e545 = r2_;
    let _e550 = psi;
    psi = (_e550 - (_e531 * ((_e533 / max(dot(_e534, _e535), _e537)) + (_e541 / max(dot(_e542, _e543), _e545)))));
    let _e552 = psi;
    let _e553 = width_1;
    u_1 = (_e552 / _e553);
    let _e555 = d1_;
    l1_ = length(_e555);
    let _e557 = d2_;
    l2_ = length(_e557);
    let _e560 = uniforms.radius;
    let _e561 = l1_;
    let _e562 = l2_;
    inside = (_e560 - min(_e561, _e562));
    let _e565 = y;
    let _e566 = u_1;
    let _e568 = bend;
    field = mix(_e565, (0.62f * _e566), _e568);
    let _e570 = field;
    k_1 = clamp(floor(((_e570 / 0.62f) + 2f)), 0f, 3f);
    let _e575 = k_1;
    let _e576 = k_1;
    z_1 = ((vec2<f32>(_e575, (_e576 + 1f)) - vec2(2f)) * 0.62f);
    let _e582 = inside;
    if (_e582 > -0.002f) {
        let _e584 = field;
        let _e590 = l1_;
        let _e591 = l2_;
        z_1 = (vec2<f32>((clamp(floor(((_e584 / 0.62f) + 2.5f)), 0f, 4f) - 2f), select(-2f, 2f, (_e590 < _e591))) * 0.62f);
    }
    let _e596 = z_1;
    n = ((_e596 / vec2(0.62f)) + vec2(2f));
    let _e602 = n[0u];
    param_21 = _e602;
    let _e603 = u_1;
    param_22 = _e603;
    let _e604 = x_2;
    param_23 = _e604;
    let _e606 = p_1[0u];
    param_24 = _e606;
    let _e607 = width_1;
    param_25 = _e607;
    let _e608 = wakeOf((&param_21), (&param_22), (&param_23), (&param_24), (&param_25));
    let _e609 = inside;
    if (_e609 > -0.002f) {
        local_10 = 1f;
    } else {
        let _e612 = n[1u];
        param_26 = _e612;
        let _e613 = u_1;
        param_27 = _e613;
        let _e614 = x_2;
        param_28 = _e614;
        let _e616 = p_1[0u];
        param_29 = _e616;
        let _e617 = width_1;
        param_30 = _e617;
        let _e618 = wakeOf((&param_26), (&param_27), (&param_28), (&param_29), (&param_30));
        local_10 = _e618;
    }
    let _e619 = local_10;
    head = vec2<f32>(_e608, _e619);
    let _e621 = bend;
    aa = mix(0.03f, 0.0016f, smoothstep(0f, 0.5f, _e621));
    let _e624 = aa;
    let _e626 = aa;
    let _e627 = width_1;
    let _e629 = bend;
    let _e631 = field;
    let _e633 = z_1[0u];
    let _e635 = z_1[1u];
    top = smoothstep(-(_e624), _e626, (mix(0.22f, (_e627 / 0.62f), _e629) * (_e631 - (0.5f * (_e633 + _e635)))));
    let _e641 = inside;
    if (_e641 > -0.002f) {
        let _e643 = inside;
        local_11 = smoothstep(-0.0015f, 0.0015f, _e643);
    } else {
        let _e645 = top;
        local_11 = _e645;
    }
    let _e646 = local_11;
    top = _e646;
    let _e647 = top;
    let _e649 = top;
    share = vec2<f32>((1f - _e647), _e649);
    let _e651 = share;
    let _e652 = head;
    showA = dot(_e651, (vec2(1f) - _e652));
    let _e656 = share;
    let _e657 = head;
    showB = dot(_e656, _e657);
    let _e659 = own;
    a0_ = (vec4<f32>(_e659.x, _e659.y, _e659.z, 1f) * 0.000001f);
    let _e665 = a0_;
    a1_ = _e665;
    let _e666 = a0_;
    b0_ = _e666;
    let _e667 = a0_;
    b1_ = _e667;
    i_3 = 0i;
    loop {
        let _e668 = i_3;
        if (_e668 < 9i) {
            let _e670 = showA;
            if (_e670 > 0f) {
                let _e672 = i_3;
                param_31 = _e672;
                let _e673 = spot((&param_31));
                param_32 = _e673;
                let _e674 = getFromColor((&param_32));
                c_3 = _e674;
                let _e675 = c_3;
                param_33 = _e675.xyz;
                let _e677 = gl_luma((&param_33));
                let _e679 = ma[0u];
                let _e682 = ma[1u];
                let _e684 = z_1;
                d = (vec2(((_e677 - _e679) / _e682)) - _e684);
                let _e688 = c_3[3u];
                let _e689 = d;
                let _e691 = d;
                w = ((exp(((_e689 * -6f) * _e691)) + vec2(0.001f)) * _e688);
                let _e697 = c_3;
                let _e698 = _e697.xyz;
                let _e704 = w[0u];
                let _e706 = a0_;
                a0_ = (_e706 + (vec4<f32>(_e698.x, _e698.y, _e698.z, 1f) * _e704));
                let _e708 = c_3;
                let _e709 = _e708.xyz;
                let _e715 = w[1u];
                let _e717 = a1_;
                a1_ = (_e717 + (vec4<f32>(_e709.x, _e709.y, _e709.z, 1f) * _e715));
            }
            let _e719 = showB;
            if (_e719 > 0f) {
                let _e721 = i_3;
                param_34 = _e721;
                let _e722 = spot((&param_34));
                param_35 = _e722;
                let _e723 = getToColor((&param_35));
                c_4 = _e723;
                let _e724 = c_4;
                param_36 = _e724.xyz;
                let _e726 = gl_luma((&param_36));
                let _e728 = mb[0u];
                let _e731 = mb[1u];
                let _e733 = z_1;
                d_1 = (vec2(((_e726 - _e728) / _e731)) - _e733);
                let _e737 = c_4[3u];
                let _e738 = d_1;
                let _e740 = d_1;
                w_1 = ((exp(((_e738 * -6f) * _e740)) + vec2(0.001f)) * _e737);
                let _e746 = c_4;
                let _e747 = _e746.xyz;
                let _e753 = w_1[0u];
                let _e755 = b0_;
                b0_ = (_e755 + (vec4<f32>(_e747.x, _e747.y, _e747.z, 1f) * _e753));
                let _e757 = c_4;
                let _e758 = _e757.xyz;
                let _e764 = w_1[1u];
                let _e766 = b1_;
                b1_ = (_e766 + (vec4<f32>(_e758.x, _e758.y, _e758.z, 1f) * _e764));
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e768 = i_3;
            i_3 = (_e768 + 1i);
        }
    }
    let _e770 = a0_;
    param_37 = _e770;
    let _e771 = ma;
    param_38 = _e771;
    let _e773 = z_1[0u];
    param_39 = _e773;
    let _e774 = paint((&param_37), (&param_38), (&param_39));
    let _e775 = b0_;
    param_40 = _e775;
    let _e776 = mb;
    param_41 = _e776;
    let _e778 = z_1[0u];
    param_42 = _e778;
    let _e779 = paint((&param_40), (&param_41), (&param_42));
    let _e781 = head[0u];
    c0_ = mix(_e774, _e779, vec3(_e781));
    let _e784 = a1_;
    param_43 = _e784;
    let _e785 = ma;
    param_44 = _e785;
    let _e787 = z_1[1u];
    param_45 = _e787;
    let _e788 = paint((&param_43), (&param_44), (&param_45));
    let _e789 = b1_;
    param_46 = _e789;
    let _e790 = mb;
    param_47 = _e790;
    let _e792 = z_1[1u];
    param_48 = _e792;
    let _e793 = paint((&param_46), (&param_47), (&param_48));
    let _e795 = head[1u];
    c1_ = mix(_e788, _e793, vec3(_e795));
    let _e798 = c0_;
    let _e799 = c1_;
    let _e800 = top;
    col = mix(_e798, _e799, vec3(_e800));
    let _e804 = uniforms.progress;
    let _e807 = uniforms.progress;
    flatness = (smoothstep(0.02f, 0.2f, _e804) * (1f - smoothstep(0.8f, 0.98f, _e807)));
    let _e811 = here;
    let _e813 = col;
    let _e814 = flatness;
    let _e816 = mix(_e811.xyz, _e813, vec3(_e814));
    let _e818 = a_1[3u];
    let _e820 = b_1[3u];
    let _e822 = uniforms.progress;
    return vec4<f32>(_e816.x, _e816.y, _e816.z, mix(_e818, _e820, smoothstep(0.35f, 0.65f, _e822)));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.lanes = params.lanes;
    uniforms.radius = params.radius;
    uniforms.vivid = params.vivid;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
