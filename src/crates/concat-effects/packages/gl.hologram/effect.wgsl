// Adapted from gl-transitions@3.7.0 (Hologram)
struct Params {
    tint: vec4<f32>,
    background: vec4<f32>,
    scanlines: f32,
    jitter: f32,
    flicker: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    tint: vec3<f32>,
    background: vec4<f32>,
    scanlines: f32,
    jitter: f32,
    flicker: f32,
}

var<private> uniforms: GlUniforms;


fn premultiplied(c: ptr<function, vec4<f32>>) -> vec4<f32> {
    let _e60 = (*c);
    let _e63 = (*c)[3u];
    let _e64 = (_e60.xyz * _e63);
    let _e66 = (*c)[3u];
    return vec4<f32>(_e64.x, _e64.y, _e64.z, _e66);
}

fn gl_luma(c_1: ptr<function, vec3<f32>>) -> f32 {
    let _e60 = (*c_1);
    return dot(_e60, vec3<f32>(0.299f, 0.587f, 0.114f));
}

fn getFromColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn getToColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn source(uv_2: ptr<function, vec2<f32>>, m: ptr<function, f32>) -> vec4<f32> {
    var local: vec4<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;

    let _e64 = (*m);
    if (_e64 > 0.5f) {
        let _e66 = (*uv_2);
        param = _e66;
        let _e67 = getToColor((&param));
        local = _e67;
    } else {
        let _e68 = (*uv_2);
        param_1 = _e68;
        let _e69 = getFromColor((&param_1));
        local = _e69;
    }
    let _e70 = local;
    return _e70;
}

fn gl_hash(p: ptr<function, vec2<f32>>) -> f32 {
    let _e60 = (*p);
    (*p) = fract((_e60 * vec2<f32>(443.897f, 441.423f)));
    let _e63 = (*p);
    let _e64 = (*p);
    let _e69 = (*p);
    (*p) = (_e69 + vec2(dot(_e63, (_e64.yx + vec2(19.19f)))));
    let _e73 = (*p)[0u];
    let _e75 = (*p)[1u];
    let _e78 = (*p)[0u];
    return fract(((_e73 + _e75) * _e78));
}

fn gl_transition(uv_3: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p_1: f32;
    var h: f32;
    var b: f32;
    var f: f32;
    var band: f32;
    var jump: f32;
    var param_2: vec2<f32>;
    var offset: f32;
    var param_3: vec2<f32>;
    var q: vec2<f32>;
    var m_1: f32;
    var param_4: vec2<f32>;
    var c_2: vec4<f32>;
    var param_5: vec2<f32>;
    var param_6: f32;
    var dx: vec2<f32>;
    var l: f32;
    var param_7: vec3<f32>;
    var cr: vec4<f32>;
    var param_8: vec2<f32>;
    var param_9: f32;
    var cb: vec4<f32>;
    var param_10: vec2<f32>;
    var param_11: f32;
    var lr: f32;
    var param_12: vec3<f32>;
    var lb: f32;
    var param_13: vec3<f32>;
    var g: vec3<f32>;
    var holo: vec3<f32>;
    var roll: f32;
    var inside: f32;
    var lines: f32;
    var vis: f32;
    var param_14: vec2<f32>;
    var gap: f32;
    var param_15: vec2<f32>;
    var layer: vec4<f32>;
    var plain: vec4<f32>;
    var param_16: vec2<f32>;
    var param_17: f32;
    var param_18: vec4<f32>;
    var back: vec4<f32>;
    var param_19: vec4<f32>;
    var holoColor: vec4<f32>;
    var param_20: vec4<f32>;
    var o: vec4<f32>;
    var local_1: vec4<f32>;

    let _e109 = uniforms.progress;
    p_1 = _e109;
    let _e110 = p_1;
    let _e112 = p_1;
    h = (smoothstep(0f, 0.3f, _e110) * (1f - smoothstep(0.7f, 1f, _e112)));
    let _e116 = p_1;
    b = smoothstep(0f, 1f, (1f - (abs((_e116 - 0.5f)) / 0.22f)));
    let _e122 = p_1;
    f = floor((_e122 * 32f));
    let _e126 = (*uv_3)[1u];
    band = floor((_e126 * 36f));
    let _e129 = b;
    let _e132 = h;
    let _e135 = band;
    let _e136 = f;
    param_2 = vec2<f32>(_e135, _e136);
    let _e138 = gl_hash((&param_2));
    jump = step((1f - ((0.2f + (0.6f * _e129)) * _e132)), _e138);
    let _e140 = band;
    let _e141 = f;
    param_3 = vec2<f32>(_e140, (_e141 + 0.37f));
    let _e144 = gl_hash((&param_3));
    let _e148 = uniforms.jitter;
    let _e150 = jump;
    let _e152 = b;
    offset = (((((_e144 - 0.5f) * 2f) * _e148) * _e150) * (0.3f + (0.7f * _e152)));
    let _e157 = (*uv_3)[1u];
    let _e159 = f;
    let _e164 = h;
    let _e166 = offset;
    offset = (_e166 + ((sin(((_e157 * 23f) + (_e159 * 1.7f))) * 0.0015f) * _e164));
    let _e168 = (*uv_3);
    let _e169 = offset;
    q = (_e168 + vec2<f32>(_e169, 0f));
    let _e173 = (*uv_3)[1u];
    param_4 = vec2<f32>(floor((_e173 * 24f)), 7f);
    let _e177 = gl_hash((&param_4));
    let _e178 = p_1;
    m_1 = step(_e177, ((_e178 - 0.35f) / 0.3f));
    let _e182 = q;
    param_5 = clamp(_e182, vec2(0f), vec2(1f));
    let _e186 = m_1;
    param_6 = _e186;
    let _e187 = source((&param_5), (&param_6));
    c_2 = _e187;
    let _e188 = b;
    dx = vec2<f32>((0.003f + (0.01f * _e188)), 0f);
    let _e192 = c_2;
    param_7 = _e192.xyz;
    let _e194 = gl_luma((&param_7));
    l = _e194;
    let _e195 = q;
    let _e196 = dx;
    param_8 = clamp((_e195 + _e196), vec2(0f), vec2(1f));
    let _e201 = m_1;
    param_9 = _e201;
    let _e202 = source((&param_8), (&param_9));
    cr = _e202;
    let _e203 = q;
    let _e204 = dx;
    param_10 = clamp((_e203 - _e204), vec2(0f), vec2(1f));
    let _e209 = m_1;
    param_11 = _e209;
    let _e210 = source((&param_10), (&param_11));
    cb = _e210;
    let _e211 = cr;
    param_12 = _e211.xyz;
    let _e213 = gl_luma((&param_12));
    let _e215 = cr[3u];
    lr = (_e213 * _e215);
    let _e217 = cb;
    param_13 = _e217.xyz;
    let _e219 = gl_luma((&param_13));
    let _e221 = cb[3u];
    lb = (_e219 * _e221);
    let _e223 = lr;
    let _e224 = l;
    let _e225 = lb;
    g = smoothstep(vec3(0.05f), vec3(0.9f), vec3<f32>(_e223, _e224, _e225));
    let _e231 = uniforms.tint;
    let _e232 = g;
    let _e237 = g;
    let _e239 = g;
    let _e241 = g;
    holo = ((_e231 * (vec3(0.06f) + (_e232 * 1.25f))) + (((_e237 * 0.45f) * _e239) * _e241));
    let _e245 = (*uv_3)[1u];
    let _e246 = p_1;
    roll = fract((_e245 + (2f * _e246)));
    let _e251 = uniforms.tint;
    let _e253 = roll;
    let _e256 = roll;
    let _e260 = holo;
    holo = (_e260 + (((_e251 * 0.35f) * smoothstep(0.85f, 1f, _e253)) * (1f - smoothstep(0.98f, 1f, _e256))));
    let _e262 = holo;
    holo = clamp(_e262, vec3(0f), vec3(1f));
    let _e267 = q[0u];
    let _e270 = q[0u];
    inside = (step(0f, _e267) * step(_e270, 1f));
    let _e274 = (*uv_3)[1u];
    let _e276 = uniforms.scanlines;
    let _e278 = p_1;
    lines = (0.5f + (0.5f * sin(((((_e274 * _e276) - (_e278 * 6f)) * 2f) * 3.1415927f))));
    let _e286 = lines;
    let _e289 = h;
    vis = mix(1f, (0.15f + (0.85f * _e286)), _e289);
    let _e292 = uniforms.flicker;
    let _e293 = b;
    let _e297 = f;
    param_14 = vec2<f32>(_e297, 3.1f);
    let _e299 = gl_hash((&param_14));
    let _e301 = h;
    let _e304 = vis;
    vis = (_e304 * (1f - (((_e292 * (0.25f + (0.75f * _e293))) * _e299) * _e301)));
    let _e307 = (*uv_3)[1u];
    let _e310 = f;
    param_15 = vec2<f32>(floor((_e307 * 90f)), (_e310 + 0.71f));
    let _e313 = gl_hash((&param_15));
    let _e315 = uniforms.flicker;
    let _e317 = b;
    gap = step(_e313, ((_e315 * 0.45f) * _e317));
    let _e320 = gap;
    let _e322 = vis;
    vis = (_e322 * (1f - _e320));
    let _e324 = holo;
    let _e326 = c_2[3u];
    let _e327 = vis;
    let _e329 = inside;
    layer = vec4<f32>(_e324.x, _e324.y, _e324.z, ((_e326 * _e327) * _e329));
    let _e335 = (*uv_3);
    param_16 = _e335;
    let _e336 = m_1;
    param_17 = _e336;
    let _e337 = source((&param_16), (&param_17));
    param_18 = _e337;
    let _e338 = premultiplied((&param_18));
    plain = _e338;
    let _e340 = uniforms.background;
    let _e341 = _e340.xyz;
    let _e344 = uniforms.background[3u];
    let _e346 = plain[3u];
    let _e348 = layer[3u];
    param_19 = vec4<f32>(_e341.x, _e341.y, _e341.z, (_e344 * max(_e346, _e348)));
    let _e355 = premultiplied((&param_19));
    back = _e355;
    let _e356 = layer;
    param_20 = _e356;
    let _e357 = premultiplied((&param_20));
    let _e358 = back;
    let _e360 = layer[3u];
    holoColor = (_e357 + (_e358 * (1f - _e360)));
    let _e364 = plain;
    let _e365 = holoColor;
    let _e366 = h;
    o = mix(_e364, _e365, vec4(_e366));
    let _e370 = o[3u];
    if (_e370 > 0f) {
        let _e372 = o;
        let _e375 = o[3u];
        let _e377 = (_e372.xyz / vec3(_e375));
        let _e379 = o[3u];
        local_1 = vec4<f32>(_e377.x, _e377.y, _e377.z, _e379);
    } else {
        local_1 = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e384 = local_1;
    return _e384;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.tint = params.tint.rgb;
    uniforms.background = params.background;
    uniforms.scanlines = params.scanlines;
    uniforms.jitter = params.jitter;
    uniforms.flicker = params.flicker;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
