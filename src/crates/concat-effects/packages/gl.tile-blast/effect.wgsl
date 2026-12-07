// Adapted from gl-transitions@3.7.0 (TileBlast)
struct Params {
    rows: f32,
    center_x: f32,
    center_y: f32,
    spin: f32,
    shading: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    rows: i32,
    center: vec2<f32>,
    spin: f32,
    shading: f32,
}

var<private> uniforms: GlUniforms;


fn getFromColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn getToColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn turn(v: ptr<function, vec3<f32>>, k: ptr<function, vec3<f32>>, cb: ptr<function, f32>, sb: ptr<function, f32>) -> vec3<f32> {
    let _e79 = (*v);
    let _e80 = (*cb);
    let _e82 = (*k);
    let _e83 = (*v);
    let _e85 = (*sb);
    let _e88 = (*k);
    let _e89 = (*k);
    let _e90 = (*v);
    let _e93 = (*cb);
    return (((_e79 * _e80) + (cross(_e82, _e83) * _e85)) + ((_e88 * dot(_e89, _e90)) * (1f - _e93)));
}

fn hash4(p: ptr<function, vec2<f32>>) -> vec4<f32> {
    var q: vec4<f32>;

    let _e77 = (*p);
    q = fract((_e77.xyxy * vec4<f32>(0.1031f, 0.103f, 0.0973f, 0.1099f)));
    let _e81 = q;
    let _e82 = q;
    let _e87 = q;
    q = (_e87 + vec4(dot(_e81, (_e82.wzxy + vec4(33.33f)))));
    let _e90 = q;
    let _e92 = q;
    let _e95 = q;
    return fract(((_e90.xxyz + _e92.yzzw) * _e95.zywx));
}

fn flight(far: ptr<function, f32>, jitter: ptr<function, f32>, size: ptr<function, vec2<f32>>, dmax: ptr<function, f32>) -> f32 {
    var d: f32;
    var t: f32;

    let _e81 = (*far);
    let _e83 = (*size)[1u];
    let _e86 = (*dmax);
    d = clamp(((_e81 - (0.7f * _e83)) / _e86), 0f, 1f);
    let _e90 = uniforms.progress;
    let _e91 = d;
    let _e94 = (*jitter);
    t = (((_e90 - (0.75f * _e91)) - (0.06f * _e94)) / 0.45f);
    let _e98 = t;
    let _e100 = uniforms.progress;
    t = clamp(max(_e98, ((_e100 - 0.75f) / 0.25f)), 0f, 1f);
    let _e105 = t;
    let _e106 = t;
    return (_e105 * (0.55f + (0.45f * _e106)));
}

fn flyDir(g: ptr<function, vec2<f32>>, size_1: ptr<function, vec2<f32>>, c: ptr<function, vec2<f32>>) -> vec2<f32> {
    var v_1: vec2<f32>;
    var l: f32;
    var a: f32;
    var param: vec2<f32>;

    let _e82 = (*g);
    let _e85 = (*size_1);
    let _e87 = (*c);
    v_1 = (((_e82 + vec2(0.5f)) * _e85) - _e87);
    let _e89 = v_1;
    l = length(_e89);
    let _e91 = l;
    let _e93 = (*size_1)[1u];
    if (_e91 > (0.02f * _e93)) {
        let _e96 = v_1;
        let _e97 = l;
        return (_e96 / vec2(_e97));
    }
    let _e100 = (*g);
    param = (_e100 + vec2(7f));
    let _e103 = hash4((&param));
    a = (6.2831855f * _e103.x);
    let _e106 = a;
    let _e108 = a;
    return vec2<f32>(cos(_e106), sin(_e108));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var aspect: vec2<f32>;
    var P: vec2<f32>;
    var c_1: vec2<f32>;
    var n: f32;
    var grid: vec2<f32>;
    var size_2: vec2<f32>;
    var dmax_1: f32;
    var spinAmt: f32;
    var shadeAmt: f32;
    var eye: vec3<f32>;
    var ray: vec3<f32>;
    var z1_: f32;
    var z2_: f32;
    var g1_: vec2<f32>;
    var g2_: vec2<f32>;
    var q1_: vec2<f32>;
    var q2_: vec2<f32>;
    var m1_: f32;
    var m2_: f32;
    var s1_: f32;
    var s2_: f32;
    var lift1_: f32;
    var lift2_: f32;
    var dw: f32;
    var reach: f32;
    var reach2_: f32;
    var lastCell: vec2<f32>;
    var lastSide: vec2<f32>;
    var k_1: i32;
    var wk: f32;
    var back: vec2<f32>;
    var home: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<f32>;
    var param_5: vec2<f32>;
    var param_6: vec2<f32>;
    var f: vec2<f32>;
    var cell: vec2<f32>;
    var side: vec2<f32>;
    var far_1: f32;
    var near: f32;
    var param_7: f32;
    var param_8: f32;
    var param_9: vec2<f32>;
    var param_10: f32;
    var param_11: f32;
    var param_12: f32;
    var param_13: vec2<f32>;
    var param_14: f32;
    var pastCell: vec2<f32>;
    var pastSide: vec2<f32>;
    var j: i32;
    var g_1: vec2<f32>;
    var local: f32;
    var local_1: f32;
    var past: vec2<f32>;
    var u: f32;
    var param_15: vec2<f32>;
    var param_16: f32;
    var param_17: f32;
    var param_18: vec2<f32>;
    var param_19: f32;
    var dir: vec2<f32>;
    var param_20: vec2<f32>;
    var param_21: vec2<f32>;
    var param_22: vec2<f32>;
    var h0_: vec2<f32>;
    var tc: vec3<f32>;
    var off: vec3<f32>;
    var h: vec4<f32>;
    var param_23: vec2<f32>;
    var a_1: f32;
    var b: f32;
    var ax: vec3<f32>;
    var ca: f32;
    var sa: f32;
    var cb_1: f32;
    var sb_1: f32;
    var a1_: vec3<f32>;
    var param_24: vec3<f32>;
    var param_25: vec3<f32>;
    var param_26: f32;
    var param_27: f32;
    var a2_: vec3<f32>;
    var param_28: vec3<f32>;
    var param_29: vec3<f32>;
    var param_30: f32;
    var param_31: f32;
    var nrm: vec3<f32>;
    var param_32: vec3<f32>;
    var param_33: vec3<f32>;
    var param_34: f32;
    var param_35: f32;
    var den: f32;
    var lam: f32;
    var hit: vec3<f32>;
    var l_1: vec2<f32>;
    var box: vec2<f32>;
    var e: f32;
    var m: f32;
    var nf: vec3<f32>;
    var local_2: vec3<f32>;
    var lit: f32;
    var lift: f32;
    var shTo: f32;
    var sh1_: f32;
    var sh2_: f32;
    var base: vec2<f32>;
    var y: i32;
    var x: i32;
    var g_2: vec2<f32>;
    var far_2: f32;
    var param_36: f32;
    var param_37: f32;
    var param_38: vec2<f32>;
    var param_39: f32;
    var u_1: f32;
    var param_40: vec2<f32>;
    var param_41: f32;
    var param_42: f32;
    var param_43: vec2<f32>;
    var param_44: f32;
    var z: f32;
    var w: f32;
    var o: vec2<f32>;
    var param_45: vec2<f32>;
    var param_46: vec2<f32>;
    var param_47: vec2<f32>;
    var blur: f32;
    var sb_2: vec2<f32>;
    var sh: f32;
    var dark: f32;
    var settle: f32;
    var tq: vec2<f32>;
    var col: vec4<f32>;
    var param_48: vec2<f32>;
    var img: vec4<f32>;
    var param_49: vec2<f32>;
    var img_1: vec4<f32>;
    var param_50: vec2<f32>;
    var phi_492_: bool;
    var phi_544_: bool;
    var phi_553_: bool;
    var phi_562_: bool;
    var phi_581_: bool;
    var phi_595_: bool;
    var phi_596_: bool;
    var phi_990_: bool;
    var phi_999_: bool;
    var phi_1008_: bool;

    let _e219 = uniforms.ratio;
    aspect = vec2<f32>(_e219, 1f);
    let _e221 = (*uv_2);
    let _e222 = aspect;
    P = (_e221 * _e222);
    let _e225 = uniforms.center;
    let _e229 = aspect;
    c_1 = (clamp(_e225, vec2(0f), vec2(1f)) * _e229);
    let _e232 = uniforms.rows;
    n = clamp(f32(_e232), 1f, 12f);
    let _e236 = uniforms.ratio;
    let _e237 = n;
    let _e242 = n;
    grid = vec2<f32>(max(1f, floor(((_e236 * _e237) + 0.5f))), _e242);
    let _e244 = aspect;
    let _e245 = grid;
    size_2 = (_e244 / _e245);
    let _e247 = c_1;
    let _e248 = aspect;
    let _e249 = c_1;
    let _e252 = size_2;
    let _e257 = size_2[1u];
    dmax_1 = max((length((max(_e247, (_e248 - _e249)) - (_e252 * 0.5f))) - (0.7f * _e257)), 0.001f);
    let _e262 = uniforms.spin;
    spinAmt = clamp(_e262, 0f, 1f);
    let _e265 = uniforms.shading;
    shadeAmt = clamp(_e265, 0f, 1f);
    let _e267 = c_1;
    eye = vec3<f32>(_e267.x, _e267.y, 2f);
    let _e271 = P;
    let _e272 = c_1;
    let _e273 = (_e271 - _e272);
    ray = vec3<f32>(_e273.x, _e273.y, -2f);
    z1_ = 1000000000f;
    z2_ = 1000000000f;
    g1_ = vec2<f32>(-10000f, -10000f);
    g2_ = vec2<f32>(-10000f, -10000f);
    let _e277 = P;
    q1_ = _e277;
    let _e278 = P;
    q2_ = _e278;
    m1_ = 0f;
    m2_ = 0f;
    s1_ = 1f;
    s2_ = 1f;
    lift1_ = 0f;
    lift2_ = 0f;
    let _e280 = size_2[1u];
    let _e282 = P;
    let _e283 = c_1;
    dw = max(((0.4f * _e280) / (((length((_e282 - _e283)) * 1.6f) / 2f) + 0.3f)), 0.032258064f);
    let _e291 = size_2;
    reach = ((0.5f * length(_e291)) + 0.02f);
    let _e295 = reach;
    let _e296 = reach;
    let _e298 = ray;
    let _e299 = ray;
    reach2_ = ((_e295 * _e296) * dot(_e298, _e299));
    lastCell = vec2<f32>(-10000f, -10000f);
    lastSide = vec2<f32>(0f, 0f);
    k_1 = 0i;
    loop {
        let _e302 = k_1;
        if (_e302 < 32i) {
            let _e304 = k_1;
            let _e306 = dw;
            wk = (f32(_e304) * _e306);
            let _e308 = wk;
            let _e309 = dw;
            if (_e308 > (1f + _e309)) {
                break;
            }
            let _e312 = wk;
            wk = min(_e312, 1f);
            let _e314 = c_1;
            let _e315 = P;
            let _e316 = c_1;
            let _e318 = wk;
            back = (_e314 + (((_e315 - _e316) * (2f - (1.6f * _e318))) / vec2(2f)));
            let _e325 = back;
            let _e326 = wk;
            let _e328 = back;
            let _e329 = size_2;
            param_1 = floor((_e328 / _e329));
            let _e332 = size_2;
            param_2 = _e332;
            let _e333 = c_1;
            param_3 = _e333;
            let _e334 = flyDir((&param_1), (&param_2), (&param_3));
            home = (_e325 - (_e334 * (0.3f * _e326)));
            let _e337 = back;
            let _e338 = wk;
            let _e340 = home;
            let _e341 = size_2;
            param_4 = floor((_e340 / _e341));
            let _e344 = size_2;
            param_5 = _e344;
            let _e345 = c_1;
            param_6 = _e345;
            let _e346 = flyDir((&param_4), (&param_5), (&param_6));
            home = (_e337 - (_e346 * (0.3f * _e338)));
            let _e349 = home;
            let _e350 = size_2;
            f = (_e349 / _e350);
            let _e352 = f;
            cell = floor(_e352);
            let _e354 = f;
            side = ((step(vec2(0.5f), fract(_e354)) * 2f) - vec2(1f));
            let _e361 = cell;
            let _e362 = lastCell;
            let _e365 = side;
            let _e366 = lastSide;
            if (all((_e361 == _e362)) && all((_e365 == _e366))) {
                continue;
            }
            let _e370 = home;
            let _e371 = c_1;
            far_1 = length((_e370 - _e371));
            let _e374 = size_2;
            near = (1.5f * length(_e374));
            let _e377 = wk;
            let _e378 = far_1;
            let _e379 = near;
            param_7 = (_e378 - _e379);
            param_8 = 0f;
            let _e381 = size_2;
            param_9 = _e381;
            let _e382 = dmax_1;
            param_10 = _e382;
            let _e383 = flight((&param_7), (&param_8), (&param_9), (&param_10));
            let _e384 = dw;
            let _e387 = (_e377 > (_e383 + (2f * _e384)));
            phi_492_ = _e387;
            if !(_e387) {
                let _e389 = wk;
                let _e390 = far_1;
                let _e391 = near;
                param_11 = (_e390 + _e391);
                param_12 = 1f;
                let _e393 = size_2;
                param_13 = _e393;
                let _e394 = dmax_1;
                param_14 = _e394;
                let _e395 = flight((&param_11), (&param_12), (&param_13), (&param_14));
                let _e396 = dw;
                phi_492_ = (_e389 < (_e395 - (2f * _e396)));
            }
            let _e401 = phi_492_;
            if _e401 {
                continue;
            }
            let _e402 = lastCell;
            pastCell = _e402;
            let _e403 = lastSide;
            pastSide = _e403;
            let _e404 = cell;
            lastCell = _e404;
            let _e405 = side;
            lastSide = _e405;
            j = 0i;
            loop {
                let _e406 = j;
                if (_e406 < 4i) {
                    let _e408 = cell;
                    let _e409 = j;
                    let _e411 = j;
                    if ((_e409 == 1i) || (_e411 == 3i)) {
                        let _e415 = side[0u];
                        local = _e415;
                    } else {
                        local = 0f;
                    }
                    let _e416 = local;
                    let _e417 = j;
                    if (_e417 >= 2i) {
                        let _e420 = side[1u];
                        local_1 = _e420;
                    } else {
                        local_1 = 0f;
                    }
                    let _e421 = local_1;
                    g_1 = (_e408 + vec2<f32>(_e416, _e421));
                    let _e425 = g_1[0u];
                    let _e426 = (_e425 < 0f);
                    phi_544_ = _e426;
                    if !(_e426) {
                        let _e429 = g_1[1u];
                        phi_544_ = (_e429 < 0f);
                    }
                    let _e432 = phi_544_;
                    phi_553_ = _e432;
                    if !(_e432) {
                        let _e435 = g_1[0u];
                        let _e437 = grid[0u];
                        phi_553_ = (_e435 >= _e437);
                    }
                    let _e440 = phi_553_;
                    phi_562_ = _e440;
                    if !(_e440) {
                        let _e443 = g_1[1u];
                        let _e445 = grid[1u];
                        phi_562_ = (_e443 >= _e445);
                    }
                    let _e448 = phi_562_;
                    if _e448 {
                        continue;
                    }
                    let _e449 = g_1;
                    let _e450 = pastCell;
                    past = (_e449 - _e450);
                    let _e453 = past[0u];
                    let _e454 = (_e453 == 0f);
                    phi_581_ = _e454;
                    if !(_e454) {
                        let _e457 = past[0u];
                        let _e459 = pastSide[0u];
                        phi_581_ = (_e457 == _e459);
                    }
                    let _e462 = phi_581_;
                    phi_596_ = _e462;
                    if _e462 {
                        let _e464 = past[1u];
                        let _e465 = (_e464 == 0f);
                        phi_595_ = _e465;
                        if !(_e465) {
                            let _e468 = past[1u];
                            let _e470 = pastSide[1u];
                            phi_595_ = (_e468 == _e470);
                        }
                        let _e473 = phi_595_;
                        phi_596_ = _e473;
                    }
                    let _e475 = phi_596_;
                    if _e475 {
                        continue;
                    }
                    let _e476 = g_1;
                    let _e477 = g1_;
                    let _e480 = g_1;
                    let _e481 = g2_;
                    if (all((_e476 == _e477)) || all((_e480 == _e481))) {
                        continue;
                    }
                    let _e485 = g_1;
                    let _e488 = size_2;
                    let _e490 = c_1;
                    let _e493 = g_1;
                    param_15 = _e493;
                    let _e494 = hash4((&param_15));
                    param_16 = length((((_e485 + vec2(0.5f)) * _e488) - _e490));
                    param_17 = _e494.x;
                    let _e496 = size_2;
                    param_18 = _e496;
                    let _e497 = dmax_1;
                    param_19 = _e497;
                    let _e498 = flight((&param_16), (&param_17), (&param_18), (&param_19));
                    u = _e498;
                    let _e499 = u;
                    if (_e499 >= 1f) {
                        continue;
                    }
                    let _e501 = g_1;
                    param_20 = _e501;
                    let _e502 = size_2;
                    param_21 = _e502;
                    let _e503 = c_1;
                    param_22 = _e503;
                    let _e504 = flyDir((&param_20), (&param_21), (&param_22));
                    dir = _e504;
                    let _e505 = g_1;
                    let _e508 = size_2;
                    h0_ = ((_e505 + vec2(0.5f)) * _e508);
                    let _e510 = h0_;
                    let _e511 = dir;
                    let _e513 = u;
                    let _e515 = (_e510 + ((_e511 * 0.3f) * _e513));
                    let _e516 = u;
                    tc = vec3<f32>(_e515.x, _e515.y, (1.6f * _e516));
                    let _e521 = tc;
                    let _e522 = eye;
                    let _e524 = ray;
                    off = cross((_e521 - _e522), _e524);
                    let _e526 = off;
                    let _e527 = off;
                    let _e529 = reach2_;
                    if (dot(_e526, _e527) > _e529) {
                        continue;
                    }
                    let _e531 = g_1;
                    param_23 = (_e531 + vec2(31f));
                    let _e534 = hash4((&param_23));
                    h = _e534;
                    let _e535 = spinAmt;
                    let _e538 = h[0u];
                    let _e541 = u;
                    a_1 = (((_e535 * 2.4f) * (_e538 - 0.5f)) * _e541);
                    let _e543 = spinAmt;
                    let _e545 = h[1u];
                    let _e550 = h[2u];
                    let _e555 = u;
                    b = ((((_e543 * (0.5f + (0.7f * _e545))) * select(1f, -1f, (_e550 < 0.5f))) * 1.8f) * _e555);
                    let _e558 = dir[1u];
                    let _e561 = h[3u];
                    let _e566 = dir[0u];
                    ax = normalize(vec3<f32>((-(_e558) + (0.4f * (_e561 - 0.5f))), _e566, 0f));
                    let _e569 = a_1;
                    ca = cos(_e569);
                    let _e571 = a_1;
                    sa = sin(_e571);
                    let _e573 = b;
                    cb_1 = cos(_e573);
                    let _e575 = b;
                    sb_1 = sin(_e575);
                    let _e577 = ca;
                    let _e578 = sa;
                    param_24 = vec3<f32>(_e577, _e578, 0f);
                    let _e580 = ax;
                    param_25 = _e580;
                    let _e581 = cb_1;
                    param_26 = _e581;
                    let _e582 = sb_1;
                    param_27 = _e582;
                    let _e583 = turn((&param_24), (&param_25), (&param_26), (&param_27));
                    a1_ = _e583;
                    let _e584 = sa;
                    let _e586 = ca;
                    param_28 = vec3<f32>(-(_e584), _e586, 0f);
                    let _e588 = ax;
                    param_29 = _e588;
                    let _e589 = cb_1;
                    param_30 = _e589;
                    let _e590 = sb_1;
                    param_31 = _e590;
                    let _e591 = turn((&param_28), (&param_29), (&param_30), (&param_31));
                    a2_ = _e591;
                    param_32 = vec3<f32>(0f, 0f, 1f);
                    let _e592 = ax;
                    param_33 = _e592;
                    let _e593 = cb_1;
                    param_34 = _e593;
                    let _e594 = sb_1;
                    param_35 = _e594;
                    let _e595 = turn((&param_32), (&param_33), (&param_34), (&param_35));
                    nrm = _e595;
                    let _e596 = ray;
                    let _e597 = nrm;
                    den = dot(_e596, _e597);
                    let _e599 = den;
                    if (abs(_e599) < 0.00001f) {
                        continue;
                    }
                    let _e602 = tc;
                    let _e603 = eye;
                    let _e605 = nrm;
                    let _e607 = den;
                    lam = (dot((_e602 - _e603), _e605) / _e607);
                    let _e609 = lam;
                    let _e611 = lam;
                    let _e612 = z2_;
                    if ((_e609 <= 0f) || (_e611 >= _e612)) {
                        continue;
                    }
                    let _e615 = eye;
                    let _e616 = lam;
                    let _e617 = ray;
                    let _e620 = tc;
                    hit = ((_e615 + (_e617 * _e616)) - _e620);
                    let _e622 = hit;
                    let _e623 = a1_;
                    let _e625 = hit;
                    let _e626 = a2_;
                    l_1 = vec2<f32>(dot(_e622, _e623), dot(_e625, _e626));
                    let _e629 = size_2;
                    let _e631 = l_1;
                    box = ((_e629 * 0.5f) - abs(_e631));
                    let _e635 = box[0u];
                    let _e637 = box[1u];
                    let _e641 = tc[2u];
                    let _e645 = nrm[2u];
                    e = (((min(_e635, _e637) * 2f) / (2f - _e641)) * max(abs(_e645), 0.15f));
                    let _e649 = e;
                    let _e652 = u;
                    m = clamp((((_e649 / 0.003f) + 0.5f) + (0.5f * (1f - smoothstep(0f, 0.06f, _e652)))), 0f, 1f);
                    let _e658 = m;
                    if (_e658 <= 0f) {
                        continue;
                    }
                    let _e660 = den;
                    if (_e660 < 0f) {
                        let _e662 = nrm;
                        local_2 = _e662;
                    } else {
                        let _e663 = nrm;
                        local_2 = -(_e663);
                    }
                    let _e665 = local_2;
                    nf = _e665;
                    let _e666 = shadeAmt;
                    let _e668 = nf;
                    lit = (1f - ((0.6f * _e666) * (1f - clamp((dot(_e668, vec3<f32>(-0.32f, 0.4f, 0.86f)) / 0.86f), 0f, 1f))));
                    let _e675 = u;
                    lift = smoothstep(0f, 0.15f, _e675);
                    let _e677 = shadeAmt;
                    let _e678 = lift;
                    let _e680 = nf;
                    let _e685 = e;
                    let _e691 = lit;
                    lit = (_e691 + ((_e677 * _e678) * ((0.2f * pow(max(dot(_e680, vec3<f32>(-0.1659f, 0.2073f, 0.9641f)), 0f), 60f)) + (0.3f * (1f - smoothstep(0f, 0.003f, _e685))))));
                    let _e693 = den;
                    if (_e693 >= 0f) {
                        let _e695 = lit;
                        lit = (_e695 * 0.55f);
                    }
                    let _e697 = lam;
                    let _e698 = z1_;
                    if (_e697 < _e698) {
                        let _e700 = z1_;
                        z2_ = _e700;
                        let _e701 = g1_;
                        g2_ = _e701;
                        let _e702 = q1_;
                        q2_ = _e702;
                        let _e703 = m1_;
                        m2_ = _e703;
                        let _e704 = s1_;
                        s2_ = _e704;
                        let _e705 = lift1_;
                        lift2_ = _e705;
                        let _e706 = lam;
                        z1_ = _e706;
                        let _e707 = g_1;
                        g1_ = _e707;
                        let _e708 = h0_;
                        let _e709 = l_1;
                        q1_ = (_e708 + _e709);
                        let _e711 = m;
                        m1_ = _e711;
                        let _e712 = lit;
                        s1_ = _e712;
                        let _e713 = lift;
                        lift1_ = _e713;
                    } else {
                        let _e714 = lam;
                        z2_ = _e714;
                        let _e715 = g_1;
                        g2_ = _e715;
                        let _e716 = h0_;
                        let _e717 = l_1;
                        q2_ = (_e716 + _e717);
                        let _e719 = m;
                        m2_ = _e719;
                        let _e720 = lit;
                        s2_ = _e720;
                        let _e721 = lift;
                        lift2_ = _e721;
                    }
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e722 = j;
                    j = (_e722 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e724 = k_1;
            k_1 = (_e724 + 1i);
        }
    }
    shTo = 0f;
    sh1_ = 0f;
    sh2_ = 0f;
    let _e726 = shadeAmt;
    if (_e726 > 0f) {
        let _e728 = P;
        let _e729 = size_2;
        base = floor((_e728 / _e729));
        y = -1i;
        loop {
            let _e732 = y;
            if (_e732 <= 1i) {
                x = -1i;
                loop {
                    let _e734 = x;
                    if (_e734 <= 1i) {
                        let _e736 = base;
                        let _e737 = x;
                        let _e739 = y;
                        g_2 = (_e736 + vec2<f32>(f32(_e737), f32(_e739)));
                        let _e744 = g_2[0u];
                        let _e745 = (_e744 < 0f);
                        phi_990_ = _e745;
                        if !(_e745) {
                            let _e748 = g_2[1u];
                            phi_990_ = (_e748 < 0f);
                        }
                        let _e751 = phi_990_;
                        phi_999_ = _e751;
                        if !(_e751) {
                            let _e754 = g_2[0u];
                            let _e756 = grid[0u];
                            phi_999_ = (_e754 >= _e756);
                        }
                        let _e759 = phi_999_;
                        phi_1008_ = _e759;
                        if !(_e759) {
                            let _e762 = g_2[1u];
                            let _e764 = grid[1u];
                            phi_1008_ = (_e762 >= _e764);
                        }
                        let _e767 = phi_1008_;
                        if _e767 {
                            continue;
                        }
                        let _e768 = g_2;
                        let _e771 = size_2;
                        let _e773 = c_1;
                        far_2 = length((((_e768 + vec2(0.5f)) * _e771) - _e773));
                        let _e776 = far_2;
                        param_36 = _e776;
                        param_37 = 0f;
                        let _e777 = size_2;
                        param_38 = _e777;
                        let _e778 = dmax_1;
                        param_39 = _e778;
                        let _e779 = flight((&param_36), (&param_37), (&param_38), (&param_39));
                        if (_e779 <= 0f) {
                            continue;
                        }
                        let _e781 = g_2;
                        param_40 = _e781;
                        let _e782 = hash4((&param_40));
                        let _e783 = far_2;
                        param_41 = _e783;
                        param_42 = _e782.x;
                        let _e785 = size_2;
                        param_43 = _e785;
                        let _e786 = dmax_1;
                        param_44 = _e786;
                        let _e787 = flight((&param_41), (&param_42), (&param_43), (&param_44));
                        u_1 = _e787;
                        let _e788 = u_1;
                        z = (1.6f * _e788);
                        let _e790 = u_1;
                        let _e793 = size_2[1u];
                        let _e796 = size_2[1u];
                        let _e798 = z;
                        w = (smoothstep(0f, 0.03f, _e790) * (1f - smoothstep((0.1f * _e793), (0.7f * _e796), _e798)));
                        let _e802 = w;
                        if (_e802 <= 0f) {
                            continue;
                        }
                        let _e804 = P;
                        let _e805 = z;
                        let _e808 = g_2;
                        let _e811 = size_2;
                        let _e813 = g_2;
                        param_45 = _e813;
                        let _e814 = size_2;
                        param_46 = _e814;
                        let _e815 = c_1;
                        param_47 = _e815;
                        let _e816 = flyDir((&param_45), (&param_46), (&param_47));
                        let _e818 = u_1;
                        o = ((_e804 + (vec2<f32>(-0.37209302f, 0.4651163f) * _e805)) - (((_e808 + vec2(0.5f)) * _e811) + ((_e816 * 0.3f) * _e818)));
                        let _e822 = z;
                        blur = (0.004f + (0.25f * _e822));
                        let _e825 = size_2;
                        let _e827 = o;
                        let _e830 = blur;
                        sb_2 = (((_e825 * 0.5f) - abs(_e827)) + vec2((0.5f * _e830)));
                        let _e834 = blur;
                        let _e836 = sb_2[0u];
                        let _e838 = blur;
                        let _e840 = sb_2[1u];
                        let _e843 = w;
                        sh = ((smoothstep(0f, _e834, _e836) * smoothstep(0f, _e838, _e840)) * _e843);
                        let _e845 = shTo;
                        let _e846 = sh;
                        shTo = max(_e845, _e846);
                        let _e848 = g_2;
                        let _e849 = g1_;
                        if any((_e848 != _e849)) {
                            let _e852 = sh1_;
                            let _e853 = sh;
                            sh1_ = max(_e852, _e853);
                        }
                        let _e855 = g_2;
                        let _e856 = g2_;
                        if any((_e855 != _e856)) {
                            let _e859 = sh2_;
                            let _e860 = sh;
                            sh2_ = max(_e859, _e860);
                        }
                        continue;
                    } else {
                        break;
                    }
                    continuing {
                        let _e862 = x;
                        x = (_e862 + 1i);
                    }
                }
                continue;
            } else {
                break;
            }
            continuing {
                let _e864 = y;
                y = (_e864 + 1i);
            }
        }
    }
    let _e866 = shadeAmt;
    dark = (0.5f * _e866);
    let _e869 = uniforms.progress;
    settle = (1f - _e869);
    let _e871 = c_1;
    let _e872 = P;
    let _e873 = c_1;
    let _e875 = settle;
    let _e877 = settle;
    tq = (_e871 + ((_e872 - _e873) / vec2((1f + ((0.06f * _e875) * _e877)))));
    let _e883 = tq;
    let _e884 = aspect;
    param_48 = (_e883 / _e884);
    let _e886 = getToColor((&param_48));
    col = _e886;
    let _e887 = dark;
    let _e888 = shTo;
    let _e891 = shadeAmt;
    let _e894 = uniforms.progress;
    let _e900 = col;
    let _e902 = (_e900.xyz * ((1f - (_e887 * _e888)) * (1f - ((0.25f * _e891) * (1f - smoothstep(0.2f, 0.9f, _e894))))));
    col[0u] = _e902.x;
    col[1u] = _e902.y;
    col[2u] = _e902.z;
    let _e909 = m2_;
    if (_e909 > 0f) {
        let _e911 = q2_;
        let _e912 = aspect;
        param_49 = clamp((_e911 / _e912), vec2(0f), vec2(1f));
        let _e917 = getFromColor((&param_49));
        img = _e917;
        let _e918 = s2_;
        let _e919 = dark;
        let _e920 = sh2_;
        let _e923 = lift2_;
        let _e926 = img;
        let _e928 = (_e926.xyz * (_e918 * mix((1f - (_e919 * _e920)), 1f, _e923)));
        img[0u] = _e928.x;
        img[1u] = _e928.y;
        img[2u] = _e928.z;
        let _e935 = col;
        let _e936 = img;
        let _e937 = m2_;
        col = mix(_e935, _e936, vec4(_e937));
    }
    let _e940 = m1_;
    if (_e940 > 0f) {
        let _e942 = q1_;
        let _e943 = aspect;
        param_50 = clamp((_e942 / _e943), vec2(0f), vec2(1f));
        let _e948 = getFromColor((&param_50));
        img_1 = _e948;
        let _e949 = s1_;
        let _e950 = dark;
        let _e951 = sh1_;
        let _e954 = lift1_;
        let _e957 = img_1;
        let _e959 = (_e957.xyz * (_e949 * mix((1f - (_e950 * _e951)), 1f, _e954)));
        img_1[0u] = _e959.x;
        img_1[1u] = _e959.y;
        img_1[2u] = _e959.z;
        let _e966 = col;
        let _e967 = img_1;
        let _e968 = m1_;
        col = mix(_e966, _e967, vec4(_e968));
    }
    let _e971 = col;
    return _e971;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.rows = i32(round(params.rows));
    uniforms.center = vec2<f32>(params.center_x, params.center_y);
    uniforms.spin = params.spin;
    uniforms.shading = params.shading;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
