// Adapted from gl-transitions@3.7.0 (Clapperboard)
struct Params {
    stripes: f32,
    flash_intensity: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    stripes: f32,
    flashIntensity: f32,
}

var<private> uniforms: GlUniforms;


fn stripePattern(x: ptr<function, f32>, y: ptr<function, f32>, dir: ptr<function, f32>) -> f32 {
    var v: f32;

    let _e72 = (*x);
    let _e73 = (*y);
    let _e74 = (*dir);
    let _e78 = uniforms.stripes;
    v = fract(((_e72 + (_e73 * _e74)) * _e78));
    let _e81 = v;
    let _e83 = v;
    return (smoothstep(0.46f, 0.5f, _e81) - smoothstep(0.96f, 1f, _e83));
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
    var slateEnter: f32;
    var slateExit: f32;
    var slateVis: f32;
    var stickEnter: f32;
    var stickExit: f32;
    var stickVis: f32;
    var closeT: f32;
    var closeSnap: f32;
    var openT: f32;
    var openAngle: f32;
    var impactAge: f32;
    var joltEnv: f32;
    var jolt: f32;
    var sampleUV: vec2<f32>;
    var cutMix: f32;
    var base: vec4<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var barH: f32;
    var barY: f32;
    var topPivotY: f32;
    var slateMask: f32;
    var botBarMask: f32;
    var slateLocalY: f32;
    var chalkLine: f32;
    var slateCol: vec3<f32>;
    var botStripes: f32;
    var param_2: f32;
    var param_3: f32;
    var param_4: f32;
    var botBevel: f32;
    var botBarCol: vec3<f32>;
    var p: vec2<f32>;
    var c: f32;
    var s: f32;
    var localTop: vec2<f32>;
    var topBarMask: f32;
    var topStripes: f32;
    var param_5: f32;
    var param_6: f32;
    var param_7: f32;
    var topBevel: f32;
    var topBarCol: vec3<f32>;
    var hingeDist: f32;
    var boltMask: f32;
    var botShadow: f32;
    var topShadow: f32;
    var col: vec3<f32>;
    var fp: f32;
    var flashPeak: f32;
    var seamGlow: f32;
    var flash: f32;

    let _e122 = uniforms.progress;
    slateEnter = smoothstep(0f, 0.28f, _e122);
    let _e125 = uniforms.progress;
    slateExit = smoothstep(0.68f, 0.98f, _e125);
    let _e127 = slateEnter;
    let _e128 = slateExit;
    slateVis = (_e127 * (1f - _e128));
    let _e132 = uniforms.progress;
    stickEnter = smoothstep(0f, 0.22f, _e132);
    let _e135 = uniforms.progress;
    stickExit = smoothstep(0.7f, 0.98f, _e135);
    let _e137 = stickEnter;
    let _e138 = stickExit;
    stickVis = (_e137 * (1f - _e138));
    let _e142 = uniforms.progress;
    closeT = smoothstep(0.18f, 0.48f, _e142);
    let _e144 = closeT;
    let _e145 = closeT;
    let _e147 = closeT;
    closeSnap = ((_e144 * _e145) * _e147);
    let _e150 = uniforms.progress;
    openT = smoothstep(0.54f, 0.82f, _e150);
    let _e152 = closeSnap;
    let _e154 = openT;
    openAngle = (mix(0.62f, 0f, _e152) + (_e154 * 0.75f));
    let _e158 = uniforms.progress;
    impactAge = max((_e158 - 0.48f), 0f);
    let _e162 = uniforms.progress;
    let _e164 = impactAge;
    let _e170 = uniforms.progress;
    joltEnv = ((smoothstep(0.47f, 0.49f, _e162) * exp((-(_e164) * 26f))) * smoothstep(1f, 0.85f, _e170));
    let _e173 = impactAge;
    let _e177 = joltEnv;
    jolt = ((sin((_e173 * 75f)) * 0.012f) * _e177);
    let _e179 = (*uv_2);
    let _e180 = jolt;
    sampleUV = clamp((_e179 + vec2<f32>(0f, _e180)), vec2(0f), vec2(1f));
    let _e187 = uniforms.progress;
    cutMix = smoothstep(0.47f, 0.53f, _e187);
    let _e189 = sampleUV;
    param = _e189;
    let _e190 = getFromColor((&param));
    let _e191 = sampleUV;
    param_1 = _e191;
    let _e192 = getToColor((&param_1));
    let _e193 = cutMix;
    base = mix(_e190, _e192, vec4(_e193));
    barH = 0.085f;
    let _e196 = slateVis;
    let _e198 = jolt;
    barY = (mix(-0.18f, 0.48f, _e196) + _e198);
    let _e200 = barH;
    let _e202 = stickVis;
    let _e204 = jolt;
    topPivotY = (mix(1.18f, (0.48f + _e200), _e202) + _e204);
    let _e206 = barY;
    let _e208 = barY;
    let _e211 = (*uv_2)[1u];
    slateMask = smoothstep((_e206 + 0.004f), (_e208 - 0.004f), _e211);
    let _e213 = barY;
    let _e215 = barY;
    let _e218 = (*uv_2)[1u];
    let _e220 = barY;
    let _e221 = barH;
    let _e224 = barY;
    let _e225 = barH;
    let _e229 = (*uv_2)[1u];
    botBarMask = (smoothstep((_e213 - 0.004f), (_e215 + 0.004f), _e218) * smoothstep(((_e220 + _e221) + 0.004f), ((_e224 + _e225) - 0.004f), _e229));
    let _e232 = barY;
    let _e234 = (*uv_2)[1u];
    slateLocalY = (_e232 - _e234);
    let _e236 = slateLocalY;
    let _e242 = slateLocalY;
    let _e246 = (*uv_2)[0u];
    let _e250 = (*uv_2)[0u];
    chalkLine = (((smoothstep(0.004f, 0f, abs((fract((_e236 * 7f)) - 0.5f))) * step(0.05f, _e242)) * step(0.08f, _e246)) * step(_e250, 0.92f));
    let _e253 = chalkLine;
    slateCol = (vec3<f32>(0.07f, 0.075f, 0.085f) + (vec3<f32>(0.18f, 0.18f, 0.18f) * _e253));
    let _e257 = (*uv_2)[0u];
    let _e259 = uniforms.ratio;
    let _e263 = (*uv_2)[1u];
    let _e264 = barY;
    param_2 = ((_e257 * _e259) * 0.6f);
    param_3 = (_e263 - _e264);
    param_4 = -0.65f;
    let _e266 = stripePattern((&param_2), (&param_3), (&param_4));
    botStripes = _e266;
    let _e267 = barY;
    let _e268 = barY;
    let _e269 = barH;
    let _e272 = (*uv_2)[1u];
    botBevel = (0.92f + (0.08f * smoothstep(_e267, (_e268 + _e269), _e272)));
    let _e276 = botStripes;
    let _e279 = botBevel;
    botBarCol = (mix(vec3<f32>(0.06f, 0.06f, 0.06f), vec3<f32>(0.95f, 0.95f, 0.95f), vec3(_e276)) * _e279);
    let _e282 = (*uv_2)[0u];
    let _e284 = uniforms.ratio;
    let _e287 = (*uv_2)[1u];
    let _e289 = topPivotY;
    p = (vec2<f32>((_e282 * _e284), _e287) - vec2<f32>(0f, _e289));
    let _e292 = openAngle;
    c = cos(_e292);
    let _e294 = openAngle;
    s = sin(_e294);
    let _e296 = c;
    let _e298 = p[0u];
    let _e300 = s;
    let _e302 = p[1u];
    let _e305 = s;
    let _e308 = p[0u];
    let _e310 = c;
    let _e312 = p[1u];
    localTop = vec2<f32>(((_e296 * _e298) + (_e300 * _e302)), ((-(_e305) * _e308) + (_e310 * _e312)));
    let _e317 = localTop[1u];
    let _e319 = barH;
    let _e321 = barH;
    let _e324 = localTop[1u];
    let _e328 = localTop[0u];
    topBarMask = ((smoothstep(-0.004f, 0.004f, _e317) * smoothstep((_e319 + 0.004f), (_e321 - 0.004f), _e324)) * smoothstep(-0.004f, 0.004f, _e328));
    let _e332 = localTop[0u];
    param_5 = (_e332 * 0.6f);
    let _e335 = localTop[1u];
    param_6 = _e335;
    param_7 = 0.65f;
    let _e336 = stripePattern((&param_5), (&param_6), (&param_7));
    topStripes = _e336;
    let _e337 = barH;
    let _e339 = localTop[1u];
    topBevel = (0.92f + (0.08f * smoothstep(0f, _e337, _e339)));
    let _e343 = topStripes;
    let _e346 = topBevel;
    topBarCol = (mix(vec3<f32>(0.06f, 0.06f, 0.06f), vec3<f32>(0.95f, 0.95f, 0.95f), vec3(_e343)) * _e346);
    let _e348 = p;
    let _e349 = barH;
    hingeDist = length((_e348 - vec2<f32>(0.055f, (_e349 * 0.5f))));
    let _e354 = hingeDist;
    let _e356 = topBarMask;
    boltMask = (smoothstep(0.022f, 0.017f, _e354) * _e356);
    let _e358 = topBarCol;
    let _e359 = boltMask;
    topBarCol = mix(_e358, vec3<f32>(0.72f, 0.74f, 0.78f), vec3(_e359));
    let _e363 = (*uv_2)[1u];
    let _e364 = barY;
    let _e365 = barH;
    let _e369 = barY;
    let _e370 = barH;
    let _e373 = (*uv_2)[1u];
    let _e376 = slateVis;
    botShadow = (((smoothstep(0.05f, 0f, (_e363 - (_e364 + _e365))) * step((_e369 + _e370), _e373)) * _e376) * 0.35f);
    let _e380 = localTop[1u];
    let _e384 = localTop[1u];
    let _e388 = localTop[0u];
    let _e391 = stickVis;
    topShadow = ((((smoothstep(0.05f, 0f, -(_e380)) * step(_e384, 0f)) * step(0f, _e388)) * _e391) * 0.35f);
    let _e394 = base;
    let _e396 = botShadow;
    let _e397 = topShadow;
    col = (_e394.xyz * (1f - max(_e396, _e397)));
    let _e401 = col;
    let _e402 = slateCol;
    let _e403 = slateMask;
    let _e405 = base[3u];
    col = mix(_e401, _e402, vec3((_e403 * _e405)));
    let _e409 = col;
    let _e410 = botBarCol;
    let _e411 = botBarMask;
    let _e413 = base[3u];
    col = mix(_e409, _e410, vec3((_e411 * _e413)));
    let _e417 = col;
    let _e418 = topBarCol;
    let _e419 = topBarMask;
    let _e421 = base[3u];
    col = mix(_e417, _e418, vec3((_e419 * _e421)));
    let _e426 = uniforms.progress;
    fp = ((_e426 - 0.5f) / 0.045f);
    let _e429 = fp;
    let _e431 = fp;
    let _e435 = uniforms.progress;
    let _e439 = uniforms.progress;
    flashPeak = ((exp((-(_e429) * _e431)) * smoothstep(0f, 0.15f, _e435)) * smoothstep(1f, 0.85f, _e439));
    let _e443 = (*uv_2)[1u];
    let _e444 = barY;
    let _e445 = barH;
    seamGlow = exp((-(abs((_e443 - (_e444 + _e445)))) * 4.5f));
    let _e452 = flashPeak;
    let _e454 = uniforms.flashIntensity;
    let _e456 = seamGlow;
    flash = ((_e452 * _e454) * (0.65f + (0.35f * _e456)));
    let _e460 = col;
    let _e461 = flash;
    let _e464 = base[3u];
    col = mix(_e460, vec3<f32>(1f, 1f, 1f), vec3((clamp(_e461, 0f, 1f) * _e464)));
    let _e468 = col;
    let _e470 = base[3u];
    return vec4<f32>(_e468.x, _e468.y, _e468.z, _e470);
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.stripes = params.stripes;
    uniforms.flashIntensity = params.flash_intensity;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
