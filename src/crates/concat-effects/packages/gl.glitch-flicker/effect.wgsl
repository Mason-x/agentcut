// Adapted from gl-transitions@3.7.0 (GlitchFlicker)
struct Params {
    frame_rate: f32,
    rgb_offset: f32,
    block_amount: f32,
    ghost_amount: f32,
    red_cyan: f32,
    scanline: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    frameRate: f32,
    rgbOffset: f32,
    blockAmount: f32,
    ghostAmount: f32,
    redCyan: f32,
    scanline: f32,
}

var<private> uniforms: GlUniforms;


fn getToColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn safeUv(uv_1: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e108 = (*uv_1);
    return clamp(_e108, vec2<f32>(0.001f, 0.001f), vec2<f32>(0.999f, 0.999f));
}

fn chromaTo(uv_2: ptr<function, vec2<f32>>, amt: ptr<function, f32>) -> vec4<f32> {
    var o: vec2<f32>;
    var center: vec4<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<f32>;
    var param_5: vec2<f32>;

    let _e117 = (*amt);
    o = vec2<f32>(_e117, 0f);
    let _e119 = (*uv_2);
    param = _e119;
    let _e120 = safeUv((&param));
    param_1 = _e120;
    let _e121 = getToColor((&param_1));
    center = _e121;
    let _e122 = (*uv_2);
    let _e123 = o;
    param_2 = (_e122 - _e123);
    let _e125 = safeUv((&param_2));
    param_3 = _e125;
    let _e126 = getToColor((&param_3));
    let _e129 = center[1u];
    let _e130 = (*uv_2);
    let _e131 = o;
    param_4 = (_e130 + _e131);
    let _e133 = safeUv((&param_4));
    param_5 = _e133;
    let _e134 = getToColor((&param_5));
    let _e137 = center[3u];
    return vec4<f32>(_e126.x, _e129, _e134.z, _e137);
}

fn getFromColor(uv_3: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_3);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn chromaFrom(uv_4: ptr<function, vec2<f32>>, amt_1: ptr<function, f32>) -> vec4<f32> {
    var o_1: vec2<f32>;
    var center_1: vec4<f32>;
    var param_6: vec2<f32>;
    var param_7: vec2<f32>;
    var param_8: vec2<f32>;
    var param_9: vec2<f32>;
    var param_10: vec2<f32>;
    var param_11: vec2<f32>;

    let _e117 = (*amt_1);
    o_1 = vec2<f32>(_e117, 0f);
    let _e119 = (*uv_4);
    param_6 = _e119;
    let _e120 = safeUv((&param_6));
    param_7 = _e120;
    let _e121 = getFromColor((&param_7));
    center_1 = _e121;
    let _e122 = (*uv_4);
    let _e123 = o_1;
    param_8 = (_e122 + _e123);
    let _e125 = safeUv((&param_8));
    param_9 = _e125;
    let _e126 = getFromColor((&param_9));
    let _e129 = center_1[1u];
    let _e130 = (*uv_4);
    let _e131 = o_1;
    param_10 = (_e130 - _e131);
    let _e133 = safeUv((&param_10));
    param_11 = _e133;
    let _e134 = getFromColor((&param_11));
    let _e137 = center_1[3u];
    return vec4<f32>(_e126.x, _e129, _e134.z, _e137);
}

fn sat(x: ptr<function, f32>) -> f32 {
    let _e108 = (*x);
    return clamp(_e108, 0f, 1f);
}

fn hash12(p: ptr<function, vec2<f32>>) -> f32 {
    let _e108 = (*p);
    (*p) = fract((_e108 * vec2<f32>(443.8975f, 397.2973f)));
    let _e111 = (*p);
    let _e112 = (*p);
    let _e117 = (*p);
    (*p) = (_e117 + vec2(dot(_e111, (_e112.yx + vec2(19.19f)))));
    let _e121 = (*p)[0u];
    let _e123 = (*p)[1u];
    return fract((_e121 * _e123));
}

fn blockMask(uv_5: ptr<function, vec2<f32>>, f: ptr<function, f32>) -> f32 {
    var big: vec2<f32>;
    var small: vec2<f32>;
    var wide: f32;
    var param_12: vec2<f32>;
    var chunks: f32;
    var param_13: vec2<f32>;
    var verticalCut: f32;
    var param_14: vec2<f32>;
    var param_15: f32;

    let _e118 = (*uv_5);
    big = floor((_e118 * vec2<f32>(4f, 2f)));
    let _e121 = (*uv_5);
    small = floor((_e121 * vec2<f32>(8f, 4f)));
    let _e125 = big[0u];
    let _e126 = (*f);
    param_12 = vec2<f32>(_e125, (_e126 * 1.37f));
    let _e129 = hash12((&param_12));
    wide = step(0.48f, _e129);
    let _e131 = small;
    let _e132 = (*f);
    let _e134 = (*f);
    param_13 = (_e131 + vec2<f32>((_e132 * 2.11f), (_e134 * 0.73f)));
    let _e138 = hash12((&param_13));
    chunks = step(0.56f, _e138);
    let _e141 = (*uv_5)[0u];
    let _e142 = (*f);
    param_14 = vec2<f32>(_e142, 4.7f);
    let _e144 = hash12((&param_14));
    verticalCut = smoothstep(-0.035f, 0.035f, (_e141 - mix(0.18f, 0.78f, _e144)));
    let _e148 = wide;
    let _e149 = chunks;
    let _e152 = verticalCut;
    param_15 = ((mix(_e148, _e149, 0.38f) * 0.72f) + (_e152 * 0.28f));
    let _e155 = sat((&param_15));
    return _e155;
}

fn frameGlitch(f_1: ptr<function, f32>) -> f32 {
    let _e108 = (*f_1);
    if (_e108 < 0.5f) {
        return 0f;
    }
    let _e110 = (*f_1);
    if (_e110 < 6.5f) {
        return 0.92f;
    }
    let _e112 = (*f_1);
    if (_e112 < 10.5f) {
        return 0.38f;
    }
    let _e114 = (*f_1);
    if (_e114 < 11.5f) {
        return 0.78f;
    }
    let _e116 = (*f_1);
    if (_e116 < 12.5f) {
        return 0.12f;
    }
    let _e118 = (*f_1);
    if (_e118 < 17.5f) {
        return 0.74f;
    }
    let _e120 = (*f_1);
    if (_e120 < 22.5f) {
        return 0.88f;
    }
    let _e122 = (*f_1);
    if (_e122 < 23.5f) {
        return 0.28f;
    }
    return 0f;
}

fn frameReveal(f_2: ptr<function, f32>) -> f32 {
    let _e108 = (*f_2);
    if (_e108 < 0.5f) {
        return 0f;
    }
    let _e110 = (*f_2);
    if (_e110 < 1.5f) {
        return 0.28f;
    }
    let _e112 = (*f_2);
    if (_e112 < 2.5f) {
        return 0.43f;
    }
    let _e114 = (*f_2);
    if (_e114 < 3.5f) {
        return 0.46f;
    }
    let _e116 = (*f_2);
    if (_e116 < 4.5f) {
        return 0.38f;
    }
    let _e118 = (*f_2);
    if (_e118 < 5.5f) {
        return 0.48f;
    }
    let _e120 = (*f_2);
    if (_e120 < 6.5f) {
        return 0.26f;
    }
    let _e122 = (*f_2);
    if (_e122 < 7.5f) {
        return 0.1f;
    }
    let _e124 = (*f_2);
    if (_e124 < 8.5f) {
        return 0f;
    }
    let _e126 = (*f_2);
    if (_e126 < 9.5f) {
        return 0f;
    }
    let _e128 = (*f_2);
    if (_e128 < 10.5f) {
        return 0.3f;
    }
    let _e130 = (*f_2);
    if (_e130 < 11.5f) {
        return 0.58f;
    }
    let _e132 = (*f_2);
    if (_e132 < 12.5f) {
        return 1f;
    }
    let _e134 = (*f_2);
    if (_e134 < 13.5f) {
        return 0.7f;
    }
    let _e136 = (*f_2);
    if (_e136 < 14.5f) {
        return 0.42f;
    }
    let _e138 = (*f_2);
    if (_e138 < 15.5f) {
        return 0.55f;
    }
    let _e140 = (*f_2);
    if (_e140 < 16.5f) {
        return 0.72f;
    }
    let _e142 = (*f_2);
    if (_e142 < 17.5f) {
        return 0.88f;
    }
    let _e144 = (*f_2);
    if (_e144 < 18.5f) {
        return 0.34f;
    }
    let _e146 = (*f_2);
    if (_e146 < 19.5f) {
        return 0.48f;
    }
    let _e148 = (*f_2);
    if (_e148 < 20.5f) {
        return 0.56f;
    }
    let _e150 = (*f_2);
    if (_e150 < 21.5f) {
        return 0.76f;
    }
    let _e152 = (*f_2);
    if (_e152 < 22.5f) {
        return 0.93f;
    }
    return 1f;
}

fn gl_transition(uv_6: ptr<function, vec2<f32>>) -> vec4<f32> {
    var f_3: f32;
    var step24_: f32;
    var reveal: f32;
    var param_16: f32;
    var glitch: f32;
    var param_17: f32;
    var rnd: f32;
    var param_18: vec2<f32>;
    var jitter: vec2<f32>;
    var param_19: vec2<f32>;
    var fromUv: vec2<f32>;
    var param_20: vec2<f32>;
    var toUv: vec2<f32>;
    var param_21: vec2<f32>;
    var block: f32;
    var param_22: vec2<f32>;
    var param_23: f32;
    var localReveal: f32;
    var param_24: vec2<f32>;
    var param_25: f32;
    var oldClip: vec4<f32>;
    var param_26: vec2<f32>;
    var param_27: f32;
    var newClip: vec4<f32>;
    var param_28: vec2<f32>;
    var param_29: f32;
    var color: vec4<f32>;
    var leftWash: f32;
    var cyanWash: f32;
    var redGhost: vec3<f32>;
    var cyanGhost: vec3<f32>;
    var oldReturn: f32;
    var lines: f32;
    var exposurePulse: f32;
    var param_30: vec2<f32>;
    var param_31: f32;
    var param_32: f32;
    var param_33: f32;

    let _e147 = uniforms.progress;
    let _e149 = uniforms.frameRate;
    f_3 = floor((_e147 * _e149));
    let _e152 = f_3;
    let _e155 = uniforms.frameRate;
    step24_ = ((_e152 * 24f) / max(_e155, 1f));
    let _e158 = step24_;
    param_16 = _e158;
    let _e159 = frameReveal((&param_16));
    reveal = _e159;
    let _e160 = step24_;
    param_17 = _e160;
    let _e161 = frameGlitch((&param_17));
    let _e163 = uniforms.progress;
    glitch = (_e161 * (1f - smoothstep(0.96f, 1f, _e163)));
    let _e167 = f_3;
    param_18 = vec2<f32>(_e167, 9.13f);
    let _e169 = hash12((&param_18));
    rnd = _e169;
    let _e170 = rnd;
    let _e173 = f_3;
    param_19 = vec2<f32>(_e173, 2.71f);
    let _e175 = hash12((&param_19));
    let _e179 = glitch;
    jitter = (vec2<f32>(((_e170 - 0.5f) * 0.042f), ((_e175 - 0.5f) * 0.01f)) * _e179);
    let _e181 = (*uv_6);
    let _e182 = jitter;
    param_20 = (_e181 + _e182);
    let _e184 = safeUv((&param_20));
    fromUv = _e184;
    let _e185 = (*uv_6);
    let _e186 = jitter;
    param_21 = (_e185 - (_e186 * 0.55f));
    let _e189 = safeUv((&param_21));
    toUv = _e189;
    let _e190 = (*uv_6);
    param_22 = _e190;
    let _e191 = f_3;
    param_23 = _e191;
    let _e192 = blockMask((&param_22), (&param_23));
    block = _e192;
    let _e193 = reveal;
    let _e194 = block;
    let _e197 = uniforms.blockAmount;
    let _e199 = glitch;
    let _e202 = f_3;
    let _e204 = (*uv_6)[1u];
    param_24 = vec2<f32>(_e202, floor((_e204 * 9f)));
    let _e208 = hash12((&param_24));
    let _e211 = glitch;
    param_25 = ((_e193 + (((_e194 - 0.5f) * _e197) * _e199)) + (((_e208 - 0.5f) * 0.18f) * _e211));
    let _e214 = sat((&param_25));
    localReveal = _e214;
    let _e215 = localReveal;
    localReveal = smoothstep(0.22f, 0.78f, _e215);
    let _e218 = uniforms.rgbOffset;
    let _e219 = glitch;
    let _e221 = fromUv;
    param_26 = _e221;
    param_27 = (_e218 * _e219);
    let _e222 = chromaFrom((&param_26), (&param_27));
    oldClip = _e222;
    let _e224 = uniforms.rgbOffset;
    let _e225 = glitch;
    let _e227 = toUv;
    param_28 = _e227;
    param_29 = (_e224 * _e225);
    let _e228 = chromaTo((&param_28), (&param_29));
    newClip = _e228;
    let _e229 = oldClip;
    let _e230 = newClip;
    let _e231 = localReveal;
    color = mix(_e229, _e230, vec4(_e231));
    let _e235 = (*uv_6)[0u];
    let _e238 = glitch;
    leftWash = ((1f - smoothstep(0.1f, 0.78f, _e235)) * _e238);
    let _e241 = (*uv_6)[0u];
    let _e244 = (*uv_6)[0u];
    let _e248 = glitch;
    cyanWash = ((smoothstep(0.08f, 0.62f, _e241) * (1f - smoothstep(0.86f, 1f, _e244))) * _e248);
    let _e250 = oldClip;
    redGhost = (_e250.xyz * vec3<f32>(1.34f, 0.42f, 0.38f));
    let _e253 = newClip;
    cyanGhost = (_e253.xyz * vec3<f32>(0.48f, 1.12f, 1.24f));
    let _e256 = color;
    let _e258 = redGhost;
    let _e259 = leftWash;
    let _e261 = uniforms.redCyan;
    let _e265 = mix(_e256.xyz, _e258, vec3(((_e259 * _e261) * 0.42f)));
    color[0u] = _e265.x;
    color[1u] = _e265.y;
    color[2u] = _e265.z;
    let _e272 = color;
    let _e274 = cyanGhost;
    let _e275 = cyanWash;
    let _e277 = uniforms.redCyan;
    let _e281 = mix(_e272.xyz, _e274, vec3(((_e275 * _e277) * 0.3f)));
    color[0u] = _e281.x;
    color[1u] = _e281.y;
    color[2u] = _e281.z;
    let _e288 = glitch;
    let _e289 = reveal;
    oldReturn = (_e288 * (1f - smoothstep(0.94f, 1f, _e289)));
    let _e293 = localReveal;
    let _e300 = oldReturn;
    oldReturn = (_e300 * (0.18f + (0.52f * (1f - (abs((_e293 - 0.5f)) * 2f)))));
    let _e302 = color;
    let _e304 = oldClip;
    let _e306 = oldReturn;
    let _e308 = uniforms.ghostAmount;
    let _e311 = mix(_e302.xyz, _e304.xyz, vec3((_e306 * _e308)));
    color[0u] = _e311.x;
    color[1u] = _e311.y;
    color[2u] = _e311.z;
    let _e319 = (*uv_6)[1u];
    let _e320 = f_3;
    lines = sin(((_e319 + (_e320 * 0.017f)) * 1080f));
    let _e325 = lines;
    let _e327 = uniforms.scanline;
    let _e329 = glitch;
    let _e331 = color;
    let _e334 = (_e331.xyz + vec3(((_e325 * _e327) * _e329)));
    color[0u] = _e334.x;
    color[1u] = _e334.y;
    color[2u] = _e334.z;
    let _e341 = f_3;
    param_30 = vec2<f32>(_e341, 12.4f);
    let _e343 = hash12((&param_30));
    let _e346 = glitch;
    exposurePulse = (((_e343 - 0.35f) * 0.1f) * _e346);
    let _e348 = exposurePulse;
    let _e349 = color;
    let _e352 = (_e349.xyz + vec3(_e348));
    color[0u] = _e352.x;
    color[1u] = _e352.y;
    color[2u] = _e352.z;
    let _e360 = color[0u];
    param_31 = _e360;
    let _e361 = sat((&param_31));
    let _e363 = color[1u];
    param_32 = _e363;
    let _e364 = sat((&param_32));
    let _e366 = color[2u];
    param_33 = _e366;
    let _e367 = sat((&param_33));
    let _e369 = color[3u];
    return vec4<f32>(_e361, _e364, _e367, _e369);
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.frameRate = params.frame_rate;
    uniforms.rgbOffset = params.rgb_offset;
    uniforms.blockAmount = params.block_amount;
    uniforms.ghostAmount = params.ghost_amount;
    uniforms.redCyan = params.red_cyan;
    uniforms.scanline = params.scanline;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
