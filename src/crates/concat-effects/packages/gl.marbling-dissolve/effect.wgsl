// Adapted from gl-transitions@3.7.0 (MarblingDissolve)
struct Params {
    tines: f32,
    pull: f32,
    bands: f32,
    veins: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    tines: f32,
    pull: f32,
    bands: f32,
    veins: f32,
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

fn mirror(v: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e40 = (*v);
    let _e41 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e40 - (floor((_e40 / _e41)) * _e41)))));
}

fn bandPhase(q: ptr<function, vec2<f32>>) -> f32 {
    let _e41 = (*q)[1u];
    let _e43 = uniforms.bands;
    let _e46 = (*q)[0u];
    let _e53 = (*q)[0u];
    let _e56 = (*q)[1u];
    return (((_e41 * _e43) + (0.35f * sin(((_e46 * 2.3f) + 1f)))) + (0.2f * sin(((_e53 * 5.1f) - (_e56 * 3f)))));
}

fn drag(t: ptr<function, f32>) -> f32 {
    var far: f32;

    far = 0.10714286f;
    let _e41 = (*t);
    let _e44 = far;
    let _e46 = far;
    return (((0.12f / (_e41 + 0.12f)) - _e44) / (1f - _e46));
}

fn unrake(p: ptr<function, vec2<f32>>, rake: ptr<function, f32>, comb: ptr<function, f32>) -> vec2<f32> {
    var c: f32;
    var t_1: f32;
    var param: f32;
    var s: f32;
    var k: f32;
    var u: f32;
    var side: f32;
    var param_1: f32;
    var param_2: f32;

    let _e52 = (*p)[1u];
    c = (_e52 * 9f);
    let _e54 = c;
    t_1 = fract(_e54);
    let _e56 = (*comb);
    let _e57 = t_1;
    let _e58 = t_1;
    param = (2f * min(_e57, (1f - _e58)));
    let _e62 = drag((&param));
    let _e65 = (*p)[0u];
    (*p)[0u] = (_e65 - (_e56 * _e62));
    let _e69 = uniforms.ratio;
    let _e72 = uniforms.tines;
    s = (max(_e69, 1f) / max(_e72, 1f));
    let _e76 = (*p)[0u];
    let _e78 = uniforms.ratio;
    let _e81 = s;
    k = ((_e76 - (0.5f * _e78)) / _e81);
    let _e83 = k;
    u = fract(_e83);
    let _e85 = k;
    let _e86 = floor(_e85);
    side = select(-1f, 1f, ((_e86 - (floor((_e86 / 2f)) * 2f)) < 0.5f));
    let _e93 = (*rake);
    let _e94 = side;
    let _e96 = u;
    param_1 = _e96;
    let _e97 = drag((&param_1));
    let _e98 = u;
    param_2 = (1f - _e98);
    let _e100 = drag((&param_2));
    let _e104 = (*p)[1u];
    (*p)[1u] = (_e104 - ((_e93 * _e94) * (_e97 - _e100)));
    let _e107 = (*p);
    return _e107;
}

fn ease(x: ptr<function, f32>) -> f32 {
    let _e40 = (*x);
    (*x) = clamp(_e40, 0f, 1f);
    let _e42 = (*x);
    let _e43 = (*x);
    let _e45 = (*x);
    return ((_e42 * _e43) * (3f - (2f * _e45)));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var rake_1: f32;
    var param_3: f32;
    var param_4: f32;
    var comb_1: f32;
    var param_5: f32;
    var param_6: f32;
    var p_1: vec2<f32>;
    var q_1: vec2<f32>;
    var param_7: vec2<f32>;
    var param_8: f32;
    var param_9: f32;
    var e: f32;
    var ph: f32;
    var param_10: vec2<f32>;
    var gx: f32;
    var param_11: vec2<f32>;
    var param_12: f32;
    var param_13: f32;
    var param_14: vec2<f32>;
    var gy: f32;
    var param_15: vec2<f32>;
    var param_16: f32;
    var param_17: f32;
    var param_18: vec2<f32>;
    var aa: f32;
    var cover: f32;
    var param_19: f32;
    var w: f32;
    var d: f32;
    var m: f32;
    var suv: vec2<f32>;
    var param_20: vec2<f32>;
    var col: vec4<f32>;
    var param_21: vec2<f32>;
    var param_22: vec2<f32>;
    var line: f32;
    var show: f32;

    let _e78 = uniforms.pull;
    let _e80 = uniforms.progress;
    param_3 = (_e80 / 0.35f);
    let _e82 = ease((&param_3));
    let _e85 = uniforms.progress;
    param_4 = ((1f - _e85) / 0.35f);
    let _e88 = ease((&param_4));
    rake_1 = ((_e78 * _e82) * _e88);
    let _e91 = uniforms.pull;
    let _e94 = uniforms.progress;
    param_5 = ((_e94 - 0.15f) / 0.3f);
    let _e97 = ease((&param_5));
    let _e100 = uniforms.progress;
    param_6 = ((0.85f - _e100) / 0.3f);
    let _e103 = ease((&param_6));
    comb_1 = (((0.6f * _e91) * _e97) * _e103);
    let _e106 = (*uv_2)[0u];
    let _e108 = uniforms.ratio;
    let _e111 = (*uv_2)[1u];
    p_1 = vec2<f32>((_e106 * _e108), _e111);
    let _e113 = p_1;
    param_7 = _e113;
    let _e114 = rake_1;
    param_8 = _e114;
    let _e115 = comb_1;
    param_9 = _e115;
    let _e116 = unrake((&param_7), (&param_8), (&param_9));
    q_1 = _e116;
    e = 0.001f;
    let _e117 = q_1;
    param_10 = _e117;
    let _e118 = bandPhase((&param_10));
    ph = _e118;
    let _e119 = p_1;
    let _e120 = e;
    param_11 = (_e119 + vec2<f32>(_e120, 0f));
    let _e123 = rake_1;
    param_12 = _e123;
    let _e124 = comb_1;
    param_13 = _e124;
    let _e125 = unrake((&param_11), (&param_12), (&param_13));
    param_14 = _e125;
    let _e126 = bandPhase((&param_14));
    let _e127 = ph;
    gx = (_e126 - _e127);
    let _e129 = p_1;
    let _e130 = e;
    param_15 = (_e129 + vec2<f32>(0f, _e130));
    let _e133 = rake_1;
    param_16 = _e133;
    let _e134 = comb_1;
    param_17 = _e134;
    let _e135 = unrake((&param_15), (&param_16), (&param_17));
    param_18 = _e135;
    let _e136 = bandPhase((&param_18));
    let _e137 = ph;
    gy = (_e136 - _e137);
    let _e139 = gx;
    let _e140 = gy;
    aa = max(length(vec2<f32>(_e139, _e140)), 0.002f);
    let _e145 = uniforms.progress;
    param_19 = ((_e145 - 0.08f) / 0.84f);
    let _e148 = ease((&param_19));
    cover = _e148;
    let _e149 = cover;
    let _e150 = aa;
    let _e154 = aa;
    w = ((_e149 * (0.5f + (2f * _e150))) - _e154);
    let _e156 = ph;
    d = abs((fract(_e156) - 0.5f));
    let _e160 = w;
    let _e161 = aa;
    let _e163 = w;
    let _e164 = aa;
    let _e166 = d;
    m = (1f - smoothstep((_e160 - _e161), (_e163 + _e164), _e166));
    let _e170 = q_1[0u];
    let _e172 = uniforms.ratio;
    let _e175 = q_1[1u];
    param_20 = vec2<f32>((_e170 / _e172), _e175);
    let _e177 = mirror((&param_20));
    suv = _e177;
    let _e178 = suv;
    param_21 = _e178;
    let _e179 = getFromColor((&param_21));
    let _e180 = suv;
    param_22 = _e180;
    let _e181 = getToColor((&param_22));
    let _e182 = m;
    col = mix(_e179, _e181, vec4(_e182));
    let _e185 = aa;
    let _e188 = d;
    let _e189 = w;
    line = (1f - smoothstep(0f, ((2.5f * _e185) + 0.02f), abs((_e188 - _e189))));
    let _e195 = uniforms.veins;
    let _e197 = cover;
    let _e199 = cover;
    show = (((_e195 * 4f) * _e197) * (1f - _e199));
    let _e202 = show;
    let _e204 = line;
    let _e207 = col;
    let _e209 = (_e207.xyz * (1f - ((0.6f * _e202) * _e204)));
    col[0u] = _e209.x;
    col[1u] = _e209.y;
    col[2u] = _e209.z;
    let _e216 = col;
    return _e216;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.tines = params.tines;
    uniforms.pull = params.pull;
    uniforms.bands = params.bands;
    uniforms.veins = params.veins;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
