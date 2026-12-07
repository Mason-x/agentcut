// Adapted from gl-transitions@3.7.0 (Woodcut)
struct Params {
    carve_density: f32,
    ink_color: vec4<f32>,
    paper_color: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    carveDensity: f32,
    inkColor: vec4<f32>,
    paperColor: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn hash21(p: ptr<function, vec2<f32>>) -> f32 {
    let _e56 = (*p);
    (*p) = fract((_e56 * vec2<f32>(127.1f, 311.7f)));
    let _e59 = (*p);
    let _e60 = (*p);
    let _e64 = (*p);
    (*p) = (_e64 + vec2(dot(_e59, (_e60 + vec2(34.5f)))));
    let _e68 = (*p)[0u];
    let _e70 = (*p)[1u];
    return fract((_e68 * _e70));
}

fn valueNoise(p_1: ptr<function, vec2<f32>>) -> f32 {
    var i: vec2<f32>;
    var f: vec2<f32>;
    var a: f32;
    var param: vec2<f32>;
    var b: f32;
    var param_1: vec2<f32>;
    var c: f32;
    var param_2: vec2<f32>;
    var d: f32;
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
    let _e79 = hash21((&param));
    a = _e79;
    let _e80 = i;
    param_1 = (_e80 + vec2<f32>(1f, 0f));
    let _e82 = hash21((&param_1));
    b = _e82;
    let _e83 = i;
    param_2 = (_e83 + vec2<f32>(0f, 1f));
    let _e85 = hash21((&param_2));
    c = _e85;
    let _e86 = i;
    param_3 = (_e86 + vec2<f32>(1f, 1f));
    let _e88 = hash21((&param_3));
    d = _e88;
    let _e89 = a;
    let _e90 = b;
    let _e92 = f[0u];
    let _e94 = c;
    let _e95 = d;
    let _e97 = f[0u];
    let _e100 = f[1u];
    return mix(mix(_e89, _e90, _e92), mix(_e94, _e95, _e97), _e100);
}

fn gl_luma(c_1: ptr<function, vec3<f32>>) -> f32 {
    let _e56 = (*c_1);
    return dot(_e56, vec3<f32>(0.299f, 0.587f, 0.114f));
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
    var env: f32;
    var morph: f32;
    var cC: vec4<f32>;
    var param_4: vec2<f32>;
    var param_5: vec2<f32>;
    var eps: f32;
    var lC: f32;
    var param_6: vec3<f32>;
    var lR: f32;
    var param_7: vec2<f32>;
    var param_8: vec2<f32>;
    var param_9: vec3<f32>;
    var lU: f32;
    var param_10: vec2<f32>;
    var param_11: vec2<f32>;
    var param_12: vec3<f32>;
    var grad: vec2<f32>;
    var rawTan: vec2<f32>;
    var gLen: f32;
    var gradTan: vec2<f32>;
    var tangent: vec2<f32>;
    var normal: vec2<f32>;
    var p_2: vec2<f32>;
    var grain: f32;
    var param_13: vec2<f32>;
    var across: f32;
    var along: f32;
    var strokeWave: f32;
    var chiselDash: f32;
    var gouge: f32;
    var paperMask: f32;
    var contourInk: f32;
    var woodRgb: vec3<f32>;

    let _e90 = uniforms.progress;
    let _e93 = uniforms.progress;
    env = (smoothstep(0f, 0.3f, _e90) * smoothstep(1f, 0.7f, _e93));
    let _e97 = uniforms.progress;
    morph = smoothstep(0.24f, 0.76f, _e97);
    let _e99 = (*uv_2);
    param_4 = _e99;
    let _e100 = getFromColor((&param_4));
    let _e101 = (*uv_2);
    param_5 = _e101;
    let _e102 = getToColor((&param_5));
    let _e103 = morph;
    cC = mix(_e100, _e102, vec4(_e103));
    eps = 0.008f;
    let _e106 = cC;
    param_6 = _e106.xyz;
    let _e108 = gl_luma((&param_6));
    lC = _e108;
    let _e109 = (*uv_2);
    let _e110 = eps;
    param_7 = clamp((_e109 + vec2<f32>(_e110, 0f)), vec2(0f), vec2(1f));
    let _e116 = getFromColor((&param_7));
    let _e118 = (*uv_2);
    let _e119 = eps;
    param_8 = clamp((_e118 + vec2<f32>(_e119, 0f)), vec2(0f), vec2(1f));
    let _e125 = getToColor((&param_8));
    let _e127 = morph;
    param_9 = mix(_e116.xyz, _e125.xyz, vec3(_e127));
    let _e130 = gl_luma((&param_9));
    lR = _e130;
    let _e131 = (*uv_2);
    let _e132 = eps;
    param_10 = clamp((_e131 + vec2<f32>(0f, _e132)), vec2(0f), vec2(1f));
    let _e138 = getFromColor((&param_10));
    let _e140 = (*uv_2);
    let _e141 = eps;
    param_11 = clamp((_e140 + vec2<f32>(0f, _e141)), vec2(0f), vec2(1f));
    let _e147 = getToColor((&param_11));
    let _e149 = morph;
    param_12 = mix(_e138.xyz, _e147.xyz, vec3(_e149));
    let _e152 = gl_luma((&param_12));
    lU = _e152;
    let _e153 = lR;
    let _e154 = lC;
    let _e156 = lU;
    let _e157 = lC;
    grad = vec2<f32>((_e153 - _e154), (_e156 - _e157));
    let _e161 = grad[1u];
    let _e164 = grad[0u];
    rawTan = vec2<f32>(-(_e161), _e164);
    let _e166 = rawTan;
    gLen = length(_e166);
    let _e168 = rawTan;
    let _e169 = gLen;
    gradTan = (_e168 / vec2(max(_e169, 0.0001f)));
    let _e173 = gradTan;
    let _e174 = gLen;
    tangent = normalize(mix(vec2<f32>(0.866f, 0.5f), _e173, vec2(smoothstep(0.02f, 0.08f, _e174))));
    let _e180 = tangent[1u];
    let _e183 = tangent[0u];
    normal = vec2<f32>(-(_e180), _e183);
    let _e185 = (*uv_2);
    let _e187 = uniforms.ratio;
    p_2 = (_e185 * vec2<f32>(_e187, 1f));
    let _e190 = p_2;
    param_13 = (_e190 * 16f);
    let _e192 = valueNoise((&param_13));
    grain = _e192;
    let _e193 = p_2;
    let _e194 = normal;
    let _e197 = uniforms.carveDensity;
    across = (dot(_e193, _e194) * _e197);
    let _e199 = p_2;
    let _e200 = tangent;
    let _e203 = uniforms.carveDensity;
    along = ((dot(_e199, _e200) * _e203) * 0.16f);
    let _e206 = across;
    let _e207 = along;
    let _e209 = grain;
    strokeWave = (0.5f + (0.5f * sin((_e206 + (sin(((_e207 * 2.4f) + (_e209 * 3.8f))) * 0.65f)))));
    let _e218 = along;
    let _e220 = grain;
    chiselDash = (0.7f + (0.3f * sin(((_e218 * 3.6f) + (_e220 * 5.5f)))));
    let _e226 = strokeWave;
    let _e227 = chiselDash;
    gouge = (_e226 * _e227);
    let _e229 = lC;
    let _e232 = lC;
    let _e235 = gouge;
    paperMask = smoothstep((0.95f - (_e229 * 1.15f)), (1.1f - (_e232 * 1.15f)), _e235);
    let _e237 = grad;
    contourInk = smoothstep(0.05f, 0.2f, length(_e237));
    let _e240 = contourInk;
    let _e243 = paperMask;
    paperMask = (_e243 * (1f - (_e240 * 0.85f)));
    let _e246 = uniforms.inkColor;
    let _e249 = uniforms.paperColor;
    let _e251 = grain;
    let _e255 = paperMask;
    woodRgb = mix(_e246.xyz, (_e249.xyz * (0.96f + (0.06f * _e251))), vec3(_e255));
    let _e258 = cC;
    let _e260 = woodRgb;
    let _e261 = env;
    let _e263 = mix(_e258.xyz, _e260, vec3(_e261));
    let _e265 = cC[3u];
    return vec4<f32>(_e263.x, _e263.y, _e263.z, _e265);
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.carveDensity = params.carve_density;
    uniforms.inkColor = params.ink_color;
    uniforms.paperColor = params.paper_color;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
