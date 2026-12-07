// Adapted from gl-transitions@3.7.0 (Champagne)
struct Params {
    splashes: f32,
    fizz: f32,
    foam: vec4<f32>,
    spray: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    splashes: f32,
    fizz: f32,
    foam: vec4<f32>,
    spray: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn hash2(p: ptr<function, vec2<f32>>) -> vec2<f32> {
    var q: vec3<f32>;

    let _e93 = (*p);
    q = fract((_e93.xyx * vec3<f32>(0.1031f, 0.103f, 0.0973f)));
    let _e97 = q;
    let _e98 = q;
    let _e103 = q;
    q = (_e103 + vec3(dot(_e97, (_e98.yzx + vec3(33.33f)))));
    let _e106 = q;
    let _e108 = q;
    let _e111 = q;
    return fract(((_e106.xx + _e108.yz) * _e111.zy));
}

fn streaks(ang: ptr<function, f32>, rad: ptr<function, f32>, cells: ptr<function, f32>, seed: ptr<function, f32>, flight: ptr<function, f32>) -> f32 {
    var ac: f32;
    var ci: f32;
    var h: vec2<f32>;
    var param: vec2<f32>;
    var off: f32;
    var len: f32;
    var u: f32;
    var param_1: vec2<f32>;
    var k: vec2<f32>;
    var param_2: vec2<f32>;
    var along: f32;
    var l: f32;
    var w: f32;
    var t: f32;
    var tail: f32;
    var hd: vec2<f32>;
    var head: f32;

    let _e113 = (*ang);
    let _e114 = (*cells);
    ac = ((_e113 * _e114) / 3.14159f);
    let _e117 = ac;
    ci = floor(_e117);
    let _e119 = ci;
    let _e120 = (*seed);
    param = vec2<f32>(_e119, _e120);
    let _e122 = hash2((&param));
    h = _e122;
    let _e123 = ac;
    let _e124 = ci;
    let _e128 = h[0u];
    let _e132 = (*cells);
    let _e134 = (*rad);
    off = ((((((_e123 - _e124) - 0.2f) - (0.6f * _e128)) * 3.14159f) / _e132) * _e134);
    len = 0.09f;
    let _e136 = (*rad);
    let _e137 = (*flight);
    let _e139 = h[1u];
    let _e144 = (*seed);
    let _e145 = ci;
    param_1 = vec2<f32>(_e144, _e145);
    let _e147 = hash2((&param_1));
    let _e149 = len;
    u = ((_e136 - (_e137 * (0.8f + (0.4f * _e139)))) - (_e147.x * _e149));
    let _e152 = ci;
    let _e153 = u;
    let _e154 = len;
    let _e157 = (*seed);
    param_2 = vec2<f32>(_e152, (floor((_e153 / _e154)) + (_e157 * 13f)));
    let _e161 = hash2((&param_2));
    k = _e161;
    let _e162 = u;
    let _e163 = len;
    let _e166 = len;
    along = (fract((_e162 / _e163)) * _e166);
    let _e169 = k[0u];
    l = (0.03f + (0.05f * _e169));
    let _e173 = k[1u];
    w = (0.002f + (0.003f * _e173));
    let _e176 = along;
    let _e177 = l;
    t = clamp((_e176 / _e177), 0f, 1f);
    let _e180 = t;
    let _e181 = off;
    let _e183 = off;
    let _e185 = w;
    let _e186 = w;
    let _e188 = t;
    tail = (_e180 * exp(((-(_e181) * _e183) / (((_e185 * _e186) * _e188) + 0.000001f))));
    let _e194 = along;
    let _e195 = l;
    let _e197 = off;
    hd = vec2<f32>((_e194 - _e195), _e197);
    let _e199 = hd;
    let _e201 = w;
    head = (1f - smoothstep(1f, 1.6f, (length(_e199) / _e201)));
    let _e205 = tail;
    let _e206 = head;
    let _e208 = along;
    let _e209 = l;
    let _e210 = w;
    let _e216 = k[1u];
    return ((max(_e205, _e206) * step(_e208, (_e209 + (2f * _e210)))) * step(_e216, 0.75f));
}

fn vnoise(p_1: ptr<function, vec2<f32>>) -> f32 {
    var i: vec2<f32>;
    var f: vec2<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<f32>;
    var param_5: vec2<f32>;
    var param_6: vec2<f32>;

    let _e98 = (*p_1);
    i = floor(_e98);
    let _e100 = (*p_1);
    f = fract(_e100);
    let _e102 = f;
    let _e103 = f;
    let _e105 = f;
    f = ((_e102 * _e103) * (vec2(3f) - (_e105 * 2f)));
    let _e110 = i;
    param_3 = _e110;
    let _e111 = hash2((&param_3));
    let _e113 = i;
    param_4 = (_e113 + vec2<f32>(1f, 0f));
    let _e115 = hash2((&param_4));
    let _e118 = f[0u];
    let _e120 = i;
    param_5 = (_e120 + vec2<f32>(0f, 1f));
    let _e122 = hash2((&param_5));
    let _e124 = i;
    param_6 = (_e124 + vec2(1f));
    let _e127 = hash2((&param_6));
    let _e130 = f[0u];
    let _e133 = f[1u];
    return mix(mix(_e111.x, _e115.x, _e118), mix(_e122.x, _e127.x, _e130), _e133);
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
    var a: vec4<f32>;
    var param_7: vec2<f32>;
    var b: vec4<f32>;
    var param_8: vec2<f32>;
    var P: vec2<f32>;
    var S: vec2<f32>;
    var p_2: vec2<f32>;
    var src: vec2<f32>;
    var near: f32;
    var far: f32;
    var span: f32;
    var n: f32;
    var param_9: vec2<f32>;
    var param_10: vec2<f32>;
    var param_11: vec2<f32>;
    var cell: vec2<f32>;
    var field: f32;
    var thick: f32;
    var j: i32;
    var i_1: i32;
    var c: vec2<f32>;
    var h_1: vec2<f32>;
    var param_12: vec2<f32>;
    var o: vec2<f32>;
    var t0_: f32;
    var age: f32;
    var grow: f32;
    var d: vec2<f32>;
    var ang_1: f32;
    var lobes: f32;
    var r: f32;
    var rad_1: f32;
    var s: f32;
    var sheet: f32;
    var body: f32;
    var q_1: vec2<f32>;
    var bh: vec2<f32>;
    var param_13: vec2<f32>;
    var bd: vec2<f32>;
    var br: f32;
    var bub: f32;
    var held: f32;
    var ring: f32;
    var shine: f32;
    var d_1: vec2<f32>;
    var radius: f32;
    var ang_2: f32;
    var front: f32;
    var tp: f32;
    var env: f32;
    var lead: f32;
    var flight_1: f32;
    var drops: f32;
    var param_14: f32;
    var param_15: f32;
    var param_16: f32;
    var param_17: f32;
    var param_18: f32;
    var param_19: f32;
    var param_20: f32;
    var param_21: f32;
    var param_22: f32;
    var param_23: f32;
    var top: f32;
    var base: f32;
    var dx: f32;
    var wd: f32;
    var froth: f32;
    var param_24: vec2<f32>;
    var param_25: vec2<f32>;
    var jet: f32;
    var cone: f32;
    var gloss: f32;
    var param_26: vec2<f32>;
    var col: vec4<f32>;
    var cream: vec4<f32>;

    let _e168 = (*uv_2);
    param_7 = _e168;
    let _e169 = getFromColor((&param_7));
    a = _e169;
    let _e170 = (*uv_2);
    param_8 = _e170;
    let _e171 = getToColor((&param_8));
    b = _e171;
    let _e172 = (*uv_2);
    let _e174 = uniforms.ratio;
    P = (_e172 * vec2<f32>(_e174, 1f));
    let _e178 = uniforms.ratio;
    S = vec2<f32>((0.5f * _e178), -0.05f);
    let _e181 = P;
    let _e183 = uniforms.splashes;
    p_2 = (_e181 * _e183);
    let _e185 = S;
    let _e187 = uniforms.splashes;
    src = (_e185 * _e187);
    let _e190 = uniforms.splashes;
    near = (0.3f * _e190);
    let _e193 = uniforms.ratio;
    let _e198 = uniforms.splashes;
    far = (length(vec2<f32>((0.5f * _e193), 1.05f)) * _e198);
    let _e201 = uniforms.fizz;
    span = (1f - _e201);
    let _e203 = p_2;
    param_9 = (_e203 * 1.7f);
    let _e205 = vnoise((&param_9));
    let _e207 = p_2;
    param_10 = ((_e207 * 4.1f) + vec2(3.7f));
    let _e211 = vnoise((&param_10));
    let _e214 = p_2;
    param_11 = ((_e214 * 9.3f) + vec2(1.3f));
    let _e218 = vnoise((&param_11));
    n = (((_e205 * 0.55f) + (_e211 * 0.3f)) + (_e218 * 0.15f));
    let _e221 = p_2;
    cell = floor(_e221);
    field = 0f;
    thick = 0f;
    j = -1i;
    loop {
        let _e223 = j;
        if (_e223 <= 1i) {
            i_1 = -1i;
            loop {
                let _e225 = i_1;
                if (_e225 <= 1i) {
                    let _e227 = cell;
                    let _e228 = i_1;
                    let _e230 = j;
                    c = (_e227 + vec2<f32>(f32(_e228), f32(_e230)));
                    let _e234 = c;
                    param_12 = _e234;
                    let _e235 = hash2((&param_12));
                    h_1 = _e235;
                    let _e236 = c;
                    let _e239 = h_1;
                    o = ((_e236 + vec2(0.3f)) + (_e239 * 0.4f));
                    let _e242 = span;
                    let _e243 = o;
                    let _e244 = src;
                    let _e247 = near;
                    let _e250 = far;
                    let _e251 = near;
                    let _e255 = h_1[1u];
                    t0_ = (_e242 * clamp((((0.85f * (length((_e243 - _e244)) - _e247)) / (_e250 - _e251)) + (0.15f * _e255)), 0f, 1f));
                    let _e261 = uniforms.progress;
                    let _e262 = t0_;
                    let _e265 = uniforms.fizz;
                    age = clamp(((_e261 - _e262) / _e265), 0f, 1f);
                    let _e268 = age;
                    let _e270 = age;
                    let _e273 = age;
                    grow = (1f - (((1f - _e268) * (1f - _e270)) * (1f - _e273)));
                    let _e277 = p_2;
                    let _e278 = o;
                    d = (_e277 - _e278);
                    let _e281 = d[1u];
                    let _e283 = d[0u];
                    ang_1 = atan2(_e281, (_e283 + 0.0001f));
                    let _e286 = ang_1;
                    let _e289 = h_1[0u];
                    let _e295 = ang_1;
                    let _e298 = h_1[1u];
                    lobes = ((1f + (0.07f * sin(((_e286 * 3f) + (_e289 * 6.28f))))) + (0.05f * sin(((_e295 * 7f) - (_e298 * 6.28f)))));
                    let _e304 = d;
                    let _e306 = lobes;
                    r = (length(_e304) / _e306);
                    let _e308 = grow;
                    rad_1 = (1.05f * _e308);
                    let _e310 = rad_1;
                    let _e312 = rad_1;
                    let _e313 = r;
                    let _e314 = n;
                    let _e316 = age;
                    let _e322 = age;
                    s = ((1f - smoothstep((_e310 - 0.12f), _e312, (_e313 + ((0.35f * _e314) * (1f - _e316))))) * step(0.001f, _e322));
                    let _e325 = field;
                    let _e326 = s;
                    field = max(_e325, _e326);
                    let _e328 = thick;
                    let _e329 = s;
                    let _e330 = age;
                    let _e333 = age;
                    thick = max(_e328, ((_e329 * (1f - _e330)) * (1f + (0.7f * _e333))));
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e338 = i_1;
                    i_1 = (_e338 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e340 = j;
            j = (_e340 + 1i);
        }
    }
    let _e342 = n;
    let _e344 = n;
    let _e346 = thick;
    let _e349 = field;
    let _e352 = thick;
    sheet = ((smoothstep((_e342 - 0.18f), (_e344 + 0.12f), (_e346 * 1.4f)) * smoothstep(0f, 0.25f, _e349)) * smoothstep(0f, 0.06f, _e352));
    let _e355 = n;
    let _e357 = n;
    let _e359 = thick;
    body = smoothstep((_e355 - 0.1f), (_e357 + 0.5f), (_e359 * 1.4f));
    let _e362 = P;
    q_1 = (_e362 * 60f);
    let _e364 = q_1;
    param_13 = (floor(_e364) + vec2(7f));
    let _e368 = hash2((&param_13));
    bh = _e368;
    let _e369 = q_1;
    let _e373 = bh;
    bd = ((fract(_e369) - vec2(0.3f)) - (_e373 * 0.4f));
    let _e377 = bh[0u];
    br = (0.1f + (0.15f * _e377));
    let _e380 = bd;
    let _e382 = br;
    bub = (length(_e380) / _e382);
    let _e385 = bh[1u];
    let _e388 = bh[1u];
    let _e391 = thick;
    let _e393 = sheet;
    held = (smoothstep((_e385 * 0.9f), ((_e388 * 0.9f) + 0.1f), _e391) * _e393);
    let _e395 = bub;
    let _e398 = bub;
    let _e401 = held;
    ring = (((1f - smoothstep(0.8f, 1f, _e395)) * smoothstep(0.4f, 0.8f, _e398)) * _e401);
    let _e403 = bd;
    let _e404 = br;
    let _e411 = held;
    shine = ((1f - smoothstep(0.1f, 0.4f, length(((_e403 / vec2(_e404)) + vec2<f32>(0.3f, -0.3f))))) * _e411);
    let _e413 = P;
    let _e414 = S;
    d_1 = (_e413 - _e414);
    let _e416 = d_1;
    radius = length(_e416);
    let _e419 = d_1[0u];
    let _e421 = d_1[1u];
    ang_2 = atan2(_e419, _e421);
    let _e424 = uniforms.ratio;
    let _e429 = uniforms.progress;
    let _e430 = span;
    front = mix(0.3f, length(vec2<f32>((0.5f * _e424), 1.05f)), clamp(((_e429 / _e430) / 0.85f), 0f, 1f));
    let _e436 = uniforms.progress;
    let _e437 = span;
    tp = (_e436 / _e437);
    let _e440 = uniforms.progress;
    let _e442 = tp;
    env = (smoothstep(0f, 0.05f, _e440) * (1f - smoothstep(0.6f, 1f, _e442)));
    let _e446 = front;
    let _e448 = front;
    let _e449 = radius;
    let _e451 = front;
    let _e452 = front;
    let _e454 = radius;
    lead = (smoothstep((_e446 - 0.2f), _e448, _e449) * (1f - smoothstep(_e451, (_e452 + 0.25f), _e454)));
    let _e459 = uniforms.progress;
    flight_1 = (_e459 * 4f);
    let _e461 = ang_2;
    param_14 = _e461;
    let _e462 = radius;
    param_15 = _e462;
    param_16 = 48f;
    param_17 = 1f;
    let _e463 = flight_1;
    param_18 = _e463;
    let _e464 = streaks((&param_14), (&param_15), (&param_16), (&param_17), (&param_18));
    let _e465 = flight_1;
    let _e467 = ang_2;
    param_19 = _e467;
    let _e468 = radius;
    param_20 = _e468;
    param_21 = 77f;
    param_22 = 2f;
    param_23 = (_e465 * 1.2f);
    let _e469 = streaks((&param_19), (&param_20), (&param_21), (&param_22), (&param_23));
    drops = (_e464 + _e469);
    let _e471 = front;
    let _e473 = uniforms.progress;
    top = (_e471 * smoothstep(0f, 0.1f, _e473));
    let _e476 = tp;
    base = ((1.6f * smoothstep(0.46f, 1f, _e476)) - 0.1f);
    let _e481 = d_1[0u];
    let _e483 = d_1[1u];
    let _e486 = d_1[1u];
    let _e489 = uniforms.progress;
    dx = (_e481 - ((0.04f * _e483) * sin(((_e486 * 5f) - (_e489 * 18f)))));
    let _e496 = d_1[1u];
    wd = (0.018f + (0.24f * _e496));
    let _e499 = dx;
    let _e500 = wd;
    let _e504 = d_1[1u];
    let _e506 = flight_1;
    param_24 = vec2<f32>(((_e499 / _e500) * 2.5f), ((_e504 * 9f) - (_e506 * 6f)));
    let _e510 = vnoise((&param_24));
    let _e512 = dx;
    let _e515 = d_1[1u];
    let _e517 = flight_1;
    param_25 = vec2<f32>((_e512 * 70f), ((_e515 * 22f) - (_e517 * 14f)));
    let _e521 = vnoise((&param_25));
    froth = ((_e510 * 0.6f) + (_e521 * 0.4f));
    let _e524 = dx;
    let _e526 = wd;
    let _e528 = froth;
    let _e532 = d_1[1u];
    jet = (1f - smoothstep(0.75f, 0.95f, ((abs(_e524) / _e526) + ((0.8f * (_e528 - 0.5f)) * (0.3f + _e532)))));
    let _e538 = top;
    let _e540 = top;
    let _e543 = d_1[1u];
    let _e544 = froth;
    let _e549 = base;
    let _e551 = base;
    let _e554 = d_1[1u];
    let _e555 = froth;
    let _e560 = jet;
    jet = (_e560 * ((1f - smoothstep((_e538 - 0.35f), (_e540 - 0.05f), (_e543 + (0.3f * _e544)))) * smoothstep((_e549 - 0.1f), (_e551 + 0.1f), (_e554 - (0.1f * _e555)))));
    let _e562 = dx;
    let _e564 = wd;
    let _e568 = top;
    let _e570 = top;
    let _e573 = d_1[1u];
    let _e577 = base;
    let _e579 = base;
    let _e582 = d_1[1u];
    cone = (((1f - smoothstep(1f, 1.5f, (abs(_e562) / _e564))) * (1f - smoothstep((_e568 - 0.2f), (_e570 + 0.1f), _e573))) * smoothstep((_e577 - 0.1f), (_e579 + 0.2f), _e582));
    let _e585 = env;
    let _e586 = lead;
    let _e587 = sheet;
    let _e591 = cone;
    let _e594 = drops;
    drops = (_e594 * (_e585 * max((_e586 * (1f - (0.6f * _e587))), _e591)));
    let _e596 = dx;
    let _e597 = wd;
    let _e601 = d_1[1u];
    let _e603 = flight_1;
    param_26 = vec2<f32>(((_e596 / _e597) * 9f), ((_e601 * 1.5f) - (_e603 * 4f)));
    let _e607 = vnoise((&param_26));
    let _e610 = dx;
    let _e611 = wd;
    gloss = ((0.8f + (0.14f * _e607)) + (0.06f * (1f - smoothstep(0f, 0.35f, abs(((_e610 / _e611) + 0.3f))))));
    let _e619 = a;
    let _e620 = b;
    let _e621 = field;
    col = mix(_e619, _e620, vec4(smoothstep(0.4f, 1f, _e621)));
    let _e626 = uniforms.foam;
    let _e627 = body;
    let _e630 = ring;
    let _e633 = shine;
    let _e636 = vec3((((0.86f + (0.08f * _e627)) - (0.1f * _e630)) + (0.06f * _e633)));
    cream = (_e626 * vec4<f32>(_e636.x, _e636.y, _e636.z, 1f));
    let _e642 = col;
    let _e643 = cream;
    let _e644 = sheet;
    col = mix(_e642, _e643, vec4(_e644));
    let _e647 = col;
    let _e649 = uniforms.spray;
    let _e650 = drops;
    col = mix(_e647, _e649, vec4((clamp(_e650, 0f, 1f) * 0.9f)));
    let _e655 = col;
    let _e657 = uniforms.spray;
    let _e658 = gloss;
    let _e659 = vec3(_e658);
    let _e665 = jet;
    col = mix(_e655, (_e657 * vec4<f32>(_e659.x, _e659.y, _e659.z, 1f)), vec4((_e665 * 0.92f)));
    let _e669 = col;
    return _e669;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.splashes = params.splashes;
    uniforms.fizz = params.fizz;
    uniforms.foam = params.foam;
    uniforms.spray = params.spray;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
