// Adapted from gl-transitions@3.7.0 (Grisaille)
struct Params {
    warmth: f32,
    brushiness: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    warmth: f32,
    brushiness: f32,
}

var<private> uniforms: GlUniforms;


fn umber(l: ptr<function, f32>) -> vec3<f32> {
    var dark: vec3<f32>;
    var light: vec3<f32>;

    let _e68 = uniforms.warmth;
    dark = mix(vec3<f32>(0.12f, 0.11f, 0.1f), vec3<f32>(0.2f, 0.1f, 0.05f), vec3(_e68));
    let _e72 = uniforms.warmth;
    light = mix(vec3<f32>(0.9f, 0.89f, 0.86f), vec3<f32>(0.96f, 0.86f, 0.66f), vec3(_e72));
    let _e75 = dark;
    let _e76 = light;
    let _e77 = (*l);
    return mix(_e75, _e76, vec3(smoothstep(0f, 1f, _e77)));
}

fn brushPass(order: ptr<function, f32>, t0_: ptr<function, f32>, dur: ptr<function, f32>) -> f32 {
    let _e68 = uniforms.progress;
    let _e69 = (*t0_);
    let _e71 = (*dur);
    let _e74 = (*order);
    return smoothstep(0f, 0.12f, ((((_e68 - _e69) / _e71) * 1.2f) - _e74));
}

fn gl_hash(p: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e66 = (*p);
    p3_ = fract((_e66.xyx * 0.1031f));
    let _e70 = p3_;
    let _e71 = p3_;
    let _e76 = p3_;
    p3_ = (_e76 + vec3(dot(_e70, (_e71.yzx + vec3(33.33f)))));
    let _e80 = p3_[0u];
    let _e82 = p3_[1u];
    let _e85 = p3_[2u];
    return fract(((_e80 + _e82) * _e85));
}

fn noise(p_1: ptr<function, vec2<f32>>) -> f32 {
    var i: vec2<f32>;
    var f: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;

    let _e71 = (*p_1);
    i = floor(_e71);
    let _e73 = (*p_1);
    f = fract(_e73);
    let _e75 = f;
    let _e76 = f;
    let _e78 = f;
    f = ((_e75 * _e76) * (vec2(3f) - (_e78 * 2f)));
    let _e83 = i;
    param = _e83;
    let _e84 = gl_hash((&param));
    let _e85 = i;
    param_1 = (_e85 + vec2<f32>(1f, 0f));
    let _e87 = gl_hash((&param_1));
    let _e89 = f[0u];
    let _e91 = i;
    param_2 = (_e91 + vec2<f32>(0f, 1f));
    let _e93 = gl_hash((&param_2));
    let _e94 = i;
    param_3 = (_e94 + vec2<f32>(1f, 1f));
    let _e96 = gl_hash((&param_3));
    let _e98 = f[0u];
    let _e101 = f[1u];
    return mix(mix(_e84, _e87, _e89), mix(_e93, _e96, _e98), _e101);
}

fn brush(q: ptr<function, vec2<f32>>, a: ptr<function, f32>, seed: ptr<function, f32>) -> f32 {
    var d: vec2<f32>;
    var r: vec2<f32>;
    var broad: f32;
    var param_4: vec2<f32>;
    var streak: f32;
    var param_5: vec2<f32>;

    let _e73 = (*a);
    let _e75 = (*a);
    d = vec2<f32>(cos(_e73), sin(_e75));
    let _e78 = (*q);
    let _e79 = d;
    let _e81 = (*q);
    let _e83 = d[1u];
    let _e86 = d[0u];
    r = vec2<f32>(dot(_e78, _e79), dot(_e81, vec2<f32>(-(_e83), _e86)));
    let _e90 = r;
    let _e92 = (*seed);
    param_4 = ((_e90 * vec2<f32>(1.2f, 2.5f)) + vec2(_e92));
    let _e95 = noise((&param_4));
    broad = _e95;
    let _e96 = r;
    let _e98 = (*seed);
    param_5 = ((_e96 * vec2<f32>(3f, 90f)) + vec2((_e98 * 3f)));
    let _e102 = noise((&param_5));
    streak = _e102;
    let _e103 = broad;
    let _e107 = uniforms.brushiness;
    let _e109 = streak;
    return clamp(((0.15f + (0.7f * _e103)) + ((_e107 * 0.25f) * (_e109 - 0.5f))), 0f, 1f);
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

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var q_1: vec2<f32>;
    var a_1: vec4<f32>;
    var param_6: vec2<f32>;
    var b: vec4<f32>;
    var param_7: vec2<f32>;
    var lw: vec3<f32>;
    var la: f32;
    var lb: f32;
    var wash: f32;
    var param_8: vec2<f32>;
    var param_9: f32;
    var param_10: f32;
    var param_11: f32;
    var param_12: f32;
    var param_13: f32;
    var tone: f32;
    var param_14: vec2<f32>;
    var param_15: f32;
    var param_16: f32;
    var param_17: f32;
    var param_18: f32;
    var param_19: f32;
    var under: vec3<f32>;
    var param_20: f32;
    var hb: vec3<f32>;
    var warm: f32;
    var green: f32;
    var cool: f32;
    var sum: f32;
    var g1_: f32;
    var param_21: vec2<f32>;
    var param_22: f32;
    var param_23: f32;
    var param_24: f32;
    var param_25: f32;
    var param_26: f32;
    var g2_: f32;
    var param_27: vec2<f32>;
    var param_28: f32;
    var param_29: f32;
    var param_30: f32;
    var param_31: f32;
    var param_32: f32;
    var g3_: f32;
    var param_33: vec2<f32>;
    var param_34: f32;
    var param_35: f32;
    var param_36: f32;
    var param_37: f32;
    var param_38: f32;
    var glazed: f32;
    var col: vec3<f32>;
    var param_39: f32;

    let _e119 = (*uv_2)[0u];
    let _e121 = uniforms.ratio;
    let _e124 = (*uv_2)[1u];
    q_1 = vec2<f32>((_e119 * _e121), _e124);
    let _e126 = (*uv_2);
    param_6 = _e126;
    let _e127 = getFromColor((&param_6));
    a_1 = _e127;
    let _e128 = (*uv_2);
    param_7 = _e128;
    let _e129 = getToColor((&param_7));
    b = _e129;
    lw = vec3<f32>(0.299f, 0.587f, 0.114f);
    let _e130 = a_1;
    let _e132 = lw;
    la = dot(_e130.xyz, _e132);
    let _e134 = b;
    let _e136 = lw;
    lb = dot(_e134.xyz, _e136);
    let _e138 = q_1;
    param_8 = _e138;
    param_9 = 0.5f;
    param_10 = 1f;
    let _e139 = brush((&param_8), (&param_9), (&param_10));
    param_11 = _e139;
    param_12 = 0.02f;
    param_13 = 0.3f;
    let _e140 = brushPass((&param_11), (&param_12), (&param_13));
    wash = _e140;
    let _e141 = q_1;
    param_14 = _e141;
    param_15 = -0.4f;
    param_16 = 7f;
    let _e142 = brush((&param_14), (&param_15), (&param_16));
    param_17 = _e142;
    param_18 = 0.3f;
    param_19 = 0.28f;
    let _e143 = brushPass((&param_17), (&param_18), (&param_19));
    tone = _e143;
    let _e144 = la;
    let _e145 = lb;
    let _e146 = tone;
    param_20 = mix(_e144, _e145, _e146);
    let _e148 = umber((&param_20));
    under = _e148;
    let _e149 = b;
    let _e151 = lb;
    hb = (_e149.xyz - vec3(_e151));
    let _e155 = hb[0u];
    let _e157 = hb[2u];
    let _e161 = hb[0u];
    let _e163 = hb[1u];
    warm = (max((_e155 - _e157), 0f) + (0.5f * max((_e161 - _e163), 0f)));
    let _e169 = hb[1u];
    let _e171 = hb[0u];
    let _e173 = hb[2u];
    green = max((_e169 - (0.5f * (_e171 + _e173))), 0f);
    let _e179 = hb[2u];
    let _e181 = hb[0u];
    cool = max((_e179 - _e181), 0f);
    let _e184 = warm;
    let _e185 = green;
    let _e187 = cool;
    sum = (((_e184 + _e185) + _e187) + 0.0001f);
    let _e190 = q_1;
    param_21 = _e190;
    param_22 = 0.9f;
    param_23 = 13f;
    let _e191 = brush((&param_21), (&param_22), (&param_23));
    param_24 = _e191;
    param_25 = 0.56f;
    param_26 = 0.22f;
    let _e192 = brushPass((&param_24), (&param_25), (&param_26));
    g1_ = _e192;
    let _e193 = q_1;
    param_27 = _e193;
    param_28 = -0.2f;
    param_29 = 19f;
    let _e194 = brush((&param_27), (&param_28), (&param_29));
    param_30 = _e194;
    param_31 = 0.66f;
    param_32 = 0.2f;
    let _e195 = brushPass((&param_30), (&param_31), (&param_32));
    g2_ = _e195;
    let _e196 = q_1;
    param_33 = _e196;
    param_34 = 0.3f;
    param_35 = 29f;
    let _e197 = brush((&param_33), (&param_34), (&param_35));
    param_36 = _e197;
    param_37 = 0.76f;
    param_38 = 0.2f;
    let _e198 = brushPass((&param_36), (&param_37), (&param_38));
    g3_ = _e198;
    let _e199 = warm;
    let _e200 = g1_;
    let _e202 = green;
    let _e203 = g2_;
    let _e206 = cool;
    let _e207 = g3_;
    let _e210 = sum;
    glazed = ((((_e199 * _e200) + (_e202 * _e203)) + (_e206 * _e207)) / _e210);
    let _e212 = glazed;
    let _e213 = g3_;
    let _e215 = uniforms.progress;
    glazed = mix(_e212, _e213, smoothstep(0.85f, 1f, _e215));
    let _e218 = a_1;
    let _e220 = la;
    param_39 = _e220;
    let _e221 = umber((&param_39));
    let _e222 = wash;
    col = mix(_e218.xyz, _e221, vec3(_e222));
    let _e225 = col;
    let _e226 = under;
    let _e227 = tone;
    col = mix(_e225, _e226, vec3(_e227));
    let _e230 = col;
    let _e231 = b;
    let _e233 = glazed;
    col = mix(_e230, _e231.xyz, vec3(_e233));
    let _e236 = col;
    let _e238 = a_1[3u];
    let _e240 = b[3u];
    let _e241 = tone;
    return vec4<f32>(_e236.x, _e236.y, _e236.z, mix(_e238, _e240, _e241));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.warmth = params.warmth;
    uniforms.brushiness = params.brushiness;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
