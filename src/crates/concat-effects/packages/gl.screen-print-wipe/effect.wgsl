// Adapted from gl-transitions@3.7.0 (ScreenPrintWipe)
struct Params {
    dots: f32,
    misregistration: f32,
    grit: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    dots: f32,
    misregistration: f32,
    grit: f32,
}

var<private> uniforms: GlUniforms;


fn inkColor(i: ptr<function, f32>) -> vec3<f32> {
    let _e105 = (*i);
    if (_e105 < 0.5f) {
        return vec3<f32>(1f, 0.84f, 0.05f);
    }
    let _e107 = (*i);
    if (_e107 < 1.5f) {
        return vec3<f32>(0.86f, 0.06f, 0.48f);
    }
    let _e109 = (*i);
    if (_e109 < 2.5f) {
        return vec3<f32>(0f, 0.58f, 0.86f);
    }
    return vec3<f32>(0.07f, 0.07f, 0.08f);
}

fn inkFilter(i_1: ptr<function, f32>) -> vec3<f32> {
    let _e105 = (*i_1);
    if (_e105 < 0.5f) {
        return vec3<f32>(1f, 1f, 0f);
    }
    let _e107 = (*i_1);
    if (_e107 < 1.5f) {
        return vec3<f32>(1f, 0f, 1f);
    }
    let _e109 = (*i_1);
    if (_e109 < 2.5f) {
        return vec3<f32>(0f, 1f, 1f);
    }
    return vec3<f32>(0f, 0f, 0f);
}

fn spHash(p: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e106 = (*p);
    p3_ = fract((_e106.xyx * 0.1031f));
    let _e110 = p3_;
    let _e111 = p3_;
    let _e116 = p3_;
    p3_ = (_e116 + vec3(dot(_e110, (_e111.yzx + vec3(33.33f)))));
    let _e120 = p3_[0u];
    let _e122 = p3_[1u];
    let _e125 = p3_[2u];
    return fract(((_e120 + _e122) * _e125));
}

fn spNoise(p_1: ptr<function, vec2<f32>>) -> f32 {
    var i_2: vec2<f32>;
    var f: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;

    let _e111 = (*p_1);
    i_2 = floor(_e111);
    let _e113 = (*p_1);
    f = fract(_e113);
    let _e115 = f;
    let _e116 = f;
    let _e118 = f;
    f = ((_e115 * _e116) * (vec2(3f) - (_e118 * 2f)));
    let _e123 = i_2;
    param = _e123;
    let _e124 = spHash((&param));
    let _e125 = i_2;
    param_1 = (_e125 + vec2<f32>(1f, 0f));
    let _e127 = spHash((&param_1));
    let _e129 = f[0u];
    let _e131 = i_2;
    param_2 = (_e131 + vec2<f32>(0f, 1f));
    let _e133 = spHash((&param_2));
    let _e134 = i_2;
    param_3 = (_e134 + vec2<f32>(1f, 1f));
    let _e136 = spHash((&param_3));
    let _e138 = f[0u];
    let _e141 = f[1u];
    return mix(mix(_e124, _e127, _e129), mix(_e133, _e136, _e138), _e141);
}

fn separation(c: ptr<function, vec3<f32>>, i_3: ptr<function, f32>) -> f32 {
    var k: f32;
    var channel: f32;
    var local: f32;
    var local_1: f32;

    let _e111 = (*c)[0u];
    let _e113 = (*c)[1u];
    let _e116 = (*c)[2u];
    k = (0.6f * (1f - max(max(_e111, _e113), _e116)));
    let _e120 = (*i_3);
    if (_e120 > 2.5f) {
        let _e122 = k;
        return _e122;
    }
    let _e123 = (*i_3);
    if (_e123 < 0.5f) {
        let _e126 = (*c)[2u];
        local = _e126;
    } else {
        let _e127 = (*i_3);
        if (_e127 < 1.5f) {
            let _e130 = (*c)[1u];
            local_1 = _e130;
        } else {
            let _e132 = (*c)[0u];
            local_1 = _e132;
        }
        let _e133 = local_1;
        local = _e133;
    }
    let _e134 = local;
    channel = _e134;
    let _e135 = channel;
    let _e137 = k;
    let _e139 = k;
    return clamp((((1f - _e135) - _e137) / (1f - _e139)), 0f, 1f);
}

fn spMirror(v: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e105 = (*v);
    let _e106 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e105 - (floor((_e105 / _e106)) * _e106)))));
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
    var aspect: vec2<f32>;
    var p_2: vec2<f32>;
    var settle: f32;
    var rough: f32;
    var cells: f32;
    var from_: vec4<f32>;
    var param_4: vec2<f32>;
    var to: vec4<f32>;
    var param_5: vec2<f32>;
    var col: vec3<f32>;
    var alpha: f32;
    var shade: f32;
    var tool: vec4<f32>;
    var n: i32;
    var i_4: f32;
    var t: f32;
    var dir: f32;
    var tilt: f32;
    var m: f32;
    var extent: f32;
    var e: f32;
    var front: f32;
    var u: f32;
    var v_1: f32;
    var cover: f32;
    var a: f32;
    var offset: vec2<f32>;
    var s: vec4<f32>;
    var param_6: vec2<f32>;
    var param_7: vec2<f32>;
    var amount: f32;
    var param_8: vec3<f32>;
    var param_9: f32;
    var streak: f32;
    var param_10: vec2<f32>;
    var speck: f32;
    var param_11: vec2<f32>;
    var ga: f32;
    var local_2: f32;
    var local_3: f32;
    var g: vec2<f32>;
    var cell: vec2<f32>;
    var spot: f32;
    var d: f32;
    var level: f32;
    var w: f32;
    var dotted: f32;
    var c_1: f32;
    var ink: vec3<f32>;
    var param_12: f32;
    var wet: f32;
    var printed: vec3<f32>;
    var us: f32;
    var bead: f32;
    var param_13: vec2<f32>;
    var bx: f32;
    var bz: f32;
    var beadMask: f32;
    var bc: vec3<f32>;
    var param_14: f32;
    var param_15: vec2<f32>;
    var param_16: vec2<f32>;
    var rubber: f32;
    var holder: f32;
    var hx: f32;
    var metal: vec3<f32>;
    var rc: vec3<f32>;

    let _e173 = uniforms.ratio;
    aspect = vec2<f32>(_e173, 1f);
    let _e175 = (*uv_2);
    let _e178 = aspect;
    p_2 = ((_e175 - vec2(0.5f)) * _e178);
    let _e181 = uniforms.progress;
    settle = smoothstep(0.8f, 1f, _e181);
    let _e184 = uniforms.grit;
    let _e186 = settle;
    rough = (clamp(_e184, 0f, 1f) * (1f - _e186));
    let _e190 = uniforms.dots;
    cells = max(_e190, 1f);
    let _e192 = (*uv_2);
    param_4 = _e192;
    let _e193 = getFromColor((&param_4));
    from_ = _e193;
    let _e194 = (*uv_2);
    param_5 = _e194;
    let _e195 = getToColor((&param_5));
    to = _e195;
    let _e196 = from_;
    col = _e196.xyz;
    let _e199 = from_[3u];
    alpha = _e199;
    shade = 1f;
    tool = vec4<f32>(0f, 0f, 0f, 0f);
    n = 0i;
    loop {
        let _e200 = n;
        if (_e200 < 4i) {
            let _e202 = n;
            i_4 = f32(_e202);
            let _e205 = uniforms.progress;
            let _e206 = i_4;
            t = clamp(((_e205 - ((_e206 * 0.8f) / 4f)) / 0.2f), 0f, 1f);
            let _e212 = t;
            if (_e212 <= 0f) {
                break;
            }
            let _e214 = i_4;
            dir = select(-1f, 1f, ((_e214 - (floor((_e214 / 2f)) * 2f)) < 0.5f));
            let _e221 = i_4;
            tilt = select(0.07f, 0.05f, ((_e221 - (floor((_e221 / 2f)) * 2f)) < 0.5f));
            let _e228 = dir;
            let _e230 = p_2[0u];
            let _e232 = tilt;
            let _e234 = p_2[1u];
            m = ((_e228 * _e230) + (_e232 * _e234));
            let _e238 = uniforms.ratio;
            let _e240 = tilt;
            extent = ((0.5f * _e238) + (0.5f * abs(_e240)));
            let _e244 = t;
            let _e245 = t;
            let _e246 = t;
            let _e248 = t;
            e = mix(_e244, ((_e245 * _e246) * (3f - (2f * _e248))), 0.55f);
            let _e253 = extent;
            let _e258 = extent;
            let _e262 = e;
            front = mix((((-(_e253) - 0.0345f) - 0.018f) - 0.02f), (((_e258 + 0.075f) + 0.018f) + 0.02f), _e262);
            let _e264 = front;
            let _e265 = m;
            u = (_e264 - _e265);
            let _e267 = dir;
            let _e269 = p_2[1u];
            let _e271 = tilt;
            let _e273 = p_2[0u];
            v_1 = ((_e267 * _e269) - (_e271 * _e273));
            let _e276 = u;
            cover = smoothstep(-0.0015f, 0.0015f, _e276);
            let _e278 = i_4;
            a = ((2.4f * _e278) + 0.7f);
            let _e282 = uniforms.misregistration;
            let _e283 = settle;
            let _e286 = a;
            let _e288 = a;
            let _e292 = i_4;
            let _e293 = (_e292 * 3f);
            offset = ((vec2<f32>(cos(_e286), sin(_e288)) * (_e282 * (1f - _e283))) * (0.6f + ((0.4f * (_e293 - (floor((_e293 / 4f)) * 4f))) / 3f)));
            let _e302 = (*uv_2);
            let _e303 = offset;
            let _e304 = aspect;
            param_6 = (_e302 + (_e303 / _e304));
            let _e307 = spMirror((&param_6));
            param_7 = _e307;
            let _e308 = getToColor((&param_7));
            s = _e308;
            let _e309 = s;
            param_8 = _e309.xyz;
            let _e311 = i_4;
            param_9 = _e311;
            let _e312 = separation((&param_8), (&param_9));
            amount = _e312;
            let _e313 = v_1;
            let _e315 = m;
            let _e317 = i_4;
            param_10 = vec2<f32>((_e313 * 90f), ((_e315 * 2f) + (_e317 * 13f)));
            let _e321 = spNoise((&param_10));
            streak = _e321;
            let _e322 = streak;
            streak = smoothstep(0.3f, 0.9f, _e322);
            let _e324 = p_2;
            let _e327 = i_4;
            param_11 = (floor((_e324 * 260f)) + vec2((_e327 * 17.3f)));
            let _e331 = spHash((&param_11));
            let _e332 = rough;
            speck = step(_e331, (0.07f * _e332));
            let _e335 = rough;
            let _e336 = streak;
            let _e338 = speck;
            let _e342 = amount;
            amount = (_e342 * (1f - (_e335 * ((0.3f * _e336) + _e338))));
            let _e344 = i_4;
            if (_e344 < 0.5f) {
                local_2 = 0f;
            } else {
                let _e346 = i_4;
                if (_e346 < 1.5f) {
                    local_3 = 75f;
                } else {
                    let _e348 = i_4;
                    local_3 = select(45f, 15f, (_e348 < 2.5f));
                }
                let _e351 = local_3;
                local_2 = _e351;
            }
            let _e352 = local_2;
            ga = radians(_e352);
            let _e354 = ga;
            let _e356 = ga;
            let _e358 = ga;
            let _e361 = ga;
            let _e366 = p_2;
            let _e368 = cells;
            g = ((mat2x2<f32>(vec2<f32>(cos(_e354), sin(_e356)), vec2<f32>(-(sin(_e358)), cos(_e361))) * _e366) * _e368);
            let _e370 = g;
            cell = (fract(_e370) * 6.2831855f);
            let _e374 = cell[0u];
            let _e377 = cell[1u];
            spot = (0.5f - (0.25f * (cos(_e374) + cos(_e377))));
            let _e382 = amount;
            d = (1f - (2f * _e382));
            let _e385 = d;
            let _e388 = d;
            level = (0.5f - ((0.5f * sign(_e385)) * pow(abs(_e388), 1.5f)));
            w = 0.16f;
            let _e393 = w;
            let _e395 = w;
            let _e396 = level;
            let _e397 = w;
            let _e401 = w;
            let _e403 = spot;
            dotted = smoothstep(-(_e393), _e395, (((_e396 * (1f + (2f * _e397))) - _e401) - _e403));
            let _e406 = dotted;
            let _e407 = amount;
            let _e408 = settle;
            let _e411 = s[3u];
            let _e412 = settle;
            c_1 = (mix(_e406, _e407, _e408) * mix(_e411, 1f, _e412));
            let _e415 = c_1;
            let _e416 = i_4;
            param_12 = _e416;
            let _e417 = inkFilter((&param_12));
            ink = (vec3(1f) - ((vec3(1f) - _e417) * _e415));
            let _e423 = t;
            let _e426 = u;
            let _e432 = cover;
            let _e434 = c_1;
            wet = ((((1f - smoothstep(0.75f, 1f, _e423)) * exp((-(max(_e426, 0f)) / 0.1f))) * _e432) * _e434);
            let _e436 = wet;
            let _e439 = ink;
            ink = (_e439 * (1f - (0.12f * _e436)));
            let _e441 = n;
            let _e443 = col;
            let _e446 = ink;
            let _e448 = wet;
            let _e450 = streak;
            printed = ((select(_e443, vec3<f32>(1f, 1f, 1f), vec3((_e441 == 0i))) * _e446) + vec3(((0.06f * _e448) * _e450)));
            let _e454 = col;
            let _e455 = printed;
            let _e456 = cover;
            col = mix(_e454, _e455, vec3(_e456));
            let _e459 = n;
            if (_e459 == 0i) {
                let _e462 = from_[3u];
                let _e464 = to[3u];
                let _e465 = cover;
                alpha = mix(_e462, _e464, _e465);
            }
            let _e467 = t;
            let _e469 = t;
            if ((_e467 > 0f) && (_e469 < 1f)) {
                let _e472 = u;
                let _e473 = dir;
                us = (_e472 + (_e473 * 0.018f));
                let _e476 = us;
                let _e479 = us;
                let _e484 = shade;
                shade = (_e484 * (1f - ((0.35f * smoothstep(-0.05f, -0.01f, _e476)) * (1f - smoothstep(0.055f, 0.095f, _e479)))));
                let _e486 = v_1;
                let _e488 = i_4;
                param_13 = vec2<f32>((_e486 * 7f), (_e488 * 5f));
                let _e491 = spNoise((&param_13));
                bead = (0.03f * (0.55f + (0.6f * _e491)));
                let _e495 = u;
                let _e496 = bead;
                let _e499 = bead;
                bx = clamp(((_e495 + (0.5f * _e496)) / (0.5f * _e499)), -1f, 1f);
                let _e503 = bx;
                let _e504 = bx;
                bz = sqrt((1f - (_e503 * _e504)));
                let _e508 = bead;
                let _e511 = bead;
                let _e514 = u;
                let _e516 = u;
                beadMask = (smoothstep((-(_e508) - 0.0015f), (-(_e511) + 0.0015f), _e514) * (1f - smoothstep(-0.0015f, 0.0015f, _e516)));
                let _e520 = i_4;
                param_14 = _e520;
                let _e521 = inkColor((&param_14));
                let _e522 = bz;
                let _e526 = v_1;
                let _e528 = u;
                param_15 = vec2<f32>((_e526 * 30f), (_e528 * 120f));
                let _e531 = spNoise((&param_15));
                bc = ((_e521 * (0.45f + (0.55f * _e522))) * (0.92f + (0.16f * _e531)));
                let _e535 = bz;
                let _e539 = v_1;
                let _e541 = i_4;
                param_16 = vec2<f32>((_e539 * 40f), _e541);
                let _e543 = spNoise((&param_16));
                let _e547 = bc;
                bc = (_e547 + vec3(((0.35f * pow(smoothstep(0.75f, 1f, _e535), 3f)) * (0.6f + (0.4f * _e543)))));
                let _e550 = u;
                let _e552 = u;
                rubber = (smoothstep(-0.0015f, 0.0015f, _e550) * (1f - smoothstep(0.0075f, 0.0105f, _e552)));
                let _e556 = u;
                let _e558 = u;
                holder = (smoothstep(0.0075f, 0.0105f, _e556) * (1f - smoothstep(0.0735f, 0.0765f, _e558)));
                let _e562 = u;
                hx = clamp(((((_e562 - 0.009f) / 0.066f) * 2f) - 1f), -1f, 1f);
                let _e568 = hx;
                let _e569 = hx;
                metal = (vec3<f32>(0.62f, 0.64f, 0.67f) * (0.55f + (0.45f * sqrt((1f - (_e568 * _e569))))));
                let _e576 = hx;
                let _e577 = dir;
                let _e584 = metal;
                metal = (_e584 + vec3((0.3f * (1f - smoothstep(0f, 0.15f, abs((_e576 + (0.35f * _e577))))))));
                let _e587 = hx;
                let _e592 = metal;
                metal = (_e592 * (1f - (0.5f * smoothstep(0.8f, 1f, abs(_e587)))));
                let _e594 = u;
                rc = (vec3<f32>(0.1f, 0.11f, 0.12f) + vec3((0.12f * (1f - smoothstep(0f, 0.004f, abs((_e594 - 0.0025f)))))));
                let _e602 = beadMask;
                let _e603 = bc;
                let _e605 = rubber;
                let _e606 = rc;
                let _e609 = holder;
                let _e610 = metal;
                let _e612 = (((_e603 * _e602) + (_e606 * _e605)) + (_e610 * _e609));
                let _e613 = beadMask;
                let _e614 = rubber;
                let _e616 = holder;
                tool = vec4<f32>(_e612.x, _e612.y, _e612.z, ((_e613 + _e614) + _e616));
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e622 = n;
            n = (_e622 + 1i);
        }
    }
    let _e624 = col;
    let _e625 = shade;
    let _e628 = tool[3u];
    let _e631 = tool;
    col = (((_e624 * _e625) * (1f - _e628)) + _e631.xyz);
    let _e634 = col;
    let _e635 = alpha;
    return vec4<f32>(_e634.x, _e634.y, _e634.z, _e635);
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.dots = params.dots;
    uniforms.misregistration = params.misregistration;
    uniforms.grit = params.grit;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
