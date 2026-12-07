// Adapted from gl-transitions@3.7.0 (ForceField)
struct Params {
    size: f32,
    glow: f32,
    shield_color: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    size: f32,
    glow: f32,
    shieldColor: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn toAspect(v: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e61 = (*v);
    let _e65 = uniforms.ratio;
    return ((_e61 - vec2(0.5f)) * vec2<f32>(_e65, 1f));
}

fn flare(q: ptr<function, vec2<f32>>, hit: ptr<function, vec2<f32>>, t0_: ptr<function, f32>) -> f32 {
    var dt: f32;
    var d: vec2<f32>;
    var param: vec2<f32>;

    let _e67 = uniforms.progress;
    let _e68 = (*t0_);
    dt = max((_e67 - _e68), 0f);
    let _e71 = (*q);
    let _e72 = (*hit);
    param = _e72;
    let _e73 = toAspect((&param));
    d = (_e71 - _e73);
    let _e75 = dt;
    let _e76 = dt;
    let _e79 = dt;
    let _e82 = d;
    let _e83 = d;
    return ((_e75 / (_e76 + 0.01f)) * exp(((-(_e79) / 0.07f) - (dot(_e82, _e83) / 0.006f))));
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

fn mirror(v_1: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e61 = (*v_1);
    let _e62 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e61 - (floor((_e61 / _e62)) * _e62)))));
}

fn hexDist(p: ptr<function, vec2<f32>>) -> f32 {
    let _e61 = (*p);
    (*p) = abs(_e61);
    let _e64 = (*p)[0u];
    let _e65 = (*p);
    return max(_e64, dot(_e65, vec2<f32>(0.5f, 0.8660254f)));
}

fn timing(t: ptr<function, f32>, last: ptr<function, f32>) -> f32 {
    let _e62 = (*t);
    let _e63 = (*last);
    return (0.9f * smoothstep(0f, 1f, (_e62 / _e63)));
}

fn arrival(q_1: ptr<function, vec2<f32>>, shots: ptr<function, vec4<f32>>) -> f32 {
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<f32>;

    let _e67 = (*shots)[0u];
    let _e68 = (*q_1);
    param_1 = vec2<f32>(0.3f, 0.64f);
    let _e69 = toAspect((&param_1));
    let _e74 = (*shots)[1u];
    let _e75 = (*q_1);
    param_2 = vec2<f32>(0.74f, 0.34f);
    let _e76 = toAspect((&param_2));
    let _e82 = (*shots)[2u];
    let _e83 = (*q_1);
    param_3 = vec2<f32>(0.22f, 0.22f);
    let _e84 = toAspect((&param_3));
    let _e89 = (*shots)[3u];
    let _e90 = (*q_1);
    param_4 = vec2<f32>(0.78f, 0.8f);
    let _e91 = toAspect((&param_4));
    return min(min((_e67 + length((_e68 - _e69))), (_e74 + length((_e75 - _e76)))), min((_e82 + length((_e83 - _e84))), (_e89 + length((_e90 - _e91)))));
}

fn shotTimes_u0028_() -> vec4<f32> {
    var s1_: f32;
    var param_5: vec2<f32>;
    var param_6: vec2<f32>;
    var param_7: vec4<f32>;
    var s2_: f32;
    var param_8: vec2<f32>;
    var param_9: vec2<f32>;
    var param_10: vec4<f32>;
    var s3_: f32;
    var param_11: vec2<f32>;
    var param_12: vec2<f32>;
    var param_13: vec4<f32>;

    param_5 = vec2<f32>(0.74f, 0.34f);
    let _e72 = toAspect((&param_5));
    param_6 = _e72;
    param_7 = vec4<f32>(0f, 9f, 9f, 9f);
    let _e73 = arrival((&param_6), (&param_7));
    s1_ = min(0.12f, (0.6f * _e73));
    param_8 = vec2<f32>(0.22f, 0.22f);
    let _e76 = toAspect((&param_8));
    let _e77 = s1_;
    param_9 = _e76;
    param_10 = vec4<f32>(0f, _e77, 9f, 9f);
    let _e79 = arrival((&param_9), (&param_10));
    s2_ = min(0.24f, (0.6f * _e79));
    param_11 = vec2<f32>(0.78f, 0.8f);
    let _e82 = toAspect((&param_11));
    let _e83 = s1_;
    let _e84 = s2_;
    param_12 = _e82;
    param_13 = vec4<f32>(0f, _e83, _e84, 9f);
    let _e86 = arrival((&param_12), (&param_13));
    s3_ = min(0.36f, (0.6f * _e86));
    let _e89 = s1_;
    let _e90 = s2_;
    let _e91 = s3_;
    return vec4<f32>(0f, _e89, _e90, _e91);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var ar: vec2<f32>;
    var toCells: vec2<f32>;
    var p_1: vec2<f32>;
    var a: vec2<f32>;
    var b: vec2<f32>;
    var center: vec2<f32>;
    var local: vec2<f32>;
    var q_2: vec2<f32>;
    var shots_1: vec4<f32>;
    var h: f32;
    var last_1: f32;
    var param_14: vec2<f32>;
    var param_15: vec4<f32>;
    var param_16: vec2<f32>;
    var param_17: vec4<f32>;
    var param_18: vec2<f32>;
    var param_19: vec4<f32>;
    var param_20: vec2<f32>;
    var param_21: vec4<f32>;
    var param_22: vec2<f32>;
    var param_23: vec4<f32>;
    var param_24: vec2<f32>;
    var param_25: vec4<f32>;
    var T: f32;
    var param_26: vec2<f32>;
    var param_27: vec4<f32>;
    var param_28: f32;
    var param_29: f32;
    var grow: f32;
    var hd: f32;
    var param_30: vec2<f32>;
    var r: f32;
    var s: f32;
    var env: f32;
    var front: f32;
    var ring: f32;
    var lit: f32;
    var edge: f32;
    var rim: f32;
    var bend: vec2<f32>;
    var col: vec4<f32>;
    var param_31: vec2<f32>;
    var param_32: vec2<f32>;
    var param_33: vec2<f32>;
    var param_34: vec2<f32>;
    var impact: f32;
    var param_35: vec2<f32>;
    var param_36: vec2<f32>;
    var param_37: f32;
    var param_38: f32;
    var param_39: f32;
    var param_40: vec2<f32>;
    var param_41: vec2<f32>;
    var param_42: f32;
    var param_43: f32;
    var param_44: f32;
    var param_45: vec2<f32>;
    var param_46: vec2<f32>;
    var param_47: f32;
    var param_48: f32;
    var param_49: f32;
    var param_50: vec2<f32>;
    var param_51: vec2<f32>;
    var param_52: f32;
    var g: f32;
    var light: vec3<f32>;

    let _e128 = uniforms.ratio;
    ar = vec2<f32>(_e128, 1f);
    let _e130 = ar;
    let _e132 = uniforms.size;
    let _e135 = uniforms.ratio;
    toCells = ((_e130 * _e132) / vec2(min(_e135, 1f)));
    let _e139 = (*uv_2);
    let _e142 = toCells;
    p_1 = ((_e139 - vec2(0.5f)) * _e142);
    let _e144 = p_1;
    a = ((floor((_e144 / vec2<f32>(1f, 1.7320508f))) + vec2(0.5f)) * vec2<f32>(1f, 1.7320508f));
    let _e150 = p_1;
    b = ((floor(((_e150 - vec2<f32>(0.5f, 0.8660254f)) / vec2<f32>(1f, 1.7320508f))) + vec2(1f)) * vec2<f32>(1f, 1.7320508f));
    let _e157 = p_1;
    let _e158 = a;
    let _e160 = p_1;
    let _e161 = a;
    let _e164 = p_1;
    let _e165 = b;
    let _e167 = p_1;
    let _e168 = b;
    let _e172 = a;
    let _e173 = b;
    center = select(_e173, _e172, vec2((dot((_e157 - _e158), (_e160 - _e161)) < dot((_e164 - _e165), (_e167 - _e168)))));
    let _e176 = p_1;
    let _e177 = center;
    local = (_e176 - _e177);
    let _e179 = (*uv_2);
    let _e182 = ar;
    q_2 = ((_e179 - vec2(0.5f)) * _e182);
    let _e184 = shotTimes_u0028_();
    shots_1 = _e184;
    let _e186 = uniforms.ratio;
    h = (0.5f * _e186);
    let _e188 = h;
    param_14 = vec2<f32>(-(_e188), -0.5f);
    let _e191 = shots_1;
    param_15 = _e191;
    let _e192 = arrival((&param_14), (&param_15));
    let _e193 = h;
    param_16 = vec2<f32>(_e193, -0.5f);
    let _e195 = shots_1;
    param_17 = _e195;
    let _e196 = arrival((&param_16), (&param_17));
    let _e198 = h;
    param_18 = vec2<f32>(-(_e198), 0.5f);
    let _e201 = shots_1;
    param_19 = _e201;
    let _e202 = arrival((&param_18), (&param_19));
    let _e203 = h;
    param_20 = vec2<f32>(_e203, 0.5f);
    let _e205 = shots_1;
    param_21 = _e205;
    let _e206 = arrival((&param_20), (&param_21));
    param_22 = vec2<f32>(0f, -0.5f);
    let _e209 = shots_1;
    param_23 = _e209;
    let _e210 = arrival((&param_22), (&param_23));
    param_24 = vec2<f32>(0f, 0.5f);
    let _e211 = shots_1;
    param_25 = _e211;
    let _e212 = arrival((&param_24), (&param_25));
    last_1 = max(max(max(_e192, _e196), max(_e202, _e206)), max(_e210, _e212));
    let _e215 = center;
    let _e216 = toCells;
    let _e218 = ar;
    param_26 = ((_e215 / _e216) * _e218);
    let _e220 = shots_1;
    param_27 = _e220;
    let _e221 = arrival((&param_26), (&param_27));
    param_28 = _e221;
    let _e222 = last_1;
    param_29 = _e222;
    let _e223 = timing((&param_28), (&param_29));
    T = _e223;
    let _e224 = T;
    let _e225 = T;
    let _e228 = uniforms.progress;
    grow = smoothstep(_e224, (_e225 + 0.1f), _e228);
    let _e230 = local;
    param_30 = _e230;
    let _e231 = hexDist((&param_30));
    hd = _e231;
    let _e232 = grow;
    r = (0.64f * _e232);
    let _e234 = r;
    let _e236 = r;
    let _e237 = hd;
    s = (1f - smoothstep((_e234 - 0.05f), _e236, _e237));
    let _e241 = uniforms.progress;
    let _e244 = uniforms.progress;
    env = min(1f, ((8f * _e241) * (1f - _e244)));
    let _e249 = uniforms.progress;
    let _e250 = T;
    front = ((_e249 - _e250) / 0.06f);
    let _e253 = env;
    let _e254 = front;
    let _e256 = front;
    ring = (_e253 * exp((-(_e254) * _e256)));
    let _e260 = grow;
    let _e262 = grow;
    let _e265 = grow;
    lit = (((6.75f * _e260) * (1f - _e262)) * (1f - _e265));
    let _e268 = hd;
    edge = smoothstep(0.25f, 0.5f, _e268);
    let _e270 = r;
    let _e272 = r;
    let _e273 = hd;
    let _e275 = r;
    let _e276 = r;
    let _e278 = hd;
    let _e282 = lit;
    rim = ((smoothstep((_e270 - 0.14f), _e272, _e273) * (1f - smoothstep(_e275, (_e276 + 0.02f), _e278))) * _e282);
    let _e284 = local;
    let _e285 = toCells;
    let _e288 = ring;
    let _e289 = lit;
    bend = (((_e284 / _e285) * 0.06f) * (_e288 + (0.5f * _e289)));
    let _e293 = (*uv_2);
    let _e294 = bend;
    param_31 = (_e293 - _e294);
    let _e296 = mirror((&param_31));
    param_32 = _e296;
    let _e297 = getFromColor((&param_32));
    let _e298 = (*uv_2);
    let _e299 = bend;
    param_33 = (_e298 - _e299);
    let _e301 = mirror((&param_33));
    param_34 = _e301;
    let _e302 = getToColor((&param_34));
    let _e303 = s;
    col = mix(_e297, _e302, vec4(_e303));
    let _e306 = q_2;
    param_35 = _e306;
    param_36 = vec2<f32>(0.3f, 0.64f);
    param_37 = 0f;
    let _e307 = flare((&param_35), (&param_36), (&param_37));
    let _e309 = shots_1[1u];
    param_38 = _e309;
    let _e310 = last_1;
    param_39 = _e310;
    let _e311 = timing((&param_38), (&param_39));
    let _e312 = q_2;
    param_40 = _e312;
    param_41 = vec2<f32>(0.74f, 0.34f);
    param_42 = _e311;
    let _e313 = flare((&param_40), (&param_41), (&param_42));
    let _e316 = shots_1[2u];
    param_43 = _e316;
    let _e317 = last_1;
    param_44 = _e317;
    let _e318 = timing((&param_43), (&param_44));
    let _e319 = q_2;
    param_45 = _e319;
    param_46 = vec2<f32>(0.22f, 0.22f);
    param_47 = _e318;
    let _e320 = flare((&param_45), (&param_46), (&param_47));
    let _e323 = shots_1[3u];
    param_48 = _e323;
    let _e324 = last_1;
    param_49 = _e324;
    let _e325 = timing((&param_48), (&param_49));
    let _e326 = q_2;
    param_50 = _e326;
    param_51 = vec2<f32>(0.78f, 0.8f);
    param_52 = _e325;
    let _e327 = flare((&param_50), (&param_51), (&param_52));
    impact = (((_e307 + _e313) + _e320) + _e327);
    let _e330 = uniforms.glow;
    let _e333 = uniforms.shieldColor[3u];
    let _e335 = ring;
    let _e336 = edge;
    let _e340 = lit;
    let _e342 = edge;
    let _e345 = rim;
    let _e348 = env;
    let _e349 = impact;
    g = ((_e330 * _e333) * ((((_e335 * (0.25f + (0.75f * _e336))) + ((0.3f * _e340) * _e342)) + (0.7f * _e345)) + (_e348 * _e349)));
    let _e354 = uniforms.shieldColor;
    let _e356 = g;
    light = (_e354.xyz * _e356);
    let _e358 = col;
    let _e360 = light;
    let _e366 = col[3u];
    let _e367 = light;
    let _e369 = light;
    let _e374 = ((_e358.xyz * (vec3(1f) + (_e360 * 1.4f))) + ((_e367 * _e366) * (vec3(0.08f) + (_e369 * 0.12f))));
    col[0u] = _e374.x;
    col[1u] = _e374.y;
    col[2u] = _e374.z;
    let _e381 = col;
    let _e384 = col[3u];
    let _e386 = min(_e381.xyz, vec3(_e384));
    let _e388 = col[3u];
    return vec4<f32>(_e386.x, _e386.y, _e386.z, _e388);
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.size = params.size;
    uniforms.glow = params.glow;
    uniforms.shieldColor = params.shield_color;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
