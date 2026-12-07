// Adapted from gl-transitions@3.7.0 (PrimaryLights)
struct Params {
    darkness: f32,
    softness: f32,
    glow: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    darkness: f32,
    softness: f32,
    glow: f32,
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

fn beam(p: ptr<function, vec2<f32>>, k: ptr<function, f32>, t: ptr<function, f32>, size: ptr<function, f32>, s: ptr<function, f32>, g: ptr<function, f32>, far: ptr<function, f32>) -> vec3<f32> {
    var u: f32;
    var v: f32;
    var travel: f32;
    var a: f32;
    var c: vec2<f32>;
    var r: f32;
    var l: f32;
    var d: f32;
    var m: f32;
    var hot: f32;
    var halo: f32;

    let _e56 = (*t);
    let _e57 = (*k);
    u = clamp(((_e56 - (0.06f * _e57)) / 0.62f), 0f, 1f);
    let _e62 = u;
    v = (1f - _e62);
    let _e64 = v;
    let _e65 = v;
    let _e67 = v;
    let _e70 = u;
    let _e74 = u;
    let _e76 = v;
    travel = ((1f - ((_e64 * _e65) * _e67)) - (((0.9f * sin((3.1415927f * _e70))) * _e74) * _e76));
    let _e79 = (*k);
    let _e84 = travel;
    a = ((3.1415927f * (0.5f + ((2f * _e79) / 3f))) + (0.6f * _e84));
    let _e88 = uniforms.ratio;
    let _e91 = a;
    let _e93 = a;
    let _e96 = (*far);
    let _e97 = (*size);
    let _e101 = travel;
    c = (vec2<f32>((0.5f * _e88), 0.5f) + ((vec2<f32>(cos(_e91), sin(_e93)) * (_e96 + (0.4f * _e97))) * (1f - _e101)));
    let _e105 = (*size);
    let _e107 = u;
    let _e110 = (*far);
    let _e111 = (*s);
    let _e114 = (*g);
    r = mix(((0.38f * _e105) * smoothstep(0f, 0.25f, _e107)), (_e110 + (2f * _e111)), _e114);
    let _e116 = (*p);
    let _e117 = c;
    l = length((_e116 - _e117));
    let _e120 = l;
    let _e121 = r;
    d = (_e120 - _e121);
    let _e123 = (*s);
    let _e125 = (*s);
    let _e126 = d;
    let _e127 = (*s);
    let _e128 = (*t);
    m = (1f - smoothstep(-(_e123), _e125, (_e126 + (_e127 * (1f - (2f * smoothstep(0.9f, 1f, _e128)))))));
    let _e136 = l;
    let _e137 = r;
    hot = (1f + (0.35f * (1f - smoothstep(0f, 1f, (_e136 / max(_e137, 0.001f))))));
    let _e144 = d;
    let _e148 = (*size);
    let _e151 = m;
    let _e154 = r;
    halo = ((exp(((-(max(_e144, 0f)) * 6f) / _e148)) * (1f - _e151)) * smoothstep(0f, 0.1f, _e154));
    let _e157 = m;
    let _e158 = m;
    let _e159 = hot;
    let _e161 = halo;
    return vec3<f32>(_e157, (_e158 * _e159), _e161);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p_1: vec2<f32>;
    var size_1: f32;
    var s_1: f32;
    var g_1: f32;
    var far_1: f32;
    var R: vec3<f32>;
    var param: vec2<f32>;
    var param_1: f32;
    var param_2: f32;
    var param_3: f32;
    var param_4: f32;
    var param_5: f32;
    var param_6: f32;
    var G: vec3<f32>;
    var param_7: vec2<f32>;
    var param_8: f32;
    var param_9: f32;
    var param_10: f32;
    var param_11: f32;
    var param_12: f32;
    var param_13: f32;
    var B: vec3<f32>;
    var param_14: vec2<f32>;
    var param_15: f32;
    var param_16: f32;
    var param_17: f32;
    var param_18: f32;
    var param_19: f32;
    var param_20: f32;
    var m_1: vec3<f32>;
    var a_1: vec4<f32>;
    var param_21: vec2<f32>;
    var b: vec4<f32>;
    var param_22: vec2<f32>;
    var lit: f32;
    var env: f32;
    var dim: f32;
    var settle: f32;
    var base: vec3<f32>;
    var light: vec3<f32>;
    var haze: vec3<f32>;
    var cover: f32;
    var alpha: f32;
    var pre: vec3<f32>;
    var c_1: vec3<f32>;
    var local: vec3<f32>;

    let _e86 = (*uv_2)[0u];
    let _e88 = uniforms.ratio;
    let _e91 = (*uv_2)[1u];
    p_1 = vec2<f32>((_e86 * _e88), _e91);
    let _e94 = uniforms.ratio;
    size_1 = min(1f, (1.25f * _e94));
    let _e98 = uniforms.softness;
    let _e99 = size_1;
    s_1 = max((_e98 * _e99), 0.002f);
    let _e103 = uniforms.progress;
    g_1 = smoothstep(0.6f, 0.97f, _e103);
    let _e106 = uniforms.ratio;
    far_1 = (0.5f * length(vec2<f32>(_e106, 1f)));
    let _e110 = p_1;
    param = _e110;
    param_1 = 0f;
    let _e112 = uniforms.progress;
    param_2 = _e112;
    let _e113 = size_1;
    param_3 = _e113;
    let _e114 = s_1;
    param_4 = _e114;
    let _e115 = g_1;
    param_5 = _e115;
    let _e116 = far_1;
    param_6 = _e116;
    let _e117 = beam((&param), (&param_1), (&param_2), (&param_3), (&param_4), (&param_5), (&param_6));
    R = _e117;
    let _e118 = p_1;
    param_7 = _e118;
    param_8 = 1f;
    let _e120 = uniforms.progress;
    param_9 = _e120;
    let _e121 = size_1;
    param_10 = _e121;
    let _e122 = s_1;
    param_11 = _e122;
    let _e123 = g_1;
    param_12 = _e123;
    let _e124 = far_1;
    param_13 = _e124;
    let _e125 = beam((&param_7), (&param_8), (&param_9), (&param_10), (&param_11), (&param_12), (&param_13));
    G = _e125;
    let _e126 = p_1;
    param_14 = _e126;
    param_15 = 2f;
    let _e128 = uniforms.progress;
    param_16 = _e128;
    let _e129 = size_1;
    param_17 = _e129;
    let _e130 = s_1;
    param_18 = _e130;
    let _e131 = g_1;
    param_19 = _e131;
    let _e132 = far_1;
    param_20 = _e132;
    let _e133 = beam((&param_14), (&param_15), (&param_16), (&param_17), (&param_18), (&param_19), (&param_20));
    B = _e133;
    let _e135 = R[0u];
    let _e137 = G[0u];
    let _e139 = B[0u];
    m_1 = vec3<f32>(_e135, _e137, _e139);
    let _e141 = (*uv_2);
    param_21 = _e141;
    let _e142 = getFromColor((&param_21));
    a_1 = _e142;
    let _e143 = (*uv_2);
    param_22 = _e143;
    let _e144 = getToColor((&param_22));
    b = _e144;
    let _e146 = m_1[0u];
    let _e148 = m_1[1u];
    let _e150 = m_1[2u];
    lit = max(_e146, max(_e148, _e150));
    let _e154 = uniforms.progress;
    env = sin((3.1415927f * _e154));
    let _e158 = uniforms.progress;
    let _e161 = uniforms.progress;
    dim = (smoothstep(0f, 0.25f, _e158) * (1f - smoothstep(0.75f, 1f, _e161)));
    let _e166 = uniforms.progress;
    settle = smoothstep(0.85f, 1f, _e166);
    let _e168 = a_1;
    let _e171 = uniforms.darkness;
    let _e172 = dim;
    let _e176 = lit;
    base = ((_e168.xyz * (1f - (_e171 * _e172))) * (1f - (0.85f * _e176)));
    let _e181 = R[1u];
    let _e183 = G[1u];
    let _e185 = B[1u];
    let _e187 = m_1;
    let _e188 = settle;
    light = mix(vec3<f32>(_e181, _e183, _e185), _e187, vec3(_e188));
    let _e191 = env;
    let _e192 = light;
    let _e195 = b[3u];
    let _e198 = uniforms.glow;
    let _e201 = R[2u];
    let _e203 = G[2u];
    let _e205 = B[2u];
    let _e209 = a_1[3u];
    haze = ((((_e192 * 0.08f) * _e195) + ((vec3<f32>(_e201, _e203, _e205) * (0.5f * _e198)) * _e209)) * _e191);
    let _e214 = m_1[0u];
    let _e216 = m_1[1u];
    let _e219 = m_1[2u];
    let _e222 = settle;
    cover = mix((((_e214 + _e216) + _e219) / 3f), 1f, _e222);
    let _e225 = a_1[3u];
    let _e227 = b[3u];
    let _e228 = cover;
    alpha = mix(_e225, _e227, _e228);
    let _e230 = base;
    let _e232 = a_1[3u];
    let _e234 = light;
    let _e235 = b;
    let _e239 = b[3u];
    let _e242 = haze;
    let _e244 = b;
    let _e247 = b[3u];
    let _e249 = settle;
    pre = mix((((_e230 * _e232) + ((_e234 * _e235.xyz) * _e239)) + _e242), (_e244.xyz * _e247), vec3(_e249));
    let _e252 = alpha;
    if (_e252 > 0f) {
        let _e254 = pre;
        let _e255 = alpha;
        local = (_e254 / vec3(_e255));
    } else {
        let _e258 = a_1;
        let _e260 = b;
        let _e262 = cover;
        local = mix(_e258.xyz, _e260.xyz, vec3(_e262));
    }
    let _e265 = local;
    c_1 = _e265;
    let _e266 = c_1;
    let _e268 = min(_e266, vec3(1f));
    let _e269 = alpha;
    return vec4<f32>(_e268.x, _e268.y, _e268.z, _e269);
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.darkness = params.darkness;
    uniforms.softness = params.softness;
    uniforms.glow = params.glow;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
