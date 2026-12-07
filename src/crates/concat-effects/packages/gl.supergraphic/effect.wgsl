// Adapted from gl-transitions@3.7.0 (Supergraphic)
struct Params {
    stripe: f32,
    vivid: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    stripe: f32,
    vivid: f32,
}

var<private> uniforms: GlUniforms;


fn gl_luma(c: ptr<function, vec3<f32>>) -> f32 {
    let _e75 = (*c);
    return dot(_e75, vec3<f32>(0.299f, 0.587f, 0.114f));
}

fn paint(sum: ptr<function, vec4<f32>>, stats: ptr<function, vec2<f32>>, z: ptr<function, f32>) -> vec3<f32> {
    var c_1: vec3<f32>;
    var param: vec3<f32>;

    let _e79 = (*sum);
    let _e82 = (*sum)[3u];
    c_1 = (_e79.xyz / vec3(_e82));
    let _e86 = (*stats)[0u];
    let _e87 = (*z);
    let _e90 = (*stats)[1u];
    let _e93 = c_1;
    let _e94 = c_1;
    param = _e94;
    let _e95 = gl_luma((&param));
    let _e99 = uniforms.vivid;
    return clamp((vec3((_e86 + ((1.2f * _e87) * _e90))) + ((_e93 - vec3(_e95)) * _e99)), vec3(0f), vec3(1f));
}

fn reach_u0028_() -> f32 {
    let _e75 = uniforms.ratio;
    return ((0.75f * _e75) + 0.8f);
}

fn ease(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
    let _e77 = (*x);
    let _e78 = (*a);
    let _e80 = (*b);
    let _e81 = (*a);
    (*x) = clamp(((_e77 - _e78) / (_e80 - _e81)), 0f, 1f);
    let _e85 = (*x);
    let _e86 = (*x);
    let _e88 = (*x);
    let _e90 = (*x);
    let _e91 = (*x);
    return (((_e85 * _e86) * _e88) * ((_e90 * ((_e91 * 6f) - 15f)) + 10f));
}

fn headOf(k: ptr<function, f32>, u: ptr<function, f32>, along: ptr<function, f32>, width: ptr<function, f32>) -> f32 {
    var v: f32;
    var local: f32;
    var local_1: f32;
    var start: f32;
    var run: f32;
    var param_1: f32;
    var param_2: f32;
    var param_3: f32;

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
    let _e101 = (*k);
    let _e102 = (2f * _e101);
    start = (0.26f + (0.04f * (_e102 - (floor((_e102 / 5f)) * 5f))));
    let _e109 = start;
    let _e111 = start;
    param_1 = _e111;
    param_2 = (_e109 + 0.32f);
    let _e113 = uniforms.progress;
    param_3 = _e113;
    let _e114 = ease((&param_1), (&param_2), (&param_3));
    let _e117 = reach_u0028_();
    run = (((2f * _e114) - 1f) * _e117);
    let _e119 = run;
    let _e120 = (*along);
    let _e122 = v;
    let _e123 = v;
    let _e128 = (*width);
    return smoothstep(-0.002f, 0.002f, ((_e119 - _e120) + (sqrt(max((0.25f - (_e122 * _e123)), 0f)) * _e128)));
}

fn fold(p: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e75 = (*p);
    let _e76 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e75 - (floor((_e75 / _e76)) * _e76)))));
}

fn spot(i: ptr<function, i32>) -> vec2<f32> {
    let _e75 = (*i);
    return fract(((vec2<f32>(0.754878f, 0.56984f) * f32(_e75)) + vec2(0.4f)));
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
    var param_4: vec2<f32>;
    var b_1: vec4<f32>;
    var param_5: vec2<f32>;
    var late: bool;
    var bend: f32;
    var local_2: f32;
    var asp: vec2<f32>;
    var own: vec3<f32>;
    var sum_1: vec2<f32>;
    var ma: vec2<f32>;
    var param_6: vec3<f32>;
    var param_7: vec3<f32>;
    var param_8: vec3<f32>;
    var mb: vec2<f32>;
    var broad: vec4<f32>;
    var i_1: i32;
    var ca: vec4<f32>;
    var local_3: vec4<f32>;
    var param_9: i32;
    var param_10: vec2<f32>;
    var cb: vec4<f32>;
    var local_4: vec4<f32>;
    var param_11: i32;
    var param_12: vec2<f32>;
    var l: vec2<f32>;
    var param_13: vec3<f32>;
    var param_14: vec3<f32>;
    var q: vec2<f32>;
    var param_15: i32;
    var here: vec4<f32>;
    var acc: vec2<f32>;
    var param_16: vec3<f32>;
    var soft: f32;
    var local_5: f32;
    var i_2: i32;
    var g: f32;
    var q_1: vec2<f32>;
    var param_17: vec2<f32>;
    var c_2: vec4<f32>;
    var local_6: vec4<f32>;
    var param_18: vec2<f32>;
    var param_19: vec2<f32>;
    var param_20: vec3<f32>;
    var melted: vec2<f32>;
    var local_7: vec2<f32>;
    var y: f32;
    var local_8: f32;
    var local_9: f32;
    var p_1: vec2<f32>;
    var t: f32;
    var g_1: vec2<f32>;
    var side: f32;
    var radius: f32;
    var o: vec2<f32>;
    var width_1: f32;
    var u_1: f32;
    var far: f32;
    var along_1: f32;
    var field: f32;
    var k_1: f32;
    var z_1: vec2<f32>;
    var head: vec2<f32>;
    var param_21: f32;
    var param_22: f32;
    var param_23: f32;
    var param_24: f32;
    var param_25: f32;
    var param_26: f32;
    var param_27: f32;
    var param_28: f32;
    var aa: f32;
    var top: f32;
    var share: vec2<f32>;
    var showA: f32;
    var showB: f32;
    var a0_: vec4<f32>;
    var a1_: vec4<f32>;
    var b0_: vec4<f32>;
    var b1_: vec4<f32>;
    var i_3: i32;
    var c_3: vec4<f32>;
    var param_29: i32;
    var param_30: vec2<f32>;
    var d: vec2<f32>;
    var param_31: vec3<f32>;
    var w: vec2<f32>;
    var c_4: vec4<f32>;
    var param_32: i32;
    var param_33: vec2<f32>;
    var d_1: vec2<f32>;
    var param_34: vec3<f32>;
    var w_1: vec2<f32>;
    var c0_: vec3<f32>;
    var param_35: vec4<f32>;
    var param_36: vec2<f32>;
    var param_37: f32;
    var param_38: vec4<f32>;
    var param_39: vec2<f32>;
    var param_40: f32;
    var c1_: vec3<f32>;
    var param_41: vec4<f32>;
    var param_42: vec2<f32>;
    var param_43: f32;
    var param_44: vec4<f32>;
    var param_45: vec2<f32>;
    var param_46: f32;
    var col: vec3<f32>;
    var flatness: f32;
    var phi_527_: bool;

    let _e184 = (*uv_2);
    param_4 = _e184;
    let _e185 = getFromColor((&param_4));
    a_1 = _e185;
    let _e186 = (*uv_2);
    param_5 = _e186;
    let _e187 = getToColor((&param_5));
    b_1 = _e187;
    let _e189 = uniforms.progress;
    late = (_e189 > 0.5f);
    let _e191 = late;
    if _e191 {
        let _e193 = uniforms.progress;
        local_2 = (0.98f - _e193);
    } else {
        let _e196 = uniforms.progress;
        local_2 = (_e196 - 0.02f);
    }
    let _e198 = local_2;
    bend = smoothstep(0f, 1f, (_e198 / 0.36f));
    let _e201 = bend;
    let _e202 = bend;
    bend = (_e202 * _e201);
    let _e205 = uniforms.ratio;
    asp = vec2<f32>(_e205, 1f);
    let _e207 = a_1;
    let _e210 = a_1[3u];
    let _e212 = b_1;
    let _e215 = b_1[3u];
    let _e219 = a_1[3u];
    let _e221 = b_1[3u];
    own = (((_e207.xyz * _e210) + (_e212.xyz * _e215)) / vec3(max((_e219 + _e221), 0.0001f)));
    sum_1 = vec2<f32>(0.0001f, 0.0001f);
    let _e226 = own;
    param_6 = _e226;
    let _e227 = gl_luma((&param_6));
    let _e228 = own;
    param_7 = _e228;
    let _e229 = gl_luma((&param_7));
    let _e230 = own;
    param_8 = _e230;
    let _e231 = gl_luma((&param_8));
    ma = (vec2<f32>(_e227, (_e229 * _e231)) * 0.0001f);
    let _e235 = ma;
    mb = _e235;
    broad = vec4<f32>(0.000001f, 0.000001f, 0.000001f, 0.000001f);
    i_1 = 0i;
    loop {
        let _e236 = i_1;
        if (_e236 < 9i) {
            let _e239 = uniforms.progress;
            if (_e239 < 0.74f) {
                let _e241 = i_1;
                param_9 = _e241;
                let _e242 = spot((&param_9));
                param_10 = _e242;
                let _e243 = getFromColor((&param_10));
                local_3 = _e243;
            } else {
                local_3 = vec4<f32>(0f, 0f, 0f, 0f);
            }
            let _e244 = local_3;
            ca = _e244;
            let _e246 = uniforms.progress;
            if (_e246 > 0.26f) {
                let _e248 = i_1;
                param_11 = _e248;
                let _e249 = spot((&param_11));
                param_12 = _e249;
                let _e250 = getToColor((&param_12));
                local_4 = _e250;
            } else {
                local_4 = vec4<f32>(0f, 0f, 0f, 0f);
            }
            let _e251 = local_4;
            cb = _e251;
            let _e252 = ca;
            param_13 = _e252.xyz;
            let _e254 = gl_luma((&param_13));
            let _e255 = cb;
            param_14 = _e255.xyz;
            let _e257 = gl_luma((&param_14));
            l = vec2<f32>(_e254, _e257);
            let _e260 = ca[3u];
            let _e262 = cb[3u];
            let _e264 = sum_1;
            sum_1 = (_e264 + vec2<f32>(_e260, _e262));
            let _e267 = l[0u];
            let _e269 = l[0u];
            let _e271 = l[0u];
            let _e275 = ca[3u];
            let _e277 = ma;
            ma = (_e277 + (vec2<f32>(_e267, (_e269 * _e271)) * _e275));
            let _e280 = l[1u];
            let _e282 = l[1u];
            let _e284 = l[1u];
            let _e288 = cb[3u];
            let _e290 = mb;
            mb = (_e290 + (vec2<f32>(_e280, (_e282 * _e284)) * _e288));
            let _e292 = (*uv_2);
            let _e293 = i_1;
            param_15 = _e293;
            let _e294 = spot((&param_15));
            let _e296 = asp;
            q = ((_e292 - _e294) * _e296);
            let _e299 = l[0u];
            let _e302 = ca[3u];
            let _e303 = (vec2<f32>(_e299, 1f) * _e302);
            let _e305 = l[1u];
            let _e308 = cb[3u];
            let _e309 = (vec2<f32>(_e305, 1f) * _e308);
            let _e315 = q;
            let _e316 = q;
            let _e321 = broad;
            broad = (_e321 + (vec4<f32>(_e303.x, _e303.y, _e309.x, _e309.y) * exp((-26f * dot(_e315, _e316)))));
            continue;
        } else {
            break;
        }
        continuing {
            let _e323 = i_1;
            i_1 = (_e323 + 1i);
        }
    }
    let _e326 = sum_1[0u];
    let _e327 = ma;
    ma = (_e327 / vec2(_e326));
    let _e331 = sum_1[1u];
    let _e332 = mb;
    mb = (_e332 / vec2(_e331));
    let _e336 = ma[1u];
    let _e338 = ma[0u];
    let _e340 = ma[0u];
    ma[1u] = (sqrt(max((_e336 - (_e338 * _e340)), 0f)) + 0.03f);
    let _e348 = mb[1u];
    let _e350 = mb[0u];
    let _e352 = mb[0u];
    mb[1u] = (sqrt(max((_e348 - (_e350 * _e352)), 0f)) + 0.03f);
    let _e359 = late;
    let _e360 = b_1;
    let _e361 = a_1;
    here = select(_e361, _e360, vec4(_e359));
    let _e364 = here;
    param_16 = _e364.xyz;
    let _e366 = gl_luma((&param_16));
    let _e369 = here[3u];
    acc = (vec2<f32>(_e366, 1f) * _e369);
    let _e372 = uniforms.progress;
    let _e373 = (_e372 < 0.26f);
    phi_527_ = _e373;
    if !(_e373) {
        let _e376 = uniforms.progress;
        phi_527_ = (_e376 > 0.74f);
    }
    let _e379 = phi_527_;
    if _e379 {
        let _e380 = late;
        if _e380 {
            let _e382 = uniforms.progress;
            local_5 = (1f - _e382);
        } else {
            let _e385 = uniforms.progress;
            local_5 = _e385;
        }
        let _e386 = local_5;
        soft = (0.045f * smoothstep(0f, 0.2f, _e386));
        i_2 = 0i;
        loop {
            let _e389 = i_2;
            if (_e389 < 14i) {
                let _e391 = i_2;
                g = (2.39996f * f32(_e391));
                let _e394 = (*uv_2);
                let _e395 = soft;
                let _e396 = i_2;
                let _e402 = g;
                let _e404 = g;
                let _e408 = asp;
                param_17 = (_e394 + ((vec2<f32>(cos(_e402), sin(_e404)) * (_e395 * sqrt(((f32(_e396) + 0.5f) / 14f)))) / _e408));
                let _e411 = fold((&param_17));
                q_1 = _e411;
                let _e412 = late;
                if _e412 {
                    let _e413 = q_1;
                    param_18 = _e413;
                    let _e414 = getToColor((&param_18));
                    local_6 = _e414;
                } else {
                    let _e415 = q_1;
                    param_19 = _e415;
                    let _e416 = getFromColor((&param_19));
                    local_6 = _e416;
                }
                let _e417 = local_6;
                c_2 = _e417;
                let _e418 = c_2;
                param_20 = _e418.xyz;
                let _e420 = gl_luma((&param_20));
                let _e423 = c_2[3u];
                let _e425 = acc;
                acc = (_e425 + (vec2<f32>(_e420, 1f) * _e423));
                continue;
            } else {
                break;
            }
            continuing {
                let _e427 = i_2;
                i_2 = (_e427 + 1i);
            }
        }
    }
    let _e429 = late;
    if _e429 {
        let _e430 = broad;
        local_7 = _e430.zw;
    } else {
        let _e432 = broad;
        local_7 = _e432.xy;
    }
    let _e434 = local_7;
    melted = _e434;
    let _e436 = acc[0u];
    let _e438 = acc[1u];
    let _e442 = melted[0u];
    let _e444 = melted[1u];
    let _e446 = bend;
    y = mix((_e436 / max(_e438, 0.0001f)), (_e442 / _e444), smoothstep(0f, 0.54f, _e446));
    let _e449 = y;
    let _e450 = late;
    if _e450 {
        let _e452 = mb[0u];
        local_8 = _e452;
    } else {
        let _e454 = ma[0u];
        local_8 = _e454;
    }
    let _e455 = local_8;
    let _e457 = late;
    if _e457 {
        let _e459 = mb[1u];
        local_9 = _e459;
    } else {
        let _e461 = ma[1u];
        local_9 = _e461;
    }
    let _e462 = local_9;
    y = ((_e449 - _e455) / _e462);
    let _e464 = (*uv_2);
    let _e467 = asp;
    p_1 = ((_e464 - vec2(0.5f)) * _e467);
    let _e470 = uniforms.progress;
    t = mix(-0.35f, 0.3f, _e470);
    let _e472 = t;
    let _e475 = p_1[0u];
    let _e477 = t;
    let _e480 = p_1[1u];
    let _e483 = t;
    let _e486 = p_1[1u];
    let _e488 = t;
    let _e491 = p_1[0u];
    g_1 = vec2<f32>(((cos(_e472) * _e475) + (sin(_e477) * _e480)), ((cos(_e483) * _e486) - (sin(_e488) * _e491)));
    let _e496 = g_1[0u];
    side = select(-1f, 1f, (_e496 < 0f));
    let _e500 = uniforms.progress;
    radius = (0.58f + (0.1f * sin((6.2832f * _e500))));
    let _e506 = g_1[0u];
    let _e510 = side;
    let _e512 = g_1[1u];
    let _e514 = radius;
    o = vec2<f32>((-(abs(_e506)) - 0.00001f), ((_e510 * _e512) + _e514));
    let _e518 = uniforms.stripe;
    width_1 = (0.15f * _e518);
    let _e520 = side;
    let _e521 = o;
    let _e523 = radius;
    let _e526 = width_1;
    u_1 = ((_e520 * (length(_e521) - _e523)) / _e526);
    let _e528 = reach_u0028_();
    far = (_e528 - 0.13f);
    let _e530 = side;
    let _e532 = o[0u];
    let _e534 = o[1u];
    let _e537 = radius;
    let _e539 = far;
    let _e541 = far;
    along_1 = clamp(((_e530 * atan2(_e532, _e534)) * _e537), -(_e539), _e541);
    let _e543 = y;
    let _e544 = u_1;
    let _e546 = bend;
    field = mix(_e543, (0.62f * _e544), _e546);
    let _e548 = field;
    k_1 = clamp(floor(((_e548 / 0.62f) + 2f)), 0f, 3f);
    let _e553 = k_1;
    let _e554 = k_1;
    z_1 = ((vec2<f32>(_e553, (_e554 + 1f)) - vec2(2f)) * 0.62f);
    let _e560 = k_1;
    param_21 = _e560;
    let _e561 = u_1;
    param_22 = _e561;
    let _e562 = along_1;
    param_23 = _e562;
    let _e563 = width_1;
    param_24 = _e563;
    let _e564 = headOf((&param_21), (&param_22), (&param_23), (&param_24));
    let _e565 = k_1;
    param_25 = (_e565 + 1f);
    let _e567 = u_1;
    param_26 = _e567;
    let _e568 = along_1;
    param_27 = _e568;
    let _e569 = width_1;
    param_28 = _e569;
    let _e570 = headOf((&param_25), (&param_26), (&param_27), (&param_28));
    head = vec2<f32>(_e564, _e570);
    let _e572 = bend;
    aa = mix(0.03f, 0.0016f, smoothstep(0f, 0.5f, _e572));
    let _e575 = aa;
    let _e577 = aa;
    let _e578 = width_1;
    let _e580 = bend;
    let _e582 = field;
    let _e584 = z_1[0u];
    let _e586 = z_1[1u];
    top = smoothstep(-(_e575), _e577, (mix(0.22f, (_e578 / 0.62f), _e580) * (_e582 - (0.5f * (_e584 + _e586)))));
    let _e592 = top;
    let _e594 = top;
    share = vec2<f32>((1f - _e592), _e594);
    let _e596 = share;
    let _e597 = head;
    showA = dot(_e596, (vec2(1f) - _e597));
    let _e601 = share;
    let _e602 = head;
    showB = dot(_e601, _e602);
    let _e604 = own;
    a0_ = (vec4<f32>(_e604.x, _e604.y, _e604.z, 1f) * 0.000001f);
    let _e610 = a0_;
    a1_ = _e610;
    let _e611 = a0_;
    b0_ = _e611;
    let _e612 = a0_;
    b1_ = _e612;
    i_3 = 0i;
    loop {
        let _e613 = i_3;
        if (_e613 < 9i) {
            let _e615 = showA;
            if (_e615 > 0f) {
                let _e617 = i_3;
                param_29 = _e617;
                let _e618 = spot((&param_29));
                param_30 = _e618;
                let _e619 = getFromColor((&param_30));
                c_3 = _e619;
                let _e620 = c_3;
                param_31 = _e620.xyz;
                let _e622 = gl_luma((&param_31));
                let _e624 = ma[0u];
                let _e627 = ma[1u];
                let _e629 = z_1;
                d = (vec2(((_e622 - _e624) / _e627)) - _e629);
                let _e633 = c_3[3u];
                let _e634 = d;
                let _e636 = d;
                w = ((exp(((_e634 * -6f) * _e636)) + vec2(0.001f)) * _e633);
                let _e642 = c_3;
                let _e643 = _e642.xyz;
                let _e649 = w[0u];
                let _e651 = a0_;
                a0_ = (_e651 + (vec4<f32>(_e643.x, _e643.y, _e643.z, 1f) * _e649));
                let _e653 = c_3;
                let _e654 = _e653.xyz;
                let _e660 = w[1u];
                let _e662 = a1_;
                a1_ = (_e662 + (vec4<f32>(_e654.x, _e654.y, _e654.z, 1f) * _e660));
            }
            let _e664 = showB;
            if (_e664 > 0f) {
                let _e666 = i_3;
                param_32 = _e666;
                let _e667 = spot((&param_32));
                param_33 = _e667;
                let _e668 = getToColor((&param_33));
                c_4 = _e668;
                let _e669 = c_4;
                param_34 = _e669.xyz;
                let _e671 = gl_luma((&param_34));
                let _e673 = mb[0u];
                let _e676 = mb[1u];
                let _e678 = z_1;
                d_1 = (vec2(((_e671 - _e673) / _e676)) - _e678);
                let _e682 = c_4[3u];
                let _e683 = d_1;
                let _e685 = d_1;
                w_1 = ((exp(((_e683 * -6f) * _e685)) + vec2(0.001f)) * _e682);
                let _e691 = c_4;
                let _e692 = _e691.xyz;
                let _e698 = w_1[0u];
                let _e700 = b0_;
                b0_ = (_e700 + (vec4<f32>(_e692.x, _e692.y, _e692.z, 1f) * _e698));
                let _e702 = c_4;
                let _e703 = _e702.xyz;
                let _e709 = w_1[1u];
                let _e711 = b1_;
                b1_ = (_e711 + (vec4<f32>(_e703.x, _e703.y, _e703.z, 1f) * _e709));
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e713 = i_3;
            i_3 = (_e713 + 1i);
        }
    }
    let _e715 = a0_;
    param_35 = _e715;
    let _e716 = ma;
    param_36 = _e716;
    let _e718 = z_1[0u];
    param_37 = _e718;
    let _e719 = paint((&param_35), (&param_36), (&param_37));
    let _e720 = b0_;
    param_38 = _e720;
    let _e721 = mb;
    param_39 = _e721;
    let _e723 = z_1[0u];
    param_40 = _e723;
    let _e724 = paint((&param_38), (&param_39), (&param_40));
    let _e726 = head[0u];
    c0_ = mix(_e719, _e724, vec3(_e726));
    let _e729 = a1_;
    param_41 = _e729;
    let _e730 = ma;
    param_42 = _e730;
    let _e732 = z_1[1u];
    param_43 = _e732;
    let _e733 = paint((&param_41), (&param_42), (&param_43));
    let _e734 = b1_;
    param_44 = _e734;
    let _e735 = mb;
    param_45 = _e735;
    let _e737 = z_1[1u];
    param_46 = _e737;
    let _e738 = paint((&param_44), (&param_45), (&param_46));
    let _e740 = head[1u];
    c1_ = mix(_e733, _e738, vec3(_e740));
    let _e743 = c0_;
    let _e744 = c1_;
    let _e745 = top;
    col = mix(_e743, _e744, vec3(_e745));
    let _e749 = uniforms.progress;
    let _e752 = uniforms.progress;
    flatness = (smoothstep(0.02f, 0.2f, _e749) * (1f - smoothstep(0.8f, 0.98f, _e752)));
    let _e756 = here;
    let _e758 = col;
    let _e759 = flatness;
    let _e761 = mix(_e756.xyz, _e758, vec3(_e759));
    let _e763 = a_1[3u];
    let _e765 = b_1[3u];
    let _e767 = uniforms.progress;
    return vec4<f32>(_e761.x, _e761.y, _e761.z, mix(_e763, _e765, smoothstep(0.35f, 0.65f, _e767)));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.stripe = params.stripe;
    uniforms.vivid = params.vivid;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
