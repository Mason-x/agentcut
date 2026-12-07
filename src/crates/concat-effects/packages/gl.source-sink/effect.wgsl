// Adapted from gl-transitions@3.7.0 (SourceSink)
struct Params {
    source_x: f32,
    source_y: f32,
    sink_x: f32,
    sink_y: f32,
    flow: f32,
    swirl: f32,
    shading: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    source: vec2<f32>,
    sink: vec2<f32>,
    flow: f32,
    swirl: f32,
    shading: f32,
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

fn mirrorUv(uv_2: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e37 = (*uv_2);
    let _e38 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e37 - (floor((_e37 / _e38)) * _e38)))));
}

fn cdiv(a: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e39 = (*a)[0u];
    let _e41 = (*b)[0u];
    let _e44 = (*a)[1u];
    let _e46 = (*b)[1u];
    let _e50 = (*a)[1u];
    let _e52 = (*b)[0u];
    let _e55 = (*a)[0u];
    let _e57 = (*b)[1u];
    let _e61 = (*b);
    let _e62 = (*b);
    return (vec2<f32>(((_e39 * _e41) + (_e44 * _e46)), ((_e50 * _e52) - (_e55 * _e57))) / vec2(max(dot(_e61, _e62), 0.000000000001f)));
}

fn cmul(a_1: ptr<function, vec2<f32>>, b_1: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e39 = (*a_1)[0u];
    let _e41 = (*b_1)[0u];
    let _e44 = (*a_1)[1u];
    let _e46 = (*b_1)[1u];
    let _e50 = (*a_1)[0u];
    let _e52 = (*b_1)[1u];
    let _e55 = (*a_1)[1u];
    let _e57 = (*b_1)[0u];
    return vec2<f32>(((_e39 * _e41) - (_e44 * _e46)), ((_e50 * _e52) + (_e55 * _e57)));
}

fn unflow(w: ptr<function, vec2<f32>>, A: ptr<function, vec2<f32>>, B: ptr<function, vec2<f32>>, asp: ptr<function, vec2<f32>>, s: ptr<function, f32>, a_2: ptr<function, f32>) -> vec2<f32> {
    var v: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<f32>;
    var param_5: vec2<f32>;
    var param_6: vec2<f32>;

    let _e50 = (*s);
    let _e52 = (*a_2);
    let _e54 = (*a_2);
    let _e58 = (*w);
    param = _e58;
    param_1 = (vec2<f32>(cos(_e52), sin(_e54)) * exp(_e50));
    let _e59 = cmul((&param), (&param_1));
    v = _e59;
    let _e60 = (*A);
    let _e61 = (*B);
    param_2 = _e61;
    let _e62 = v;
    param_3 = _e62;
    let _e63 = cmul((&param_2), (&param_3));
    let _e65 = v;
    param_4 = (_e60 - _e63);
    param_5 = (vec2<f32>(1f, 0f) - _e65);
    let _e67 = cdiv((&param_4), (&param_5));
    let _e68 = (*asp);
    param_6 = ((_e67 / _e68) + vec2(0.5f));
    let _e72 = mirrorUv((&param_6));
    return _e72;
}

fn gl_transition(uv_3: ptr<function, vec2<f32>>) -> vec4<f32> {
    var t: f32;
    var asp_1: vec2<f32>;
    var A_1: vec2<f32>;
    var B_1: vec2<f32>;
    var ab: f32;
    var z: vec2<f32>;
    var w_1: vec2<f32>;
    var param_7: vec2<f32>;
    var param_8: vec2<f32>;
    var e: f32;
    var h: f32;
    var a_3: f32;
    var from_: vec4<f32>;
    var param_9: vec2<f32>;
    var param_10: vec2<f32>;
    var param_11: vec2<f32>;
    var param_12: vec2<f32>;
    var param_13: f32;
    var param_14: f32;
    var param_15: vec2<f32>;
    var to: vec4<f32>;
    var param_16: vec2<f32>;
    var param_17: vec2<f32>;
    var param_18: vec2<f32>;
    var param_19: vec2<f32>;
    var param_20: f32;
    var param_21: f32;
    var param_22: vec2<f32>;
    var p0_: f32;
    var p1_: f32;
    var q: f32;
    var za: vec2<f32>;
    var zb: vec2<f32>;
    var d: f32;
    var radius: f32;
    var rim: f32;
    var m: f32;
    var env: f32;

    let _e76 = uniforms.progress;
    t = _e76;
    let _e78 = uniforms.ratio;
    asp_1 = vec2<f32>(_e78, 1f);
    let _e81 = uniforms.source;
    let _e84 = asp_1;
    A_1 = ((_e81 - vec2(0.5f)) * _e84);
    let _e87 = uniforms.sink;
    let _e90 = asp_1;
    B_1 = ((_e87 - vec2(0.5f)) * _e90);
    let _e92 = B_1;
    let _e93 = A_1;
    if (length((_e92 - _e93)) < 0.01f) {
        let _e97 = A_1;
        B_1 = (_e97 + vec2<f32>(0.01f, 0f));
    }
    let _e99 = B_1;
    let _e100 = A_1;
    ab = length((_e99 - _e100));
    let _e103 = (*uv_3);
    let _e106 = asp_1;
    z = ((_e103 - vec2(0.5f)) * _e106);
    let _e108 = z;
    let _e109 = A_1;
    let _e111 = z;
    let _e112 = B_1;
    param_7 = (_e108 - _e109);
    param_8 = (_e111 - _e112);
    let _e114 = cdiv((&param_7), (&param_8));
    w_1 = _e114;
    let _e115 = t;
    let _e116 = t;
    let _e118 = t;
    e = ((_e115 * _e116) * (3f - (2f * _e118)));
    let _e123 = w_1[0u];
    let _e125 = w_1;
    let _e126 = w_1;
    h = (0.5f - ((0.5f * _e123) * inverseSqrt(max(dot(_e125, _e126), 0.000000000001f))));
    let _e133 = uniforms.swirl;
    let _e135 = h;
    a_3 = (clamp(_e133, -2.5f, 2.5f) * _e135);
    let _e138 = uniforms.flow;
    let _e140 = h;
    let _e142 = e;
    let _e144 = a_3;
    let _e146 = e;
    let _e148 = w_1;
    param_9 = _e148;
    let _e149 = A_1;
    param_10 = _e149;
    let _e150 = B_1;
    param_11 = _e150;
    let _e151 = asp_1;
    param_12 = _e151;
    param_13 = ((-(_e138) * _e140) * _e142);
    param_14 = (-(_e144) * _e146);
    let _e152 = unflow((&param_9), (&param_10), (&param_11), (&param_12), (&param_13), (&param_14));
    param_15 = _e152;
    let _e153 = getFromColor((&param_15));
    from_ = _e153;
    let _e155 = uniforms.flow;
    let _e156 = h;
    let _e158 = e;
    let _e161 = a_3;
    let _e162 = e;
    let _e165 = w_1;
    param_16 = _e165;
    let _e166 = A_1;
    param_17 = _e166;
    let _e167 = B_1;
    param_18 = _e167;
    let _e168 = asp_1;
    param_19 = _e168;
    param_20 = ((_e155 * _e156) * (1f - _e158));
    param_21 = (_e161 * (1f - _e162));
    let _e169 = unflow((&param_16), (&param_17), (&param_18), (&param_19), (&param_20), (&param_21));
    param_22 = _e169;
    let _e170 = getToColor((&param_22));
    to = _e170;
    let _e171 = t;
    p0_ = pow(_e171, 3.6f);
    let _e173 = t;
    p1_ = pow((1f - _e173), 3.6f);
    let _e176 = p0_;
    let _e177 = p0_;
    let _e178 = p1_;
    q = (_e176 / (_e177 + _e178));
    let _e181 = z;
    let _e182 = A_1;
    za = (_e181 - _e182);
    let _e184 = z;
    let _e185 = B_1;
    zb = (_e184 - _e185);
    let _e187 = q;
    let _e189 = za;
    let _e190 = za;
    let _e193 = q;
    let _e194 = zb;
    let _e195 = zb;
    let _e199 = q;
    let _e202 = z;
    let _e204 = q;
    let _e206 = A_1;
    let _e209 = q;
    let _e210 = B_1;
    let _e214 = q;
    let _e215 = q;
    let _e219 = ab;
    d = ((((1f - _e187) * dot(_e189, _e190)) - (_e193 * dot(_e194, _e195))) / (length((((_e202 * (1f - (2f * _e199))) - (_e206 * (1f - _e204))) + (_e210 * _e209))) + (sqrt((_e214 * (1f - _e215))) * _e219)));
    let _e223 = q;
    let _e224 = q;
    let _e228 = ab;
    let _e230 = q;
    radius = ((sqrt((_e223 * (1f - _e224))) * _e228) / max(abs((1f - (2f * _e230))), 0.0001f));
    let _e236 = radius;
    rim = clamp((0.3f * _e236), 0.0001f, 0.07f);
    let _e239 = d;
    let _e240 = t;
    m = smoothstep(-0.003f, 0.003f, (_e239 + (0.003f * (1f - (2f * _e240)))));
    let _e247 = uniforms.shading;
    let _e249 = t;
    let _e251 = t;
    env = (((_e247 * 4f) * _e249) * (1f - _e251));
    let _e254 = env;
    let _e256 = d;
    let _e259 = rim;
    let _e264 = from_;
    let _e266 = (_e264.xyz * (1f - ((0.55f * _e254) * exp((-(max(_e256, 0f)) / _e259)))));
    from_[0u] = _e266.x;
    from_[1u] = _e266.y;
    from_[2u] = _e266.z;
    let _e273 = env;
    let _e275 = d;
    let _e277 = d;
    let _e279 = rim;
    let _e281 = rim;
    let _e286 = m;
    let _e289 = to;
    let _e292 = (_e289.xyz + vec3((((0.3f * _e273) * exp(((-(_e275) * _e277) / ((0.08f * _e279) * _e281)))) * (1f - _e286))));
    to[0u] = _e292.x;
    to[1u] = _e292.y;
    to[2u] = _e292.z;
    let _e299 = to;
    let _e300 = from_;
    let _e301 = m;
    return mix(_e299, _e300, vec4(_e301));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.source = vec2<f32>(params.source_x, params.source_y);
    uniforms.sink = vec2<f32>(params.sink_x, params.sink_y);
    uniforms.flow = params.flow;
    uniforms.swirl = params.swirl;
    uniforms.shading = params.shading;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
