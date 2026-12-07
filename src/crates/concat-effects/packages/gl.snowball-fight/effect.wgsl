// Adapted from gl-transitions@3.7.0 (SnowballFight)
struct Params {
    rows: f32,
    wetness: f32,
    snow_color: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    rows: f32,
    wetness: f32,
    snowColor: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn sfOver(under: ptr<function, vec4<f32>>, rgb: ptr<function, vec3<f32>>, a: ptr<function, f32>) -> vec4<f32> {
    var alpha: f32;

    let _e97 = (*a);
    let _e99 = (*under)[3u];
    let _e100 = (*a);
    alpha = (_e97 + (_e99 * (1f - _e100)));
    let _e104 = (*rgb);
    let _e105 = (*a);
    let _e107 = (*under);
    let _e110 = (*under)[3u];
    let _e112 = (*a);
    let _e116 = alpha;
    let _e119 = (((_e104 * _e105) + ((_e107.xyz * _e110) * (1f - _e112))) / vec3(max(_e116, 0.0001f)));
    let _e120 = alpha;
    return vec4<f32>(_e119.x, _e119.y, _e119.z, _e120);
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

fn sfHash(p: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e95 = (*p);
    p3_ = fract((_e95.xyx * 0.1031f));
    let _e99 = p3_;
    let _e100 = p3_;
    let _e105 = p3_;
    p3_ = (_e105 + vec3(dot(_e99, (_e100.yzx + vec3(3.33f)))));
    let _e109 = p3_[0u];
    let _e111 = p3_[1u];
    let _e114 = p3_[2u];
    return fract(((_e109 + _e111) * _e114));
}

fn sfRing(t: ptr<function, f32>, n: ptr<function, f32>, seed: ptr<function, f32>) -> f32 {
    var x: f32;
    var i: f32;
    var f: f32;
    var param: vec2<f32>;
    var param_1: vec2<f32>;

    let _e101 = (*t);
    let _e102 = (*n);
    x = (_e101 * _e102);
    let _e104 = x;
    i = floor(_e104);
    let _e106 = x;
    let _e107 = i;
    f = (_e106 - _e107);
    let _e109 = f;
    let _e110 = f;
    let _e112 = f;
    f = ((_e109 * _e110) * (3f - (2f * _e112)));
    let _e116 = i;
    let _e117 = (*n);
    let _e122 = (*seed);
    param = vec2<f32>((_e116 - (floor((_e116 / _e117)) * _e117)), _e122);
    let _e124 = sfHash((&param));
    let _e125 = i;
    let _e126 = (_e125 + 1f);
    let _e127 = (*n);
    let _e132 = (*seed);
    param_1 = vec2<f32>((_e126 - (floor((_e126 / _e127)) * _e127)), _e132);
    let _e134 = sfHash((&param_1));
    let _e135 = f;
    return mix(_e124, _e134, _e135);
}

fn sfRadius(d: ptr<function, vec2<f32>>, seed_1: ptr<function, vec2<f32>>) -> f32 {
    var t_1: f32;
    var spike: f32;
    var param_2: f32;
    var param_3: f32;
    var param_4: f32;
    var param_5: f32;
    var param_6: f32;
    var param_7: f32;

    let _e104 = (*d)[1u];
    let _e106 = (*d)[0u];
    t_1 = ((atan2(_e104, (_e106 + 0.00001f)) / 6.2831855f) + 0.5f);
    let _e111 = t_1;
    param_2 = _e111;
    param_3 = 19f;
    let _e113 = (*seed_1)[1u];
    param_4 = _e113;
    let _e114 = sfRing((&param_2), (&param_3), (&param_4));
    spike = _e114;
    let _e115 = t_1;
    param_5 = _e115;
    param_6 = 5f;
    let _e117 = (*seed_1)[0u];
    param_7 = _e117;
    let _e118 = sfRing((&param_5), (&param_6), (&param_7));
    let _e121 = spike;
    let _e123 = spike;
    let _e125 = spike;
    return ((0.72f + (0.1f * _e118)) + (((0.32f * _e121) * _e123) * _e125));
}

fn sfNoise(p_1: ptr<function, vec2<f32>>) -> f32 {
    var i_1: vec2<f32>;
    var f_1: vec2<f32>;
    var param_8: vec2<f32>;
    var param_9: vec2<f32>;
    var param_10: vec2<f32>;
    var param_11: vec2<f32>;

    let _e100 = (*p_1);
    i_1 = floor(_e100);
    let _e102 = (*p_1);
    let _e103 = i_1;
    f_1 = (_e102 - _e103);
    let _e105 = f_1;
    let _e106 = f_1;
    let _e108 = f_1;
    f_1 = ((_e105 * _e106) * (vec2(3f) - (_e108 * 2f)));
    let _e113 = i_1;
    param_8 = _e113;
    let _e114 = sfHash((&param_8));
    let _e115 = i_1;
    param_9 = (_e115 + vec2<f32>(1f, 0f));
    let _e117 = sfHash((&param_9));
    let _e119 = f_1[0u];
    let _e121 = i_1;
    param_10 = (_e121 + vec2<f32>(0f, 1f));
    let _e123 = sfHash((&param_10));
    let _e124 = i_1;
    param_11 = (_e124 + vec2<f32>(1f, 1f));
    let _e126 = sfHash((&param_11));
    let _e128 = f_1[0u];
    let _e131 = f_1[1u];
    return mix(mix(_e114, _e117, _e119), mix(_e123, _e126, _e128), _e131);
}

fn sfHash4(p_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var q: vec4<f32>;

    let _e95 = (*p_2);
    q = fract((_e95.xyxy * vec4<f32>(0.1031f, 0.103f, 0.0973f, 0.1099f)));
    let _e99 = q;
    let _e100 = q;
    let _e105 = q;
    q = (_e105 + vec4(dot(_e99, (_e100.wzxy + vec4(3.33f)))));
    let _e108 = q;
    let _e110 = q;
    let _e113 = q;
    return fract(((_e108.xxyz + _e110.yzzw) * _e113.zywx));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var scale: f32;
    var px: f32;
    var q_1: vec2<f32>;
    var row: f32;
    var reveal: f32;
    var wet: f32;
    var snow: f32;
    var shade: f32;
    var shadow: f32;
    var puff: f32;
    var j: i32;
    var r: f32;
    var off: f32;
    var col: f32;
    var i_2: i32;
    var c: vec2<f32>;
    var h: vec4<f32>;
    var param_12: vec2<f32>;
    var s: f32;
    var center: vec2<f32>;
    var d_1: vec2<f32>;
    var seed_2: vec2<f32>;
    var f_2: f32;
    var e: f32;
    var br: f32;
    var bd: vec2<f32>;
    var bl: f32;
    var ball: f32;
    var n_1: vec3<f32>;
    var param_13: vec2<f32>;
    var fs: f32;
    var creep: f32;
    var drop: f32;
    var l: f32;
    var local: f32;
    var grow: f32;
    var rad: f32;
    var param_14: vec2<f32>;
    var param_15: vec2<f32>;
    var ring: f32;
    var halo: f32;
    var cloud: f32;
    var param_16: vec2<f32>;
    var pd: vec2<f32>;
    var pack: f32;
    var param_17: vec2<f32>;
    var param_18: vec2<f32>;
    var grain: f32;
    var param_19: vec2<f32>;
    var param_20: vec2<f32>;
    var a_1: f32;
    var dir: vec2<f32>;
    var rim: f32;
    var base: vec4<f32>;
    var param_21: vec2<f32>;
    var param_22: vec2<f32>;
    var w: f32;
    var param_23: vec4<f32>;
    var param_24: vec3<f32>;
    var param_25: f32;
    var param_26: vec4<f32>;
    var param_27: vec3<f32>;
    var param_28: f32;
    var phi_420_: bool;

    let _e158 = uniforms.rows;
    scale = (_e158 / 0.866f);
    let _e160 = scale;
    px = ((_e160 / 1080f) * 1.5f);
    let _e164 = (*uv_2)[0u];
    let _e166 = uniforms.ratio;
    let _e169 = (*uv_2)[1u];
    let _e171 = scale;
    let _e174 = uniforms.ratio;
    q_1 = ((vec2<f32>((_e164 * _e166), _e169) * _e171) / vec2(min(_e174, 1f)));
    let _e179 = q_1[1u];
    row = floor((_e179 / 0.866f));
    reveal = 0f;
    wet = 0f;
    snow = 0f;
    shade = 1f;
    shadow = 0f;
    puff = 0f;
    j = -1i;
    loop {
        let _e182 = j;
        if (_e182 <= 2i) {
            let _e184 = row;
            let _e185 = j;
            r = (_e184 + f32(_e185));
            let _e188 = r;
            off = (0.5f * (_e188 - (floor((_e188 / 2f)) * 2f)));
            let _e195 = q_1[0u];
            let _e196 = off;
            col = floor((_e195 - _e196));
            i_2 = -1i;
            loop {
                let _e199 = i_2;
                if (_e199 <= 1i) {
                    let _e201 = col;
                    let _e202 = i_2;
                    let _e205 = r;
                    c = vec2<f32>((_e201 + f32(_e202)), _e205);
                    let _e207 = c;
                    param_12 = (_e207 + vec2(17f));
                    let _e210 = sfHash4((&param_12));
                    h = _e210;
                    let _e212 = uniforms.progress;
                    let _e214 = h[0u];
                    s = (_e212 - (0.075f + (0.7f * _e214)));
                    let _e218 = s;
                    let _e219 = (_e218 < -0.07f);
                    phi_420_ = _e219;
                    if !(_e219) {
                        let _e221 = reveal;
                        let _e223 = s;
                        phi_420_ = ((_e221 >= 1f) && (_e223 > 0.22f));
                    }
                    let _e227 = phi_420_;
                    if _e227 {
                        continue;
                    }
                    let _e229 = c[0u];
                    let _e230 = off;
                    let _e233 = r;
                    let _e237 = h;
                    center = (vec2<f32>(((_e229 + _e230) + 0.5f), ((_e233 + 0.5f) * 0.866f)) + ((_e237.yz - vec2(0.5f)) * vec2<f32>(0.16f, 0.12f)));
                    let _e243 = q_1;
                    let _e244 = center;
                    d_1 = (_e243 - _e244);
                    let _e246 = c;
                    let _e248 = c;
                    let _e250 = vec2<f32>(dot(_e246, vec2<f32>(7f, 23f)), dot(_e248, vec2<f32>(19f, 5f)));
                    let _e251 = vec2(97f);
                    seed_2 = (_e250 - (floor((_e250 / _e251)) * _e251));
                    let _e256 = s;
                    if (_e256 < 0f) {
                        let _e258 = s;
                        f_2 = (1f - (_e258 / -0.07f));
                        let _e261 = f_2;
                        let _e263 = f_2;
                        e = (1f - ((1f - _e261) * (1f - _e263)));
                        let _e267 = e;
                        br = (0.3f * (1f + (0.9f * (1f - _e267))));
                        let _e272 = d_1;
                        let _e274 = h[3u];
                        let _e278 = e;
                        let _e282 = br;
                        bd = ((_e272 - (vec2<f32>(((_e274 - 0.5f) * 0.8f), -1.1f) * (1f - _e278))) / vec2(_e282));
                        let _e285 = bd;
                        bl = length(_e285);
                        let _e287 = f_2;
                        let _e289 = px;
                        let _e290 = br;
                        let _e292 = e;
                        let _e295 = bl;
                        ball = (smoothstep(0f, 0.15f, _e287) * (1f - smoothstep((1f - mix(0.6f, (_e289 / _e290), _e292)), 1f, _e295)));
                        let _e299 = shadow;
                        let _e300 = e;
                        let _e301 = e;
                        let _e303 = d_1;
                        let _e306 = br;
                        let _e307 = e;
                        shadow = max(_e299, ((_e300 * _e301) * (1f - smoothstep(0.3f, 1f, (length((_e303 - vec2<f32>(0.08f, -0.1f))) / (_e306 * (1f + (0.6f * (1f - _e307)))))))));
                        let _e317 = ball;
                        let _e318 = snow;
                        if (_e317 > _e318) {
                            let _e320 = ball;
                            snow = _e320;
                            let _e321 = bd;
                            let _e322 = bl;
                            let _e323 = bl;
                            n_1 = vec3<f32>(_e321.x, _e321.y, sqrt(max((1f - (_e322 * _e323)), 0f)));
                            let _e331 = n_1;
                            let _e336 = bd;
                            let _e338 = seed_2;
                            param_13 = ((_e336 * 4f) + _e338);
                            let _e340 = sfNoise((&param_13));
                            shade = ((0.72f + (0.28f * max(dot(_e331, vec3<f32>(-0.45f, 0.55f, 0.7f)), 0f))) + (0.06f * _e340));
                        }
                        continue;
                    }
                    let _e343 = s;
                    fs = max((_e343 - 0.07f), 0f);
                    let _e346 = s;
                    creep = (0.12f * smoothstep(0f, 0.07f, _e346));
                    let _e349 = creep;
                    let _e350 = fs;
                    let _e352 = fs;
                    drop = (_e349 + ((60f * _e350) * _e352));
                    let _e355 = d_1;
                    l = length(_e355);
                    let _e357 = l;
                    let _e358 = s;
                    if (_e358 < 0.15f) {
                        let _e360 = drop;
                        local = (0.12f + _e360);
                    } else {
                        local = 0f;
                    }
                    let _e362 = local;
                    if (_e357 > (1.15f + _e362)) {
                        continue;
                    }
                    let _e365 = s;
                    grow = mix(0.4f, 1f, sqrt(min((_e365 / 0.025f), 1f)));
                    let _e370 = d_1;
                    param_14 = _e370;
                    let _e371 = seed_2;
                    param_15 = _e371;
                    let _e372 = sfRadius((&param_14), (&param_15));
                    let _e373 = grow;
                    rad = (_e372 * _e373);
                    let _e375 = reveal;
                    let _e376 = px;
                    let _e378 = l;
                    let _e379 = rad;
                    reveal = max(_e375, (1f - smoothstep((-2f * _e376), 0f, (_e378 - _e379))));
                    let _e384 = wet;
                    let _e385 = l;
                    let _e386 = rad;
                    let _e390 = s;
                    wet = max(_e384, ((1f - smoothstep(-0.04f, 0.03f, (_e385 - _e386))) * (1f - smoothstep(0.11f, 0.22f, _e390))));
                    let _e395 = s;
                    if (_e395 < 0.12f) {
                        let _e397 = s;
                        ring = (_e397 / 0.12f);
                        let _e399 = l;
                        let _e400 = ring;
                        let _e405 = rad;
                        halo = ((_e399 / (1f + (0.35f * sqrt(_e400)))) - _e405);
                        let _e407 = ring;
                        let _e409 = halo;
                        let _e413 = l;
                        cloud = (((1f - _e407) * (1f - smoothstep(-0.3f, 0.05f, _e409))) * (1f - smoothstep(1f, 1.22f, _e413)));
                        let _e417 = cloud;
                        let _e418 = puff;
                        if (_e417 > _e418) {
                            let _e420 = puff;
                            let _e421 = cloud;
                            let _e422 = q_1;
                            let _e424 = seed_2;
                            param_16 = ((_e422 * 16f) + _e424);
                            let _e426 = sfNoise((&param_16));
                            puff = max(_e420, (_e421 * smoothstep(0.3f, 0.85f, _e426)));
                        }
                    }
                    let _e430 = s;
                    if (_e430 > 0.15f) {
                        continue;
                    }
                    let _e432 = d_1;
                    let _e433 = drop;
                    pd = (_e432 + vec2<f32>(0f, _e433));
                    let _e436 = pd;
                    let _e438 = pd;
                    param_17 = _e438;
                    let _e439 = seed_2;
                    param_18 = _e439;
                    let _e440 = sfRadius((&param_17), (&param_18));
                    let _e441 = grow;
                    pack = (length(_e436) - (_e440 * _e441));
                    let _e444 = pack;
                    if (_e444 < 0.11f) {
                        let _e446 = pd;
                        let _e448 = seed_2;
                        param_19 = ((_e446 * 5f) + _e448);
                        let _e450 = sfNoise((&param_19));
                        let _e452 = pd;
                        let _e454 = seed_2;
                        param_20 = ((_e452 * 14f) + _e454.yx);
                        let _e457 = sfNoise((&param_20));
                        grain = ((0.7f * _e450) + (0.3f * _e457));
                        let _e460 = s;
                        let _e463 = grain;
                        let _e467 = pack;
                        pack = (_e467 + ((0.26f * smoothstep(0.015f, 0.06f, _e460)) * (0.3f + (1.4f * _e463))));
                        let _e469 = shadow;
                        let _e470 = fs;
                        let _e473 = pack;
                        shadow = max(_e469, ((1f - (_e470 / 0.08f)) * (1f - smoothstep(-0.04f, 0.08f, (_e473 - 0.03f)))));
                        let _e479 = px;
                        let _e481 = px;
                        let _e482 = pack;
                        let _e485 = fs;
                        let _e489 = fs;
                        let _e492 = grain;
                        a_1 = ((1f - smoothstep(-(_e479), _e481, _e482)) * smoothstep((((_e485 / 0.08f) * 1.1f) - 0.03f), ((_e489 / 0.08f) * 1.1f), _e492));
                        let _e495 = a_1;
                        let _e496 = snow;
                        if (_e495 > _e496) {
                            let _e498 = a_1;
                            snow = _e498;
                            let _e499 = pd;
                            let _e500 = pd;
                            dir = (_e499 / vec2(max(length(_e500), 0.0001f)));
                            let _e505 = pack;
                            rim = (1f - smoothstep(0f, 0.25f, -(_e505)));
                            let _e509 = grain;
                            let _e512 = rim;
                            let _e513 = dir;
                            shade = ((0.94f + (0.06f * _e509)) - (_e512 * (0.1f + (0.1f * dot(_e513, vec2<f32>(0.7f, -0.7f))))));
                        }
                    }
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e519 = i_2;
                    i_2 = (_e519 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e521 = j;
            j = (_e521 + 1i);
        }
    }
    let _e523 = (*uv_2);
    param_21 = _e523;
    let _e524 = getFromColor((&param_21));
    let _e525 = (*uv_2);
    param_22 = _e525;
    let _e526 = getToColor((&param_22));
    let _e527 = reveal;
    base = mix(_e524, _e526, vec4(_e527));
    let _e531 = uniforms.wetness;
    let _e532 = wet;
    let _e534 = reveal;
    w = ((_e531 * _e532) * _e534);
    let _e536 = base;
    let _e538 = base;
    let _e540 = base;
    let _e544 = w;
    let _e548 = w;
    let _e551 = (mix(_e536.xyz, ((_e538.xyz * _e540.xyz) * 1.1f), vec3((0.3f * _e544))) * (1f - (0.16f * _e548)));
    base[0u] = _e551.x;
    base[1u] = _e551.y;
    base[2u] = _e551.z;
    let _e558 = shadow;
    let _e560 = snow;
    let _e564 = base;
    let _e566 = (_e564.xyz * (1f - ((0.3f * _e558) * (1f - _e560))));
    base[0u] = _e566.x;
    base[1u] = _e566.y;
    base[2u] = _e566.z;
    let _e573 = puff;
    let _e575 = snow;
    let _e580 = uniforms.snowColor[3u];
    let _e582 = base;
    param_23 = _e582;
    let _e584 = uniforms.snowColor;
    param_24 = _e584.xyz;
    param_25 = (((0.5f * _e573) * (1f - _e575)) * _e580);
    let _e586 = sfOver((&param_23), (&param_24), (&param_25));
    base = _e586;
    let _e588 = uniforms.snowColor;
    let _e590 = shade;
    let _e592 = snow;
    let _e595 = uniforms.snowColor[3u];
    let _e597 = base;
    param_26 = _e597;
    param_27 = (_e588.xyz * _e590);
    param_28 = (_e592 * _e595);
    let _e598 = sfOver((&param_26), (&param_27), (&param_28));
    return _e598;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.rows = params.rows;
    uniforms.wetness = params.wetness;
    uniforms.snowColor = params.snow_color;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
