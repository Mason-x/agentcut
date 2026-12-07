// Adapted from gl-transitions@3.7.0 (HoneyDrip)
struct Params {
    snap: f32,
    gloss: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    snap: f32,
    gloss: f32,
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

fn dropSd(p: ptr<function, vec2<f32>>, d: ptr<function, vec3<f32>>) -> f32 {
    var q: vec2<f32>;

    let _e76 = (*p);
    let _e78 = (*d)[0u];
    let _e81 = (*d);
    q = ((_e76 - vec2<f32>(0f, _e78)) / _e81.yz);
    let _e85 = q[1u];
    let _e90 = q[0u];
    q[0u] = (_e90 / (1f + (0.22f * clamp(_e85, -1f, 1f))));
    let _e93 = q;
    let _e97 = (*d)[1u];
    let _e99 = (*d)[2u];
    return ((length(_e93) - 1f) * min(_e97, _e99));
}

fn smin(a: ptr<function, f32>, b: ptr<function, f32>, k: ptr<function, f32>) -> f32 {
    var h: f32;

    let _e77 = (*b);
    let _e78 = (*a);
    let _e81 = (*k);
    h = clamp((0.5f + ((0.5f * (_e77 - _e78)) / _e81)), 0f, 1f);
    let _e85 = (*b);
    let _e86 = (*a);
    let _e87 = h;
    let _e89 = (*k);
    let _e90 = h;
    let _e92 = h;
    return (mix(_e85, _e86, _e87) - ((_e89 * _e90) * (1f - _e92)));
}

fn capsule(p_1: ptr<function, vec2<f32>>, y0_: ptr<function, f32>, y1_: ptr<function, f32>, r: ptr<function, f32>) -> f32 {
    let _e78 = (*p_1)[0u];
    let _e80 = (*p_1)[1u];
    let _e82 = (*p_1)[1u];
    let _e83 = (*y0_);
    let _e84 = (*y1_);
    let _e89 = (*r);
    return (length(vec2<f32>(_e78, (_e80 - clamp(_e82, _e83, _e84)))) - _e89);
}

fn honey(p_2: ptr<function, vec2<f32>>, b_1: ptr<function, vec4<f32>>, d_1: ptr<function, vec3<f32>>, k_1: ptr<function, f32>, kc: ptr<function, f32>) -> f32 {
    var upper: f32;
    var param: vec2<f32>;
    var param_1: f32;
    var param_2: f32;
    var param_3: f32;
    var param_4: f32;
    var param_5: f32;
    var param_6: f32;
    var lower: f32;
    var param_7: vec2<f32>;
    var param_8: f32;
    var param_9: f32;
    var param_10: f32;
    var param_11: vec2<f32>;
    var param_12: vec3<f32>;
    var param_13: f32;
    var param_14: f32;
    var param_15: f32;
    var param_16: f32;
    var param_17: f32;
    var param_18: f32;

    let _e100 = (*p_2)[1u];
    let _e102 = (*b_1)[0u];
    let _e105 = (*b_1)[0u];
    let _e107 = (*b_1)[3u];
    let _e110 = (*b_1)[1u];
    let _e112 = (*p_2);
    param = _e112;
    param_1 = min((_e105 + _e107), _e110);
    let _e114 = (*b_1)[1u];
    param_2 = _e114;
    let _e116 = (*b_1)[3u];
    param_3 = _e116;
    let _e117 = capsule((&param), (&param_1), (&param_2), (&param_3));
    param_4 = (_e100 - _e102);
    param_5 = _e117;
    let _e118 = (*k_1);
    param_6 = _e118;
    let _e119 = smin((&param_4), (&param_5), (&param_6));
    upper = _e119;
    let _e120 = (*p_2);
    param_7 = _e120;
    let _e122 = (*b_1)[2u];
    param_8 = _e122;
    let _e124 = (*d_1)[0u];
    param_9 = _e124;
    let _e126 = (*b_1)[3u];
    param_10 = _e126;
    let _e127 = capsule((&param_7), (&param_8), (&param_9), (&param_10));
    let _e128 = (*p_2);
    param_11 = _e128;
    let _e129 = (*d_1);
    param_12 = _e129;
    let _e130 = dropSd((&param_11), (&param_12));
    param_13 = _e127;
    param_14 = _e130;
    let _e131 = (*k_1);
    param_15 = _e131;
    let _e132 = smin((&param_13), (&param_14), (&param_15));
    lower = _e132;
    let _e133 = upper;
    param_16 = _e133;
    let _e134 = lower;
    param_17 = _e134;
    let _e135 = (*kc);
    param_18 = _e135;
    let _e136 = smin((&param_16), (&param_17), (&param_18));
    return _e136;
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var t: f32;
    var W: f32;
    var sn: f32;
    var u: f32;
    var s: f32;
    var after: f32;
    var rel: f32;
    var aPre: f32;
    var a_1: f32;
    var rx: f32;
    var ry: f32;
    var c0_: f32;
    var fall: f32;
    var c: f32;
    var rn: f32;
    var k_2: f32;
    var ys: f32;
    var yu: f32;
    var yl: f32;
    var kc_1: f32;
    var b_2: vec4<f32>;
    var d_2: vec3<f32>;
    var p_3: vec2<f32>;
    var sd: f32;
    var param_19: vec2<f32>;
    var param_20: vec4<f32>;
    var param_21: vec3<f32>;
    var param_22: f32;
    var param_23: f32;
    var e: vec2<f32>;
    var g: vec2<f32>;
    var param_24: vec2<f32>;
    var param_25: vec4<f32>;
    var param_26: vec3<f32>;
    var param_27: f32;
    var param_28: f32;
    var param_29: vec2<f32>;
    var param_30: vec4<f32>;
    var param_31: vec3<f32>;
    var param_32: f32;
    var param_33: f32;
    var param_34: vec2<f32>;
    var param_35: vec4<f32>;
    var param_36: vec3<f32>;
    var param_37: f32;
    var param_38: f32;
    var param_39: vec2<f32>;
    var param_40: vec4<f32>;
    var param_41: vec3<f32>;
    var param_42: f32;
    var param_43: f32;
    var top: f32;
    var vTop: f32;
    var v: f32;
    var local: f32;
    var local_1: f32;
    var lo: f32;
    var hi: f32;
    var i: i32;
    var m: f32;
    var param_44: vec2<f32>;
    var param_45: vec4<f32>;
    var param_46: vec3<f32>;
    var param_47: f32;
    var param_48: f32;
    var wb: f32;
    var w: f32;
    var sx: f32;
    var env: f32;
    var depth: f32;
    var h_1: f32;
    var nOut: vec2<f32>;
    var n: vec3<f32>;
    var src: vec2<f32>;
    var img: vec4<f32>;
    var param_49: vec2<f32>;
    var l: vec3<f32>;
    var dif: f32;
    var rs: f32;
    var bulk: f32;
    var thick: f32;
    var glow: f32;
    var amt: f32;
    var col: vec3<f32>;
    var aa: f32;
    var inside: f32;
    var bg: vec4<f32>;
    var param_50: vec2<f32>;

    let _e163 = uniforms.progress;
    t = _e163;
    let _e165 = uniforms.ratio;
    W = (0.5f * _e165);
    let _e168 = uniforms.snap;
    sn = clamp(_e168, 0.05f, 0.95f);
    let _e170 = t;
    let _e171 = sn;
    let _e173 = sn;
    u = (min(_e170, _e171) / _e173);
    let _e175 = u;
    let _e176 = u;
    s = (_e175 * (2f - _e176));
    let _e179 = t;
    let _e180 = sn;
    let _e183 = sn;
    after = (max((_e179 - _e180), 0f) / (1f - _e183));
    let _e186 = after;
    rel = smoothstep(0f, 1f, (_e186 * 2.5f));
    let _e189 = s;
    aPre = mix(1.06f, 0.2f, _e189);
    let _e191 = aPre;
    let _e192 = after;
    let _e196 = aPre;
    let _e198 = after;
    let _e202 = after;
    a_1 = (mix(_e191, -0.12f, smoothstep(0f, 1f, (_e192 * 1.25f))) - (((_e196 * 0.25f) * sin((_e198 * 9f))) * exp((-(_e202) * 5f))));
    let _e208 = W;
    let _e210 = W;
    let _e213 = s;
    rx = mix((_e208 + 0.15f), min((0.5f * _e210), 0.22f), _e213);
    let _e215 = rx;
    let _e219 = s;
    ry = mix(0.55f, min(((1.25f * _e215) + 0.04f), 0.3f), _e219);
    let _e221 = ry;
    let _e223 = s;
    let _e224 = s;
    c0_ = mix(0.58f, (0.95f - _e221), (_e223 * _e224));
    let _e227 = c0_;
    let _e229 = ry;
    let _e231 = after;
    let _e233 = after;
    fall = ((((1.06f - _e227) + _e229) * _e231) * (0.15f + (0.85f * _e233)));
    let _e237 = c0_;
    let _e238 = fall;
    c = (_e237 + _e238);
    let _e240 = W;
    let _e241 = s;
    let _e244 = rel;
    rn = (mix(_e240, 0.013f, pow(_e241, 0.6f)) * (1f + (0.6f * _e244)));
    let _e248 = s;
    let _e249 = s;
    k_2 = mix(0.32f, 0.09f, (_e248 * _e249));
    let _e252 = aPre;
    let _e253 = c0_;
    let _e254 = ry;
    ys = mix(_e252, (_e253 - _e254), 0.45f);
    let _e257 = ys;
    let _e258 = a_1;
    let _e259 = after;
    yu = mix(_e257, _e258, smoothstep(0f, 1f, (_e259 * 3f)));
    let _e263 = ys;
    let _e264 = c0_;
    let _e265 = ry;
    let _e268 = after;
    let _e272 = fall;
    yl = (mix(_e263, (_e264 - (0.8f * _e265)), smoothstep(0f, 1f, (_e268 * 1.2f))) + _e272);
    let _e274 = k_2;
    let _e275 = after;
    kc_1 = ((_e274 * (1f - smoothstep(0f, 1f, (_e275 * 12f)))) + 0.0001f);
    let _e281 = a_1;
    let _e282 = yu;
    let _e283 = yl;
    let _e284 = rn;
    b_2 = vec4<f32>(_e281, _e282, _e283, _e284);
    let _e286 = c;
    let _e287 = rx;
    let _e288 = ry;
    d_2 = vec3<f32>(_e286, _e287, _e288);
    let _e291 = (*uv_2)[0u];
    let _e294 = uniforms.ratio;
    let _e297 = (*uv_2)[1u];
    p_3 = vec2<f32>(((_e291 - 0.5f) * _e294), (1f - _e297));
    let _e300 = p_3;
    param_19 = _e300;
    let _e301 = b_2;
    param_20 = _e301;
    let _e302 = d_2;
    param_21 = _e302;
    let _e303 = k_2;
    param_22 = _e303;
    let _e304 = kc_1;
    param_23 = _e304;
    let _e305 = honey((&param_19), (&param_20), (&param_21), (&param_22), (&param_23));
    sd = _e305;
    e = vec2<f32>(0.002f, 0f);
    let _e306 = p_3;
    let _e307 = e;
    param_24 = (_e306 + _e307);
    let _e309 = b_2;
    param_25 = _e309;
    let _e310 = d_2;
    param_26 = _e310;
    let _e311 = k_2;
    param_27 = _e311;
    let _e312 = kc_1;
    param_28 = _e312;
    let _e313 = honey((&param_24), (&param_25), (&param_26), (&param_27), (&param_28));
    let _e314 = p_3;
    let _e315 = e;
    param_29 = (_e314 - _e315);
    let _e317 = b_2;
    param_30 = _e317;
    let _e318 = d_2;
    param_31 = _e318;
    let _e319 = k_2;
    param_32 = _e319;
    let _e320 = kc_1;
    param_33 = _e320;
    let _e321 = honey((&param_29), (&param_30), (&param_31), (&param_32), (&param_33));
    let _e323 = p_3;
    let _e324 = e;
    param_34 = (_e323 + _e324.yx);
    let _e327 = b_2;
    param_35 = _e327;
    let _e328 = d_2;
    param_36 = _e328;
    let _e329 = k_2;
    param_37 = _e329;
    let _e330 = kc_1;
    param_38 = _e330;
    let _e331 = honey((&param_34), (&param_35), (&param_36), (&param_37), (&param_38));
    let _e332 = p_3;
    let _e333 = e;
    param_39 = (_e332 - _e333.yx);
    let _e336 = b_2;
    param_40 = _e336;
    let _e337 = d_2;
    param_41 = _e337;
    let _e338 = k_2;
    param_42 = _e338;
    let _e339 = kc_1;
    param_43 = _e339;
    let _e340 = honey((&param_39), (&param_40), (&param_41), (&param_42), (&param_43));
    let _e344 = e[0u];
    g = (vec2<f32>((_e313 - _e321), (_e331 - _e340)) / vec2((2f * _e344)));
    let _e348 = c;
    let _e349 = ry;
    let _e351 = a_1;
    top = max((_e348 - _e349), _e351);
    let _e353 = aPre;
    let _e354 = aPre;
    let _e357 = top;
    let _e358 = a_1;
    vTop = (_e353 + ((0.1f * (1f - _e354)) * clamp(((_e357 - _e358) / 0.1f), 0f, 1f)));
    let _e365 = p_3[1u];
    let _e366 = a_1;
    if (_e365 < _e366) {
        let _e369 = p_3[1u];
        let _e370 = aPre;
        let _e372 = a_1;
        local = ((_e369 + _e370) - _e372);
    } else {
        let _e375 = p_3[1u];
        let _e376 = top;
        if (_e375 < _e376) {
            let _e378 = aPre;
            let _e379 = vTop;
            let _e381 = p_3[1u];
            let _e382 = a_1;
            let _e384 = top;
            let _e385 = a_1;
            local_1 = mix(_e378, _e379, ((_e381 - _e382) / max((_e384 - _e385), 0.0001f)));
        } else {
            let _e390 = vTop;
            let _e392 = p_3[1u];
            let _e393 = top;
            let _e395 = c;
            let _e396 = ry;
            let _e398 = top;
            local_1 = mix(_e390, 1f, clamp(((_e392 - _e393) / ((_e395 + _e396) - _e398)), 0f, 1f));
        }
        let _e403 = local_1;
        local = _e403;
    }
    let _e404 = local;
    v = _e404;
    lo = 0f;
    let _e405 = W;
    hi = _e405;
    i = 0i;
    loop {
        let _e406 = i;
        if (_e406 < 10i) {
            let _e408 = lo;
            let _e409 = hi;
            m = (0.5f * (_e408 + _e409));
            let _e412 = m;
            let _e414 = p_3[1u];
            param_44 = vec2<f32>(_e412, _e414);
            let _e416 = b_2;
            param_45 = _e416;
            let _e417 = d_2;
            param_46 = _e417;
            let _e418 = k_2;
            param_47 = _e418;
            let _e419 = kc_1;
            param_48 = _e419;
            let _e420 = honey((&param_44), (&param_45), (&param_46), (&param_47), (&param_48));
            if (_e420 < 0f) {
                let _e422 = m;
                lo = _e422;
            } else {
                let _e423 = m;
                hi = _e423;
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e424 = i;
            i = (_e424 + 1i);
        }
    }
    let _e426 = lo;
    let _e427 = hi;
    wb = (0.5f * (_e426 + _e427));
    let _e430 = W;
    let _e431 = wb;
    let _e432 = a_1;
    let _e433 = a_1;
    let _e434 = k_2;
    let _e438 = p_3[1u];
    w = mix(_e430, _e431, smoothstep(_e432, (_e433 + (1.5f * _e434)), _e438));
    let _e442 = p_3[0u];
    let _e443 = w;
    let _e444 = w;
    let _e445 = rx;
    let _e446 = W;
    sx = clamp((_e442 / max(mix(_e443, max(_e444, min(_e445, _e446)), 0.6f), 0.001f)), -1f, 1f);
    let _e453 = s;
    let _e454 = after;
    env = (_e453 * (1f - smoothstep(0f, 1f, _e454)));
    let _e458 = sd;
    let _e460 = wb;
    depth = clamp((-(_e458) / clamp((0.6f * _e460), 0.012f, 0.18f)), 0f, 1f);
    let _e465 = depth;
    let _e466 = depth;
    h_1 = sqrt((_e465 * (2f - _e466)));
    let _e471 = g[0u];
    let _e472 = w;
    let _e476 = p_3[0u];
    let _e481 = g[1u];
    let _e484 = g;
    nOut = (vec2<f32>((_e471 * smoothstep(0f, ((0.3f * _e472) + 0.001f), abs(_e476))), -(_e481)) / vec2(max(length(_e484), 0.001f)));
    let _e489 = nOut;
    let _e490 = depth;
    let _e493 = s;
    let _e496 = uniforms.gloss;
    let _e497 = (((_e489 * (1f - _e490)) * _e493) * _e496);
    let _e498 = h_1;
    let _e500 = s;
    let _e502 = uniforms.gloss;
    n = normalize(vec3<f32>(_e497.x, _e497.y, mix(1f, max(_e498, 0.05f), (_e500 * _e502))));
    let _e509 = sx;
    let _e512 = v;
    let _e515 = n;
    src = (vec2<f32>((0.5f + (0.5f * _e509)), (1f - _e512)) - (_e515.xy * 0.03f));
    let _e519 = (*uv_2);
    let _e520 = src;
    let _e521 = s;
    param_49 = clamp(mix(_e519, _e520, vec2(_e521)), vec2(0f), vec2(1f));
    let _e527 = getFromColor((&param_49));
    img = _e527;
    l = vec3<f32>(-0.4009232f, 0.55126935f, 0.7316848f);
    let _e528 = n;
    let _e529 = l;
    let _e532 = l[2u];
    dif = (1f + (0.45f * ((dot(_e528, _e529) / _e532) - 1f)));
    let _e537 = l;
    let _e539 = n;
    rs = max(dot(reflect(-(_e537), _e539), vec3<f32>(0f, 0f, 1f)), 0f);
    let _e543 = wb;
    let _e545 = a_1;
    let _e546 = a_1;
    let _e547 = k_2;
    let _e550 = p_3[1u];
    bulk = (smoothstep(0.02f, 0.12f, _e543) * smoothstep(_e545, (_e546 + _e547), _e550));
    let _e553 = depth;
    let _e554 = bulk;
    thick = (_e553 * _e554);
    let _e556 = bulk;
    let _e557 = depth;
    let _e560 = depth;
    let _e564 = nOut;
    let _e565 = l;
    glow = (((_e556 * smoothstep(0f, 0.3f, _e557)) * (1f - smoothstep(0.3f, 1f, _e560))) * max(dot(_e564, -(_e565.xy)), 0f));
    let _e572 = uniforms.gloss;
    let _e573 = s;
    amt = (_e572 * _e573);
    let _e575 = img;
    let _e577 = dif;
    let _e578 = amt;
    col = (_e575.xyz * mix(1f, _e577, _e578));
    let _e581 = amt;
    let _e583 = thick;
    let _e588 = col;
    col = (_e588 * exp((vec3<f32>(0f, 0.45f, 1.2f) * (-(_e581) * (0.08f + _e583)))));
    let _e590 = amt;
    let _e592 = h_1;
    let _e595 = h_1;
    let _e600 = col;
    col = (_e600 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.55f, 0.32f, 0.1f), vec3((((0.7f * _e590) * (1f - _e592)) * (1f - _e595)))));
    let _e602 = amt;
    let _e603 = glow;
    let _e606 = rs;
    let _e610 = rs;
    let _e616 = col;
    col = (_e616 + ((((vec3<f32>(1f, 0.6f, 0.18f) * (1.3f * _e603)) + vec3(pow(_e606, 50f))) + (vec3<f32>(1f, 0.6f, 0.18f) * (0.12f * pow(_e610, 8f)))) * _e602));
    let _e618 = col;
    img[0u] = _e618.x;
    img[1u] = _e618.y;
    img[2u] = _e618.z;
    aa = 0.006f;
    let _e625 = sd;
    let _e626 = aa;
    inside = clamp((0.5f - (_e625 / _e626)), 0f, 1f);
    let _e630 = (*uv_2);
    param_50 = _e630;
    let _e631 = getToColor((&param_50));
    bg = _e631;
    let _e632 = env;
    let _e634 = sd;
    let _e641 = bg;
    let _e643 = (_e641.xyz * (1f - ((0.45f * _e632) * exp((-(max(_e634, 0f)) * 16f)))));
    bg[0u] = _e643.x;
    bg[1u] = _e643.y;
    bg[2u] = _e643.z;
    let _e650 = bg;
    let _e651 = img;
    let _e652 = inside;
    return mix(_e650, _e651, vec4(_e652));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.snap = params.snap;
    uniforms.gloss = params.gloss;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
