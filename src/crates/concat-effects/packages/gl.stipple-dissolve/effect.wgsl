// Adapted from gl-transitions@3.7.0 (StippleDissolve)
struct Params {
    stipple_density: f32,
    ink_color: vec4<f32>,
    paper_color: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    stippleDensity: f32,
    inkColor: vec4<f32>,
    paperColor: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn hash21(p: ptr<function, vec2<f32>>) -> f32 {
    let _e59 = (*p);
    (*p) = fract((_e59 * vec2<f32>(123.34f, 456.21f)));
    let _e62 = (*p);
    let _e63 = (*p);
    let _e67 = (*p);
    (*p) = (_e67 + vec2(dot(_e62, (_e63 + vec2(45.32f)))));
    let _e71 = (*p)[0u];
    let _e73 = (*p)[1u];
    return fract((_e71 * _e73));
}

fn hash22(p_1: ptr<function, vec2<f32>>) -> vec2<f32> {
    var p3_: vec3<f32>;

    let _e60 = (*p_1);
    p3_ = fract((_e60.xyx * vec3<f32>(0.1031f, 0.103f, 0.0973f)));
    let _e64 = p3_;
    let _e65 = p3_;
    let _e70 = p3_;
    p3_ = (_e70 + vec3(dot(_e64, (_e65.yzx + vec3(33.33f)))));
    let _e73 = p3_;
    let _e75 = p3_;
    let _e78 = p3_;
    return fract(((_e73.xx + _e75.yz) * _e78.zy));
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
    var bell: f32;
    var scatterEnv: f32;
    var baseCol: vec4<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var grid: vec2<f32>;
    var p1_: vec2<f32>;
    var cell1_: vec2<f32>;
    var local1_: vec2<f32>;
    var h1_: vec2<f32>;
    var param_2: vec2<f32>;
    var center1_: vec2<f32>;
    var d1_: f32;
    var cellUv1_: vec2<f32>;
    var c1_: vec3<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<f32>;
    var dark1_: f32;
    var r1_: f32;
    var active1_: f32;
    var ink1_: f32;
    var p2_: vec2<f32>;
    var cell2_: vec2<f32>;
    var local2_: vec2<f32>;
    var h2_: vec2<f32>;
    var param_5: vec2<f32>;
    var center2_: vec2<f32>;
    var d2_: f32;
    var dark2_: f32;
    var r2_: f32;
    var active2_: f32;
    var ink2_: f32;
    var inkMask: f32;
    var paperGrain: f32;
    var param_6: vec2<f32>;
    var stippleRgb: vec3<f32>;

    let _e98 = uniforms.progress;
    let _e101 = uniforms.progress;
    env = (smoothstep(0f, 0.28f, _e98) * smoothstep(1f, 0.72f, _e101));
    let _e105 = uniforms.progress;
    morph = smoothstep(0.24f, 0.76f, _e105);
    let _e108 = uniforms.progress;
    let _e111 = uniforms.progress;
    bell = ((4f * _e108) * (1f - _e111));
    let _e114 = bell;
    let _e115 = bell;
    scatterEnv = (_e114 * _e115);
    let _e117 = (*uv_2);
    param = _e117;
    let _e118 = getFromColor((&param));
    let _e119 = (*uv_2);
    param_1 = _e119;
    let _e120 = getToColor((&param_1));
    let _e121 = morph;
    baseCol = mix(_e118, _e120, vec4(_e121));
    let _e125 = uniforms.stippleDensity;
    let _e127 = uniforms.ratio;
    let _e130 = uniforms.stippleDensity;
    grid = vec2<f32>((_e125 * _e127), _e130);
    let _e132 = (*uv_2);
    let _e133 = grid;
    p1_ = (_e132 * _e133);
    let _e135 = p1_;
    cell1_ = floor(_e135);
    let _e137 = p1_;
    local1_ = fract(_e137);
    let _e139 = cell1_;
    param_2 = _e139;
    let _e140 = hash22((&param_2));
    h1_ = _e140;
    let _e141 = h1_;
    let _e145 = h1_;
    let _e149 = scatterEnv;
    center1_ = ((vec2(0.22f) + (_e141 * 0.56f)) + (((_e145 - vec2(0.5f)) * 0.72f) * _e149));
    let _e152 = local1_;
    let _e153 = center1_;
    d1_ = length((_e152 - _e153));
    let _e156 = cell1_;
    let _e159 = grid;
    cellUv1_ = clamp(((_e156 + vec2(0.5f)) / _e159), vec2(0f), vec2(1f));
    let _e164 = cellUv1_;
    param_3 = _e164;
    let _e165 = getFromColor((&param_3));
    let _e167 = cellUv1_;
    param_4 = _e167;
    let _e168 = getToColor((&param_4));
    let _e170 = morph;
    c1_ = mix(_e165.xyz, _e168.xyz, vec3(_e170));
    let _e173 = c1_;
    dark1_ = (1f - dot(_e173, vec3<f32>(0.299f, 0.587f, 0.114f)));
    let _e176 = dark1_;
    r1_ = mix(0f, 0.44f, smoothstep(0.06f, 0.92f, _e176));
    let _e180 = h1_[0u];
    let _e183 = h1_[1u];
    let _e187 = dark1_;
    active1_ = step(fract(((_e180 * 19.3f) + (_e183 * 7.1f))), (_e187 * 1.15f));
    let _e190 = r1_;
    let _e192 = r1_;
    let _e194 = d1_;
    let _e196 = active1_;
    ink1_ = (smoothstep((_e190 + 0.08f), (_e192 - 0.04f), _e194) * _e196);
    let _e198 = (*uv_2);
    let _e199 = grid;
    p2_ = (((_e198 * _e199) * 0.66f) + vec2<f32>(13.7f, 29.1f));
    let _e203 = p2_;
    cell2_ = floor(_e203);
    let _e205 = p2_;
    local2_ = fract(_e205);
    let _e207 = cell2_;
    param_5 = (_e207 + vec2(41f));
    let _e210 = hash22((&param_5));
    h2_ = _e210;
    let _e211 = h2_;
    let _e215 = h2_;
    let _e219 = scatterEnv;
    center2_ = ((vec2(0.24f) + (_e211 * 0.52f)) - (((_e215 - vec2(0.5f)) * 0.62f) * _e219));
    let _e222 = local2_;
    let _e223 = center2_;
    d2_ = length((_e222 - _e223));
    let _e226 = baseCol;
    dark2_ = (1f - dot(_e226.xyz, vec3<f32>(0.299f, 0.587f, 0.114f)));
    let _e230 = dark2_;
    r2_ = mix(0f, 0.4f, smoothstep(0.24f, 0.95f, _e230));
    let _e234 = h2_[0u];
    let _e237 = h2_[1u];
    let _e241 = dark2_;
    active2_ = step(fract(((_e234 * 11.7f) + (_e237 * 23.3f))), (_e241 * 0.95f));
    let _e244 = r2_;
    let _e246 = r2_;
    let _e248 = d2_;
    let _e250 = active2_;
    ink2_ = (smoothstep((_e244 + 0.08f), (_e246 - 0.04f), _e248) * _e250);
    let _e252 = ink1_;
    let _e253 = ink2_;
    inkMask = clamp(max(_e252, _e253), 0f, 1f);
    let _e256 = (*uv_2);
    param_6 = floor((_e256 * 280f));
    let _e259 = hash21((&param_6));
    paperGrain = (0.97f + (0.04f * _e259));
    let _e263 = uniforms.paperColor;
    let _e265 = paperGrain;
    let _e268 = uniforms.inkColor;
    let _e270 = inkMask;
    stippleRgb = mix((_e263.xyz * _e265), _e268.xyz, vec3(_e270));
    let _e273 = baseCol;
    let _e275 = stippleRgb;
    let _e276 = env;
    let _e278 = mix(_e273.xyz, _e275, vec3(_e276));
    let _e280 = baseCol[3u];
    return vec4<f32>(_e278.x, _e278.y, _e278.z, _e280);
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.stippleDensity = params.stipple_density;
    uniforms.inkColor = params.ink_color;
    uniforms.paperColor = params.paper_color;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
