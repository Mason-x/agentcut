// Adapted from gl-transitions@3.7.0 (Bleach)
struct Params {
    hold: f32,
    rings: f32,
    rust: vec4<f32>,
    cream: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    hold: f32,
    rings: f32,
    rust: vec4<f32>,
    cream: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn getToColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn gl_hash(p: ptr<function, vec2<f32>>) -> f32 {
    var q: vec3<f32>;

    let _e70 = (*p);
    q = fract((_e70.xyx * 0.1031f));
    let _e74 = q;
    let _e75 = q;
    let _e80 = q;
    q = (_e80 + vec3(dot(_e74, (_e75.yzx + vec3(33.33f)))));
    let _e84 = q[0u];
    let _e86 = q[1u];
    let _e89 = q[2u];
    return fract(((_e84 + _e86) * _e89));
}

fn noise(p_1: ptr<function, vec2<f32>>) -> f32 {
    var i: vec2<f32>;
    var f: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;

    let _e75 = (*p_1);
    i = floor(_e75);
    let _e77 = (*p_1);
    f = fract(_e77);
    let _e79 = f;
    let _e80 = f;
    let _e82 = f;
    f = ((_e79 * _e80) * (vec2(3f) - (_e82 * 2f)));
    let _e87 = i;
    param = _e87;
    let _e88 = gl_hash((&param));
    let _e89 = i;
    param_1 = (_e89 + vec2<f32>(1f, 0f));
    let _e91 = gl_hash((&param_1));
    let _e93 = f[0u];
    let _e95 = i;
    param_2 = (_e95 + vec2<f32>(0f, 1f));
    let _e97 = gl_hash((&param_2));
    let _e98 = i;
    param_3 = (_e98 + vec2(1f));
    let _e101 = gl_hash((&param_3));
    let _e103 = f[0u];
    let _e106 = f[1u];
    return mix(mix(_e88, _e91, _e93), mix(_e97, _e101, _e103), _e106);
}

fn gl_luma(c: ptr<function, vec3<f32>>) -> f32 {
    let _e69 = (*c);
    return dot(_e69, vec3<f32>(0.299f, 0.587f, 0.114f));
}

fn getFromColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn pathLight(S: ptr<function, vec2<f32>>, P: ptr<function, vec2<f32>>, R: ptr<function, vec2<f32>>, g: ptr<function, f32>) -> f32 {
    var side: vec2<f32>;
    var s: f32;
    var k: i32;
    var t: f32;
    var Q: vec2<f32>;
    var c_1: vec4<f32>;
    var param_4: vec2<f32>;
    var param_5: vec3<f32>;

    let _e81 = (*S)[1u];
    let _e83 = (*P)[1u];
    let _e86 = (*P)[0u];
    let _e88 = (*S)[0u];
    side = (normalize((vec2<f32>((_e81 - _e83), (_e86 - _e88)) + vec2(0.00001f))) * 0.012f);
    s = 0f;
    k = 0i;
    loop {
        let _e95 = k;
        if (_e95 < 12i) {
            let _e97 = k;
            t = ((f32(_e97) + 0.5f) / 12f);
            let _e101 = (*S);
            let _e102 = (*P);
            let _e103 = t;
            let _e106 = side;
            let _e107 = k;
            let _e108 = f32(_e107);
            let _e115 = t;
            Q = (mix(_e101, _e102, vec2(_e103)) + ((_e106 * ((_e108 - (floor((_e108 / 2f)) * 2f)) - 0.5f)) * _e115));
            let _e118 = Q;
            let _e119 = (*R);
            param_4 = clamp((_e118 / _e119), vec2(0f), vec2(1f));
            let _e124 = getFromColor((&param_4));
            c_1 = _e124;
            let _e125 = (*g);
            let _e126 = c_1;
            param_5 = _e126.xyz;
            let _e128 = gl_luma((&param_5));
            let _e130 = c_1[3u];
            let _e132 = s;
            s = (_e132 + mix(_e125, _e128, _e130));
            continue;
        } else {
            break;
        }
        continuing {
            let _e134 = k;
            k = (_e134 + 1i);
        }
    }
    let _e136 = s;
    return (_e136 / 12f);
}

fn arrival(P_1: ptr<function, vec2<f32>>, S_1: ptr<function, vec2<f32>>, R_1: ptr<function, vec2<f32>>, F: ptr<function, f32>, g_1: ptr<function, f32>, seed: ptr<function, f32>) -> f32 {
    var d: vec2<f32>;
    var r: f32;
    var param_6: vec2<f32>;
    var n: f32;
    var x: f32;
    var param_7: vec2<f32>;
    var param_8: vec2<f32>;
    var param_9: vec2<f32>;
    var param_10: f32;

    let _e83 = (*P_1);
    let _e84 = (*S_1);
    d = (_e83 - _e84);
    let _e86 = d;
    let _e88 = d;
    let _e93 = (*seed);
    param_6 = ((normalize((_e88 + vec2(0.00001f))) * 3f) + vec2(_e93));
    let _e96 = noise((&param_6));
    r = (length(_e86) * (0.88f + (0.24f * _e96)));
    let _e100 = r;
    let _e101 = (*F);
    n = clamp((_e100 / _e101), 0.0001f, 1f);
    let _e104 = (*S_1);
    param_7 = _e104;
    let _e105 = (*P_1);
    param_8 = _e105;
    let _e106 = (*R_1);
    param_9 = _e106;
    let _e107 = (*g_1);
    param_10 = _e107;
    let _e108 = pathLight((&param_7), (&param_8), (&param_9), (&param_10));
    let _e109 = (*g_1);
    x = clamp((_e108 - _e109), -0.5f, 0.5f);
    let _e112 = n;
    let _e113 = n;
    let _e115 = uniforms.hold;
    let _e117 = x;
    let _e121 = n;
    return mix(_e112, pow(_e113, exp(((-2.5f * _e115) * _e117))), min((4f * _e121), 1f));
}

fn nearest(c_2: ptr<function, vec2<f32>>, S1_: ptr<function, vec2<f32>>, S2_: ptr<function, vec2<f32>>) -> f32 {
    let _e71 = (*c_2);
    let _e72 = (*S1_);
    let _e75 = (*c_2);
    let _e76 = (*S2_);
    return min(length((_e71 - _e72)), length((_e75 - _e76)));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var R_2: vec2<f32>;
    var P_2: vec2<f32>;
    var S1_1: vec2<f32>;
    var S2_1: vec2<f32>;
    var g_2: f32;
    var k_1: i32;
    var c_3: vec2<f32>;
    var param_11: vec2<f32>;
    var param_12: vec3<f32>;
    var F_1: f32;
    var param_13: vec2<f32>;
    var param_14: vec2<f32>;
    var param_15: vec2<f32>;
    var param_16: vec2<f32>;
    var param_17: vec2<f32>;
    var param_18: vec2<f32>;
    var param_19: vec2<f32>;
    var param_20: vec2<f32>;
    var param_21: vec2<f32>;
    var param_22: vec2<f32>;
    var param_23: vec2<f32>;
    var param_24: vec2<f32>;
    var A: f32;
    var param_25: vec2<f32>;
    var param_26: vec2<f32>;
    var param_27: vec2<f32>;
    var param_28: f32;
    var param_29: f32;
    var param_30: f32;
    var param_31: vec2<f32>;
    var param_32: vec2<f32>;
    var param_33: vec2<f32>;
    var param_34: f32;
    var param_35: f32;
    var param_36: f32;
    var param_37: vec2<f32>;
    var param_38: vec2<f32>;
    var behind: f32;
    var mottle: f32;
    var param_39: vec2<f32>;
    var a: vec4<f32>;
    var param_40: vec2<f32>;
    var b: vec4<f32>;
    var param_41: vec2<f32>;
    var l: f32;
    var param_42: vec3<f32>;
    var lift: f32;
    var pale: f32;
    var o: f32;
    var tone: vec3<f32>;
    var col: vec3<f32>;
    var param_43: vec3<f32>;

    let _e122 = uniforms.ratio;
    R_2 = vec2<f32>(_e122, 1f);
    let _e124 = (*uv_2);
    let _e125 = R_2;
    P_2 = (_e124 * _e125);
    let _e127 = R_2;
    S1_1 = (vec2<f32>(0.32f, 0.62f) * _e127);
    let _e129 = R_2;
    S2_1 = (vec2<f32>(0.7f, 0.34f) * _e129);
    g_2 = 0f;
    k_1 = 0i;
    loop {
        let _e131 = k_1;
        if (_e131 < 9i) {
            let _e133 = k_1;
            let _e134 = f32(_e133);
            let _e139 = k_1;
            c_3 = ((vec2<f32>((_e134 - (floor((_e134 / 3f)) * 3f)), floor((f32(_e139) / 3f))) + vec2(0.5f)) / vec2(3f));
            let _e148 = c_3;
            param_11 = _e148;
            let _e149 = getFromColor((&param_11));
            param_12 = _e149.xyz;
            let _e151 = gl_luma((&param_12));
            let _e152 = g_2;
            g_2 = (_e152 + _e151);
            continue;
        } else {
            break;
        }
        continuing {
            let _e154 = k_1;
            k_1 = (_e154 + 1i);
        }
    }
    let _e156 = g_2;
    g_2 = (_e156 / 9f);
    param_13 = vec2<f32>(0f, 0f);
    let _e158 = S1_1;
    param_14 = _e158;
    let _e159 = S2_1;
    param_15 = _e159;
    let _e160 = nearest((&param_13), (&param_14), (&param_15));
    let _e161 = R_2;
    param_16 = _e161;
    let _e162 = S1_1;
    param_17 = _e162;
    let _e163 = S2_1;
    param_18 = _e163;
    let _e164 = nearest((&param_16), (&param_17), (&param_18));
    param_19 = vec2<f32>(0f, 1f);
    let _e166 = S1_1;
    param_20 = _e166;
    let _e167 = S2_1;
    param_21 = _e167;
    let _e168 = nearest((&param_19), (&param_20), (&param_21));
    let _e170 = uniforms.ratio;
    param_22 = vec2<f32>(_e170, 0f);
    let _e172 = S1_1;
    param_23 = _e172;
    let _e173 = S2_1;
    param_24 = _e173;
    let _e174 = nearest((&param_22), (&param_23), (&param_24));
    F_1 = (1.12f * max(max(_e160, _e164), max(_e168, _e174)));
    let _e178 = P_2;
    param_25 = _e178;
    let _e179 = S1_1;
    param_26 = _e179;
    let _e180 = R_2;
    param_27 = _e180;
    let _e181 = F_1;
    param_28 = _e181;
    let _e182 = g_2;
    param_29 = _e182;
    param_30 = 2f;
    let _e183 = arrival((&param_25), (&param_26), (&param_27), (&param_28), (&param_29), (&param_30));
    let _e184 = P_2;
    param_31 = _e184;
    let _e185 = S2_1;
    param_32 = _e185;
    let _e186 = R_2;
    param_33 = _e186;
    let _e187 = F_1;
    param_34 = _e187;
    let _e188 = g_2;
    param_35 = _e188;
    param_36 = 7f;
    let _e189 = arrival((&param_31), (&param_32), (&param_33), (&param_34), (&param_35), (&param_36));
    A = min(_e183, _e189);
    let _e191 = A;
    let _e192 = P_2;
    param_37 = (_e192 * 22f);
    let _e194 = noise((&param_37));
    let _e195 = P_2;
    param_38 = (_e195 * 55f);
    let _e197 = noise((&param_38));
    A = clamp((_e191 + (0.02f * ((_e194 + (0.5f * _e197)) - 0.75f))), 0f, 1f);
    let _e204 = A;
    let _e206 = A;
    A = max(smoothstep(0.03f, 0.78f, _e204), (0.25f * _e206));
    let _e210 = uniforms.progress;
    let _e213 = A;
    behind = (((_e210 * 1.4f) - 0.03f) - _e213);
    let _e215 = P_2;
    param_39 = ((_e215 * 9f) + vec2(4f));
    let _e219 = noise((&param_39));
    mottle = (_e219 - 0.5f);
    let _e221 = (*uv_2);
    param_40 = _e221;
    let _e222 = getFromColor((&param_40));
    a = _e222;
    let _e223 = (*uv_2);
    param_41 = _e223;
    let _e224 = getToColor((&param_41));
    b = _e224;
    let _e225 = a;
    param_42 = _e225.xyz;
    let _e227 = gl_luma((&param_42));
    l = _e227;
    let _e228 = behind;
    let _e231 = uniforms.rings;
    lift = (smoothstep(-0.026f, 0.01f, _e228) * _e231);
    let _e233 = behind;
    let _e234 = mottle;
    pale = smoothstep(0.01f, 0.12f, (_e233 + (0.04f * _e234)));
    let _e238 = behind;
    let _e239 = mottle;
    o = smoothstep(0.1f, 0.3f, (_e238 + (0.04f * _e239)));
    let _e244 = uniforms.rust;
    let _e246 = l;
    let _e251 = uniforms.cream;
    let _e253 = l;
    let _e257 = pale;
    tone = mix((_e244.xyz * (0.78f + (0.3f * _e246))), (_e251.xyz * (0.84f + (0.2f * _e253))), vec3(_e257));
    let _e260 = a;
    let _e262 = tone;
    let _e265 = uniforms.rust[3u];
    let _e268 = uniforms.cream[3u];
    let _e269 = pale;
    tone = mix(_e260.xyz, _e262, vec3(mix(_e265, _e268, _e269)));
    let _e273 = a;
    let _e275 = tone;
    let _e276 = lift;
    let _e277 = tone;
    param_43 = _e277;
    let _e278 = gl_luma((&param_43));
    let _e279 = l;
    col = mix(_e273.xyz, _e275, vec3((_e276 * smoothstep(-0.1f, 0.05f, (_e278 - _e279)))));
    let _e285 = col;
    let _e286 = b;
    let _e288 = o;
    col = mix(_e285, _e286.xyz, vec3(_e288));
    let _e291 = col;
    let _e293 = a[3u];
    let _e295 = b[3u];
    let _e296 = o;
    return vec4<f32>(_e291.x, _e291.y, _e291.z, mix(_e293, _e295, _e296));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.hold = params.hold;
    uniforms.rings = params.rings;
    uniforms.rust = params.rust;
    uniforms.cream = params.cream;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
