// Adapted from gl-transitions@3.7.0 (SlitScan)
struct Params {
    ribbon_width: f32,
    slit_glow: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    ribbonWidth: f32,
    slitGlow: f32,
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

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var pad: f32;
    var slitX: f32;
    var trailX: f32;
    var inRibbon: f32;
    var aheadMask: f32;
    var behindMask: f32;
    var ribbonMask: f32;
    var scanWave: f32;
    var fromSampleX: f32;
    var toSampleX: f32;
    var fromCol: vec4<f32>;
    var param: vec2<f32>;
    var toCol: vec4<f32>;
    var param_1: vec2<f32>;
    var chromaShift: f32;
    var fromR: f32;
    var param_2: vec2<f32>;
    var fromB: f32;
    var param_3: vec2<f32>;
    var ribbonMix: f32;
    var ribbonCol: vec4<f32>;
    var result: vec4<f32>;
    var bDist: f32;
    var hDist: f32;
    var beam: f32;
    var halo: f32;
    var glowEnv: f32;
    var slitLight: vec3<f32>;

    pad = 0.06f;
    let _e64 = pad;
    let _e67 = uniforms.ribbonWidth;
    let _e69 = pad;
    let _e72 = uniforms.progress;
    slitX = mix(-(_e64), ((1f + _e67) + _e69), _e72);
    let _e74 = slitX;
    let _e76 = uniforms.ribbonWidth;
    trailX = (_e74 - _e76);
    let _e79 = (*uv_2)[0u];
    let _e80 = trailX;
    let _e83 = uniforms.ribbonWidth;
    inRibbon = clamp(((_e79 - _e80) / max(_e83, 0.001f)), 0f, 1f);
    let _e87 = slitX;
    let _e89 = slitX;
    let _e92 = (*uv_2)[0u];
    aheadMask = smoothstep((_e87 - 0.004f), (_e89 + 0.004f), _e92);
    let _e94 = trailX;
    let _e96 = trailX;
    let _e99 = (*uv_2)[0u];
    behindMask = smoothstep((_e94 + 0.004f), (_e96 - 0.004f), _e99);
    let _e101 = aheadMask;
    let _e103 = behindMask;
    ribbonMask = clamp(((1f - _e101) - _e103), 0f, 1f);
    let _e107 = (*uv_2)[1u];
    let _e110 = uniforms.progress;
    let _e115 = ribbonMask;
    scanWave = ((sin(((_e107 * 28f) + (_e110 * 10f))) * 0.004f) * _e115);
    let _e118 = (*uv_2)[0u];
    let _e119 = slitX;
    let _e120 = scanWave;
    let _e123 = ribbonMask;
    fromSampleX = mix(_e118, clamp((_e119 + _e120), 0f, 1f), (_e123 * 0.92f));
    let _e127 = (*uv_2)[0u];
    let _e128 = trailX;
    let _e129 = scanWave;
    let _e132 = ribbonMask;
    toSampleX = mix(_e127, clamp((_e128 - _e129), 0f, 1f), (_e132 * 0.85f));
    let _e135 = fromSampleX;
    let _e137 = (*uv_2)[1u];
    param = vec2<f32>(_e135, _e137);
    let _e139 = getFromColor((&param));
    fromCol = _e139;
    let _e140 = toSampleX;
    let _e142 = (*uv_2)[1u];
    param_1 = vec2<f32>(_e140, _e142);
    let _e144 = getToColor((&param_1));
    toCol = _e144;
    let _e145 = ribbonMask;
    let _e147 = inRibbon;
    chromaShift = ((0.006f * _e145) * sin((_e147 * 3.1415927f)));
    let _e151 = fromSampleX;
    let _e152 = chromaShift;
    let _e156 = (*uv_2)[1u];
    param_2 = vec2<f32>(clamp((_e151 + _e152), 0f, 1f), _e156);
    let _e158 = getFromColor((&param_2));
    fromR = _e158.x;
    let _e160 = fromSampleX;
    let _e161 = chromaShift;
    let _e165 = (*uv_2)[1u];
    param_3 = vec2<f32>(clamp((_e160 - _e161), 0f, 1f), _e165);
    let _e167 = getFromColor((&param_3));
    fromB = _e167.z;
    let _e170 = fromCol[0u];
    let _e171 = fromR;
    fromCol[0u] = mix(_e170, _e171, 0.65f);
    let _e175 = fromCol[2u];
    let _e176 = fromB;
    fromCol[2u] = mix(_e175, _e176, 0.65f);
    let _e179 = inRibbon;
    ribbonMix = smoothstep(0.72f, 0.12f, _e179);
    let _e181 = fromCol;
    let _e182 = toCol;
    let _e183 = ribbonMix;
    ribbonCol = mix(_e181, _e182, vec4(_e183));
    let _e186 = fromCol;
    let _e187 = aheadMask;
    let _e189 = toCol;
    let _e190 = behindMask;
    let _e193 = ribbonCol;
    let _e194 = ribbonMask;
    result = (((_e186 * _e187) + (_e189 * _e190)) + (_e193 * _e194));
    let _e198 = (*uv_2)[0u];
    let _e199 = slitX;
    bDist = ((_e198 - _e199) / 0.014f);
    let _e203 = (*uv_2)[0u];
    let _e204 = slitX;
    hDist = ((_e203 - _e204) / 0.055f);
    let _e207 = bDist;
    let _e209 = bDist;
    beam = exp((-(_e207) * _e209));
    let _e212 = hDist;
    let _e214 = hDist;
    halo = (exp((-(_e212) * _e214)) * 0.35f);
    let _e219 = uniforms.progress;
    let _e222 = uniforms.progress;
    glowEnv = (smoothstep(0f, 0.05f, _e219) * smoothstep(1f, 0.95f, _e222));
    let _e225 = beam;
    let _e226 = halo;
    let _e230 = uniforms.slitGlow;
    let _e232 = glowEnv;
    slitLight = (((vec3<f32>(1f, 0.96f, 0.88f) * (_e225 + _e226)) * _e230) * _e232);
    let _e234 = slitLight;
    let _e236 = result[3u];
    let _e238 = result;
    let _e240 = (_e238.xyz + (_e234 * _e236));
    result[0u] = _e240.x;
    result[1u] = _e240.y;
    result[2u] = _e240.z;
    let _e247 = result;
    return _e247;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.ribbonWidth = params.ribbon_width;
    uniforms.slitGlow = params.slit_glow;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
