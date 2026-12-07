// Adapted from gl-transitions@3.7.0 (Jackhammer)
struct Params {
    spacing: f32,
    dust: f32,
    plaster: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    spacing: f32,
    dust: f32,
    plaster: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn over(dst: ptr<function, vec4<f32>>, c: ptr<function, vec3<f32>>, a: ptr<function, f32>) -> vec4<f32> {
    var oa: f32;

    let _e77 = (*a);
    let _e79 = (*dst)[3u];
    let _e80 = (*a);
    oa = (_e77 + (_e79 * (1f - _e80)));
    let _e84 = (*dst);
    let _e86 = (*c);
    let _e87 = (*a);
    let _e88 = oa;
    let _e92 = mix(_e84.xyz, _e86, vec3((_e87 / max(_e88, 0.00001f))));
    let _e93 = oa;
    return vec4<f32>(_e92.x, _e92.y, _e92.z, _e93);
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
    let _e74 = (*v);
    let _e75 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e74 - (floor((_e74 / _e75)) * _e75)))));
}

fn gl_hash(p: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e75 = (*p);
    p3_ = fract((_e75.xyx * 0.1031f));
    let _e79 = p3_;
    let _e80 = p3_;
    let _e85 = p3_;
    p3_ = (_e85 + vec3(dot(_e79, (_e80.yzx + vec3(33.33f)))));
    let _e89 = p3_[0u];
    let _e91 = p3_[1u];
    let _e94 = p3_[2u];
    return fract(((_e89 + _e91) * _e94));
}

fn strikeTime(cell: ptr<function, vec2<f32>>, u: ptr<function, vec2<f32>>) -> f32 {
    var n: f32;
    var h: f32;
    var param: vec2<f32>;

    let _e79 = (*u)[0u];
    let _e84 = (*u)[1u];
    let _e87 = (*u)[0u];
    n = (0.5f + (0.25f * (sin(((_e79 * 4f) + 1.7f)) + sin((((_e84 * 3.5f) + (_e87 * 1.6f)) + 0.3f)))));
    let _e95 = n;
    h = clamp(((_e95 - 0.2f) / 0.6f), 0f, 1f);
    let _e99 = h;
    let _e101 = (*cell);
    param = (_e101 + vec2(3.7f));
    let _e104 = gl_hash((&param));
    return (0.05f + (0.55f * clamp(((0.7f * _e99) + (0.3f * _e104)), 0f, 1f)));
}

fn noise(p_1: ptr<function, vec2<f32>>) -> f32 {
    var i: vec2<f32>;
    var f: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<f32>;

    let _e80 = (*p_1);
    i = floor(_e80);
    let _e82 = (*p_1);
    let _e83 = i;
    f = (_e82 - _e83);
    let _e85 = f;
    let _e86 = f;
    let _e88 = f;
    f = ((_e85 * _e86) * (vec2(3f) - (_e88 * 2f)));
    let _e93 = i;
    param_1 = _e93;
    let _e94 = gl_hash((&param_1));
    let _e95 = i;
    param_2 = (_e95 + vec2<f32>(1f, 0f));
    let _e97 = gl_hash((&param_2));
    let _e99 = f[0u];
    let _e101 = i;
    param_3 = (_e101 + vec2<f32>(0f, 1f));
    let _e103 = gl_hash((&param_3));
    let _e104 = i;
    param_4 = (_e104 + vec2<f32>(1f, 1f));
    let _e106 = gl_hash((&param_4));
    let _e108 = f[0u];
    let _e111 = f[1u];
    return mix(mix(_e94, _e97, _e99), mix(_e103, _e106, _e108), _e111);
}

fn hash2(p_2: ptr<function, vec2<f32>>) -> vec2<f32> {
    var param_5: vec2<f32>;
    var param_6: vec2<f32>;

    let _e76 = (*p_2);
    param_5 = _e76;
    let _e77 = gl_hash((&param_5));
    let _e78 = (*p_2);
    param_6 = (_e78 + vec2(19.19f));
    let _e81 = gl_hash((&param_6));
    return vec2<f32>(_e77, _e81);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var tp: f32;
    var p_3: vec2<f32>;
    var C: f32;
    var g: vec2<f32>;
    var cs: f32;
    var cg: vec2<f32>;
    var d1_: f32;
    var d2_: f32;
    var cA: vec2<f32>;
    var cB: vec2<f32>;
    var idA: vec2<f32>;
    var idB: vec2<f32>;
    var y: i32;
    var x: i32;
    var id: vec2<f32>;
    var c_1: vec2<f32>;
    var param_7: vec2<f32>;
    var d: f32;
    var n_1: vec2<f32>;
    var e: f32;
    var jA: f32;
    var param_8: vec2<f32>;
    var jB: f32;
    var param_9: vec2<f32>;
    var rag: f32;
    var param_10: vec2<f32>;
    var kA: f32;
    var kB: f32;
    var crack: f32;
    var puff: f32;
    var hit: vec2<f32>;
    var hitCell: vec2<f32>;
    var y_1: i32;
    var x_1: i32;
    var cell_1: vec2<f32>;
    var site: vec2<f32>;
    var param_11: vec2<f32>;
    var age: f32;
    var param_12: vec2<f32>;
    var param_13: vec2<f32>;
    var struck: f32;
    var ga: f32;
    var grow: f32;
    var rad: f32;
    var d_1: vec2<f32>;
    var r: f32;
    var ck: f32;
    var da: f32;
    var pr: f32;
    var q: f32;
    var fw: f32;
    var fA: f32;
    var param_14: vec2<f32>;
    var fB: f32;
    var param_15: vec2<f32>;
    var end: f32;
    var aa: f32;
    var thr: f32;
    var solid: f32;
    var from_: vec4<f32>;
    var param_16: vec2<f32>;
    var param_17: vec2<f32>;
    var wall: vec4<f32>;
    var dh: vec2<f32>;
    var radial: f32;
    var ray: f32;
    var param_18: vec2<f32>;
    var line: f32;
    var to: vec4<f32>;
    var param_19: vec2<f32>;
    var edgeB: f32;
    var rimW: f32;
    var rim: f32;
    var shade: f32;
    var hole: vec4<f32>;
    var lit: f32;
    var param_20: vec4<f32>;
    var param_21: vec3<f32>;
    var param_22: f32;
    var col: vec4<f32>;
    var wisp: f32;
    var param_23: vec2<f32>;
    var param_24: vec2<f32>;
    var pa: f32;
    var param_25: vec4<f32>;
    var param_26: vec3<f32>;
    var param_27: f32;

    let _e162 = uniforms.progress;
    tp = (0.04f + (0.8f * _e162));
    let _e165 = (*uv_2);
    let _e167 = uniforms.ratio;
    p_3 = (_e165 * vec2<f32>(_e167, 1f));
    let _e171 = uniforms.spacing;
    C = _e171;
    let _e172 = p_3;
    let _e173 = C;
    g = floor((_e172 / vec2(_e173)));
    let _e177 = C;
    cs = (_e177 * 0.16f);
    let _e179 = p_3;
    let _e180 = cs;
    cg = floor((_e179 / vec2(_e180)));
    d1_ = 9f;
    d2_ = 9f;
    cA = vec2<f32>(0f, 0f);
    cB = vec2<f32>(0f, 0f);
    idA = vec2<f32>(0f, 0f);
    idB = vec2<f32>(0f, 0f);
    y = -1i;
    loop {
        let _e184 = y;
        if (_e184 <= 1i) {
            x = -1i;
            loop {
                let _e186 = x;
                if (_e186 <= 1i) {
                    let _e188 = cg;
                    let _e189 = x;
                    let _e191 = y;
                    id = (_e188 + vec2<f32>(f32(_e189), f32(_e191)));
                    let _e195 = id;
                    let _e198 = id;
                    param_7 = _e198;
                    let _e199 = hash2((&param_7));
                    let _e202 = cs;
                    c_1 = (((_e195 + vec2(0.25f)) + (_e199 * 0.5f)) * _e202);
                    let _e204 = p_3;
                    let _e205 = c_1;
                    d = length((_e204 - _e205));
                    let _e208 = d;
                    let _e209 = d1_;
                    if (_e208 < _e209) {
                        let _e211 = d1_;
                        d2_ = _e211;
                        let _e212 = cA;
                        cB = _e212;
                        let _e213 = idA;
                        idB = _e213;
                        let _e214 = d;
                        d1_ = _e214;
                        let _e215 = c_1;
                        cA = _e215;
                        let _e216 = id;
                        idA = _e216;
                    } else {
                        let _e217 = d;
                        let _e218 = d2_;
                        if (_e217 < _e218) {
                            let _e220 = d;
                            d2_ = _e220;
                            let _e221 = c_1;
                            cB = _e221;
                            let _e222 = id;
                            idB = _e222;
                        }
                    }
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e223 = x;
                    x = (_e223 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e225 = y;
            y = (_e225 + 1i);
        }
    }
    let _e227 = cB;
    let _e228 = cA;
    n_1 = normalize((_e227 - _e228));
    let _e231 = cA;
    let _e232 = cB;
    let _e235 = p_3;
    let _e237 = n_1;
    e = dot((((_e231 + _e232) * 0.5f) - _e235), _e237);
    let _e239 = cs;
    let _e241 = idA;
    param_8 = _e241;
    let _e242 = gl_hash((&param_8));
    jA = ((0.25f * _e239) * (_e242 - 0.5f));
    let _e245 = cs;
    let _e247 = idB;
    param_9 = _e247;
    let _e248 = gl_hash((&param_9));
    jB = ((0.25f * _e245) * (_e248 - 0.5f));
    let _e251 = C;
    let _e253 = p_3;
    let _e254 = C;
    param_10 = ((_e253 / vec2(_e254)) * 3f);
    let _e258 = noise((&param_10));
    rag = ((0.1f * _e251) * (_e258 - 0.5f));
    kA = -9f;
    kB = -9f;
    crack = -9f;
    puff = 0f;
    hit = vec2<f32>(0f, 0f);
    hitCell = vec2<f32>(0f, 0f);
    y_1 = -1i;
    loop {
        let _e261 = y_1;
        if (_e261 <= 1i) {
            x_1 = -1i;
            loop {
                let _e263 = x_1;
                if (_e263 <= 1i) {
                    let _e265 = g;
                    let _e266 = x_1;
                    let _e268 = y_1;
                    cell_1 = (_e265 + vec2<f32>(f32(_e266), f32(_e268)));
                    let _e272 = cell_1;
                    let _e275 = cell_1;
                    param_11 = _e275;
                    let _e276 = hash2((&param_11));
                    let _e279 = C;
                    site = (((_e272 + vec2(0.35f)) + (_e276 * 0.3f)) * _e279);
                    let _e281 = tp;
                    let _e282 = site;
                    let _e284 = uniforms.ratio;
                    let _e287 = cell_1;
                    param_12 = _e287;
                    param_13 = (_e282 / vec2<f32>(_e284, 1f));
                    let _e288 = strikeTime((&param_12), (&param_13));
                    age = (_e281 - _e288);
                    let _e290 = age;
                    struck = step(0f, _e290);
                    let _e292 = age;
                    ga = clamp((_e292 / 0.3f), 0f, 1f);
                    let _e295 = ga;
                    let _e298 = ga;
                    let _e300 = ga;
                    grow = ((0.2f * smoothstep(0f, 0.15f, _e295)) + ((0.8f * _e298) * _e300));
                    let _e303 = C;
                    let _e304 = grow;
                    let _e308 = rag;
                    let _e310 = struck;
                    let _e312 = struck;
                    rad = ((((_e303 * (0.06f + (0.9f * _e304))) + _e308) * _e310) - (9f * (1f - _e312)));
                    let _e316 = kA;
                    let _e317 = rad;
                    let _e318 = cA;
                    let _e319 = site;
                    let _e323 = jA;
                    kA = max(_e316, ((_e317 - length((_e318 - _e319))) - _e323));
                    let _e326 = kB;
                    let _e327 = rad;
                    let _e328 = cB;
                    let _e329 = site;
                    let _e333 = jB;
                    kB = max(_e326, ((_e327 - length((_e328 - _e329))) - _e333));
                    let _e336 = p_3;
                    let _e337 = site;
                    d_1 = (_e336 - _e337);
                    let _e339 = d_1;
                    r = length(_e339);
                    let _e341 = rad;
                    let _e342 = C;
                    let _e344 = age;
                    let _e348 = C;
                    let _e351 = r;
                    ck = (min((_e341 + ((_e342 * 0.55f) * smoothstep(0f, 0.06f, _e344))), (1.25f * _e348)) - _e351);
                    let _e353 = ck;
                    let _e354 = crack;
                    if (_e353 > _e354) {
                        let _e356 = ck;
                        crack = _e356;
                        let _e357 = site;
                        hit = _e357;
                        let _e358 = cell_1;
                        hitCell = _e358;
                    }
                    let _e359 = age;
                    da = clamp((_e359 / 0.16f), 0f, 1f);
                    let _e362 = C;
                    let _e364 = da;
                    let _e367 = d_1[1u];
                    d_1[1u] = (_e367 + ((_e362 * 0.25f) * _e364));
                    let _e370 = C;
                    let _e371 = da;
                    pr = (_e370 * (0.3f + (0.6f * _e371)));
                    let _e375 = d_1;
                    let _e376 = d_1;
                    let _e378 = pr;
                    let _e379 = pr;
                    q = max((1f - (dot(_e375, _e376) / (_e378 * _e379))), 0f);
                    let _e384 = puff;
                    let _e385 = q;
                    let _e386 = da;
                    let _e389 = age;
                    puff = max(_e384, ((_e385 * (1f - _e386)) * smoothstep(0f, 0.015f, _e389)));
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e393 = x_1;
                    x_1 = (_e393 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e395 = y_1;
            y_1 = (_e395 + 1i);
        }
    }
    let _e397 = C;
    fw = (0.07f * _e397);
    let _e399 = kA;
    let _e400 = fw;
    let _e404 = uniforms.progress;
    let _e406 = idA;
    param_14 = (_e406 + vec2(9f));
    let _e409 = gl_hash((&param_14));
    fA = max(clamp((_e399 / _e400), 0f, 1f), smoothstep(0f, 0.08f, ((_e404 - 0.82f) - (0.08f * _e409))));
    let _e414 = kB;
    let _e415 = fw;
    let _e419 = uniforms.progress;
    let _e421 = idB;
    param_15 = (_e421 + vec2(9f));
    let _e424 = gl_hash((&param_15));
    fB = max(clamp((_e414 / _e415), 0f, 1f), smoothstep(0f, 0.08f, ((_e419 - 0.82f) - (0.08f * _e424))));
    let _e430 = uniforms.progress;
    end = (1f - smoothstep(0.85f, 1f, _e430));
    aa = 0.0015f;
    let _e433 = aa;
    let _e435 = cs;
    let _e437 = fA;
    thr = mix(-(_e433), (1.3f * _e435), _e437);
    let _e439 = thr;
    let _e440 = aa;
    let _e442 = thr;
    let _e443 = e;
    let _e445 = fA;
    solid = (smoothstep((_e439 - _e440), _e442, _e443) * (1f - step(1f, _e445)));
    let _e449 = (*uv_2);
    let _e450 = fA;
    let _e452 = fA;
    param_16 = (_e449 + vec2<f32>(0f, ((0.05f * _e450) * _e452)));
    let _e456 = mirror((&param_16));
    param_17 = _e456;
    let _e457 = getFromColor((&param_17));
    from_ = _e457;
    let _e458 = from_;
    wall = _e458;
    let _e459 = fA;
    let _e462 = wall;
    let _e464 = (_e462.xyz * (1f - (0.25f * _e459)));
    wall[0u] = _e464.x;
    wall[1u] = _e464.y;
    wall[2u] = _e464.z;
    let _e471 = p_3;
    let _e472 = hit;
    dh = ((_e471 - _e472) + vec2(0.00001f));
    let _e477 = n_1[1u];
    let _e480 = n_1[0u];
    let _e482 = dh;
    radial = abs(dot(vec2<f32>(-(_e477), _e480), normalize(_e482)));
    let _e487 = dh[1u];
    let _e489 = dh[0u];
    let _e492 = hitCell;
    param_18 = (_e492 + vec2(7f));
    let _e495 = gl_hash((&param_18));
    ray = abs((fract(((atan2(_e487, _e489) * 1.1140846f) + _e495)) - 0.5f));
    let _e500 = aa;
    let _e502 = aa;
    let _e504 = e;
    let _e507 = radial;
    let _e510 = ray;
    line = (((1f - smoothstep((0.6f * _e500), (1.6f * _e502), _e504)) * smoothstep(0.45f, 0.65f, _e507)) * (1f - smoothstep(0.12f, 0.2f, _e510)));
    let _e514 = line;
    let _e516 = C;
    let _e518 = crack;
    let _e521 = fA;
    let _e526 = wall;
    let _e528 = (_e526.xyz * (1f - (((0.75f * _e514) * smoothstep(0f, (0.35f * _e516), _e518)) * (1f - step(1f, _e521)))));
    wall[0u] = _e528.x;
    wall[1u] = _e528.y;
    wall[2u] = _e528.z;
    let _e535 = (*uv_2);
    param_19 = _e535;
    let _e536 = getToColor((&param_19));
    to = _e536;
    let _e537 = fB;
    let _e540 = end;
    edgeB = ((1f - smoothstep(0f, 0.5f, _e537)) * _e540);
    let _e542 = C;
    let _e544 = n_1;
    rimW = ((0.035f * _e542) * (0.7f + (0.8f * max(dot(-(_e544), vec2<f32>(0f, -1f)), 0f))));
    let _e551 = rimW;
    let _e552 = aa;
    let _e554 = rimW;
    let _e555 = e;
    let _e558 = edgeB;
    rim = ((1f - smoothstep((_e551 - _e552), _e554, _e555)) * _e558);
    let _e560 = rimW;
    let _e561 = rimW;
    let _e562 = C;
    let _e565 = e;
    let _e568 = edgeB;
    shade = ((1f - smoothstep(_e560, (_e561 + (0.08f * _e562)), _e565)) * _e568);
    let _e570 = to;
    let _e572 = shade;
    let _e575 = (_e570.xyz * (1f - (0.5f * _e572)));
    let _e577 = to[3u];
    hole = vec4<f32>(_e575.x, _e575.y, _e575.z, _e577);
    let _e582 = n_1;
    lit = (0.7f + (0.3f * dot(-(_e582), vec2<f32>(-0.6f, 0.8f))));
    let _e588 = uniforms.plaster;
    let _e590 = lit;
    let _e592 = rim;
    let _e595 = uniforms.plaster[3u];
    let _e597 = hole;
    param_20 = _e597;
    param_21 = (_e588.xyz * _e590);
    param_22 = (_e592 * _e595);
    let _e598 = over((&param_20), (&param_21), (&param_22));
    hole = _e598;
    let _e599 = hole;
    let _e600 = wall;
    let _e601 = solid;
    col = mix(_e599, _e600, vec4(_e601));
    let _e604 = p_3;
    let _e605 = C;
    let _e609 = tp;
    param_23 = (((_e604 / vec2(_e605)) * 5f) + vec2<f32>(0f, (_e609 * 6f)));
    let _e613 = noise((&param_23));
    let _e615 = p_3;
    let _e616 = C;
    let _e620 = tp;
    param_24 = (((_e615 / vec2(_e616)) * 11f) - vec2((_e620 * 4f)));
    let _e624 = noise((&param_24));
    wisp = ((0.65f * _e613) + (0.35f * _e624));
    let _e627 = puff;
    let _e629 = uniforms.dust;
    let _e631 = wisp;
    let _e636 = end;
    pa = ((0.75f * smoothstep(0.08f, 0.6f, ((_e627 * _e629) * (0.3f + _e631)))) * _e636);
    let _e638 = pa;
    let _e641 = uniforms.plaster[3u];
    let _e643 = col;
    param_25 = _e643;
    let _e645 = uniforms.plaster;
    param_26 = _e645.xyz;
    param_27 = (_e638 * _e641);
    let _e647 = over((&param_25), (&param_26), (&param_27));
    return _e647;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.spacing = params.spacing;
    uniforms.dust = params.dust;
    uniforms.plaster = params.plaster;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
