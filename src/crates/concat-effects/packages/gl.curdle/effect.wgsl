// Adapted from gl-transitions@3.7.0 (Curdle)
struct Params {
    size: f32,
    whey: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    size: f32,
    whey: vec4<f32>,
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
    var q: vec3<f32>;

    let _e39 = (*p);
    q = fract((_e39.xyx * 0.1031f));
    let _e43 = q;
    let _e44 = q;
    let _e49 = q;
    q = (_e49 + vec3(dot(_e43, (_e44.yzx + vec3(33.33f)))));
    let _e53 = q[0u];
    let _e55 = q[1u];
    let _e58 = q[2u];
    return fract(((_e53 + _e55) * _e58));
}

fn noise(p_1: ptr<function, vec2<f32>>) -> f32 {
    var i: vec2<f32>;
    var f: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;

    let _e44 = (*p_1);
    i = floor(_e44);
    let _e46 = (*p_1);
    f = fract(_e46);
    let _e48 = f;
    let _e49 = f;
    let _e51 = f;
    f = ((_e48 * _e49) * (vec2(3f) - (_e51 * 2f)));
    let _e56 = i;
    param = _e56;
    let _e57 = gl_hash((&param));
    let _e58 = i;
    param_1 = (_e58 + vec2<f32>(1f, 0f));
    let _e60 = gl_hash((&param_1));
    let _e62 = f[0u];
    let _e64 = i;
    param_2 = (_e64 + vec2<f32>(0f, 1f));
    let _e66 = gl_hash((&param_2));
    let _e67 = i;
    param_3 = (_e67 + vec2(1f));
    let _e70 = gl_hash((&param_3));
    let _e72 = f[0u];
    let _e75 = f[1u];
    return mix(mix(_e57, _e60, _e62), mix(_e66, _e70, _e72), _e75);
}

fn field(p_2: ptr<function, vec2<f32>>) -> f32 {
    var param_4: vec2<f32>;
    var param_5: vec2<f32>;

    let _e40 = (*p_2);
    param_4 = _e40;
    let _e41 = noise((&param_4));
    let _e43 = (*p_2);
    param_5 = ((_e43 * 2.7f) + vec2(5.2f));
    let _e47 = noise((&param_5));
    return ((0.85f * _e41) + (0.15f * _e47));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var t: f32;
    var p_3: vec2<f32>;
    var n: f32;
    var param_6: vec2<f32>;
    var e: vec2<f32>;
    var g: vec2<f32>;
    var param_7: vec2<f32>;
    var param_8: vec2<f32>;
    var x: f32;
    var th: f32;
    var curd: f32;
    var q_1: vec2<f32>;
    var a: vec4<f32>;
    var param_9: vec2<f32>;
    var b: vec4<f32>;
    var param_10: vec2<f32>;

    let _e55 = uniforms.progress;
    t = _e55;
    let _e57 = (*uv_2)[0u];
    let _e59 = uniforms.ratio;
    let _e62 = (*uv_2)[1u];
    let _e65 = uniforms.size;
    p_3 = (vec2<f32>((_e57 * _e59), _e62) * _e65);
    let _e67 = p_3;
    param_6 = _e67;
    let _e68 = field((&param_6));
    n = _e68;
    e = vec2<f32>(0.02f, 0f);
    let _e69 = p_3;
    let _e70 = e;
    param_7 = (_e69 + _e70);
    let _e72 = field((&param_7));
    let _e73 = n;
    let _e75 = p_3;
    let _e76 = e;
    param_8 = (_e75 + _e76.yx);
    let _e79 = field((&param_8));
    let _e80 = n;
    let _e84 = e[0u];
    g = (vec2<f32>((_e72 - _e73), (_e79 - _e80)) / vec2(_e84));
    let _e87 = t;
    x = ((2f * _e87) - 1f);
    let _e90 = x;
    let _e92 = x;
    let _e94 = x;
    let _e96 = x;
    th = (0.5f + (0.58f * ((0.35f * _e90) + (((0.65f * _e92) * _e94) * _e96))));
    let _e101 = th;
    let _e103 = th;
    let _e105 = n;
    curd = smoothstep((_e101 - 0.02f), (_e103 + 0.02f), _e105);
    let _e107 = (*uv_2);
    let _e108 = g;
    let _e110 = uniforms.size;
    let _e114 = uniforms.ratio;
    let _e119 = t;
    let _e122 = th;
    q_1 = (_e107 - (((((_e108 / vec2(_e110)) * vec2<f32>((1f / _e114), 1f)) * 0.1f) * smoothstep(0f, 1f, _e119)) * (1f + (3f * max(0f, (_e122 - 0.3f))))));
    let _e129 = q_1;
    param_9 = _e129;
    let _e130 = getFromColor((&param_9));
    a = _e130;
    let _e131 = t;
    let _e133 = th;
    let _e135 = th;
    let _e137 = n;
    let _e142 = a;
    let _e144 = (_e142.xyz * (1f + ((0.25f * _e131) * (1f - smoothstep((_e133 + 0.01f), (_e135 + 0.12f), _e137)))));
    a[0u] = _e144.x;
    a[1u] = _e144.y;
    a[2u] = _e144.z;
    let _e151 = (*uv_2);
    param_10 = _e151;
    let _e152 = getToColor((&param_10));
    b = _e152;
    let _e153 = b;
    let _e156 = uniforms.whey;
    let _e160 = uniforms.whey[3u];
    let _e161 = t;
    let _e164 = t;
    let _e168 = mix(_e153.xyz, _e156.xyz, vec3(((_e160 * (1f - _e161)) * (1f - _e164))));
    b[0u] = _e168.x;
    b[1u] = _e168.y;
    b[2u] = _e168.z;
    let _e175 = b;
    let _e176 = a;
    let _e180 = curd;
    return mix(_e175, clamp(_e176, vec4(0f), vec4(1f)), vec4(_e180));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.size = params.size;
    uniforms.whey = params.whey;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
