// Adapted from gl-transitions@3.7.0 (ThreeInks)
struct Params {
    vivid: f32,
    size: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    vivid: f32,
    size: f32,
}

var<private> uniforms: GlUniforms;


fn colorOf(k: ptr<function, vec3<f32>>) -> vec3<f32> {
    var c: vec3<f32>;

    let _e78 = (*k)[1u];
    let _e80 = (*k)[1u];
    let _e84 = (*k)[2u];
    c = (vec3<f32>(_e78, 0f, -(_e80)) + (vec3<f32>(-0.6f, 0.6f, -0.6f) * _e84));
    let _e87 = c;
    let _e89 = (*k)[0u];
    let _e92 = c;
    return ((_e87 + vec3(_e89)) - vec3(dot(_e92, vec3<f32>(0.299f, 0.587f, 0.114f))));
}

fn fold(p: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e76 = (*p);
    let _e77 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e76 - (floor((_e76 / _e77)) * _e77)))));
}

fn axes(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
    let _e76 = (*c_1);
    let _e79 = (*c_1)[0u];
    let _e81 = (*c_1)[2u];
    let _e85 = (*c_1)[1u];
    let _e88 = (*c_1)[0u];
    let _e90 = (*c_1)[2u];
    return vec3<f32>(dot(_e76, vec3<f32>(0.299f, 0.587f, 0.114f)), (0.5f * (_e79 - _e81)), ((0.5f * _e85) - (0.25f * (_e88 + _e90))));
}

fn spot(i: ptr<function, i32>) -> vec2<f32> {
    let _e76 = (*i);
    return fract(((vec2<f32>(0.754878f, 0.56984f) * f32(_e76)) + vec2(0.4f)));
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
    var a: vec4<f32>;
    var param: vec2<f32>;
    var b: vec4<f32>;
    var param_1: vec2<f32>;
    var late: bool;
    var ma: vec3<f32>;
    var mb: vec3<f32>;
    var va: vec3<f32>;
    var vb: vec3<f32>;
    var sum: vec2<f32>;
    var i_1: i32;
    var ca: vec4<f32>;
    var local: vec4<f32>;
    var param_2: i32;
    var param_3: vec2<f32>;
    var cb: vec4<f32>;
    var local_1: vec4<f32>;
    var param_4: i32;
    var param_5: vec2<f32>;
    var ka: vec3<f32>;
    var param_6: vec3<f32>;
    var kb: vec3<f32>;
    var param_7: vec3<f32>;
    var here: vec4<f32>;
    var lag: vec3<f32>;
    var bend: vec3<f32>;
    var local_2: vec3<f32>;
    var y: vec3<f32>;
    var melt: vec3<f32>;
    var acc: vec4<f32>;
    var param_8: vec3<f32>;
    var broad: vec4<f32>;
    var soft: f32;
    var i_2: i32;
    var r: f32;
    var g: f32;
    var q: vec2<f32>;
    var param_9: vec2<f32>;
    var c_2: vec4<f32>;
    var local_3: vec4<f32>;
    var param_10: vec2<f32>;
    var param_11: vec2<f32>;
    var param_12: vec3<f32>;
    var i_3: i32;
    var q_1: vec2<f32>;
    var param_13: i32;
    var c_3: vec4<f32>;
    var local_4: vec4<f32>;
    var param_14: i32;
    var param_15: vec2<f32>;
    var param_16: i32;
    var param_17: vec2<f32>;
    var param_18: vec3<f32>;
    var p_1: vec2<f32>;
    var t: f32;
    var center: vec2<f32>;
    var disc: f32;
    var d: vec2<f32>;
    var band: f32;
    var e: vec2<f32>;
    var plane: f32;
    var aa: vec3<f32>;
    var ink: vec3<f32>;
    var turn: f32;
    var k_1: vec3<f32>;
    var col: vec3<f32>;
    var param_19: vec3<f32>;
    var pa: vec4<f32>;
    var pb: vec4<f32>;
    var i_4: i32;
    var q_2: vec4<f32>;
    var param_20: i32;
    var param_21: vec2<f32>;
    var d_1: vec3<f32>;
    var q_3: vec4<f32>;
    var param_22: i32;
    var param_23: vec2<f32>;
    var d_2: vec3<f32>;
    var near: vec3<f32>;
    var param_24: vec3<f32>;
    var param_25: vec3<f32>;
    var flatness: f32;

    let _e158 = (*uv_2);
    param = _e158;
    let _e159 = getFromColor((&param));
    a = _e159;
    let _e160 = (*uv_2);
    param_1 = _e160;
    let _e161 = getToColor((&param_1));
    b = _e161;
    let _e163 = uniforms.progress;
    late = (_e163 > 0.5f);
    ma = vec3<f32>(0f, 0f, 0f);
    mb = vec3<f32>(0f, 0f, 0f);
    va = vec3<f32>(0f, 0f, 0f);
    vb = vec3<f32>(0f, 0f, 0f);
    sum = vec2<f32>(0.0001f, 0.0001f);
    i_1 = 0i;
    loop {
        let _e165 = i_1;
        if (_e165 < 14i) {
            let _e168 = uniforms.progress;
            if (_e168 < 0.64f) {
                let _e170 = i_1;
                param_2 = _e170;
                let _e171 = spot((&param_2));
                param_3 = _e171;
                let _e172 = getFromColor((&param_3));
                local = _e172;
            } else {
                local = vec4<f32>(0f, 0f, 0f, 0f);
            }
            let _e173 = local;
            ca = _e173;
            let _e175 = uniforms.progress;
            if (_e175 > 0.36f) {
                let _e177 = i_1;
                param_4 = _e177;
                let _e178 = spot((&param_4));
                param_5 = _e178;
                let _e179 = getToColor((&param_5));
                local_1 = _e179;
            } else {
                local_1 = vec4<f32>(0f, 0f, 0f, 0f);
            }
            let _e180 = local_1;
            cb = _e180;
            let _e181 = ca;
            param_6 = _e181.xyz;
            let _e183 = axes((&param_6));
            ka = _e183;
            let _e184 = cb;
            param_7 = _e184.xyz;
            let _e186 = axes((&param_7));
            kb = _e186;
            let _e188 = ca[3u];
            let _e190 = cb[3u];
            let _e192 = sum;
            sum = (_e192 + vec2<f32>(_e188, _e190));
            let _e194 = ka;
            let _e196 = ca[3u];
            let _e198 = ma;
            ma = (_e198 + (_e194 * _e196));
            let _e200 = kb;
            let _e202 = cb[3u];
            let _e204 = mb;
            mb = (_e204 + (_e200 * _e202));
            let _e206 = ka;
            let _e207 = ka;
            let _e210 = ca[3u];
            let _e212 = va;
            va = (_e212 + ((_e206 * _e207) * _e210));
            let _e214 = kb;
            let _e215 = kb;
            let _e218 = cb[3u];
            let _e220 = vb;
            vb = (_e220 + ((_e214 * _e215) * _e218));
            continue;
        } else {
            break;
        }
        continuing {
            let _e222 = i_1;
            i_1 = (_e222 + 1i);
        }
    }
    let _e225 = sum[0u];
    let _e226 = ma;
    ma = (_e226 / vec3(_e225));
    let _e230 = sum[1u];
    let _e231 = mb;
    mb = (_e231 / vec3(_e230));
    let _e234 = va;
    let _e236 = sum[0u];
    let _e239 = ma;
    let _e240 = ma;
    va = (sqrt(max(((_e234 / vec3(_e236)) - (_e239 * _e240)), vec3(0f))) + vec3(0.03f));
    let _e248 = vb;
    let _e250 = sum[1u];
    let _e253 = mb;
    let _e254 = mb;
    vb = (sqrt(max(((_e248 / vec3(_e250)) - (_e253 * _e254)), vec3(0f))) + vec3(0.03f));
    let _e262 = late;
    let _e263 = b;
    let _e264 = a;
    here = select(_e264, _e263, vec4(_e262));
    lag = vec3<f32>(0f, 0.06f, 0.12f);
    let _e267 = late;
    if _e267 {
        let _e268 = lag;
        let _e272 = uniforms.progress;
        local_2 = ((vec3<f32>(0.96f, 0.96f, 0.96f) - _e268.zyx) - vec3(_e272));
    } else {
        let _e276 = uniforms.progress;
        let _e280 = lag;
        local_2 = ((vec3(_e276) - vec3(0.04f)) - _e280);
    }
    let _e282 = local_2;
    bend = smoothstep(vec3(0f), vec3(1f), (_e282 / vec3(0.2f)));
    y = vec3<f32>(0f, 0f, 0f);
    let _e289 = bend[0u];
    let _e291 = bend[1u];
    let _e293 = bend[2u];
    if (min(_e289, min(_e291, _e293)) < 1f) {
        let _e297 = bend;
        melt = smoothstep(vec3(0f), vec3(0.55f), _e297);
        let _e301 = here;
        param_8 = _e301.xyz;
        let _e303 = axes((&param_8));
        let _e309 = here[3u];
        acc = (vec4<f32>(_e303.x, _e303.y, _e303.z, 1f) * _e309);
        let _e311 = late;
        let _e312 = mb;
        let _e313 = ma;
        let _e315 = select(_e313, _e312, vec3(_e311));
        broad = (vec4<f32>(_e315.x, _e315.y, _e315.z, 1f) * 0.001f);
        let _e322 = melt[0u];
        let _e324 = melt[1u];
        let _e326 = melt[2u];
        if (min(_e322, min(_e324, _e326)) < 1f) {
            let _e331 = uniforms.progress;
            let _e334 = uniforms.progress;
            soft = (smoothstep(0f, 0.2f, _e331) * (1f - smoothstep(0.8f, 1f, _e334)));
            i_2 = 0i;
            loop {
                let _e338 = i_2;
                if (_e338 < 14i) {
                    let _e340 = soft;
                    let _e342 = i_2;
                    r = ((0.055f * _e340) * sqrt(((f32(_e342) + 0.5f) / 14f)));
                    let _e348 = i_2;
                    g = (2.39996f * f32(_e348));
                    let _e351 = (*uv_2);
                    let _e352 = r;
                    let _e353 = g;
                    let _e355 = g;
                    let _e360 = uniforms.ratio;
                    param_9 = (_e351 + ((vec2<f32>(cos(_e353), sin(_e355)) * _e352) / vec2<f32>(_e360, 1f)));
                    let _e364 = fold((&param_9));
                    q = _e364;
                    let _e365 = late;
                    if _e365 {
                        let _e366 = q;
                        param_10 = _e366;
                        let _e367 = getToColor((&param_10));
                        local_3 = _e367;
                    } else {
                        let _e368 = q;
                        param_11 = _e368;
                        let _e369 = getFromColor((&param_11));
                        local_3 = _e369;
                    }
                    let _e370 = local_3;
                    c_2 = _e370;
                    let _e371 = c_2;
                    param_12 = _e371.xyz;
                    let _e373 = axes((&param_12));
                    let _e379 = c_2[3u];
                    let _e381 = acc;
                    acc = (_e381 + (vec4<f32>(_e373.x, _e373.y, _e373.z, 1f) * _e379));
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e383 = i_2;
                    i_2 = (_e383 + 1i);
                }
            }
        }
        let _e386 = melt[0u];
        let _e388 = melt[1u];
        let _e390 = melt[2u];
        if (max(_e386, max(_e388, _e390)) > 0f) {
            i_3 = 0i;
            loop {
                let _e394 = i_3;
                if (_e394 < 14i) {
                    let _e396 = (*uv_2);
                    let _e397 = i_3;
                    param_13 = _e397;
                    let _e398 = spot((&param_13));
                    let _e401 = uniforms.ratio;
                    q_1 = ((_e396 - _e398) * vec2<f32>(_e401, 1f));
                    let _e404 = late;
                    if _e404 {
                        let _e405 = i_3;
                        param_14 = _e405;
                        let _e406 = spot((&param_14));
                        param_15 = _e406;
                        let _e407 = getToColor((&param_15));
                        local_4 = _e407;
                    } else {
                        let _e408 = i_3;
                        param_16 = _e408;
                        let _e409 = spot((&param_16));
                        param_17 = _e409;
                        let _e410 = getFromColor((&param_17));
                        local_4 = _e410;
                    }
                    let _e411 = local_4;
                    c_3 = _e411;
                    let _e412 = c_3;
                    param_18 = _e412.xyz;
                    let _e414 = axes((&param_18));
                    let _e420 = c_3[3u];
                    let _e422 = q_1;
                    let _e423 = q_1;
                    let _e428 = broad;
                    broad = (_e428 + ((vec4<f32>(_e414.x, _e414.y, _e414.z, 1f) * _e420) * exp((-26f * dot(_e422, _e423)))));
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e430 = i_3;
                    i_3 = (_e430 + 1i);
                }
            }
        }
        let _e432 = acc;
        let _e435 = acc[3u];
        let _e439 = broad;
        let _e442 = broad[3u];
        let _e445 = melt;
        y = mix((_e432.xyz / vec3(max(_e435, 0.0001f))), (_e439.xyz / vec3(_e442)), _e445);
        let _e447 = y;
        let _e448 = late;
        let _e449 = mb;
        let _e450 = ma;
        let _e454 = late;
        let _e455 = vb;
        let _e456 = va;
        y = (((_e447 - select(_e450, _e449, vec3(_e448))) / select(_e456, _e455, vec3(_e454))) * 0.22f);
    }
    let _e461 = (*uv_2);
    let _e465 = uniforms.ratio;
    p_1 = ((_e461 - vec2(0.5f)) * vec2<f32>(_e465, 1f));
    let _e469 = uniforms.progress;
    t = (_e469 * 3.14159f);
    let _e472 = uniforms.ratio;
    let _e474 = t;
    let _e477 = t;
    center = vec2<f32>(((0.22f * _e472) * cos(_e474)), (0.1f * sin(_e477)));
    let _e482 = uniforms.size;
    let _e485 = uniforms.ratio;
    let _e490 = p_1;
    let _e491 = center;
    disc = (((0.36f * _e482) * min(1f, (0.4f + (0.5f * _e485)))) - length((_e490 - _e491)));
    let _e495 = t;
    let _e499 = t;
    d = vec2<f32>(cos(((_e495 * 0.5f) + 0.6f)), sin(((_e499 * 0.5f) + 0.6f)));
    let _e505 = uniforms.size;
    let _e507 = p_1;
    let _e508 = d;
    let _e510 = t;
    band = ((0.17f * _e505) - abs((dot(_e507, _e508) - (0.1f * cos(_e510)))));
    let _e516 = t;
    let _e521 = t;
    e = vec2<f32>(cos(((-(_e516) * 0.7f) + 2.2f)), sin(((-(_e521) * 0.7f) + 2.2f)));
    let _e527 = p_1;
    let _e528 = e;
    let _e530 = t;
    plane = (dot(_e527, _e528) - (0.08f * sin((2f * _e530))));
    let _e535 = bend;
    aa = mix(vec3<f32>(0.02f, 0.02f, 0.02f), vec3<f32>(0.002f, 0.002f, 0.002f), _e535);
    let _e537 = aa;
    let _e539 = aa;
    let _e540 = y;
    let _e541 = plane;
    let _e542 = disc;
    let _e543 = band;
    let _e545 = bend;
    ink = smoothstep(-(_e537), _e539, mix(_e540, vec3<f32>(_e541, _e542, _e543), _e545));
    let _e549 = uniforms.progress;
    turn = smoothstep(0.37f, 0.63f, _e549);
    let _e551 = turn;
    let _e553 = sum[1u];
    let _e555 = turn;
    let _e557 = sum[1u];
    let _e559 = turn;
    let _e562 = sum[0u];
    turn = ((_e551 * _e553) / ((_e555 * _e557) + ((1f - _e559) * _e562)));
    let _e566 = ink;
    ink = (((_e566 * 2f) - vec3(1f)) * vec3<f32>(1.15f, 1.25f, 1.4f));
    let _e571 = ma;
    let _e572 = va;
    let _e573 = ink;
    let _e576 = mb;
    let _e577 = vb;
    let _e578 = ink;
    let _e581 = turn;
    k_1 = mix((_e571 + (_e572 * _e573)), (_e576 + (_e577 * _e578)), vec3(_e581));
    let _e584 = k_1;
    param_19 = _e584;
    let _e585 = colorOf((&param_19));
    col = _e585;
    pa = vec4<f32>(0f, 0f, 0f, 0f);
    pb = vec4<f32>(0f, 0f, 0f, 0f);
    i_4 = 0i;
    loop {
        let _e586 = i_4;
        if (_e586 < 14i) {
            let _e588 = turn;
            if (_e588 < 1f) {
                let _e590 = i_4;
                param_20 = _e590;
                let _e591 = spot((&param_20));
                param_21 = _e591;
                let _e592 = getFromColor((&param_21));
                q_2 = _e592;
                let _e593 = q_2;
                let _e595 = col;
                d_1 = (_e593.xyz - _e595);
                let _e597 = q_2;
                let _e598 = _e597.xyz;
                let _e604 = q_2[3u];
                let _e605 = d_1;
                let _e606 = d_1;
                let _e613 = pa;
                pa = (_e613 + (vec4<f32>(_e598.x, _e598.y, _e598.z, 1f) * ((_e604 * exp((-30f * dot(_e605, _e606)))) + 0.00001f)));
            }
            let _e615 = turn;
            if (_e615 > 0f) {
                let _e617 = i_4;
                param_22 = _e617;
                let _e618 = spot((&param_22));
                param_23 = _e618;
                let _e619 = getToColor((&param_23));
                q_3 = _e619;
                let _e620 = q_3;
                let _e622 = col;
                d_2 = (_e620.xyz - _e622);
                let _e624 = q_3;
                let _e625 = _e624.xyz;
                let _e631 = q_3[3u];
                let _e632 = d_2;
                let _e633 = d_2;
                let _e640 = pb;
                pb = (_e640 + (vec4<f32>(_e625.x, _e625.y, _e625.z, 1f) * ((_e631 * exp((-30f * dot(_e632, _e633)))) + 0.00001f)));
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e642 = i_4;
            i_4 = (_e642 + 1i);
        }
    }
    let _e644 = pa;
    let _e647 = pa[3u];
    let _e651 = pb;
    let _e654 = pb[3u];
    let _e658 = turn;
    param_24 = mix((_e644.xyz / vec3(max(_e647, 0.00001f))), (_e651.xyz / vec3(max(_e654, 0.00001f))), vec3(_e658));
    let _e661 = axes((&param_24));
    near = _e661;
    let _e662 = k_1;
    let _e664 = near;
    let _e669 = uniforms.vivid;
    let _e672 = (mix(_e662.yz, _e664.yz, vec2(0.6f)) * (1f + (0.6f * _e669)));
    k_1[1u] = _e672.x;
    k_1[2u] = _e672.y;
    let _e677 = k_1;
    param_25 = _e677;
    let _e678 = colorOf((&param_25));
    col = clamp(_e678, vec3(0f), vec3(1f));
    let _e683 = uniforms.progress;
    let _e686 = uniforms.progress;
    flatness = (smoothstep(0f, 0.16f, _e683) * (1f - smoothstep(0.84f, 1f, _e686)));
    let _e690 = here;
    let _e692 = col;
    let _e693 = flatness;
    let _e695 = mix(_e690.xyz, _e692, vec3(_e693));
    let _e697 = a[3u];
    let _e699 = b[3u];
    let _e701 = uniforms.progress;
    return vec4<f32>(_e695.x, _e695.y, _e695.z, mix(_e697, _e699, smoothstep(0.34f, 0.66f, _e701)));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.vivid = params.vivid;
    uniforms.size = params.size;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
