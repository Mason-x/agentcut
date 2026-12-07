// Adapted from gl-transitions@3.7.0 (CloudBanks)
struct Params {
    drift: f32,
    vivid: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    drift: f32,
    vivid: f32,
}

var<private> uniforms: GlUniforms;


fn gl_luma(c: ptr<function, vec3<f32>>) -> f32 {
    let _e89 = (*c);
    return dot(_e89, vec3<f32>(0.299f, 0.587f, 0.114f));
}

fn paint(sum: ptr<function, vec4<f32>>, stats: ptr<function, vec2<f32>>, z: ptr<function, f32>) -> vec3<f32> {
    var c_1: vec3<f32>;
    var param: vec3<f32>;

    let _e93 = (*sum);
    let _e96 = (*sum)[3u];
    c_1 = (_e93.xyz / vec3(_e96));
    let _e100 = (*stats)[0u];
    let _e101 = (*z);
    let _e104 = (*stats)[1u];
    let _e107 = c_1;
    let _e108 = c_1;
    param = _e108;
    let _e109 = gl_luma((&param));
    let _e113 = uniforms.vivid;
    return clamp((vec3((_e100 + ((1.2f * _e101) * _e104))) + ((_e107 - vec3(_e109)) * _e113)), vec3(0f), vec3(1f));
}

fn ease(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
    let _e91 = (*x);
    let _e92 = (*a);
    let _e94 = (*b);
    let _e95 = (*a);
    (*x) = clamp(((_e91 - _e92) / (_e94 - _e95)), 0f, 1f);
    let _e99 = (*x);
    let _e100 = (*x);
    let _e102 = (*x);
    let _e104 = (*x);
    let _e105 = (*x);
    return (((_e99 * _e100) * _e102) * ((_e104 * ((_e105 * 6f) - 15f)) + 10f));
}

fn gl_hash(p: ptr<function, vec2<f32>>) -> vec2<f32> {
    var q: vec3<f32>;

    let _e90 = (*p);
    q = fract((_e90.xyx * vec3<f32>(0.1031f, 0.103f, 0.0973f)));
    let _e94 = q;
    let _e95 = q;
    let _e100 = q;
    q = (_e100 + vec3(dot(_e94, (_e95.yzx + vec3(33.33f)))));
    let _e103 = q;
    let _e105 = q;
    let _e108 = q;
    return fract(((_e103.xx + _e105.yz) * _e108.zy));
}

fn bank(n: ptr<function, f32>, p_1: ptr<function, vec2<f32>>) -> vec2<f32> {
    var base: f32;
    var way: f32;
    var x_1: f32;
    var cell: f32;
    var d: vec2<f32>;
    var i: i32;
    var id: f32;
    var h: vec2<f32>;
    var param_1: vec2<f32>;
    var big: f32;
    var c_2: vec2<f32>;
    var l: f32;
    var start: f32;
    var param_2: f32;
    var param_3: f32;
    var param_4: f32;
    var param_5: f32;
    var param_6: f32;
    var param_7: f32;

    let _e109 = (*n);
    base = (0.12f - (0.17f * _e109));
    let _e112 = (*n);
    way = ((2f * (_e112 - (floor((_e112 / 2f)) * 2f))) - 1f);
    let _e120 = (*p_1)[0u];
    let _e121 = way;
    let _e123 = uniforms.drift;
    let _e126 = uniforms.progress;
    let _e129 = (*n);
    x_1 = ((_e120 + (((_e121 * _e123) * (_e126 - 0.5f)) * (0.5f + (0.2f * _e129)))) + 7f);
    let _e135 = x_1;
    cell = floor((_e135 / 0.26f));
    let _e139 = (*p_1)[1u];
    let _e140 = base;
    d = vec2<f32>((_e139 - _e140), 1f);
    i = -2i;
    loop {
        let _e143 = i;
        if (_e143 < 3i) {
            let _e145 = cell;
            let _e146 = i;
            id = (_e145 + f32(_e146));
            let _e149 = id;
            let _e150 = (*n);
            param_1 = vec2<f32>(_e149, (3f + (7f * _e150)));
            let _e154 = gl_hash((&param_1));
            h = _e154;
            let _e155 = id;
            let _e157 = (*n);
            big = smoothstep(0.1f, 0.9f, (0.5f + (0.5f * sin(((_e155 * 1.15f) + (_e157 * 2f))))));
            let _e164 = id;
            let _e167 = h[0u];
            let _e171 = base;
            let _e172 = big;
            c_2 = vec2<f32>((((_e164 + 0.25f) + (0.5f * _e167)) * 0.26f), (_e171 + (0.1f * _e172)));
            let _e176 = x_1;
            let _e178 = (*p_1)[1u];
            let _e180 = c_2;
            l = length((vec2<f32>(_e176, _e178) - _e180));
            let _e183 = (*n);
            let _e187 = h[0u];
            start = ((0.26f + (0.05f * _e183)) + (0.1f * _e187));
            let _e190 = d;
            let _e191 = l;
            let _e193 = big;
            let _e197 = h[1u];
            let _e200 = l;
            let _e201 = start;
            let _e203 = start;
            param_2 = _e203;
            param_3 = (_e201 + 0.3f);
            let _e205 = uniforms.progress;
            param_4 = _e205;
            let _e206 = ease((&param_2), (&param_3), (&param_4));
            d = min(_e190, vec2<f32>((((_e191 - 0.1f) - (0.13f * _e193)) - (0.04f * _e197)), (_e200 - (0.75f * _e206))));
            continue;
        } else {
            break;
        }
        continuing {
            let _e211 = i;
            i = (_e211 + 1i);
        }
    }
    param_5 = 0.58f;
    param_6 = 0.76f;
    let _e214 = uniforms.progress;
    param_7 = _e214;
    let _e215 = ease((&param_5), (&param_6), (&param_7));
    let _e219 = d[1u];
    d[1u] = (_e219 + (0.004f - (1.6f * _e215)));
    let _e223 = d[0u];
    let _e225 = d[1u];
    return vec2<f32>(_e223, (1f - smoothstep(-0.0015f, 0.0015f, _e225)));
}

fn fold(p_2: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e89 = (*p_2);
    let _e90 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e89 - (floor((_e89 / _e90)) * _e90)))));
}

fn spot(i_1: ptr<function, i32>) -> vec2<f32> {
    let _e89 = (*i_1);
    return fract(((vec2<f32>(0.754878f, 0.56984f) * f32(_e89)) + vec2(0.4f)));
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
    var param_8: vec2<f32>;
    var b_1: vec4<f32>;
    var param_9: vec2<f32>;
    var late: bool;
    var bend: f32;
    var local: f32;
    var asp: vec2<f32>;
    var own: vec3<f32>;
    var sum_1: vec2<f32>;
    var ma: vec2<f32>;
    var param_10: vec3<f32>;
    var param_11: vec3<f32>;
    var param_12: vec3<f32>;
    var mb: vec2<f32>;
    var broad: vec4<f32>;
    var i_2: i32;
    var ca: vec4<f32>;
    var local_1: vec4<f32>;
    var param_13: i32;
    var param_14: vec2<f32>;
    var cb: vec4<f32>;
    var local_2: vec4<f32>;
    var param_15: i32;
    var param_16: vec2<f32>;
    var l_1: vec2<f32>;
    var param_17: vec3<f32>;
    var param_18: vec3<f32>;
    var q_1: vec2<f32>;
    var param_19: i32;
    var here: vec4<f32>;
    var acc: vec2<f32>;
    var param_20: vec3<f32>;
    var soft: f32;
    var local_3: f32;
    var i_3: i32;
    var g: f32;
    var q_2: vec2<f32>;
    var param_21: vec2<f32>;
    var c_3: vec4<f32>;
    var local_4: vec4<f32>;
    var param_22: vec2<f32>;
    var param_23: vec2<f32>;
    var param_24: vec3<f32>;
    var melted: vec2<f32>;
    var local_5: vec2<f32>;
    var y: f32;
    var local_6: f32;
    var local_7: f32;
    var p_3: vec2<f32>;
    var aa: f32;
    var inks: vec2<f32>;
    var head: vec2<f32>;
    var top: f32;
    var j: i32;
    var n_1: f32;
    var d_1: vec2<f32>;
    var param_25: f32;
    var param_26: vec2<f32>;
    var cut: f32;
    var m: f32;
    var local_8: f32;
    var local_9: f32;
    var z_1: vec2<f32>;
    var share: vec2<f32>;
    var showA: f32;
    var showB: f32;
    var a0_: vec4<f32>;
    var a1_: vec4<f32>;
    var b0_: vec4<f32>;
    var b1_: vec4<f32>;
    var i_4: i32;
    var c_4: vec4<f32>;
    var param_27: i32;
    var param_28: vec2<f32>;
    var d_2: vec2<f32>;
    var param_29: vec3<f32>;
    var w: vec2<f32>;
    var c_5: vec4<f32>;
    var param_30: i32;
    var param_31: vec2<f32>;
    var d_3: vec2<f32>;
    var param_32: vec3<f32>;
    var w_1: vec2<f32>;
    var c0_: vec3<f32>;
    var param_33: vec4<f32>;
    var param_34: vec2<f32>;
    var param_35: f32;
    var param_36: vec4<f32>;
    var param_37: vec2<f32>;
    var param_38: f32;
    var c1_: vec3<f32>;
    var param_39: vec4<f32>;
    var param_40: vec2<f32>;
    var param_41: f32;
    var param_42: vec4<f32>;
    var param_43: vec2<f32>;
    var param_44: f32;
    var col: vec3<f32>;
    var flatness: f32;
    var phi_645_: bool;

    let _e189 = (*uv_2);
    param_8 = _e189;
    let _e190 = getFromColor((&param_8));
    a_1 = _e190;
    let _e191 = (*uv_2);
    param_9 = _e191;
    let _e192 = getToColor((&param_9));
    b_1 = _e192;
    let _e194 = uniforms.progress;
    late = (_e194 > 0.5f);
    let _e196 = late;
    if _e196 {
        let _e198 = uniforms.progress;
        local = (0.97f - _e198);
    } else {
        let _e201 = uniforms.progress;
        local = (_e201 - 0.03f);
    }
    let _e203 = local;
    bend = smoothstep(0f, 1f, (_e203 / 0.31f));
    let _e206 = bend;
    let _e207 = bend;
    bend = (_e207 * _e206);
    let _e210 = uniforms.ratio;
    asp = vec2<f32>(_e210, 1f);
    let _e212 = a_1;
    let _e215 = a_1[3u];
    let _e217 = b_1;
    let _e220 = b_1[3u];
    let _e224 = a_1[3u];
    let _e226 = b_1[3u];
    own = (((_e212.xyz * _e215) + (_e217.xyz * _e220)) / vec3(max((_e224 + _e226), 0.0001f)));
    sum_1 = vec2<f32>(0.0001f, 0.0001f);
    let _e231 = own;
    param_10 = _e231;
    let _e232 = gl_luma((&param_10));
    let _e233 = own;
    param_11 = _e233;
    let _e234 = gl_luma((&param_11));
    let _e235 = own;
    param_12 = _e235;
    let _e236 = gl_luma((&param_12));
    ma = (vec2<f32>(_e232, (_e234 * _e236)) * 0.0001f);
    let _e240 = ma;
    mb = _e240;
    broad = vec4<f32>(0.000001f, 0.000001f, 0.000001f, 0.000001f);
    i_2 = 0i;
    loop {
        let _e241 = i_2;
        if (_e241 < 9i) {
            let _e244 = uniforms.progress;
            if (_e244 < 0.76f) {
                let _e246 = i_2;
                param_13 = _e246;
                let _e247 = spot((&param_13));
                param_14 = _e247;
                let _e248 = getFromColor((&param_14));
                local_1 = _e248;
            } else {
                local_1 = vec4<f32>(0f, 0f, 0f, 0f);
            }
            let _e249 = local_1;
            ca = _e249;
            let _e251 = uniforms.progress;
            if (_e251 > 0.24f) {
                let _e253 = i_2;
                param_15 = _e253;
                let _e254 = spot((&param_15));
                param_16 = _e254;
                let _e255 = getToColor((&param_16));
                local_2 = _e255;
            } else {
                local_2 = vec4<f32>(0f, 0f, 0f, 0f);
            }
            let _e256 = local_2;
            cb = _e256;
            let _e257 = ca;
            param_17 = _e257.xyz;
            let _e259 = gl_luma((&param_17));
            let _e260 = cb;
            param_18 = _e260.xyz;
            let _e262 = gl_luma((&param_18));
            l_1 = vec2<f32>(_e259, _e262);
            let _e265 = ca[3u];
            let _e267 = cb[3u];
            let _e269 = sum_1;
            sum_1 = (_e269 + vec2<f32>(_e265, _e267));
            let _e272 = l_1[0u];
            let _e274 = l_1[0u];
            let _e276 = l_1[0u];
            let _e280 = ca[3u];
            let _e282 = ma;
            ma = (_e282 + (vec2<f32>(_e272, (_e274 * _e276)) * _e280));
            let _e285 = l_1[1u];
            let _e287 = l_1[1u];
            let _e289 = l_1[1u];
            let _e293 = cb[3u];
            let _e295 = mb;
            mb = (_e295 + (vec2<f32>(_e285, (_e287 * _e289)) * _e293));
            let _e297 = (*uv_2);
            let _e298 = i_2;
            param_19 = _e298;
            let _e299 = spot((&param_19));
            let _e301 = asp;
            q_1 = ((_e297 - _e299) * _e301);
            let _e304 = l_1[0u];
            let _e307 = ca[3u];
            let _e308 = (vec2<f32>(_e304, 1f) * _e307);
            let _e310 = l_1[1u];
            let _e313 = cb[3u];
            let _e314 = (vec2<f32>(_e310, 1f) * _e313);
            let _e320 = q_1;
            let _e321 = q_1;
            let _e326 = broad;
            broad = (_e326 + (vec4<f32>(_e308.x, _e308.y, _e314.x, _e314.y) * exp((-26f * dot(_e320, _e321)))));
            continue;
        } else {
            break;
        }
        continuing {
            let _e328 = i_2;
            i_2 = (_e328 + 1i);
        }
    }
    let _e331 = sum_1[0u];
    let _e332 = ma;
    ma = (_e332 / vec2(_e331));
    let _e336 = sum_1[1u];
    let _e337 = mb;
    mb = (_e337 / vec2(_e336));
    let _e341 = ma[1u];
    let _e343 = ma[0u];
    let _e345 = ma[0u];
    ma[1u] = (sqrt(max((_e341 - (_e343 * _e345)), 0f)) + 0.03f);
    let _e353 = mb[1u];
    let _e355 = mb[0u];
    let _e357 = mb[0u];
    mb[1u] = (sqrt(max((_e353 - (_e355 * _e357)), 0f)) + 0.03f);
    let _e364 = late;
    let _e365 = b_1;
    let _e366 = a_1;
    here = select(_e366, _e365, vec4(_e364));
    let _e369 = here;
    param_20 = _e369.xyz;
    let _e371 = gl_luma((&param_20));
    let _e374 = here[3u];
    acc = (vec2<f32>(_e371, 1f) * _e374);
    let _e377 = uniforms.progress;
    let _e378 = (_e377 < 0.24f);
    phi_645_ = _e378;
    if !(_e378) {
        let _e381 = uniforms.progress;
        phi_645_ = (_e381 > 0.76f);
    }
    let _e384 = phi_645_;
    if _e384 {
        let _e385 = late;
        if _e385 {
            let _e387 = uniforms.progress;
            local_3 = (1f - _e387);
        } else {
            let _e390 = uniforms.progress;
            local_3 = _e390;
        }
        let _e391 = local_3;
        soft = (0.045f * smoothstep(0f, 0.2f, _e391));
        i_3 = 0i;
        loop {
            let _e394 = i_3;
            if (_e394 < 10i) {
                let _e396 = i_3;
                g = (2.39996f * f32(_e396));
                let _e399 = (*uv_2);
                let _e400 = soft;
                let _e401 = i_3;
                let _e407 = g;
                let _e409 = g;
                let _e413 = asp;
                param_21 = (_e399 + ((vec2<f32>(cos(_e407), sin(_e409)) * (_e400 * sqrt(((f32(_e401) + 0.5f) / 10f)))) / _e413));
                let _e416 = fold((&param_21));
                q_2 = _e416;
                let _e417 = late;
                if _e417 {
                    let _e418 = q_2;
                    param_22 = _e418;
                    let _e419 = getToColor((&param_22));
                    local_4 = _e419;
                } else {
                    let _e420 = q_2;
                    param_23 = _e420;
                    let _e421 = getFromColor((&param_23));
                    local_4 = _e421;
                }
                let _e422 = local_4;
                c_3 = _e422;
                let _e423 = c_3;
                param_24 = _e423.xyz;
                let _e425 = gl_luma((&param_24));
                let _e428 = c_3[3u];
                let _e430 = acc;
                acc = (_e430 + (vec2<f32>(_e425, 1f) * _e428));
                continue;
            } else {
                break;
            }
            continuing {
                let _e432 = i_3;
                i_3 = (_e432 + 1i);
            }
        }
    }
    let _e434 = late;
    if _e434 {
        let _e435 = broad;
        local_5 = _e435.zw;
    } else {
        let _e437 = broad;
        local_5 = _e437.xy;
    }
    let _e439 = local_5;
    melted = _e439;
    let _e441 = acc[0u];
    let _e443 = acc[1u];
    let _e447 = melted[0u];
    let _e449 = melted[1u];
    let _e451 = bend;
    y = mix((_e441 / max(_e443, 0.0001f)), (_e447 / _e449), smoothstep(0f, 0.54f, _e451));
    let _e454 = y;
    let _e455 = late;
    if _e455 {
        let _e457 = mb[0u];
        local_6 = _e457;
    } else {
        let _e459 = ma[0u];
        local_6 = _e459;
    }
    let _e460 = local_6;
    let _e462 = late;
    if _e462 {
        let _e464 = mb[1u];
        local_7 = _e464;
    } else {
        let _e466 = ma[1u];
        local_7 = _e466;
    }
    let _e467 = local_7;
    y = ((_e454 - _e460) / _e467);
    let _e469 = (*uv_2);
    let _e472 = asp;
    let _e475 = uniforms.ratio;
    p_3 = (((_e469 - vec2(0.5f)) * _e472) / vec2(clamp((_e475 / 1.4f), 0.6f, 1f)));
    let _e480 = bend;
    aa = mix(0.03f, 0.0016f, smoothstep(0f, 0.5f, _e480));
    inks = vec2<f32>(4f, 4f);
    let _e484 = uniforms.progress;
    head = vec2(smoothstep(0.38f, 0.62f, _e484));
    top = 1f;
    j = 0i;
    loop {
        let _e487 = j;
        if (_e487 < 4i) {
            let _e489 = j;
            n_1 = f32(_e489);
            let _e491 = n_1;
            param_25 = _e491;
            let _e492 = p_3;
            param_26 = _e492;
            let _e493 = bank((&param_25), (&param_26));
            d_1 = _e493;
            let _e494 = n_1;
            cut = ((1.5f - _e494) * 0.62f);
            let _e497 = aa;
            let _e499 = aa;
            let _e500 = cut;
            let _e501 = y;
            let _e505 = d_1[0u];
            let _e507 = bend;
            m = smoothstep(-(_e497), _e499, mix((0.22f * (_e500 - _e501)), -(_e505), _e507));
            let _e510 = m;
            if (_e510 > 0f) {
                let _e512 = top;
                if (_e512 > 0.5f) {
                    let _e515 = inks[1u];
                    local_8 = _e515;
                } else {
                    let _e517 = inks[0u];
                    local_8 = _e517;
                }
                let _e518 = local_8;
                let _e519 = n_1;
                inks = vec2<f32>(_e518, (3f - _e519));
                let _e522 = top;
                if (_e522 > 0.5f) {
                    let _e525 = head[1u];
                    local_9 = _e525;
                } else {
                    let _e527 = head[0u];
                    local_9 = _e527;
                }
                let _e528 = local_9;
                let _e530 = d_1[1u];
                head = vec2<f32>(_e528, _e530);
                let _e532 = m;
                top = _e532;
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e533 = j;
            j = (_e533 + 1i);
        }
    }
    let _e535 = inks;
    z_1 = ((_e535 - vec2(2f)) * 0.62f);
    let _e539 = top;
    let _e541 = top;
    share = vec2<f32>((1f - _e539), _e541);
    let _e543 = share;
    let _e544 = head;
    showA = dot(_e543, (vec2(1f) - _e544));
    let _e548 = share;
    let _e549 = head;
    showB = dot(_e548, _e549);
    let _e551 = own;
    a0_ = (vec4<f32>(_e551.x, _e551.y, _e551.z, 1f) * 0.000001f);
    let _e557 = a0_;
    a1_ = _e557;
    let _e558 = a0_;
    b0_ = _e558;
    let _e559 = a0_;
    b1_ = _e559;
    i_4 = 0i;
    loop {
        let _e560 = i_4;
        if (_e560 < 9i) {
            let _e562 = showA;
            if (_e562 > 0f) {
                let _e564 = i_4;
                param_27 = _e564;
                let _e565 = spot((&param_27));
                param_28 = _e565;
                let _e566 = getFromColor((&param_28));
                c_4 = _e566;
                let _e567 = c_4;
                param_29 = _e567.xyz;
                let _e569 = gl_luma((&param_29));
                let _e571 = ma[0u];
                let _e574 = ma[1u];
                let _e576 = z_1;
                d_2 = (vec2(((_e569 - _e571) / _e574)) - _e576);
                let _e580 = c_4[3u];
                let _e581 = d_2;
                let _e583 = d_2;
                w = ((exp(((_e581 * -6f) * _e583)) + vec2(0.001f)) * _e580);
                let _e589 = c_4;
                let _e590 = _e589.xyz;
                let _e596 = w[0u];
                let _e598 = a0_;
                a0_ = (_e598 + (vec4<f32>(_e590.x, _e590.y, _e590.z, 1f) * _e596));
                let _e600 = c_4;
                let _e601 = _e600.xyz;
                let _e607 = w[1u];
                let _e609 = a1_;
                a1_ = (_e609 + (vec4<f32>(_e601.x, _e601.y, _e601.z, 1f) * _e607));
            }
            let _e611 = showB;
            if (_e611 > 0f) {
                let _e613 = i_4;
                param_30 = _e613;
                let _e614 = spot((&param_30));
                param_31 = _e614;
                let _e615 = getToColor((&param_31));
                c_5 = _e615;
                let _e616 = c_5;
                param_32 = _e616.xyz;
                let _e618 = gl_luma((&param_32));
                let _e620 = mb[0u];
                let _e623 = mb[1u];
                let _e625 = z_1;
                d_3 = (vec2(((_e618 - _e620) / _e623)) - _e625);
                let _e629 = c_5[3u];
                let _e630 = d_3;
                let _e632 = d_3;
                w_1 = ((exp(((_e630 * -6f) * _e632)) + vec2(0.001f)) * _e629);
                let _e638 = c_5;
                let _e639 = _e638.xyz;
                let _e645 = w_1[0u];
                let _e647 = b0_;
                b0_ = (_e647 + (vec4<f32>(_e639.x, _e639.y, _e639.z, 1f) * _e645));
                let _e649 = c_5;
                let _e650 = _e649.xyz;
                let _e656 = w_1[1u];
                let _e658 = b1_;
                b1_ = (_e658 + (vec4<f32>(_e650.x, _e650.y, _e650.z, 1f) * _e656));
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e660 = i_4;
            i_4 = (_e660 + 1i);
        }
    }
    let _e662 = a0_;
    param_33 = _e662;
    let _e663 = ma;
    param_34 = _e663;
    let _e665 = z_1[0u];
    param_35 = _e665;
    let _e666 = paint((&param_33), (&param_34), (&param_35));
    let _e667 = b0_;
    param_36 = _e667;
    let _e668 = mb;
    param_37 = _e668;
    let _e670 = z_1[0u];
    param_38 = _e670;
    let _e671 = paint((&param_36), (&param_37), (&param_38));
    let _e673 = head[0u];
    c0_ = mix(_e666, _e671, vec3(_e673));
    let _e676 = a1_;
    param_39 = _e676;
    let _e677 = ma;
    param_40 = _e677;
    let _e679 = z_1[1u];
    param_41 = _e679;
    let _e680 = paint((&param_39), (&param_40), (&param_41));
    let _e681 = b1_;
    param_42 = _e681;
    let _e682 = mb;
    param_43 = _e682;
    let _e684 = z_1[1u];
    param_44 = _e684;
    let _e685 = paint((&param_42), (&param_43), (&param_44));
    let _e687 = head[1u];
    c1_ = mix(_e680, _e685, vec3(_e687));
    let _e690 = c0_;
    let _e691 = c1_;
    let _e692 = top;
    col = mix(_e690, _e691, vec3(_e692));
    let _e696 = uniforms.progress;
    let _e699 = uniforms.progress;
    flatness = (smoothstep(0.02f, 0.2f, _e696) * (1f - smoothstep(0.8f, 0.98f, _e699)));
    let _e703 = here;
    let _e705 = col;
    let _e706 = flatness;
    let _e708 = mix(_e703.xyz, _e705, vec3(_e706));
    let _e710 = a_1[3u];
    let _e712 = b_1[3u];
    let _e714 = uniforms.progress;
    return vec4<f32>(_e708.x, _e708.y, _e708.z, mix(_e710, _e712, smoothstep(0.35f, 0.65f, _e714)));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.drift = params.drift;
    uniforms.vivid = params.vivid;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
