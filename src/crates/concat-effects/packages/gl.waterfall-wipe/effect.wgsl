// Adapted from gl-transitions@3.7.0 (WaterfallWipe)
struct Params {
    columns: f32,
    stagger: f32,
    bounce: f32,
    shadow: f32,
    reverse: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    columns: i32,
    stagger: f32,
    bounce: f32,
    shadow: f32,
    reverse: i32,
}

var<private> uniforms: GlUniforms;


fn getToColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn mirror(v: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e45 = (*v);
    return (vec2(1f) - abs((vec2(1f) - abs(_e45))));
}

fn getFromColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn boxDist(p: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>) -> f32 {
    var d: vec2<f32>;

    let _e47 = (*p);
    let _e49 = (*b);
    d = (abs(_e47) - _e49);
    let _e51 = d;
    let _e56 = d[0u];
    let _e58 = d[1u];
    return (length(max(_e51, vec2(0f))) + min(max(_e56, _e58), 0f));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var nc: f32;
    var nr: f32;
    var cell: vec2<f32>;
    var x: vec2<f32>;
    var here: f32;
    var top: f32;
    var st: f32;
    var local: f32;
    var w: f32;
    var e: f32;
    var hTop: f32;
    var dn: f32;
    var u: f32;
    var d_1: f32;
    var k: f32;
    var z1_: f32;
    var z2_: f32;
    var m1_: f32;
    var m2_: f32;
    var a1_: f32;
    var a2_: f32;
    var shade: f32;
    var s1_: vec2<f32>;
    var s2_: vec2<f32>;
    var light: vec2<f32>;
    var i: i32;
    var c: f32;
    var order: f32;
    var local_1: f32;
    var t0_: f32;
    var local_2: f32;
    var floorY: f32;
    var j: i32;
    var r: f32;
    var slot: f32;
    var s: f32;
    var rh: f32;
    var land: f32;
    var y: f32;
    var air: f32;
    var b_1: f32;
    var z: f32;
    var cov: f32;
    var a: f32;
    var src: vec2<f32>;
    var inFrame: f32;
    var center: vec2<f32>;
    var sc: f32;
    var q: vec2<f32>;
    var blur: f32;
    var sd: f32;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var dist: f32;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var aa: f32;
    var local_3: f32;
    var lq: vec2<f32>;
    var bev: f32;
    var col: vec4<f32>;
    var param_4: vec2<f32>;
    var b_2: vec4<f32>;
    var param_5: vec2<f32>;
    var param_6: vec2<f32>;
    var b_3: vec4<f32>;
    var param_7: vec2<f32>;
    var param_8: vec2<f32>;
    var phi_423_: bool;
    var phi_436_: bool;
    var phi_447_: bool;

    let _e114 = uniforms.columns;
    nc = clamp(f32(_e114), 1f, 40f);
    let _e117 = nc;
    let _e119 = uniforms.ratio;
    nr = clamp(floor(((_e117 / _e119) + 0.5f)), 1f, 48f);
    let _e125 = uniforms.ratio;
    let _e126 = nc;
    let _e128 = nr;
    cell = vec2<f32>((_e125 / _e126), (1f / _e128));
    let _e131 = (*uv_2);
    let _e133 = uniforms.ratio;
    x = (_e131 * vec2<f32>(_e133, 1f));
    let _e137 = (*uv_2)[0u];
    let _e138 = nc;
    let _e141 = nc;
    here = clamp(floor((_e137 * _e138)), 0f, (_e141 - 1f));
    let _e145 = cell[1u];
    top = ((1f + (0.03f * _e145)) + 0.003f);
    let _e149 = nc;
    if (_e149 > 1f) {
        let _e152 = uniforms.stagger;
        local = clamp(_e152, 0f, 0.8f);
    } else {
        local = 0f;
    }
    let _e154 = local;
    st = _e154;
    w = 0.25f;
    let _e156 = uniforms.bounce;
    e = (0.2f * clamp(_e156, 0f, 1f));
    let _e159 = w;
    let _e160 = w;
    let _e162 = top;
    let _e164 = nr;
    let _e167 = cell[1u];
    hTop = sqrt((((_e159 * _e160) + _e162) - ((_e164 - 1f) * _e167)));
    let _e171 = w;
    let _e172 = w;
    let _e175 = cell[1u];
    let _e178 = w;
    dn = (1.15f * (sqrt(((_e171 * _e172) + _e175)) - _e178));
    let _e181 = st;
    let _e183 = dn;
    let _e184 = nr;
    let _e187 = hTop;
    let _e189 = w;
    let _e191 = e;
    let _e193 = hTop;
    u = ((1f - _e181) / (((((_e183 * (_e184 - 1f)) + _e187) - _e189) + ((2f * _e191) * _e193)) + 0.15f));
    let _e198 = dn;
    let _e199 = u;
    d_1 = (_e198 * _e199);
    let _e202 = uniforms.shadow;
    k = clamp(_e202, 0f, 1f);
    z1_ = -1f;
    z2_ = -1f;
    m1_ = 0f;
    m2_ = 0f;
    a1_ = 0f;
    a2_ = 0f;
    shade = 0f;
    s1_ = vec2<f32>(0f, 0f);
    s2_ = vec2<f32>(0f, 0f);
    let _e205 = cell[0u];
    let _e207 = cell[1u];
    light = (vec2<f32>(0.35f, -0.5f) * min(_e205, _e207));
    i = 0i;
    loop {
        let _e210 = i;
        if (_e210 < 3i) {
            let _e212 = here;
            let _e213 = i;
            c = ((_e212 + f32(_e213)) - 1f);
            let _e217 = c;
            let _e219 = c;
            let _e220 = nc;
            if ((_e217 < 0f) || (_e219 >= _e220)) {
                continue;
            }
            let _e224 = uniforms.reverse;
            if (_e224 != 0i) {
                let _e226 = nc;
                let _e228 = c;
                local_1 = ((_e226 - 1f) - _e228);
            } else {
                let _e230 = c;
                local_1 = _e230;
            }
            let _e231 = local_1;
            order = _e231;
            let _e232 = nc;
            if (_e232 > 1f) {
                let _e234 = st;
                let _e235 = order;
                let _e237 = nc;
                local_2 = ((_e234 * _e235) / (_e237 - 1f));
            } else {
                local_2 = 0f;
            }
            let _e240 = local_2;
            t0_ = _e240;
            floorY = 0f;
            j = 0i;
            loop {
                let _e241 = j;
                if (_e241 < 48i) {
                    let _e243 = j;
                    r = f32(_e243);
                    let _e245 = r;
                    let _e246 = nr;
                    if (_e245 >= _e246) {
                        break;
                    }
                    let _e248 = r;
                    let _e250 = cell[1u];
                    slot = (_e248 * _e250);
                    let _e253 = uniforms.progress;
                    let _e254 = t0_;
                    let _e256 = r;
                    let _e257 = d_1;
                    s = ((_e253 - _e254) - (_e256 * _e257));
                    let _e260 = s;
                    if (_e260 <= 0f) {
                        break;
                    }
                    let _e262 = w;
                    let _e263 = w;
                    let _e265 = top;
                    let _e267 = slot;
                    rh = sqrt((((_e262 * _e263) + _e265) - _e267));
                    let _e270 = u;
                    let _e271 = rh;
                    let _e272 = w;
                    land = (_e270 * (_e271 - _e272));
                    let _e275 = top;
                    y = _e275;
                    air = 1f;
                    let _e276 = s;
                    let _e277 = land;
                    if (_e276 > _e277) {
                        let _e279 = s;
                        let _e280 = land;
                        b_1 = (_e279 - _e280);
                        let _e282 = slot;
                        let _e283 = b_1;
                        let _e284 = e;
                        let _e286 = rh;
                        let _e288 = b_1;
                        let _e289 = u;
                        let _e293 = u;
                        y = (_e282 + max(0f, ((_e283 * (((2f * _e284) * _e286) - (_e288 / _e289))) / _e293)));
                        let _e297 = e;
                        let _e299 = rh;
                        let _e302 = u;
                        let _e304 = b_1;
                        air = (1f - smoothstep(0f, ((((2f * _e297) * _e299) + 0.15f) * _e302), _e304));
                    } else {
                        let _e307 = top;
                        let _e308 = s;
                        let _e309 = w;
                        let _e311 = s;
                        let _e312 = u;
                        let _e316 = u;
                        y = (_e307 - ((_e308 * ((2f * _e309) + (_e311 / _e312))) / _e316));
                    }
                    let _e319 = y;
                    let _e320 = floorY;
                    y = max(_e319, _e320);
                    let _e322 = y;
                    let _e324 = cell[1u];
                    floorY = (_e322 + _e324);
                    let _e326 = air;
                    let _e327 = (_e326 <= 0f);
                    phi_423_ = _e327;
                    if _e327 {
                        let _e328 = y;
                        let _e329 = slot;
                        let _e332 = cell[1u];
                        phi_423_ = ((_e328 - _e329) < (0.02f * _e332));
                    }
                    let _e336 = phi_423_;
                    if _e336 {
                        let _e337 = c;
                        let _e338 = here;
                        let _e339 = (_e337 != _e338);
                        phi_436_ = _e339;
                        if !(_e339) {
                            let _e342 = x[1u];
                            let _e343 = slot;
                            phi_436_ = (_e342 < _e343);
                        }
                        let _e346 = phi_436_;
                        phi_447_ = _e346;
                        if !(_e346) {
                            let _e349 = x[1u];
                            let _e350 = slot;
                            let _e352 = cell[1u];
                            phi_447_ = (_e349 >= (_e350 + _e352));
                        }
                        let _e356 = phi_447_;
                        let _e357 = z2_;
                        if (_e356 || (_e357 >= 0f)) {
                            continue;
                        }
                        z = 0f;
                        cov = 1f;
                        a = 0f;
                        let _e360 = (*uv_2);
                        src = _e360;
                    } else {
                        let _e361 = y;
                        let _e364 = cell[1u];
                        inFrame = clamp(((1f - _e361) / _e364), 0f, 1f);
                        let _e367 = c;
                        let _e370 = cell[0u];
                        let _e372 = y;
                        let _e374 = cell[1u];
                        center = vec2<f32>(((_e367 + 0.5f) * _e370), (_e372 + (0.5f * _e374)));
                        let _e378 = air;
                        sc = (1f + (0.06f * _e378));
                        let _e381 = x;
                        let _e382 = center;
                        let _e384 = sc;
                        q = ((_e381 - _e382) / vec2(_e384));
                        let _e387 = air;
                        let _e390 = cell[1u];
                        blur = (0.002f + ((0.3f * _e387) * _e390));
                        let _e393 = x;
                        let _e394 = center;
                        let _e396 = light;
                        let _e397 = air;
                        let _e400 = cell;
                        let _e402 = sc;
                        param = ((_e393 - _e394) - (_e396 * _e397));
                        param_1 = ((_e400 * 0.5f) * _e402);
                        let _e404 = boxDist((&param), (&param_1));
                        sd = _e404;
                        let _e405 = shade;
                        let _e406 = blur;
                        let _e408 = blur;
                        let _e409 = sd;
                        let _e412 = air;
                        let _e414 = inFrame;
                        shade = max(_e405, (((1f - smoothstep(-(_e406), _e408, _e409)) * _e412) * _e414));
                        let _e417 = cell;
                        let _e419 = q;
                        param_2 = _e419;
                        param_3 = (_e417 * 0.5f);
                        let _e420 = boxDist((&param_2), (&param_3));
                        let _e421 = sc;
                        dist = (_e420 * _e421);
                        let _e423 = air;
                        aa = (0.0015f * min((8f * _e423), 1f));
                        let _e427 = aa;
                        if (_e427 > 0f) {
                            let _e429 = dist;
                            let _e430 = aa;
                            local_3 = clamp((0.5f - (_e429 / _e430)), 0f, 1f);
                        } else {
                            let _e434 = dist;
                            local_3 = step(_e434, 0f);
                        }
                        let _e436 = local_3;
                        cov = _e436;
                        let _e437 = air;
                        let _e438 = r;
                        z = (_e437 + (0.001f * _e438));
                        let _e441 = cov;
                        let _e443 = z;
                        let _e444 = z2_;
                        if ((_e441 <= 0f) || (_e443 <= _e444)) {
                            continue;
                        }
                        let _e447 = c;
                        let _e448 = r;
                        let _e450 = cell;
                        let _e452 = q;
                        let _e454 = cell;
                        let _e458 = uniforms.ratio;
                        src = ((((vec2<f32>(_e447, _e448) * _e450) + _e452) + (_e454 * 0.5f)) / vec2<f32>(_e458, 1f));
                        let _e461 = q;
                        let _e462 = cell;
                        lq = (_e461 / (_e462 * 0.5f));
                        let _e465 = dist;
                        let _e468 = cell[0u];
                        let _e470 = cell[1u];
                        bev = (1f - smoothstep(0f, 0.12f, (-(_e465) / min(_e468, _e470))));
                        let _e475 = air;
                        let _e476 = bev;
                        let _e480 = lq[1u];
                        let _e482 = lq[0u];
                        a = (((_e475 * _e476) * 0.5f) * (_e480 - _e482));
                    }
                    let _e485 = z;
                    let _e486 = z1_;
                    if (_e485 > _e486) {
                        let _e488 = z1_;
                        z2_ = _e488;
                        let _e489 = m1_;
                        m2_ = _e489;
                        let _e490 = a1_;
                        a2_ = _e490;
                        let _e491 = s1_;
                        s2_ = _e491;
                        let _e492 = z;
                        z1_ = _e492;
                        let _e493 = cov;
                        m1_ = _e493;
                        let _e494 = a;
                        a1_ = _e494;
                        let _e495 = src;
                        s1_ = _e495;
                    } else {
                        let _e496 = z;
                        z2_ = _e496;
                        let _e497 = cov;
                        m2_ = _e497;
                        let _e498 = a;
                        a2_ = _e498;
                        let _e499 = src;
                        s2_ = _e499;
                    }
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e500 = j;
                    j = (_e500 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e502 = i;
            i = (_e502 + 1i);
        }
    }
    let _e504 = (*uv_2);
    param_4 = _e504;
    let _e505 = getFromColor((&param_4));
    col = _e505;
    let _e506 = k;
    let _e508 = shade;
    let _e511 = col;
    let _e513 = (_e511.xyz * (1f - ((0.6f * _e506) * _e508)));
    col[0u] = _e513.x;
    col[1u] = _e513.y;
    col[2u] = _e513.z;
    let _e520 = m2_;
    let _e522 = m1_;
    if ((_e520 > 0f) && (_e522 < 1f)) {
        let _e525 = s2_;
        param_5 = _e525;
        let _e526 = mirror((&param_5));
        param_6 = _e526;
        let _e527 = getToColor((&param_6));
        b_2 = _e527;
        let _e528 = b_2;
        let _e530 = k;
        let _e532 = a2_;
        let _e536 = k;
        let _e538 = shade;
        let _e540 = z2_;
        let _e547 = clamp(((_e528.xyz * (1f + ((0.6f * _e530) * _e532))) * (1f - (((0.6f * _e536) * _e538) * step(_e540, 0f)))), vec3(0f), vec3(1f));
        b_2[0u] = _e547.x;
        b_2[1u] = _e547.y;
        b_2[2u] = _e547.z;
        let _e554 = col;
        let _e555 = b_2;
        let _e556 = m2_;
        col = mix(_e554, _e555, vec4(_e556));
    }
    let _e559 = m1_;
    if (_e559 > 0f) {
        let _e561 = s1_;
        param_7 = _e561;
        let _e562 = mirror((&param_7));
        param_8 = _e562;
        let _e563 = getToColor((&param_8));
        b_3 = _e563;
        let _e564 = b_3;
        let _e566 = k;
        let _e568 = a1_;
        let _e572 = k;
        let _e574 = shade;
        let _e576 = z1_;
        let _e583 = clamp(((_e564.xyz * (1f + ((0.6f * _e566) * _e568))) * (1f - (((0.6f * _e572) * _e574) * step(_e576, 0f)))), vec3(0f), vec3(1f));
        b_3[0u] = _e583.x;
        b_3[1u] = _e583.y;
        b_3[2u] = _e583.z;
        let _e590 = col;
        let _e591 = b_3;
        let _e592 = m1_;
        col = mix(_e590, _e591, vec4(_e592));
    }
    let _e595 = col;
    return _e595;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.columns = i32(round(params.columns));
    uniforms.stagger = params.stagger;
    uniforms.bounce = params.bounce;
    uniforms.shadow = params.shadow;
    uniforms.reverse = select(0i, 1i, params.reverse >= 0.5);
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
