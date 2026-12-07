// Adapted from gl-transitions@3.7.0 (WaveWipe)
struct Params {
    direction_x: f32,
    direction_y: f32,
    curl: f32,
    foam: f32,
    refraction: f32,
    water: vec4<f32>,
    foam_color: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    direction: vec2<f32>,
    curl: f32,
    foam: f32,
    refraction: f32,
    water: vec4<f32>,
    foamColor: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn getToColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn mirror(v: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e88 = (*v);
    let _e89 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e88 - (floor((_e88 / _e89)) * _e89)))));
}

fn hash12(v_1: ptr<function, vec2<f32>>) -> f32 {
    var v3_: vec3<f32>;

    let _e89 = (*v_1);
    v3_ = fract((_e89.xyx * 0.1031f));
    let _e93 = v3_;
    let _e94 = v3_;
    let _e99 = v3_;
    v3_ = (_e99 + vec3(dot(_e93, (_e94.yzx + vec3(33.33f)))));
    let _e103 = v3_[0u];
    let _e105 = v3_[1u];
    let _e108 = v3_[2u];
    return fract(((_e103 + _e105) * _e108));
}

fn droplets(q: ptr<function, vec2<f32>>, cell: ptr<function, f32>, density: ptr<function, f32>, seed: ptr<function, f32>) -> f32 {
    var g: vec2<f32>;
    var id: vec2<f32>;
    var param: vec2<f32>;
    var r: f32;
    var param_1: vec2<f32>;
    var c: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var px: f32;

    let _e100 = (*q);
    let _e101 = (*cell);
    g = (_e100 / vec2(_e101));
    let _e104 = g;
    id = floor(_e104);
    let _e106 = id;
    let _e107 = (*seed);
    param = (_e106 + vec2(_e107));
    let _e110 = hash12((&param));
    let _e111 = (*density);
    if (_e110 >= _e111) {
        return 0f;
    }
    let _e113 = id;
    let _e114 = (*seed);
    param_1 = ((_e113 + vec2(_e114)) + vec2(4.7f));
    let _e119 = hash12((&param_1));
    r = (0.1f + (0.2f * _e119));
    let _e122 = id;
    let _e125 = r;
    let _e127 = id;
    let _e128 = (*seed);
    param_2 = ((_e127 + vec2(_e128)) + vec2(1.3f));
    let _e133 = hash12((&param_2));
    let _e134 = id;
    let _e135 = (*seed);
    param_3 = ((_e134 + vec2(_e135)) + vec2(8.1f));
    let _e140 = hash12((&param_3));
    c = ((_e122 + vec2(0.5f)) + (((vec2<f32>(_e133, _e140) * 2f) - vec2(1f)) * (0.45f - _e125)));
    let _e147 = (*cell);
    px = (0.002f / _e147);
    let _e149 = r;
    let _e150 = px;
    let _e152 = r;
    let _e153 = px;
    let _e155 = g;
    let _e156 = c;
    return (1f - smoothstep((_e149 - _e150), (_e152 + _e153), length((_e155 - _e156))));
}

fn getFromColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn vnoise(v_2: ptr<function, vec2<f32>>) -> f32 {
    var i: vec2<f32>;
    var f: vec2<f32>;
    var param_4: vec2<f32>;
    var param_5: vec2<f32>;
    var param_6: vec2<f32>;
    var param_7: vec2<f32>;

    let _e94 = (*v_2);
    i = floor(_e94);
    let _e96 = (*v_2);
    f = fract(_e96);
    let _e98 = f;
    let _e99 = f;
    let _e101 = f;
    f = ((_e98 * _e99) * (vec2(3f) - (_e101 * 2f)));
    let _e106 = i;
    param_4 = _e106;
    let _e107 = hash12((&param_4));
    let _e108 = i;
    param_5 = (_e108 + vec2<f32>(1f, 0f));
    let _e110 = hash12((&param_5));
    let _e112 = f[0u];
    let _e114 = i;
    param_6 = (_e114 + vec2<f32>(0f, 1f));
    let _e116 = hash12((&param_6));
    let _e117 = i;
    param_7 = (_e117 + vec2<f32>(1f, 1f));
    let _e119 = hash12((&param_7));
    let _e121 = f[0u];
    let _e124 = f[1u];
    return mix(mix(_e107, _e110, _e112), mix(_e116, _e119, _e121), _e124);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var t: f32;
    var dir: vec2<f32>;
    var local: vec2<f32>;
    var up: vec2<f32>;
    var e: f32;
    var w: f32;
    var p: vec2<f32>;
    var q_1: vec2<f32>;
    var E: f32;
    var R: f32;
    var Rb: f32;
    var tipAngle: f32;
    var travel: f32;
    var C: vec2<f32>;
    var d: vec2<f32>;
    var r_1: f32;
    var ang: f32;
    var k: f32;
    var rIn: f32;
    var curled: bool;
    var s: f32;
    var face: f32;
    var behind: f32;
    var wet: f32;
    var local_1: f32;
    var lip: f32;
    var local_2: f32;
    var n: f32;
    var param_8: vec2<f32>;
    var a: vec4<f32>;
    var param_9: vec2<f32>;
    var gap: f32;
    var shade: f32;
    var fwd: f32;
    var zone: f32;
    var sq: vec2<f32>;
    var thin: f32;
    var spray: f32;
    var param_10: vec2<f32>;
    var param_11: f32;
    var param_12: f32;
    var param_13: f32;
    var param_14: vec2<f32>;
    var param_15: f32;
    var param_16: f32;
    var param_17: f32;
    var mist: f32;
    var band: f32;
    var bend: f32;
    var off: vec2<f32>;
    var b: vec4<f32>;
    var param_18: vec2<f32>;
    var param_19: vec2<f32>;
    var luma: f32;
    var tinted: vec3<f32>;
    var local_3: f32;
    var crest: f32;
    var local_4: f32;
    var churn: f32;
    var c_1: vec4<f32>;
    var local_5: vec4<f32>;
    var phi_290_: bool;
    var phi_291_: bool;

    let _e150 = uniforms.progress;
    t = _e150;
    let _e152 = uniforms.direction;
    if (length(_e152) > 0f) {
        let _e156 = uniforms.direction;
        local = normalize(_e156);
    } else {
        local = vec2<f32>(1f, 0f);
    }
    let _e158 = local;
    dir = _e158;
    let _e160 = dir[1u];
    let _e163 = dir[0u];
    up = vec2<f32>(-(_e160), _e163);
    let _e166 = up[1u];
    let _e167 = (_e166 < 0f);
    phi_291_ = _e167;
    if !(_e167) {
        let _e170 = up[1u];
        let _e171 = (_e170 == 0f);
        phi_290_ = _e171;
        if _e171 {
            let _e173 = up[0u];
            phi_290_ = (_e173 > 0f);
        }
        let _e176 = phi_290_;
        phi_291_ = _e176;
    }
    let _e178 = phi_291_;
    if _e178 {
        let _e179 = up;
        up = -(_e179);
    }
    let _e182 = dir[0u];
    let _e185 = uniforms.ratio;
    let _e188 = dir[1u];
    e = (0.5f * ((abs(_e182) * _e185) + abs(_e188)));
    let _e193 = up[0u];
    let _e196 = uniforms.ratio;
    let _e199 = up[1u];
    w = (0.5f * ((abs(_e193) * _e196) + abs(_e199)));
    let _e203 = (*uv_2);
    let _e207 = uniforms.ratio;
    let _e210 = w;
    p = (((_e203 - vec2(0.5f)) * vec2<f32>(_e207, 1f)) / vec2((2f * _e210)));
    let _e214 = p;
    let _e215 = dir;
    let _e217 = p;
    let _e218 = up;
    q_1 = vec2<f32>(dot(_e214, _e215), (dot(_e217, _e218) + 0.5f));
    let _e222 = e;
    let _e223 = w;
    E = (_e222 / (2f * _e223));
    let _e227 = uniforms.curl;
    R = max(_e227, 0.01f);
    let _e229 = R;
    Rb = (0.5f * _e229);
    let _e231 = t;
    tipAngle = (3.1415927f * (0.08f - (0.5f * smoothstep(0f, 0.85f, _e231))));
    let _e236 = t;
    let _e237 = t;
    let _e238 = t;
    let _e240 = t;
    travel = mix(_e236, ((_e237 * _e238) * (3f - (2f * _e240))), 0.25f);
    let _e245 = E;
    let _e247 = R;
    let _e250 = E;
    let _e251 = Rb;
    let _e255 = travel;
    let _e257 = R;
    C = vec2<f32>(mix(((-(_e245) - _e247) - 0.25f), (((_e250 + _e251) + 0.35f) + 0.4f), _e255), (1.02f - _e257));
    let _e260 = q_1;
    let _e261 = C;
    d = (_e260 - _e261);
    let _e264 = d[0u];
    if (_e264 == 0f) {
        d[0u] = 0.000001f;
    }
    let _e267 = d;
    r_1 = length(_e267);
    let _e270 = d[1u];
    let _e272 = d[0u];
    ang = atan2(_e270, _e272);
    let _e274 = ang;
    let _e275 = tipAngle;
    let _e277 = tipAngle;
    k = clamp(((_e274 - _e275) / (3.1415927f - _e277)), 0f, 1f);
    let _e281 = R;
    let _e282 = R;
    let _e283 = Rb;
    let _e285 = k;
    let _e287 = k;
    rIn = (_e281 - ((_e282 - _e283) * (1f - ((1f - _e285) * (1f - _e287)))));
    let _e293 = ang;
    let _e294 = tipAngle;
    curled = (_e293 >= _e294);
    let _e297 = q_1[1u];
    let _e299 = C[1u];
    s = (1f - clamp((_e297 / _e299), 0f, 1f));
    let _e304 = C[0u];
    let _e305 = Rb;
    let _e307 = s;
    let _e309 = s;
    face = ((_e304 - _e305) - ((0.35f * _e307) * _e309));
    let _e312 = face;
    let _e314 = q_1[0u];
    behind = (_e312 - _e314);
    let _e316 = curled;
    if _e316 {
        let _e317 = r_1;
        let _e318 = rIn;
        let _e321 = ang;
        if (_e321 > 1.5707964f) {
            local_1 = 1f;
        } else {
            let _e323 = r_1;
            let _e324 = R;
            local_1 = (1f - smoothstep(-0.002f, 0.002f, (_e323 - _e324)));
        }
        let _e328 = local_1;
        wet = (smoothstep(-0.002f, 0.002f, (_e317 - _e318)) * _e328);
    } else {
        let _e330 = behind;
        wet = smoothstep(-0.002f, 0.002f, _e330);
    }
    let _e332 = curled;
    if _e332 {
        let _e333 = ang;
        local_2 = (1f - smoothstep(1.2707963f, 2.0707963f, _e333));
    } else {
        local_2 = 0f;
    }
    let _e336 = local_2;
    lip = _e336;
    let _e337 = q_1;
    let _e339 = t;
    let _e341 = t;
    param_8 = ((_e337 * vec2<f32>(14f, 10f)) + vec2<f32>((-9f * _e339), (3f * _e341)));
    let _e345 = vnoise((&param_8));
    n = _e345;
    let _e346 = (*uv_2);
    param_9 = _e346;
    let _e347 = getFromColor((&param_9));
    a = _e347;
    let _e348 = r_1;
    let _e349 = R;
    let _e351 = behind;
    gap = max(min((_e348 - _e349), -(_e351)), 0f);
    let _e355 = gap;
    let _e360 = gap;
    let _e365 = q_1[1u];
    let _e369 = C[1u];
    let _e370 = R;
    let _e374 = C[1u];
    let _e375 = R;
    let _e379 = q_1[1u];
    shade = ((((0.55f * exp((-(_e355) / 0.1f))) * (1f - smoothstep(0f, 0.25f, _e360))) * smoothstep(0f, 0.6f, _e365)) * (1f - smoothstep((_e369 + (0.2f * _e370)), (_e374 + (1.1f * _e375)), _e379)));
    let _e383 = R;
    let _e384 = r_1;
    let _e388 = shade;
    shade = (_e388 + (0.25f * (1f - smoothstep(0f, _e383, _e384))));
    let _e390 = shade;
    let _e392 = a;
    let _e394 = (_e392.xyz * (1f - _e390));
    a[0u] = _e394.x;
    a[1u] = _e394.y;
    a[2u] = _e394.z;
    let _e401 = r_1;
    let _e402 = R;
    fwd = max((_e401 - _e402), 0f);
    let _e405 = tipAngle;
    let _e407 = tipAngle;
    let _e409 = ang;
    let _e411 = fwd;
    let _e415 = r_1;
    let _e416 = R;
    zone = ((smoothstep((_e405 - 0.4f), (_e407 + 0.2f), _e409) * (1f - smoothstep(0f, 0.25f, _e411))) * step(0f, (_e415 - _e416)));
    let _e420 = d;
    let _e421 = t;
    sq = ((_e420 - (vec2<f32>(0.5f, -0.25f) * _e421)) * vec2<f32>(0.55f, 1f));
    let _e425 = fwd;
    thin = exp((-(_e425) / 0.12f));
    let _e430 = uniforms.foam;
    let _e431 = thin;
    let _e433 = sq;
    param_10 = _e433;
    param_11 = 0.02f;
    param_12 = (_e430 * _e431);
    param_13 = 1f;
    let _e434 = droplets((&param_10), (&param_11), (&param_12), (&param_13));
    let _e435 = sq;
    let _e440 = uniforms.foam;
    let _e441 = thin;
    param_14 = ((_e435 * 1.6f) + vec2(3.1f));
    param_15 = 0.02f;
    param_16 = (_e440 * _e441);
    param_17 = 7f;
    let _e443 = droplets((&param_14), (&param_15), (&param_16), (&param_17));
    spray = (_e434 + (0.6f * _e443));
    let _e447 = uniforms.foam;
    let _e448 = n;
    let _e450 = n;
    let _e452 = fwd;
    let _e457 = fwd;
    let _e461 = r_1;
    let _e462 = R;
    let _e466 = tipAngle;
    let _e467 = tipAngle;
    let _e469 = ang;
    mist = ((((((_e447 * _e448) * _e450) * exp((-(_e452) / 0.06f))) * (1f - smoothstep(0f, 0.25f, _e457))) * smoothstep(-0.002f, 0.002f, (_e461 - _e462))) * smoothstep(_e466, (_e467 + 0.3f), _e469));
    let _e472 = a;
    let _e475 = uniforms.foamColor;
    let _e479 = uniforms.foamColor[3u];
    let _e480 = spray;
    let _e481 = zone;
    let _e483 = mist;
    let _e488 = mix(_e472.xyz, _e475.xyz, vec3((_e479 * clamp(((_e480 * _e481) + _e483), 0f, 1f))));
    a[0u] = _e488.x;
    a[1u] = _e488.y;
    a[2u] = _e488.z;
    let _e495 = behind;
    let _e498 = lip;
    band = max((1f - smoothstep(0.05f, 0.4f, _e495)), _e498);
    let _e501 = uniforms.refraction;
    let _e502 = band;
    let _e504 = band;
    bend = ((_e501 * _e502) * _e504);
    let _e506 = bend;
    let _e507 = dir;
    let _e509 = q_1[1u];
    let _e512 = q_1[0u];
    let _e517 = t;
    let _e522 = up;
    let _e524 = q_1[0u];
    let _e526 = t;
    off = (((_e507 * sin((((17f * _e509) + (2f * sin((9f * _e512)))) - (6f * _e517)))) + (_e522 * cos(((13f * _e524) - (5f * _e526))))) * _e506);
    let _e533 = (*uv_2);
    let _e534 = off;
    let _e536 = w;
    let _e539 = uniforms.ratio;
    param_18 = (_e533 + (((_e534 * 2f) * _e536) / vec2<f32>(_e539, 1f)));
    let _e543 = mirror((&param_18));
    param_19 = _e543;
    let _e544 = getToColor((&param_19));
    b = _e544;
    let _e545 = b;
    luma = dot(_e545.xyz, vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e549 = uniforms.water;
    let _e551 = luma;
    let _e556 = q_1[1u];
    tinted = ((_e549.xyz * (0.4f + (0.9f * _e551))) * (1f + (0.6f * _e556)));
    let _e560 = lip;
    let _e562 = k;
    let _e566 = tinted;
    tinted = (_e566 + (vec3<f32>(0.5f, 1f, 0.9f) * ((0.18f * _e560) * (1f - _e562))));
    let _e568 = lip;
    let _e570 = r_1;
    let _e571 = rIn;
    let _e577 = tinted;
    tinted = (_e577 * (1f - ((0.35f * _e568) * (1f - smoothstep(0f, 0.06f, (_e570 - _e571))))));
    let _e579 = curled;
    if _e579 {
        let _e580 = k;
        let _e581 = r_1;
        let _e582 = rIn;
        local_3 = (_e580 * (1f - smoothstep(0f, 0.015f, (_e581 - _e582))));
    } else {
        let _e587 = behind;
        local_3 = (1f - smoothstep(0f, 0.015f, _e587));
    }
    let _e590 = local_3;
    let _e593 = tinted;
    tinted = (_e593 + (vec3<f32>(0.7f, 0.95f, 1f) * (0.35f * _e590)));
    let _e595 = b;
    let _e597 = tinted;
    let _e600 = uniforms.water[3u];
    let _e601 = band;
    let _e604 = mix(_e595.xyz, _e597, vec3((_e600 * _e601)));
    b[0u] = _e604.x;
    b[1u] = _e604.y;
    b[2u] = _e604.z;
    let _e611 = curled;
    if _e611 {
        let _e612 = n;
        let _e615 = R;
        let _e616 = r_1;
        let _e621 = tipAngle;
        let _e622 = tipAngle;
        let _e624 = ang;
        let _e627 = ang;
        local_4 = (((1f - smoothstep(0.01f, (0.02f + (0.12f * _e612)), abs((_e615 - _e616)))) * smoothstep(_e621, (_e622 + 0.4f), _e624)) * (1f - smoothstep(1.7707963f, 2.3707964f, _e627)));
    } else {
        local_4 = 0f;
    }
    let _e631 = local_4;
    crest = _e631;
    let _e632 = n;
    let _e636 = q_1[1u];
    let _e639 = behind;
    let _e644 = n;
    churn = (((1f - smoothstep(0f, (0.15f + (0.1f * _e632)), _e636)) * (1f - smoothstep(0f, 0.3f, abs(_e639)))) * smoothstep(0.3f, 0.7f, _e644));
    let _e647 = b;
    let _e650 = uniforms.foamColor;
    let _e654 = uniforms.foamColor[3u];
    let _e656 = uniforms.foam;
    let _e658 = crest;
    let _e659 = churn;
    let _e665 = mix(_e647.xyz, _e650.xyz, vec3((_e654 * clamp(((_e656 * 1.5f) * (_e658 + _e659)), 0f, 1f))));
    b[0u] = _e665.x;
    b[1u] = _e665.y;
    b[2u] = _e665.z;
    let _e672 = a;
    let _e675 = a[3u];
    let _e676 = (_e672.xyz * _e675);
    let _e678 = a[3u];
    let _e683 = b;
    let _e686 = b[3u];
    let _e687 = (_e683.xyz * _e686);
    let _e689 = b[3u];
    let _e694 = wet;
    c_1 = mix(vec4<f32>(_e676.x, _e676.y, _e676.z, _e678), vec4<f32>(_e687.x, _e687.y, _e687.z, _e689), vec4(_e694));
    let _e698 = c_1[3u];
    if (_e698 > 0f) {
        let _e700 = c_1;
        let _e703 = c_1[3u];
        let _e705 = (_e700.xyz / vec3(_e703));
        let _e707 = c_1[3u];
        local_5 = vec4<f32>(_e705.x, _e705.y, _e705.z, _e707);
    } else {
        local_5 = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e712 = local_5;
    return _e712;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.direction = vec2<f32>(params.direction_x, params.direction_y);
    uniforms.curl = params.curl;
    uniforms.foam = params.foam;
    uniforms.refraction = params.refraction;
    uniforms.water = params.water;
    uniforms.foamColor = params.foam_color;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
