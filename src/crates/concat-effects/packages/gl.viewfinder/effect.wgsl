// Adapted from gl-transitions@3.7.0 (Viewfinder)
struct Params {
    prism_radius: f32,
    prism_shift: f32,
    hud_color: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    prismRadius: f32,
    prismShift: f32,
    hudColor: vec4<f32>,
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

fn softSample(uv_2: ptr<function, vec2<f32>>, radius: ptr<function, f32>, cutMix: ptr<function, f32>) -> vec4<f32> {
    var acc: vec4<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var aspect: vec2<f32>;
    var i: i32;
    var a: f32;
    var off: vec2<f32>;
    var suv: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;

    let _e76 = (*uv_2);
    param = _e76;
    let _e77 = getFromColor((&param));
    let _e78 = (*uv_2);
    param_1 = _e78;
    let _e79 = getToColor((&param_1));
    let _e80 = (*cutMix);
    acc = mix(_e77, _e79, vec4(_e80));
    let _e84 = uniforms.ratio;
    aspect = vec2<f32>((1f / _e84), 1f);
    i = 0i;
    loop {
        let _e87 = i;
        if (_e87 < 6i) {
            let _e89 = i;
            a = (f32(_e89) * 1.0471976f);
            let _e92 = a;
            let _e94 = a;
            let _e97 = (*radius);
            let _e99 = aspect;
            off = ((vec2<f32>(cos(_e92), sin(_e94)) * _e97) * _e99);
            let _e101 = (*uv_2);
            let _e102 = off;
            suv = clamp((_e101 + _e102), vec2(0f), vec2(1f));
            let _e107 = suv;
            param_2 = _e107;
            let _e108 = getFromColor((&param_2));
            let _e109 = suv;
            param_3 = _e109;
            let _e110 = getToColor((&param_3));
            let _e111 = (*cutMix);
            let _e114 = acc;
            acc = (_e114 + mix(_e108, _e110, vec4(_e111)));
            continue;
        } else {
            break;
        }
        continuing {
            let _e116 = i;
            i = (_e116 + 1i);
        }
    }
    let _e118 = acc;
    return (_e118 / vec4(7f));
}

fn gl_transition(uv_3: ptr<function, vec2<f32>>) -> vec4<f32> {
    var hudEnv: f32;
    var misalign: f32;
    var focusLock: f32;
    var centered: vec2<f32>;
    var r: f32;
    var collarOuter: f32;
    var inPrism: f32;
    var inCollar: f32;
    var halfSign: f32;
    var prismOffset: vec2<f32>;
    var sampleUV: vec2<f32>;
    var cutMix_1: f32;
    var outerBlur: f32;
    var base: vec4<f32>;
    var param_4: vec2<f32>;
    var param_5: f32;
    var param_6: f32;
    var microCell: vec2<f32>;
    var microDiamond: f32;
    var microShimmer: f32;
    var col: vec3<f32>;
    var vig: f32;
    var thirdsX: f32;
    var thirdsY: f32;
    var gridMask: f32;
    var corner: vec2<f32>;
    var bracketBox: f32;
    var bracketArmH: f32;
    var bracketArmV: f32;
    var cornerBrackets: f32;
    var innerRing: f32;
    var outerRing: f32;
    var splitLine: f32;
    var hudMask: f32;
    var lockDot: f32;

    let _e100 = uniforms.progress;
    let _e103 = uniforms.progress;
    hudEnv = (smoothstep(0f, 0.14f, _e100) * smoothstep(1f, 0.86f, _e103));
    let _e107 = uniforms.progress;
    let _e110 = uniforms.progress;
    misalign = (smoothstep(0f, 0.38f, _e107) * (1f - smoothstep(0.56f, 0.74f, _e110)));
    let _e115 = uniforms.progress;
    let _e118 = uniforms.progress;
    focusLock = (smoothstep(0.68f, 0.76f, _e115) * smoothstep(0.95f, 0.82f, _e118));
    let _e121 = (*uv_3);
    let _e125 = uniforms.ratio;
    centered = ((_e121 - vec2(0.5f)) * vec2<f32>(_e125, 1f));
    let _e128 = centered;
    r = length(_e128);
    let _e131 = uniforms.prismRadius;
    collarOuter = (_e131 * 1.42f);
    let _e134 = uniforms.prismRadius;
    let _e137 = uniforms.prismRadius;
    let _e139 = r;
    inPrism = smoothstep((_e134 + 0.003f), (_e137 - 0.003f), _e139);
    let _e141 = collarOuter;
    let _e143 = collarOuter;
    let _e145 = r;
    let _e147 = inPrism;
    inCollar = (smoothstep((_e141 + 0.003f), (_e143 - 0.003f), _e145) * (1f - _e147));
    let _e151 = (*uv_3)[1u];
    halfSign = select(-1f, 1f, (_e151 >= 0.5f));
    let _e154 = halfSign;
    let _e156 = uniforms.prismShift;
    let _e158 = misalign;
    let _e160 = inPrism;
    prismOffset = vec2<f32>((((_e154 * _e156) * _e158) * _e160), 0f);
    let _e163 = (*uv_3);
    let _e164 = prismOffset;
    sampleUV = clamp((_e163 + _e164), vec2(0f), vec2(1f));
    let _e170 = uniforms.progress;
    cutMix_1 = smoothstep(0.42f, 0.54f, _e170);
    let _e172 = misalign;
    let _e174 = inPrism;
    outerBlur = ((0.014f * _e172) * (1f - (_e174 * 0.7f)));
    let _e178 = sampleUV;
    param_4 = _e178;
    let _e179 = outerBlur;
    param_5 = _e179;
    let _e180 = cutMix_1;
    param_6 = _e180;
    let _e181 = softSample((&param_4), (&param_5), (&param_6));
    base = _e181;
    let _e182 = centered;
    microCell = (fract((_e182 * 85f)) - vec2(0.5f));
    let _e188 = microCell[0u];
    let _e191 = microCell[1u];
    microDiamond = smoothstep(0.32f, 0.18f, (abs(_e188) + abs(_e191)));
    let _e195 = inCollar;
    let _e196 = misalign;
    let _e198 = microDiamond;
    microShimmer = (((_e195 * _e196) * (_e198 - 0.5f)) * 0.22f);
    let _e202 = base;
    let _e204 = microShimmer;
    col = (_e202.xyz * (1f + _e204));
    let _e207 = (*uv_3);
    let _e210 = (*uv_3);
    let _e216 = hudEnv;
    vig = (1f - (((0.26f * dot((_e207 - vec2(0.5f)), (_e210 - vec2(0.5f)))) * 2.2f) * _e216));
    let _e219 = vig;
    let _e220 = col;
    col = (_e220 * _e219);
    let _e223 = (*uv_3)[0u];
    let _e227 = (*uv_3)[0u];
    thirdsX = smoothstep(0.0022f, 0.0005f, min(abs((_e223 - 0.3333f)), abs((_e227 - 0.6667f))));
    let _e233 = (*uv_3)[1u];
    let _e237 = (*uv_3)[1u];
    thirdsY = smoothstep(0.0022f, 0.0005f, min(abs((_e233 - 0.3333f)), abs((_e237 - 0.6667f))));
    let _e242 = thirdsX;
    let _e243 = thirdsY;
    gridMask = (max(_e242, _e243) * 0.22f);
    let _e246 = (*uv_3);
    corner = abs((_e246 - vec2(0.5f)));
    let _e251 = corner[0u];
    let _e253 = corner[1u];
    let _e257 = corner[0u];
    let _e259 = corner[1u];
    bracketBox = (step(0.32f, max(_e251, _e253)) * step(max(_e257, _e259), 0.43f));
    let _e264 = corner[1u];
    let _e269 = corner[0u];
    let _e273 = corner[0u];
    bracketArmH = ((smoothstep(0.0035f, 0.001f, abs((_e264 - 0.42f))) * step(0.34f, _e269)) * step(_e273, 0.42f));
    let _e277 = corner[0u];
    let _e282 = corner[1u];
    let _e286 = corner[1u];
    bracketArmV = ((smoothstep(0.0035f, 0.001f, abs((_e277 - 0.42f))) * step(0.34f, _e282)) * step(_e286, 0.42f));
    let _e289 = bracketArmH;
    let _e290 = bracketArmV;
    let _e292 = bracketBox;
    cornerBrackets = ((max(_e289, _e290) * _e292) * 0.85f);
    let _e295 = r;
    let _e297 = uniforms.prismRadius;
    innerRing = (smoothstep(0.0032f, 0.001f, abs((_e295 - _e297))) * 0.85f);
    let _e302 = r;
    let _e303 = collarOuter;
    outerRing = (smoothstep(0.0028f, 0.0008f, abs((_e302 - _e303))) * 0.55f);
    let _e309 = centered[1u];
    let _e312 = inPrism;
    splitLine = ((smoothstep(0.0022f, 0.0006f, abs(_e309)) * _e312) * 0.65f);
    let _e315 = gridMask;
    let _e316 = cornerBrackets;
    let _e318 = innerRing;
    let _e319 = outerRing;
    let _e321 = splitLine;
    hudMask = clamp(max(max(_e315, _e316), max(max(_e318, _e319), _e321)), 0f, 1f);
    let _e325 = col;
    let _e327 = uniforms.hudColor;
    let _e329 = hudMask;
    let _e330 = hudEnv;
    let _e333 = base[3u];
    col = mix(_e325, _e327.xyz, vec3(((_e329 * _e330) * _e333)));
    let _e337 = (*uv_3);
    let _e340 = uniforms.ratio;
    lockDot = smoothstep(0.014f, 0.009f, length(((_e337 - vec2<f32>(0.86f, 0.12f)) * vec2<f32>(_e340, 1f))));
    let _e345 = col;
    let _e346 = lockDot;
    let _e347 = focusLock;
    let _e350 = base[3u];
    col = mix(_e345, vec3<f32>(0.25f, 0.95f, 0.45f), vec3(((_e346 * _e347) * _e350)));
    let _e354 = col;
    let _e356 = base[3u];
    return vec4<f32>(_e354.x, _e354.y, _e354.z, _e356);
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.prismRadius = params.prism_radius;
    uniforms.prismShift = params.prism_shift;
    uniforms.hudColor = params.hud_color;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
