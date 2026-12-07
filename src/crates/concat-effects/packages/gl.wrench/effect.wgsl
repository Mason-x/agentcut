// Adapted from gl-transitions@3.7.0 (Wrench)
struct Params {
    rows: f32,
    twist: f32,
    shading: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    rows: i32,
    twist: f32,
    shading: f32,
}

var<private> uniforms: GlUniforms;


fn face(o: ptr<function, vec3<f32>>, d: ptr<function, vec3<f32>>, c: ptr<function, vec3<f32>>, ex: ptr<function, vec3<f32>>, ey: ptr<function, vec3<f32>>, h: ptr<function, vec2<f32>>, grow: ptr<function, vec2<f32>>) -> vec4<f32> {
    var n: vec3<f32>;
    var dn: f32;
    var t: f32;
    var x: vec3<f32>;
    var l: vec2<f32>;
    var e: f32;
    var m: vec2<f32>;

    let _e112 = (*ex);
    let _e113 = (*ey);
    n = cross(_e112, _e113);
    let _e115 = n;
    let _e116 = (*d);
    dn = dot(_e115, _e116);
    let _e118 = dn;
    if (abs(_e118) < 0.00001f) {
        return vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e121 = n;
    let _e122 = (*c);
    let _e123 = (*o);
    let _e126 = dn;
    t = (dot(_e121, (_e122 - _e123)) / _e126);
    let _e128 = (*o);
    let _e129 = t;
    let _e130 = (*d);
    let _e133 = (*c);
    x = ((_e128 + (_e130 * _e129)) - _e133);
    let _e135 = x;
    let _e136 = (*ex);
    let _e138 = x;
    let _e139 = (*ey);
    l = vec2<f32>(dot(_e135, _e136), dot(_e138, _e139));
    let _e142 = t;
    let _e145 = dn;
    let _e147 = (*d);
    e = ((0.0015f * max(_e142, 0.1f)) / max((abs(_e145) / length(_e147)), 0.25f));
    let _e152 = (*h);
    let _e153 = e;
    let _e155 = (*grow);
    let _e159 = l;
    let _e160 = e;
    let _e162 = (*grow);
    m = ((_e152 + (abs(_e155) * (0.5f * _e153))) - abs((_e159 - (_e162 * (0.5f * _e160)))));
    let _e168 = m[0u];
    let _e170 = m[1u];
    let _e172 = e;
    let _e176 = t;
    let _e179 = t;
    let _e180 = l;
    return vec4<f32>((clamp(((min(_e168, _e170) / _e172) + 0.5f), 0f, 1f) * step(0.1f, _e176)), _e179, _e180.x, _e180.y);
}

fn hash4(p: ptr<function, vec2<f32>>) -> vec4<f32> {
    var q: vec4<f32>;

    let _e100 = (*p);
    q = fract((_e100.xyxy * vec4<f32>(0.1031f, 0.103f, 0.0973f, 0.1099f)));
    let _e104 = q;
    let _e105 = q;
    let _e110 = q;
    q = (_e110 + vec4(dot(_e104, (_e105.wzxy + vec4(33.33f)))));
    let _e113 = q;
    let _e115 = q;
    let _e118 = q;
    return fract(((_e113.xxyz + _e115.yzzw) * _e118.zywx));
}

fn arrival(f: ptr<function, vec2<f32>>, seg: ptr<function, vec2<f32>>, grid: ptr<function, vec2<f32>>, size: ptr<function, vec2<f32>>) -> f32 {
    var o_1: vec2<f32>;
    var far: vec2<f32>;
    var d_1: f32;
    var param: vec2<f32>;

    let _e106 = (*grid);
    let _e111 = (*grid);
    o_1 = clamp(floor(((_e106 * 0.5f) + vec2(0.5f))), vec2<f32>(1f, 1f), max((_e111 - vec2(1f)), vec2<f32>(1f, 1f)));
    let _e116 = o_1;
    let _e117 = (*grid);
    let _e118 = o_1;
    let _e121 = (*size);
    far = (max(_e116, (_e117 - _e118)) * _e121);
    let _e123 = (*f);
    let _e124 = o_1;
    let _e127 = (*size);
    let _e130 = far[0u];
    let _e132 = far[1u];
    d_1 = (dot(abs((_e123 - _e124)), _e127) / (_e130 + _e132));
    let _e135 = d_1;
    let _e137 = (*seg);
    param = (_e137 + vec2(41f));
    let _e140 = hash4((&param));
    return ((0.75f * _e135) + (0.25f * _e140.x));
}

fn crackAt(fa: ptr<function, f32>, fb: ptr<function, f32>, n_1: ptr<function, f32>, other: ptr<function, f32>, grid_1: ptr<function, vec2<f32>>, size_1: ptr<function, vec2<f32>>, sz: ptr<function, f32>, cp: ptr<function, f32>, widen: ptr<function, f32>, lipSide: ptr<function, f32>) -> vec2<f32> {
    var j: f32;
    var f_1: vec2<f32>;
    var local: vec2<f32>;
    var seg_1: vec2<f32>;
    var local_1: vec2<f32>;
    var open: f32;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<f32>;
    var w: f32;
    var sd: f32;
    var e_1: f32;
    var k: f32;
    var lip: f32;
    var phi_375_: bool;

    let _e123 = (*fa);
    j = floor((_e123 + 0.5f));
    let _e126 = j;
    let _e127 = (_e126 < 1f);
    phi_375_ = _e127;
    if !(_e127) {
        let _e129 = j;
        let _e130 = (*n_1);
        phi_375_ = (_e129 > (_e130 - 1f));
    }
    let _e134 = phi_375_;
    if _e134 {
        return vec2<f32>(0f, 0f);
    }
    let _e135 = (*other);
    if (_e135 > 0f) {
        let _e137 = (*fb);
        let _e138 = j;
        local = vec2<f32>(_e137, _e138);
    } else {
        let _e140 = j;
        let _e141 = (*fb);
        local = vec2<f32>(_e140, _e141);
    }
    let _e143 = local;
    f_1 = _e143;
    let _e144 = (*other);
    if (_e144 > 0f) {
        let _e146 = (*fb);
        let _e148 = j;
        local_1 = vec2<f32>(floor(_e146), (_e148 + 20f));
    } else {
        let _e151 = j;
        let _e152 = (*fb);
        local_1 = vec2<f32>(_e151, floor(_e152));
    }
    let _e155 = local_1;
    seg_1 = _e155;
    let _e156 = (*cp);
    let _e157 = f_1;
    param_1 = _e157;
    let _e158 = seg_1;
    param_2 = _e158;
    let _e159 = (*grid_1);
    param_3 = _e159;
    let _e160 = (*size_1);
    param_4 = _e160;
    let _e161 = arrival((&param_1), (&param_2), (&param_3), (&param_4));
    open = clamp(((_e156 - _e161) / 0.1f), 0f, 1f);
    let _e165 = (*widen);
    let _e168 = open;
    w = ((0.004f + (0.006f * _e165)) * _e168);
    let _e170 = (*fa);
    let _e171 = j;
    let _e173 = (*sz);
    sd = ((_e170 - _e171) * _e173);
    e_1 = 0.0012f;
    let _e175 = w;
    let _e177 = sd;
    let _e180 = e_1;
    let _e184 = w;
    let _e185 = e_1;
    k = (clamp(((((0.5f * _e175) - abs(_e177)) / _e180) + 0.5f), 0f, 1f) * clamp((_e184 / _e185), 0f, 1f));
    let _e189 = sd;
    let _e190 = (*lipSide);
    let _e192 = w;
    let _e200 = open;
    lip = (clamp((1f - (abs((((_e189 * _e190) - (0.5f * _e192)) - 0.002f)) / 0.002f)), 0f, 1f) * _e200);
    let _e202 = k;
    let _e203 = lip;
    return vec2<f32>(_e202, _e203);
}

fn popU(g: ptr<function, vec2<f32>>, grid_2: ptr<function, vec2<f32>>, size_2: ptr<function, vec2<f32>>) -> f32 {
    var order: f32;
    var param_5: vec2<f32>;
    var param_6: vec2<f32>;
    var param_7: vec2<f32>;
    var param_8: vec2<f32>;
    var param_9: vec2<f32>;

    let _e107 = (*g);
    param_5 = _e107;
    let _e108 = hash4((&param_5));
    let _e111 = (*g);
    param_6 = (_e111 + vec2(0.5f));
    param_7 = vec2<f32>(-7f, -7f);
    let _e114 = (*grid_2);
    param_8 = _e114;
    let _e115 = (*size_2);
    param_9 = _e115;
    let _e116 = arrival((&param_6), (&param_7), (&param_8), (&param_9));
    order = clamp(((((0.55f * _e108.x) + (0.45f * _e116)) - 0.2f) / 0.62f), 0f, 1f);
    let _e123 = uniforms.progress;
    let _e125 = order;
    return clamp((((_e123 - 0.48f) - (0.24f * _e125)) / 0.28f), 0f, 1f);
}

fn lambert(n_2: ptr<function, vec3<f32>>, shade: ptr<function, f32>) -> f32 {
    let _e100 = (*shade);
    let _e102 = (*n_2);
    return (1f + ((_e100 * 0.8f) * ((max(dot(_e102, vec3<f32>(-0.3f, 0.45f, 0.84f)), 0f) / 0.84f) - 1f)));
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

fn wrench(s: ptr<function, f32>) -> f32 {
    var r: f32;

    let _e100 = (*s);
    if (_e100 < 0.75f) {
        let _e102 = (*s);
        return smoothstep(0f, 0.75f, _e102);
    }
    let _e104 = (*s);
    r = ((_e104 - 0.75f) / 0.25f);
    let _e107 = r;
    let _e109 = r;
    let _e112 = r;
    return (((1f - _e107) * (1f - _e109)) * cos((7.8539815f * _e112)));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var aspect: vec2<f32>;
    var P: vec2<f32>;
    var n_3: f32;
    var grid_3: vec2<f32>;
    var size_3: vec2<f32>;
    var shade_1: f32;
    var s_1: f32;
    var amp: f32;
    var param_10: f32;
    var k2_: f32;
    var q_1: vec2<f32>;
    var c_1: f32;
    var sn: f32;
    var k_1: i32;
    var th: f32;
    var col: vec4<f32>;
    var param_11: vec2<f32>;
    var f_2: vec2<f32>;
    var cell: vec2<f32>;
    var soft: f32;
    var inX: f32;
    var Y: f32;
    var den: f32;
    var dd: f32;
    var local_2: f32;
    var band: f32;
    var e_2: vec4<f32>;
    var param_12: vec2<f32>;
    var param_13: vec3<f32>;
    var param_14: f32;
    var inside: f32;
    var pu: f32;
    var param_15: vec2<f32>;
    var param_16: vec2<f32>;
    var param_17: vec2<f32>;
    var cp_1: f32;
    var widen_1: f32;
    var cv: vec2<f32>;
    var param_18: f32;
    var param_19: f32;
    var param_20: f32;
    var param_21: f32;
    var param_22: vec2<f32>;
    var param_23: vec2<f32>;
    var param_24: f32;
    var param_25: f32;
    var param_26: f32;
    var param_27: f32;
    var ch: vec2<f32>;
    var param_28: f32;
    var param_29: f32;
    var param_30: f32;
    var param_31: f32;
    var param_32: vec2<f32>;
    var param_33: vec2<f32>;
    var param_34: f32;
    var param_35: f32;
    var param_36: f32;
    var param_37: f32;
    var crack: f32;
    var lip_1: f32;
    var cc: vec2<f32>;
    var loose: f32;
    var param_38: vec2<f32>;
    var param_39: vec2<f32>;
    var param_40: vec2<f32>;
    var param_41: vec2<f32>;
    var thc: f32;
    var nSmooth: vec3<f32>;
    var nFlat: vec3<f32>;
    var lit: f32;
    var param_42: vec3<f32>;
    var param_43: f32;
    var slip: vec2<f32>;
    var param_44: vec2<f32>;
    var param_45: f32;
    var tile: vec4<f32>;
    var param_46: vec2<f32>;
    var fl: vec2<f32>;
    var ao: f32;
    var param_47: vec2<f32>;
    var param_48: vec2<f32>;
    var param_49: vec2<f32>;
    var param_50: vec2<f32>;
    var param_51: vec2<f32>;
    var param_52: vec2<f32>;
    var param_53: vec2<f32>;
    var param_54: vec2<f32>;
    var param_55: vec2<f32>;
    var param_56: vec2<f32>;
    var param_57: vec2<f32>;
    var param_58: vec2<f32>;
    var eye: vec3<f32>;
    var dir: vec3<f32>;
    var shadow: f32;
    var bestT: f32;
    var nextT: f32;
    var topM: f32;
    var nextM: f32;
    var topUv: vec2<f32>;
    var nextUv: vec2<f32>;
    var topLit: f32;
    var nextLit: f32;
    var pcx: f32;
    var hs: vec3<f32>;
    var reach: f32;
    var reach2_: f32;
    var zMax: f32;
    var q0_: vec2<f32>;
    var margin: f32;
    var xMin: f32;
    var xMax: f32;
    var yMin: f32;
    var j_1: i32;
    var i: i32;
    var g_1: vec2<f32>;
    var c0_: vec2<f32>;
    var u: f32;
    var param_59: vec2<f32>;
    var param_60: vec2<f32>;
    var param_61: vec2<f32>;
    var h_1: vec4<f32>;
    var param_62: vec2<f32>;
    var fall: f32;
    var a: f32;
    var r_1: f32;
    var ca: f32;
    var sa: f32;
    var cr: f32;
    var sr: f32;
    var ex_1: vec3<f32>;
    var ey_1: vec3<f32>;
    var ez: vec3<f32>;
    var pivot: vec3<f32>;
    var lo: vec2<f32>;
    var hi: vec2<f32>;
    var hf: vec2<f32>;
    var off: vec2<f32>;
    var ctr: vec3<f32>;
    var toEye: vec3<f32>;
    var ax: vec2<f32>;
    var ay: vec2<f32>;
    var sd_1: vec2<f32>;
    var det: f32;
    var edgeOn: f32;
    var local_3: f32;
    var sl: vec2<f32>;
    var blur: f32;
    var sb: vec2<f32>;
    var miss: vec3<f32>;
    var sy: f32;
    var sx: f32;
    var sz_1: f32;
    var F: vec4<f32>;
    var param_63: vec3<f32>;
    var param_64: vec3<f32>;
    var param_65: vec3<f32>;
    var param_66: vec3<f32>;
    var param_67: vec3<f32>;
    var param_68: vec2<f32>;
    var param_69: vec2<f32>;
    var Sy: vec4<f32>;
    var param_70: vec3<f32>;
    var param_71: vec3<f32>;
    var param_72: vec3<f32>;
    var param_73: vec3<f32>;
    var param_74: vec3<f32>;
    var param_75: vec2<f32>;
    var param_76: vec2<f32>;
    var Sx: vec4<f32>;
    var param_77: vec3<f32>;
    var param_78: vec3<f32>;
    var param_79: vec3<f32>;
    var param_80: vec3<f32>;
    var param_81: vec3<f32>;
    var param_82: vec2<f32>;
    var param_83: vec2<f32>;
    var m_1: f32;
    var t_1: f32;
    var st: vec2<f32>;
    var lit_1: f32;
    var param_84: vec3<f32>;
    var param_85: f32;
    var param_86: vec3<f32>;
    var param_87: f32;
    var param_88: vec3<f32>;
    var param_89: f32;
    var behind: vec4<f32>;
    var param_90: vec2<f32>;
    var top: vec4<f32>;
    var param_91: vec2<f32>;
    var phi_997_: bool;
    var phi_1024_: bool;
    var phi_1051_: bool;
    var phi_1078_: bool;
    var phi_1255_: bool;
    var phi_1279_: bool;
    var phi_1287_: bool;
    var phi_1749_: bool;
    var phi_1756_: bool;
    var phi_1794_: bool;
    var phi_1800_: bool;

    let _e291 = uniforms.ratio;
    aspect = vec2<f32>(_e291, 1f);
    let _e293 = (*uv_2);
    let _e296 = aspect;
    P = ((_e293 - vec2(0.5f)) * _e296);
    let _e299 = uniforms.rows;
    n_3 = clamp(f32(_e299), 1f, 8f);
    let _e303 = uniforms.ratio;
    let _e304 = n_3;
    let _e309 = n_3;
    grid_3 = vec2<f32>(max(1f, floor(((_e303 * _e304) + 0.5f))), _e309);
    let _e311 = aspect;
    let _e312 = grid_3;
    size_3 = (_e311 / _e312);
    let _e315 = uniforms.shading;
    shade_1 = clamp(_e315, 0f, 1f);
    let _e318 = uniforms.progress;
    s_1 = clamp((_e318 / 0.48f), 0f, 1f);
    let _e322 = uniforms.twist;
    let _e325 = s_1;
    param_10 = _e325;
    let _e326 = wrench((&param_10));
    amp = ((1.25f * clamp(_e322, 0f, 1f)) * _e326);
    let _e328 = amp;
    let _e331 = uniforms.ratio;
    k2_ = ((2f * _e328) / _e331);
    let _e333 = P;
    q_1 = _e333;
    c_1 = 1f;
    sn = 0f;
    k_1 = 0i;
    loop {
        let _e334 = k_1;
        if (_e334 < 10i) {
            let _e336 = amp;
            let _e338 = q_1[0u];
            let _e341 = uniforms.ratio;
            th = (_e336 * clamp(((2f * _e338) / _e341), -1f, 1f));
            let _e345 = th;
            c_1 = cos(_e345);
            let _e347 = th;
            sn = sin(_e347);
            let _e350 = P[1u];
            let _e352 = c_1;
            let _e355 = P[1u];
            let _e356 = sn;
            q_1[1u] = ((_e350 * 1.8f) / ((_e352 * 1.8f) + (_e355 * _e356)));
            let _e362 = P[0u];
            let _e364 = q_1[1u];
            let _e365 = sn;
            q_1[0u] = ((_e362 * (1.8f - (_e364 * _e365))) / 1.8f);
            continue;
        } else {
            break;
        }
        continuing {
            let _e371 = k_1;
            k_1 = (_e371 + 1i);
        }
    }
    let _e373 = (*uv_2);
    param_11 = _e373;
    let _e374 = getToColor((&param_11));
    col = _e374;
    let _e375 = shade_1;
    let _e378 = uniforms.progress;
    let _e383 = col;
    let _e385 = (_e383.xyz * (1f - ((0.45f * _e375) * (1f - smoothstep(0.5f, 1f, _e378)))));
    col[0u] = _e385.x;
    col[1u] = _e385.y;
    col[2u] = _e385.z;
    let _e392 = q_1;
    let _e393 = aspect;
    let _e396 = size_3;
    f_2 = ((_e392 + (_e393 * 0.5f)) / _e396);
    let _e398 = f_2;
    cell = floor(_e398);
    let _e400 = amp;
    soft = (1f - min((20f * _e400), 1f));
    let _e405 = uniforms.ratio;
    let _e408 = q_1[0u];
    let _e412 = soft;
    inX = clamp(((((0.5f * _e405) - abs(_e408)) / 0.0015f) + _e412), 0f, 1f);
    let _e416 = q_1[1u];
    Y = select(-0.5f, 0.5f, (_e416 > 0f));
    let _e420 = P[1u];
    let _e421 = c_1;
    let _e423 = sn;
    den = ((_e420 * _e421) - (1.8f * _e423));
    let _e426 = den;
    if (abs(_e426) > 0.00001f) {
        let _e429 = Y;
        let _e431 = c_1;
        let _e434 = P[1u];
        let _e435 = Y;
        let _e436 = sn;
        let _e441 = den;
        local_2 = ((((1.8f * _e429) * _e431) - (_e434 * (1.8f - (_e435 * _e436)))) / _e441);
    } else {
        local_2 = -1f;
    }
    let _e443 = local_2;
    dd = _e443;
    let _e444 = inX;
    let _e445 = dd;
    let _e450 = dd;
    let _e457 = q_1[1u];
    let _e462 = q_1[1u];
    band = ((((_e444 * clamp(((_e445 / 0.0015f) + 0.5f), 0f, 1f)) * clamp((((0.03f - _e450) / 0.0015f) + 0.5f), 0f, 1f)) * step(0.5f, abs(_e457))) * step(abs(_e462), 0.6f));
    let _e466 = band;
    if (_e466 > 0f) {
        let _e469 = q_1[0u];
        let _e471 = uniforms.ratio;
        let _e474 = Y;
        param_12 = vec2<f32>(((_e469 / _e471) + 0.5f), select(0.005f, 0.995f, (_e474 > 0f)));
        let _e478 = getFromColor((&param_12));
        e_2 = _e478;
        let _e479 = Y;
        let _e481 = c_1;
        let _e483 = Y;
        let _e485 = sn;
        param_13 = vec3<f32>(0f, ((_e479 * 2f) * _e481), ((_e483 * 2f) * _e485));
        let _e488 = shade_1;
        param_14 = _e488;
        let _e489 = lambert((&param_13), (&param_14));
        let _e490 = shade_1;
        let _e494 = e_2;
        let _e496 = (_e494.xyz * (_e489 * (1f - (0.25f * _e490))));
        e_2[0u] = _e496.x;
        e_2[1u] = _e496.y;
        e_2[2u] = _e496.z;
        let _e503 = col;
        let _e504 = e_2;
        let _e505 = band;
        col = mix(_e503, _e504, vec4(_e505));
    }
    let _e508 = inX;
    let _e510 = q_1[1u];
    let _e514 = soft;
    inside = (_e508 * clamp((((0.5f - abs(_e510)) / 0.0015f) + _e514), 0f, 1f));
    let _e518 = cell;
    param_15 = _e518;
    let _e519 = grid_3;
    param_16 = _e519;
    let _e520 = size_3;
    param_17 = _e520;
    let _e521 = popU((&param_15), (&param_16), (&param_17));
    pu = _e521;
    let _e522 = s_1;
    cp_1 = ((_e522 - 0.1f) / 0.62f);
    let _e525 = s_1;
    widen_1 = smoothstep(0.75f, 0.85f, _e525);
    let _e528 = f_2[0u];
    param_18 = _e528;
    let _e530 = f_2[1u];
    param_19 = _e530;
    let _e532 = grid_3[0u];
    param_20 = _e532;
    param_21 = 0f;
    let _e533 = grid_3;
    param_22 = _e533;
    let _e534 = size_3;
    param_23 = _e534;
    let _e536 = size_3[0u];
    param_24 = _e536;
    let _e537 = cp_1;
    param_25 = _e537;
    let _e538 = widen_1;
    param_26 = _e538;
    param_27 = 1f;
    let _e539 = crackAt((&param_18), (&param_19), (&param_20), (&param_21), (&param_22), (&param_23), (&param_24), (&param_25), (&param_26), (&param_27));
    cv = _e539;
    let _e541 = f_2[1u];
    param_28 = _e541;
    let _e543 = f_2[0u];
    param_29 = _e543;
    let _e545 = grid_3[1u];
    param_30 = _e545;
    param_31 = 1f;
    let _e546 = grid_3;
    param_32 = _e546;
    let _e547 = size_3;
    param_33 = _e547;
    let _e549 = size_3[1u];
    param_34 = _e549;
    let _e550 = cp_1;
    param_35 = _e550;
    let _e551 = widen_1;
    param_36 = _e551;
    param_37 = -1f;
    let _e552 = crackAt((&param_28), (&param_29), (&param_30), (&param_31), (&param_32), (&param_33), (&param_34), (&param_35), (&param_36), (&param_37));
    ch = _e552;
    let _e554 = cv[0u];
    let _e556 = ch[0u];
    crack = max(_e554, _e556);
    let _e558 = inside;
    let _e560 = pu;
    if ((_e558 > 0f) && (_e560 <= 0f)) {
        let _e564 = cv[1u];
        let _e566 = ch[1u];
        let _e568 = crack;
        lip_1 = (max(_e564, _e566) * (1f - _e568));
        let _e571 = cell;
        let _e574 = size_3;
        let _e576 = aspect;
        cc = (((_e571 + vec2(0.5f)) * _e574) - (_e576 * 0.5f));
        let _e579 = cp_1;
        let _e580 = cell;
        param_38 = (_e580 + vec2(0.5f));
        param_39 = vec2<f32>(-3f, -3f);
        let _e583 = grid_3;
        param_40 = _e583;
        let _e584 = size_3;
        param_41 = _e584;
        let _e585 = arrival((&param_38), (&param_39), (&param_40), (&param_41));
        loose = clamp(((_e579 - _e585) / 0.3f), 0f, 1f);
        let _e589 = amp;
        let _e591 = cc[0u];
        let _e594 = uniforms.ratio;
        thc = (_e589 * clamp(((2f * _e591) / _e594), -1f, 1f));
        let _e599 = q_1[1u];
        let _e601 = k2_;
        let _e603 = sn;
        let _e605 = c_1;
        nSmooth = normalize(vec3<f32>((-(_e599) * _e601), -(_e603), _e605));
        let _e608 = thc;
        let _e611 = thc;
        nFlat = vec3<f32>(0f, -(sin(_e608)), cos(_e611));
        let _e614 = nSmooth;
        let _e615 = nFlat;
        let _e616 = loose;
        param_42 = normalize(mix(_e614, _e615, vec3(_e616)));
        let _e620 = shade_1;
        param_43 = _e620;
        let _e621 = lambert((&param_42), (&param_43));
        lit = _e621;
        let _e622 = cell;
        param_44 = (_e622 + vec2(5f));
        let _e625 = hash4((&param_44));
        let _e630 = loose;
        let _e632 = s_1;
        param_45 = _e632;
        let _e633 = wrench((&param_45));
        slip = ((((_e625.xy - vec2(0.5f)) * 0.012f) * _e630) * _e633);
        let _e635 = q_1;
        let _e636 = slip;
        let _e638 = aspect;
        param_46 = (((_e635 - _e636) / _e638) + vec2(0.5f));
        let _e642 = getFromColor((&param_46));
        tile = _e642;
        let _e643 = tile;
        let _e645 = lit;
        let _e647 = crack;
        let _e651 = lip_1;
        let _e654 = tile[3u];
        let _e657 = (((_e643.xyz * _e645) * (1f - (0.8f * _e647))) + vec3(((0.3f * _e651) * _e654)));
        tile[0u] = _e657.x;
        tile[1u] = _e657.y;
        tile[2u] = _e657.z;
        let _e664 = col;
        let _e665 = tile;
        let _e666 = inside;
        col = mix(_e664, _e665, vec4(_e666));
    } else {
        let _e669 = pu;
        if (_e669 > 0f) {
            let _e671 = f_2;
            let _e673 = size_3;
            fl = (fract(_e671) * _e673);
            ao = 0f;
            let _e675 = cell;
            param_47 = (_e675 + vec2<f32>(-1f, 0f));
            let _e677 = grid_3;
            param_48 = _e677;
            let _e678 = size_3;
            param_49 = _e678;
            let _e679 = popU((&param_47), (&param_48), (&param_49));
            let _e680 = (_e679 <= 0f);
            phi_997_ = _e680;
            if _e680 {
                let _e682 = cell[0u];
                phi_997_ = (_e682 > 0f);
            }
            let _e685 = phi_997_;
            if _e685 {
                let _e686 = ao;
                let _e688 = fl[0u];
                ao = max(_e686, (1f - (_e688 / 0.03f)));
            }
            let _e692 = cell;
            param_50 = (_e692 + vec2<f32>(1f, 0f));
            let _e694 = grid_3;
            param_51 = _e694;
            let _e695 = size_3;
            param_52 = _e695;
            let _e696 = popU((&param_50), (&param_51), (&param_52));
            let _e697 = (_e696 <= 0f);
            phi_1024_ = _e697;
            if _e697 {
                let _e699 = cell[0u];
                let _e701 = grid_3[0u];
                phi_1024_ = (_e699 < (_e701 - 1f));
            }
            let _e705 = phi_1024_;
            if _e705 {
                let _e706 = ao;
                let _e708 = size_3[0u];
                let _e710 = fl[0u];
                ao = max(_e706, (1f - ((_e708 - _e710) / 0.03f)));
            }
            let _e715 = cell;
            param_53 = (_e715 + vec2<f32>(0f, -1f));
            let _e717 = grid_3;
            param_54 = _e717;
            let _e718 = size_3;
            param_55 = _e718;
            let _e719 = popU((&param_53), (&param_54), (&param_55));
            let _e720 = (_e719 <= 0f);
            phi_1051_ = _e720;
            if _e720 {
                let _e722 = cell[1u];
                phi_1051_ = (_e722 > 0f);
            }
            let _e725 = phi_1051_;
            if _e725 {
                let _e726 = ao;
                let _e728 = fl[1u];
                ao = max(_e726, (1f - (_e728 / 0.03f)));
            }
            let _e732 = cell;
            param_56 = (_e732 + vec2<f32>(0f, 1f));
            let _e734 = grid_3;
            param_57 = _e734;
            let _e735 = size_3;
            param_58 = _e735;
            let _e736 = popU((&param_56), (&param_57), (&param_58));
            let _e737 = (_e736 <= 0f);
            phi_1078_ = _e737;
            if _e737 {
                let _e739 = cell[1u];
                let _e741 = grid_3[1u];
                phi_1078_ = (_e739 < (_e741 - 1f));
            }
            let _e745 = phi_1078_;
            if _e745 {
                let _e746 = ao;
                let _e748 = size_3[1u];
                let _e750 = fl[1u];
                ao = max(_e746, (1f - ((_e748 - _e750) / 0.03f)));
            }
            let _e755 = shade_1;
            let _e757 = ao;
            let _e761 = crack;
            let _e763 = pu;
            let _e769 = col;
            let _e771 = (_e769.xyz * ((1f - ((0.5f * _e755) * clamp(_e757, 0f, 1f))) * (1f - ((0.8f * _e761) * (1f - smoothstep(0f, 0.25f, _e763))))));
            col[0u] = _e771.x;
            col[1u] = _e771.y;
            col[2u] = _e771.z;
        }
    }
    eye = vec3<f32>(0f, 0f, 1.8f);
    let _e778 = P;
    dir = vec3<f32>(_e778.x, _e778.y, -1.8f);
    shadow = 0f;
    bestT = 100000f;
    nextT = 100000f;
    topM = 0f;
    nextM = 0f;
    topUv = vec2<f32>(0.5f, 0.5f);
    nextUv = vec2<f32>(0.5f, 0.5f);
    topLit = 1f;
    nextLit = 1f;
    let _e783 = P[0u];
    let _e786 = uniforms.ratio;
    let _e790 = size_3[0u];
    pcx = floor((((_e783 / 1.1f) + (0.5f * _e786)) / _e790));
    let _e793 = size_3;
    let _e794 = (_e793 * 0.5f);
    hs = vec3<f32>(_e794.x, _e794.y, 0.015f);
    let _e798 = hs;
    reach = (length(_e798) + 0.03f);
    let _e801 = reach;
    let _e802 = reach;
    let _e804 = dir;
    let _e805 = dir;
    reach2_ = ((_e801 * _e802) * dot(_e804, _e805));
    let _e808 = reach;
    zMax = (0.3f + _e808);
    let _e810 = P;
    let _e811 = zMax;
    q0_ = (_e810 * (1f - (_e811 / 1.8f)));
    let _e815 = reach;
    margin = (0.12f + (1.6f * _e815));
    let _e819 = P[0u];
    let _e821 = q0_[0u];
    let _e824 = P[0u];
    let _e825 = zMax;
    let _e829 = margin;
    xMin = (min(min(_e819, _e821), (_e824 + (-0.35714287f * _e825))) - _e829);
    let _e832 = P[0u];
    let _e834 = q0_[0u];
    let _e836 = margin;
    xMax = (max(_e832, _e834) + _e836);
    let _e839 = P[1u];
    let _e841 = q0_[1u];
    let _e843 = margin;
    yMin = (min(_e839, _e841) - _e843);
    j_1 = 0i;
    loop {
        let _e845 = j_1;
        if (_e845 < 8i) {
            let _e847 = j_1;
            let _e850 = grid_3[1u];
            if (f32(_e847) >= _e850) {
                break;
            }
            i = -3i;
            loop {
                let _e852 = i;
                if (_e852 <= 3i) {
                    let _e854 = pcx;
                    let _e855 = i;
                    let _e858 = j_1;
                    g_1 = vec2<f32>((_e854 + f32(_e855)), f32(_e858));
                    let _e862 = g_1[0u];
                    let _e863 = (_e862 < 0f);
                    phi_1255_ = _e863;
                    if !(_e863) {
                        let _e866 = g_1[0u];
                        let _e868 = grid_3[0u];
                        phi_1255_ = (_e866 >= _e868);
                    }
                    let _e871 = phi_1255_;
                    if _e871 {
                        continue;
                    }
                    let _e872 = g_1;
                    let _e875 = size_3;
                    let _e877 = aspect;
                    c0_ = (((_e872 + vec2(0.5f)) * _e875) - (_e877 * 0.5f));
                    let _e881 = c0_[0u];
                    let _e882 = xMin;
                    let _e883 = (_e881 < _e882);
                    phi_1279_ = _e883;
                    if !(_e883) {
                        let _e886 = c0_[0u];
                        let _e887 = xMax;
                        phi_1279_ = (_e886 > _e887);
                    }
                    let _e890 = phi_1279_;
                    phi_1287_ = _e890;
                    if !(_e890) {
                        let _e893 = c0_[1u];
                        let _e894 = yMin;
                        phi_1287_ = (_e893 < _e894);
                    }
                    let _e897 = phi_1287_;
                    if _e897 {
                        continue;
                    }
                    let _e898 = g_1;
                    param_59 = _e898;
                    let _e899 = grid_3;
                    param_60 = _e899;
                    let _e900 = size_3;
                    param_61 = _e900;
                    let _e901 = popU((&param_59), (&param_60), (&param_61));
                    u = _e901;
                    let _e902 = u;
                    let _e904 = u;
                    if ((_e902 <= 0f) || (_e904 >= 1f)) {
                        continue;
                    }
                    let _e907 = g_1;
                    param_62 = (_e907 + vec2(17f));
                    let _e910 = hash4((&param_62));
                    h_1 = _e910;
                    let _e911 = u;
                    fall = max((_e911 - 0.2f), 0f);
                    let _e915 = h_1[1u];
                    let _e918 = u;
                    let _e920 = u;
                    a = (((0.9f + (0.3f * _e915)) * _e918) * (1.6f - (0.6f * _e920)));
                    let _e925 = h_1[2u];
                    let _e928 = fall;
                    r_1 = (((_e925 - 0.5f) * 0.6f) * _e928);
                    let _e930 = a;
                    ca = cos(_e930);
                    let _e932 = a;
                    sa = sin(_e932);
                    let _e934 = r_1;
                    cr = cos(_e934);
                    let _e936 = r_1;
                    sr = sin(_e936);
                    let _e938 = cr;
                    let _e939 = sr;
                    ex_1 = vec3<f32>(_e938, _e939, 0f);
                    let _e941 = sr;
                    let _e943 = ca;
                    let _e945 = cr;
                    let _e946 = ca;
                    let _e948 = sa;
                    ey_1 = vec3<f32>((-(_e941) * _e943), (_e945 * _e946), _e948);
                    let _e950 = sr;
                    let _e951 = sa;
                    let _e953 = cr;
                    let _e955 = sa;
                    let _e957 = ca;
                    ez = vec3<f32>((_e950 * _e951), (-(_e953) * _e955), _e957);
                    let _e960 = c0_[0u];
                    let _e962 = h_1[3u];
                    let _e965 = fall;
                    let _e969 = c0_[1u];
                    let _e971 = hs[1u];
                    let _e974 = c0_[1u];
                    let _e976 = hs[1u];
                    let _e980 = size_3[1u];
                    let _e983 = fall;
                    let _e985 = fall;
                    let _e989 = u;
                    let _e992 = fall;
                    pivot = vec3<f32>((_e960 + (((_e962 - 0.5f) * 0.2f) * _e965)), ((_e969 - _e971) - ((((((_e974 - _e976) + 0.55f) + (0.9f * _e980)) * _e983) * _e985) / 0.64f)), ((0.07f * smoothstep(0f, 0.12f, _e989)) + (0.25f * _e992)));
                    let _e996 = g_1;
                    lo = (step(vec2(0.5f), _e996) * 0.005f);
                    let _e1000 = g_1;
                    let _e1001 = grid_3;
                    hi = (step(_e1000, (_e1001 - vec2(1.5f))) * 0.005f);
                    let _e1006 = hs;
                    let _e1008 = lo;
                    let _e1009 = hi;
                    hf = (_e1006.xy - ((_e1008 + _e1009) * 0.5f));
                    let _e1013 = lo;
                    let _e1014 = hi;
                    off = ((_e1013 - _e1014) * 0.5f);
                    let _e1017 = pivot;
                    let _e1018 = ey_1;
                    let _e1020 = hs[1u];
                    let _e1023 = ez;
                    let _e1025 = hs[2u];
                    let _e1028 = ex_1;
                    let _e1030 = off[0u];
                    let _e1033 = ey_1;
                    let _e1035 = off[1u];
                    ctr = ((((_e1017 + (_e1018 * _e1020)) - (_e1023 * _e1025)) + (_e1028 * _e1030)) + (_e1033 * _e1035));
                    let _e1038 = eye;
                    let _e1039 = ctr;
                    toEye = (_e1038 - _e1039);
                    let _e1041 = ex_1;
                    let _e1044 = ex_1[2u];
                    ax = (_e1041.xy - (vec2<f32>(-0.35714287f, 0.53571427f) * _e1044));
                    let _e1047 = ey_1;
                    let _e1050 = ey_1[2u];
                    ay = (_e1047.xy - (vec2<f32>(-0.35714287f, 0.53571427f) * _e1050));
                    let _e1053 = P;
                    let _e1054 = ctr;
                    let _e1057 = ctr[2u];
                    sd_1 = (_e1053 - (_e1054.xy - (vec2<f32>(-0.35714287f, 0.53571427f) * _e1057)));
                    let _e1062 = ax[0u];
                    let _e1064 = ay[1u];
                    let _e1067 = ax[1u];
                    let _e1069 = ay[0u];
                    det = ((_e1062 * _e1064) - (_e1067 * _e1069));
                    let _e1072 = det;
                    edgeOn = smoothstep(0.02f, 0.15f, abs(_e1072));
                    let _e1075 = det;
                    if (abs(_e1075) < 0.05f) {
                        let _e1078 = det;
                        local_3 = select(0.05f, -0.05f, (_e1078 < 0f));
                    } else {
                        let _e1081 = det;
                        local_3 = _e1081;
                    }
                    let _e1082 = local_3;
                    det = _e1082;
                    let _e1084 = sd_1[0u];
                    let _e1086 = ay[1u];
                    let _e1089 = sd_1[1u];
                    let _e1091 = ay[0u];
                    let _e1095 = ax[0u];
                    let _e1097 = sd_1[1u];
                    let _e1100 = ax[1u];
                    let _e1102 = sd_1[0u];
                    let _e1106 = det;
                    sl = (vec2<f32>(((_e1084 * _e1086) - (_e1089 * _e1091)), ((_e1095 * _e1097) - (_e1100 * _e1102))) / vec2(_e1106));
                    let _e1110 = ctr[2u];
                    blur = (0.004f + (0.12f * _e1110));
                    let _e1113 = hs;
                    let _e1115 = sl;
                    sb = (_e1113.xy - abs(_e1115));
                    let _e1118 = shadow;
                    let _e1119 = blur;
                    let _e1121 = blur;
                    let _e1123 = sb[0u];
                    let _e1125 = sb[1u];
                    let _e1128 = u;
                    let _e1131 = u;
                    let _e1134 = edgeOn;
                    let _e1137 = ctr[2u];
                    shadow = max(_e1118, ((((smoothstep(-(_e1119), _e1121, min(_e1123, _e1125)) * (1f - _e1128)) * smoothstep(0f, 0.05f, _e1131)) * _e1134) / (1f + (2f * _e1137))));
                    let _e1142 = toEye;
                    let _e1143 = dir;
                    miss = cross(_e1142, _e1143);
                    let _e1145 = miss;
                    let _e1146 = miss;
                    let _e1148 = reach2_;
                    if (dot(_e1145, _e1146) > _e1148) {
                        continue;
                    }
                    let _e1150 = ey_1;
                    let _e1151 = toEye;
                    sy = select(-1f, 1f, (dot(_e1150, _e1151) > 0f));
                    let _e1155 = ex_1;
                    let _e1156 = toEye;
                    sx = select(-1f, 1f, (dot(_e1155, _e1156) > 0f));
                    let _e1160 = ez;
                    let _e1161 = toEye;
                    sz_1 = select(-1f, 1f, (dot(_e1160, _e1161) > 0f));
                    let _e1165 = ctr;
                    let _e1166 = ez;
                    let _e1167 = sz_1;
                    let _e1169 = hs[2u];
                    let _e1173 = sx;
                    let _e1174 = sy;
                    let _e1176 = eye;
                    param_63 = _e1176;
                    let _e1177 = dir;
                    param_64 = _e1177;
                    param_65 = (_e1165 + (_e1166 * (_e1167 * _e1169)));
                    let _e1178 = ex_1;
                    param_66 = _e1178;
                    let _e1179 = ey_1;
                    param_67 = _e1179;
                    let _e1180 = hf;
                    param_68 = _e1180;
                    param_69 = vec2<f32>(_e1173, _e1174);
                    let _e1181 = face((&param_63), (&param_64), (&param_65), (&param_66), (&param_67), (&param_68), (&param_69));
                    F = _e1181;
                    let _e1182 = ctr;
                    let _e1183 = ey_1;
                    let _e1184 = sy;
                    let _e1186 = hf[1u];
                    let _e1191 = hf[0u];
                    let _e1193 = hs[2u];
                    let _e1195 = sx;
                    let _e1196 = sz_1;
                    let _e1198 = eye;
                    param_70 = _e1198;
                    let _e1199 = dir;
                    param_71 = _e1199;
                    param_72 = (_e1182 + (_e1183 * (_e1184 * _e1186)));
                    let _e1200 = ex_1;
                    param_73 = _e1200;
                    let _e1201 = ez;
                    param_74 = _e1201;
                    param_75 = vec2<f32>(_e1191, _e1193);
                    param_76 = vec2<f32>(_e1195, _e1196);
                    let _e1202 = face((&param_70), (&param_71), (&param_72), (&param_73), (&param_74), (&param_75), (&param_76));
                    Sy = _e1202;
                    let _e1203 = ctr;
                    let _e1204 = ex_1;
                    let _e1205 = sx;
                    let _e1207 = hf[0u];
                    let _e1212 = hf[1u];
                    let _e1214 = hs[2u];
                    let _e1216 = sy;
                    let _e1217 = sz_1;
                    let _e1219 = eye;
                    param_77 = _e1219;
                    let _e1220 = dir;
                    param_78 = _e1220;
                    param_79 = (_e1203 + (_e1204 * (_e1205 * _e1207)));
                    let _e1221 = ey_1;
                    param_80 = _e1221;
                    let _e1222 = ez;
                    param_81 = _e1222;
                    param_82 = vec2<f32>(_e1212, _e1214);
                    param_83 = vec2<f32>(_e1216, _e1217);
                    let _e1223 = face((&param_77), (&param_78), (&param_79), (&param_80), (&param_81), (&param_82), (&param_83));
                    Sx = _e1223;
                    let _e1225 = F[0u];
                    let _e1227 = Sy[0u];
                    let _e1229 = Sx[0u];
                    m_1 = max(_e1225, max(_e1227, _e1229));
                    let _e1232 = m_1;
                    if (_e1232 <= 0f) {
                        continue;
                    }
                    t_1 = 100000f;
                    st = vec2<f32>(0f, 0f);
                    lit_1 = 1f;
                    let _e1235 = F[0u];
                    if (_e1235 > 0f) {
                        let _e1238 = F[1u];
                        t_1 = _e1238;
                        let _e1239 = c0_;
                        let _e1240 = off;
                        let _e1242 = F;
                        st = ((_e1239 + _e1240) + _e1242.zw);
                        let _e1245 = ez;
                        let _e1246 = sz_1;
                        param_84 = (_e1245 * _e1246);
                        let _e1248 = shade_1;
                        param_85 = _e1248;
                        let _e1249 = lambert((&param_84), (&param_85));
                        let _e1250 = sz_1;
                        lit_1 = (_e1249 * select(0.6f, 1f, (_e1250 > 0f)));
                    }
                    let _e1255 = Sy[0u];
                    let _e1256 = (_e1255 > 0f);
                    phi_1749_ = _e1256;
                    if _e1256 {
                        let _e1258 = Sy[1u];
                        let _e1259 = t_1;
                        phi_1749_ = (_e1258 < (_e1259 - 0.0001f));
                    }
                    let _e1263 = phi_1749_;
                    phi_1756_ = _e1263;
                    if _e1263 {
                        let _e1265 = F[0u];
                        phi_1756_ = (_e1265 < 0.99f);
                    }
                    let _e1268 = phi_1756_;
                    if _e1268 {
                        let _e1270 = Sy[1u];
                        t_1 = _e1270;
                        let _e1271 = c0_;
                        let _e1272 = off;
                        let _e1275 = Sy[2u];
                        let _e1276 = sy;
                        let _e1278 = hf[1u];
                        st = ((_e1271 + _e1272) + vec2<f32>(_e1275, (_e1276 * (_e1278 - 0.002f))));
                        let _e1283 = ey_1;
                        let _e1284 = sy;
                        param_86 = (_e1283 * _e1284);
                        let _e1286 = shade_1;
                        param_87 = _e1286;
                        let _e1287 = lambert((&param_86), (&param_87));
                        let _e1288 = shade_1;
                        lit_1 = (_e1287 * (1f - (0.2f * _e1288)));
                    }
                    let _e1293 = Sx[0u];
                    let _e1294 = (_e1293 > 0f);
                    phi_1794_ = _e1294;
                    if _e1294 {
                        let _e1296 = Sx[1u];
                        let _e1297 = t_1;
                        phi_1794_ = (_e1296 < (_e1297 - 0.0001f));
                    }
                    let _e1301 = phi_1794_;
                    phi_1800_ = _e1301;
                    if _e1301 {
                        let _e1303 = F[0u];
                        phi_1800_ = (_e1303 < 0.99f);
                    }
                    let _e1306 = phi_1800_;
                    if _e1306 {
                        let _e1308 = Sx[1u];
                        t_1 = _e1308;
                        let _e1309 = c0_;
                        let _e1310 = off;
                        let _e1312 = sx;
                        let _e1314 = hf[0u];
                        let _e1318 = Sx[2u];
                        st = ((_e1309 + _e1310) + vec2<f32>((_e1312 * (_e1314 - 0.002f)), _e1318));
                        let _e1321 = ex_1;
                        let _e1322 = sx;
                        param_88 = (_e1321 * _e1322);
                        let _e1324 = shade_1;
                        param_89 = _e1324;
                        let _e1325 = lambert((&param_88), (&param_89));
                        let _e1326 = shade_1;
                        lit_1 = (_e1325 * (1f - (0.2f * _e1326)));
                    }
                    let _e1330 = t_1;
                    let _e1331 = bestT;
                    if (_e1330 < _e1331) {
                        let _e1333 = bestT;
                        nextT = _e1333;
                        let _e1334 = topM;
                        nextM = _e1334;
                        let _e1335 = topUv;
                        nextUv = _e1335;
                        let _e1336 = topLit;
                        nextLit = _e1336;
                        let _e1337 = t_1;
                        bestT = _e1337;
                        let _e1338 = m_1;
                        topM = _e1338;
                        let _e1339 = st;
                        let _e1340 = aspect;
                        topUv = ((_e1339 / _e1340) + vec2(0.5f));
                        let _e1344 = lit_1;
                        topLit = _e1344;
                    } else {
                        let _e1345 = t_1;
                        let _e1346 = nextT;
                        if (_e1345 < _e1346) {
                            let _e1348 = t_1;
                            nextT = _e1348;
                            let _e1349 = m_1;
                            nextM = _e1349;
                            let _e1350 = st;
                            let _e1351 = aspect;
                            nextUv = ((_e1350 / _e1351) + vec2(0.5f));
                            let _e1355 = lit_1;
                            nextLit = _e1355;
                        }
                    }
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e1356 = i;
                    i = (_e1356 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e1358 = j_1;
            j_1 = (_e1358 + 1i);
        }
    }
    let _e1360 = shade_1;
    let _e1362 = shadow;
    let _e1365 = col;
    let _e1367 = (_e1365.xyz * (1f - ((0.6f * _e1360) * _e1362)));
    col[0u] = _e1367.x;
    col[1u] = _e1367.y;
    col[2u] = _e1367.z;
    let _e1374 = nextUv;
    param_90 = clamp(_e1374, vec2(0f), vec2(1f));
    let _e1378 = getFromColor((&param_90));
    behind = _e1378;
    let _e1379 = nextLit;
    let _e1380 = behind;
    let _e1382 = (_e1380.xyz * _e1379);
    behind[0u] = _e1382.x;
    behind[1u] = _e1382.y;
    behind[2u] = _e1382.z;
    let _e1389 = topUv;
    param_91 = clamp(_e1389, vec2(0f), vec2(1f));
    let _e1393 = getFromColor((&param_91));
    top = _e1393;
    let _e1394 = topLit;
    let _e1395 = top;
    let _e1397 = (_e1395.xyz * _e1394);
    top[0u] = _e1397.x;
    top[1u] = _e1397.y;
    top[2u] = _e1397.z;
    let _e1404 = col;
    let _e1405 = behind;
    let _e1406 = nextM;
    let _e1409 = top;
    let _e1410 = topM;
    return mix(mix(_e1404, _e1405, vec4(_e1406)), _e1409, vec4(_e1410));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.rows = i32(round(params.rows));
    uniforms.twist = params.twist;
    uniforms.shading = params.shading;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
