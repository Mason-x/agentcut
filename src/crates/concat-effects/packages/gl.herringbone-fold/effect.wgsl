// Adapted from gl-transitions@3.7.0 (HerringboneFold)
struct Params {
    rows: f32,
    shadow: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    rows: f32,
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

fn slope(x: ptr<function, f32>, e: ptr<function, f32>) -> f32 {
    var m: f32;
    var d: f32;

    let _e54 = (*x);
    m = (_e54 - (floor((_e54 / 2f)) * 2f));
    let _e59 = m;
    let _e60 = m;
    let _e64 = m;
    d = min(min(_e59, abs((_e60 - 1f))), (2f - _e64));
    let _e67 = m;
    let _e70 = (*e);
    let _e71 = d;
    return (select(-1f, 1f, (_e67 < 1f)) * smoothstep(0f, _e70, _e71));
}

fn tri(x_1: ptr<function, f32>) -> f32 {
    let _e51 = (*x_1);
    return (1f - abs(((_e51 - (floor((_e51 / 2f)) * 2f)) - 1f)));
}

fn unfold(P: ptr<function, vec2<f32>>, g: ptr<function, vec4<f32>>, frame: ptr<function, vec2<f32>>, b: ptr<function, f32>, c: ptr<function, f32>, n: ptr<function, f32>) -> vec4<f32> {
    var y: f32;
    var z: f32;
    var w: f32;
    var param: f32;
    var fp: vec2<f32>;
    var param_1: f32;
    var e_1: vec2<f32>;

    let _e64 = (*P)[1u];
    let _e66 = (*g)[3u];
    y = (_e64 / _e66);
    let _e69 = (*g)[2u];
    let _e70 = (*c);
    let _e72 = (*g)[0u];
    let _e74 = (*b);
    z = (_e69 - ((_e70 * _e72) / _e74));
    let _e78 = (*P)[0u];
    let _e79 = z;
    let _e83 = (*g)[2u];
    let _e84 = y;
    param = _e84;
    let _e85 = tri((&param));
    let _e89 = (*g)[0u];
    w = (((_e78 + (0.5f * _e79)) - (_e83 * _e85)) / _e89);
    let _e91 = w;
    let _e92 = (*b);
    let _e94 = (*c);
    let _e95 = y;
    param_1 = _e95;
    let _e96 = tri((&param_1));
    let _e99 = y;
    let _e100 = (*n);
    let _e103 = (*frame);
    fp = (vec2<f32>(((_e91 * _e92) + (_e94 * _e96)), (_e99 / _e100)) + (_e103 * 0.5f));
    let _e106 = fp;
    let _e107 = (*frame);
    let _e108 = fp;
    let _e112 = (*g)[0u];
    let _e113 = (*b);
    let _e115 = z;
    let _e116 = z;
    let _e119 = (*g)[3u];
    let _e121 = (*g)[3u];
    let _e128 = (*g)[3u];
    let _e129 = (*n);
    e_1 = (min(_e106, (_e107 - _e108)) * vec2<f32>(((_e112 / _e113) / sqrt((1f + ((_e115 * _e116) / (_e119 * _e121))))), (_e128 * _e129)));
    let _e133 = fp;
    let _e134 = (*frame);
    let _e135 = (_e133 / _e134);
    let _e137 = e_1[0u];
    let _e139 = e_1[1u];
    let _e141 = w;
    return vec4<f32>(_e135.x, _e135.y, min(_e137, _e139), _e141);
}

fn pleats(t: ptr<function, f32>, b_1: ptr<function, f32>, a: ptr<function, f32>) -> vec4<f32> {
    var V: f32;

    let _e54 = (*a);
    let _e56 = (*t);
    V = ((_e54 * 0.36235777f) / cos(_e56));
    let _e59 = (*b_1);
    let _e60 = (*t);
    let _e63 = (*b_1);
    let _e64 = (*t);
    let _e67 = V;
    let _e68 = (*a);
    let _e69 = (*a);
    let _e71 = V;
    let _e72 = V;
    return vec4<f32>((_e59 * cos(_e60)), (_e63 * sin(_e64)), _e67, sqrt(max(((_e68 * _e69) - (_e71 * _e72)), 0.000001f)));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var n_1: f32;
    var b_2: f32;
    var a_1: f32;
    var c_1: f32;
    var frame_1: vec2<f32>;
    var f: f32;
    var d_1: f32;
    var t_1: f32;
    var g_1: vec4<f32>;
    var param_2: f32;
    var param_3: f32;
    var param_4: f32;
    var P_1: vec2<f32>;
    var m_1: vec4<f32>;
    var param_5: vec2<f32>;
    var param_6: vec4<f32>;
    var param_7: vec2<f32>;
    var param_8: f32;
    var param_9: f32;
    var param_10: f32;
    var aa: f32;
    var cov: f32;
    var s1_: f32;
    var param_11: f32;
    var param_12: f32;
    var s2_: f32;
    var param_13: f32;
    var param_14: f32;
    var k: f32;
    var nrm: vec3<f32>;
    var lit: f32;
    var spec: f32;
    var valley: f32;
    var sheet: vec4<f32>;
    var param_15: vec2<f32>;
    var r: vec4<f32>;
    var param_16: vec2<f32>;
    var param_17: vec4<f32>;
    var param_18: vec2<f32>;
    var param_19: f32;
    var param_20: f32;
    var param_21: f32;
    var rim: f32;
    var edge: vec4<f32>;
    var param_22: vec2<f32>;
    var next: vec4<f32>;
    var param_23: vec2<f32>;
    var soft: f32;
    var sd: f32;
    var param_24: vec2<f32>;
    var param_25: vec4<f32>;
    var param_26: vec2<f32>;
    var param_27: f32;
    var param_28: f32;
    var param_29: f32;

    let _e107 = uniforms.rows;
    n_1 = max(_e107, 1f);
    let _e109 = n_1;
    b_2 = (0.65f / _e109);
    let _e111 = n_1;
    a_1 = (1f / (_e111 * 0.9320391f));
    let _e114 = a_1;
    c_1 = (_e114 * 0.36235777f);
    let _e117 = uniforms.ratio;
    frame_1 = vec2<f32>(_e117, 1f);
    let _e120 = uniforms.progress;
    f = smoothstep(0f, 0.7f, _e120);
    let _e123 = uniforms.progress;
    d_1 = smoothstep(0.5f, 1f, _e123);
    let _e125 = f;
    t_1 = ((_e125 * 1.2f) * 0.985f);
    let _e128 = t_1;
    param_2 = _e128;
    let _e129 = b_2;
    param_3 = _e129;
    let _e130 = a_1;
    param_4 = _e130;
    let _e131 = pleats((&param_2), (&param_3), (&param_4));
    g_1 = _e131;
    let _e132 = (*uv_2);
    let _e133 = frame_1;
    let _e135 = frame_1;
    let _e138 = d_1;
    let _e140 = d_1;
    let _e142 = d_1;
    let _e146 = d_1;
    P_1 = ((((_e132 * _e133) - (_e135 * 0.5f)) + vec2<f32>(0f, (((0.75f * _e138) * _e140) * _e142))) * (1f + (0.6f * _e146)));
    let _e150 = P_1;
    param_5 = _e150;
    let _e151 = g_1;
    param_6 = _e151;
    let _e152 = frame_1;
    param_7 = _e152;
    let _e153 = b_2;
    param_8 = _e153;
    let _e154 = c_1;
    param_9 = _e154;
    let _e155 = n_1;
    param_10 = _e155;
    let _e156 = unfold((&param_5), (&param_6), (&param_7), (&param_8), (&param_9), (&param_10));
    m_1 = _e156;
    let _e157 = d_1;
    aa = (0.0025f * (1f + (0.6f * _e157)));
    let _e162 = m_1[2u];
    let _e163 = f;
    let _e167 = aa;
    cov = clamp((0.5f + ((_e162 + (0.004f * (1f - _e163))) / _e167)), 0f, 1f);
    let _e172 = g_1[0u];
    let _e175 = m_1[3u];
    param_11 = _e175;
    param_12 = (0.003f / _e172);
    let _e176 = slope((&param_11), (&param_12));
    s1_ = _e176;
    let _e178 = P_1[1u];
    let _e180 = g_1[3u];
    let _e183 = g_1[3u];
    param_13 = (_e178 / _e180);
    param_14 = (0.003f / _e183);
    let _e185 = slope((&param_13), (&param_14));
    s2_ = _e185;
    let _e187 = g_1[1u];
    let _e189 = g_1[0u];
    k = (_e187 / _e189);
    let _e191 = k;
    let _e193 = s1_;
    let _e195 = k;
    let _e196 = s1_;
    let _e199 = g_1[2u];
    let _e201 = s2_;
    let _e204 = g_1[3u];
    nrm = normalize(vec3<f32>((-(_e191) * _e193), ((((_e195 * _e196) * _e199) * _e201) / _e204), 1f));
    let _e208 = nrm;
    lit = clamp((dot(_e208, vec3<f32>(-0.4f, 0.3f, 0.866f)) / 0.866f), 0f, 1.06f);
    let _e212 = nrm;
    spec = (pow(max(reflect(vec3<f32>(0.4f, -0.3f, -0.866f), _e212).z, 0f), 40f) - 0.003167493f);
    let _e219 = g_1[0u];
    let _e222 = m_1[3u];
    let _e223 = (_e222 + 1f);
    valley = (1f - smoothstep(0f, (0.004f / _e219), abs(((_e223 - (floor((_e223 / 2f)) * 2f)) - 1f))));
    let _e232 = m_1;
    param_15 = clamp(_e232.xy, vec2(0f), vec2(1f));
    let _e237 = getFromColor((&param_15));
    sheet = _e237;
    let _e238 = sheet;
    let _e240 = lit;
    let _e244 = t_1;
    let _e247 = valley;
    let _e251 = spec;
    let _e257 = min((((_e238.xyz * (0.3f + (0.7f * _e240))) * (1f - ((0.3f * sin(_e244)) * _e247))) + vec3((0.08f * max(_e251, 0f)))), vec3(1f));
    sheet[0u] = _e257.x;
    sheet[1u] = _e257.y;
    sheet[2u] = _e257.z;
    let _e264 = P_1;
    let _e265 = f;
    param_16 = (_e264 + vec2<f32>(0f, (0.005f * _e265)));
    let _e269 = g_1;
    param_17 = _e269;
    let _e270 = frame_1;
    param_18 = _e270;
    let _e271 = b_2;
    param_19 = _e271;
    let _e272 = c_1;
    param_20 = _e272;
    let _e273 = n_1;
    param_21 = _e273;
    let _e274 = unfold((&param_16), (&param_17), (&param_18), (&param_19), (&param_20), (&param_21));
    r = _e274;
    let _e276 = r[2u];
    let _e277 = aa;
    rim = clamp((0.5f + (_e276 / _e277)), 0f, 1f);
    let _e281 = r;
    param_22 = clamp(_e281.xy, vec2(0f), vec2(1f));
    let _e286 = getFromColor((&param_22));
    edge = _e286;
    let _e287 = edge;
    let _e289 = (_e287.xyz * 0.45f);
    edge[0u] = _e289.x;
    edge[1u] = _e289.y;
    edge[2u] = _e289.z;
    let _e296 = (*uv_2);
    param_23 = _e296;
    let _e297 = getToColor((&param_23));
    next = _e297;
    let _e298 = d_1;
    soft = (0.02f + (0.06f * _e298));
    let _e301 = P_1;
    let _e302 = f;
    let _e304 = d_1;
    param_24 = (_e301 - (vec2<f32>(0.02f, -0.04f) * ((0.3f + _e302) + (2f * _e304))));
    let _e309 = g_1;
    param_25 = _e309;
    let _e310 = frame_1;
    param_26 = _e310;
    let _e311 = b_2;
    param_27 = _e311;
    let _e312 = c_1;
    param_28 = _e312;
    let _e313 = n_1;
    param_29 = _e313;
    let _e314 = unfold((&param_24), (&param_25), (&param_26), (&param_27), (&param_28), (&param_29));
    sd = _e314.z;
    let _e317 = uniforms.shadow;
    let _e318 = d_1;
    let _e322 = soft;
    let _e324 = soft;
    let _e325 = sd;
    let _e328 = f;
    let _e332 = next;
    let _e334 = (_e332.xyz * (1f - (((_e317 * (1f - (0.5f * _e318))) * smoothstep(-(_e322), _e324, _e325)) * smoothstep(0f, 0.15f, _e328))));
    next[0u] = _e334.x;
    next[1u] = _e334.y;
    next[2u] = _e334.z;
    let _e341 = next;
    let _e342 = edge;
    let _e343 = rim;
    let _e346 = sheet;
    let _e347 = cov;
    return mix(mix(_e341, _e342, vec4(_e343)), _e346, vec4(_e347));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.rows = params.rows;
    uniforms.shadow = params.shadow;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
