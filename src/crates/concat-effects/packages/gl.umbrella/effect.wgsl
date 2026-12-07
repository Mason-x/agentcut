// Adapted from gl-transitions@3.7.0 (Umbrella)
struct Params {
    ribs: f32,
    shading: f32,
    spin: f32,
    metal: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    ribs: i32,
    shading: f32,
    spin: f32,
    metal: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn getFromColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn getToColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn hemGap(l: ptr<function, vec2<f32>>, u: ptr<function, f32>, R: ptr<function, f32>, sag: ptr<function, f32>, n: ptr<function, f32>) -> f32 {
    var chord: f32;
    var tilt: f32;

    let _e90 = (*R);
    let _e91 = (*n);
    chord = (_e90 * cos((3.1415927f / _e91)));
    let _e95 = chord;
    let _e97 = (*sag);
    let _e99 = (*u);
    let _e102 = (*l)[0u];
    let _e103 = (*n);
    let _e107 = chord;
    let _e109 = (*n);
    tilt = ((((2f * _e95) * _e97) * _e99) / max((_e102 * tan((3.1415927f / _e103))), (((0.3f * _e107) * tan((3.1415927f / _e109))) + 0.0001f)));
    let _e116 = chord;
    let _e117 = (*sag);
    let _e118 = (*u);
    let _e119 = (*u);
    let _e126 = (*l)[0u];
    let _e128 = tilt;
    let _e129 = tilt;
    return (((_e116 * (1f - (_e117 * (1f - (_e118 * _e119))))) - _e126) / sqrt((1f + (_e128 * _e129))));
}

fn across(l_1: ptr<function, vec2<f32>>, n_1: ptr<function, f32>) -> f32 {
    let _e86 = (*l_1)[1u];
    let _e88 = (*l_1)[0u];
    let _e90 = (*n_1);
    return clamp((_e86 / (max(_e88, 0.0001f) * tan((3.1415927f / _e90)))), -1f, 1f);
}

fn rot(v: ptr<function, vec2<f32>>, a: ptr<function, f32>) -> vec2<f32> {
    var c: f32;
    var s: f32;

    let _e87 = (*a);
    c = cos(_e87);
    let _e89 = (*a);
    s = sin(_e89);
    let _e91 = c;
    let _e93 = (*v)[0u];
    let _e95 = s;
    let _e97 = (*v)[1u];
    let _e100 = s;
    let _e102 = (*v)[0u];
    let _e104 = c;
    let _e106 = (*v)[1u];
    return vec2<f32>(((_e91 * _e93) - (_e95 * _e97)), ((_e100 * _e102) + (_e104 * _e106)));
}

fn panelAt(q: ptr<function, vec2<f32>>, n_2: ptr<function, f32>) -> vec3<f32> {
    var th: f32;
    var local: f32;
    var a_1: f32;
    var param: vec2<f32>;
    var param_1: f32;

    let _e91 = (*q)[0u];
    let _e94 = (*q)[1u];
    if ((abs(_e91) + abs(_e94)) < 0.00001f) {
        local = 0f;
    } else {
        let _e99 = (*q)[1u];
        let _e101 = (*q)[0u];
        local = atan2(_e99, _e101);
    }
    let _e103 = local;
    th = _e103;
    let _e104 = th;
    let _e105 = (*n_2);
    let _e112 = (*n_2);
    a_1 = (((floor((((_e104 * _e105) / 6.2831855f) + 0.5f)) * 2f) * 3.1415927f) / _e112);
    let _e114 = a_1;
    let _e116 = (*q);
    param = _e116;
    param_1 = -(_e114);
    let _e117 = rot((&param), (&param_1));
    let _e118 = a_1;
    return vec3<f32>(_e117.x, _e117.y, _e118);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var asp: vec2<f32>;
    var q_1: vec2<f32>;
    var n_3: f32;
    var o: f32;
    var pop: f32;
    var v_1: f32;
    var rise: f32;
    var g: f32;
    var dome: f32;
    var size: f32;
    var k: f32;
    var rEnd: f32;
    var R_1: f32;
    var sag_1: f32;
    var turn: f32;
    var qc: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: f32;
    var panel: vec3<f32>;
    var param_4: vec2<f32>;
    var param_5: f32;
    var l_2: vec2<f32>;
    var u_1: f32;
    var param_6: vec2<f32>;
    var param_7: f32;
    var X: f32;
    var e: f32;
    var param_8: vec2<f32>;
    var param_9: f32;
    var param_10: f32;
    var param_11: f32;
    var param_12: f32;
    var cov: f32;
    var height: f32;
    var sp: vec3<f32>;
    var param_13: vec2<f32>;
    var param_14: f32;
    var param_15: vec2<f32>;
    var param_16: f32;
    var se: f32;
    var param_17: vec2<f32>;
    var param_18: f32;
    var param_19: vec2<f32>;
    var param_20: f32;
    var param_21: f32;
    var param_22: f32;
    var param_23: f32;
    var soft: f32;
    var shadow: f32;
    var rho: f32;
    var bulge: f32;
    var over: f32;
    var tuv: vec2<f32>;
    var fabric: vec4<f32>;
    var param_24: vec2<f32>;
    var w: f32;
    var crease: f32;
    var grad: vec2<f32>;
    var nrm: vec3<f32>;
    var param_25: vec2<f32>;
    var param_26: f32;
    var L: vec3<f32>;
    var lit: f32;
    var H: vec3<f32>;
    var sheen: f32;
    var px: f32;
    var rib: f32;
    var seam: f32;
    var ridge: f32;
    var stitch: f32;
    var col: vec3<f32>;
    var from_: vec4<f32>;
    var param_27: vec2<f32>;
    var c_1: vec4<f32>;
    var tip: vec2<f32>;
    var tipR: f32;
    var ball: f32;
    var shine: f32;
    var param_28: vec2<f32>;
    var param_29: f32;
    var r: f32;
    var cone: f32;
    var cap: f32;
    var local_1: vec4<f32>;

    let _e169 = uniforms.ratio;
    asp = vec2<f32>(_e169, 1f);
    let _e171 = (*uv_2);
    let _e174 = asp;
    q_1 = ((_e171 - vec2(0.5f)) * _e174);
    let _e177 = uniforms.ribs;
    n_3 = max(f32(_e177), 5f);
    let _e181 = uniforms.progress;
    o = clamp((_e181 / 0.46f), 0f, 1f);
    let _e184 = o;
    let _e186 = o;
    o = (_e186 * sqrt(_e184));
    let _e188 = o;
    let _e190 = o;
    let _e193 = o;
    pop = (1f + (((_e188 - 1f) * (_e190 - 1f)) * ((2.4f * (_e193 - 1f)) + 1.4f)));
    let _e200 = uniforms.progress;
    v_1 = clamp(((_e200 - 0.34f) / 0.66f), 0f, 1f);
    let _e204 = v_1;
    let _e205 = v_1;
    let _e207 = v_1;
    rise = ((_e204 * _e205) * (3f - (2f * _e207)));
    let _e211 = v_1;
    g = smoothstep(0.3f, 1f, _e211);
    let _e213 = g;
    dome = (1f - _e213);
    let _e216 = uniforms.ratio;
    size = min(_e216, 1f);
    let _e218 = size;
    k = (0.42f * _e218);
    let _e220 = asp;
    let _e223 = n_3;
    rEnd = ((0.54f * length(_e220)) / cos((3.1415927f / _e223)));
    let _e227 = k;
    let _e228 = pop;
    let _e230 = rEnd;
    let _e231 = rise;
    let _e232 = rise;
    R_1 = mix((_e227 * _e228), _e230, (_e231 * _e232));
    let _e235 = pop;
    let _e238 = g;
    sag_1 = mix(mix(0.75f, 0.09f, smoothstep(0.15f, 0.9f, _e235)), 0f, _e238);
    let _e241 = uniforms.spin;
    let _e242 = o;
    let _e244 = o;
    let _e247 = v_1;
    let _e249 = v_1;
    let _e253 = dome;
    turn = (_e241 * (((1f - _e242) * (1f - _e244)) - (((0.12f * _e247) * sin((6.2831855f * _e249))) * _e253)));
    let _e257 = q_1;
    param_2 = _e257;
    let _e258 = turn;
    param_3 = _e258;
    let _e259 = rot((&param_2), (&param_3));
    qc = _e259;
    let _e260 = qc;
    param_4 = _e260;
    let _e261 = n_3;
    param_5 = _e261;
    let _e262 = panelAt((&param_4), (&param_5));
    panel = _e262;
    let _e263 = panel;
    l_2 = _e263.xy;
    let _e265 = l_2;
    param_6 = _e265;
    let _e266 = n_3;
    param_7 = _e266;
    let _e267 = across((&param_6), (&param_7));
    u_1 = _e267;
    let _e268 = R_1;
    let _e269 = n_3;
    let _e273 = sag_1;
    let _e274 = u_1;
    let _e275 = u_1;
    X = ((_e268 * cos((3.1415927f / _e269))) * (1f - (_e273 * (1f - (_e274 * _e275)))));
    let _e281 = l_2;
    param_8 = _e281;
    let _e282 = u_1;
    param_9 = _e282;
    let _e283 = R_1;
    param_10 = _e283;
    let _e284 = sag_1;
    param_11 = _e284;
    let _e285 = n_3;
    param_12 = _e285;
    let _e286 = hemGap((&param_8), (&param_9), (&param_10), (&param_11), (&param_12));
    e = _e286;
    let _e287 = e;
    let _e289 = R_1;
    cov = (smoothstep(-0.002f, 0.002f, _e287) * smoothstep(0f, 0.01f, _e289));
    let _e292 = rise;
    let _e294 = dome;
    height = ((0.4f + _e292) * _e294);
    let _e296 = q_1;
    let _e297 = height;
    let _e299 = size;
    param_13 = (_e296 - ((vec2<f32>(0.04f, -0.06f) * _e297) * _e299));
    let _e302 = turn;
    param_14 = _e302;
    let _e303 = rot((&param_13), (&param_14));
    param_15 = _e303;
    let _e304 = n_3;
    param_16 = _e304;
    let _e305 = panelAt((&param_15), (&param_16));
    sp = _e305;
    let _e306 = sp;
    param_17 = _e306.xy;
    let _e308 = n_3;
    param_18 = _e308;
    let _e309 = across((&param_17), (&param_18));
    let _e310 = sp;
    param_19 = _e310.xy;
    param_20 = _e309;
    let _e312 = R_1;
    param_21 = _e312;
    let _e313 = sag_1;
    param_22 = _e313;
    let _e314 = n_3;
    param_23 = _e314;
    let _e315 = hemGap((&param_19), (&param_20), (&param_21), (&param_22), (&param_23));
    se = _e315;
    let _e316 = height;
    let _e319 = size;
    soft = ((0.015f + (0.05f * _e316)) * _e319);
    let _e322 = uniforms.shading;
    let _e324 = dome;
    let _e326 = size;
    let _e328 = R_1;
    let _e331 = soft;
    let _e333 = soft;
    let _e334 = se;
    shadow = ((((0.55f * _e322) * _e324) * smoothstep(0f, (0.15f * _e326), _e328)) * smoothstep(-(_e331), _e333, _e334));
    let _e338 = l_2[0u];
    let _e339 = X;
    rho = clamp((_e338 / max(_e339, 0.001f)), 0f, 1f);
    let _e343 = rho;
    let _e344 = rho;
    bulge = (1f - (0.16f * (1f - (_e343 * _e344))));
    let _e349 = k;
    let _e351 = R_1;
    over = (((1.1f * _e349) / max(_e351, 0.001f)) - 1f);
    let _e355 = over;
    let _e356 = over;
    let _e357 = over;
    over = (0.5f * (_e355 + sqrt(((_e356 * _e357) + 0.01f))));
    let _e363 = qc;
    let _e364 = over;
    let _e366 = bulge;
    let _e368 = g;
    let _e371 = asp;
    tuv = (vec2(0.5f) + ((_e363 * mix(((1f + _e364) * _e366), 1f, _e368)) / _e371));
    let _e375 = tuv;
    let _e376 = vec2(2f);
    tuv = (vec2(1f) - abs((vec2(1f) - (_e375 - (floor((_e375 / _e376)) * _e376)))));
    let _e386 = tuv;
    param_24 = _e386;
    let _e387 = getToColor((&param_24));
    fabric = _e387;
    let _e388 = size;
    let _e390 = R_1;
    let _e392 = dome;
    w = (smoothstep(0f, (0.05f * _e388), _e390) * _e392);
    let _e394 = u_1;
    let _e397 = rho;
    let _e400 = rho;
    let _e404 = u_1;
    let _e407 = rho;
    let _e409 = rho;
    crease = ((((cos((17f * _e394)) * (1f - _e397)) * (1f - _e400)) * 0.3f) + (((cos((9f * _e404)) * _e407) * _e409) * 0.06f));
    let _e413 = w;
    let _e414 = rho;
    let _e416 = rho;
    let _e419 = sag_1;
    let _e422 = u_1;
    let _e424 = rho;
    let _e428 = crease;
    grad = (vec2<f32>((-0.15f - ((0.75f * _e414) * _e416)), ((((0.35f + (1.6f * _e419)) * _e422) * (0.3f + (0.7f * _e424))) + _e428)) * _e413);
    let _e433 = panel[2u];
    let _e434 = turn;
    let _e436 = grad;
    param_25 = _e436;
    param_26 = (_e433 - _e434);
    let _e437 = rot((&param_25), (&param_26));
    let _e438 = -(_e437);
    nrm = normalize(vec3<f32>(_e438.x, _e438.y, 1f));
    L = vec3<f32>(-0.42426407f, 0.56568545f, 0.70710677f);
    let _e443 = nrm;
    let _e444 = L;
    let _e448 = L[2u];
    let _e451 = uniforms.shading;
    lit = mix(1f, (max(dot(_e443, _e444), 0f) / _e448), (0.8f * _e451));
    let _e454 = L;
    H = normalize((_e454 + vec3<f32>(0f, 0f, 1f)));
    let _e457 = nrm;
    let _e458 = H;
    let _e463 = H[2u];
    sheen = (pow(max(dot(_e457, _e458), 0f), 40f) - pow(_e463, 40f));
    let _e467 = l_2[0u];
    let _e468 = n_3;
    px = (_e467 * sin((3.1415927f / _e468)));
    let _e472 = u_1;
    let _e475 = px;
    rib = ((1f - abs(_e472)) * _e475);
    let _e477 = rib;
    let _e480 = px;
    seam = ((1f - smoothstep(0.001f, 0.004f, _e477)) * smoothstep(0f, 0.03f, _e480));
    let _e483 = rib;
    let _e486 = rib;
    let _e489 = px;
    ridge = (((1f - smoothstep(0.004f, 0.02f, _e483)) * smoothstep(0.002f, 0.006f, _e486)) * smoothstep(0f, 0.06f, _e489));
    let _e492 = e;
    stitch = (1f - smoothstep(0.001f, 0.0025f, abs((_e492 - 0.012f))));
    let _e497 = fabric;
    let _e499 = lit;
    let _e502 = uniforms.shading;
    let _e503 = w;
    let _e505 = seam;
    let _e507 = stitch;
    col = ((_e497.xyz * _e499) * (1f - ((_e502 * _e503) * ((0.45f * _e505) + (0.18f * _e507)))));
    let _e514 = uniforms.shading;
    let _e515 = w;
    let _e517 = sheen;
    let _e520 = ridge;
    let _e523 = e;
    let _e529 = col;
    col = (_e529 + vec3(((_e514 * _e515) * (((0.18f * max(_e517, 0f)) + (0.07f * _e520)) + (0.07f * (1f - smoothstep(0f, 0.012f, _e523)))))));
    let _e532 = (*uv_2);
    param_27 = _e532;
    let _e533 = getFromColor((&param_27));
    from_ = _e533;
    let _e534 = from_;
    let _e537 = from_[3u];
    let _e539 = shadow;
    let _e541 = ((_e534.xyz * _e537) * (1f - _e539));
    let _e543 = from_[3u];
    c_1 = vec4<f32>(_e541.x, _e541.y, _e541.z, _e543);
    let _e548 = l_2;
    let _e549 = R_1;
    let _e550 = n_3;
    let _e554 = l_2[1u];
    let _e557 = n_3;
    tip = (_e548 - (vec2<f32>(cos((3.1415927f / _e550)), (select(1f, -1f, (_e554 < 0f)) * sin((3.1415927f / _e557)))) * _e549));
    let _e564 = size;
    let _e566 = w;
    tipR = ((0.009f * _e564) * _e566);
    let _e568 = tipR;
    let _e570 = tipR;
    let _e571 = tip;
    let _e575 = w;
    ball = ((1f - smoothstep((_e568 - 0.002f), _e570, length(_e571))) * smoothstep(0.2f, 0.6f, _e575));
    let _e579 = panel[2u];
    let _e580 = turn;
    let _e582 = tip;
    param_28 = _e582;
    param_29 = (_e579 - _e580);
    let _e583 = rot((&param_28), (&param_29));
    let _e584 = tipR;
    let _e588 = L;
    shine = (0.7f + (0.5f * max(dot((_e583 / vec2(max(_e584, 0.001f))), _e588.xy), 0f)));
    let _e594 = c_1;
    let _e596 = uniforms.metal;
    let _e598 = shine;
    let _e599 = (_e596.xyz * _e598);
    let _e604 = ball;
    let _e607 = uniforms.metal[3u];
    c_1 = mix(_e594, vec4<f32>(_e599.x, _e599.y, _e599.z, 1f), vec4((_e604 * _e607)));
    let _e611 = c_1;
    let _e612 = col;
    let _e614 = fabric[3u];
    let _e615 = (_e612 * _e614);
    let _e617 = fabric[3u];
    let _e622 = cov;
    c_1 = mix(_e611, vec4<f32>(_e615.x, _e615.y, _e615.z, _e617), vec4(_e622));
    let _e625 = q_1;
    let _e627 = size;
    let _e629 = w;
    r = (length(_e625) / (((0.022f * _e627) * _e629) + 0.0001f));
    let _e633 = q_1;
    let _e634 = q_1;
    let _e639 = L;
    let _e643 = r;
    let _e647 = r;
    cone = ((0.75f + ((0.45f * dot((_e633 / vec2(max(length(_e634), 0.0001f))), _e639.xy)) * min(_e643, 1f))) + (0.35f * (1f - smoothstep(0.25f, 0.4f, _e647))));
    let _e652 = r;
    let _e655 = w;
    cap = ((1f - smoothstep(0.88f, 1f, _e652)) * smoothstep(0f, 0.2f, _e655));
    let _e658 = c_1;
    let _e660 = uniforms.metal;
    let _e662 = cone;
    let _e663 = (_e660.xyz * _e662);
    let _e668 = cap;
    let _e671 = uniforms.metal[3u];
    let _e673 = cov;
    c_1 = mix(_e658, vec4<f32>(_e663.x, _e663.y, _e663.z, 1f), vec4(((_e668 * _e671) * _e673)));
    let _e678 = c_1[3u];
    if (_e678 > 0f) {
        let _e680 = c_1;
        let _e683 = c_1[3u];
        let _e685 = (_e680.xyz / vec3(_e683));
        let _e687 = c_1[3u];
        local_1 = vec4<f32>(_e685.x, _e685.y, _e685.z, _e687);
    } else {
        local_1 = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e692 = local_1;
    return _e692;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.ribs = i32(round(params.ribs));
    uniforms.shading = params.shading;
    uniforms.spin = params.spin;
    uniforms.metal = params.metal;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
