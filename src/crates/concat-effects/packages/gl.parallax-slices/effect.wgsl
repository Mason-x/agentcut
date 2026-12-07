// Adapted from gl-transitions@3.7.0 (ParallaxSlices)
struct Params {
    slices: f32,
    shadow_strength: f32,
    depth_spread: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    slices: f32,
    shadowStrength: f32,
    depthSpread: f32,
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

fn sliceProgress(depth: ptr<function, f32>) -> f32 {
    var duration: f32;
    var delay: f32;
    var p: f32;

    let _e38 = (*depth);
    duration = mix(0.84f, 0.5f, _e38);
    let _e40 = duration;
    let _e43 = (*depth);
    delay = (((1f - _e40) * 0.5f) * (1f - _e43));
    let _e47 = uniforms.progress;
    let _e48 = delay;
    let _e50 = duration;
    p = clamp(((_e47 - _e48) / _e50), 0f, 1f);
    let _e53 = p;
    let _e54 = p;
    let _e56 = p;
    return ((_e53 * _e54) * (3f - (2f * _e56)));
}

fn sliceDepth(idx: ptr<function, f32>) -> f32 {
    var h: f32;
    var wave: f32;

    let _e37 = (*idx);
    h = fract((sin(((_e37 * 12.9898f) + 4.1414f)) * 43758.547f));
    let _e43 = (*idx);
    wave = (0.5f + (0.5f * sin(((_e43 * 2.1f) + 0.6f))));
    let _e49 = h;
    let _e50 = wave;
    let _e53 = uniforms.depthSpread;
    return mix(0.5f, mix(_e49, _e50, 0.45f), _e53);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var yScaled: f32;
    var idx_1: f32;
    var localY: f32;
    var depth_1: f32;
    var param: f32;
    var e: f32;
    var param_1: f32;
    var seamX: f32;
    var isIncoming: f32;
    var fromUV: vec2<f32>;
    var toUV: vec2<f32>;
    var col: vec4<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var depthAbove: f32;
    var param_4: f32;
    var depthBelow: f32;
    var param_5: f32;
    var eAbove: f32;
    var param_6: f32;
    var eBelow: f32;
    var param_7: f32;
    var motionEnv: f32;
    var topCaster: f32;
    var botCaster: f32;
    var topShadow: f32;
    var botShadow: f32;
    var seamShadow: f32;
    var totalShadow: f32;

    let _e65 = (*uv_2)[1u];
    let _e67 = uniforms.slices;
    yScaled = (_e65 * _e67);
    let _e69 = yScaled;
    idx_1 = floor(_e69);
    let _e71 = yScaled;
    localY = fract(_e71);
    let _e73 = idx_1;
    param = _e73;
    let _e74 = sliceDepth((&param));
    depth_1 = _e74;
    let _e75 = depth_1;
    param_1 = _e75;
    let _e76 = sliceProgress((&param_1));
    e = _e76;
    let _e77 = e;
    seamX = mix(1.002f, -0.002f, _e77);
    let _e79 = seamX;
    let _e81 = seamX;
    let _e84 = (*uv_2)[0u];
    isIncoming = smoothstep((_e79 - 0.001f), (_e81 + 0.001f), _e84);
    let _e87 = (*uv_2)[0u];
    let _e88 = e;
    let _e92 = (*uv_2)[1u];
    fromUV = vec2<f32>(clamp((_e87 + _e88), 0f, 1f), _e92);
    let _e95 = (*uv_2)[0u];
    let _e96 = e;
    let _e101 = (*uv_2)[1u];
    toUV = vec2<f32>(clamp((_e95 - (1f - _e96)), 0f, 1f), _e101);
    let _e103 = fromUV;
    param_2 = _e103;
    let _e104 = getFromColor((&param_2));
    let _e105 = toUV;
    param_3 = _e105;
    let _e106 = getToColor((&param_3));
    let _e107 = isIncoming;
    col = mix(_e104, _e106, vec4(_e107));
    let _e110 = idx_1;
    let _e113 = uniforms.slices;
    param_4 = min((_e110 + 1f), (_e113 - 1f));
    let _e116 = sliceDepth((&param_4));
    depthAbove = _e116;
    let _e117 = idx_1;
    param_5 = max((_e117 - 1f), 0f);
    let _e120 = sliceDepth((&param_5));
    depthBelow = _e120;
    let _e121 = depthAbove;
    param_6 = _e121;
    let _e122 = sliceProgress((&param_6));
    eAbove = _e122;
    let _e123 = depthBelow;
    param_7 = _e123;
    let _e124 = sliceProgress((&param_7));
    eBelow = _e124;
    let _e126 = uniforms.progress;
    motionEnv = sin((_e126 * 3.1415927f));
    let _e129 = depthAbove;
    let _e130 = depth_1;
    let _e133 = idx_1;
    let _e135 = uniforms.slices;
    topCaster = (max((_e129 - _e130), 0f) * step(_e133, (_e135 - 1.5f)));
    let _e139 = depthBelow;
    let _e140 = depth_1;
    let _e143 = idx_1;
    botCaster = (max((_e139 - _e140), 0f) * step(0.5f, _e143));
    let _e146 = localY;
    let _e151 = topCaster;
    let _e153 = e;
    let _e156 = eAbove;
    topShadow = ((exp((-((1f - _e146)) * 7.5f)) * _e151) * max(sin((_e153 * 3.1415927f)), sin((_e156 * 3.1415927f))));
    let _e161 = localY;
    let _e165 = botCaster;
    let _e167 = e;
    let _e170 = eBelow;
    botShadow = ((exp((-(_e161) * 7.5f)) * _e165) * max(sin((_e167 * 3.1415927f)), sin((_e170 * 3.1415927f))));
    let _e175 = seamX;
    let _e177 = (*uv_2)[0u];
    let _e183 = isIncoming;
    let _e186 = e;
    seamShadow = (((exp((-(max((_e175 - _e177), 0f)) * 18f)) * (1f - _e183)) * sin((_e186 * 3.1415927f))) * 0.45f);
    let _e191 = topShadow;
    let _e192 = botShadow;
    let _e195 = seamShadow;
    let _e199 = uniforms.shadowStrength;
    let _e201 = motionEnv;
    totalShadow = ((clamp((((_e191 + _e192) * 1.4f) + _e195), 0f, 0.85f) * _e199) * _e201);
    let _e203 = totalShadow;
    let _e205 = col;
    let _e207 = (_e205.xyz * (1f - _e203));
    col[0u] = _e207.x;
    col[1u] = _e207.y;
    col[2u] = _e207.z;
    let _e214 = col;
    return _e214;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.slices = params.slices;
    uniforms.shadowStrength = params.shadow_strength;
    uniforms.depthSpread = params.depth_spread;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
