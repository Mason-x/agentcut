// Adapted from gl-transitions@3.7.0 (ButterflyFlight)
struct Params {
    beats: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    beats: f32,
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

fn ellipse(p: ptr<function, vec2<f32>>, c: ptr<function, vec2<f32>>, r: ptr<function, vec2<f32>>, a: ptr<function, f32>) -> f32 {
    let _e64 = (*c);
    let _e65 = (*p);
    (*p) = (_e65 - _e64);
    let _e67 = (*a);
    let _e69 = (*a);
    let _e72 = (*a);
    let _e74 = (*a);
    let _e79 = (*p);
    (*p) = (mat2x2<f32>(vec2<f32>(cos(_e67), -(sin(_e69))), vec2<f32>(sin(_e72), cos(_e74))) * _e79);
    let _e81 = (*p);
    let _e82 = (*r);
    let _e87 = (*r)[0u];
    let _e89 = (*r)[1u];
    return ((length((_e81 / _e82)) - 1f) * min(_e87, _e89));
}

fn wing(v: ptr<function, vec2<f32>>, hw: ptr<function, f32>, h: ptr<function, f32>, m: ptr<function, f32>) -> f32 {
    var b: vec2<f32>;
    var rect: f32;
    var w: vec2<f32>;
    var fore: f32;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: f32;
    var hind: f32;
    var param_4: vec2<f32>;
    var param_5: vec2<f32>;
    var param_6: vec2<f32>;
    var param_7: f32;
    var body: f32;
    var param_8: vec2<f32>;
    var param_9: vec2<f32>;
    var param_10: vec2<f32>;
    var param_11: f32;

    let _e82 = (*v);
    let _e84 = (*hw);
    b = (abs(_e82) - vec2<f32>(_e84, 0.5f));
    let _e87 = b;
    let _e92 = b[0u];
    let _e94 = b[1u];
    rect = (length(max(_e87, vec2(0f))) + min(max(_e92, _e94), 0f));
    let _e98 = (*v);
    let _e99 = (*hw);
    let _e100 = (*h);
    w = (_e98 / vec2<f32>(_e99, _e100));
    let _e103 = w;
    param = _e103;
    param_1 = vec2<f32>(0.5f, 0.15f);
    param_2 = vec2<f32>(0.56f, 0.33f);
    param_3 = 0.45f;
    let _e104 = ellipse((&param), (&param_1), (&param_2), (&param_3));
    fore = _e104;
    let _e105 = w;
    param_4 = _e105;
    param_5 = vec2<f32>(0.36f, -0.2f);
    param_6 = vec2<f32>(0.4f, 0.28f);
    param_7 = -0.6f;
    let _e106 = ellipse((&param_4), (&param_5), (&param_6), (&param_7));
    hind = _e106;
    let _e107 = w;
    param_8 = _e107;
    param_9 = vec2<f32>(0f, -0.04f);
    param_10 = vec2<f32>(0.06f, 0.4f);
    param_11 = 0f;
    let _e108 = ellipse((&param_8), (&param_9), (&param_10), (&param_11));
    body = _e108;
    let _e109 = rect;
    let _e110 = fore;
    let _e111 = hind;
    let _e113 = body;
    let _e115 = (*hw);
    let _e116 = (*h);
    let _e119 = (*m);
    return mix(_e109, (min(min(_e110, _e111), _e113) * min(_e115, _e116)), _e119);
}

fn butterfly(p_1: ptr<function, vec2<f32>>, t: ptr<function, f32>, blur: ptr<function, f32>) -> vec4<f32> {
    var fly: f32;
    var S: f32;
    var c_1: vec2<f32>;
    var tilt: f32;
    var q: vec2<f32>;
    var amp: f32;
    var th: f32;
    var sn: f32;
    var cs: f32;
    var hw_1: f32;
    var h_1: f32;
    var f: f32;
    var X: f32;
    var d: f32;
    var y: f32;
    var m_1: f32;
    var sd: f32;
    var param_12: vec2<f32>;
    var param_13: f32;
    var param_14: f32;
    var param_15: f32;
    var px: f32;
    var cov: f32;
    var bd: f32;
    var param_16: vec2<f32>;
    var param_17: vec2<f32>;
    var param_18: vec2<f32>;
    var param_19: f32;
    var body_1: f32;

    let _e92 = (*t);
    fly = clamp(((_e92 - 0.08f) / 0.92f), 0f, 1f);
    let _e96 = fly;
    S = mix(1f, 0.15f, smoothstep(0f, 0.8f, _e96));
    let _e100 = uniforms.ratio;
    let _e104 = fly;
    let _e106 = fly;
    let _e109 = uniforms.beats;
    let _e111 = (*t);
    let _e115 = fly;
    let _e117 = fly;
    c_1 = (((vec2<f32>(((0.5f * _e100) + 0.2f), 0.66f) * _e104) * _e106) + vec2<f32>(0f, (((0.24f * sin(((3.1415927f * _e109) * _e111))) * _e115) * (1f - _e117))));
    let _e122 = fly;
    tilt = (-0.35f * _e122);
    let _e124 = tilt;
    let _e126 = tilt;
    let _e128 = tilt;
    let _e131 = tilt;
    let _e136 = (*p_1);
    let _e137 = c_1;
    let _e140 = S;
    q = ((mat2x2<f32>(vec2<f32>(cos(_e124), sin(_e126)), vec2<f32>(-(sin(_e128)), cos(_e131))) * (_e136 - _e137)) / vec2(_e140));
    let _e143 = (*t);
    let _e146 = (*t);
    amp = ((1.15f * smoothstep(0f, 0.25f, _e143)) * (1f - smoothstep(0.9f, 1f, _e146)));
    let _e150 = amp;
    let _e152 = uniforms.beats;
    let _e154 = (*t);
    th = (_e150 * (0.5f - (0.5f * cos(((6.2831855f * _e152) * _e154)))));
    let _e160 = th;
    sn = sin(_e160);
    let _e162 = th;
    cs = cos(_e162);
    let _e165 = uniforms.ratio;
    hw_1 = (0.5f * _e165);
    let _e167 = hw_1;
    h_1 = min(1f, (1.15f * _e167));
    let _e170 = hw_1;
    let _e171 = h_1;
    f = (2.5f * max(_e170, _e171));
    let _e175 = q[0u];
    X = abs(_e175);
    let _e177 = X;
    let _e178 = f;
    let _e180 = cs;
    let _e181 = f;
    let _e183 = X;
    let _e184 = sn;
    d = ((_e177 * _e178) / ((_e180 * _e181) + (_e183 * _e184)));
    let _e189 = q[1u];
    let _e190 = f;
    let _e191 = d;
    let _e192 = sn;
    let _e196 = f;
    y = ((_e189 * (_e190 - (_e191 * _e192))) / _e196);
    let _e198 = (*t);
    m_1 = smoothstep(0f, 0.12f, _e198);
    let _e200 = d;
    let _e201 = y;
    param_12 = vec2<f32>(_e200, _e201);
    let _e203 = hw_1;
    param_13 = _e203;
    let _e204 = h_1;
    param_14 = _e204;
    let _e205 = m_1;
    param_15 = _e205;
    let _e206 = wing((&param_12), (&param_13), (&param_14), (&param_15));
    sd = _e206;
    let _e207 = (*blur);
    let _e209 = S;
    let _e211 = (*t);
    px = ((((0.003f + _e207) / _e209) * smoothstep(0f, 0.04f, _e211)) + 0.0001f);
    let _e215 = sd;
    let _e217 = px;
    let _e220 = (*t);
    cov = clamp((((-(_e215) / _e217) + 1f) - (smoothstep(0f, 0.04f, _e220) * 0.5f)), 0f, 1f);
    let _e225 = hw_1;
    let _e227 = h_1;
    let _e230 = q;
    param_16 = _e230;
    param_17 = vec2<f32>(0f, -0.02f);
    param_18 = vec2<f32>((0.025f * _e225), (0.38f * _e227));
    param_19 = 0f;
    let _e231 = ellipse((&param_16), (&param_17), (&param_18), (&param_19));
    bd = _e231;
    let _e232 = m_1;
    let _e233 = px;
    let _e235 = px;
    let _e236 = bd;
    body_1 = (_e232 * (1f - smoothstep(-(_e233), _e235, _e236)));
    let _e241 = q[0u];
    let _e243 = d;
    let _e246 = uniforms.ratio;
    let _e249 = y;
    let _e251 = vec2<f32>((((sign(_e241) * _e243) / _e246) + 0.5f), (_e249 + 0.5f));
    let _e252 = cov;
    let _e253 = sn;
    let _e255 = body_1;
    return vec4<f32>(_e251.x, _e251.y, _e252, max((0.45f * _e253), _e255));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var t_1: f32;
    var p_2: vec2<f32>;
    var bf: vec4<f32>;
    var param_20: vec2<f32>;
    var param_21: f32;
    var param_22: f32;
    var shadowBf: vec4<f32>;
    var param_23: vec2<f32>;
    var param_24: f32;
    var param_25: f32;
    var b_1: vec4<f32>;
    var param_26: vec2<f32>;
    var a_1: vec4<f32>;
    var param_27: vec2<f32>;

    let _e76 = uniforms.progress;
    t_1 = _e76;
    let _e77 = (*uv_2);
    let _e81 = uniforms.ratio;
    p_2 = ((_e77 - vec2(0.5f)) * vec2<f32>(_e81, 1f));
    let _e84 = p_2;
    param_20 = _e84;
    let _e85 = t_1;
    param_21 = _e85;
    param_22 = 0f;
    let _e86 = butterfly((&param_20), (&param_21), (&param_22));
    bf = _e86;
    let _e87 = p_2;
    let _e88 = t_1;
    let _e92 = t_1;
    param_23 = (_e87 - (vec2<f32>(0.03f, -0.05f) * smoothstep(0f, 0.3f, _e88)));
    let _e95 = t_1;
    param_24 = _e95;
    param_25 = (0.02f * smoothstep(0f, 0.3f, _e92));
    let _e96 = butterfly((&param_23), (&param_24), (&param_25));
    shadowBf = _e96;
    let _e97 = (*uv_2);
    param_26 = _e97;
    let _e98 = getToColor((&param_26));
    b_1 = _e98;
    let _e100 = shadowBf[2u];
    let _e102 = t_1;
    let _e105 = t_1;
    let _e110 = b_1;
    let _e112 = (_e110.xyz * (1f - (((0.45f * _e100) * smoothstep(0f, 0.2f, _e102)) * (1f - smoothstep(0.85f, 1f, _e105)))));
    b_1[0u] = _e112.x;
    b_1[1u] = _e112.y;
    b_1[2u] = _e112.z;
    let _e119 = bf;
    param_27 = clamp(_e119.xy, vec2(0f), vec2(1f));
    let _e124 = getFromColor((&param_27));
    a_1 = _e124;
    let _e126 = bf[3u];
    let _e129 = a_1;
    let _e131 = (_e129.xyz * (1f - (0.8f * _e126)));
    a_1[0u] = _e131.x;
    a_1[1u] = _e131.y;
    a_1[2u] = _e131.z;
    let _e138 = b_1;
    let _e139 = a_1;
    let _e141 = bf[2u];
    return mix(_e138, _e139, vec4(_e141));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.beats = params.beats;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
