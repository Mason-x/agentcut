// Adapted from gl-transitions@3.7.0 (CornerPin)
struct Params {
    start: f32,
    overshoot: f32,
    shadow: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    start: f32,
    overshoot: f32,
    shadow: f32,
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

fn cover(dist: ptr<function, f32>, x0_: ptr<function, f32>, x1_: ptr<function, f32>) -> f32 {
    let _e41 = (*dist);
    let _e42 = (*x0_);
    let _e43 = (*x1_);
    return clamp(((_e41 / ((0.002f * sqrt((1f - min(_e42, _e43)))) + 0.000001f)) + 0.5f), 0f, 1f);
}

fn cross2(a: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>) -> f32 {
    let _e41 = (*a)[0u];
    let _e43 = (*b)[1u];
    let _e46 = (*a)[1u];
    let _e48 = (*b)[0u];
    return ((_e41 * _e43) - (_e46 * _e48));
}

fn edge(p: ptr<function, vec2<f32>>, e0_: ptr<function, vec2<f32>>, e1_: ptr<function, vec2<f32>>) -> f32 {
    var param: vec2<f32>;
    var param_1: vec2<f32>;

    let _e43 = (*e1_);
    let _e44 = (*e0_);
    let _e46 = (*p);
    let _e47 = (*e0_);
    param = (_e43 - _e44);
    param_1 = (_e46 - _e47);
    let _e49 = cross2((&param), (&param_1));
    let _e50 = (*e1_);
    let _e51 = (*e0_);
    return (_e49 / max(length((_e50 - _e51)), 0.000001f));
}

fn snap(x: ptr<function, f32>) -> f32 {
    var c: f32;

    let _e40 = (*x);
    (*x) = (_e40 - 1f);
    let _e43 = uniforms.overshoot;
    c = (1.70158f * _e43);
    let _e45 = c;
    let _e47 = (*x);
    let _e49 = (*x);
    let _e51 = (*x);
    let _e54 = c;
    let _e55 = (*x);
    let _e57 = (*x);
    return ((1f + ((((_e45 + 1f) * _e47) * _e49) * _e51)) + ((_e54 * _e55) * _e57));
}

fn corner(target_: ptr<function, vec2<f32>>, x_1: ptr<function, f32>, grow: ptr<function, f32>) -> vec2<f32> {
    var param_2: f32;

    let _e42 = (*target_);
    let _e46 = uniforms.start;
    let _e48 = (*grow);
    let _e52 = (*target_);
    let _e53 = (*x_1);
    param_2 = _e53;
    let _e54 = snap((&param_2));
    return mix((vec2(0.5f) + (((_e42 - vec2(0.5f)) * _e46) * _e48)), _e52, vec2(_e54));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var t: f32;
    var asp: vec2<f32>;
    var appear: f32;
    var grow_1: f32;
    var xa: f32;
    var xb: f32;
    var xc: f32;
    var xd: f32;
    var a_1: vec2<f32>;
    var param_3: vec2<f32>;
    var param_4: f32;
    var param_5: f32;
    var b_1: vec2<f32>;
    var param_6: vec2<f32>;
    var param_7: f32;
    var param_8: f32;
    var c_1: vec2<f32>;
    var param_9: vec2<f32>;
    var param_10: f32;
    var param_11: f32;
    var d: vec2<f32>;
    var param_12: vec2<f32>;
    var param_13: f32;
    var param_14: f32;
    var p_1: vec2<f32>;
    var s: vec2<f32>;
    var e1_1: vec2<f32>;
    var e2_: vec2<f32>;
    var den: f32;
    var param_15: vec2<f32>;
    var param_16: vec2<f32>;
    var g: f32;
    var param_17: vec2<f32>;
    var param_18: vec2<f32>;
    var h: f32;
    var param_19: vec2<f32>;
    var param_20: vec2<f32>;
    var cu: vec3<f32>;
    var cv: vec3<f32>;
    var c1_: vec3<f32>;
    var hp: vec3<f32>;
    var w: f32;
    var local: f32;
    var q: vec2<f32>;
    var inside: f32;
    var param_21: vec2<f32>;
    var param_22: vec2<f32>;
    var param_23: vec2<f32>;
    var param_24: f32;
    var param_25: f32;
    var param_26: f32;
    var param_27: vec2<f32>;
    var param_28: vec2<f32>;
    var param_29: vec2<f32>;
    var param_30: f32;
    var param_31: f32;
    var param_32: f32;
    var param_33: vec2<f32>;
    var param_34: vec2<f32>;
    var param_35: vec2<f32>;
    var param_36: f32;
    var param_37: f32;
    var param_38: f32;
    var param_39: vec2<f32>;
    var param_40: vec2<f32>;
    var param_41: vec2<f32>;
    var param_42: f32;
    var param_43: f32;
    var param_44: f32;
    var lift: f32;
    var ps: vec2<f32>;
    var blur: f32;
    var sd: f32;
    var param_45: vec2<f32>;
    var param_46: vec2<f32>;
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
    var sh: f32;
    var from_: vec4<f32>;
    var param_57: vec2<f32>;
    var param_58: vec2<f32>;

    let _e129 = uniforms.progress;
    t = _e129;
    let _e131 = uniforms.ratio;
    asp = vec2<f32>(_e131, 1f);
    let _e133 = t;
    appear = smoothstep(0f, 0.12f, _e133);
    let _e135 = appear;
    grow_1 = max(_e135, 0.001f);
    let _e137 = t;
    xa = clamp(((_e137 - 0.1f) / 0.32f), 0f, 1f);
    let _e141 = t;
    xb = clamp(((_e141 - 0.28f) / 0.32f), 0f, 1f);
    let _e145 = t;
    xc = clamp(((_e145 - 0.46f) / 0.32f), 0f, 1f);
    let _e149 = t;
    xd = clamp(((_e149 - 0.64f) / 0.32f), 0f, 1f);
    param_3 = vec2<f32>(0f, 1f);
    let _e153 = xa;
    param_4 = _e153;
    let _e154 = grow_1;
    param_5 = _e154;
    let _e155 = corner((&param_3), (&param_4), (&param_5));
    let _e156 = asp;
    a_1 = (_e155 * _e156);
    param_6 = vec2<f32>(1f, 1f);
    let _e158 = xb;
    param_7 = _e158;
    let _e159 = grow_1;
    param_8 = _e159;
    let _e160 = corner((&param_6), (&param_7), (&param_8));
    let _e161 = asp;
    b_1 = (_e160 * _e161);
    param_9 = vec2<f32>(1f, 0f);
    let _e163 = xc;
    param_10 = _e163;
    let _e164 = grow_1;
    param_11 = _e164;
    let _e165 = corner((&param_9), (&param_10), (&param_11));
    let _e166 = asp;
    c_1 = (_e165 * _e166);
    param_12 = vec2<f32>(0f, 0f);
    let _e168 = xd;
    param_13 = _e168;
    let _e169 = grow_1;
    param_14 = _e169;
    let _e170 = corner((&param_12), (&param_13), (&param_14));
    let _e171 = asp;
    d = (_e170 * _e171);
    let _e173 = (*uv_2);
    let _e174 = asp;
    p_1 = (_e173 * _e174);
    let _e176 = d;
    let _e177 = c_1;
    let _e179 = b_1;
    let _e181 = a_1;
    s = (((_e176 - _e177) + _e179) - _e181);
    let _e183 = c_1;
    let _e184 = b_1;
    e1_1 = (_e183 - _e184);
    let _e186 = a_1;
    let _e187 = b_1;
    e2_ = (_e186 - _e187);
    let _e189 = e1_1;
    param_15 = _e189;
    let _e190 = e2_;
    param_16 = _e190;
    let _e191 = cross2((&param_15), (&param_16));
    den = _e191;
    let _e192 = s;
    param_17 = _e192;
    let _e193 = e2_;
    param_18 = _e193;
    let _e194 = cross2((&param_17), (&param_18));
    let _e195 = den;
    g = (_e194 / _e195);
    let _e197 = e1_1;
    param_19 = _e197;
    let _e198 = s;
    param_20 = _e198;
    let _e199 = cross2((&param_19), (&param_20));
    let _e200 = den;
    h = (_e199 / _e200);
    let _e202 = c_1;
    let _e203 = d;
    let _e205 = g;
    let _e206 = c_1;
    let _e208 = ((_e202 - _e203) + (_e206 * _e205));
    let _e209 = g;
    cu = vec3<f32>(_e208.x, _e208.y, _e209);
    let _e213 = a_1;
    let _e214 = d;
    let _e216 = h;
    let _e217 = a_1;
    let _e219 = ((_e213 - _e214) + (_e217 * _e216));
    let _e220 = h;
    cv = vec3<f32>(_e219.x, _e219.y, _e220);
    let _e224 = d;
    c1_ = vec3<f32>(_e224.x, _e224.y, 1f);
    let _e228 = p_1;
    hp = vec3<f32>(_e228.x, _e228.y, 1f);
    let _e232 = cu;
    let _e233 = cv;
    let _e235 = hp;
    w = dot(cross(_e232, _e233), _e235);
    let _e237 = w;
    if (_e237 < 0f) {
        let _e239 = w;
        local = min(_e239, -0.000001f);
    } else {
        let _e241 = w;
        local = max(_e241, 0.000001f);
    }
    let _e243 = local;
    w = _e243;
    let _e244 = cv;
    let _e245 = c1_;
    let _e247 = hp;
    let _e249 = c1_;
    let _e250 = cu;
    let _e252 = hp;
    let _e255 = w;
    q = (vec2<f32>(dot(cross(_e244, _e245), _e247), dot(cross(_e249, _e250), _e252)) / vec2(_e255));
    let _e258 = p_1;
    param_21 = _e258;
    let _e259 = d;
    param_22 = _e259;
    let _e260 = c_1;
    param_23 = _e260;
    let _e261 = edge((&param_21), (&param_22), (&param_23));
    param_24 = _e261;
    let _e262 = xd;
    param_25 = _e262;
    let _e263 = xc;
    param_26 = _e263;
    let _e264 = cover((&param_24), (&param_25), (&param_26));
    let _e265 = p_1;
    param_27 = _e265;
    let _e266 = c_1;
    param_28 = _e266;
    let _e267 = b_1;
    param_29 = _e267;
    let _e268 = edge((&param_27), (&param_28), (&param_29));
    param_30 = _e268;
    let _e269 = xc;
    param_31 = _e269;
    let _e270 = xb;
    param_32 = _e270;
    let _e271 = cover((&param_30), (&param_31), (&param_32));
    let _e273 = p_1;
    param_33 = _e273;
    let _e274 = b_1;
    param_34 = _e274;
    let _e275 = a_1;
    param_35 = _e275;
    let _e276 = edge((&param_33), (&param_34), (&param_35));
    param_36 = _e276;
    let _e277 = xb;
    param_37 = _e277;
    let _e278 = xa;
    param_38 = _e278;
    let _e279 = cover((&param_36), (&param_37), (&param_38));
    let _e280 = p_1;
    param_39 = _e280;
    let _e281 = a_1;
    param_40 = _e281;
    let _e282 = d;
    param_41 = _e282;
    let _e283 = edge((&param_39), (&param_40), (&param_41));
    param_42 = _e283;
    let _e284 = xa;
    param_43 = _e284;
    let _e285 = xd;
    param_44 = _e285;
    let _e286 = cover((&param_42), (&param_43), (&param_44));
    inside = min(min(_e264, _e271), min(_e279, _e286));
    let _e289 = t;
    let _e291 = inside;
    inside = (_e291 * smoothstep(0f, 0.02f, _e289));
    let _e293 = xd;
    lift = (1f - smoothstep(0.3f, 1f, _e293));
    let _e296 = p_1;
    let _e297 = lift;
    let _e299 = grow_1;
    ps = (_e296 - ((vec2<f32>(0.012f, -0.02f) * _e297) * _e299));
    let _e302 = grow_1;
    blur = (0.025f * _e302);
    let _e304 = ps;
    param_45 = _e304;
    let _e305 = d;
    param_46 = _e305;
    let _e306 = c_1;
    param_47 = _e306;
    let _e307 = edge((&param_45), (&param_46), (&param_47));
    let _e308 = ps;
    param_48 = _e308;
    let _e309 = c_1;
    param_49 = _e309;
    let _e310 = b_1;
    param_50 = _e310;
    let _e311 = edge((&param_48), (&param_49), (&param_50));
    let _e313 = ps;
    param_51 = _e313;
    let _e314 = b_1;
    param_52 = _e314;
    let _e315 = a_1;
    param_53 = _e315;
    let _e316 = edge((&param_51), (&param_52), (&param_53));
    let _e317 = ps;
    param_54 = _e317;
    let _e318 = a_1;
    param_55 = _e318;
    let _e319 = d;
    param_56 = _e319;
    let _e320 = edge((&param_54), (&param_55), (&param_56));
    sd = min(min(_e307, _e311), min(_e316, _e320));
    let _e324 = uniforms.shadow;
    let _e325 = lift;
    let _e327 = appear;
    let _e329 = blur;
    let _e331 = blur;
    let _e332 = sd;
    sh = (((_e324 * _e325) * _e327) * smoothstep(-(_e329), _e331, _e332));
    let _e335 = (*uv_2);
    param_57 = _e335;
    let _e336 = getFromColor((&param_57));
    from_ = _e336;
    let _e337 = sh;
    let _e339 = from_;
    let _e341 = (_e339.xyz * (1f - _e337));
    from_[0u] = _e341.x;
    from_[1u] = _e341.y;
    from_[2u] = _e341.z;
    let _e348 = from_;
    let _e349 = q;
    param_58 = clamp(_e349, vec2(0f), vec2(1f));
    let _e353 = getToColor((&param_58));
    let _e354 = inside;
    return mix(_e348, _e353, vec4(_e354));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.start = params.start;
    uniforms.overshoot = params.overshoot;
    uniforms.shadow = params.shadow;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
