// Adapted from gl-transitions@3.7.0 (Condensation)
struct Params {
    droplets: f32,
    milk: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    droplets: f32,
    milk: f32,
}

var<private> uniforms: GlUniforms;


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

fn scene(uv_2: ptr<function, vec2<f32>>, m: ptr<function, f32>) -> vec4<f32> {
    var a: vec4<f32>;
    var param: vec2<f32>;
    var b: vec4<f32>;
    var param_1: vec2<f32>;

    let _e114 = (*uv_2);
    let _e115 = vec2(2f);
    (*uv_2) = (_e114 - (floor((_e114 / _e115)) * _e115));
    let _e120 = (*uv_2);
    let _e121 = (*uv_2);
    (*uv_2) = min(_e120, (vec2(2f) - _e121));
    let _e125 = (*uv_2);
    param = _e125;
    let _e126 = getFromColor((&param));
    a = _e126;
    let _e127 = (*uv_2);
    param_1 = _e127;
    let _e128 = getToColor((&param_1));
    b = _e128;
    let _e129 = a;
    let _e132 = a[3u];
    let _e133 = (_e129.xyz * _e132);
    let _e135 = a[3u];
    let _e140 = b;
    let _e143 = b[3u];
    let _e144 = (_e140.xyz * _e143);
    let _e146 = b[3u];
    let _e151 = (*m);
    return mix(vec4<f32>(_e133.x, _e133.y, _e133.z, _e135), vec4<f32>(_e144.x, _e144.y, _e144.z, _e146), vec4(_e151));
}

fn merge(a_1: ptr<function, vec4<f32>>, b_1: ptr<function, vec4<f32>>) -> vec4<f32> {
    var k: f32;
    var h: f32;
    var c: vec4<f32>;

    k = 0.03f;
    let _e114 = (*b_1)[0u];
    let _e116 = (*a_1)[0u];
    let _e119 = k;
    h = clamp((0.5f + ((0.5f * (_e114 - _e116)) / _e119)), 0f, 1f);
    let _e123 = (*a_1);
    let _e124 = (*b_1);
    let _e125 = h;
    c = mix(_e123, _e124, vec4(_e125));
    let _e128 = k;
    let _e129 = h;
    let _e131 = h;
    let _e135 = c[0u];
    c[0u] = (_e135 + ((_e128 * _e129) * (1f - _e131)));
    let _e138 = c;
    return _e138;
}

fn bead(g: ptr<function, vec2<f32>>, ctr: ptr<function, vec2<f32>>, r: ptr<function, f32>, cell: ptr<function, f32>) -> vec4<f32> {
    var rs: f32;
    var d: vec2<f32>;
    var w: f32;
    var sw: f32;
    var slope: vec2<f32>;
    var local: f32;

    let _e118 = (*r);
    rs = max(_e118, 0.001f);
    let _e120 = (*g);
    let _e121 = (*ctr);
    d = ((_e120 - _e121) * vec2<f32>(1f, 1.08f));
    let _e124 = d;
    let _e125 = d;
    let _e127 = rs;
    let _e128 = rs;
    w = max((1f - (dot(_e124, _e125) / (_e127 * _e128))), 0f);
    let _e133 = w;
    sw = sqrt(_e133);
    let _e135 = d;
    let _e137 = sw;
    let _e139 = rs;
    let _e140 = w;
    let _e145 = (*r);
    slope = (((-(_e135) * _e137) / vec2((_e139 * (_e140 + 0.01f)))) * min((_e145 * 1000f), 1f));
    let _e149 = w;
    if (_e149 > 0f) {
        let _e151 = (*r);
        let _e152 = sw;
        local = (_e151 * _e152);
    } else {
        local = -1f;
    }
    let _e154 = local;
    let _e155 = slope;
    let _e156 = slope;
    let _e158 = (*cell);
    return vec4<f32>(_e154, _e155.x, _e155.y, (length(_e156) / _e158));
}

fn front_u0028_() -> f32 {
    var e: f32;

    let _e110 = uniforms.progress;
    e = clamp((_e110 / 0.3f), 0f, 1f);
    let _e113 = e;
    let _e115 = e;
    return mix(-0.4f, 1.6f, (1f - ((1f - _e113) * (1f - _e115))));
}

fn beadSize(rr: ptr<function, f32>, lag: ptr<function, f32>) -> f32 {
    var end: f32;

    let _e111 = (*rr);
    end = (0.8f + (0.2f * clamp((1f - _e111), 0f, 1f)));
    let _e116 = front_u0028_();
    let _e117 = (*lag);
    let _e119 = (*rr);
    let _e122 = end;
    let _e124 = uniforms.progress;
    return (smoothstep(0f, 0.3f, ((_e116 - _e117) - _e119)) * sqrt(clamp(((_e122 - _e124) / 0.3f), 0f, 1f)));
}

fn reach(q: ptr<function, vec2<f32>>, jitter: ptr<function, f32>) -> f32 {
    let _e110 = (*q);
    let _e115 = uniforms.ratio;
    let _e120 = (*jitter);
    return ((length(((_e110 - vec2<f32>(0.06f, -0.04f)) * vec2<f32>(0.85f, 1f))) / (0.5f * length(vec2<f32>(_e115, 1f)))) + (0.35f * (_e120 - 0.5f)));
}

fn gl_hash(p: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e110 = (*p);
    p3_ = fract((_e110.xyx * vec3<f32>(0.1031f, 0.103f, 0.0973f)));
    let _e114 = p3_;
    let _e115 = p3_;
    let _e120 = p3_;
    p3_ = (_e120 + vec3(dot(_e114, (_e115.yxz + vec3(33.33f)))));
    let _e124 = p3_[0u];
    let _e126 = p3_[1u];
    let _e129 = p3_[2u];
    return fract(((_e124 + _e126) * _e129));
}

fn beads(acc: ptr<function, vec4<f32>>, q_1: ptr<function, vec2<f32>>, cell_1: ptr<function, f32>, fill: ptr<function, f32>, lag_1: ptr<function, f32>, grow: ptr<function, f32>, salt: ptr<function, f32>) -> vec4<f32> {
    var g_1: vec2<f32>;
    var base: vec2<f32>;
    var j: i32;
    var i: i32;
    var c_1: vec2<f32>;
    var h_1: f32;
    var param_2: vec2<f32>;
    var ctr_1: vec2<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<f32>;
    var size: f32;
    var param_5: vec2<f32>;
    var param_6: vec2<f32>;
    var param_7: f32;
    var param_8: f32;
    var param_9: f32;
    var r_1: f32;
    var param_10: vec2<f32>;
    var param_11: vec2<f32>;
    var param_12: vec2<f32>;
    var param_13: f32;
    var param_14: f32;
    var param_15: vec4<f32>;
    var param_16: vec4<f32>;

    let _e139 = (*q_1);
    let _e140 = (*cell_1);
    g_1 = (_e139 / vec2(_e140));
    let _e143 = g_1;
    base = floor(_e143);
    j = -1i;
    loop {
        let _e145 = j;
        if (_e145 <= 1i) {
            i = -1i;
            loop {
                let _e147 = i;
                if (_e147 <= 1i) {
                    let _e149 = base;
                    let _e150 = i;
                    let _e152 = j;
                    let _e156 = (*salt);
                    c_1 = ((_e149 + vec2<f32>(f32(_e150), f32(_e152))) + vec2(_e156));
                    let _e159 = c_1;
                    param_2 = _e159;
                    let _e160 = gl_hash((&param_2));
                    h_1 = _e160;
                    let _e161 = c_1;
                    let _e162 = (*salt);
                    let _e167 = c_1;
                    param_3 = (_e167 + vec2(17f));
                    let _e170 = gl_hash((&param_3));
                    let _e171 = c_1;
                    param_4 = (_e171 + vec2(31f));
                    let _e174 = gl_hash((&param_4));
                    ctr_1 = (((_e161 - vec2(_e162)) + vec2(0.2f)) + (vec2<f32>(_e170, _e174) * 0.6f));
                    let _e178 = ctr_1;
                    let _e179 = (*cell_1);
                    let _e181 = c_1;
                    param_5 = (_e181 + vec2(71f));
                    let _e184 = gl_hash((&param_5));
                    param_6 = (_e178 * _e179);
                    param_7 = _e184;
                    let _e185 = reach((&param_6), (&param_7));
                    param_8 = _e185;
                    let _e186 = (*lag_1);
                    param_9 = _e186;
                    let _e187 = beadSize((&param_8), (&param_9));
                    let _e188 = (*grow);
                    size = (_e187 * _e188);
                    let _e190 = h_1;
                    let _e192 = h_1;
                    let _e195 = size;
                    let _e197 = (*fill);
                    let _e199 = c_1;
                    param_10 = (_e199 + vec2(53f));
                    let _e202 = gl_hash((&param_10));
                    r_1 = (((0.16f + ((0.34f * _e190) * _e192)) * _e195) * step((1f - _e197), _e202));
                    let _e205 = g_1;
                    param_11 = _e205;
                    let _e206 = ctr_1;
                    param_12 = _e206;
                    let _e207 = r_1;
                    param_13 = _e207;
                    let _e208 = (*cell_1);
                    param_14 = _e208;
                    let _e209 = bead((&param_11), (&param_12), (&param_13), (&param_14));
                    let _e210 = (*acc);
                    param_15 = _e210;
                    param_16 = _e209;
                    let _e211 = merge((&param_15), (&param_16));
                    (*acc) = _e211;
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e212 = i;
                    i = (_e212 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e214 = j;
            j = (_e214 + 1i);
        }
    }
    let _e216 = (*acc);
    return _e216;
}

fn noise(p_1: ptr<function, vec2<f32>>) -> f32 {
    var i_1: vec2<f32>;
    var f: vec2<f32>;
    var param_17: vec2<f32>;
    var param_18: vec2<f32>;
    var param_19: vec2<f32>;
    var param_20: vec2<f32>;

    let _e115 = (*p_1);
    i_1 = floor(_e115);
    let _e117 = (*p_1);
    f = fract(_e117);
    let _e119 = f;
    let _e120 = f;
    let _e122 = f;
    f = ((_e119 * _e120) * (vec2(3f) - (_e122 * 2f)));
    let _e127 = i_1;
    param_17 = _e127;
    let _e128 = gl_hash((&param_17));
    let _e129 = i_1;
    param_18 = (_e129 + vec2<f32>(1f, 0f));
    let _e131 = gl_hash((&param_18));
    let _e133 = f[0u];
    let _e135 = i_1;
    param_19 = (_e135 + vec2<f32>(0f, 1f));
    let _e137 = gl_hash((&param_19));
    let _e138 = i_1;
    param_20 = (_e138 + vec2(1f));
    let _e141 = gl_hash((&param_20));
    let _e143 = f[0u];
    let _e146 = f[1u];
    return mix(mix(_e128, _e131, _e133), mix(_e137, _e141, _e143), _e146);
}

fn fbm(p_2: ptr<function, vec2<f32>>) -> f32 {
    var param_21: vec2<f32>;
    var param_22: vec2<f32>;
    var param_23: vec2<f32>;

    let _e112 = (*p_2);
    param_21 = _e112;
    let _e113 = noise((&param_21));
    let _e115 = (*p_2);
    param_22 = ((_e115 * 2.1f) + vec2(3.7f));
    let _e119 = noise((&param_22));
    let _e122 = (*p_2);
    param_23 = ((_e122 * 4.3f) - vec2(1.9f));
    let _e126 = noise((&param_23));
    return (((0.5f * _e113) + (0.3f * _e119)) + (0.2f * _e126));
}

fn gl_transition(uv_3: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p_3: f32;
    var q_2: vec2<f32>;
    var n: f32;
    var param_24: vec2<f32>;
    var rr_1: f32;
    var fr: f32;
    var back: f32;
    var fog: f32;
    var m_1: f32;
    var cell_2: f32;
    var grow_1: f32;
    var water: vec4<f32>;
    var param_25: vec4<f32>;
    var param_26: vec2<f32>;
    var param_27: f32;
    var param_28: f32;
    var param_29: f32;
    var param_30: f32;
    var param_31: f32;
    var param_32: vec4<f32>;
    var param_33: vec2<f32>;
    var param_34: f32;
    var param_35: f32;
    var param_36: f32;
    var param_37: f32;
    var param_38: f32;
    var cw: f32;
    var col: f32;
    var hk: f32;
    var param_39: vec2<f32>;
    var t0_: f32;
    var param_40: vec2<f32>;
    var slide: f32;
    var y0_: f32;
    var param_41: vec2<f32>;
    var yr: f32;
    var xr: f32;
    var xh: f32;
    var rRun: f32;
    var param_42: vec2<f32>;
    var param_43: f32;
    var param_44: f32;
    var param_45: f32;
    var trail: f32;
    var param_46: vec2<f32>;
    var param_47: vec2<f32>;
    var param_48: f32;
    var param_49: f32;
    var param_50: vec4<f32>;
    var param_51: vec4<f32>;
    var dens: f32;
    var param_52: vec2<f32>;
    var param_53: vec2<f32>;
    var rad: f32;
    var c_2: vec4<f32>;
    var k_1: i32;
    var fk: f32;
    var a_2: f32;
    var param_54: vec2<f32>;
    var param_55: f32;
    var rgb: vec3<f32>;
    var local_1: vec3<f32>;
    var haze: vec3<f32>;
    var T: f32;
    var aa: f32;
    var inside: f32;
    var slope_1: vec2<f32>;
    var nrm: vec3<f32>;
    var lc: vec4<f32>;
    var param_56: vec2<f32>;
    var param_57: f32;
    var drop: vec3<f32>;
    var local_2: vec3<f32>;
    var steep: f32;
    var L: vec3<f32>;
    var spec: f32;
    var caustic: f32;
    var aOut: f32;

    let _e188 = uniforms.progress;
    p_3 = _e188;
    let _e189 = (*uv_3);
    let _e193 = uniforms.ratio;
    q_2 = ((_e189 - vec2(0.5f)) * vec2<f32>(_e193, 1f));
    let _e196 = q_2;
    param_24 = ((_e196 * 3f) + vec2(2f));
    let _e200 = fbm((&param_24));
    n = _e200;
    let _e201 = q_2;
    let _e206 = uniforms.ratio;
    let _e211 = n;
    rr_1 = ((length(((_e201 - vec2<f32>(0.06f, -0.04f)) * vec2<f32>(0.85f, 1f))) / (0.5f * length(vec2<f32>(_e206, 1f)))) + (0.35f * (_e211 - 0.5f)));
    let _e215 = front_u0028_();
    fr = _e215;
    let _e216 = p_3;
    back = (1.6f - (2.7f * clamp(((_e216 - 0.42f) / 0.58f), 0f, 1f)));
    let _e222 = fr;
    let _e223 = rr_1;
    let _e226 = back;
    let _e227 = rr_1;
    fog = (smoothstep(0f, 0.3f, (_e222 - _e223)) * smoothstep(0f, 0.3f, (_e226 - _e227)));
    let _e231 = p_3;
    m_1 = smoothstep(0.34f, 0.5f, _e231);
    let _e234 = uniforms.droplets;
    cell_2 = (1f / _e234);
    let _e236 = p_3;
    grow_1 = smoothstep(0.08f, 0.45f, _e236);
    param_25 = vec4<f32>(-1f, 0f, 0f, 0f);
    let _e238 = q_2;
    param_26 = _e238;
    let _e239 = cell_2;
    param_27 = _e239;
    param_28 = 0.6f;
    param_29 = 0.2f;
    let _e240 = grow_1;
    param_30 = _e240;
    param_31 = 0f;
    let _e241 = beads((&param_25), (&param_26), (&param_27), (&param_28), (&param_29), (&param_30), (&param_31));
    water = _e241;
    let _e242 = cell_2;
    let _e244 = water;
    param_32 = _e244;
    let _e245 = q_2;
    param_33 = _e245;
    param_34 = (_e242 * 0.4f);
    param_35 = 0.5f;
    param_36 = 0.05f;
    param_37 = 1f;
    param_38 = 71f;
    let _e246 = beads((&param_32), (&param_33), (&param_34), (&param_35), (&param_36), (&param_37), (&param_38));
    water = _e246;
    let _e247 = cell_2;
    cw = (2.3f * _e247);
    let _e250 = q_2[0u];
    let _e251 = cw;
    col = floor((_e250 / _e251));
    let _e254 = col;
    param_39 = vec2<f32>(_e254, 7f);
    let _e256 = gl_hash((&param_39));
    hk = _e256;
    let _e257 = col;
    param_40 = vec2<f32>(_e257, 13f);
    let _e259 = gl_hash((&param_40));
    t0_ = (0.24f + (0.16f * _e259));
    let _e262 = t0_;
    let _e263 = t0_;
    let _e265 = p_3;
    slide = smoothstep(_e262, (_e263 + 0.55f), _e265);
    let _e267 = col;
    param_41 = vec2<f32>(_e267, 29f);
    let _e269 = gl_hash((&param_41));
    y0_ = (0.45f - (0.6f * _e269));
    let _e272 = y0_;
    let _e273 = slide;
    yr = (_e272 - (1.4f * _e273));
    let _e276 = col;
    let _e278 = cw;
    let _e280 = cell_2;
    let _e283 = q_2[1u];
    let _e285 = hk;
    xr = (((_e276 + 0.5f) * _e278) + ((0.25f * _e280) * sin(((_e283 * 9f) + (_e285 * 6f)))));
    let _e291 = col;
    let _e293 = cw;
    let _e295 = cell_2;
    let _e297 = yr;
    let _e299 = hk;
    xh = (((_e291 + 0.5f) * _e293) + ((0.25f * _e295) * sin(((_e297 * 9f) + (_e299 * 6f)))));
    let _e305 = grow_1;
    let _e307 = xh;
    let _e308 = yr;
    param_42 = vec2<f32>(_e307, _e308);
    let _e310 = hk;
    param_43 = _e310;
    let _e311 = reach((&param_42), (&param_43));
    param_44 = _e311;
    param_45 = 0.2f;
    let _e312 = beadSize((&param_44), (&param_45));
    let _e314 = hk;
    rRun = (((0.36f * _e305) * _e312) * step(0.35f, _e314));
    let _e318 = q_2[0u];
    let _e319 = xr;
    let _e322 = cell_2;
    let _e326 = yr;
    let _e328 = q_2[1u];
    let _e331 = y0_;
    let _e333 = y0_;
    let _e336 = q_2[1u];
    let _e340 = rRun;
    trail = ((((1f - smoothstep(0.15f, 0.3f, (abs((_e318 - _e319)) / _e322))) * step(_e326, _e328)) * (1f - smoothstep((_e331 - 0.02f), (_e333 + 0.02f), _e336))) * smoothstep(0f, 0.1f, _e340));
    let _e343 = water;
    let _e344 = trail;
    let _e347 = q_2;
    let _e348 = cell_2;
    let _e351 = xh;
    let _e352 = yr;
    let _e354 = cell_2;
    param_46 = (_e347 / vec2(_e348));
    param_47 = (vec2<f32>(_e351, _e352) / vec2(_e354));
    let _e357 = rRun;
    param_48 = _e357;
    let _e358 = cell_2;
    param_49 = _e358;
    let _e359 = bead((&param_46), (&param_47), (&param_48), (&param_49));
    param_50 = mix(_e343, vec4<f32>(-1f, 0f, 0f, 0f), vec4(_e344));
    param_51 = _e359;
    let _e360 = merge((&param_50), (&param_51));
    water = _e360;
    let _e361 = fog;
    let _e362 = q_2;
    param_52 = ((_e362 * 2.2f) + vec2(9f));
    let _e366 = fbm((&param_52));
    let _e370 = q_2;
    param_53 = ((_e370 * 8f) - vec2(4f));
    let _e374 = fbm((&param_53));
    let _e378 = trail;
    dens = (((_e361 * (0.6f + (0.9f * _e366))) * (0.8f + (0.4f * _e374))) * (1f - _e378));
    let _e382 = water[0u];
    let _e386 = dens;
    dens = (_e386 * (1f - (0.5f * smoothstep(0f, 0.05f, _e382))));
    let _e388 = dens;
    dens = clamp(_e388, 0f, 1f);
    let _e390 = dens;
    rad = (0.035f * _e390);
    c_2 = vec4<f32>(0f, 0f, 0f, 0f);
    k_1 = 0i;
    loop {
        let _e392 = k_1;
        if (_e392 < 12i) {
            let _e394 = k_1;
            fk = f32(_e394);
            let _e396 = fk;
            a_2 = (_e396 * 2.39996f);
            let _e398 = (*uv_3);
            let _e399 = rad;
            let _e400 = fk;
            let _e405 = a_2;
            let _e408 = uniforms.ratio;
            let _e410 = a_2;
            param_54 = (_e398 + (vec2<f32>((cos(_e405) / _e408), sin(_e410)) * (_e399 * sqrt(((_e400 + 0.5f) / 12f)))));
            let _e415 = m_1;
            param_55 = _e415;
            let _e416 = scene((&param_54), (&param_55));
            let _e417 = c_2;
            c_2 = (_e417 + _e416);
            continue;
        } else {
            break;
        }
        continuing {
            let _e419 = k_1;
            k_1 = (_e419 + 1i);
        }
    }
    let _e421 = c_2;
    c_2 = (_e421 / vec4(12f));
    let _e425 = c_2[3u];
    if (_e425 > 0f) {
        let _e427 = c_2;
        let _e430 = c_2[3u];
        local_1 = (_e427.xyz / vec3(_e430));
    } else {
        local_1 = vec3<f32>(0f, 0f, 0f);
    }
    let _e433 = local_1;
    rgb = _e433;
    let _e434 = rgb;
    haze = (mix(vec3(dot(_e434, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3<f32>(1f, 1f, 1f), vec3(0.65f)) * vec3<f32>(0.95f, 0.97f, 1f));
    let _e440 = rgb;
    let _e441 = haze;
    let _e443 = uniforms.milk;
    let _e444 = dens;
    rgb = mix(_e440, _e441, vec3(clamp((_e443 * _e444), 0f, 1f)));
    T = 0.03f;
    let _e450 = water[3u];
    let _e452 = T;
    aa = clamp((_e450 * 0.0015f), 0.0001f, (0.4f * _e452));
    let _e455 = aa;
    let _e457 = aa;
    let _e459 = water[0u];
    let _e460 = T;
    inside = smoothstep(-(_e455), _e457, (_e459 - _e460));
    let _e463 = water;
    slope_1 = (_e463.yz * 1.3f);
    let _e466 = slope_1;
    let _e467 = -(_e466);
    nrm = normalize(vec3<f32>(_e467.x, _e467.y, 1f));
    let _e472 = (*uv_3);
    let _e473 = nrm;
    let _e476 = uniforms.ratio;
    param_56 = (_e472 - (_e473.xy * vec2<f32>((0.35f / _e476), 0.35f)));
    let _e481 = m_1;
    param_57 = _e481;
    let _e482 = scene((&param_56), (&param_57));
    lc = _e482;
    let _e484 = lc[3u];
    if (_e484 > 0f) {
        let _e486 = lc;
        let _e489 = lc[3u];
        local_2 = (_e486.xyz / vec3(_e489));
    } else {
        local_2 = vec3<f32>(0f, 0f, 0f);
    }
    let _e492 = local_2;
    drop = _e492;
    let _e494 = nrm[2u];
    steep = (1f - _e494);
    L = vec3<f32>(-0.4504281f, 0.6005708f, 0.6606279f);
    let _e496 = nrm;
    let _e497 = L;
    spec = pow(max(dot(_e496, normalize((_e497 + vec3<f32>(0f, 0f, 1f)))), 0f), 80f);
    let _e503 = steep;
    let _e505 = slope_1;
    let _e506 = L;
    let _e512 = slope_1;
    caustic = ((smoothstep(0.1f, 0.4f, _e503) * max(dot(_e505, -(_e506.xy)), 0f)) / max(length(_e512), 0.001f));
    let _e516 = drop;
    let _e517 = steep;
    let _e522 = caustic;
    let _e524 = steep;
    drop = ((_e516 * (1f - (0.8f * smoothstep(0.45f, 0.8f, _e517)))) + vec3(((0.3f * _e522) * (1f - smoothstep(0.5f, 0.75f, _e524)))));
    let _e530 = spec;
    let _e532 = steep;
    let _e536 = drop;
    drop = (_e536 + vec3(((0.9f * _e530) + (0.12f * smoothstep(0.75f, 0.9f, _e532)))));
    let _e539 = T;
    let _e541 = T;
    let _e543 = water[0u];
    let _e546 = inside;
    let _e550 = rgb;
    rgb = (_e550 * (1f - ((0.25f * smoothstep((0.5f * _e539), _e541, _e543)) * (1f - _e546))));
    let _e553 = c_2[3u];
    let _e555 = lc[3u];
    let _e556 = inside;
    aOut = mix(_e553, _e555, _e556);
    let _e558 = rgb;
    let _e559 = drop;
    let _e560 = inside;
    let _e562 = mix(_e558, _e559, vec3(_e560));
    let _e563 = aOut;
    return vec4<f32>(_e562.x, _e562.y, _e562.z, _e563);
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.droplets = params.droplets;
    uniforms.milk = params.milk;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
