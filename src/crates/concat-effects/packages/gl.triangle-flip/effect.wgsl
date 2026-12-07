// Adapted from gl-transitions@3.7.0 (TriangleFlip)
struct Params {
    rows: f32,
    center_x: f32,
    center_y: f32,
    stagger: f32,
    shading: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    rows: i32,
    center: vec2<f32>,
    stagger: f32,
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

fn mirror(v: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e62 = (*v);
    let _e63 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e62 - (floor((_e62 / _e63)) * _e63)))));
}

fn triDistSqueezed(p: ptr<function, vec2<f32>>, r: ptr<function, f32>, o: ptr<function, f32>, a: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>, k: ptr<function, f32>) -> f32 {
    var n0_: vec2<f32>;
    var n1_: vec2<f32>;
    var n2_: vec2<f32>;
    var d0_: f32;
    var d1_: f32;
    var d2_: f32;

    let _e73 = (*o);
    n0_ = vec2<f32>(0f, -(_e73));
    let _e76 = (*o);
    n1_ = (vec2<f32>(0.8660254f, 0.5f) * _e76);
    let _e78 = (*o);
    n2_ = (vec2<f32>(-0.8660254f, 0.5f) * _e78);
    let _e80 = (*r);
    let _e81 = (*p);
    let _e82 = n0_;
    let _e85 = (*k);
    let _e87 = n0_;
    let _e88 = (*a);
    let _e90 = (*k);
    let _e92 = n0_;
    let _e93 = (*b);
    d0_ = (((_e80 - dot(_e81, _e82)) * _e85) / length(vec2<f32>((dot(_e87, _e88) * _e90), dot(_e92, _e93))));
    let _e98 = (*r);
    let _e99 = (*p);
    let _e100 = n1_;
    let _e103 = (*k);
    let _e105 = n1_;
    let _e106 = (*a);
    let _e108 = (*k);
    let _e110 = n1_;
    let _e111 = (*b);
    d1_ = (((_e98 - dot(_e99, _e100)) * _e103) / length(vec2<f32>((dot(_e105, _e106) * _e108), dot(_e110, _e111))));
    let _e116 = (*r);
    let _e117 = (*p);
    let _e118 = n2_;
    let _e121 = (*k);
    let _e123 = n2_;
    let _e124 = (*a);
    let _e126 = (*k);
    let _e128 = n2_;
    let _e129 = (*b);
    d2_ = (((_e116 - dot(_e117, _e118)) * _e121) / length(vec2<f32>((dot(_e123, _e124) * _e126), dot(_e128, _e129))));
    let _e134 = d0_;
    let _e135 = d1_;
    let _e136 = d2_;
    return min(_e134, min(_e135, _e136));
}

fn easeInOut(t: ptr<function, f32>) -> f32 {
    let _e62 = (*t);
    let _e63 = (*t);
    let _e64 = (*t);
    let _e66 = (*t);
    return mix(_e62, ((_e63 * _e64) * (3f - (2f * _e66))), 0.75f);
}

fn aa(d: ptr<function, f32>, e: ptr<function, f32>) -> f32 {
    let _e63 = (*d);
    let _e64 = (*e);
    return clamp(((_e63 / max((2f * _e64), 0.000001f)) + 0.5f), 0f, 1f);
}

fn triDist(p_1: ptr<function, vec2<f32>>, r_1: ptr<function, f32>, o_1: ptr<function, f32>) -> f32 {
    var param: vec2<f32>;
    var param_1: f32;
    var param_2: f32;
    var param_3: vec2<f32>;
    var param_4: vec2<f32>;
    var param_5: f32;

    let _e70 = (*p_1);
    param = _e70;
    let _e71 = (*r_1);
    param_1 = _e71;
    let _e72 = (*o_1);
    param_2 = _e72;
    param_3 = vec2<f32>(1f, 0f);
    param_4 = vec2<f32>(0f, 1f);
    param_5 = 1f;
    let _e73 = triDistSqueezed((&param), (&param_1), (&param_2), (&param_3), (&param_4), (&param_5));
    return _e73;
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var frame: vec2<f32>;
    var pos: vec2<f32>;
    var h: f32;
    var side: f32;
    var inradius: f32;
    var e1_: vec2<f32>;
    var e2_: vec2<f32>;
    var lv: f32;
    var cell: vec2<f32>;
    var eye: f32;
    var origin: vec2<f32>;
    var farthest: vec2<f32>;
    var reach: f32;
    var st: f32;
    var sh: f32;
    var l: vec3<f32>;
    var hv: vec3<f32>;
    var a0_: vec2<f32>;
    var a1_: vec2<f32>;
    var a2_: vec2<f32>;
    var wFrom: f32;
    var wTo: f32;
    var hole: f32;
    var shadow: f32;
    var c1_: vec4<f32>;
    var c2_: vec4<f32>;
    var m1_: f32;
    var m2_: f32;
    var z1_: f32;
    var z2_: f32;
    var j: i32;
    var i: i32;
    var k_1: i32;
    var nc: vec2<f32>;
    var o_2: f32;
    var base: vec2<f32>;
    var ctr: vec2<f32>;
    var q: vec2<f32>;
    var toward: vec2<f32>;
    var dist: f32;
    var dir: vec2<f32>;
    var local: vec2<f32>;
    var delay: f32;
    var t_1: f32;
    var m: f32;
    var param_6: vec2<f32>;
    var param_7: f32;
    var param_8: f32;
    var param_9: f32;
    var param_10: f32;
    var a_1: vec2<f32>;
    var b_1: vec2<f32>;
    var ang: f32;
    var param_11: f32;
    var ca: f32;
    var sa: f32;
    var lift: f32;
    var mh: f32;
    var param_12: vec2<f32>;
    var param_13: f32;
    var param_14: f32;
    var param_15: f32;
    var param_16: f32;
    var k2_: f32;
    var sq: vec2<f32>;
    var sk: f32;
    var sp: vec2<f32>;
    var sd: f32;
    var param_17: vec2<f32>;
    var param_18: f32;
    var param_19: f32;
    var param_20: vec2<f32>;
    var param_21: vec2<f32>;
    var param_22: f32;
    var blur: f32;
    var qb: f32;
    var den: f32;
    var s: f32;
    var hz: f32;
    var alpha: f32;
    var beta: f32;
    var lp: vec2<f32>;
    var d_1: f32;
    var param_23: vec2<f32>;
    var param_24: f32;
    var param_25: f32;
    var param_26: vec2<f32>;
    var param_27: vec2<f32>;
    var param_28: f32;
    var m_1: f32;
    var param_29: f32;
    var param_30: f32;
    var front: bool;
    var col: vec4<f32>;
    var param_31: vec2<f32>;
    var param_32: vec2<f32>;
    var param_33: vec2<f32>;
    var param_34: vec2<f32>;
    var n: vec3<f32>;
    var lit: f32;
    var spec: f32;
    var color: vec4<f32>;
    var param_35: vec2<f32>;
    var param_36: vec2<f32>;

    let _e167 = uniforms.ratio;
    frame = vec2<f32>(_e167, 1f);
    let _e169 = (*uv_2);
    let _e170 = frame;
    pos = (_e169 * _e170);
    let _e173 = uniforms.rows;
    h = (1f / max(f32(_e173), 1f));
    let _e177 = h;
    side = ((2f * _e177) / 1.7320508f);
    let _e180 = side;
    inradius = (_e180 / 3.4641016f);
    let _e182 = side;
    e1_ = vec2<f32>(_e182, 0f);
    let _e184 = side;
    let _e186 = h;
    e2_ = vec2<f32>((0.5f * _e184), _e186);
    let _e189 = pos[1u];
    let _e190 = h;
    lv = (_e189 / _e190);
    let _e193 = pos[0u];
    let _e194 = side;
    let _e196 = lv;
    let _e199 = lv;
    cell = floor(vec2<f32>(((_e193 / _e194) - (0.5f * _e196)), _e199));
    let _e202 = side;
    eye = (3f * _e202);
    let _e205 = uniforms.center;
    let _e206 = frame;
    origin = (_e205 * _e206);
    let _e208 = origin;
    let _e209 = frame;
    let _e210 = origin;
    farthest = max(_e208, (_e209 - _e210));
    let _e213 = farthest;
    reach = max(length(_e213), 0.0001f);
    let _e217 = uniforms.stagger;
    st = clamp(_e217, 0f, 0.9f);
    let _e220 = uniforms.shading;
    sh = clamp(_e220, 0f, 1f);
    l = vec3<f32>(-0.39950094f, 0.44943854f, 0.7990019f);
    let _e222 = l;
    hv = normalize((_e222 + vec3<f32>(0f, 0f, 1f)));
    a0_ = vec2<f32>(0f, 1f);
    a1_ = vec2<f32>(0.8660254f, 0.5f);
    a2_ = vec2<f32>(-0.8660254f, 0.5f);
    wFrom = 0f;
    wTo = 0f;
    hole = 0f;
    shadow = 0f;
    c1_ = vec4<f32>(0f, 0f, 0f, 0f);
    c2_ = vec4<f32>(0f, 0f, 0f, 0f);
    m1_ = 0f;
    m2_ = 0f;
    z1_ = -1000000000f;
    z2_ = -1000000000f;
    j = -1i;
    loop {
        let _e225 = j;
        if (_e225 <= 1i) {
            i = -1i;
            loop {
                let _e227 = i;
                if (_e227 <= 1i) {
                    k_1 = 0i;
                    loop {
                        let _e229 = k_1;
                        if (_e229 < 2i) {
                            let _e231 = cell;
                            let _e232 = i;
                            let _e234 = j;
                            nc = (_e231 + vec2<f32>(f32(_e232), f32(_e234)));
                            let _e238 = k_1;
                            o_2 = select(-1f, 1f, (_e238 == 0i));
                            let _e242 = nc[0u];
                            let _e243 = e1_;
                            let _e246 = nc[1u];
                            let _e247 = e2_;
                            base = ((_e243 * _e242) + (_e247 * _e246));
                            let _e250 = base;
                            let _e251 = k_1;
                            let _e254 = e1_;
                            let _e255 = e2_;
                            ctr = (_e250 + (((_e254 + _e255) * select(2f, 1f, (_e251 == 0i))) / vec2(3f)));
                            let _e261 = pos;
                            let _e262 = ctr;
                            q = (_e261 - _e262);
                            let _e264 = ctr;
                            let _e265 = origin;
                            toward = (_e264 - _e265);
                            let _e267 = toward;
                            dist = length(_e267);
                            let _e269 = dist;
                            if (_e269 > 0.00001f) {
                                let _e271 = toward;
                                let _e272 = dist;
                                local = (_e271 / vec2(_e272));
                            } else {
                                local = vec2<f32>(1f, 0f);
                            }
                            let _e275 = local;
                            dir = _e275;
                            let _e276 = dist;
                            let _e277 = reach;
                            delay = clamp((_e276 / _e277), 0f, 1f);
                            let _e281 = uniforms.progress;
                            let _e282 = delay;
                            let _e283 = st;
                            let _e286 = st;
                            t_1 = clamp(((_e281 - (_e282 * _e283)) / (1f - _e286)), 0f, 1f);
                            let _e290 = t_1;
                            let _e292 = t_1;
                            if ((_e290 <= 0f) || (_e292 >= 1f)) {
                                let _e295 = q;
                                param_6 = _e295;
                                let _e296 = inradius;
                                param_7 = _e296;
                                let _e297 = o_2;
                                param_8 = _e297;
                                let _e298 = triDist((&param_6), (&param_7), (&param_8));
                                param_9 = _e298;
                                param_10 = 0.0012f;
                                let _e299 = aa((&param_9), (&param_10));
                                m = _e299;
                                let _e300 = t_1;
                                if (_e300 <= 0f) {
                                    let _e302 = m;
                                    let _e303 = wFrom;
                                    wFrom = (_e303 + _e302);
                                } else {
                                    let _e305 = m;
                                    let _e306 = wTo;
                                    wTo = (_e306 + _e305);
                                }
                                continue;
                            }
                            let _e308 = a0_;
                            a_1 = _e308;
                            let _e309 = a1_;
                            let _e310 = dir;
                            let _e313 = a_1;
                            let _e314 = dir;
                            if (abs(dot(_e309, _e310)) < abs(dot(_e313, _e314))) {
                                let _e318 = a1_;
                                a_1 = _e318;
                            }
                            let _e319 = a2_;
                            let _e320 = dir;
                            let _e323 = a_1;
                            let _e324 = dir;
                            if (abs(dot(_e319, _e320)) < abs(dot(_e323, _e324))) {
                                let _e328 = a2_;
                                a_1 = _e328;
                            }
                            let _e330 = a_1[1u];
                            let _e333 = a_1[0u];
                            b_1 = vec2<f32>(-(_e330), _e333);
                            let _e335 = b_1;
                            let _e336 = dir;
                            if (dot(_e335, _e336) > 0f) {
                                let _e339 = b_1;
                                b_1 = -(_e339);
                            }
                            let _e341 = t_1;
                            param_11 = _e341;
                            let _e342 = easeInOut((&param_11));
                            ang = (3.1415927f * _e342);
                            let _e344 = ang;
                            ca = cos(_e344);
                            let _e346 = ang;
                            sa = sin(_e346);
                            let _e348 = side;
                            let _e350 = sa;
                            lift = ((0.3f * _e348) * _e350);
                            let _e352 = q;
                            param_12 = _e352;
                            let _e353 = inradius;
                            param_13 = _e353;
                            let _e354 = o_2;
                            param_14 = _e354;
                            let _e355 = triDist((&param_12), (&param_13), (&param_14));
                            param_15 = _e355;
                            param_16 = 0.0012f;
                            let _e356 = aa((&param_15), (&param_16));
                            mh = _e356;
                            let _e357 = t_1;
                            k2_ = smoothstep(0f, 0.2f, _e357);
                            let _e359 = mh;
                            let _e360 = k2_;
                            let _e363 = wFrom;
                            wFrom = (_e363 + (_e359 * (1f - _e360)));
                            let _e365 = mh;
                            let _e366 = k2_;
                            let _e368 = wTo;
                            wTo = (_e368 + (_e365 * _e366));
                            let _e370 = hole;
                            let _e371 = mh;
                            let _e372 = sa;
                            hole = max(_e370, (_e371 * _e372));
                            let _e375 = q;
                            let _e376 = lift;
                            sq = (_e375 + (vec2<f32>(-0.5f, 0.5625f) * _e376));
                            let _e379 = ca;
                            sk = (0.3f + (0.7f * abs(_e379)));
                            let _e383 = sq;
                            let _e384 = a_1;
                            let _e386 = a_1;
                            let _e388 = sq;
                            let _e389 = b_1;
                            let _e391 = sk;
                            let _e393 = b_1;
                            sp = ((_e386 * dot(_e383, _e384)) + (_e393 * (dot(_e388, _e389) / _e391)));
                            let _e396 = sp;
                            param_17 = _e396;
                            let _e397 = inradius;
                            param_18 = _e397;
                            let _e398 = o_2;
                            param_19 = _e398;
                            let _e399 = a_1;
                            param_20 = _e399;
                            let _e400 = b_1;
                            param_21 = _e400;
                            let _e401 = sk;
                            param_22 = _e401;
                            let _e402 = triDistSqueezed((&param_17), (&param_18), (&param_19), (&param_20), (&param_21), (&param_22));
                            sd = _e402;
                            let _e403 = lift;
                            blur = (0.004f + (0.3f * _e403));
                            let _e406 = shadow;
                            let _e407 = sa;
                            let _e409 = blur;
                            let _e411 = blur;
                            let _e412 = sd;
                            shadow = max(_e406, ((0.5f * _e407) * (1f - smoothstep(-(_e409), _e411, -(_e412)))));
                            let _e418 = q;
                            let _e419 = b_1;
                            qb = dot(_e418, _e419);
                            let _e421 = eye;
                            let _e422 = ca;
                            let _e424 = sa;
                            let _e425 = qb;
                            den = ((_e421 * _e422) + (_e424 * _e425));
                            let _e428 = den;
                            if (abs(_e428) < 0.000001f) {
                                continue;
                            }
                            let _e431 = eye;
                            let _e432 = lift;
                            let _e434 = ca;
                            let _e436 = den;
                            s = (((_e431 - _e432) * _e434) / _e436);
                            let _e438 = s;
                            if (_e438 <= 0f) {
                                continue;
                            }
                            let _e440 = eye;
                            let _e441 = s;
                            hz = (_e440 * (1f - _e441));
                            let _e444 = s;
                            let _e445 = q;
                            let _e446 = a_1;
                            alpha = (_e444 * dot(_e445, _e446));
                            let _e449 = s;
                            let _e450 = qb;
                            let _e452 = ca;
                            let _e454 = hz;
                            let _e455 = lift;
                            let _e457 = sa;
                            beta = (((_e449 * _e450) * _e452) + ((_e454 - _e455) * _e457));
                            let _e460 = alpha;
                            let _e461 = a_1;
                            let _e463 = beta;
                            let _e464 = b_1;
                            lp = ((_e461 * _e460) + (_e464 * _e463));
                            let _e467 = ca;
                            let _e470 = lp;
                            param_23 = _e470;
                            let _e471 = inradius;
                            param_24 = _e471;
                            let _e472 = o_2;
                            param_25 = _e472;
                            let _e473 = a_1;
                            param_26 = _e473;
                            let _e474 = b_1;
                            param_27 = _e474;
                            param_28 = max(abs(_e467), 0.001f);
                            let _e475 = triDistSqueezed((&param_23), (&param_24), (&param_25), (&param_26), (&param_27), (&param_28));
                            let _e476 = s;
                            d_1 = (_e475 / _e476);
                            let _e478 = d_1;
                            param_29 = _e478;
                            param_30 = 0.0012f;
                            let _e479 = aa((&param_29), (&param_30));
                            m_1 = _e479;
                            let _e480 = m_1;
                            if (_e480 <= 0f) {
                                continue;
                            }
                            let _e482 = ca;
                            front = (_e482 > 0f);
                            let _e484 = front;
                            if _e484 {
                                let _e485 = ctr;
                                let _e486 = lp;
                                let _e488 = frame;
                                param_31 = ((_e485 + _e486) / _e488);
                                let _e490 = mirror((&param_31));
                                param_32 = _e490;
                                let _e491 = getFromColor((&param_32));
                                col = _e491;
                            } else {
                                let _e492 = ctr;
                                let _e493 = alpha;
                                let _e494 = a_1;
                                let _e497 = beta;
                                let _e498 = b_1;
                                let _e501 = frame;
                                param_33 = (((_e492 + (_e494 * _e493)) - (_e498 * _e497)) / _e501);
                                let _e503 = mirror((&param_33));
                                param_34 = _e503;
                                let _e504 = getToColor((&param_34));
                                col = _e504;
                            }
                            let _e505 = sa;
                            let _e507 = b_1;
                            let _e508 = (_e507 * -(_e505));
                            let _e509 = ca;
                            let _e513 = front;
                            n = (vec3<f32>(_e508.x, _e508.y, _e509) * select(-1f, 1f, _e513));
                            let _e516 = n;
                            let _e517 = l;
                            let _e520 = l[2u];
                            lit = (dot(_e516, _e517) / _e520);
                            let _e522 = sh;
                            let _e523 = lit;
                            let _e529 = sh;
                            let _e531 = lit;
                            let _e536 = col;
                            let _e538 = (_e536.xyz * ((1f - ((_e522 * (1f - clamp(_e523, 0f, 1f))) * 0.65f)) + ((_e529 * 0.15f) * max((_e531 - 1f), 0f))));
                            col[0u] = _e538.x;
                            col[1u] = _e538.y;
                            col[2u] = _e538.z;
                            let _e545 = n;
                            let _e546 = hv;
                            spec = pow(max(dot(_e545, _e546), 0f), 60f);
                            let _e550 = sh;
                            let _e551 = sa;
                            let _e553 = spec;
                            let _e555 = d_1;
                            let _e562 = col[3u];
                            let _e564 = col;
                            let _e567 = (_e564.xyz + vec3((((_e550 * _e551) * ((0.45f * _e553) + (0.15f * (1f - smoothstep(0f, 0.0036f, _e555))))) * _e562)));
                            col[0u] = _e567.x;
                            col[1u] = _e567.y;
                            col[2u] = _e567.z;
                            let _e574 = hz;
                            let _e575 = z1_;
                            if (_e574 > _e575) {
                                let _e577 = c1_;
                                c2_ = _e577;
                                let _e578 = m1_;
                                m2_ = _e578;
                                let _e579 = z1_;
                                z2_ = _e579;
                                let _e580 = col;
                                c1_ = _e580;
                                let _e581 = m_1;
                                m1_ = _e581;
                                let _e582 = hz;
                                z1_ = _e582;
                            } else {
                                let _e583 = hz;
                                let _e584 = z2_;
                                if (_e583 > _e584) {
                                    let _e586 = col;
                                    c2_ = _e586;
                                    let _e587 = m_1;
                                    m2_ = _e587;
                                    let _e588 = hz;
                                    z2_ = _e588;
                                }
                            }
                            continue;
                        } else {
                            break;
                        }
                        continuing {
                            let _e589 = k_1;
                            k_1 = (_e589 + 1i);
                        }
                    }
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e591 = i;
                    i = (_e591 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e593 = j;
            j = (_e593 + 1i);
        }
    }
    let _e595 = (*uv_2);
    param_35 = _e595;
    let _e596 = getFromColor((&param_35));
    let _e597 = (*uv_2);
    param_36 = _e597;
    let _e598 = getToColor((&param_36));
    let _e599 = wTo;
    let _e600 = wFrom;
    let _e601 = wTo;
    color = mix(_e596, _e598, vec4((_e599 / max((_e600 + _e601), 0.000001f))));
    let _e607 = sh;
    let _e608 = shadow;
    let _e609 = hole;
    let _e615 = color;
    let _e617 = (_e615.xyz * (1f - (_e607 * clamp(max(_e608, (0.8f * _e609)), 0f, 1f))));
    color[0u] = _e617.x;
    color[1u] = _e617.y;
    color[2u] = _e617.z;
    let _e624 = color;
    let _e625 = c2_;
    let _e626 = m2_;
    color = mix(_e624, _e625, vec4(_e626));
    let _e629 = color;
    let _e630 = c1_;
    let _e631 = m1_;
    color = mix(_e629, _e630, vec4(_e631));
    let _e634 = color;
    return _e634;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.rows = i32(round(params.rows));
    uniforms.center = vec2<f32>(params.center_x, params.center_y);
    uniforms.stagger = params.stagger;
    uniforms.shading = params.shading;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
