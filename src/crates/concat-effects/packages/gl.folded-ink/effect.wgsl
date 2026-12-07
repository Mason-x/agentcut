// Adapted from gl-transitions@3.7.0 (FoldedInk)
struct Params {
    margin: f32,
    vivid: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    margin: f32,
    vivid: f32,
}

var<private> uniforms: GlUniforms;


fn gl_luma(c: ptr<function, vec3<f32>>) -> f32 {
    let _e72 = (*c);
    return dot(_e72, vec3<f32>(0.299f, 0.587f, 0.114f));
}

fn paint(sum: ptr<function, vec4<f32>>, stats: ptr<function, vec2<f32>>, z: ptr<function, f32>) -> vec3<f32> {
    var c_1: vec3<f32>;
    var param: vec3<f32>;

    let _e76 = (*sum);
    let _e79 = (*sum)[3u];
    c_1 = (_e76.xyz / vec3(_e79));
    let _e83 = (*stats)[0u];
    let _e84 = (*z);
    let _e87 = (*stats)[1u];
    let _e90 = c_1;
    let _e91 = c_1;
    param = _e91;
    let _e92 = gl_luma((&param));
    let _e96 = uniforms.vivid;
    return clamp((vec3((_e83 + ((1.2f * _e84) * _e87))) + ((_e90 - vec3(_e92)) * _e96)), vec3(0f), vec3(1f));
}

fn fold(p: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e72 = (*p);
    let _e73 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e72 - (floor((_e72 / _e73)) * _e73)))));
}

fn toned(c_2: ptr<function, vec4<f32>>) -> vec2<f32> {
    var param_1: vec3<f32>;

    let _e73 = (*c_2);
    param_1 = _e73.xyz;
    let _e75 = gl_luma((&param_1));
    let _e78 = (*c_2)[3u];
    return (vec2<f32>(_e75, 1f) * _e78);
}

fn spot(i: ptr<function, i32>) -> vec2<f32> {
    let _e72 = (*i);
    return fract(((vec2<f32>(0.754878f, 0.56984f) * f32(_e72)) + vec2(0.4f)));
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
    var param_2: vec2<f32>;
    var b: vec4<f32>;
    var param_3: vec2<f32>;
    var turn: f32;
    var soft: f32;
    var asp: vec2<f32>;
    var own: vec3<f32>;
    var sum_1: vec2<f32>;
    var ma: vec2<f32>;
    var param_4: vec3<f32>;
    var param_5: vec3<f32>;
    var param_6: vec3<f32>;
    var mb: vec2<f32>;
    var broadA: vec4<f32>;
    var broadB: vec4<f32>;
    var i_1: i32;
    var ca: vec4<f32>;
    var local: vec4<f32>;
    var param_7: i32;
    var param_8: vec2<f32>;
    var cb: vec4<f32>;
    var local_1: vec4<f32>;
    var param_9: i32;
    var param_10: vec2<f32>;
    var l: vec2<f32>;
    var param_11: vec3<f32>;
    var param_12: vec3<f32>;
    var q: vec2<f32>;
    var param_13: i32;
    var m: vec2<f32>;
    var param_14: i32;
    var w: vec2<f32>;
    var la: vec2<f32>;
    var param_15: vec4<f32>;
    var lb: vec2<f32>;
    var param_16: vec4<f32>;
    var fineA: vec4<f32>;
    var fineB: vec4<f32>;
    var i_2: i32;
    var n: f32;
    var q_1: vec2<f32>;
    var param_17: vec2<f32>;
    var m_1: vec2<f32>;
    var param_18: vec2<f32>;
    var param_19: vec4<f32>;
    var param_20: vec2<f32>;
    var param_21: vec4<f32>;
    var param_22: vec2<f32>;
    var param_23: vec4<f32>;
    var param_24: vec2<f32>;
    var param_25: vec4<f32>;
    var late: bool;
    var more: vec4<f32>;
    var i_3: i32;
    var n_1: f32;
    var q_2: vec2<f32>;
    var param_26: vec2<f32>;
    var m_2: vec2<f32>;
    var local_2: vec4<f32>;
    var param_27: vec2<f32>;
    var param_28: vec4<f32>;
    var param_29: vec2<f32>;
    var param_30: vec4<f32>;
    var param_31: vec2<f32>;
    var param_32: vec4<f32>;
    var param_33: vec2<f32>;
    var param_34: vec4<f32>;
    var local_3: f32;
    var melt: f32;
    var ya: vec2<f32>;
    var yb: vec2<f32>;
    var light: f32;
    var ys: vec2<f32>;
    var x: f32;
    var rim: f32;
    var inks: vec2<f32>;
    var top: f32;
    var j: i32;
    var k: f32;
    var lag: f32;
    var sym: f32;
    var f: f32;
    var wet: f32;
    var h: f32;
    var m_3: f32;
    var local_4: f32;
    var local_5: f32;
    var z_1: vec2<f32>;
    var a0_: vec4<f32>;
    var a1_: vec4<f32>;
    var b0_: vec4<f32>;
    var b1_: vec4<f32>;
    var i_4: i32;
    var c_3: vec4<f32>;
    var param_35: i32;
    var param_36: vec2<f32>;
    var d: vec2<f32>;
    var param_37: vec3<f32>;
    var w_1: vec2<f32>;
    var c_4: vec4<f32>;
    var param_38: i32;
    var param_39: vec2<f32>;
    var d_1: vec2<f32>;
    var param_40: vec3<f32>;
    var w_2: vec2<f32>;
    var c0_: vec3<f32>;
    var param_41: vec4<f32>;
    var param_42: vec2<f32>;
    var param_43: f32;
    var param_44: vec4<f32>;
    var param_45: vec2<f32>;
    var param_46: f32;
    var c1_: vec3<f32>;
    var param_47: vec4<f32>;
    var param_48: vec2<f32>;
    var param_49: f32;
    var param_50: vec4<f32>;
    var param_51: vec2<f32>;
    var param_52: f32;
    var col: vec3<f32>;
    var soak: f32;
    var dry: f32;
    var local_6: vec3<f32>;
    var phi_523_: bool;

    let _e196 = (*uv_2);
    param_2 = _e196;
    let _e197 = getFromColor((&param_2));
    a = _e197;
    let _e198 = (*uv_2);
    param_3 = _e198;
    let _e199 = getToColor((&param_3));
    b = _e199;
    let _e201 = uniforms.progress;
    turn = smoothstep(0.36f, 0.64f, _e201);
    let _e204 = uniforms.progress;
    let _e208 = uniforms.progress;
    soft = ((0.035f * smoothstep(0f, 0.2f, _e204)) * (1f - smoothstep(0.8f, 1f, _e208)));
    let _e213 = uniforms.ratio;
    asp = vec2<f32>(_e213, 1f);
    let _e215 = a;
    let _e218 = a[3u];
    let _e220 = b;
    let _e223 = b[3u];
    let _e227 = a[3u];
    let _e229 = b[3u];
    own = (((_e215.xyz * _e218) + (_e220.xyz * _e223)) / vec3(max((_e227 + _e229), 0.0001f)));
    sum_1 = vec2<f32>(0.0001f, 0.0001f);
    let _e234 = own;
    param_4 = _e234;
    let _e235 = gl_luma((&param_4));
    let _e236 = own;
    param_5 = _e236;
    let _e237 = gl_luma((&param_5));
    let _e238 = own;
    param_6 = _e238;
    let _e239 = gl_luma((&param_6));
    ma = (vec2<f32>(_e235, (_e237 * _e239)) * 0.0001f);
    let _e243 = ma;
    mb = _e243;
    broadA = vec4<f32>(0.000001f, 0.000001f, 0.000001f, 0.000001f);
    let _e244 = broadA;
    broadB = _e244;
    i_1 = 0i;
    loop {
        let _e245 = i_1;
        if (_e245 < 9i) {
            let _e248 = uniforms.progress;
            if (_e248 < 0.64f) {
                let _e250 = i_1;
                param_7 = _e250;
                let _e251 = spot((&param_7));
                param_8 = _e251;
                let _e252 = getFromColor((&param_8));
                local = _e252;
            } else {
                local = vec4<f32>(0f, 0f, 0f, 0f);
            }
            let _e253 = local;
            ca = _e253;
            let _e255 = uniforms.progress;
            if (_e255 > 0.36f) {
                let _e257 = i_1;
                param_9 = _e257;
                let _e258 = spot((&param_9));
                param_10 = _e258;
                let _e259 = getToColor((&param_10));
                local_1 = _e259;
            } else {
                local_1 = vec4<f32>(0f, 0f, 0f, 0f);
            }
            let _e260 = local_1;
            cb = _e260;
            let _e261 = ca;
            param_11 = _e261.xyz;
            let _e263 = gl_luma((&param_11));
            let _e264 = cb;
            param_12 = _e264.xyz;
            let _e266 = gl_luma((&param_12));
            l = vec2<f32>(_e263, _e266);
            let _e269 = ca[3u];
            let _e271 = cb[3u];
            let _e273 = sum_1;
            sum_1 = (_e273 + vec2<f32>(_e269, _e271));
            let _e276 = l[0u];
            let _e278 = l[0u];
            let _e280 = l[0u];
            let _e284 = ca[3u];
            let _e286 = ma;
            ma = (_e286 + (vec2<f32>(_e276, (_e278 * _e280)) * _e284));
            let _e289 = l[1u];
            let _e291 = l[1u];
            let _e293 = l[1u];
            let _e297 = cb[3u];
            let _e299 = mb;
            mb = (_e299 + (vec2<f32>(_e289, (_e291 * _e293)) * _e297));
            let _e301 = (*uv_2);
            let _e302 = i_1;
            param_13 = _e302;
            let _e303 = spot((&param_13));
            let _e305 = asp;
            q = ((_e301 - _e303) * _e305);
            let _e308 = (*uv_2)[0u];
            let _e311 = (*uv_2)[1u];
            let _e313 = i_1;
            param_14 = _e313;
            let _e314 = spot((&param_14));
            let _e316 = asp;
            m = ((vec2<f32>((1f - _e308), _e311) - _e314) * _e316);
            let _e318 = q;
            let _e319 = q;
            let _e321 = m;
            let _e322 = m;
            w = exp((vec2<f32>(dot(_e318, _e319), dot(_e321, _e322)) * -26f));
            let _e327 = ca;
            param_15 = _e327;
            let _e328 = toned((&param_15));
            la = _e328;
            let _e329 = cb;
            param_16 = _e329;
            let _e330 = toned((&param_16));
            lb = _e330;
            let _e331 = la;
            let _e333 = w[0u];
            let _e334 = (_e331 * _e333);
            let _e335 = la;
            let _e337 = w[1u];
            let _e338 = (_e335 * _e337);
            let _e344 = broadA;
            broadA = (_e344 + vec4<f32>(_e334.x, _e334.y, _e338.x, _e338.y));
            let _e346 = lb;
            let _e348 = w[0u];
            let _e349 = (_e346 * _e348);
            let _e350 = lb;
            let _e352 = w[1u];
            let _e353 = (_e350 * _e352);
            let _e359 = broadB;
            broadB = (_e359 + vec4<f32>(_e349.x, _e349.y, _e353.x, _e353.y));
            continue;
        } else {
            break;
        }
        continuing {
            let _e361 = i_1;
            i_1 = (_e361 + 1i);
        }
    }
    let _e364 = sum_1[0u];
    let _e365 = ma;
    ma = (_e365 / vec2(_e364));
    let _e369 = sum_1[1u];
    let _e370 = mb;
    mb = (_e370 / vec2(_e369));
    let _e374 = ma[1u];
    let _e376 = ma[0u];
    let _e378 = ma[0u];
    ma[1u] = (sqrt(max((_e374 - (_e376 * _e378)), 0f)) + 0.03f);
    let _e386 = mb[1u];
    let _e388 = mb[0u];
    let _e390 = mb[0u];
    mb[1u] = (sqrt(max((_e386 - (_e388 * _e390)), 0f)) + 0.03f);
    fineA = vec4<f32>(0.000001f, 0.000001f, 0.000001f, 0.000001f);
    let _e397 = fineA;
    fineB = _e397;
    i_2 = 0i;
    loop {
        let _e398 = i_2;
        if (_e398 < 3i) {
            let _e400 = i_2;
            n = ((f32(_e400) * 2.0944f) + 0.5f);
            let _e404 = (*uv_2);
            let _e405 = soft;
            let _e406 = n;
            let _e408 = n;
            let _e412 = asp;
            param_17 = (_e404 + ((vec2<f32>(cos(_e406), sin(_e408)) * _e405) / _e412));
            let _e415 = fold((&param_17));
            q_1 = _e415;
            let _e417 = q_1[0u];
            let _e420 = q_1[1u];
            m_1 = vec2<f32>((1f - _e417), _e420);
            let _e423 = uniforms.progress;
            if (_e423 < 0.64f) {
                let _e425 = q_1;
                param_18 = _e425;
                let _e426 = getFromColor((&param_18));
                param_19 = _e426;
                let _e427 = toned((&param_19));
                let _e428 = m_1;
                param_20 = _e428;
                let _e429 = getFromColor((&param_20));
                param_21 = _e429;
                let _e430 = toned((&param_21));
                let _e436 = fineA;
                fineA = (_e436 + vec4<f32>(_e427.x, _e427.y, _e430.x, _e430.y));
            }
            let _e439 = uniforms.progress;
            if (_e439 > 0.36f) {
                let _e441 = q_1;
                param_22 = _e441;
                let _e442 = getToColor((&param_22));
                param_23 = _e442;
                let _e443 = toned((&param_23));
                let _e444 = m_1;
                param_24 = _e444;
                let _e445 = getToColor((&param_24));
                param_25 = _e445;
                let _e446 = toned((&param_25));
                let _e452 = fineB;
                fineB = (_e452 + vec4<f32>(_e443.x, _e443.y, _e446.x, _e446.y));
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e454 = i_2;
            i_2 = (_e454 + 1i);
        }
    }
    let _e457 = uniforms.progress;
    let _e458 = (_e457 < 0.36f);
    phi_523_ = _e458;
    if !(_e458) {
        let _e461 = uniforms.progress;
        phi_523_ = (_e461 > 0.64f);
    }
    let _e464 = phi_523_;
    if _e464 {
        let _e466 = uniforms.progress;
        late = (_e466 > 0.5f);
        more = vec4<f32>(0f, 0f, 0f, 0f);
        i_3 = 0i;
        loop {
            let _e468 = i_3;
            if (_e468 < 6i) {
                let _e470 = i_3;
                n_1 = ((2.39996f * f32(_e470)) + 1.5f);
                let _e474 = (*uv_2);
                let _e475 = soft;
                let _e476 = i_3;
                let _e481 = n_1;
                let _e483 = n_1;
                let _e487 = asp;
                param_26 = (_e474 + ((vec2<f32>(cos(_e481), sin(_e483)) * (_e475 * (0.35f + (0.1f * f32(_e476))))) / _e487));
                let _e490 = fold((&param_26));
                q_2 = _e490;
                let _e492 = q_2[0u];
                let _e495 = q_2[1u];
                m_2 = vec2<f32>((1f - _e492), _e495);
                let _e497 = late;
                if _e497 {
                    let _e498 = q_2;
                    param_27 = _e498;
                    let _e499 = getToColor((&param_27));
                    param_28 = _e499;
                    let _e500 = toned((&param_28));
                    let _e501 = m_2;
                    param_29 = _e501;
                    let _e502 = getToColor((&param_29));
                    param_30 = _e502;
                    let _e503 = toned((&param_30));
                    local_2 = vec4<f32>(_e500.x, _e500.y, _e503.x, _e503.y);
                } else {
                    let _e509 = q_2;
                    param_31 = _e509;
                    let _e510 = getFromColor((&param_31));
                    param_32 = _e510;
                    let _e511 = toned((&param_32));
                    let _e512 = m_2;
                    param_33 = _e512;
                    let _e513 = getFromColor((&param_33));
                    param_34 = _e513;
                    let _e514 = toned((&param_34));
                    local_2 = vec4<f32>(_e511.x, _e511.y, _e514.x, _e514.y);
                }
                let _e520 = local_2;
                let _e521 = more;
                more = (_e521 + _e520);
                continue;
            } else {
                break;
            }
            continuing {
                let _e523 = i_3;
                i_3 = (_e523 + 1i);
            }
        }
        let _e525 = late;
        if _e525 {
            let _e527 = uniforms.progress;
            local_3 = (_e527 - 0.64f);
        } else {
            let _e530 = uniforms.progress;
            local_3 = (0.36f - _e530);
        }
        let _e532 = local_3;
        let _e534 = more;
        more = (_e534 * smoothstep(0f, 0.18f, _e532));
        let _e536 = late;
        let _e537 = more;
        let _e540 = fineA;
        fineA = (_e540 + select(_e537, vec4<f32>(0f, 0f, 0f, 0f), vec4(_e536)));
        let _e542 = late;
        let _e543 = more;
        let _e546 = fineB;
        fineB = (_e546 + select(vec4<f32>(0f, 0f, 0f, 0f), _e543, vec4(_e542)));
    }
    let _e549 = uniforms.progress;
    let _e553 = uniforms.progress;
    melt = ((0.45f * smoothstep(0.1f, 0.36f, _e549)) * (1f - smoothstep(0.64f, 0.9f, _e553)));
    let _e557 = fineA;
    let _e559 = fineA;
    let _e562 = broadA;
    let _e564 = broadA;
    let _e567 = melt;
    ya = mix((_e557.xz / _e559.yw), (_e562.xz / _e564.yw), vec2(_e567));
    let _e570 = fineB;
    let _e572 = fineB;
    let _e575 = broadB;
    let _e577 = broadB;
    let _e580 = melt;
    yb = mix((_e570.xz / _e572.yw), (_e575.xz / _e577.yw), vec2(_e580));
    let _e584 = ya[0u];
    let _e586 = yb[0u];
    let _e587 = turn;
    light = clamp(mix(_e584, _e586, _e587), 0f, 1f);
    let _e590 = ya;
    let _e592 = ma[0u];
    let _e596 = ma[1u];
    let _e599 = yb;
    let _e601 = mb[0u];
    let _e605 = mb[1u];
    let _e608 = turn;
    ys = mix(((_e590 - vec2(_e592)) / vec2(_e596)), ((_e599 - vec2(_e601)) / vec2(_e605)), vec2(_e608));
    let _e612 = (*uv_2)[0u];
    let _e616 = uniforms.ratio;
    x = (abs((_e612 - 0.5f)) * _e616);
    let _e619 = uniforms.margin;
    let _e621 = (*uv_2);
    rim = ((2.6f * _e619) * smoothstep(0.35f, 1.05f, length((((_e621 * 2f) - vec2(1f)) * vec2<f32>(0.95f, 0.9f)))));
    inks = vec2<f32>(0f, 0f);
    top = 1f;
    j = 0i;
    loop {
        let _e629 = j;
        if (_e629 < 5i) {
            let _e631 = j;
            k = f32(_e631);
            let _e633 = k;
            lag = (0.05f * _e633);
            let _e635 = lag;
            let _e637 = lag;
            let _e640 = uniforms.progress;
            let _e642 = lag;
            let _e644 = lag;
            let _e647 = uniforms.progress;
            sym = (smoothstep((0.06f + _e635), (0.3f + _e637), _e640) * (1f - smoothstep((0.64f - _e642), (0.96f - _e644), _e647)));
            let _e652 = ys[0u];
            let _e654 = ys[0u];
            let _e656 = ys[1u];
            let _e658 = sym;
            f = mix(_e652, min(_e654, _e656), _e658);
            let _e661 = (*uv_2)[1u];
            let _e663 = x;
            let _e668 = k;
            wet = (0.12f * sin((((31f * _e661) + (3f * sin((19f * _e663)))) + _e668)));
            let _e672 = f;
            let _e673 = sym;
            let _e674 = wet;
            let _e675 = rim;
            let _e680 = k;
            h = ((_e672 + (_e673 * ((_e674 + _e675) + 0.25f))) - ((_e680 - 2.5f) * 0.62f));
            let _e684 = j;
            if (_e684 == 0i) {
                local_4 = 1f;
            } else {
                let _e686 = h;
                local_4 = smoothstep(-0.06f, 0.06f, _e686);
            }
            let _e688 = local_4;
            m_3 = _e688;
            let _e689 = m_3;
            if (_e689 > 0f) {
                let _e691 = top;
                if (_e691 > 0.5f) {
                    let _e694 = inks[1u];
                    local_5 = _e694;
                } else {
                    let _e696 = inks[0u];
                    local_5 = _e696;
                }
                let _e697 = local_5;
                let _e698 = k;
                inks = vec2<f32>(_e697, _e698);
                let _e700 = m_3;
                top = _e700;
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e701 = j;
            j = (_e701 + 1i);
        }
    }
    let _e703 = inks;
    z_1 = ((_e703 - vec2(2f)) * 0.62f);
    let _e707 = own;
    a0_ = (vec4<f32>(_e707.x, _e707.y, _e707.z, 1f) * 0.000001f);
    let _e713 = a0_;
    a1_ = _e713;
    let _e714 = a0_;
    b0_ = _e714;
    let _e715 = a0_;
    b1_ = _e715;
    i_4 = 0i;
    loop {
        let _e716 = i_4;
        if (_e716 < 9i) {
            let _e718 = turn;
            if (_e718 < 1f) {
                let _e720 = i_4;
                param_35 = _e720;
                let _e721 = spot((&param_35));
                param_36 = _e721;
                let _e722 = getFromColor((&param_36));
                c_3 = _e722;
                let _e723 = c_3;
                param_37 = _e723.xyz;
                let _e725 = gl_luma((&param_37));
                let _e727 = ma[0u];
                let _e730 = ma[1u];
                let _e732 = z_1;
                d = (vec2(((_e725 - _e727) / _e730)) - _e732);
                let _e736 = c_3[3u];
                let _e737 = d;
                let _e739 = d;
                w_1 = ((exp(((_e737 * -6f) * _e739)) + vec2(0.001f)) * _e736);
                let _e745 = c_3;
                let _e746 = _e745.xyz;
                let _e752 = w_1[0u];
                let _e754 = a0_;
                a0_ = (_e754 + (vec4<f32>(_e746.x, _e746.y, _e746.z, 1f) * _e752));
                let _e756 = c_3;
                let _e757 = _e756.xyz;
                let _e763 = w_1[1u];
                let _e765 = a1_;
                a1_ = (_e765 + (vec4<f32>(_e757.x, _e757.y, _e757.z, 1f) * _e763));
            }
            let _e767 = turn;
            if (_e767 > 0f) {
                let _e769 = i_4;
                param_38 = _e769;
                let _e770 = spot((&param_38));
                param_39 = _e770;
                let _e771 = getToColor((&param_39));
                c_4 = _e771;
                let _e772 = c_4;
                param_40 = _e772.xyz;
                let _e774 = gl_luma((&param_40));
                let _e776 = mb[0u];
                let _e779 = mb[1u];
                let _e781 = z_1;
                d_1 = (vec2(((_e774 - _e776) / _e779)) - _e781);
                let _e785 = c_4[3u];
                let _e786 = d_1;
                let _e788 = d_1;
                w_2 = ((exp(((_e786 * -6f) * _e788)) + vec2(0.001f)) * _e785);
                let _e794 = c_4;
                let _e795 = _e794.xyz;
                let _e801 = w_2[0u];
                let _e803 = b0_;
                b0_ = (_e803 + (vec4<f32>(_e795.x, _e795.y, _e795.z, 1f) * _e801));
                let _e805 = c_4;
                let _e806 = _e805.xyz;
                let _e812 = w_2[1u];
                let _e814 = b1_;
                b1_ = (_e814 + (vec4<f32>(_e806.x, _e806.y, _e806.z, 1f) * _e812));
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e816 = i_4;
            i_4 = (_e816 + 1i);
        }
    }
    let _e818 = a0_;
    param_41 = _e818;
    let _e819 = ma;
    param_42 = _e819;
    let _e821 = z_1[0u];
    param_43 = _e821;
    let _e822 = paint((&param_41), (&param_42), (&param_43));
    let _e823 = b0_;
    param_44 = _e823;
    let _e824 = mb;
    param_45 = _e824;
    let _e826 = z_1[0u];
    param_46 = _e826;
    let _e827 = paint((&param_44), (&param_45), (&param_46));
    let _e828 = turn;
    c0_ = mix(_e822, _e827, vec3(_e828));
    let _e831 = a1_;
    param_47 = _e831;
    let _e832 = ma;
    param_48 = _e832;
    let _e834 = z_1[1u];
    param_49 = _e834;
    let _e835 = paint((&param_47), (&param_48), (&param_49));
    let _e836 = b1_;
    param_50 = _e836;
    let _e837 = mb;
    param_51 = _e837;
    let _e839 = z_1[1u];
    param_52 = _e839;
    let _e840 = paint((&param_50), (&param_51), (&param_52));
    let _e841 = turn;
    c1_ = mix(_e835, _e840, vec3(_e841));
    let _e844 = c0_;
    let _e845 = c1_;
    let _e846 = top;
    col = mix(_e844, _e845, vec3(_e846));
    let _e850 = uniforms.progress;
    let _e851 = light;
    soak = smoothstep(0f, 0.1f, (_e850 - (0.1f * _e851)));
    let _e856 = uniforms.progress;
    let _e857 = light;
    dry = smoothstep(0f, 0.16f, (_e856 - mix(0.84f, 0.66f, _e857)));
    let _e862 = uniforms.progress;
    if (_e862 > 0.5f) {
        let _e864 = b;
        local_6 = _e864.xyz;
    } else {
        let _e866 = a;
        local_6 = _e866.xyz;
    }
    let _e868 = local_6;
    let _e869 = col;
    let _e870 = soak;
    let _e871 = dry;
    let _e875 = mix(_e868, _e869, vec3((_e870 * (1f - _e871))));
    let _e877 = a[3u];
    let _e879 = b[3u];
    let _e880 = turn;
    return vec4<f32>(_e875.x, _e875.y, _e875.z, mix(_e877, _e879, _e880));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.margin = params.margin;
    uniforms.vivid = params.vivid;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
