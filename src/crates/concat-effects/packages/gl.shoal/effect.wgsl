// Adapted from gl-transitions@3.7.0 (Shoal)
struct Params {
    rows: f32,
    shine: f32,
    startle: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    rows: f32,
    shine: f32,
    startle: f32,
}

var<private> uniforms: GlUniforms;


fn getToColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn pm(c: ptr<function, vec4<f32>>) -> vec4<f32> {
    let _e95 = (*c);
    let _e98 = (*c)[3u];
    let _e99 = (_e95.xyz * _e98);
    let _e101 = (*c)[3u];
    return vec4<f32>(_e99.x, _e99.y, _e99.z, _e101);
}

fn getFromColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn skin(at: ptr<function, vec4<f32>>, tone: ptr<function, f32>, flash: ptr<function, f32>, eye: ptr<function, vec2<f32>>, asp: ptr<function, vec2<f32>>) -> vec4<f32> {
    var u: vec2<f32>;
    var f: vec4<f32>;
    var param: vec2<f32>;
    var param_1: vec4<f32>;
    var param_2: vec2<f32>;
    var param_3: vec4<f32>;

    let _e105 = (*at);
    let _e107 = (*asp);
    u = ((_e105.xy / _e107) + vec2(0.5f));
    let _e111 = u;
    let _e112 = vec2(2f);
    u = (vec2(1f) - abs((vec2(1f) - (_e111 - (floor((_e111 / _e112)) * _e112)))));
    let _e123 = (*at)[2u];
    if (_e123 > 0f) {
        let _e125 = u;
        param = _e125;
        let _e126 = getFromColor((&param));
        param_1 = _e126;
        let _e127 = pm((&param_1));
        f = _e127;
    } else {
        let _e128 = u;
        param_2 = _e128;
        let _e129 = getToColor((&param_2));
        param_3 = _e129;
        let _e130 = pm((&param_3));
        f = _e130;
    }
    let _e131 = f;
    let _e133 = (*tone);
    let _e135 = (*flash);
    let _e137 = f[3u];
    let _e140 = ((_e131.xyz * _e133) + (vec3<f32>(0.9f, 0.97f, 1f) * (_e135 * _e137)));
    f[0u] = _e140.x;
    f[1u] = _e140.y;
    f[2u] = _e140.z;
    let _e147 = f;
    let _e150 = f[3u];
    let _e153 = (*eye)[0u];
    let _e155 = mix(_e147.xyz, (vec3<f32>(0.85f, 0.87f, 0.85f) * _e150), vec3(_e153));
    f[0u] = _e155.x;
    f[1u] = _e155.y;
    f[2u] = _e155.z;
    let _e162 = f;
    let _e165 = f[3u];
    let _e168 = (*eye)[1u];
    let _e170 = mix(_e162.xyz, (vec3<f32>(0.04f, 0.04f, 0.04f) * _e165), vec3(_e168));
    f[0u] = _e170.x;
    f[1u] = _e170.y;
    f[2u] = _e170.z;
    let _e177 = f;
    return _e177;
}

fn startAt(s: ptr<function, vec2<f32>>) -> f32 {
    let _e95 = (*s);
    return (0.3f + (0.22f * min(length(_e95), 1.2f)));
}

fn gl_hash(p: ptr<function, vec2<f32>>) -> vec2<f32> {
    var q: vec3<f32>;

    let _e96 = (*p);
    q = fract((_e96.xyx * vec3<f32>(0.1031f, 0.103f, 0.0973f)));
    let _e100 = q;
    let _e101 = q;
    let _e106 = q;
    q = (_e106 + vec3(dot(_e100, (_e101.yzx + vec3(33.33f)))));
    let _e109 = q;
    let _e111 = q;
    let _e114 = q;
    return fract(((_e109.xx + _e111.yz) * _e114.zy));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p_1: f32;
    var asp_1: vec2<f32>;
    var live: f32;
    var n: f32;
    var c0_: vec2<f32>;
    var P: vec2<f32>;
    var at1_: vec4<f32>;
    var at2_: vec4<f32>;
    var eye1_: vec2<f32>;
    var eye2_: vec2<f32>;
    var lit1_: vec2<f32>;
    var lit2_: vec2<f32>;
    var key1_: f32;
    var key2_: f32;
    var shadow: f32;
    var row0_: f32;
    var j: i32;
    var r: f32;
    var shift: f32;
    var col0_: f32;
    var i: i32;
    var id: vec2<f32>;
    var h: vec2<f32>;
    var param_4: vec2<f32>;
    var home: vec2<f32>;
    var start: f32;
    var param_5: vec2<f32>;
    var a: f32;
    var ca: f32;
    var face: f32;
    var dp: f32;
    var dart: f32;
    var off: vec2<f32>;
    var q_1: vec2<f32>;
    var x: f32;
    var y0_: f32;
    var body: f32;
    var tail: f32;
    var edge: f32;
    var fx: f32;
    var fin: f32;
    var local: f32;
    var m: f32;
    var y: f32;
    var tone_1: f32;
    var sc: vec2<f32>;
    var ring: f32;
    var gx: f32;
    var by: f32;
    var flash_1: f32;
    var ed: f32;
    var eye_1: vec2<f32>;
    var at_1: vec4<f32>;
    var key: f32;
    var turned: f32;
    var param_6: vec2<f32>;
    var c_1: vec4<f32>;
    var param_7: vec2<f32>;
    var param_8: vec4<f32>;
    var param_9: vec2<f32>;
    var param_10: vec4<f32>;
    var g: f32;
    var param_11: vec4<f32>;
    var param_12: f32;
    var param_13: f32;
    var param_14: vec2<f32>;
    var param_15: vec2<f32>;
    var param_16: vec4<f32>;
    var param_17: f32;
    var param_18: f32;
    var param_19: vec2<f32>;
    var param_20: vec2<f32>;
    var local_1: vec4<f32>;
    var phi_467_: bool;

    let _e169 = uniforms.progress;
    p_1 = _e169;
    let _e171 = uniforms.ratio;
    asp_1 = vec2<f32>(_e171, 1f);
    let _e173 = p_1;
    let _e175 = p_1;
    live = (smoothstep(0f, 0.2f, _e173) * (1f - smoothstep(0.78f, 1f, _e175)));
    let _e180 = uniforms.rows;
    let _e184 = uniforms.ratio;
    n = ((max(_e180, 2f) * 0.5f) * (1f + (1f / max(_e184, 1f))));
    let _e189 = (*uv_2);
    let _e192 = asp_1;
    c0_ = ((_e189 - vec2(0.5f)) * _e192);
    let _e194 = c0_;
    let _e195 = n;
    P = (_e194 * _e195);
    at1_ = vec4<f32>(0f, 0f, 0f, 0f);
    at2_ = vec4<f32>(0f, 0f, 0f, 0f);
    eye1_ = vec2<f32>(0f, 0f);
    eye2_ = vec2<f32>(0f, 0f);
    lit1_ = vec2<f32>(0f, 0f);
    lit2_ = vec2<f32>(0f, 0f);
    key1_ = -100f;
    key2_ = -100f;
    shadow = 0f;
    let _e198 = P[1u];
    row0_ = floor((_e198 / 0.64f));
    j = -3i;
    loop {
        let _e201 = j;
        if (_e201 <= 3i) {
            let _e203 = row0_;
            let _e204 = j;
            r = (_e203 - f32(_e204));
            let _e207 = r;
            shift = (0.95f * (_e207 - (floor((_e207 / 2f)) * 2f)));
            let _e214 = P[0u];
            let _e215 = shift;
            col0_ = floor(((_e214 - _e215) / 1.9f));
            i = -2i;
            loop {
                let _e219 = i;
                if (_e219 <= 2i) {
                    let _e221 = col0_;
                    let _e222 = i;
                    let _e225 = r;
                    id = vec2<f32>((_e221 + f32(_e222)), _e225);
                    let _e227 = id;
                    param_4 = (_e227 + vec2(57f));
                    let _e230 = gl_hash((&param_4));
                    h = _e230;
                    let _e232 = id[0u];
                    let _e235 = shift;
                    let _e237 = r;
                    let _e241 = h;
                    home = (vec2<f32>((((_e232 + 0.5f) * 1.9f) + _e235), ((_e237 + 0.5f) * 0.64f)) + ((_e241 - vec2(0.5f)) * vec2<f32>(0.5f, 0.2f)));
                    let _e246 = home;
                    let _e247 = n;
                    param_5 = ((_e246 / vec2(_e247)) - vec2<f32>(0.06f, -0.06f));
                    let _e251 = startAt((&param_5));
                    let _e253 = h[0u];
                    start = (_e251 + (0.16f * (_e253 - 0.5f)));
                    let _e257 = start;
                    let _e258 = start;
                    let _e260 = p_1;
                    a = smoothstep(_e257, (_e258 + 0.15f), _e260);
                    let _e262 = a;
                    ca = cos((3.1415927f * _e262));
                    let _e265 = ca;
                    face = select(1f, -1f, (_e265 < 0f));
                    let _e268 = p_1;
                    let _e269 = start;
                    dp = (((_e268 - _e269) - 0.06f) / 0.11f);
                    let _e274 = uniforms.startle;
                    let _e275 = dp;
                    let _e277 = dp;
                    dart = (_e274 * exp((-(_e275) * _e277)));
                    let _e281 = live;
                    let _e282 = ca;
                    let _e284 = dart;
                    let _e288 = p_1;
                    let _e291 = h[1u];
                    let _e297 = h[1u];
                    let _e300 = dart;
                    off = (vec2<f32>((-(_e282) * (0.12f + (0.55f * _e284))), ((0.1f * sin(((_e288 * 16f) + (_e291 * 6.28f)))) + (((_e297 - 0.5f) * 0.7f) * _e300))) * _e281);
                    let _e305 = P;
                    let _e306 = home;
                    let _e308 = off;
                    q_1 = ((_e305 - _e306) - _e308);
                    let _e310 = ca;
                    let _e314 = q_1[0u];
                    q_1[0u] = (_e314 / max(abs(_e310), 0.3f));
                    let _e318 = q_1[0u];
                    let _e320 = (abs(_e318) > 2.1f);
                    phi_467_ = _e320;
                    if !(_e320) {
                        let _e323 = q_1[1u];
                        phi_467_ = (abs(_e323) > 0.95f);
                    }
                    let _e327 = phi_467_;
                    if _e327 {
                        continue;
                    }
                    let _e329 = q_1[0u];
                    let _e330 = face;
                    x = (_e329 * _e330);
                    let _e333 = q_1[1u];
                    let _e334 = live;
                    let _e336 = x;
                    let _e338 = p_1;
                    let _e342 = h[0u];
                    let _e347 = x;
                    y0_ = (_e333 - (((_e334 * 0.1f) * sin((((_e336 * 2.2f) - (_e338 * 45f)) - (_e342 * 6.28f)))) * smoothstep(-1.2f, 1.2f, _e347)));
                    let _e351 = x;
                    let _e352 = x;
                    let _e359 = x;
                    body = ((0.52f * pow(max((1f - ((_e351 * _e352) / 1.69f)), 0f), 0.75f)) * (1f - (0.2f * _e359)));
                    let _e363 = x;
                    let _e366 = y0_;
                    let _e369 = y0_;
                    let _e373 = x;
                    tail = min((((_e363 - 0.8f) * 0.62f) - abs(_e366)), ((1.6f + (0.45f * abs(_e369))) - _e373));
                    let _e376 = body;
                    let _e377 = y0_;
                    let _e380 = x;
                    let _e382 = tail;
                    edge = max((_e376 - abs(_e377)), select(-1f, _e382, (_e380 > 0.8f)));
                    let _e385 = x;
                    fx = ((_e385 - 0.02f) / 0.6f);
                    let _e388 = y0_;
                    if (_e388 > 0f) {
                        let _e390 = body;
                        let _e391 = fx;
                        let _e392 = fx;
                        let _e397 = y0_;
                        local = ((_e390 + (0.11f * (1f - (_e391 * _e392)))) - _e397);
                    } else {
                        local = -1f;
                    }
                    let _e399 = local;
                    fin = _e399;
                    let _e400 = edge;
                    let _e401 = fin;
                    edge = max(_e400, _e401);
                    let _e403 = edge;
                    m = smoothstep(0f, 0.05f, _e403);
                    let _e405 = m;
                    if (_e405 <= 0f) {
                        let _e407 = shadow;
                        let _e408 = edge;
                        let _e413 = x;
                        shadow = max(_e407, ((0.35f * (1f - smoothstep(0f, 0.22f, -(_e408)))) * (1f - smoothstep(0.7f, 1.25f, abs(_e413)))));
                        continue;
                    }
                    let _e419 = y0_;
                    let _e420 = body;
                    y = (_e419 / max(_e420, 0.12f));
                    let _e423 = live;
                    let _e424 = y;
                    let _e426 = edge;
                    let _e432 = h[0u];
                    tone_1 = (1f + (_e423 * (((0.24f * _e424) - (0.42f * (1f - smoothstep(0f, 0.1f, _e426)))) + (0.16f * (_e432 - 0.5f)))));
                    let _e438 = x;
                    let _e440 = y0_;
                    sc = vec2<f32>((_e438 * 6f), (_e440 * 7f));
                    let _e444 = sc[1u];
                    let _e445 = floor(_e444);
                    let _e452 = sc[0u];
                    sc[0u] = (_e452 + (0.5f * (_e445 - (floor((_e445 / 2f)) * 2f))));
                    let _e455 = sc;
                    ring = abs((length((fract(_e455) - vec2<f32>(0.8f, 0.5f))) - 0.5f));
                    let _e461 = live;
                    let _e463 = ring;
                    let _e467 = y;
                    let _e471 = x;
                    let _e475 = tone_1;
                    tone_1 = (_e475 + ((((_e461 * 0.1f) * (0.5f - smoothstep(0.1f, 0.35f, _e463))) * step(abs(_e467), 0.9f)) * step(abs(_e471), 0.8f)));
                    let _e477 = x;
                    let _e479 = y;
                    let _e481 = y;
                    gx = ((_e477 + 0.62f) - ((0.25f * _e479) * _e481));
                    let _e484 = live;
                    let _e486 = gx;
                    let _e491 = y;
                    let _e496 = tone_1;
                    tone_1 = (_e496 * (1f - (((0.35f * _e484) * (1f - smoothstep(0f, 0.06f, abs(_e486)))) * step(abs(_e491), 0.75f))));
                    let _e498 = y;
                    let _e500 = ca;
                    by = (((_e498 - 0.15f) - (0.5f * _e500)) / 0.28f);
                    let _e505 = uniforms.shine;
                    let _e506 = live;
                    let _e508 = dart;
                    let _e512 = by;
                    let _e514 = by;
                    let _e518 = x;
                    flash_1 = (((((_e505 * _e506) * (0.12f + (0.8f * _e508))) * exp((-(_e512) * _e514))) * step(_e518, 0.85f)) * 0.55f);
                    let _e522 = x;
                    let _e524 = y0_;
                    ed = length(vec2<f32>((_e522 + 0.93f), (_e524 - 0.07f)));
                    let _e528 = live;
                    let _e529 = ed;
                    let _e533 = ed;
                    eye_1 = (vec2<f32>((0.75f * (1f - smoothstep(0.07f, 0.1f, _e529))), (1f - smoothstep(0.045f, 0.07f, _e533))) * _e528);
                    let _e538 = home;
                    let _e539 = q_1;
                    let _e541 = n;
                    let _e543 = ((_e538 + _e539) / vec2(_e541));
                    let _e544 = face;
                    let _e545 = m;
                    at_1 = vec4<f32>(_e543.x, _e543.y, _e544, _e545);
                    let _e549 = j;
                    let _e552 = x;
                    key = ((10f * f32(_e549)) - _e552);
                    let _e554 = key;
                    let _e555 = key1_;
                    if (_e554 > _e555) {
                        let _e557 = at1_;
                        at2_ = _e557;
                        let _e559 = lit1_[0u];
                        let _e560 = live;
                        let _e565 = lit1_[1u];
                        lit2_ = vec2<f32>((_e559 * (1f - (0.35f * _e560))), _e565);
                        let _e567 = eye1_;
                        eye2_ = _e567;
                        let _e568 = key1_;
                        key2_ = _e568;
                        let _e569 = at_1;
                        at1_ = _e569;
                        let _e570 = tone_1;
                        let _e571 = flash_1;
                        lit1_ = vec2<f32>(_e570, _e571);
                        let _e573 = eye_1;
                        eye1_ = _e573;
                        let _e574 = key;
                        key1_ = _e574;
                        shadow = 0f;
                    } else {
                        let _e575 = key;
                        let _e576 = key2_;
                        if (_e575 > _e576) {
                            let _e578 = at_1;
                            at2_ = _e578;
                            let _e579 = tone_1;
                            let _e580 = flash_1;
                            lit2_ = vec2<f32>(_e579, _e580);
                            let _e582 = eye_1;
                            eye2_ = _e582;
                            let _e583 = key;
                            key2_ = _e583;
                        }
                    }
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e584 = i;
                    i = (_e584 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e586 = j;
            j = (_e586 + 1i);
        }
    }
    let _e588 = p_1;
    let _e589 = c0_;
    param_6 = _e589;
    let _e590 = startAt((&param_6));
    turned = smoothstep(-0.1f, 0.18f, (_e588 - _e590));
    let _e593 = (*uv_2);
    param_7 = _e593;
    let _e594 = getFromColor((&param_7));
    param_8 = _e594;
    let _e595 = pm((&param_8));
    let _e596 = (*uv_2);
    param_9 = _e596;
    let _e597 = getToColor((&param_9));
    param_10 = _e597;
    let _e598 = pm((&param_10));
    let _e599 = turned;
    c_1 = mix(_e595, _e598, vec4(_e599));
    let _e602 = c_1;
    g = dot(_e602.xyz, vec3<f32>(0.3f, 0.6f, 0.1f));
    let _e605 = c_1;
    let _e607 = c_1;
    let _e610 = g;
    let _e616 = c_1[3u];
    let _e619 = live;
    let _e621 = mix(_e605.xyz, ((((_e607.xyz * 0.6f) + (vec3<f32>(0.35f, 0.7f, 0.8f) * (0.5f * _e610))) * 0.72f) + (vec3<f32>(0f, 0.04f, 0.07f) * _e616)), vec3(_e619));
    c_1[0u] = _e621.x;
    c_1[1u] = _e621.y;
    c_1[2u] = _e621.z;
    let _e629 = at2_[3u];
    if (_e629 > 0f) {
        let _e631 = c_1;
        let _e632 = at2_;
        param_11 = _e632;
        let _e634 = lit2_[0u];
        param_12 = _e634;
        let _e636 = lit2_[1u];
        param_13 = _e636;
        let _e637 = eye2_;
        param_14 = _e637;
        let _e638 = asp_1;
        param_15 = _e638;
        let _e639 = skin((&param_11), (&param_12), (&param_13), (&param_14), (&param_15));
        let _e641 = at2_[3u];
        c_1 = mix(_e631, _e639, vec4(_e641));
    }
    let _e645 = at1_[3u];
    if (_e645 > 0f) {
        let _e647 = c_1;
        let _e649 = lit1_[0u];
        let _e650 = shadow;
        let _e651 = live;
        let _e655 = at1_;
        param_16 = _e655;
        param_17 = (_e649 * (1f - (_e650 * _e651)));
        let _e657 = lit1_[1u];
        param_18 = _e657;
        let _e658 = eye1_;
        param_19 = _e658;
        let _e659 = asp_1;
        param_20 = _e659;
        let _e660 = skin((&param_16), (&param_17), (&param_18), (&param_19), (&param_20));
        let _e662 = at1_[3u];
        c_1 = mix(_e647, _e660, vec4(_e662));
    }
    let _e666 = c_1[3u];
    if (_e666 > 0f) {
        let _e668 = c_1;
        let _e671 = c_1[3u];
        let _e675 = min((_e668.xyz / vec3(_e671)), vec3(1f));
        let _e677 = c_1[3u];
        local_1 = vec4<f32>(_e675.x, _e675.y, _e675.z, _e677);
    } else {
        local_1 = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e682 = local_1;
    return _e682;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.rows = params.rows;
    uniforms.shine = params.shine;
    uniforms.startle = params.startle;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
