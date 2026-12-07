// Adapted from gl-transitions@3.7.0 (DamBreak)
struct Params {
    gloss: f32,
    foam: f32,
    leftward: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    gloss: f32,
    foam: f32,
    leftward: i32,
}

var<private> uniforms: GlUniforms;


fn getToColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn hash12(v: ptr<function, vec2<f32>>) -> f32 {
    var v3_: vec3<f32>;

    let _e79 = (*v);
    v3_ = fract((_e79.xyx * 0.1031f));
    let _e83 = v3_;
    let _e84 = v3_;
    let _e89 = v3_;
    v3_ = (_e89 + vec3(dot(_e83, (_e84.yzx + vec3(33.33f)))));
    let _e93 = v3_[0u];
    let _e95 = v3_[1u];
    let _e98 = v3_[2u];
    return fract(((_e93 + _e95) * _e98));
}

fn vnoise(v_1: ptr<function, vec2<f32>>) -> f32 {
    var i: vec2<f32>;
    var f: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;

    let _e84 = (*v_1);
    i = floor(_e84);
    let _e86 = (*v_1);
    f = fract(_e86);
    let _e88 = f;
    let _e89 = f;
    let _e91 = f;
    f = ((_e88 * _e89) * (vec2(3f) - (_e91 * 2f)));
    let _e96 = i;
    param = _e96;
    let _e97 = hash12((&param));
    let _e98 = i;
    param_1 = (_e98 + vec2<f32>(1f, 0f));
    let _e100 = hash12((&param_1));
    let _e102 = f[0u];
    let _e104 = i;
    param_2 = (_e104 + vec2<f32>(0f, 1f));
    let _e106 = hash12((&param_2));
    let _e107 = i;
    param_3 = (_e107 + vec2<f32>(1f, 1f));
    let _e109 = hash12((&param_3));
    let _e111 = f[0u];
    let _e114 = f[1u];
    return mix(mix(_e97, _e100, _e102), mix(_e106, _e109, _e111), _e114);
}

fn getFromColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn flowArea(a: ptr<function, f32>, x: ptr<function, f32>, tau: ptr<function, f32>) -> f32 {
    var p: f32;
    var q: f32;

    let _e82 = (*a);
    let _e83 = (*tau);
    p = (2f - (_e82 / _e83));
    let _e86 = (*x);
    let _e87 = (*tau);
    q = (2f - (_e86 / _e87));
    let _e90 = (*tau);
    let _e91 = p;
    let _e92 = p;
    let _e94 = p;
    let _e96 = q;
    let _e97 = q;
    let _e99 = q;
    return ((_e90 * (((_e91 * _e92) * _e94) - ((_e96 * _e97) * _e99))) / 27f);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var t: f32;
    var L: f32;
    var u: f32;
    var local: f32;
    var x_1: f32;
    var tau_1: f32;
    var drain: f32;
    var a_1: f32;
    var xc: f32;
    var M: f32;
    var local_1: f32;
    var param_4: f32;
    var param_5: f32;
    var param_6: f32;
    var Mt: f32;
    var param_7: f32;
    var param_8: f32;
    var param_9: f32;
    var r: f32;
    var k: f32;
    var sk: f32;
    var hs: f32;
    var dhs: f32;
    var e: f32;
    var moving: f32;
    var ramp: f32;
    var ph: f32;
    var ph2_: f32;
    var wave: f32;
    var dwave: f32;
    var h: f32;
    var slope: f32;
    var d: f32;
    var inside: f32;
    var src: vec2<f32>;
    var img: vec4<f32>;
    var local_2: vec2<f32>;
    var param_10: vec2<f32>;
    var steep: f32;
    var lit: f32;
    var dd: f32;
    var near: f32;
    var fast: f32;
    var fq: vec2<f32>;
    var froth: f32;
    var param_11: vec2<f32>;
    var param_12: vec2<f32>;
    var foamDepth: f32;
    var fm: f32;
    var streak: f32;
    var param_13: vec2<f32>;
    var spec: f32;
    var band: f32;
    var bg: vec4<f32>;
    var param_14: vec2<f32>;
    var above: f32;
    var shadow: f32;

    let _e136 = uniforms.progress;
    t = _e136;
    let _e138 = uniforms.ratio;
    L = _e138;
    let _e140 = uniforms.leftward;
    if (_e140 != 0i) {
        let _e143 = (*uv_2)[0u];
        local = (1f - _e143);
    } else {
        let _e146 = (*uv_2)[0u];
        local = _e146;
    }
    let _e147 = local;
    u = _e147;
    let _e148 = u;
    let _e150 = L;
    x_1 = ((_e148 - 1f) * _e150);
    let _e152 = L;
    let _e155 = t;
    tau_1 = max(((1.6f * max(_e152, 0.8f)) * pow(_e155, 1.4f)), 0.0001f);
    let _e159 = t;
    drain = (1f - smoothstep(0.45f, 1f, _e159));
    let _e162 = L;
    let _e164 = tau_1;
    a_1 = max(-(_e162), -(_e164));
    let _e167 = x_1;
    let _e168 = tau_1;
    xc = min(_e167, (2f * _e168));
    let _e171 = xc;
    let _e172 = a_1;
    let _e174 = L;
    let _e177 = xc;
    let _e178 = a_1;
    if (_e177 > _e178) {
        let _e180 = a_1;
        param_4 = _e180;
        let _e181 = xc;
        param_5 = _e181;
        let _e182 = tau_1;
        param_6 = _e182;
        let _e183 = flowArea((&param_4), (&param_5), (&param_6));
        local_1 = _e183;
    } else {
        local_1 = 0f;
    }
    let _e184 = local_1;
    M = (max((min(_e171, _e172) + _e174), 0f) + _e184);
    let _e186 = a_1;
    let _e187 = L;
    let _e189 = tau_1;
    let _e191 = a_1;
    param_7 = _e191;
    param_8 = (2f * _e189);
    let _e192 = tau_1;
    param_9 = _e192;
    let _e193 = flowArea((&param_7), (&param_8), (&param_9));
    Mt = ((_e186 + _e187) + _e193);
    let _e195 = tau_1;
    let _e197 = x_1;
    let _e200 = tau_1;
    let _e203 = tau_1;
    r = (min(max(((2f * _e195) - _e197), 0f), (6f * _e200)) / (3f * _e203));
    k = 0.12f;
    let _e206 = r;
    let _e207 = r;
    let _e211 = k;
    sk = clamp((0.5f + ((0.5f * ((_e206 * _e207) - 1f)) / _e211)), 0f, 1f);
    let _e215 = r;
    let _e216 = r;
    let _e218 = sk;
    let _e220 = k;
    let _e221 = sk;
    let _e223 = sk;
    hs = (mix((_e215 * _e216), 1f, _e218) - ((_e220 * _e221) * (1f - _e223)));
    let _e227 = sk;
    let _e231 = r;
    let _e233 = tau_1;
    dhs = (((-((1f - _e227)) * 2f) * _e231) / (3f * _e233));
    let _e236 = t;
    e = smoothstep(0f, 0.02f, _e236);
    let _e238 = hs;
    let _e239 = e;
    hs = mix(1f, _e238, _e239);
    let _e241 = e;
    let _e242 = dhs;
    dhs = (_e242 * _e241);
    let _e244 = hs;
    moving = clamp((1f - _e244), 0f, 1f);
    let _e247 = moving;
    let _e250 = t;
    ramp = (min((_e247 * 4f), 1f) * (1f - _e250));
    let _e253 = x_1;
    let _e255 = t;
    ph = ((34f * _e253) - (60f * _e255));
    let _e258 = x_1;
    let _e260 = t;
    ph2_ = (((71f * _e258) - (115f * _e260)) + 1.7f);
    let _e264 = ph;
    let _e267 = ph2_;
    let _e271 = ramp;
    wave = (((0.014f * sin(_e264)) + (0.005f * sin(_e267))) * _e271);
    let _e273 = ph;
    let _e276 = ph2_;
    let _e280 = ramp;
    dwave = (((0.476f * cos(_e273)) + (0.355f * cos(_e276))) * _e280);
    let _e282 = hs;
    let _e283 = wave;
    let _e285 = drain;
    h = ((_e282 + _e283) * _e285);
    let _e287 = dhs;
    let _e288 = dwave;
    let _e290 = drain;
    slope = ((_e287 + _e288) * _e290);
    let _e292 = h;
    let _e294 = (*uv_2)[1u];
    d = (_e292 - _e294);
    let _e296 = t;
    let _e301 = d;
    inside = smoothstep(-0.00001f, ((0.003f * min((_e296 * 20f), 1f)) + 0.00001f), _e301);
    let _e303 = u;
    let _e304 = M;
    let _e305 = Mt;
    let _e307 = e;
    let _e310 = (*uv_2)[1u];
    let _e311 = h;
    src = vec2<f32>(mix(_e303, (_e304 / _e305), _e307), (_e310 / max(_e311, 0.0001f)));
    let _e316 = uniforms.leftward;
    if (_e316 != 0i) {
        let _e319 = src[0u];
        let _e322 = src[1u];
        local_2 = vec2<f32>((1f - _e319), _e322);
    } else {
        let _e324 = src;
        local_2 = _e324;
    }
    let _e325 = local_2;
    param_10 = clamp(_e325, vec2(0f), vec2(1f));
    let _e329 = getFromColor((&param_10));
    img = _e329;
    let _e330 = dhs;
    let _e332 = drain;
    steep = clamp(((-(_e330) * _e332) * 1.5f), 0f, 1f);
    let _e336 = slope;
    lit = clamp(((_e336 * 2.5f) + 0.6f), 0f, 1f);
    let _e340 = d;
    dd = max(_e340, 0f);
    let _e342 = dd;
    near = exp((-(_e342) / 0.08f));
    let _e346 = moving;
    let _e348 = src[1u];
    let _e351 = steep;
    let _e356 = moving;
    let _e358 = near;
    let _e360 = lit;
    let _e364 = img;
    let _e366 = (_e364.xyz * ((1f - (_e346 * ((0.3f * (1f - _e348)) + (0.2f * _e351)))) - (((0.25f * _e356) * _e358) * (1f - _e360))));
    img[0u] = _e366.x;
    img[1u] = _e366.y;
    img[2u] = _e366.z;
    let _e373 = moving;
    fast = min((_e373 * 2f), 1f);
    let _e376 = x_1;
    let _e377 = t;
    let _e381 = d;
    fq = vec2<f32>(((_e376 - (0.9f * _e377)) * 16f), (_e381 * 30f));
    let _e384 = fq;
    param_11 = _e384;
    let _e385 = vnoise((&param_11));
    let _e387 = fq;
    param_12 = ((_e387 * vec2<f32>(2.3f, 2.7f)) + vec2(5.1f));
    let _e391 = vnoise((&param_12));
    froth = ((_e385 * 0.6f) + (_e391 * 0.4f));
    let _e394 = fast;
    let _e397 = froth;
    foamDepth = ((0.006f + (0.05f * _e394)) * (0.5f + _e397));
    let _e401 = uniforms.foam;
    let _e402 = fast;
    let _e404 = d;
    let _e407 = d;
    let _e408 = foamDepth;
    fm = (((_e401 * _e402) * smoothstep(0f, 0.003f, _e404)) * (1f - smoothstep(0.6f, 1f, (_e407 / _e408))));
    let _e413 = froth;
    let _e414 = fast;
    let _e419 = fm;
    fm = (_e419 * smoothstep(0.25f, 0.55f, ((_e413 + (0.3f * _e414)) - 0.15f)));
    let _e421 = img;
    let _e423 = fm;
    let _e425 = mix(_e421.xyz, vec3<f32>(0.94f, 0.97f, 1f), vec3(_e423));
    img[0u] = _e425.x;
    img[1u] = _e425.y;
    img[2u] = _e425.z;
    let _e432 = x_1;
    let _e433 = t;
    param_13 = vec2<f32>(((_e432 - (1.2f * _e433)) * 8f), 0.5f);
    let _e438 = vnoise((&param_13));
    streak = (0.5f + (0.5f * _e438));
    let _e442 = uniforms.gloss;
    let _e443 = fast;
    let _e445 = lit;
    let _e449 = streak;
    spec = (((_e442 * _e443) * (0.2f + (0.8f * _e445))) * _e449);
    let _e451 = d;
    let _e453 = fast;
    band = exp((-(abs(((_e451 - 0.03f) - (0.03f * _e453)))) / 0.012f));
    let _e460 = spec;
    let _e461 = dd;
    let _e466 = d;
    let _e469 = band;
    let _e471 = fm;
    let _e475 = near;
    let _e479 = img;
    let _e482 = (_e479.xyz + vec3((_e460 * ((((0.8f * exp((-(_e461) / 0.008f))) * smoothstep(0f, 0.003f, _e466)) + ((0.35f * _e469) * (1f - _e471))) + (0.1f * _e475)))));
    img[0u] = _e482.x;
    img[1u] = _e482.y;
    img[2u] = _e482.z;
    let _e489 = img;
    let _e492 = min(_e489.xyz, vec3(1f));
    img[0u] = _e492.x;
    img[1u] = _e492.y;
    img[2u] = _e492.z;
    let _e499 = (*uv_2);
    param_14 = _e499;
    let _e500 = getToColor((&param_14));
    bg = _e500;
    let _e501 = d;
    above = -(_e501);
    let _e503 = above;
    let _e508 = above;
    let _e511 = moving;
    shadow = ((exp((-(max(_e503, 0f)) / 0.05f)) * smoothstep(-0.002f, 0f, _e508)) * min((_e511 * 3f), 1f));
    let _e515 = shadow;
    let _e517 = drain;
    let _e520 = t;
    let _e524 = bg;
    let _e526 = (_e524.xyz * (1f - (((0.35f * _e515) * smoothstep(0f, 0.3f, _e517)) * smoothstep(0f, 0.05f, _e520))));
    bg[0u] = _e526.x;
    bg[1u] = _e526.y;
    bg[2u] = _e526.z;
    let _e533 = bg;
    let _e534 = img;
    let _e535 = inside;
    return mix(_e533, _e534, vec4(_e535));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.gloss = params.gloss;
    uniforms.foam = params.foam;
    uniforms.leftward = select(0i, 1i, params.leftward >= 0.5);
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
