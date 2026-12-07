// Adapted from gl-transitions@3.7.0 (StickySplit)
struct Params {
    strings: f32,
    sag: f32,
    gloss: f32,
    seed: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    strings: f32,
    sag: f32,
    gloss: f32,
    seed: f32,
}

var<private> uniforms: GlUniforms;


fn getToColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn mirror(v: ptr<function, f32>) -> f32 {
    let _e73 = (*v);
    return (1f - abs((1f - abs(_e73))));
}

fn gl_hash(p: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e74 = (*p);
    p3_ = fract((_e74.xyx * 0.1031f));
    let _e78 = p3_;
    let _e79 = p3_;
    let _e84 = p3_;
    p3_ = (_e84 + vec3(dot(_e78, (_e79.yzx + vec3(33.33f)))));
    let _e88 = p3_[0u];
    let _e90 = p3_[1u];
    let _e93 = p3_[2u];
    return fract(((_e88 + _e90) * _e93));
}

fn getFromColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var q: vec2<f32>;
    var x0_: f32;
    var D: f32;
    var p_1: f32;
    var d: f32;
    var G: f32;
    var H: f32;
    var on: f32;
    var h: vec2<f32>;
    var local: vec2<f32>;
    var c: vec4<f32>;
    var param: vec2<f32>;
    var s: f32;
    var n: f32;
    var fade: f32;
    var best: f32;
    var bestN: f32;
    var bestW: f32;
    var bestOff: f32;
    var cov: f32;
    var shade: f32;
    var i: i32;
    var fi: f32;
    var o: vec2<f32>;
    var h1_: f32;
    var param_1: vec2<f32>;
    var h2_: f32;
    var param_2: vec2<f32>;
    var h3_: f32;
    var param_3: vec2<f32>;
    var h4_: f32;
    var param_4: vec2<f32>;
    var h5_: f32;
    var param_5: vec2<f32>;
    var h6_: f32;
    var param_6: vec2<f32>;
    var yL: f32;
    var st: f32;
    var yR: f32;
    var hang: f32;
    var ts: f32;
    var k: f32;
    var sb: f32;
    var side: f32;
    var a: f32;
    var aTip: f32;
    var lineY: f32;
    var yc: f32;
    var slope: f32;
    var dist: f32;
    var hw: f32;
    var m: f32;
    var fat: f32;
    var c_1: vec4<f32>;
    var param_7: f32;
    var param_8: vec2<f32>;
    var body: f32;
    var nn: f32;
    var g: f32;
    var inc: vec4<f32>;
    var param_9: vec2<f32>;
    var w: f32;

    let _e136 = (*uv_2)[0u];
    let _e138 = uniforms.ratio;
    let _e141 = (*uv_2)[1u];
    q = vec2<f32>((_e136 * _e138), _e141);
    let _e144 = uniforms.ratio;
    let _e147 = q[1u];
    let _e154 = q[1u];
    x0_ = (((0.5f * _e144) + (0.012f * sin(((_e147 * 7f) + 1f)))) + (0.006f * sin(((_e154 * 19f) + 2f))));
    let _e161 = uniforms.ratio;
    D = ((0.5f * _e161) + 0.06f);
    let _e165 = uniforms.progress;
    p_1 = _e165;
    let _e166 = D;
    let _e167 = p_1;
    let _e169 = p_1;
    let _e171 = p_1;
    d = ((_e166 * _e167) * (0.45f + ((0.55f * _e169) * _e171)));
    let _e175 = d;
    let _e176 = D;
    G = (_e175 / _e176);
    let _e179 = q[0u];
    let _e180 = x0_;
    let _e182 = d;
    let _e184 = x0_;
    let _e185 = d;
    let _e188 = q[0u];
    H = min(((_e179 - _e180) + _e182), ((_e184 + _e185) - _e188));
    let _e191 = G;
    on = smoothstep(0f, 0.03f, _e191);
    let _e193 = H;
    if (_e193 < 0f) {
        let _e196 = q[0u];
        let _e197 = x0_;
        if (_e196 < _e197) {
            let _e199 = q;
            let _e200 = d;
            local = (_e199 + vec2<f32>(_e200, 0f));
        } else {
            let _e203 = q;
            let _e204 = d;
            local = (_e203 - vec2<f32>(_e204, 0f));
        }
        let _e207 = local;
        h = _e207;
        let _e209 = h[0u];
        let _e211 = uniforms.ratio;
        let _e214 = h[1u];
        param = vec2<f32>((_e209 / _e211), _e214);
        let _e216 = getFromColor((&param));
        c = _e216;
        let _e218 = uniforms.gloss;
        let _e220 = on;
        let _e222 = H;
        let _e228 = c;
        let _e230 = (_e228.xyz * (1f - (((0.2f * _e218) * _e220) * (1f - smoothstep(0f, 0.015f, -(_e222))))));
        c[0u] = _e230.x;
        c[1u] = _e230.y;
        c[2u] = _e230.z;
        let _e237 = c;
        return _e237;
    }
    let _e239 = q[0u];
    let _e240 = x0_;
    let _e242 = d;
    s = clamp(((_e239 - _e240) / max(_e242, 0.00001f)), -1f, 1f);
    let _e247 = uniforms.strings;
    n = max(_e247, 1f);
    let _e249 = p_1;
    fade = (1f - smoothstep(0.85f, 0.98f, _e249));
    best = -1f;
    bestN = 0f;
    bestW = 1f;
    bestOff = 0f;
    cov = 0f;
    shade = 0f;
    i = 0i;
    loop {
        let _e252 = i;
        if (_e252 < 32i) {
            let _e254 = i;
            fi = f32(_e254);
            let _e256 = fi;
            let _e257 = n;
            if (_e256 >= _e257) {
                break;
            }
            let _e259 = fi;
            let _e261 = uniforms.seed;
            o = vec2<f32>(_e259, (7.3f * _e261));
            let _e264 = o;
            param_1 = (_e264 + vec2(1.7f));
            let _e267 = gl_hash((&param_1));
            h1_ = _e267;
            let _e268 = o;
            param_2 = (_e268 + vec2(2.9f));
            let _e271 = gl_hash((&param_2));
            h2_ = _e271;
            let _e272 = o;
            param_3 = (_e272 + vec2(4.1f));
            let _e275 = gl_hash((&param_3));
            h3_ = _e275;
            let _e276 = o;
            param_4 = (_e276 + vec2(5.3f));
            let _e279 = gl_hash((&param_4));
            h4_ = _e279;
            let _e280 = o;
            param_5 = (_e280 + vec2(6.7f));
            let _e283 = gl_hash((&param_5));
            h5_ = _e283;
            let _e284 = o;
            param_6 = (_e284 + vec2(8.3f));
            let _e287 = gl_hash((&param_6));
            h6_ = _e287;
            let _e288 = fi;
            let _e290 = h1_;
            let _e294 = n;
            yL = (((_e288 + 0.5f) + (0.9f * (_e290 - 0.5f))) / _e294);
            let _e296 = h3_;
            let _e299 = h5_;
            let _e302 = p_1;
            st = smoothstep((0.12f + (0.1f * _e296)), (0.4f + (0.12f * _e299)), _e302);
            let _e304 = yL;
            let _e305 = h2_;
            let _e308 = n;
            let _e310 = st;
            yR = (_e304 + ((((_e305 - 0.5f) * 3.5f) / _e308) * _e310));
            let _e314 = uniforms.sag;
            let _e315 = h3_;
            let _e317 = h3_;
            let _e322 = G;
            hang = (((_e314 * (0.1f + ((0.9f * _e315) * _e317))) * 0.45f) * _e322);
            let _e324 = h4_;
            let _e327 = h6_;
            ts = ((0.45f + (0.2f * _e324)) + (0.2f * _e327));
            let _e330 = ts;
            let _e331 = ts;
            let _e333 = p_1;
            k = smoothstep(_e330, (_e331 + 0.05f), _e333);
            let _e335 = h5_;
            sb = (0.7f * (_e335 - 0.5f));
            let _e338 = s;
            let _e339 = sb;
            side = select(1f, -1f, (_e338 < _e339));
            let _e342 = side;
            let _e343 = s;
            let _e346 = d;
            a = ((1f - (_e342 * _e343)) * _e346);
            let _e348 = side;
            let _e349 = sb;
            let _e352 = d;
            let _e354 = h1_;
            let _e357 = k;
            aTip = mix(((1f - (_e348 * _e349)) * _e352), (0.035f + (0.03f * _e354)), _e357);
            let _e359 = yL;
            let _e360 = yR;
            let _e361 = s;
            lineY = mix(_e359, _e360, ((0.5f * _e361) + 0.5f));
            let _e365 = lineY;
            let _e366 = hang;
            let _e367 = s;
            let _e368 = s;
            let _e372 = k;
            let _e376 = k;
            let _e378 = uniforms.sag;
            let _e381 = a;
            let _e383 = a;
            yc = ((_e365 - ((_e366 * (1f - (_e367 * _e368))) * (1f - _e372))) - ((((_e376 * _e378) * 1.5f) * _e381) * _e383));
            let _e386 = yR;
            let _e387 = yL;
            let _e390 = hang;
            let _e392 = s;
            let _e394 = k;
            let _e398 = d;
            let _e401 = k;
            let _e404 = uniforms.sag;
            let _e406 = a;
            let _e408 = side;
            slope = ((((0.5f * (_e386 - _e387)) + (((2f * _e390) * _e392) * (1f - _e394))) / max(_e398, 0.0001f)) + ((((3f * _e401) * _e404) * _e406) * _e408));
            let _e412 = q[1u];
            let _e413 = yc;
            let _e416 = slope;
            let _e417 = slope;
            dist = (abs((_e412 - _e413)) / sqrt((1f + (_e416 * _e417))));
            let _e422 = n;
            let _e424 = h6_;
            let _e425 = h6_;
            let _e429 = d;
            let _e432 = st;
            hw = mix((0.9f / _e422), ((mix(0.008f, 0.03f, (_e424 * _e425)) * 0.35f) / (0.35f + _e429)), _e432);
            let _e434 = s;
            let _e436 = s;
            let _e439 = st;
            let _e441 = s;
            let _e442 = h2_;
            let _e446 = h4_;
            let _e453 = hw;
            hw = (_e453 * (mix(1f, (0.6f + ((0.4f * _e434) * _e436)), _e439) * (0.8f + (0.4f * sin(((_e441 * (4f + (5f * _e442))) + (6.28f * _e446)))))));
            let _e455 = ts;
            let _e457 = ts;
            let _e458 = p_1;
            let _e461 = s;
            let _e462 = sb;
            let _e465 = s;
            let _e466 = sb;
            let _e473 = hw;
            hw = (_e473 * (1f - ((0.7f * smoothstep((_e455 - 0.08f), _e457, _e458)) * exp(((-((_e461 - _e462)) * (_e465 - _e466)) * 30f)))));
            let _e475 = n;
            let _e477 = s;
            let _e481 = d;
            let _e486 = hw;
            hw = (_e486 + ((0.6f / _e475) * exp(((-((1f - abs(_e477))) * _e481) / 0.025f))));
            let _e488 = fade;
            let _e489 = aTip;
            let _e490 = a;
            let _e493 = k;
            let _e496 = hw;
            hw = (_e496 * (_e488 * mix(1f, smoothstep(0f, 0.025f, (_e489 - _e490)), _e493)));
            let _e498 = hw;
            let _e499 = dist;
            m = (_e498 - _e499);
            let _e501 = m;
            let _e502 = best;
            if (_e501 > _e502) {
                let _e504 = m;
                best = _e504;
                let _e506 = q[1u];
                let _e507 = yc;
                bestN = (_e506 - _e507);
                let _e509 = hw;
                bestW = _e509;
                let _e510 = yc;
                let _e511 = lineY;
                bestOff = (_e510 - _e511);
            }
            let _e513 = hw;
            fat = clamp((_e513 / 0.002f), 0f, 1f);
            let _e516 = cov;
            let _e517 = m;
            let _e519 = fat;
            cov = max(_e516, (smoothstep(-0.002f, 0.002f, _e517) * _e519));
            let _e522 = shade;
            let _e523 = hw;
            let _e525 = q[1u];
            let _e527 = yc;
            let _e532 = fat;
            shade = max(_e522, (smoothstep(-0.008f, 0.004f, (_e523 - abs(((_e525 + 0.01f) - _e527)))) * _e532));
            continue;
        } else {
            break;
        }
        continuing {
            let _e535 = i;
            i = (_e535 + 1i);
        }
    }
    let _e537 = x0_;
    let _e539 = uniforms.ratio;
    let _e542 = q[1u];
    let _e543 = bestOff;
    param_7 = (_e542 - _e543);
    let _e545 = mirror((&param_7));
    param_8 = vec2<f32>((_e537 / _e539), _e545);
    let _e547 = getFromColor((&param_8));
    c_1 = _e547;
    let _e548 = best;
    let _e549 = bestW;
    body = clamp((_e548 / max(min(_e549, 0.01f), 0.00001f)), 0f, 1f);
    let _e554 = bestN;
    let _e556 = body;
    nn = (sign(_e554) * (1f - _e556));
    let _e560 = uniforms.gloss;
    let _e561 = on;
    g = (_e560 * _e561);
    let _e563 = g;
    let _e565 = nn;
    let _e566 = nn;
    let _e573 = c_1;
    let _e575 = (_e573.xyz * (1f - ((_e563 * 0.35f) * (1f - sqrt((1f - (_e565 * _e566)))))));
    c_1[0u] = _e575.x;
    c_1[1u] = _e575.y;
    c_1[2u] = _e575.z;
    let _e582 = g;
    let _e584 = nn;
    let _e587 = nn;
    let _e594 = c_1[3u];
    let _e596 = c_1;
    let _e599 = (_e596.xyz + vec3((((_e582 * 0.45f) * exp(((-((_e584 - 0.5f)) * (_e587 - 0.5f)) * 40f))) * _e594)));
    c_1[0u] = _e599.x;
    c_1[1u] = _e599.y;
    c_1[2u] = _e599.z;
    let _e606 = (*uv_2);
    param_9 = _e606;
    let _e607 = getToColor((&param_9));
    inc = _e607;
    let _e608 = g;
    let _e610 = shade;
    let _e613 = g;
    let _e615 = fade;
    let _e617 = H;
    let _e623 = inc;
    let _e625 = (_e623.xyz * ((1f - ((0.4f * _e608) * _e610)) - (((0.25f * _e613) * _e615) * exp((-(_e617) / 0.012f)))));
    inc[0u] = _e625.x;
    inc[1u] = _e625.y;
    inc[2u] = _e625.z;
    let _e632 = cov;
    let _e633 = d;
    w = mix(1f, _e632, smoothstep(0f, 0.004f, (2f * _e633)));
    let _e637 = inc;
    let _e638 = c_1;
    let _e639 = w;
    return mix(_e637, _e638, vec4(_e639));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.strings = params.strings;
    uniforms.sag = params.sag;
    uniforms.gloss = params.gloss;
    uniforms.seed = params.seed;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
