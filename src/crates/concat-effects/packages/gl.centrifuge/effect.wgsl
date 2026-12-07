// Adapted from gl-transitions@3.7.0 (Centrifuge)
struct Params {
    separation: f32,
    spin: f32,
    twist: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    separation: f32,
    spin: f32,
    twist: f32,
}

var<private> uniforms: GlUniforms;


fn getToColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn flight(t: ptr<function, f32>, rmax: ptr<function, f32>, p: ptr<function, f32>) -> f32 {
    var s: f32;

    let _e53 = (*p);
    let _e54 = (*t);
    s = max((_e53 - _e54), 0f);
    let _e57 = (*rmax);
    let _e59 = s;
    let _e61 = s;
    return (((24f * _e57) * _e59) * _e61);
}

fn letGo(l: ptr<function, f32>, range: ptr<function, vec2<f32>>, r0_: ptr<function, f32>, rmax_1: ptr<function, f32>) -> f32 {
    var tone: f32;
    var o: f32;

    let _e55 = (*l);
    let _e57 = (*range)[0u];
    let _e60 = (*range)[1u];
    let _e62 = (*range)[0u];
    tone = clamp(((_e55 - _e57) / max((_e60 - _e62), 0.05f)), 0f, 1f);
    let _e67 = tone;
    let _e69 = uniforms.separation;
    let _e72 = (*r0_);
    let _e73 = (*rmax_1);
    o = ((mix(0.5f, _e67, _e69) * 0.8f) + (0.2f * (1f - min((_e72 / _e73), 1f))));
    let _e79 = o;
    return (0.1f + (0.84f * _e79));
}

fn mirror(v: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e50 = (*v);
    let _e51 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e50 - (floor((_e50 / _e51)) * _e51)))));
}

fn toUv(r: ptr<function, f32>, a: ptr<function, f32>) -> vec2<f32> {
    var param: vec2<f32>;

    let _e52 = (*a);
    let _e54 = (*a);
    let _e57 = (*r);
    let _e60 = uniforms.ratio;
    param = (((vec2<f32>(cos(_e52), sin(_e54)) * _e57) / vec2<f32>(_e60, 1f)) + vec2(0.5f));
    let _e65 = mirror((&param));
    return _e65;
}

fn gl_luma(c: ptr<function, vec3<f32>>) -> f32 {
    let _e50 = (*c);
    return dot(_e50, vec3<f32>(0.299f, 0.587f, 0.114f));
}

fn getFromColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p_1: f32;
    var q: vec2<f32>;
    var r_1: f32;
    var a_1: f32;
    var rmax_2: f32;
    var s0_: f32;
    var param_1: vec2<f32>;
    var param_2: vec3<f32>;
    var s1_: f32;
    var param_3: vec2<f32>;
    var param_4: vec3<f32>;
    var s2_: f32;
    var param_5: vec2<f32>;
    var param_6: vec3<f32>;
    var s3_: f32;
    var param_7: vec2<f32>;
    var param_8: vec3<f32>;
    var s4_: f32;
    var param_9: vec2<f32>;
    var param_10: vec3<f32>;
    var range_1: vec2<f32>;
    var at: vec2<f32>;
    var param_11: f32;
    var param_12: f32;
    var smear: f32;
    var here: vec4<f32>;
    var k: i32;
    var param_13: f32;
    var param_14: f32;
    var param_15: vec2<f32>;
    var o_1: vec2<f32>;
    var l_1: f32;
    var param_16: vec3<f32>;
    var param_17: vec2<f32>;
    var param_18: vec2<f32>;
    var param_19: vec2<f32>;
    var param_20: vec2<f32>;
    var param_21: vec2<f32>;
    var param_22: vec2<f32>;
    var param_23: vec2<f32>;
    var param_24: vec2<f32>;
    var param_25: vec3<f32>;
    var t_1: f32;
    var param_26: f32;
    var param_27: vec2<f32>;
    var param_28: f32;
    var param_29: f32;
    var stay: f32;
    var reach: f32;
    var param_30: f32;
    var param_31: f32;
    var param_32: f32;
    var streak: vec4<f32>;
    var wsum: f32;
    var gap: f32;
    var i: i32;
    var d: f32;
    var r0_1: f32;
    var c_1: vec4<f32>;
    var param_33: f32;
    var param_34: f32;
    var param_35: vec2<f32>;
    var f: f32;
    var param_36: vec3<f32>;
    var param_37: f32;
    var param_38: vec2<f32>;
    var param_39: f32;
    var param_40: f32;
    var param_41: f32;
    var param_42: f32;
    var param_43: f32;
    var tail: f32;
    var w: f32;
    var flung: vec4<f32>;
    var local: vec4<f32>;
    var under: vec4<f32>;
    var param_44: vec2<f32>;

    let _e128 = uniforms.progress;
    p_1 = _e128;
    let _e129 = (*uv_2);
    let _e133 = uniforms.ratio;
    q = ((_e129 - vec2(0.5f)) * vec2<f32>(_e133, 1f));
    let _e136 = q;
    r_1 = length(_e136);
    let _e139 = q[1u];
    let _e141 = q[0u];
    let _e144 = uniforms.spin;
    let _e146 = p_1;
    let _e148 = p_1;
    a_1 = (atan2(_e139, _e141) - (((6.2831855f * _e144) * _e146) * _e148));
    let _e152 = uniforms.ratio;
    rmax_2 = (0.5f * length(vec2<f32>(_e152, 1f)));
    param_1 = vec2<f32>(0.5f, 0.5f);
    let _e156 = getFromColor((&param_1));
    param_2 = _e156.xyz;
    let _e158 = gl_luma((&param_2));
    s0_ = _e158;
    param_3 = vec2<f32>(0.25f, 0.25f);
    let _e159 = getFromColor((&param_3));
    param_4 = _e159.xyz;
    let _e161 = gl_luma((&param_4));
    s1_ = _e161;
    param_5 = vec2<f32>(0.75f, 0.25f);
    let _e162 = getFromColor((&param_5));
    param_6 = _e162.xyz;
    let _e164 = gl_luma((&param_6));
    s2_ = _e164;
    param_7 = vec2<f32>(0.25f, 0.75f);
    let _e165 = getFromColor((&param_7));
    param_8 = _e165.xyz;
    let _e167 = gl_luma((&param_8));
    s3_ = _e167;
    param_9 = vec2<f32>(0.75f, 0.75f);
    let _e168 = getFromColor((&param_9));
    param_10 = _e168.xyz;
    let _e170 = gl_luma((&param_10));
    s4_ = _e170;
    let _e171 = s0_;
    let _e172 = s1_;
    let _e174 = s2_;
    let _e175 = s3_;
    let _e178 = s4_;
    let _e180 = s0_;
    let _e181 = s1_;
    let _e183 = s2_;
    let _e184 = s3_;
    let _e187 = s4_;
    range_1 = vec2<f32>(min(min(min(_e171, _e172), min(_e174, _e175)), _e178), max(max(max(_e180, _e181), max(_e183, _e184)), _e187));
    let _e190 = r_1;
    param_11 = _e190;
    let _e191 = a_1;
    param_12 = _e191;
    let _e192 = toUv((&param_11), (&param_12));
    at = _e192;
    let _e194 = uniforms.spin;
    let _e196 = p_1;
    smear = ((0.50265485f * _e194) * _e196);
    here = vec4<f32>(0f, 0f, 0f, 0f);
    k = 0i;
    loop {
        let _e198 = k;
        if (_e198 < 6i) {
            let _e200 = a_1;
            let _e201 = k;
            let _e205 = smear;
            let _e208 = r_1;
            param_13 = _e208;
            param_14 = (_e200 + (((f32(_e201) / 5f) - 0.5f) * _e205));
            let _e209 = toUv((&param_13), (&param_14));
            param_15 = _e209;
            let _e210 = getFromColor((&param_15));
            let _e211 = here;
            here = (_e211 + _e210);
            continue;
        } else {
            break;
        }
        continuing {
            let _e213 = k;
            k = (_e213 + 1i);
        }
    }
    let _e215 = here;
    here = (_e215 / vec4(6f));
    let _e219 = uniforms.ratio;
    o_1 = (vec2<f32>(0.05f, 0.05f) / vec2<f32>(_e219, 1f));
    let _e222 = here;
    param_16 = _e222.xyz;
    let _e224 = gl_luma((&param_16));
    let _e226 = at;
    let _e227 = o_1;
    param_17 = (_e226 + _e227);
    let _e229 = mirror((&param_17));
    param_18 = _e229;
    let _e230 = getFromColor((&param_18));
    let _e232 = at;
    let _e233 = o_1;
    param_19 = (_e232 - _e233);
    let _e235 = mirror((&param_19));
    param_20 = _e235;
    let _e236 = getFromColor((&param_20));
    let _e239 = at;
    let _e241 = o_1[0u];
    let _e243 = o_1[1u];
    param_21 = (_e239 + vec2<f32>(_e241, -(_e243)));
    let _e247 = mirror((&param_21));
    param_22 = _e247;
    let _e248 = getFromColor((&param_22));
    let _e251 = at;
    let _e253 = o_1[0u];
    let _e255 = o_1[1u];
    param_23 = (_e251 - vec2<f32>(_e253, -(_e255)));
    let _e259 = mirror((&param_23));
    param_24 = _e259;
    let _e260 = getFromColor((&param_24));
    param_25 = (((_e230.xyz + _e236.xyz) + _e248.xyz) + _e260.xyz);
    let _e263 = gl_luma((&param_25));
    l_1 = ((0.2f * _e224) + (0.2f * _e263));
    let _e266 = l_1;
    param_26 = _e266;
    let _e267 = range_1;
    param_27 = _e267;
    let _e268 = r_1;
    param_28 = _e268;
    let _e269 = rmax_2;
    param_29 = _e269;
    let _e270 = letGo((&param_26), (&param_27), (&param_28), (&param_29));
    t_1 = _e270;
    let _e271 = t_1;
    let _e273 = t_1;
    let _e275 = p_1;
    stay = (1f - smoothstep((_e271 - 0.1f), (_e273 + 0.1f), _e275));
    param_30 = 0f;
    let _e278 = rmax_2;
    param_31 = _e278;
    let _e279 = p_1;
    param_32 = _e279;
    let _e280 = flight((&param_30), (&param_31), (&param_32));
    let _e281 = rmax_2;
    reach = min(_e280, (0.32f * _e281));
    streak = vec4<f32>(0f, 0f, 0f, 0f);
    wsum = 0f;
    let _e284 = reach;
    gap = max((_e284 / 16f), 0.001f);
    i = 0i;
    loop {
        let _e287 = i;
        if (_e287 < 16i) {
            let _e289 = i;
            let _e293 = reach;
            d = (((f32(_e289) + 1f) / 16f) * _e293);
            let _e295 = r_1;
            let _e296 = d;
            r0_1 = (_e295 - _e296);
            let _e298 = r0_1;
            if (_e298 < 0f) {
                break;
            }
            let _e300 = a_1;
            let _e302 = uniforms.twist;
            let _e303 = d;
            let _e305 = r0_1;
            let _e309 = i;
            let _e310 = f32(_e309);
            let _e316 = smear;
            let _e319 = r0_1;
            param_33 = _e319;
            param_34 = ((_e300 + ((_e302 * _e303) / (_e305 + 0.3f))) + (((_e310 - (floor((_e310 / 2f)) * 2f)) - 0.5f) * _e316));
            let _e320 = toUv((&param_33), (&param_34));
            param_35 = _e320;
            let _e321 = getFromColor((&param_35));
            c_1 = _e321;
            let _e322 = c_1;
            param_36 = _e322.xyz;
            let _e324 = gl_luma((&param_36));
            param_37 = _e324;
            let _e325 = range_1;
            param_38 = _e325;
            let _e326 = r0_1;
            param_39 = _e326;
            let _e327 = rmax_2;
            param_40 = _e327;
            let _e328 = letGo((&param_37), (&param_38), (&param_39), (&param_40));
            param_41 = (_e328 - 0.1f);
            let _e330 = rmax_2;
            param_42 = _e330;
            let _e331 = p_1;
            param_43 = _e331;
            let _e332 = flight((&param_41), (&param_42), (&param_43));
            f = _e332;
            let _e333 = f;
            let _e335 = gap;
            tail = ((0.7f * _e333) + (2f * _e335));
            let _e338 = f;
            let _e339 = tail;
            let _e341 = f;
            let _e342 = tail;
            let _e345 = d;
            let _e347 = f;
            let _e348 = gap;
            let _e350 = f;
            let _e351 = gap;
            let _e353 = d;
            w = (smoothstep((_e338 - _e339), (_e341 - (0.4f * _e342)), _e345) * (1f - smoothstep((_e347 - _e348), (_e350 + _e351), _e353)));
            let _e357 = gap;
            let _e358 = f;
            let _e360 = gap;
            let _e362 = r0_1;
            let _e365 = rmax_2;
            let _e367 = rmax_2;
            let _e369 = f;
            let _e373 = w;
            w = (_e373 * ((smoothstep(0f, _e357, _e358) * smoothstep(0f, (2f * _e360), _e362)) * (1f - smoothstep((0.03f * _e365), (0.3f * _e367), _e369))));
            let _e375 = c_1;
            let _e376 = w;
            let _e378 = streak;
            streak = (_e378 + (_e375 * _e376));
            let _e380 = w;
            let _e381 = wsum;
            wsum = (_e381 + _e380);
            continue;
        } else {
            break;
        }
        continuing {
            let _e383 = i;
            i = (_e383 + 1i);
        }
    }
    let _e385 = wsum;
    if (_e385 > 0f) {
        let _e387 = streak;
        let _e388 = wsum;
        local = (_e387 / vec4(_e388));
    } else {
        local = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e391 = local;
    flung = _e391;
    let _e392 = (*uv_2);
    param_44 = _e392;
    let _e393 = getToColor((&param_44));
    let _e394 = flung;
    let _e395 = wsum;
    under = mix(_e393, _e394, vec4(min(_e395, 1f)));
    let _e399 = under;
    let _e400 = here;
    let _e401 = stay;
    return mix(_e399, _e400, vec4(_e401));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.separation = params.separation;
    uniforms.spin = params.spin;
    uniforms.twist = params.twist;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
