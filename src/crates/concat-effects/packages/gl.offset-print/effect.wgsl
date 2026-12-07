// Adapted from gl-transitions@3.7.0 (OffsetPrint)
struct Params {
    misregister: f32,
    grain: f32,
    paper_color: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    misregister: f32,
    grain: f32,
    paperColor: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn hash21(p: ptr<function, vec2<f32>>) -> f32 {
    let _e55 = (*p);
    (*p) = fract((_e55 * vec2<f32>(234.34f, 435.345f)));
    let _e58 = (*p);
    let _e59 = (*p);
    let _e63 = (*p);
    (*p) = (_e63 + vec2(dot(_e58, (_e59 + vec2(34.23f)))));
    let _e67 = (*p)[0u];
    let _e69 = (*p)[1u];
    return fract((_e67 * _e69));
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
    var bell: f32;
    var env: f32;
    var baseCol: vec4<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var swapP: f32;
    var swapT: f32;
    var swapY: f32;
    var aspect: vec2<f32>;
    var offP: vec2<f32>;
    var offT: vec2<f32>;
    var offY: vec2<f32>;
    var uvP: vec2<f32>;
    var uvT: vec2<f32>;
    var uvY: vec2<f32>;
    var cP: vec4<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var cT: vec4<f32>;
    var param_4: vec2<f32>;
    var param_5: vec2<f32>;
    var cY: vec4<f32>;
    var param_6: vec2<f32>;
    var param_7: vec2<f32>;
    var gP: f32;
    var param_8: vec2<f32>;
    var gT: f32;
    var param_9: vec2<f32>;
    var gY: f32;
    var param_10: vec2<f32>;
    var dP: f32;
    var dT: f32;
    var dY: f32;
    var printRgb: vec3<f32>;
    var finalRgb: vec3<f32>;
    var finalAlpha: f32;

    let _e92 = uniforms.progress;
    let _e95 = uniforms.progress;
    bell = ((4f * _e92) * (1f - _e95));
    let _e98 = bell;
    let _e99 = bell;
    env = (_e98 * (0.75f + (0.25f * _e99)));
    let _e103 = (*uv_2);
    param = _e103;
    let _e104 = getFromColor((&param));
    let _e105 = (*uv_2);
    param_1 = _e105;
    let _e106 = getToColor((&param_1));
    let _e108 = uniforms.progress;
    baseCol = mix(_e104, _e106, vec4(smoothstep(0.34f, 0.66f, _e108)));
    let _e113 = uniforms.progress;
    swapP = smoothstep(0.24f, 0.58f, _e113);
    let _e116 = uniforms.progress;
    swapT = smoothstep(0.34f, 0.68f, _e116);
    let _e119 = uniforms.progress;
    swapY = smoothstep(0.44f, 0.78f, _e119);
    let _e122 = uniforms.ratio;
    aspect = vec2<f32>((1f / _e122), 1f);
    let _e126 = uniforms.misregister;
    let _e128 = env;
    let _e130 = aspect;
    offP = (((vec2<f32>(0.92f, 0.39f) * _e126) * _e128) * _e130);
    let _e133 = uniforms.misregister;
    let _e135 = env;
    let _e137 = aspect;
    offT = (((vec2<f32>(-0.8f, 0.6f) * _e133) * _e135) * _e137);
    let _e140 = uniforms.misregister;
    let _e142 = env;
    let _e144 = aspect;
    offY = (((vec2<f32>(-0.12f, -0.99f) * _e140) * _e142) * _e144);
    let _e146 = (*uv_2);
    let _e147 = offP;
    uvP = clamp((_e146 + _e147), vec2(0f), vec2(1f));
    let _e152 = (*uv_2);
    let _e153 = offT;
    uvT = clamp((_e152 + _e153), vec2(0f), vec2(1f));
    let _e158 = (*uv_2);
    let _e159 = offY;
    uvY = clamp((_e158 + _e159), vec2(0f), vec2(1f));
    let _e164 = uvP;
    param_2 = _e164;
    let _e165 = getFromColor((&param_2));
    let _e166 = uvP;
    param_3 = _e166;
    let _e167 = getToColor((&param_3));
    let _e168 = swapP;
    cP = mix(_e165, _e167, vec4(_e168));
    let _e171 = uvT;
    param_4 = _e171;
    let _e172 = getFromColor((&param_4));
    let _e173 = uvT;
    param_5 = _e173;
    let _e174 = getToColor((&param_5));
    let _e175 = swapT;
    cT = mix(_e172, _e174, vec4(_e175));
    let _e178 = uvY;
    param_6 = _e178;
    let _e179 = getFromColor((&param_6));
    let _e180 = uvY;
    param_7 = _e180;
    let _e181 = getToColor((&param_7));
    let _e182 = swapY;
    cY = mix(_e179, _e181, vec4(_e182));
    let _e185 = uvP;
    param_8 = floor((_e185 * 320f));
    let _e188 = hash21((&param_8));
    gP = _e188;
    let _e189 = uvT;
    param_9 = floor(((_e189 * 320f) + vec2(19.7f)));
    let _e194 = hash21((&param_9));
    gT = _e194;
    let _e195 = uvY;
    param_10 = floor(((_e195 * 320f) + vec2(53.3f)));
    let _e200 = hash21((&param_10));
    gY = _e200;
    let _e202 = cP[1u];
    let _e204 = gP;
    let _e207 = uniforms.grain;
    dP = clamp(((1f - _e202) + ((_e204 - 0.5f) * _e207)), 0f, 1f);
    let _e212 = cT[0u];
    let _e214 = gT;
    let _e217 = uniforms.grain;
    dT = clamp(((1f - _e212) + ((_e214 - 0.5f) * _e217)), 0f, 1f);
    let _e222 = cY[2u];
    let _e224 = gY;
    let _e227 = uniforms.grain;
    dY = clamp(((1f - _e222) + ((_e224 - 0.5f) * _e227)), 0f, 1f);
    let _e232 = uniforms.paperColor;
    printRgb = _e232.xyz;
    let _e234 = dP;
    let _e238 = printRgb;
    printRgb = (_e238 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(1f, 0.16f, 0.56f), vec3((_e234 * 0.92f))));
    let _e240 = dT;
    let _e244 = printRgb;
    printRgb = (_e244 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0f, 0.72f, 0.68f), vec3((_e240 * 0.92f))));
    let _e246 = dY;
    let _e250 = printRgb;
    printRgb = (_e250 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(1f, 0.88f, 0.08f), vec3((_e246 * 0.88f))));
    let _e252 = baseCol;
    let _e254 = printRgb;
    let _e255 = env;
    finalRgb = mix(_e252.xyz, _e254, vec3(_e255));
    let _e259 = baseCol[3u];
    let _e261 = cP[3u];
    let _e263 = cT[3u];
    let _e266 = cY[3u];
    let _e269 = env;
    finalAlpha = mix(_e259, (((_e261 + _e263) + _e266) / 3f), _e269);
    let _e271 = finalRgb;
    let _e272 = finalAlpha;
    return vec4<f32>(_e271.x, _e271.y, _e271.z, _e272);
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.misregister = params.misregister;
    uniforms.grain = params.grain;
    uniforms.paperColor = params.paper_color;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
