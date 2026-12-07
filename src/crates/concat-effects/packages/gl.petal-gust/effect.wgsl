// Adapted from gl-transitions@3.7.0 (PetalGust)
struct Params {
    density: f32,
    flutter: f32,
    petal_color: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    density: f32,
    flutter: f32,
    petalColor: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn pgTint(shade: ptr<function, f32>) -> vec3<f32> {
    var pc: vec3<f32>;

    let _e85 = uniforms.petalColor;
    pc = _e85.xyz;
    let _e87 = pc;
    let _e88 = (*shade);
    let _e90 = pc;
    let _e91 = (*shade);
    return clamp(((_e87 * _e88) * mix(vec3<f32>(1f, 1f, 1f), _e90, vec3(clamp((2f * (1f - _e91)), 0f, 1f)))), vec3(0f), vec3(1f));
}

fn pgFront(t: ptr<function, f32>) -> f32 {
    let _e83 = (*t);
    let _e84 = (*t);
    let _e85 = (*t);
    let _e87 = (*t);
    return (-0.42f + (1.74f * mix(_e83, ((_e84 * _e85) * (3f - (2f * _e87))), 0.25f)));
}

fn pgGust(x: ptr<function, f32>, y: ptr<function, f32>, t_1: ptr<function, f32>) -> f32 {
    var d: f32;
    var param: f32;
    var env: f32;

    let _e88 = (*x);
    let _e89 = (*t_1);
    param = _e89;
    let _e90 = pgFront((&param));
    let _e93 = (*y);
    let _e95 = (*t_1);
    d = (((_e88 - _e90) - 0.04f) - (0.06f * sin(((_e93 * 4f) + (_e95 * 5f)))));
    let _e101 = (*t_1);
    let _e103 = (*t_1);
    env = (smoothstep(0f, 0.1f, _e101) * (1f - smoothstep(0.9f, 1f, _e103)));
    let _e107 = env;
    let _e108 = d;
    let _e111 = d;
    return (_e107 * (1f - smoothstep(0.1f, mix(0.28f, 0.4f, step(0f, _e108)), abs(_e111))));
}

fn pgPetal(d_1: ptr<function, vec2<f32>>, flip: ptr<function, f32>, soft: ptr<function, f32>) -> f32 {
    var e: f32;
    var notch: f32;

    let _e87 = (*flip);
    let _e91 = (*d_1)[1u];
    (*d_1)[1u] = (_e91 / max(abs(_e87), 0.3f));
    let _e94 = (*d_1);
    e = (length((_e94 * vec2<f32>(1f, 1.75f))) - 1f);
    let _e98 = (*d_1);
    notch = (length((_e98 - vec2<f32>(1.12f, 0f))) - 0.3f);
    let _e102 = (*soft);
    let _e104 = (*soft);
    let _e105 = e;
    let _e106 = notch;
    return (1f - smoothstep(-(_e102), _e104, max(_e105, -(_e106))));
}

fn pgHash(p: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e84 = (*p);
    p3_ = fract((_e84.xyx * 0.1031f));
    let _e88 = p3_;
    let _e89 = p3_;
    let _e94 = p3_;
    p3_ = (_e94 + vec3(dot(_e88, (_e89.yzx + vec3(33.33f)))));
    let _e98 = p3_[0u];
    let _e100 = p3_[1u];
    let _e103 = p3_[2u];
    return fract(((_e98 + _e100) * _e103));
}

fn pgLayer(q: ptr<function, vec2<f32>>, t_2: ptr<function, f32>, cell: ptr<function, f32>, speed: ptr<function, f32>, soft_1: ptr<function, f32>, tilt: ptr<function, f32>, seed: ptr<function, f32>) -> vec3<f32> {
    var drift: vec2<f32>;
    var lat: mat2x2<f32>;
    var inv: mat2x2<f32>;
    var g: vec2<f32>;
    var id0_: vec2<f32>;
    var best: vec3<f32>;
    var j: i32;
    var i: i32;
    var id: vec2<f32>;
    var hid: vec2<f32>;
    var h: f32;
    var param_1: vec2<f32>;
    var h2_: f32;
    var param_2: vec2<f32>;
    var h3_: f32;
    var param_3: vec2<f32>;
    var k: vec2<f32>;
    var cp: vec2<f32>;
    var s: f32;
    var param_4: f32;
    var param_5: f32;
    var param_6: f32;
    var ph: f32;
    var c: vec2<f32>;
    var a: f32;
    var rot: mat2x2<f32>;
    var flip_1: f32;
    var r: f32;
    var l: vec2<f32>;
    var dk: vec2<f32>;
    var win: f32;
    var cov: f32;
    var param_7: vec2<f32>;
    var param_8: f32;
    var param_9: f32;
    var sh: f32;
    var param_10: vec2<f32>;
    var param_11: f32;
    var param_12: f32;
    var shade_1: f32;

    let _e129 = (*t_2);
    let _e130 = (*speed);
    let _e133 = uniforms.ratio;
    let _e135 = (*t_2);
    let _e137 = (*speed);
    drift = vec2<f32>(((_e129 * _e130) * _e133), ((-0.1f * _e135) * _e137));
    let _e140 = (*tilt);
    let _e142 = (*tilt);
    let _e144 = (*tilt);
    let _e147 = (*tilt);
    lat = mat2x2<f32>(vec2<f32>(cos(_e140), sin(_e142)), vec2<f32>(-(sin(_e144)), cos(_e147)));
    let _e152 = (*tilt);
    let _e154 = (*tilt);
    let _e157 = (*tilt);
    let _e159 = (*tilt);
    inv = mat2x2<f32>(vec2<f32>(cos(_e152), -(sin(_e154))), vec2<f32>(sin(_e157), cos(_e159)));
    let _e164 = lat;
    let _e165 = (*q);
    let _e166 = drift;
    let _e169 = (*cell);
    g = ((_e164 * (_e165 - _e166)) / vec2(_e169));
    let _e173 = g[0u];
    let _e175 = (*t_2);
    let _e178 = (*seed);
    let _e183 = g[1u];
    g[1u] = (_e183 + (0.35f * sin((((_e173 * 0.3f) + (_e175 * 6f)) + _e178))));
    let _e186 = g;
    id0_ = floor((_e186 - vec2(0.5f)));
    best = vec3<f32>(0f, 0f, 0f);
    j = 0i;
    loop {
        let _e190 = j;
        if (_e190 <= 1i) {
            i = 0i;
            loop {
                let _e192 = i;
                if (_e192 <= 1i) {
                    let _e194 = id0_;
                    let _e195 = i;
                    let _e197 = j;
                    id = (_e194 + vec2<f32>(f32(_e195), f32(_e197)));
                    let _e201 = id;
                    let _e202 = vec2(289f);
                    let _e207 = (*seed);
                    hid = ((_e201 - (floor((_e201 / _e202)) * _e202)) + vec2(_e207));
                    let _e210 = hid;
                    param_1 = _e210;
                    let _e211 = pgHash((&param_1));
                    h = _e211;
                    let _e212 = hid;
                    param_2 = (_e212 + vec2(4.7f));
                    let _e215 = pgHash((&param_2));
                    h2_ = _e215;
                    let _e216 = hid;
                    param_3 = (_e216 + vec2(9.1f));
                    let _e219 = pgHash((&param_3));
                    h3_ = _e219;
                    let _e220 = id;
                    k = (_e220 + vec2(0.5f));
                    let _e223 = inv;
                    let _e225 = k[0u];
                    let _e227 = k[1u];
                    let _e229 = k[0u];
                    let _e231 = (*t_2);
                    let _e234 = (*seed);
                    let _e241 = (*cell);
                    let _e243 = drift;
                    cp = (((_e223 * vec2<f32>(_e225, (_e227 - (0.35f * sin((((_e229 * 0.3f) + (_e231 * 6f)) + _e234)))))) * _e241) + _e243);
                    let _e245 = h3_;
                    let _e247 = h3_;
                    let _e251 = uniforms.density;
                    let _e254 = cp[0u];
                    let _e256 = uniforms.ratio;
                    param_4 = (_e254 / _e256);
                    let _e259 = cp[1u];
                    param_5 = _e259;
                    let _e260 = (*t_2);
                    param_6 = _e260;
                    let _e261 = pgGust((&param_4), (&param_5), (&param_6));
                    s = smoothstep((0.8f * _e245), ((0.8f * _e247) + 0.25f), ((_e251 * 1.25f) * _e261));
                    let _e264 = s;
                    if (_e264 <= 0f) {
                        continue;
                    }
                    let _e266 = h;
                    let _e268 = (*t_2);
                    let _e269 = h2_;
                    let _e274 = uniforms.flutter;
                    ph = ((_e266 * 6.283f) + ((_e268 * (10f + (14f * _e269))) * (0.4f + _e274)));
                    let _e278 = k;
                    let _e279 = h2_;
                    let _e281 = h;
                    let _e287 = uniforms.flutter;
                    let _e288 = ph;
                    let _e292 = ph;
                    c = ((_e278 + (vec2<f32>((_e279 - 0.5f), (_e281 - 0.5f)) * 0.14f)) + (vec2<f32>((0.03f * sin((_e288 * 0.7f))), (0.05f * sin(_e292))) * _e287));
                    let _e298 = h2_;
                    let _e300 = ph;
                    let _e303 = uniforms.flutter;
                    a = ((_e298 * 6.283f) + ((_e300 * 0.5f) * _e303));
                    let _e306 = a;
                    let _e308 = a;
                    let _e310 = a;
                    let _e313 = a;
                    rot = mat2x2<f32>(vec2<f32>(cos(_e306), sin(_e308)), vec2<f32>(-(sin(_e310)), cos(_e313)));
                    let _e318 = ph;
                    let _e320 = h;
                    let _e325 = uniforms.flutter;
                    flip_1 = mix(1f, cos(((_e318 * 0.8f) + (_e320 * 3f))), _e325);
                    let _e327 = s;
                    r = (0.4f * _e327);
                    let _e329 = rot;
                    let _e330 = g;
                    let _e331 = c;
                    let _e334 = r;
                    l = ((_e329 * (_e330 - _e331)) / vec2(_e334));
                    let _e337 = g;
                    let _e338 = k;
                    dk = abs((_e337 - _e338));
                    let _e342 = dk[0u];
                    let _e344 = dk[1u];
                    win = (1f - smoothstep(0.4f, 0.5f, max(_e342, _e344)));
                    let _e348 = win;
                    let _e349 = l;
                    param_7 = _e349;
                    let _e350 = flip_1;
                    param_8 = _e350;
                    let _e351 = (*soft_1);
                    param_9 = _e351;
                    let _e352 = pgPetal((&param_7), (&param_8), (&param_9));
                    cov = (_e348 * _e352);
                    let _e354 = win;
                    let _e355 = rot;
                    let _e356 = g;
                    let _e357 = c;
                    let _e361 = r;
                    param_10 = ((_e355 * ((_e356 - _e357) - vec2<f32>(0.1f, -0.15f))) / vec2(_e361));
                    let _e364 = flip_1;
                    param_11 = _e364;
                    param_12 = 0.5f;
                    let _e365 = pgPetal((&param_10), (&param_11), (&param_12));
                    sh = (_e354 * _e365);
                    let _e367 = h3_;
                    let _e371 = flip_1;
                    let _e375 = l[0u];
                    let _e382 = l[0u];
                    shade_1 = ((((0.9f + (0.1f * (_e367 - 0.5f))) + (0.08f * _e371)) - (0.2f * clamp((-(_e375) - 0.1f), 0f, 1f))) + (0.06f * clamp(_e382, 0f, 1f)));
                    let _e386 = cov;
                    let _e388 = best[0u];
                    if (_e386 > _e388) {
                        let _e390 = cov;
                        let _e391 = shade_1;
                        let _e392 = vec2<f32>(_e390, _e391);
                        best[0u] = _e392.x;
                        best[1u] = _e392.y;
                    }
                    let _e398 = best[2u];
                    let _e399 = sh;
                    best[2u] = max(_e398, _e399);
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e402 = i;
                    i = (_e402 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e404 = j;
            j = (_e404 + 1i);
        }
    }
    let _e406 = best;
    return _e406;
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

fn pgNoise(p_1: ptr<function, vec2<f32>>) -> f32 {
    var i_1: vec2<f32>;
    var f: vec2<f32>;
    var param_13: vec2<f32>;
    var param_14: vec2<f32>;
    var param_15: vec2<f32>;
    var param_16: vec2<f32>;

    let _e89 = (*p_1);
    i_1 = floor(_e89);
    let _e91 = (*p_1);
    let _e92 = i_1;
    f = (_e91 - _e92);
    let _e94 = f;
    let _e95 = f;
    let _e97 = f;
    f = ((_e94 * _e95) * (vec2(3f) - (_e97 * 2f)));
    let _e102 = i_1;
    param_13 = _e102;
    let _e103 = pgHash((&param_13));
    let _e104 = i_1;
    param_14 = (_e104 + vec2<f32>(1f, 0f));
    let _e106 = pgHash((&param_14));
    let _e108 = f[0u];
    let _e110 = i_1;
    param_15 = (_e110 + vec2<f32>(0f, 1f));
    let _e112 = pgHash((&param_15));
    let _e113 = i_1;
    param_16 = (_e113 + vec2<f32>(1f, 1f));
    let _e115 = pgHash((&param_16));
    let _e117 = f[0u];
    let _e120 = f[1u];
    return mix(mix(_e103, _e106, _e108), mix(_e112, _e115, _e117), _e120);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var q_1: vec2<f32>;
    var t_3: f32;
    var sc: f32;
    var edge: f32;
    var param_17: vec2<f32>;
    var param_18: vec2<f32>;
    var m: f32;
    var param_19: f32;
    var base: vec4<f32>;
    var param_20: vec2<f32>;
    var param_21: vec2<f32>;
    var far: vec3<f32>;
    var param_22: vec2<f32>;
    var param_23: f32;
    var param_24: f32;
    var param_25: f32;
    var param_26: f32;
    var param_27: f32;
    var param_28: f32;
    var mid: vec3<f32>;
    var param_29: vec2<f32>;
    var param_30: f32;
    var param_31: f32;
    var param_32: f32;
    var param_33: f32;
    var param_34: f32;
    var param_35: f32;
    var near: vec3<f32>;
    var param_36: vec2<f32>;
    var param_37: f32;
    var param_38: f32;
    var param_39: f32;
    var param_40: f32;
    var param_41: f32;
    var param_42: f32;
    var param_43: f32;
    var param_44: f32;
    var param_45: f32;
    var pm: vec3<f32>;
    var a_1: f32;
    var fa: f32;
    var param_46: f32;
    var ma: f32;
    var param_47: f32;
    var na: f32;
    var param_48: f32;

    let _e130 = (*uv_2)[0u];
    let _e132 = uniforms.ratio;
    let _e135 = (*uv_2)[1u];
    q_1 = vec2<f32>((_e130 * _e132), _e135);
    let _e138 = uniforms.progress;
    t_3 = _e138;
    let _e140 = uniforms.ratio;
    sc = sqrt(min(_e140, 1f));
    let _e144 = (*uv_2)[0u];
    let _e145 = q_1;
    param_17 = ((_e145 * vec2<f32>(1.2f, 4f)) + vec2(3f));
    let _e149 = pgNoise((&param_17));
    let _e153 = q_1;
    param_18 = (_e153 * vec2<f32>(5f, 14f));
    let _e155 = pgNoise((&param_18));
    let _e160 = (*uv_2)[1u];
    let _e162 = t_3;
    edge = (((_e144 + (0.16f * (_e149 - 0.5f))) + (0.05f * (_e155 - 0.5f))) + (0.06f * sin(((_e160 * 4f) + (_e162 * 5f)))));
    let _e168 = edge;
    let _e169 = t_3;
    param_19 = _e169;
    let _e170 = pgFront((&param_19));
    m = (1f - smoothstep(-0.01f, 0.01f, (_e168 - _e170)));
    let _e174 = (*uv_2);
    param_20 = _e174;
    let _e175 = getFromColor((&param_20));
    let _e176 = (*uv_2);
    param_21 = _e176;
    let _e177 = getToColor((&param_21));
    let _e178 = m;
    base = mix(_e175, _e177, vec4(_e178));
    let _e181 = sc;
    let _e183 = q_1;
    param_22 = _e183;
    let _e184 = t_3;
    param_23 = _e184;
    param_24 = (0.035f * _e181);
    param_25 = 1.7f;
    param_26 = 0.18f;
    param_27 = 0.5f;
    param_28 = 1f;
    let _e185 = pgLayer((&param_22), (&param_23), (&param_24), (&param_25), (&param_26), (&param_27), (&param_28));
    far = _e185;
    let _e186 = sc;
    let _e188 = q_1;
    param_29 = _e188;
    let _e189 = t_3;
    param_30 = _e189;
    param_31 = (0.065f * _e186);
    param_32 = 2.3f;
    param_33 = 0.1f;
    param_34 = -0.35f;
    param_35 = 21f;
    let _e190 = pgLayer((&param_29), (&param_30), (&param_31), (&param_32), (&param_33), (&param_34), (&param_35));
    mid = _e190;
    let _e191 = sc;
    let _e193 = q_1;
    param_36 = _e193;
    let _e194 = t_3;
    param_37 = _e194;
    param_38 = (0.12f * _e191);
    param_39 = 3.1f;
    param_40 = 0.22f;
    param_41 = 0.2f;
    param_42 = 47f;
    let _e195 = pgLayer((&param_36), (&param_37), (&param_38), (&param_39), (&param_40), (&param_41), (&param_42));
    near = _e195;
    let _e197 = uniforms.density;
    let _e200 = (*uv_2)[0u];
    param_43 = _e200;
    let _e202 = (*uv_2)[1u];
    param_44 = _e202;
    let _e203 = t_3;
    param_45 = _e203;
    let _e204 = pgGust((&param_43), (&param_44), (&param_45));
    let _e208 = mid[2u];
    let _e210 = near[2u];
    let _e214 = base;
    let _e216 = (_e214.xyz * ((1f - ((0.12f * _e197) * _e204)) - (0.18f * max(_e208, _e210))));
    base[0u] = _e216.x;
    base[1u] = _e216.y;
    base[2u] = _e216.z;
    let _e223 = base;
    let _e226 = base[3u];
    pm = (_e223.xyz * _e226);
    let _e229 = base[3u];
    a_1 = _e229;
    let _e231 = far[0u];
    let _e235 = uniforms.petalColor[3u];
    fa = ((_e231 * 0.85f) * _e235);
    let _e237 = pm;
    let _e239 = far[1u];
    param_46 = (_e239 * 0.9f);
    let _e241 = pgTint((&param_46));
    let _e242 = fa;
    pm = mix(_e237, _e241, vec3(_e242));
    let _e245 = fa;
    let _e246 = a_1;
    let _e247 = fa;
    a_1 = (_e245 + (_e246 * (1f - _e247)));
    let _e252 = mid[0u];
    let _e255 = uniforms.petalColor[3u];
    ma = (_e252 * _e255);
    let _e257 = pm;
    let _e259 = mid[1u];
    param_47 = _e259;
    let _e260 = pgTint((&param_47));
    let _e261 = ma;
    pm = mix(_e257, _e260, vec3(_e261));
    let _e264 = ma;
    let _e265 = a_1;
    let _e266 = ma;
    a_1 = (_e264 + (_e265 * (1f - _e266)));
    let _e271 = near[0u];
    let _e274 = uniforms.petalColor[3u];
    na = (_e271 * _e274);
    let _e276 = pm;
    let _e278 = near[1u];
    param_48 = (_e278 * 1.03f);
    let _e280 = pgTint((&param_48));
    let _e281 = na;
    pm = mix(_e276, _e280, vec3(_e281));
    let _e284 = na;
    let _e285 = a_1;
    let _e286 = na;
    a_1 = (_e284 + (_e285 * (1f - _e286)));
    let _e290 = pm;
    let _e291 = a_1;
    let _e294 = (_e290 / vec3(max(_e291, 0.0001f)));
    let _e295 = a_1;
    return vec4<f32>(_e294.x, _e294.y, _e294.z, _e295);
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.density = params.density;
    uniforms.flutter = params.flutter;
    uniforms.petalColor = params.petal_color;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
