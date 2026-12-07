// Adapted from gl-transitions@3.7.0 (FoilBalloon)
struct Params {
    puff: f32,
    shine: f32,
    tumble: f32,
    sky: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    puff: f32,
    shine: f32,
    tumble: f32,
    sky: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn room(r: ptr<function, vec3<f32>>) -> vec3<f32> {
    var box: f32;
    var strip: f32;

    let _e82 = (*r)[1u];
    let _e84 = (*r)[0u];
    box = smoothstep(0.72f, 0.8f, (_e82 + (0.25f * _e84)));
    let _e89 = (*r)[0u];
    let _e92 = (*r)[1u];
    let _e99 = (*r)[1u];
    strip = ((1f - smoothstep(0f, 0.1f, abs(((_e89 + 0.55f) - (0.2f * _e92))))) * smoothstep(-0.4f, 0.2f, _e99));
    let _e103 = uniforms.sky;
    let _e107 = (*r)[1u];
    let _e112 = box;
    let _e116 = strip;
    return (((mix((_e103.xyz * 0.45f), vec3<f32>(1f, 1f, 1f), vec3(smoothstep(-0.5f, 0.9f, _e107))) * 0.6f) + vec3((0.6f * _e112))) + vec3((0.6f * _e116)));
}

fn outline(q: ptr<function, vec2<f32>>, hs: ptr<function, vec2<f32>>, air: ptr<function, f32>) -> vec2<f32> {
    var k: vec2<f32>;

    let _e82 = (*q);
    let _e84 = (*hs);
    k = clamp((abs(_e82) / _e84), vec2(0f), vec2(1f));
    let _e89 = (*hs);
    let _e90 = (*air);
    let _e92 = k;
    let _e94 = k;
    return (_e89 * (vec2(1f) - ((vec2(1f) - (_e92.yx * _e94.yx)) * (0.13f * _e90))));
}

fn tall(q_1: ptr<function, vec2<f32>>, hs_1: ptr<function, vec2<f32>>, air_1: ptr<function, f32>) -> f32 {
    var o: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: f32;
    var k_1: vec2<f32>;
    var m: vec2<f32>;
    var b: f32;
    var dome: f32;
    var edge: vec2<f32>;
    var wx: f32;
    var wy: f32;

    let _e92 = (*q_1);
    param = _e92;
    let _e93 = (*hs_1);
    param_1 = _e93;
    let _e94 = (*air_1);
    param_2 = _e94;
    let _e95 = outline((&param), (&param_1), (&param_2));
    let _e96 = (*air_1);
    o = (_e95 - vec2((0.022f * _e96)));
    let _e100 = (*q_1);
    let _e102 = o;
    k_1 = min((abs(_e100) / _e102), vec2(1f));
    let _e106 = k_1;
    let _e107 = k_1;
    m = (vec2(1f) - (_e106 * _e107));
    let _e112 = m[0u];
    let _e114 = m[1u];
    b = (_e112 * _e114);
    let _e116 = b;
    let _e118 = b;
    dome = ((1.45f * _e116) / (_e118 + 0.45f));
    let _e121 = o;
    let _e122 = (*q_1);
    edge = max((_e121 - abs(_e122)), vec2(0f));
    let _e128 = (*q_1)[0u];
    let _e131 = (*q_1)[0u];
    let _e138 = edge[1u];
    let _e144 = edge[1u];
    wx = ((sin(((_e128 * 31f) + (2f * sin((_e131 * 9f))))) * exp((-(_e138) * 11f))) * smoothstep(0f, 0.06f, _e144));
    let _e148 = (*q_1)[1u];
    let _e151 = (*q_1)[1u];
    let _e159 = edge[0u];
    let _e165 = edge[0u];
    wy = ((sin(((_e148 * 31f) + (2f * sin(((_e151 * 11f) + 1f))))) * exp((-(_e159) * 11f))) * smoothstep(0f, 0.06f, _e165));
    let _e168 = (*air_1);
    let _e170 = uniforms.puff;
    let _e171 = dome;
    let _e174 = wx;
    let _e175 = wy;
    let _e178 = b;
    return (_e168 * ((0.004f + (_e170 * _e171)) + ((0.018f * (_e174 + _e175)) * smoothstep(0f, 0.1f, _e178))));
}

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

fn pm(c: ptr<function, vec4<f32>>) -> vec4<f32> {
    let _e79 = (*c);
    let _e82 = (*c)[3u];
    let _e83 = (_e79.xyz * _e82);
    let _e85 = (*c)[3u];
    return vec4<f32>(_e83.x, _e83.y, _e83.z, _e85);
}

fn balloon(q_2: ptr<function, vec3<f32>>, hs_2: ptr<function, vec2<f32>>, air_2: ptr<function, f32>) -> f32 {
    var d: vec2<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<f32>;
    var param_5: f32;
    var param_6: vec2<f32>;
    var param_7: vec2<f32>;
    var param_8: f32;

    let _e88 = (*q_2);
    let _e91 = (*q_2);
    param_3 = _e91.xy;
    let _e93 = (*hs_2);
    param_4 = _e93;
    let _e94 = (*air_2);
    param_5 = _e94;
    let _e95 = outline((&param_3), (&param_4), (&param_5));
    d = (abs(_e88.xy) - _e95);
    let _e98 = (*q_2)[2u];
    let _e100 = (*q_2);
    param_6 = _e100.xy;
    let _e102 = (*hs_2);
    param_7 = _e102;
    let _e103 = (*air_2);
    param_8 = _e103;
    let _e104 = tall((&param_6), (&param_7), (&param_8));
    let _e108 = d[0u];
    let _e110 = d[1u];
    return max((0.4f * (abs(_e98) - _e104)), max(_e108, _e110));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p: f32;
    var fill: f32;
    var air_3: f32;
    var hs_3: vec2<f32>;
    var ph: f32;
    var aloft: f32;
    var s: vec2<f32>;
    var roll: f32;
    var nod: f32;
    var a: vec3<f32>;
    var co: vec3<f32>;
    var si: vec3<f32>;
    var my: mat3x3<f32>;
    var mx: mat3x3<f32>;
    var mz: mat3x3<f32>;
    var m_1: mat3x3<f32>;
    var rd: vec3<f32>;
    var o_1: vec3<f32>;
    var d_1: vec3<f32>;
    var box_1: vec3<f32>;
    var id: vec3<f32>;
    var tA: vec3<f32>;
    var tB: vec3<f32>;
    var near: vec3<f32>;
    var far: vec3<f32>;
    var t: f32;
    var end: f32;
    var closest: f32;
    var at: f32;
    var i: i32;
    var b_1: f32;
    var param_9: vec3<f32>;
    var param_10: vec2<f32>;
    var param_11: f32;
    var cover: f32;
    var bg: vec4<f32>;
    var param_12: vec4<f32>;
    var local: vec4<f32>;
    var q_3: vec3<f32>;
    var out2_: vec2<f32>;
    var param_13: vec2<f32>;
    var param_14: vec2<f32>;
    var param_15: f32;
    var u: vec2<f32>;
    var side: f32;
    var local_1: f32;
    var tex: vec4<f32>;
    var param_16: vec2<f32>;
    var param_17: vec4<f32>;
    var param_18: vec2<f32>;
    var param_19: vec4<f32>;
    var e: vec2<f32>;
    var n: vec3<f32>;
    var param_20: vec2<f32>;
    var param_21: vec2<f32>;
    var param_22: f32;
    var param_23: vec2<f32>;
    var param_24: vec2<f32>;
    var param_25: f32;
    var param_26: vec2<f32>;
    var param_27: vec2<f32>;
    var param_28: f32;
    var param_29: vec2<f32>;
    var param_30: vec2<f32>;
    var param_31: f32;
    var w: vec3<f32>;
    var env: vec3<f32>;
    var param_32: vec3<f32>;
    var fres: f32;
    var rim: vec2<f32>;
    var edge_1: f32;
    var crease: f32;
    var crimp: f32;
    var local_2: f32;
    var foil: vec3<f32>;
    var c_1: vec4<f32>;
    var local_3: vec4<f32>;

    let _e157 = uniforms.progress;
    p = _e157;
    let _e158 = p;
    let _e160 = p;
    let _e167 = p;
    fill = (smoothstep(0f, 0.34f, _e158) + ((0.05f * sin(((clamp((_e160 / 0.34f), 0f, 1f) * 3.1415927f) * 4f))) * (1f - smoothstep(0.2f, 0.34f, _e167))));
    let _e172 = fill;
    let _e173 = p;
    air_3 = clamp((_e172 * (1f - smoothstep(0.7f, 1f, _e173))), 0f, 1f);
    let _e179 = uniforms.ratio;
    hs_3 = (vec2<f32>(_e179, 1f) * 0.5f);
    let _e182 = p;
    ph = (3.1415927f * smoothstep(0.2f, 0.84f, _e182));
    let _e185 = ph;
    aloft = sin(_e185);
    let _e187 = (*uv_2);
    let _e191 = uniforms.ratio;
    let _e194 = air_3;
    let _e197 = aloft;
    s = (((_e187 - vec2(0.5f)) * vec2<f32>(_e191, 1f)) * ((1f + (0.1f * _e194)) + (0.45f * _e197)));
    let _e202 = uniforms.tumble;
    let _e204 = air_3;
    let _e206 = p;
    let _e211 = s[1u];
    s[1u] = (_e211 - (((0.05f * _e202) * _e204) * sin((_e206 * 13f))));
    let _e215 = uniforms.tumble;
    let _e216 = aloft;
    let _e218 = ph;
    let _e222 = air_3;
    let _e224 = p;
    roll = (_e215 * (((0.45f * _e216) * cos((_e218 * 0.8f))) + ((0.05f * _e222) * sin((_e224 * 11f)))));
    let _e231 = uniforms.tumble;
    let _e232 = aloft;
    let _e234 = ph;
    let _e239 = air_3;
    let _e241 = p;
    nod = (_e231 * (((0.75f * _e232) * sin(((_e234 * 1.5f) - 0.4f))) + ((0.1f * _e239) * sin((_e241 * 9f)))));
    let _e247 = ph;
    let _e248 = nod;
    let _e249 = roll;
    a = vec3<f32>(_e247, _e248, _e249);
    let _e251 = a;
    co = cos(_e251);
    let _e253 = a;
    si = sin(_e253);
    let _e256 = co[0u];
    let _e258 = si[0u];
    let _e260 = si[0u];
    let _e263 = co[0u];
    my = mat3x3<f32>(vec3<f32>(_e256, 0f, _e258), vec3<f32>(0f, 1f, 0f), vec3<f32>(-(_e260), 0f, _e263));
    let _e269 = co[1u];
    let _e271 = si[1u];
    let _e273 = si[1u];
    let _e276 = co[1u];
    mx = mat3x3<f32>(vec3<f32>(1f, 0f, 0f), vec3<f32>(0f, _e269, _e271), vec3<f32>(0f, -(_e273), _e276));
    let _e282 = co[2u];
    let _e284 = si[2u];
    let _e286 = si[2u];
    let _e289 = co[2u];
    mz = mat3x3<f32>(vec3<f32>(_e282, _e284, 0f), vec3<f32>(-(_e286), _e289, 0f), vec3<f32>(0f, 0f, 1f));
    let _e294 = my;
    let _e295 = mx;
    let _e297 = mz;
    m_1 = ((_e294 * _e295) * _e297);
    let _e299 = s;
    rd = normalize(vec3<f32>(_e299.x, _e299.y, -2.4f));
    let _e304 = m_1;
    o_1 = (_e304 * vec3<f32>(0f, 0f, 2.4f));
    let _e306 = m_1;
    let _e307 = rd;
    d_1 = (_e306 * _e307);
    let _e309 = hs_3;
    let _e310 = air_3;
    let _e312 = uniforms.puff;
    box_1 = vec3<f32>(_e309.x, _e309.y, ((_e310 * (_e312 + 0.06f)) + 0.01f));
    let _e319 = d_1;
    let _e327 = d_1;
    id = ((vec3(1f) / ((step(vec3(0f), _e319) * 2f) - vec3(1f))) / max(abs(_e327), vec3(0.00001f)));
    let _e332 = box_1;
    let _e334 = o_1;
    let _e336 = id;
    tA = ((-(_e332) - _e334) * _e336);
    let _e338 = box_1;
    let _e339 = o_1;
    let _e341 = id;
    tB = ((_e338 - _e339) * _e341);
    let _e343 = tA;
    let _e344 = tB;
    near = min(_e343, _e344);
    let _e346 = tA;
    let _e347 = tB;
    far = max(_e346, _e347);
    let _e350 = near[0u];
    let _e352 = near[1u];
    let _e355 = near[2u];
    t = (max(max(_e350, _e352), _e355) - 0.02f);
    let _e359 = far[0u];
    let _e361 = far[1u];
    let _e364 = far[2u];
    end = (min(min(_e359, _e361), _e364) + 0.02f);
    closest = 1000f;
    let _e367 = t;
    at = _e367;
    i = 0i;
    loop {
        let _e368 = i;
        if (_e368 < 72i) {
            let _e370 = o_1;
            let _e371 = d_1;
            let _e372 = t;
            param_9 = (_e370 + (_e371 * _e372));
            let _e375 = hs_3;
            param_10 = _e375;
            let _e376 = air_3;
            param_11 = _e376;
            let _e377 = balloon((&param_9), (&param_10), (&param_11));
            b_1 = _e377;
            let _e378 = b_1;
            let _e379 = closest;
            if (_e378 < _e379) {
                let _e381 = b_1;
                closest = _e381;
                let _e382 = t;
                at = _e382;
            }
            let _e383 = b_1;
            let _e385 = t;
            let _e386 = end;
            if ((_e383 < 0.0002f) || (_e385 > _e386)) {
                break;
            }
            let _e389 = b_1;
            let _e392 = t;
            t = (_e392 + max((_e389 * 0.9f), 0.0006f));
            continue;
        } else {
            break;
        }
        continuing {
            let _e394 = i;
            i = (_e394 + 1i);
        }
    }
    let _e396 = closest;
    cover = (1f - smoothstep(0.0005f, 0.0025f, _e396));
    let _e400 = uniforms.sky;
    let _e404 = uniforms.sky;
    let _e409 = (*uv_2)[1u];
    let _e411 = mix((_e400.xyz * 0.85f), mix(_e404.xyz, vec3<f32>(1f, 1f, 1f), vec3(0.45f)), vec3(_e409));
    let _e414 = uniforms.sky[3u];
    param_12 = vec4<f32>(_e411.x, _e411.y, _e411.z, _e414);
    let _e419 = pm((&param_12));
    bg = _e419;
    let _e420 = cover;
    if (_e420 <= 0f) {
        let _e423 = bg[3u];
        if (_e423 > 0f) {
            let _e425 = bg;
            let _e428 = bg[3u];
            let _e430 = (_e425.xyz / vec3(_e428));
            let _e432 = bg[3u];
            local = vec4<f32>(_e430.x, _e430.y, _e430.z, _e432);
        } else {
            local = vec4<f32>(0f, 0f, 0f, 0f);
        }
        let _e437 = local;
        return _e437;
    }
    let _e438 = o_1;
    let _e439 = d_1;
    let _e440 = at;
    let _e441 = closest;
    let _e445 = d_1[2u];
    q_3 = (_e438 + (_e439 * (_e440 + ((min(_e441, 0.0004f) * 2.5f) / max(abs(_e445), 0.2f)))));
    let _e452 = q_3;
    param_13 = _e452.xy;
    let _e454 = hs_3;
    param_14 = _e454;
    let _e455 = air_3;
    param_15 = _e455;
    let _e456 = outline((&param_13), (&param_14), (&param_15));
    out2_ = _e456;
    let _e457 = q_3;
    let _e459 = out2_;
    u = clamp((((_e457.xy / _e459) * 0.5f) + vec2(0.5f)), vec2(0f), vec2(1f));
    let _e467 = air_3;
    if (_e467 > 0f) {
        let _e470 = q_3[2u];
        local_1 = smoothstep(-0.0015f, 0.0015f, _e470);
    } else {
        let _e473 = o_1[2u];
        local_1 = step(0f, _e473);
    }
    let _e475 = local_1;
    side = _e475;
    let _e477 = o_1[2u];
    let _e479 = side;
    let _e480 = air_3;
    side = mix(step(0f, _e477), _e479, smoothstep(0f, 0.05f, _e480));
    let _e484 = u[0u];
    let _e487 = u[1u];
    param_16 = vec2<f32>((1f - _e484), _e487);
    let _e489 = getToColor((&param_16));
    param_17 = _e489;
    let _e490 = pm((&param_17));
    let _e491 = u;
    param_18 = _e491;
    let _e492 = getFromColor((&param_18));
    param_19 = _e492;
    let _e493 = pm((&param_19));
    let _e494 = side;
    tex = mix(_e490, _e493, vec4(_e494));
    e = vec2<f32>(0.006f, 0f);
    let _e497 = q_3;
    let _e499 = e;
    param_20 = (_e497.xy - _e499);
    let _e501 = hs_3;
    param_21 = _e501;
    let _e502 = air_3;
    param_22 = _e502;
    let _e503 = tall((&param_20), (&param_21), (&param_22));
    let _e504 = q_3;
    let _e506 = e;
    param_23 = (_e504.xy + _e506);
    let _e508 = hs_3;
    param_24 = _e508;
    let _e509 = air_3;
    param_25 = _e509;
    let _e510 = tall((&param_23), (&param_24), (&param_25));
    let _e512 = q_3;
    let _e514 = e;
    param_26 = (_e512.xy - _e514.yx);
    let _e517 = hs_3;
    param_27 = _e517;
    let _e518 = air_3;
    param_28 = _e518;
    let _e519 = tall((&param_26), (&param_27), (&param_28));
    let _e520 = q_3;
    let _e522 = e;
    param_29 = (_e520.xy + _e522.yx);
    let _e525 = hs_3;
    param_30 = _e525;
    let _e526 = air_3;
    param_31 = _e526;
    let _e527 = tall((&param_29), (&param_30), (&param_31));
    let _e530 = e[0u];
    n = vec3<f32>((_e503 - _e510), (_e519 - _e527), (2f * _e530));
    let _e533 = n;
    let _e534 = _e533.xy;
    let _e536 = n[2u];
    let _e537 = side;
    n = normalize(vec3<f32>(_e534.x, _e534.y, ((_e536 * ((2f * _e537) - 1f)) + 0.00001f)));
    let _e546 = n;
    let _e547 = m_1;
    w = (_e546 * _e547);
    let _e549 = rd;
    let _e550 = w;
    param_32 = reflect(_e549, _e550);
    let _e552 = room((&param_32));
    env = _e552;
    let _e553 = w;
    let _e554 = rd;
    fres = (0.2f + (0.8f * pow((1f - clamp(dot(_e553, -(_e554)), 0f, 1f)), 3f)));
    let _e562 = out2_;
    let _e563 = q_3;
    rim = (_e562 - abs(_e563.xy));
    let _e568 = rim[0u];
    let _e570 = rim[1u];
    edge_1 = min(_e568, _e570);
    let _e572 = edge_1;
    crease = exp((-(abs((_e572 - 0.022f))) * 160f));
    let _e578 = edge_1;
    let _e582 = rim[0u];
    let _e584 = rim[1u];
    if (_e582 < _e584) {
        let _e587 = q_3[1u];
        local_2 = _e587;
    } else {
        let _e589 = q_3[0u];
        local_2 = _e589;
    }
    let _e590 = local_2;
    crimp = ((1f - smoothstep(0.0132f, 0.022f, _e578)) * sin((_e590 * 260f)));
    let _e594 = tex;
    let _e596 = env;
    let _e601 = crease;
    let _e604 = crimp;
    let _e608 = env;
    let _e609 = env;
    let _e611 = fres;
    let _e615 = tex[3u];
    foil = (((_e594.xyz * (vec3(0.42f) + (_e596 * 0.78f))) * ((1f - (0.3f * _e601)) + (0.06f * _e604))) + ((((_e608 * _e609) * _e611) * 0.34f) * _e615));
    let _e618 = tex;
    let _e620 = foil;
    let _e621 = air_3;
    let _e624 = uniforms.shine;
    let _e627 = mix(_e618.xyz, _e620, vec3((smoothstep(0f, 0.4f, _e621) * _e624)));
    let _e629 = tex[3u];
    c_1 = vec4<f32>(_e627.x, _e627.y, _e627.z, _e629);
    let _e634 = bg;
    let _e635 = c_1;
    let _e636 = cover;
    c_1 = mix(_e634, _e635, vec4(_e636));
    let _e640 = c_1[3u];
    if (_e640 > 0f) {
        let _e642 = c_1;
        let _e645 = c_1[3u];
        let _e649 = min((_e642.xyz / vec3(_e645)), vec3(1f));
        let _e651 = c_1[3u];
        local_3 = vec4<f32>(_e649.x, _e649.y, _e649.z, _e651);
    } else {
        local_3 = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e656 = local_3;
    return _e656;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.puff = params.puff;
    uniforms.shine = params.shine;
    uniforms.tumble = params.tumble;
    uniforms.sky = params.sky;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
