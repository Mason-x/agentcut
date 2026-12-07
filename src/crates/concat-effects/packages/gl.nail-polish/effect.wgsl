// Adapted from gl-transitions@3.7.0 (NailPolish)
struct Params {
    gloss: f32,
    streaks: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    gloss: f32,
    streaks: f32,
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

fn gl_hash(p: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e61 = (*p);
    p3_ = fract((_e61.xyx * 0.1031f));
    let _e65 = p3_;
    let _e66 = p3_;
    let _e71 = p3_;
    p3_ = (_e71 + vec3(dot(_e65, (_e66.yzx + vec3(33.33f)))));
    let _e75 = p3_[0u];
    let _e77 = p3_[1u];
    let _e80 = p3_[2u];
    return fract(((_e75 + _e77) * _e80));
}

fn vnoise(p_1: ptr<function, vec2<f32>>) -> f32 {
    var i: vec2<f32>;
    var f: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;

    let _e66 = (*p_1);
    i = floor(_e66);
    let _e68 = (*p_1);
    f = fract(_e68);
    let _e70 = f;
    let _e71 = f;
    let _e73 = f;
    f = ((_e70 * _e71) * (vec2(3f) - (_e73 * 2f)));
    let _e78 = i;
    param = _e78;
    let _e79 = gl_hash((&param));
    let _e80 = i;
    param_1 = (_e80 + vec2<f32>(1f, 0f));
    let _e82 = gl_hash((&param_1));
    let _e84 = f[0u];
    let _e86 = i;
    param_2 = (_e86 + vec2<f32>(0f, 1f));
    let _e88 = gl_hash((&param_2));
    let _e89 = i;
    param_3 = (_e89 + vec2<f32>(1f, 1f));
    let _e91 = gl_hash((&param_3));
    let _e93 = f[0u];
    let _e96 = f[1u];
    return mix(mix(_e79, _e82, _e84), mix(_e88, _e91, _e93), _e96);
}

fn stroke(q: ptr<function, vec2<f32>>, cx: ptr<function, f32>, hw: ptr<function, f32>, t0_: ptr<function, f32>, seed: ptr<function, f32>) -> vec4<f32> {
    var s: f32;
    var dx: f32;
    var w: f32;
    var param_4: vec2<f32>;
    var u: f32;
    var head: f32;
    var dy: f32;
    var e: f32;
    var cov: f32;

    let _e74 = uniforms.progress;
    let _e75 = (*t0_);
    s = clamp(((_e74 - _e75) / 0.5f), 0f, 1f);
    let _e79 = s;
    let _e80 = s;
    let _e82 = s;
    s = ((_e79 * _e80) * (3f - (2f * _e82)));
    let _e87 = (*q)[0u];
    let _e88 = (*cx);
    dx = (_e87 - _e88);
    let _e90 = (*hw);
    let _e92 = (*q)[1u];
    let _e94 = (*seed);
    param_4 = vec2<f32>((_e92 * 5f), _e94);
    let _e96 = vnoise((&param_4));
    w = (_e90 * (1f + (0.06f * (_e96 - 0.5f))));
    let _e101 = dx;
    let _e102 = w;
    u = (_e101 / _e102);
    let _e104 = s;
    let _e106 = u;
    let _e108 = u;
    head = (mix(1.02f, -0.3f, _e104) + ((0.16f * _e106) * _e108));
    let _e112 = (*q)[1u];
    let _e113 = head;
    dy = (_e112 - _e113);
    let _e115 = w;
    let _e116 = dx;
    let _e119 = dy;
    e = min((_e115 - abs(_e116)), _e119);
    let _e121 = e;
    cov = smoothstep(-0.002f, 0.002f, _e121);
    let _e123 = cov;
    let _e124 = u;
    let _e125 = dy;
    let _e129 = uniforms.progress;
    let _e130 = (*t0_);
    let _e135 = e;
    return vec4<f32>(_e123, _e124, ((max(_e125, 0f) / 1.55f) + max(((_e129 - _e130) - 0.5f), 0f)), _e135);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var q_1: vec2<f32>;
    var hw_1: f32;
    var s0_: vec4<f32>;
    var param_5: vec2<f32>;
    var param_6: f32;
    var param_7: f32;
    var param_8: f32;
    var param_9: f32;
    var s1_: vec4<f32>;
    var param_10: vec2<f32>;
    var param_11: f32;
    var param_12: f32;
    var param_13: f32;
    var param_14: f32;
    var s2_: vec4<f32>;
    var param_15: vec2<f32>;
    var param_16: f32;
    var param_17: f32;
    var param_18: f32;
    var param_19: f32;
    var s_1: vec4<f32>;
    var cov_1: f32;
    var fin: f32;
    var wet: f32;
    var lines: f32;
    var param_20: vec2<f32>;
    var rim: f32;
    var bead: f32;
    var off: vec2<f32>;
    var a: vec4<f32>;
    var param_21: vec2<f32>;
    var ub: vec2<f32>;
    var b: vec4<f32>;
    var param_22: vec2<f32>;
    var c: vec3<f32>;
    var l: f32;
    var bx: f32;
    var band: f32;
    var param_23: vec2<f32>;
    var spec: f32;
    var lip: f32;
    var shine: f32;

    let _e103 = (*uv_2)[0u];
    let _e105 = uniforms.ratio;
    let _e108 = (*uv_2)[1u];
    q_1 = vec2<f32>((_e103 * _e105), _e108);
    let _e111 = uniforms.ratio;
    hw_1 = (0.24f * _e111);
    let _e114 = uniforms.ratio;
    let _e116 = q_1;
    param_5 = _e116;
    param_6 = (0.5f * _e114);
    let _e117 = hw_1;
    param_7 = _e117;
    param_8 = 0f;
    param_9 = 1f;
    let _e118 = stroke((&param_5), (&param_6), (&param_7), (&param_8), (&param_9));
    s0_ = _e118;
    let _e120 = uniforms.ratio;
    let _e122 = q_1;
    param_10 = _e122;
    param_11 = (0.2f * _e120);
    let _e123 = hw_1;
    param_12 = _e123;
    param_13 = 0.22f;
    param_14 = 5f;
    let _e124 = stroke((&param_10), (&param_11), (&param_12), (&param_13), (&param_14));
    s1_ = _e124;
    let _e126 = uniforms.ratio;
    let _e128 = q_1;
    param_15 = _e128;
    param_16 = (0.8f * _e126);
    let _e129 = hw_1;
    param_17 = _e129;
    param_18 = 0.44f;
    param_19 = 9f;
    let _e130 = stroke((&param_15), (&param_16), (&param_17), (&param_18), (&param_19));
    s2_ = _e130;
    let _e131 = s0_;
    s_1 = _e131;
    let _e133 = s1_[0u];
    if (_e133 > 0.5f) {
        let _e135 = s1_;
        s_1 = _e135;
    }
    let _e137 = s2_[0u];
    if (_e137 > 0.5f) {
        let _e139 = s2_;
        s_1 = _e139;
    }
    let _e141 = s0_[0u];
    let _e143 = s1_[0u];
    let _e146 = s2_[0u];
    cov_1 = max(max(_e141, _e143), _e146);
    let _e149 = uniforms.progress;
    fin = (1f - smoothstep(0.8f, 1f, _e149));
    let _e153 = s_1[2u];
    let _e156 = fin;
    wet = (exp((-3.5f * _e153)) * _e156);
    let _e159 = s_1[1u];
    let _e162 = q_1[1u];
    param_20 = vec2<f32>((_e159 * 38f), (_e162 * 1.5f));
    let _e165 = vnoise((&param_20));
    lines = (_e165 - 0.5f);
    let _e168 = s_1[3u];
    let _e173 = cov_1;
    let _e175 = fin;
    rim = ((exp((-(max(_e168, 0f)) / 0.02f)) * _e173) * _e175);
    let _e178 = s_1[2u];
    let _e184 = cov_1;
    let _e186 = fin;
    bead = ((exp((-(max((_e178 * 1.55f), 0f)) / 0.03f)) * _e184) * _e186);
    let _e188 = lines;
    let _e191 = uniforms.streaks;
    let _e193 = wet;
    let _e195 = bead;
    let _e198 = s_1[1u];
    let _e201 = bead;
    let _e203 = rim;
    off = vec2<f32>(((((_e188 * 0.012f) * _e191) * _e193) - ((0.02f * _e195) * _e198)), ((0.03f * _e201) - (0.012f * _e203)));
    let _e207 = (*uv_2);
    param_21 = _e207;
    let _e208 = getFromColor((&param_21));
    a = _e208;
    let _e209 = (*uv_2);
    let _e210 = off;
    ub = (vec2(1f) - abs((vec2(1f) - abs((_e209 + _e210)))));
    let _e218 = ub;
    param_22 = _e218;
    let _e219 = getToColor((&param_22));
    b = _e219;
    let _e220 = b;
    c = _e220.xyz;
    let _e222 = c;
    l = dot(_e222, vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e224 = c;
    let _e225 = l;
    let _e226 = c;
    let _e227 = l;
    let _e236 = wet;
    c = mix(_e224, clamp((vec3(_e225) + ((_e226 - vec3(_e227)) * 1.35f)), vec3(0f), vec3(1f)), vec3(_e236));
    let _e239 = lines;
    let _e242 = uniforms.streaks;
    let _e244 = wet;
    let _e247 = rim;
    let _e250 = bead;
    let _e253 = c;
    c = (_e253 * (((1f + (((_e239 * 0.3f) * _e242) * _e244)) - (0.35f * _e247)) - (0.25f * _e250)));
    let _e256 = s_1[1u];
    bx = ((_e256 + 0.45f) / 0.22f);
    let _e259 = bx;
    let _e261 = bx;
    let _e265 = s_1[1u];
    let _e268 = q_1[1u];
    param_23 = vec2<f32>((_e265 * 9f), (_e268 * 3f));
    let _e271 = vnoise((&param_23));
    band = (exp((-(_e259) * _e261)) * (0.75f + (0.25f * _e271)));
    let _e275 = band;
    let _e278 = band;
    spec = ((smoothstep(0.45f, 0.95f, _e275) * 0.65f) + (0.2f * _e278));
    let _e282 = s_1[3u];
    lip = exp((-(abs((_e282 - 0.006f))) / 0.003f));
    let _e289 = uniforms.gloss;
    let _e290 = wet;
    let _e291 = spec;
    let _e293 = rim;
    let _e295 = lip;
    let _e298 = bead;
    let _e301 = s_1[2u];
    shine = (_e289 * (((_e290 * _e291) + ((0.6f * _e293) * _e295)) + ((0.5f * _e298) * exp((-(abs(((_e301 * 1.55f) - 0.012f))) / 0.006f)))));
    let _e311 = c;
    let _e314 = shine;
    c = (vec3(1f) - ((vec3(1f) - _e311) * (1f - clamp(_e314, 0f, 1f))));
    let _e320 = a;
    let _e322 = c;
    let _e326 = cov_1;
    let _e328 = mix(_e320.xyz, clamp(_e322, vec3(0f), vec3(1f)), vec3(_e326));
    let _e330 = a[3u];
    let _e332 = b[3u];
    let _e333 = cov_1;
    return vec4<f32>(_e328.x, _e328.y, _e328.z, mix(_e330, _e332, _e333));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.gloss = params.gloss;
    uniforms.streaks = params.streaks;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
