// Adapted from gl-transitions@3.7.0 (FlameJets)
struct Params {
    height: f32,
    shimmer: f32,
    flame: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    height: f32,
    shimmer: f32,
    flame: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn fireColor(k: ptr<function, f32>) -> vec3<f32> {
    var tip: vec3<f32>;
    var core: vec3<f32>;

    let _e78 = uniforms.flame;
    tip = (_e78.xyz * vec3<f32>(0.8f, 0.35f, 0.3f));
    let _e82 = uniforms.flame;
    core = mix(_e82.xyz, vec3<f32>(1f, 0.97f, 0.85f), vec3(0.9f));
    let _e86 = tip;
    let _e88 = uniforms.flame;
    let _e90 = (*k);
    let _e94 = core;
    let _e95 = (*k);
    return mix(mix(_e86, _e88.xyz, vec3(smoothstep(0.1f, 0.5f, _e90))), _e94, vec3(smoothstep(0.6f, 1f, _e95)));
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

fn mirror(v: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e75 = (*v);
    let _e76 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e75 - (floor((_e75 / _e76)) * _e76)))));
}

fn gl_hash(p: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e76 = (*p);
    p3_ = fract((_e76.xyx * 0.1031f));
    let _e80 = p3_;
    let _e81 = p3_;
    let _e86 = p3_;
    p3_ = (_e86 + vec3(dot(_e80, (_e81.yzx + vec3(33.33f)))));
    let _e90 = p3_[0u];
    let _e92 = p3_[1u];
    let _e95 = p3_[2u];
    return fract(((_e90 + _e92) * _e95));
}

fn noise(p_1: ptr<function, vec2<f32>>) -> f32 {
    var i: vec2<f32>;
    var f: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;

    let _e81 = (*p_1);
    i = floor(_e81);
    let _e83 = (*p_1);
    let _e84 = i;
    f = (_e83 - _e84);
    let _e86 = f;
    let _e87 = f;
    let _e89 = f;
    f = ((_e86 * _e87) * (vec2(3f) - (_e89 * 2f)));
    let _e94 = i;
    param = _e94;
    let _e95 = gl_hash((&param));
    let _e96 = i;
    param_1 = (_e96 + vec2<f32>(1f, 0f));
    let _e98 = gl_hash((&param_1));
    let _e100 = f[0u];
    let _e102 = i;
    param_2 = (_e102 + vec2<f32>(0f, 1f));
    let _e104 = gl_hash((&param_2));
    let _e105 = i;
    param_3 = (_e105 + vec2<f32>(1f, 1f));
    let _e107 = gl_hash((&param_3));
    let _e109 = f[0u];
    let _e112 = f[1u];
    return mix(mix(_e95, _e98, _e100), mix(_e104, _e107, _e109), _e112);
}

fn fbm(p_2: ptr<function, vec2<f32>>) -> f32 {
    var param_4: vec2<f32>;
    var param_5: vec2<f32>;
    var param_6: vec2<f32>;

    let _e78 = (*p_2);
    param_4 = _e78;
    let _e79 = noise((&param_4));
    let _e81 = (*p_2);
    param_5 = ((_e81 * 2.1f) + vec2(3.7f));
    let _e85 = noise((&param_5));
    let _e88 = (*p_2);
    param_6 = ((_e88 * 4.3f) + vec2(8.1f));
    let _e92 = noise((&param_6));
    return (((0.55f * _e79) + (0.3f * _e85)) + (0.15f * _e92));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var t: f32;
    var W: f32;
    var p_3: vec2<f32>;
    var gap: f32;
    var thin: f32;
    var n: f32;
    var param_7: vec2<f32>;
    var n2_: f32;
    var param_8: vec2<f32>;
    var n3_: f32;
    var param_9: vec2<f32>;
    var edge: f32;
    var param_10: vec2<f32>;
    var fire: f32;
    var reveal: f32;
    var rim: f32;
    var glow: f32;
    var i_1: f32;
    var k_1: f32;
    var a: f32;
    var x0_: f32;
    var dxw: f32;
    var top: f32;
    var bot: f32;
    var along: f32;
    var wdt: f32;
    var dx: f32;
    var d: f32;
    var span: f32;
    var on: f32;
    var die: f32;
    var plumeTop: f32;
    var spread: f32;
    var burnt: f32;
    var settle: f32;
    var live: f32;
    var off: vec2<f32>;
    var q: vec2<f32>;
    var param_11: vec2<f32>;
    var base: vec4<f32>;
    var param_12: vec2<f32>;
    var param_13: vec2<f32>;
    var c: vec3<f32>;
    var fa: f32;
    var fc: vec3<f32>;
    var param_14: f32;

    let _e122 = uniforms.progress;
    t = _e122;
    let _e124 = uniforms.ratio;
    W = _e124;
    let _e126 = (*uv_2)[0u];
    let _e127 = W;
    let _e130 = (*uv_2)[1u];
    p_3 = vec2<f32>((_e126 * _e127), _e130);
    let _e132 = W;
    gap = (_e132 / 6f);
    let _e134 = W;
    thin = clamp((_e134 / 1.6f), 0.45f, 1f);
    let _e138 = p_3[0u];
    let _e140 = thin;
    let _e143 = p_3[1u];
    let _e145 = t;
    param_7 = vec2<f32>(((_e138 * 5f) / _e140), ((_e143 * 2.5f) - (_e145 * 12f)));
    let _e149 = fbm((&param_7));
    n = _e149;
    let _e151 = p_3[0u];
    let _e153 = thin;
    let _e157 = p_3[1u];
    let _e159 = t;
    param_8 = vec2<f32>((((_e151 * 11f) / _e153) + 4f), ((_e157 * 5f) - (_e159 * 22f)));
    let _e163 = fbm((&param_8));
    n2_ = _e163;
    let _e165 = p_3[0u];
    let _e167 = thin;
    let _e170 = p_3[1u];
    let _e172 = t;
    param_9 = vec2<f32>(((_e165 * 24f) / _e167), ((_e170 * 12f) - (_e172 * 40f)));
    let _e176 = noise((&param_9));
    n3_ = _e176;
    let _e177 = p_3;
    let _e179 = t;
    param_10 = ((_e177 * 7f) - vec2<f32>(0f, (_e179 * 1.5f)));
    let _e183 = fbm((&param_10));
    edge = (_e183 - 0.5f);
    fire = 0f;
    reveal = 0f;
    rim = 0f;
    glow = 0f;
    i_1 = 0f;
    loop {
        let _e185 = i_1;
        if (_e185 < 6f) {
            let _e187 = i_1;
            k_1 = floor(abs((_e187 - 2.5f)));
            let _e191 = t;
            let _e193 = k_1;
            a = (((_e191 - 0.02f) - (_e193 * 0.2f)) / 0.55f);
            let _e197 = gap;
            let _e198 = i_1;
            x0_ = (_e197 * (_e198 + 0.5f));
            let _e202 = p_3[0u];
            let _e203 = x0_;
            dxw = (_e202 - _e203);
            let _e206 = uniforms.height;
            let _e207 = a;
            let _e210 = a;
            top = ((_e206 * smoothstep(0f, 0.2f, _e207)) + (0.8f * max((_e210 - 0.3f), 0f)));
            let _e215 = a;
            let _e219 = a;
            bot = (((3f * max((_e215 - 0.5f), 0f)) * max((_e219 - 0.5f), 0f)) - 0.02f);
            let _e225 = p_3[1u];
            let _e226 = bot;
            let _e228 = top;
            let _e229 = bot;
            along = clamp(((_e225 - _e226) / max((_e228 - _e229), 0.001f)), 0f, 1f);
            let _e234 = thin;
            let _e235 = along;
            let _e239 = a;
            let _e242 = along;
            wdt = (_e234 * ((0.02f + (0.13f * sqrt(_e235))) + ((0.05f * smoothstep(0.3f, 0.9f, _e239)) * _e242)));
            let _e246 = dxw;
            let _e247 = n;
            let _e250 = thin;
            let _e252 = along;
            let _e256 = wdt;
            let _e258 = n3_;
            dx = max(((abs((_e246 + ((((_e247 - 0.5f) * 0.25f) * _e250) * _e252))) / _e256) + ((_e258 - 0.5f) * 0.5f)), 0f);
            let _e263 = dx;
            let _e264 = dx;
            let _e267 = along;
            let _e271 = n2_;
            let _e274 = along;
            let _e277 = along;
            d = ((((1f - (_e263 * _e264)) * (1f - (0.5f * _e267))) + (((_e271 - 0.5f) * 1.2f) * _e274)) - (0.25f * _e277));
            let _e280 = bot;
            let _e282 = bot;
            let _e285 = p_3[1u];
            let _e287 = top;
            let _e289 = top;
            let _e292 = p_3[1u];
            let _e293 = n;
            span = (smoothstep((_e280 - 0.02f), (_e282 + 0.08f), _e285) * (1f - smoothstep((_e287 * 0.85f), (_e289 * 1.1f), (_e292 + ((_e293 - 0.5f) * 0.3f)))));
            let _e300 = a;
            on = smoothstep(0f, 0.05f, _e300);
            let _e302 = a;
            die = smoothstep(0.45f, 1f, _e302);
            let _e304 = die;
            let _e305 = die;
            let _e307 = n2_;
            let _e311 = d;
            d = (_e311 - ((_e304 * _e305) * (1.4f + (0.4f * _e307))));
            let _e313 = fire;
            let _e314 = d;
            let _e316 = span;
            let _e318 = on;
            let _e320 = along;
            let _e323 = dx;
            let _e328 = die;
            fire = max(_e313, ((((smoothstep(0f, 0.6f, _e314) * _e316) * _e318) * ((1.1f - (0.7f * _e320)) + (0.3f * (1f - _e323)))) * (1f - (0.5f * _e328))));
            let _e333 = top;
            let _e334 = a;
            let _e338 = a;
            plumeTop = ((_e333 + (0.3f * smoothstep(0.1f, 0.6f, _e334))) + (0.6f * max((_e338 - 0.4f), 0f)));
            let _e343 = gap;
            let _e345 = a;
            let _e351 = (*uv_2)[1u];
            spread = (((_e343 * 3.4f) * (0.03f + (0.5f * smoothstep(0.1f, 0.9f, _e345)))) * (0.55f + (0.9f * _e351)));
            let _e355 = dxw;
            let _e357 = spread;
            let _e359 = edge;
            burnt = (1f - smoothstep(0.75f, 1f, ((abs(_e355) / _e357) + (1.3f * _e359))));
            let _e364 = plumeTop;
            let _e366 = plumeTop;
            let _e368 = p_3[1u];
            let _e369 = edge;
            let _e374 = burnt;
            burnt = (_e374 * (1f - smoothstep((_e364 - 0.15f), _e366, (_e368 + (0.4f * _e369)))));
            let _e376 = a;
            let _e378 = burnt;
            burnt = (_e378 * smoothstep(0.03f, 0.15f, _e376));
            let _e380 = reveal;
            let _e381 = burnt;
            reveal = max(_e380, _e381);
            let _e383 = rim;
            let _e384 = burnt;
            let _e385 = burnt;
            let _e389 = a;
            rim = max(_e383, (((_e384 * (1f - _e385)) * 4f) * (1f - smoothstep(0.5f, 1.1f, _e389))));
            let _e394 = on;
            let _e395 = die;
            let _e398 = dxw;
            let _e400 = p_3[1u];
            let _e401 = top;
            let _e409 = thin;
            let _e413 = glow;
            glow = (_e413 + ((_e394 * (1f - _e395)) * exp(((-(length(vec2<f32>(_e398, max((_e400 - (_e401 * 0.6f)), 0f)))) * 3.5f) / _e409))));
            continue;
        } else {
            break;
        }
        continuing {
            let _e415 = i_1;
            i_1 = (_e415 + 1f);
        }
    }
    let _e417 = t;
    settle = smoothstep(0.88f, 1f, _e417);
    let _e419 = reveal;
    let _e420 = settle;
    reveal = max(_e419, _e420);
    let _e422 = settle;
    live = (1f - _e422);
    let _e425 = uniforms.shimmer;
    let _e426 = live;
    let _e428 = glow;
    let _e431 = rim;
    let _e435 = n2_;
    let _e437 = n;
    let _e441 = t;
    off = ((vec2<f32>((_e435 - 0.5f), (_e437 - 0.5f)) * ((_e425 * _e426) * ((0.003f * min(_e428, 1f)) + (0.016f * _e431)))) * smoothstep(0f, 0.08f, _e441));
    let _e444 = (*uv_2);
    let _e445 = off;
    param_11 = (_e444 + _e445);
    let _e447 = mirror((&param_11));
    q = _e447;
    let _e448 = q;
    param_12 = _e448;
    let _e449 = getFromColor((&param_12));
    let _e450 = q;
    param_13 = _e450;
    let _e451 = getToColor((&param_13));
    let _e452 = reveal;
    base = mix(_e449, _e451, vec4(_e452));
    let _e455 = base;
    let _e457 = glow;
    let _e459 = live;
    let _e462 = uniforms.flame;
    c = (_e455.xyz * (vec3(1f) + (_e462.xyz * ((0.3f * _e457) * _e459))));
    let _e468 = fire;
    let _e470 = live;
    let _e474 = uniforms.flame[3u];
    let _e477 = base[3u];
    fa = (((smoothstep(0f, 0.6f, _e468) * _e470) * _e474) * _e477);
    let _e479 = fire;
    let _e480 = n3_;
    param_14 = (_e479 * (0.55f + (0.6f * _e480)));
    let _e484 = fireColor((&param_14));
    fc = _e484;
    let _e485 = c;
    let _e486 = fa;
    let _e490 = fc;
    let _e491 = fa;
    c = ((_e485 * (1f - (0.6f * _e486))) + (_e490 * _e491));
    let _e494 = c;
    let _e497 = clamp(_e494, vec3(0f), vec3(1f));
    let _e499 = base[3u];
    return vec4<f32>(_e497.x, _e497.y, _e497.z, _e499);
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.height = params.height;
    uniforms.shimmer = params.shimmer;
    uniforms.flame = params.flame;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
