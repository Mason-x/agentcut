// Adapted from gl-transitions@3.7.0 (Blueprint)
struct Params {
    line_width: f32,
    grid: f32,
    paper: vec4<f32>,
    ink: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    lineWidth: f32,
    grid: f32,
    paper: vec4<f32>,
    ink: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn gl_luma(c: ptr<function, vec4<f32>>) -> f32 {
    let _e48 = (*c);
    return dot(_e48.xyz, vec3<f32>(0.299f, 0.587f, 0.114f));
}

fn edge(xp: ptr<function, vec4<f32>>, xm: ptr<function, vec4<f32>>, yp: ptr<function, vec4<f32>>, ym: ptr<function, vec4<f32>>) -> f32 {
    var param: vec4<f32>;
    var param_1: vec4<f32>;
    var param_2: vec4<f32>;
    var param_3: vec4<f32>;

    let _e55 = (*xp);
    param = _e55;
    let _e56 = gl_luma((&param));
    let _e57 = (*xm);
    param_1 = _e57;
    let _e58 = gl_luma((&param_1));
    let _e60 = (*yp);
    param_2 = _e60;
    let _e61 = gl_luma((&param_2));
    let _e62 = (*ym);
    param_3 = _e62;
    let _e63 = gl_luma((&param_3));
    return smoothstep(0.05f, 0.18f, length(vec2<f32>((_e56 - _e58), (_e61 - _e63))));
}

fn gl_hash(p: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e49 = (*p);
    p3_ = fract((_e49.xyx * 0.1031f));
    let _e53 = p3_;
    let _e54 = p3_;
    let _e59 = p3_;
    p3_ = (_e59 + vec3(dot(_e53, (_e54.yzx + vec3(33.33f)))));
    let _e63 = p3_[0u];
    let _e65 = p3_[1u];
    let _e68 = p3_[2u];
    return fract(((_e63 + _e65) * _e68));
}

fn noise(p_1: ptr<function, vec2<f32>>) -> f32 {
    var i: vec2<f32>;
    var f: vec2<f32>;
    var param_4: vec2<f32>;
    var param_5: vec2<f32>;
    var param_6: vec2<f32>;
    var param_7: vec2<f32>;

    let _e54 = (*p_1);
    i = floor(_e54);
    let _e56 = (*p_1);
    let _e57 = i;
    f = (_e56 - _e57);
    let _e59 = f;
    let _e60 = f;
    let _e62 = f;
    f = ((_e59 * _e60) * (vec2(3f) - (_e62 * 2f)));
    let _e67 = i;
    param_4 = _e67;
    let _e68 = gl_hash((&param_4));
    let _e69 = i;
    param_5 = (_e69 + vec2<f32>(1f, 0f));
    let _e71 = gl_hash((&param_5));
    let _e73 = f[0u];
    let _e75 = i;
    param_6 = (_e75 + vec2<f32>(0f, 1f));
    let _e77 = gl_hash((&param_6));
    let _e78 = i;
    param_7 = (_e78 + vec2(1f));
    let _e81 = gl_hash((&param_7));
    let _e83 = f[0u];
    let _e86 = f[1u];
    return mix(mix(_e68, _e71, _e73), mix(_e77, _e81, _e83), _e86);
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
    var p_2: f32;
    var q: vec2<f32>;
    var e: vec2<f32>;
    var a: vec4<f32>;
    var param_8: vec2<f32>;
    var b: vec4<f32>;
    var param_9: vec2<f32>;
    var n: f32;
    var param_10: vec2<f32>;
    var param_11: vec2<f32>;
    var erase: f32;
    var draw: f32;
    var ex: vec2<f32>;
    var ey: vec2<f32>;
    var lineA: f32;
    var param_12: vec2<f32>;
    var param_13: vec2<f32>;
    var param_14: vec2<f32>;
    var param_15: vec2<f32>;
    var param_16: vec4<f32>;
    var param_17: vec4<f32>;
    var param_18: vec4<f32>;
    var param_19: vec4<f32>;
    var lineB: f32;
    var param_20: vec2<f32>;
    var param_21: vec2<f32>;
    var param_22: vec2<f32>;
    var param_23: vec2<f32>;
    var param_24: vec4<f32>;
    var param_25: vec4<f32>;
    var param_26: vec4<f32>;
    var param_27: vec4<f32>;
    var lines: f32;
    var g: vec2<f32>;
    var gridLine: f32;
    var tone: f32;
    var param_28: vec4<f32>;
    var param_29: vec4<f32>;
    var bp: vec4<f32>;
    var inA: f32;
    var outB: f32;

    let _e90 = uniforms.progress;
    p_2 = _e90;
    let _e91 = (*uv_2);
    let _e93 = uniforms.ratio;
    q = (_e91 * vec2<f32>(_e93, 1f));
    let _e97 = uniforms.ratio;
    let _e101 = uniforms.lineWidth;
    e = (vec2<f32>((0.0025f / _e97), 0.0025f) * _e101);
    let _e103 = (*uv_2);
    param_8 = _e103;
    let _e104 = getFromColor((&param_8));
    a = _e104;
    let _e105 = (*uv_2);
    param_9 = _e105;
    let _e106 = getToColor((&param_9));
    b = _e106;
    let _e107 = q;
    param_10 = (_e107 * 6f);
    let _e109 = noise((&param_10));
    let _e111 = q;
    param_11 = (_e111 * 23f);
    let _e113 = noise((&param_11));
    n = ((_e109 * 0.8f) + (0.2f * _e113));
    let _e116 = n;
    let _e117 = p_2;
    erase = smoothstep(0f, 0.08f, ((_e116 - ((_e117 - 0.3f) * 4f)) + 0.2f));
    let _e123 = p_2;
    let _e126 = n;
    draw = smoothstep(0f, 0.08f, ((((_e123 - 0.35f) * 4f) - _e126) + 0.2f));
    let _e131 = e[0u];
    ex = vec2<f32>(_e131, 0f);
    let _e134 = e[1u];
    ey = vec2<f32>(0f, _e134);
    let _e136 = (*uv_2);
    let _e137 = ex;
    param_12 = (_e136 + _e137);
    let _e139 = getFromColor((&param_12));
    let _e140 = (*uv_2);
    let _e141 = ex;
    param_13 = (_e140 - _e141);
    let _e143 = getFromColor((&param_13));
    let _e144 = (*uv_2);
    let _e145 = ey;
    param_14 = (_e144 + _e145);
    let _e147 = getFromColor((&param_14));
    let _e148 = (*uv_2);
    let _e149 = ey;
    param_15 = (_e148 - _e149);
    let _e151 = getFromColor((&param_15));
    param_16 = _e139;
    param_17 = _e143;
    param_18 = _e147;
    param_19 = _e151;
    let _e152 = edge((&param_16), (&param_17), (&param_18), (&param_19));
    lineA = _e152;
    let _e153 = (*uv_2);
    let _e154 = ex;
    param_20 = (_e153 + _e154);
    let _e156 = getToColor((&param_20));
    let _e157 = (*uv_2);
    let _e158 = ex;
    param_21 = (_e157 - _e158);
    let _e160 = getToColor((&param_21));
    let _e161 = (*uv_2);
    let _e162 = ey;
    param_22 = (_e161 + _e162);
    let _e164 = getToColor((&param_22));
    let _e165 = (*uv_2);
    let _e166 = ey;
    param_23 = (_e165 - _e166);
    let _e168 = getToColor((&param_23));
    param_24 = _e156;
    param_25 = _e160;
    param_26 = _e164;
    param_27 = _e168;
    let _e169 = edge((&param_24), (&param_25), (&param_26), (&param_27));
    lineB = _e169;
    let _e170 = lineA;
    let _e171 = erase;
    let _e173 = lineB;
    let _e174 = draw;
    lines = max((_e170 * _e171), (_e173 * _e174));
    let _e177 = q;
    g = abs((fract((_e177 * 16f)) - vec2(0.5f)));
    let _e184 = g[0u];
    let _e186 = g[1u];
    let _e190 = uniforms.grid;
    gridLine = (smoothstep(0.44f, 0.48f, max(_e184, _e186)) * _e190);
    let _e192 = a;
    param_28 = _e192;
    let _e193 = gl_luma((&param_28));
    let _e194 = b;
    param_29 = _e194;
    let _e195 = gl_luma((&param_29));
    let _e196 = p_2;
    tone = mix(_e193, _e195, smoothstep(0.35f, 0.65f, _e196));
    let _e200 = uniforms.paper;
    let _e202 = tone;
    let _e205 = (_e200.xyz * (0.8f + (0.35f * _e202)));
    let _e208 = uniforms.paper[3u];
    bp = vec4<f32>(_e205.x, _e205.y, _e205.z, _e208);
    let _e213 = gridLine;
    let _e216 = bp;
    let _e218 = (_e216.xyz * (1f - (0.6f * _e213)));
    bp[0u] = _e218.x;
    bp[1u] = _e218.y;
    bp[2u] = _e218.z;
    let _e225 = bp;
    let _e227 = uniforms.ink;
    let _e228 = lines;
    let _e231 = uniforms.ink[3u];
    bp = mix(_e225, _e227, vec4((_e228 * _e231)));
    let _e235 = p_2;
    inA = smoothstep(0f, 0.25f, _e235);
    let _e237 = p_2;
    outB = smoothstep(0.75f, 1f, _e237);
    let _e239 = a;
    let _e240 = bp;
    let _e241 = inA;
    let _e244 = b;
    let _e245 = outB;
    return mix(mix(_e239, _e240, vec4(_e241)), _e244, vec4(_e245));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.lineWidth = params.line_width;
    uniforms.grid = params.grid;
    uniforms.paper = params.paper;
    uniforms.ink = params.ink;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
