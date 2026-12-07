// Adapted from gl-transitions@3.7.0 (JacobsLadder)
struct Params {
    bow: f32,
    crackle: f32,
    glow_color: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    bow: f32,
    crackle: f32,
    glowColor: vec4<f32>,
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

fn jlHash(p: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e74 = (*p);
    p3_ = fract((_e74.xyx * 0.1031f));
    let _e78 = p3_;
    let _e79 = p3_;
    let _e84 = p3_;
    p3_ = (_e84 + vec3(dot(_e78, (_e79.yzx + vec3(33.33f)))));
    let _e88 = p3_[0u];
    let _e90 = p3_[1u];
    let _e93 = p3_[2u];
    return fract(((_e88 + _e90) * _e93));
}

fn jlNoise(p_1: ptr<function, vec2<f32>>) -> f32 {
    var i: vec2<f32>;
    var f: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;

    let _e79 = (*p_1);
    i = floor(_e79);
    let _e81 = (*p_1);
    let _e82 = i;
    f = (_e81 - _e82);
    let _e84 = f;
    let _e85 = f;
    let _e87 = f;
    f = ((_e84 * _e85) * (vec2(3f) - (_e87 * 2f)));
    let _e92 = i;
    param = _e92;
    let _e93 = jlHash((&param));
    let _e94 = i;
    param_1 = (_e94 + vec2<f32>(1f, 0f));
    let _e96 = jlHash((&param_1));
    let _e98 = f[0u];
    let _e100 = i;
    param_2 = (_e100 + vec2<f32>(0f, 1f));
    let _e102 = jlHash((&param_2));
    let _e103 = i;
    param_3 = (_e103 + vec2<f32>(1f, 1f));
    let _e105 = jlHash((&param_3));
    let _e107 = f[0u];
    let _e110 = f[1u];
    return ((mix(mix(_e93, _e96, _e98), mix(_e102, _e105, _e107), _e110) * 2f) - 1f);
}

fn jlJag(x: ptr<function, f32>, t: ptr<function, f32>) -> f32 {
    var param_4: vec2<f32>;
    var param_5: vec2<f32>;
    var param_6: vec2<f32>;

    let _e77 = (*x);
    let _e79 = (*t);
    param_4 = vec2<f32>((_e77 * 4f), _e79);
    let _e81 = jlNoise((&param_4));
    let _e83 = (*x);
    let _e85 = (*t);
    param_5 = vec2<f32>((_e83 * 13f), ((_e85 * 1.7f) + 3.1f));
    let _e89 = jlNoise((&param_5));
    let _e92 = (*x);
    let _e94 = (*t);
    param_6 = vec2<f32>((_e92 * 38f), ((_e94 * 2.9f) + 7.4f));
    let _e98 = jlNoise((&param_6));
    return (((_e81 * 0.45f) + (_e89 * 0.33f)) + (_e98 * 0.22f));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var t_1: f32;
    var u: f32;
    var amp: f32;
    var b: f32;
    var climb: f32;
    var y0_: f32;
    var c: f32;
    var param_7: f32;
    var param_8: f32;
    var dy: f32;
    var slope: f32;
    var norm: f32;
    var d: f32;
    var c2_: f32;
    var param_9: f32;
    var param_10: f32;
    var d2_: f32;
    var env: f32;
    var buzz: f32;
    var param_11: vec2<f32>;
    var heat: f32;
    var sx: f32;
    var param_12: vec2<f32>;
    var col: vec4<f32>;
    var param_13: vec2<f32>;
    var param_14: vec2<f32>;
    var after: f32;
    var g: vec3<f32>;
    var ga: f32;
    var q: vec2<f32>;
    var roots: f32;
    var core: f32;
    var halo: f32;
    var light: vec3<f32>;

    let _e108 = uniforms.progress;
    t_1 = (_e108 * 40f);
    let _e111 = (*uv_2)[0u];
    u = ((_e111 * 2f) - 1f);
    let _e115 = uniforms.crackle;
    amp = (0.08f * _e115);
    let _e118 = uniforms.bow;
    let _e120 = uniforms.progress;
    b = (_e118 * (0.4f + (0.6f * _e120)));
    let _e125 = uniforms.progress;
    let _e127 = uniforms.progress;
    let _e129 = uniforms.progress;
    climb = mix(_e125, (_e127 * _e129), 0.35f);
    let _e132 = b;
    let _e134 = amp;
    let _e137 = amp;
    let _e140 = climb;
    y0_ = mix(((-(_e132) - _e134) - 0.06f), ((1f + _e137) + 0.06f), _e140);
    let _e142 = y0_;
    let _e143 = b;
    let _e144 = u;
    let _e145 = u;
    let _e150 = amp;
    let _e152 = (*uv_2)[0u];
    let _e154 = uniforms.ratio;
    param_7 = (_e152 * _e154);
    let _e156 = t_1;
    param_8 = _e156;
    let _e157 = jlJag((&param_7), (&param_8));
    c = ((_e142 + (_e143 * (1f - (_e144 * _e145)))) + (_e150 * _e157));
    let _e161 = (*uv_2)[1u];
    let _e162 = c;
    dy = (_e161 - _e162);
    let _e164 = b;
    let _e166 = u;
    let _e169 = uniforms.ratio;
    slope = (((-4f * _e164) * _e166) / _e169);
    let _e171 = slope;
    let _e172 = slope;
    norm = inverseSqrt((1f + (_e171 * _e172)));
    let _e176 = dy;
    let _e178 = norm;
    d = (abs(_e176) * _e178);
    let _e180 = c;
    let _e181 = amp;
    let _e184 = (*uv_2)[0u];
    let _e186 = uniforms.ratio;
    let _e190 = t_1;
    param_9 = (((_e184 * _e186) * 0.7f) + 5.3f);
    param_10 = ((_e190 * 0.8f) + 20f);
    let _e193 = jlJag((&param_9), (&param_10));
    let _e195 = u;
    let _e196 = u;
    c2_ = (_e180 + (((_e181 * 1.4f) * _e193) * (1f - (_e195 * _e196))));
    let _e202 = (*uv_2)[1u];
    let _e203 = c2_;
    let _e206 = norm;
    d2_ = (abs((_e202 - _e203)) * _e206);
    let _e209 = uniforms.progress;
    let _e212 = uniforms.progress;
    env = (smoothstep(0f, 0.06f, _e209) * (1f - smoothstep(0.94f, 1f, _e212)));
    let _e216 = env;
    let _e217 = t_1;
    param_11 = vec2<f32>((_e217 * 3f), 1f);
    let _e220 = jlNoise((&param_11));
    buzz = (_e216 * (0.85f + (0.15f * _e220)));
    let _e224 = env;
    let _e225 = dy;
    let _e231 = dy;
    heat = ((_e224 * exp((-(max(_e225, 0f)) / 0.12f))) * smoothstep(0f, 0.01f, _e231));
    let _e235 = (*uv_2)[0u];
    let _e237 = (*uv_2)[0u];
    let _e239 = uniforms.ratio;
    let _e243 = (*uv_2)[1u];
    let _e245 = t_1;
    param_12 = vec2<f32>(((_e237 * _e239) * 14f), ((_e243 * 20f) - (_e245 * 0.6f)));
    let _e249 = jlNoise((&param_12));
    let _e251 = heat;
    sx = (_e235 + ((_e249 * 0.012f) * _e251));
    let _e254 = (*uv_2);
    param_13 = _e254;
    let _e255 = getToColor((&param_13));
    let _e256 = sx;
    let _e262 = (*uv_2)[1u];
    param_14 = vec2<f32>((1f - abs((1f - abs(_e256)))), _e262);
    let _e264 = getFromColor((&param_14));
    let _e265 = dy;
    col = mix(_e255, _e264, vec4(smoothstep(-0.06f, 0f, _e265)));
    let _e269 = env;
    let _e270 = dy;
    let _e275 = dy;
    after = ((_e269 * exp((min(_e270, 0f) / 0.18f))) * (1f - smoothstep(-0.02f, 0f, _e275)));
    let _e280 = uniforms.glowColor;
    g = _e280.xyz;
    let _e284 = uniforms.glowColor[3u];
    ga = _e284;
    let _e285 = col;
    let _e287 = ga;
    let _e289 = buzz;
    let _e291 = d;
    let _e299 = col[3u];
    let _e301 = min((_e285.xyz * (1f + (((0.2f * _e287) * _e289) * exp((-(_e291) / 0.06f))))), vec3(_e299));
    col[0u] = _e301.x;
    col[1u] = _e301.y;
    col[2u] = _e301.z;
    let _e308 = col;
    let _e310 = col;
    let _e313 = g;
    let _e314 = col;
    let _e319 = col[3u];
    let _e324 = after;
    let _e325 = ga;
    let _e329 = mix(_e308.xyz, ((_e310.xyz * 0.75f) + (_e313 * ((0.35f * dot(_e314.xyz, vec3<f32>(0.3f, 0.59f, 0.11f))) + (0.1f * _e319)))), vec3(((_e324 * _e325) * 0.6f)));
    col[0u] = _e329.x;
    col[1u] = _e329.y;
    col[2u] = _e329.z;
    let _e337 = (*uv_2)[0u];
    let _e339 = (*uv_2)[0u];
    let _e343 = uniforms.ratio;
    let _e345 = dy;
    q = vec2<f32>((min(_e337, (1f - _e339)) * _e343), _e345);
    let _e347 = q;
    roots = exp((-(length(_e347)) / 0.02f));
    let _e352 = ga;
    let _e353 = buzz;
    let _e355 = d;
    let _e358 = d;
    let _e364 = d2_;
    let _e369 = roots;
    core = ((_e352 * _e353) * ((((1f - smoothstep(0f, 0.0035f, _e355)) + (0.5f * exp((-(_e358) / 0.006f)))) + (0.5f * (1f - smoothstep(0f, 0.0025f, _e364)))) + (0.8f * _e369)));
    let _e373 = ga;
    let _e374 = buzz;
    let _e376 = d;
    let _e381 = d;
    let _e387 = d2_;
    let _e393 = q;
    halo = ((_e373 * _e374) * ((((0.5f * exp((-(_e376) / 0.025f))) + (0.25f * exp((-(_e381) / 0.09f)))) + (0.25f * exp((-(_e387) / 0.012f)))) + (0.6f * exp((-(length(_e393)) / 0.06f)))));
    let _e401 = g;
    let _e404 = core;
    let _e406 = g;
    let _e407 = halo;
    light = clamp(((mix(vec3<f32>(1f, 1f, 1f), _e401, vec3(0.15f)) * _e404) + (_e406 * _e407)), vec3(0f), vec3(1f));
    let _e413 = light;
    let _e414 = col;
    let _e419 = col;
    let _e421 = (_e419.xyz + (_e413 * (vec3(1f) - _e414.xyz)));
    col[0u] = _e421.x;
    col[1u] = _e421.y;
    col[2u] = _e421.z;
    let _e429 = light[0u];
    let _e431 = light[1u];
    let _e433 = light[2u];
    let _e437 = col[3u];
    let _e441 = col[3u];
    col[3u] = (_e441 + (max(_e429, max(_e431, _e433)) * (1f - _e437)));
    let _e444 = col;
    return _e444;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.bow = params.bow;
    uniforms.crackle = params.crackle;
    uniforms.glowColor = params.glow_color;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
