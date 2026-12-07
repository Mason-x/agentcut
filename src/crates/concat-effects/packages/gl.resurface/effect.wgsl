// Adapted from gl-transitions@3.7.0 (Resurface)
struct Params {
    laps: f32,
    gloss: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    laps: f32,
    gloss: f32,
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

fn lapPos(q: ptr<function, vec2<f32>>, k: ptr<function, f32>, bw: ptr<function, f32>) -> f32 {
    var inset: f32;
    var h: vec2<f32>;
    var per: f32;
    var s: f32;
    var local: f32;
    var local_1: f32;

    let _e50 = (*k);
    let _e52 = (*bw);
    inset = ((_e50 + 0.5f) * _e52);
    let _e55 = uniforms.ratio;
    let _e58 = inset;
    h = max((vec2<f32>((0.5f * _e55), 0.5f) - vec2(_e58)), vec2<f32>(0.001f, 0.001f));
    let _e63 = h[0u];
    let _e65 = h[1u];
    per = (4f * (_e63 + _e65));
    let _e69 = (*q)[1u];
    let _e73 = uniforms.ratio;
    let _e76 = (*q)[0u];
    if ((0.5f - abs(_e69)) < ((0.5f * _e73) - abs(_e76))) {
        let _e81 = (*q)[1u];
        if (_e81 < 0f) {
            let _e84 = (*q)[0u];
            let _e86 = h[0u];
            let _e89 = h[0u];
            local = clamp((_e84 + _e86), 0f, (2f * _e89));
        } else {
            let _e93 = h[0u];
            let _e96 = h[1u];
            let _e100 = h[0u];
            let _e102 = (*q)[0u];
            let _e105 = h[0u];
            local = (((2f * _e93) + (2f * _e96)) + clamp((_e100 - _e102), 0f, (2f * _e105)));
        }
        let _e109 = local;
        s = _e109;
    } else {
        let _e111 = (*q)[0u];
        if (_e111 > 0f) {
            let _e114 = h[0u];
            let _e117 = (*q)[1u];
            let _e119 = h[1u];
            let _e122 = h[1u];
            local_1 = ((2f * _e114) + clamp((_e117 + _e119), 0f, (2f * _e122)));
        } else {
            let _e127 = h[0u];
            let _e130 = h[1u];
            let _e134 = h[1u];
            let _e136 = (*q)[1u];
            let _e139 = h[1u];
            local_1 = (((4f * _e127) + (2f * _e130)) + clamp((_e134 - _e136), 0f, (2f * _e139)));
        }
        let _e143 = local_1;
        s = _e143;
    }
    let _e144 = (*k);
    let _e145 = s;
    let _e147 = h[0u];
    let _e148 = (_e145 - _e147);
    let _e149 = per;
    let _e154 = per;
    return (_e144 + ((_e148 - (floor((_e148 / _e149)) * _e149)) / _e154));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p: f32;
    var q_1: vec2<f32>;
    var n: f32;
    var bw_1: f32;
    var edge: f32;
    var f: f32;
    var k_1: f32;
    var fr: f32;
    var head: f32;
    var w: f32;
    var s0_: f32;
    var param: vec2<f32>;
    var param_1: f32;
    var param_2: f32;
    var kn: f32;
    var s1_: f32;
    var param_3: vec2<f32>;
    var param_4: f32;
    var param_5: f32;
    var px: f32;
    var bl: f32;
    var local_2: f32;
    var s_1: f32;
    var flip: f32;
    var age: f32;
    var wet: f32;
    var a: vec4<f32>;
    var param_6: vec2<f32>;
    var rip: vec2<f32>;
    var b: vec4<f32>;
    var param_7: vec2<f32>;
    var sheen: f32;
    var wb: vec3<f32>;
    var sq: f32;
    var squeegee: vec3<f32>;
    var col: vec3<f32>;

    let _e79 = uniforms.progress;
    p = _e79;
    let _e80 = (*uv_2);
    let _e84 = uniforms.ratio;
    q_1 = ((_e80 - vec2(0.5f)) * vec2<f32>(_e84, 1f));
    let _e88 = uniforms.laps;
    n = max(floor((_e88 + 0.5f)), 1f);
    let _e93 = uniforms.ratio;
    let _e96 = n;
    bw_1 = ((0.5f * min(_e93, 1f)) / _e96);
    let _e99 = uniforms.ratio;
    let _e102 = q_1[0u];
    let _e106 = q_1[1u];
    edge = min(((0.5f * _e99) - abs(_e102)), (0.5f - abs(_e106)));
    let _e110 = edge;
    let _e111 = bw_1;
    f = (_e110 / _e111);
    let _e113 = f;
    let _e115 = n;
    k_1 = min(floor(_e113), (_e115 - 1f));
    let _e118 = f;
    let _e119 = k_1;
    fr = (_e118 - _e119);
    let _e121 = n;
    let _e123 = p;
    let _e124 = p;
    let _e125 = p;
    let _e127 = p;
    head = (((_e121 + 0.12f) * mix(_e123, ((_e124 * _e125) * (3f - (2f * _e127))), 0.5f)) - 0.06f);
    w = 0.012f;
    let _e134 = q_1;
    param = _e134;
    let _e135 = k_1;
    param_1 = _e135;
    let _e136 = bw_1;
    param_2 = _e136;
    let _e137 = lapPos((&param), (&param_1), (&param_2));
    s0_ = _e137;
    let _e138 = k_1;
    let _e139 = fr;
    let _e143 = n;
    kn = clamp((_e138 + select(1f, -1f, (_e139 < 0.5f))), 0f, (_e143 - 1f));
    let _e146 = q_1;
    param_3 = _e146;
    let _e147 = kn;
    param_4 = _e147;
    let _e148 = bw_1;
    param_5 = _e148;
    let _e149 = lapPos((&param_3), (&param_4), (&param_5));
    s1_ = _e149;
    let _e150 = bw_1;
    px = (0.002f / _e150);
    let _e152 = kn;
    let _e153 = k_1;
    if (_e152 != _e153) {
        let _e155 = px;
        let _e156 = fr;
        let _e157 = fr;
        local_2 = (0.5f - (0.5f * smoothstep(0f, _e155, min(_e156, (1f - _e157)))));
    } else {
        local_2 = 0f;
    }
    let _e163 = local_2;
    bl = _e163;
    let _e164 = s0_;
    let _e165 = s1_;
    let _e166 = bl;
    s_1 = mix(_e164, _e165, _e166);
    let _e168 = w;
    let _e170 = w;
    let _e171 = head;
    let _e172 = s_1;
    flip = smoothstep(-(_e168), _e170, (_e171 - _e172));
    let _e175 = head;
    let _e176 = s_1;
    age = max((_e175 - _e176), 0f);
    let _e180 = uniforms.gloss;
    let _e181 = age;
    let _e186 = flip;
    let _e188 = p;
    wet = (((_e180 * exp((-(_e181) * 2.2f))) * _e186) * (1f - smoothstep(0.75f, 1f, _e188)));
    let _e192 = (*uv_2);
    param_6 = _e192;
    let _e193 = getFromColor((&param_6));
    a = _e193;
    let _e194 = wet;
    let _e197 = q_1[1u];
    let _e199 = p;
    let _e204 = q_1[0u];
    rip = (vec2<f32>(sin(((140f * _e197) + (30f * _e199))), cos((120f * _e204))) * (0.004f * _e194));
    let _e209 = (*uv_2);
    let _e210 = rip;
    param_7 = (vec2(1f) - abs((vec2(1f) - abs((_e209 + _e210)))));
    let _e218 = getToColor((&param_7));
    b = _e218;
    let _e220 = q_1[0u];
    let _e222 = q_1[1u];
    sheen = (0.5f + (0.5f * sin((5f * (_e220 - (0.6f * _e222))))));
    let _e229 = b;
    let _e231 = wet;
    let _e232 = sheen;
    wb = mix(_e229.xyz, vec3<f32>(0.9f, 0.95f, 1f), vec3((_e231 * (0.15f + (0.3f * _e232)))));
    let _e238 = head;
    let _e239 = s_1;
    let _e241 = w;
    sq = ((_e238 - _e239) / (2.5f * _e241));
    let _e244 = sq;
    let _e246 = sq;
    let _e251 = p;
    squeegee = (((vec3<f32>(1f, 1f, 1f) * exp((-(_e244) * _e246))) * 0.6f) * (1f - smoothstep(0.9f, 1f, _e251)));
    let _e255 = a;
    let _e257 = wb;
    let _e258 = flip;
    let _e261 = squeegee;
    let _e262 = flip;
    col = (mix(_e255.xyz, _e257, vec3(_e258)) + (_e261 * _e262));
    let _e265 = col;
    let _e267 = min(_e265, vec3(1f));
    let _e269 = a[3u];
    let _e271 = b[3u];
    let _e272 = flip;
    return vec4<f32>(_e267.x, _e267.y, _e267.z, mix(_e269, _e271, _e272));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.laps = params.laps;
    uniforms.gloss = params.gloss;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
