// Adapted from gl-transitions@3.7.0 (Photocopy)
struct Params {
    copies: f32,
    loss: f32,
    toner: vec4<f32>,
    lamp: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    copies: f32,
    loss: f32,
    toner: vec4<f32>,
    lamp: vec4<f32>,
}

var<private> uniforms: GlUniforms;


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

fn mirror(v: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e52 = (*v);
    let _e53 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e52 - (floor((_e52 / _e53)) * _e53)))));
}

fn h2(p: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e53 = (*p);
    p3_ = fract((_e53.xyx * 0.1031f));
    let _e57 = p3_;
    let _e58 = p3_;
    let _e63 = p3_;
    p3_ = (_e63 + vec3(dot(_e57, (_e58.yzx + vec3(33.33f)))));
    let _e67 = p3_[0u];
    let _e69 = p3_[1u];
    let _e72 = p3_[2u];
    return fract(((_e67 + _e69) * _e72));
}

fn copyOf(uv_2: ptr<function, vec2<f32>>, gen: ptr<function, f32>, k: ptr<function, f32>, incoming: ptr<function, bool>) -> vec3<f32> {
    var a: f32;
    var param: vec2<f32>;
    var off: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var z: f32;
    var p_1: vec2<f32>;
    var s: vec2<f32>;
    var c: vec3<f32>;
    var local: vec3<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<f32>;
    var param_5: vec2<f32>;
    var param_6: vec2<f32>;
    var o: vec2<f32>;
    var outside: f32;
    var l: f32;
    var w: f32;
    var cell: vec2<f32>;
    var grain: f32;
    var param_7: vec2<f32>;
    var bw: f32;
    var printed: vec3<f32>;
    var col: vec3<f32>;
    var dust: f32;
    var param_8: vec2<f32>;
    var streak: f32;
    var param_9: vec2<f32>;

    let _e83 = (*k);
    param = vec2<f32>(_e83, 3f);
    let _e85 = h2((&param));
    let _e88 = (*gen);
    a = (((_e85 - 0.5f) * 0.09f) * _e88);
    let _e90 = (*k);
    param_1 = vec2<f32>(_e90, 7f);
    let _e92 = h2((&param_1));
    let _e93 = (*k);
    param_2 = vec2<f32>(_e93, 9f);
    let _e95 = h2((&param_2));
    let _e100 = (*gen);
    off = (((vec2<f32>(_e92, _e95) - vec2(0.5f)) * 0.07f) * _e100);
    let _e102 = (*gen);
    z = (1f - (0.05f * _e102));
    let _e105 = (*uv_2);
    let _e109 = uniforms.ratio;
    p_1 = ((_e105 - vec2(0.5f)) * vec2<f32>(_e109, 1f));
    let _e112 = a;
    let _e114 = a;
    let _e116 = a;
    let _e119 = a;
    let _e124 = p_1;
    let _e126 = z;
    p_1 = ((mat2x2<f32>(vec2<f32>(cos(_e112), sin(_e114)), vec2<f32>(-(sin(_e116)), cos(_e119))) * _e124) / vec2(_e126));
    let _e129 = p_1;
    let _e131 = uniforms.ratio;
    let _e136 = off;
    s = (((_e129 / vec2<f32>(_e131, 1f)) + vec2(0.5f)) + _e136);
    let _e138 = (*incoming);
    if _e138 {
        let _e139 = s;
        param_3 = _e139;
        let _e140 = mirror((&param_3));
        param_4 = _e140;
        let _e141 = getToColor((&param_4));
        local = _e141.xyz;
    } else {
        let _e143 = s;
        param_5 = _e143;
        let _e144 = mirror((&param_5));
        param_6 = _e144;
        let _e145 = getFromColor((&param_6));
        local = _e145.xyz;
    }
    let _e147 = local;
    c = _e147;
    let _e148 = s;
    let _e150 = s;
    o = max(-(_e148), (_e150 - vec2(1f)));
    let _e155 = o[0u];
    let _e157 = o[1u];
    outside = smoothstep(-0.004f, 0.004f, max(_e155, _e157));
    let _e160 = c;
    l = dot(_e160, vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e162 = (*gen);
    w = mix(0.5f, 0.07f, _e162);
    let _e164 = (*uv_2);
    let _e166 = uniforms.ratio;
    cell = (_e164 * vec2<f32>(_e166, 1f));
    let _e169 = cell;
    let _e172 = (*k);
    param_7 = (floor((_e169 * 420f)) + vec2(_e172));
    let _e175 = h2((&param_7));
    grain = (_e175 - 0.5f);
    let _e177 = w;
    let _e179 = w;
    let _e181 = l;
    let _e182 = (*gen);
    let _e184 = grain;
    bw = smoothstep((0.52f - _e177), (0.52f + _e179), (_e181 + ((0.18f * _e182) * _e184)));
    let _e189 = uniforms.toner;
    let _e191 = bw;
    printed = mix(_e189.xyz, vec3<f32>(0.97f, 0.97f, 0.95f), vec3(_e191));
    let _e194 = c;
    let _e195 = printed;
    let _e196 = (*gen);
    col = mix(_e194, _e195, vec3(smoothstep(0f, 0.7f, _e196)));
    let _e200 = col;
    let _e202 = uniforms.toner;
    let _e204 = outside;
    let _e205 = (*gen);
    col = mix(_e200, _e202.xyz, vec3((_e204 * smoothstep(0f, 0.3f, _e205))));
    let _e210 = (*gen);
    let _e213 = cell;
    let _e216 = (*k);
    param_8 = (floor((_e213 * 260f)) + vec2((_e216 * 13f)));
    let _e220 = h2((&param_8));
    dust = step((1f - (0.012f * _e210)), _e220);
    let _e222 = col;
    let _e224 = uniforms.toner;
    let _e226 = dust;
    col = mix(_e222, _e224.xyz, vec3(_e226));
    let _e230 = (*uv_2)[0u];
    let _e233 = (*k);
    param_9 = vec2<f32>(floor((_e230 * 400f)), _e233);
    let _e235 = h2((&param_9));
    let _e237 = (*gen);
    streak = (smoothstep(0.985f, 1f, _e235) * _e237);
    let _e239 = col;
    let _e241 = uniforms.toner;
    let _e243 = streak;
    return mix(_e239, _e241.xyz, vec3((0.6f * _e243)));
}

fn gl_transition(uv_3: ptr<function, vec2<f32>>) -> vec4<f32> {
    var n: f32;
    var s_1: f32;
    var k_1: f32;
    var f: f32;
    var stepped: f32;
    var gen_1: f32;
    var local_1: f32;
    var inc: bool;
    var col_1: vec3<f32>;
    var local_2: f32;
    var param_10: vec2<f32>;
    var param_11: f32;
    var param_12: f32;
    var param_13: bool;
    var flash: f32;
    var local_3: f32;
    var param_14: vec2<f32>;
    var param_15: vec2<f32>;

    let _e71 = uniforms.copies;
    n = _e71;
    let _e73 = uniforms.progress;
    let _e75 = n;
    s_1 = ((_e73 * 2f) * _e75);
    let _e77 = s_1;
    k_1 = floor(_e77);
    let _e79 = s_1;
    f = fract(_e79);
    let _e81 = k_1;
    let _e82 = f;
    let _e85 = n;
    stepped = ((_e81 + smoothstep(0f, 0.25f, _e82)) / _e85);
    let _e88 = uniforms.progress;
    if (_e88 < 0.5f) {
        let _e90 = stepped;
        local_1 = _e90;
    } else {
        let _e91 = stepped;
        local_1 = (2f - _e91);
    }
    let _e93 = local_1;
    let _e95 = uniforms.loss;
    gen_1 = min((_e93 * _e95), 1f);
    let _e99 = uniforms.progress;
    inc = (_e99 >= 0.5f);
    let _e101 = inc;
    if _e101 {
        let _e102 = n;
        let _e104 = k_1;
        local_2 = ((2f * _e102) - _e104);
    } else {
        let _e106 = k_1;
        local_2 = (_e106 + 1f);
    }
    let _e108 = (*uv_3);
    param_10 = _e108;
    let _e109 = gen_1;
    param_11 = _e109;
    let _e110 = local_2;
    param_12 = _e110;
    let _e111 = inc;
    param_13 = _e111;
    let _e112 = copyOf((&param_10), (&param_11), (&param_12), (&param_13));
    col_1 = _e112;
    let _e113 = f;
    let _e116 = f;
    let _e120 = uniforms.progress;
    flash = (((1f - smoothstep(0f, 0.25f, _e113)) * smoothstep(0f, 0.03f, _e116)) * sin((3.14159f * _e120)));
    let _e124 = col_1;
    let _e126 = uniforms.lamp;
    let _e130 = uniforms.lamp[3u];
    let _e131 = flash;
    col_1 = mix(_e124, _e126.xyz, vec3((_e130 * _e131)));
    let _e135 = col_1;
    let _e136 = inc;
    if _e136 {
        let _e137 = (*uv_3);
        param_14 = _e137;
        let _e138 = getToColor((&param_14));
        local_3 = _e138.w;
    } else {
        let _e140 = (*uv_3);
        param_15 = _e140;
        let _e141 = getFromColor((&param_15));
        local_3 = _e141.w;
    }
    let _e143 = local_3;
    return vec4<f32>(_e135.x, _e135.y, _e135.z, _e143);
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.copies = params.copies;
    uniforms.loss = params.loss;
    uniforms.toner = params.toner;
    uniforms.lamp = params.lamp;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
