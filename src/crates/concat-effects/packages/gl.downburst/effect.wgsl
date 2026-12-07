// Adapted from gl-transitions@3.7.0 (Downburst)
struct Params {
    center: f32,
    rain: f32,
    haze_color: vec4<f32>,
    rain_color: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    center: f32,
    rain: f32,
    hazeColor: vec4<f32>,
    rainColor: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn getToColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn dbMirror(v: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e102 = (*v);
    let _e103 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e102 - (floor((_e102 / _e103)) * _e103)))));
}

fn getFromColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn dbHash(p: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e103 = (*p);
    p3_ = fract((_e103.xyx * 0.1031f));
    let _e107 = p3_;
    let _e108 = p3_;
    let _e113 = p3_;
    p3_ = (_e113 + vec3(dot(_e107, (_e108.yzx + vec3(33.33f)))));
    let _e117 = p3_[0u];
    let _e119 = p3_[1u];
    let _e122 = p3_[2u];
    return fract(((_e117 + _e119) * _e122));
}

fn dbStreaks(q: ptr<function, vec2<f32>>, cols: ptr<function, f32>, speed: ptr<function, f32>, seed: ptr<function, f32>) -> f32 {
    var rx: f32;
    var cid: f32;
    var h: f32;
    var param: vec2<f32>;
    var v_1: f32;
    var d: f32;
    var param_1: vec2<f32>;

    let _e113 = (*q)[0u];
    let _e114 = (*cols);
    rx = (_e113 * _e114);
    let _e116 = rx;
    cid = floor(_e116);
    let _e118 = cid;
    let _e119 = (*seed);
    param = vec2<f32>(_e118, _e119);
    let _e121 = dbHash((&param));
    h = _e121;
    let _e123 = (*q)[1u];
    let _e124 = h;
    let _e129 = uniforms.progress;
    let _e130 = (*speed);
    let _e132 = h;
    let _e137 = h;
    v_1 = fract((((_e123 * (0.9f + (0.5f * _e124))) + ((_e129 * _e130) * (0.8f + (0.4f * _e132)))) + (_e137 * 7f)));
    let _e141 = rx;
    d = ((fract(_e141) - 0.5f) / 0.17f);
    let _e145 = d;
    let _e147 = d;
    let _e150 = v_1;
    let _e153 = v_1;
    let _e158 = uniforms.rain;
    let _e160 = cid;
    let _e161 = (*seed);
    param_1 = vec2<f32>(_e160, (_e161 + 5.3f));
    let _e164 = dbHash((&param_1));
    return (((exp((-(_e145) * _e147)) * smoothstep(0f, 0.03f, _e150)) * (1f - smoothstep(0.05f, 0.45f, _e153))) * step((1f - _e158), ((_e164 * 0.999f) + 0.001f)));
}

fn dbNoise(p_1: ptr<function, vec2<f32>>) -> f32 {
    var i: vec2<f32>;
    var f: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<f32>;
    var param_5: vec2<f32>;

    let _e108 = (*p_1);
    i = floor(_e108);
    let _e110 = (*p_1);
    let _e111 = i;
    f = (_e110 - _e111);
    let _e113 = f;
    let _e114 = f;
    let _e116 = f;
    f = ((_e113 * _e114) * (vec2(3f) - (_e116 * 2f)));
    let _e121 = i;
    param_2 = _e121;
    let _e122 = dbHash((&param_2));
    let _e123 = i;
    param_3 = (_e123 + vec2<f32>(1f, 0f));
    let _e125 = dbHash((&param_3));
    let _e127 = f[0u];
    let _e129 = i;
    param_4 = (_e129 + vec2<f32>(0f, 1f));
    let _e131 = dbHash((&param_4));
    let _e132 = i;
    param_5 = (_e132 + vec2<f32>(1f, 1f));
    let _e134 = dbHash((&param_5));
    let _e136 = f[0u];
    let _e139 = f[1u];
    return mix(mix(_e122, _e125, _e127), mix(_e131, _e134, _e136), _e139);
}

fn dbFbm(p_2: ptr<function, vec2<f32>>) -> f32 {
    var param_6: vec2<f32>;
    var param_7: vec2<f32>;
    var param_8: vec2<f32>;

    let _e105 = (*p_2);
    param_6 = _e105;
    let _e106 = dbNoise((&param_6));
    let _e108 = (*p_2);
    param_7 = ((_e108 * 2.1f) + vec2(3.7f));
    let _e112 = dbNoise((&param_7));
    let _e115 = (*p_2);
    param_8 = ((_e115 * 4.3f) + vec2(8.1f));
    let _e119 = dbNoise((&param_8));
    return (((0.5f * _e106) + (0.3f * _e112)) + (0.2f * _e119));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p_3: f32;
    var s: f32;
    var x0_: f32;
    var dx: f32;
    var ax: f32;
    var y: f32;
    var left: f32;
    var fall: f32;
    var yb: f32;
    var o: f32;
    var spread: f32;
    var reach: f32;
    var sq: vec2<f32>;
    var lobes: f32;
    var param_9: vec2<f32>;
    var w: f32;
    var param_10: vec2<f32>;
    var shaft: f32;
    var param_11: vec2<f32>;
    var R: f32;
    var c: vec2<f32>;
    var d_1: vec2<f32>;
    var spin: f32;
    var cs: f32;
    var sn: f32;
    var rq: vec2<f32>;
    var H: f32;
    var body: f32;
    var head: f32;
    var billow: f32;
    var param_12: vec2<f32>;
    var outflow: f32;
    var field: f32;
    var inR: f32;
    var rainy: f32;
    var storm: f32;
    var rq2_: vec2<f32>;
    var curtain: f32;
    var param_13: vec2<f32>;
    var fringe: f32;
    var wall: f32;
    var veil: f32;
    var dropsNear: f32;
    var param_14: vec2<f32>;
    var param_15: f32;
    var param_16: f32;
    var param_17: f32;
    var dropsFar: f32;
    var param_18: vec2<f32>;
    var param_19: f32;
    var param_20: f32;
    var param_21: f32;
    var streak: f32;
    var a: vec4<f32>;
    var param_22: vec2<f32>;
    var b: vec4<f32>;
    var param_23: vec2<f32>;
    var param_24: vec2<f32>;
    var cloud: f32;
    var param_25: vec2<f32>;
    var alpha: f32;
    var col: vec3<f32>;
    var local: vec3<f32>;
    var lit: f32;
    var haze: vec3<f32>;
    var h_1: f32;
    var outA: f32;
    var local_1: vec3<f32>;
    var sA: f32;
    var finA: f32;
    var local_2: vec3<f32>;

    let _e174 = uniforms.progress;
    p_3 = _e174;
    let _e176 = uniforms.ratio;
    s = min(_e176, 1f);
    let _e179 = uniforms.center;
    let _e181 = uniforms.ratio;
    x0_ = (_e179 * _e181);
    let _e184 = (*uv_2)[0u];
    let _e186 = uniforms.ratio;
    let _e188 = x0_;
    dx = ((_e184 * _e186) - _e188);
    let _e190 = dx;
    ax = abs(_e190);
    let _e193 = (*uv_2)[1u];
    y = _e193;
    let _e194 = dx;
    let _e195 = s;
    left = (1f - smoothstep(-0.1f, 0.1f, (_e194 / _e195)));
    let _e199 = p_3;
    fall = smoothstep(0.02f, 0.3f, _e199);
    let _e201 = fall;
    let _e203 = fall;
    yb = (1.5f - ((1.8f * _e201) * sqrt(_e203)));
    let _e207 = p_3;
    o = smoothstep(0.25f, 0.85f, _e207);
    let _e209 = p_3;
    spread = smoothstep(0.26f, 0.66f, _e209);
    let _e211 = x0_;
    let _e213 = uniforms.ratio;
    let _e214 = x0_;
    let _e218 = spread;
    let _e220 = spread;
    reach = (0.05f + (((max(_e211, (_e213 - _e214)) + 0.4f) * _e218) * (2f - _e220)));
    let _e224 = ax;
    let _e225 = s;
    let _e227 = left;
    let _e230 = y;
    let _e231 = p_3;
    sq = vec2<f32>(((_e224 / _e225) + (6.3f * _e227)), (_e230 + (1.3f * _e231)));
    let _e235 = sq;
    param_9 = (_e235 * vec2<f32>(3.5f, 2.6f));
    let _e237 = dbFbm((&param_9));
    lobes = (_e237 - 0.5f);
    let _e239 = s;
    let _e240 = p_3;
    let _e244 = o;
    let _e247 = y;
    let _e252 = p_3;
    w = (_e239 * (((0.08f + (0.07f * smoothstep(0.05f, 0.3f, _e240))) + (0.22f * _e244)) + ((0.09f * exp((-(_e247) / 0.15f))) * smoothstep(0.22f, 0.34f, _e252))));
    let _e257 = s;
    let _e259 = fall;
    let _e261 = left;
    let _e263 = y;
    let _e264 = p_3;
    param_10 = vec2<f32>((5f * _e261), ((_e263 + (1.3f * _e264)) * 3f));
    let _e269 = dbNoise((&param_10));
    let _e272 = w;
    w = (_e272 + (((0.1f * _e257) * _e259) * (_e269 - 0.5f)));
    let _e274 = w;
    let _e275 = ax;
    let _e277 = y;
    let _e278 = yb;
    let _e282 = fall;
    let _e285 = s;
    let _e287 = lobes;
    let _e290 = s;
    let _e292 = sq;
    param_11 = (_e292 * vec2<f32>(18f, 4f));
    let _e294 = dbNoise((&param_11));
    shaft = ((min((_e274 - _e275), ((_e277 - _e278) * 0.6f)) + (((0.1f + (0.16f * _e282)) * _e285) * _e287)) + ((0.035f * _e290) * (_e294 - 0.5f)));
    let _e298 = spread;
    let _e301 = s;
    R = ((0.06f + (0.13f * _e298)) * _e301);
    let _e303 = reach;
    let _e304 = R;
    let _e306 = R;
    c = vec2<f32>((_e303 - _e304), (0.9f * _e306));
    let _e309 = ax;
    let _e310 = y;
    let _e312 = c;
    d_1 = (vec2<f32>(_e309, _e310) - _e312);
    let _e314 = o;
    let _e317 = R;
    let _e319 = d_1;
    spin = ((1.5f + (4f * _e314)) * (1f - smoothstep(0f, (2.2f * _e317), length(_e319))));
    let _e324 = spin;
    cs = cos(_e324);
    let _e326 = spin;
    sn = sin(_e326);
    let _e328 = c;
    let _e329 = cs;
    let _e331 = d_1[0u];
    let _e333 = sn;
    let _e335 = d_1[1u];
    let _e338 = sn;
    let _e340 = d_1[0u];
    let _e342 = cs;
    let _e344 = d_1[1u];
    rq = (_e328 + vec2<f32>(((_e329 * _e331) - (_e333 * _e335)), ((_e338 * _e340) + (_e342 * _e344))));
    let _e349 = spread;
    let _e352 = s;
    let _e354 = p_3;
    H = (((0.06f + (0.1f * _e349)) * _e352) + (1.8f * smoothstep(0.45f, 0.86f, _e354)));
    let _e358 = reach;
    let _e360 = rq[0u];
    let _e362 = H;
    let _e364 = rq[0u];
    let _e366 = reach;
    let _e374 = rq[1u];
    body = min((_e358 - _e360), ((_e362 * sqrt(max((1f - pow((max(_e364, 0f) / _e366), 3f)), 0f))) - _e374));
    let _e377 = R;
    let _e379 = rq[0u];
    let _e381 = c[0u];
    let _e384 = rq[1u];
    let _e386 = c[1u];
    head = (_e377 - length(vec2<f32>((_e379 - _e381), ((_e384 - _e386) * 1.2f))));
    let _e392 = rq;
    let _e393 = reach;
    let _e397 = s;
    let _e400 = left;
    let _e402 = p_3;
    param_12 = ((((_e392 - vec2<f32>(_e393, 0f)) * 7f) / vec2(_e397)) + vec2<f32>((9.1f * _e400), -(_e402)));
    let _e406 = dbFbm((&param_12));
    billow = (_e406 - 0.5f);
    let _e408 = body;
    let _e409 = head;
    let _e411 = s;
    let _e413 = billow;
    let _e416 = o;
    outflow = mix(-1f, (max(_e408, _e409) + ((0.14f * _e411) * _e413)), smoothstep(0f, 0.06f, _e416));
    let _e419 = shaft;
    let _e420 = outflow;
    let _e422 = p_3;
    field = max(max(_e419, _e420), ((_e422 - 0.88f) * 6f));
    let _e426 = field;
    inR = smoothstep(-0.03f, 0.03f, _e426);
    let _e428 = p_3;
    rainy = (1f - smoothstep(0.6f, 0.98f, _e428));
    let _e431 = p_3;
    let _e433 = p_3;
    storm = (smoothstep(0f, 0.14f, _e431) * (1f - smoothstep(0.7f, 1f, _e433)));
    let _e437 = dx;
    let _e438 = dx;
    let _e439 = s;
    let _e443 = o;
    let _e447 = y;
    let _e450 = y;
    rq2_ = vec2<f32>((_e437 + ((clamp((_e438 / (0.25f * _e439)), -1f, 1f) * (0.1f + (0.25f * _e443))) * _e447)), _e450);
    let _e453 = rq2_[0u];
    let _e455 = s;
    let _e457 = y;
    let _e459 = p_3;
    param_13 = vec2<f32>(((_e453 * 26f) / _e455), ((_e457 * 1.5f) + (4f * _e459)));
    let _e463 = dbNoise((&param_13));
    curtain = _e463;
    let _e464 = s;
    let _e466 = s;
    let _e468 = field;
    fringe = smoothstep((-0.12f * _e464), (0.05f * _e466), _e468);
    let _e470 = fringe;
    let _e471 = field;
    let _e472 = s;
    let _e477 = s;
    wall = (_e470 * exp((-(max((_e471 - (0.05f * _e472)), 0f)) / (0.12f * _e477))));
    let _e482 = p_3;
    let _e485 = wall;
    let _e487 = billow;
    let _e488 = lobes;
    let _e495 = curtain;
    let _e499 = inR;
    let _e500 = curtain;
    veil = ((1f - smoothstep(0.58f, 0.9f, _e482)) * ((((0.75f * _e485) * (0.75f + (0.5f * clamp(((_e487 + _e488) + 0.5f), 0f, 1f)))) * (0.85f + (0.15f * _e495))) + (_e499 * (0.2f + (0.15f * _e500)))));
    let _e506 = s;
    let _e508 = rq2_;
    param_14 = _e508;
    param_15 = (48f / _e506);
    param_16 = 7f;
    param_17 = 1.7f;
    let _e509 = dbStreaks((&param_14), (&param_15), (&param_16), (&param_17));
    dropsNear = _e509;
    let _e510 = rq2_;
    let _e513 = s;
    param_18 = ((_e510 * vec2<f32>(1f, 1.4f)) + vec2<f32>(0.37f, 0f));
    param_19 = (120f / _e513);
    param_20 = 5f;
    param_21 = 4.1f;
    let _e515 = dbStreaks((&param_18), (&param_19), (&param_20), (&param_21));
    dropsFar = _e515;
    let _e516 = dropsNear;
    let _e517 = dropsFar;
    let _e520 = rainy;
    let _e522 = inR;
    let _e523 = fringe;
    streak = (((_e516 + (0.5f * _e517)) * _e520) * max(_e522, _e523));
    let _e526 = (*uv_2);
    param_22 = _e526;
    let _e527 = getFromColor((&param_22));
    a = _e527;
    let _e528 = (*uv_2);
    let _e530 = rq2_[0u];
    let _e532 = s;
    let _e536 = dropsNear;
    let _e538 = rainy;
    param_23 = (_e528 + vec2<f32>(((((fract(((_e530 * 48f) / _e532)) - 0.5f) * _e536) * _e538) * 0.012f), 0f));
    let _e543 = dbMirror((&param_23));
    param_24 = _e543;
    let _e544 = getToColor((&param_24));
    b = _e544;
    let _e545 = storm;
    let _e546 = y;
    let _e547 = dx;
    let _e549 = p_3;
    let _e551 = y;
    param_25 = vec2<f32>(((_e547 * 2.5f) - _e549), (_e551 * 4f));
    let _e554 = dbFbm((&param_25));
    cloud = (_e545 * smoothstep(0.6f, 1.05f, (_e546 + (0.25f * _e554))));
    let _e559 = storm;
    let _e562 = cloud;
    let _e566 = a;
    let _e568 = (_e566.xyz * ((1f - (0.35f * _e559)) * (1f - (0.45f * _e562))));
    a[0u] = _e568.x;
    a[1u] = _e568.y;
    a[2u] = _e568.z;
    let _e575 = cloud;
    let _e577 = rainy;
    let _e580 = b;
    let _e582 = (_e580.xyz * (1f - ((0.3f * _e575) * _e577)));
    b[0u] = _e582.x;
    b[1u] = _e582.y;
    b[2u] = _e582.z;
    let _e590 = a[3u];
    let _e592 = b[3u];
    let _e593 = inR;
    alpha = mix(_e590, _e592, _e593);
    let _e595 = alpha;
    if (_e595 > 0f) {
        let _e597 = a;
        let _e600 = a[3u];
        let _e602 = b;
        let _e605 = b[3u];
        let _e607 = inR;
        let _e610 = alpha;
        local = (mix((_e597.xyz * _e600), (_e602.xyz * _e605), vec3(_e607)) / vec3(_e610));
    } else {
        local = vec3<f32>(0f, 0f, 0f);
    }
    let _e613 = local;
    col = _e613;
    let _e614 = lobes;
    let _e615 = billow;
    lit = clamp(((2f * (_e614 + _e615)) + 0.5f), 0f, 1f);
    let _e621 = uniforms.hazeColor;
    let _e623 = lit;
    let _e627 = cloud;
    haze = ((_e621.xyz * (0.6f + (0.6f * _e623))) * (1f - (0.3f * _e627)));
    let _e631 = veil;
    let _e635 = uniforms.hazeColor[3u];
    h_1 = (clamp(_e631, 0f, 1f) * _e635);
    let _e637 = h_1;
    let _e638 = alpha;
    let _e639 = h_1;
    outA = (_e637 + (_e638 * (1f - _e639)));
    let _e643 = outA;
    if (_e643 > 0f) {
        let _e645 = haze;
        let _e646 = h_1;
        let _e648 = col;
        let _e649 = alpha;
        let _e651 = h_1;
        let _e655 = outA;
        local_1 = (((_e645 * _e646) + ((_e648 * _e649) * (1f - _e651))) / vec3(_e655));
    } else {
        local_1 = vec3<f32>(0f, 0f, 0f);
    }
    let _e658 = local_1;
    col = _e658;
    let _e659 = streak;
    let _e662 = uniforms.rainColor[3u];
    sA = clamp((_e659 * _e662), 0f, 1f);
    let _e665 = sA;
    let _e666 = outA;
    let _e667 = sA;
    finA = (_e665 + (_e666 * (1f - _e667)));
    let _e671 = finA;
    if (_e671 > 0f) {
        let _e674 = uniforms.rainColor;
        let _e676 = sA;
        let _e678 = col;
        let _e679 = outA;
        let _e681 = sA;
        let _e685 = finA;
        local_2 = (((_e674.xyz * _e676) + ((_e678 * _e679) * (1f - _e681))) / vec3(_e685));
    } else {
        local_2 = vec3<f32>(0f, 0f, 0f);
    }
    let _e688 = local_2;
    col = _e688;
    let _e689 = col;
    let _e690 = finA;
    return vec4<f32>(_e689.x, _e689.y, _e689.z, _e690);
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.center = params.center;
    uniforms.rain = params.rain;
    uniforms.hazeColor = params.haze_color;
    uniforms.rainColor = params.rain_color;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
