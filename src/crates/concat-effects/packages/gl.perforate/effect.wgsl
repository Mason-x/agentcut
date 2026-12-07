// Adapted from gl-transitions@3.7.0 (Perforate)
struct Params {
    wave: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    wave: f32,
}

var<private> uniforms: GlUniforms;


fn getFromColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn frameDist(S: ptr<function, vec2<f32>>) -> f32 {
    var d: vec2<f32>;

    let _e48 = (*S);
    let _e50 = uniforms.ratio;
    let _e52 = (*S);
    d = min(_e48, (vec2<f32>(_e50, 1f) - _e52));
    let _e56 = d[0u];
    let _e58 = d[1u];
    return min(_e56, _e58);
}

fn aa(d_1: ptr<function, f32>) -> f32 {
    let _e47 = (*d_1);
    return clamp(((_e47 * 400f) + 1f), 0f, 1f);
}

fn punch(x: ptr<function, f32>) -> f32 {
    var t: f32;

    let _e48 = (*x);
    let _e51 = uniforms.ratio;
    t = ((0.12f * _e48) / _e51);
    let _e53 = t;
    let _e54 = t;
    let _e57 = uniforms.progress;
    return smoothstep(_e53, (_e54 + 0.05f), _e57);
}

fn line(x_1: ptr<function, f32>) -> f32 {
    let _e48 = uniforms.wave;
    let _e49 = (*x_1);
    return (0.5f + (_e48 * sin(((_e49 * 4f) + 1f))));
}

fn lineDist(S_1: ptr<function, vec2<f32>>, side: ptr<function, f32>) -> f32 {
    var param: f32;

    let _e49 = (*side);
    let _e51 = (*S_1)[1u];
    let _e53 = (*S_1)[0u];
    param = _e53;
    let _e54 = line((&param));
    return (_e49 * (_e51 - _e54));
}

fn drawPiece(col: ptr<function, vec4<f32>>, B: ptr<function, vec3<f32>>, side_1: ptr<function, f32>, tornX: ptr<function, f32>) -> vec4<f32> {
    var S_2: vec2<f32>;
    var dl: f32;
    var param_1: vec2<f32>;
    var param_2: f32;
    var cx: f32;
    var h: f32;
    var param_3: f32;
    var m: f32;
    var param_4: f32;
    var param_5: f32;
    var param_6: vec2<f32>;
    var param_7: f32;
    var c: vec4<f32>;
    var param_8: vec2<f32>;
    var rim: f32;
    var param_9: f32;

    let _e66 = (*B);
    S_2 = _e66.xy;
    let _e68 = S_2;
    param_1 = _e68;
    let _e69 = (*side_1);
    param_2 = _e69;
    let _e70 = lineDist((&param_1), (&param_2));
    dl = _e70;
    let _e72 = S_2[0u];
    cx = ((floor((_e72 / 0.03f)) + 0.5f) * 0.03f);
    let _e78 = S_2[0u];
    let _e79 = cx;
    let _e81 = dl;
    let _e84 = cx;
    param_3 = _e84;
    let _e85 = punch((&param_3));
    h = (length(vec2<f32>((_e78 - _e79), _e81)) - (0.0065f * _e85));
    let _e88 = dl;
    param_4 = _e88;
    let _e89 = aa((&param_4));
    let _e90 = h;
    param_5 = _e90;
    let _e91 = aa((&param_5));
    let _e93 = S_2;
    param_6 = _e93;
    let _e94 = frameDist((&param_6));
    param_7 = _e94;
    let _e95 = aa((&param_7));
    m = ((_e89 * _e91) * _e95);
    let _e97 = m;
    if (_e97 <= 0f) {
        let _e99 = (*col);
        return _e99;
    }
    let _e101 = S_2[0u];
    let _e103 = uniforms.ratio;
    let _e106 = S_2[1u];
    param_8 = clamp(vec2<f32>((_e101 / _e103), _e106), vec2(0f), vec2(1f));
    let _e111 = getFromColor((&param_8));
    c = _e111;
    let _e113 = (*B)[2u];
    let _e118 = c;
    let _e120 = (_e118.xyz * (1f - (0.22f * sin(min(_e113, 1.5f)))));
    c[0u] = _e120.x;
    c[1u] = _e120.y;
    c[2u] = _e120.z;
    let _e127 = h;
    let _e130 = cx;
    param_9 = _e130;
    let _e131 = punch((&param_9));
    let _e133 = dl;
    let _e136 = (*tornX);
    let _e138 = S_2[0u];
    rim = max(((1f - smoothstep(0f, 0.0025f, _e127)) * _e131), ((1f - smoothstep(0f, 0.0025f, _e133)) * smoothstep(0f, 0.02f, (_e136 - _e138))));
    let _e143 = c;
    let _e145 = rim;
    let _e148 = mix(_e143.xyz, vec3<f32>(0.93f, 0.91f, 0.87f), vec3((0.6f * _e145)));
    c[0u] = _e148.x;
    c[1u] = _e148.y;
    c[2u] = _e148.z;
    let _e155 = (*col);
    let _e156 = c;
    let _e157 = m;
    return mix(_e155, _e156, vec4(_e157));
}

fn shadowOf(B_1: ptr<function, vec3<f32>>, side_2: ptr<function, f32>) -> f32 {
    var param_10: vec2<f32>;
    var param_11: f32;
    var param_12: vec2<f32>;

    let _e51 = (*B_1);
    param_10 = _e51.xy;
    let _e53 = (*side_2);
    param_11 = _e53;
    let _e54 = lineDist((&param_10), (&param_11));
    let _e55 = (*B_1);
    param_12 = _e55.xy;
    let _e57 = frameDist((&param_12));
    let _e61 = (*B_1)[2u];
    return (smoothstep(-0.03f, 0.03f, min(_e54, _e57)) * smoothstep(0f, 0.25f, _e61));
}

fn bend(Q: ptr<function, vec2<f32>>, T: ptr<function, vec2<f32>>, an: ptr<function, f32>, dir: ptr<function, f32>) -> vec3<f32> {
    var d_2: vec2<f32>;
    var r: f32;
    var a: f32;
    var c_1: f32;
    var s: f32;

    let _e55 = (*Q);
    let _e56 = (*T);
    d_2 = (_e55 - _e56);
    let _e58 = (*dir);
    let _e60 = d_2[0u];
    d_2[0u] = (_e60 * _e58);
    let _e63 = d_2;
    r = length(_e63);
    let _e65 = (*an);
    let _e66 = r;
    let _e70 = d_2[0u];
    let _e72 = d_2[1u];
    a = ((_e65 * smoothstep(0f, 0.25f, _e66)) * smoothstep(-0.2f, 2.2f, atan2(_e70, -(_e72))));
    let _e77 = a;
    c_1 = cos(_e77);
    let _e79 = a;
    s = sin(_e79);
    let _e81 = (*T);
    let _e82 = (*dir);
    let _e84 = d_2[0u];
    let _e85 = c_1;
    let _e88 = d_2[1u];
    let _e89 = s;
    let _e94 = d_2[1u];
    let _e95 = c_1;
    let _e98 = d_2[0u];
    let _e99 = s;
    let _e103 = (_e81 + vec2<f32>((_e82 * ((_e84 * _e85) - (_e88 * _e89))), ((_e94 * _e95) + (_e98 * _e99))));
    let _e104 = a;
    return vec3<f32>(_e103.x, _e103.y, _e104);
}

fn getToColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn drop(t_1: ptr<function, f32>) -> f32 {
    let _e47 = (*t_1);
    (*t_1) = clamp(_e47, 0f, 1f);
    let _e49 = (*t_1);
    let _e50 = (*t_1);
    return (_e49 * _e50);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p: f32;
    var R: f32;
    var Q_1: vec2<f32>;
    var k1_: f32;
    var k2_: f32;
    var d1_: f32;
    var param_13: f32;
    var d2_: f32;
    var param_14: f32;
    var fall1_: f32;
    var fall2_: f32;
    var an1_: f32;
    var an2_: f32;
    var x1_: f32;
    var T1_: vec2<f32>;
    var param_15: f32;
    var T2_: vec2<f32>;
    var col_1: vec4<f32>;
    var param_16: vec2<f32>;
    var sh: f32;
    var param_17: vec2<f32>;
    var param_18: vec2<f32>;
    var param_19: f32;
    var param_20: f32;
    var param_21: vec3<f32>;
    var param_22: f32;
    var param_23: vec2<f32>;
    var param_24: vec2<f32>;
    var param_25: f32;
    var param_26: f32;
    var param_27: vec3<f32>;
    var param_28: f32;
    var param_29: vec2<f32>;
    var param_30: vec2<f32>;
    var param_31: f32;
    var param_32: f32;
    var param_33: vec4<f32>;
    var param_34: vec3<f32>;
    var param_35: f32;
    var param_36: f32;
    var param_37: vec2<f32>;
    var param_38: vec2<f32>;
    var param_39: f32;
    var param_40: f32;
    var param_41: vec4<f32>;
    var param_42: vec3<f32>;
    var param_43: f32;
    var param_44: f32;

    let _e96 = uniforms.progress;
    p = _e96;
    let _e98 = uniforms.ratio;
    R = _e98;
    let _e100 = (*uv_2)[0u];
    let _e101 = R;
    let _e104 = (*uv_2)[1u];
    Q_1 = vec2<f32>((_e100 * _e101), _e104);
    let _e106 = p;
    k1_ = smoothstep(0.06f, 0.44f, _e106);
    let _e108 = p;
    k2_ = smoothstep(0.44f, 0.82f, _e108);
    let _e110 = p;
    param_13 = ((_e110 - 0.4f) / 0.3f);
    let _e113 = drop((&param_13));
    d1_ = _e113;
    let _e114 = p;
    param_14 = ((_e114 - 0.78f) / 0.22f);
    let _e117 = drop((&param_14));
    d2_ = _e117;
    let _e118 = d1_;
    fall1_ = (2.4f * _e118);
    let _e120 = d2_;
    fall2_ = (2.6f * _e120);
    let _e122 = k1_;
    let _e124 = d1_;
    an1_ = ((1.1f * _e122) + (0.5f * _e124));
    let _e127 = k2_;
    let _e129 = d2_;
    an2_ = ((1.1f * _e127) + (0.5f * _e129));
    let _e132 = R;
    let _e133 = k1_;
    x1_ = (_e132 * ((_e133 * 1.1f) - 0.05f));
    let _e137 = x1_;
    let _e138 = x1_;
    param_15 = _e138;
    let _e139 = line((&param_15));
    T1_ = vec2<f32>(_e137, _e139);
    let _e141 = R;
    let _e142 = k2_;
    T2_ = vec2<f32>((_e141 * (1.05f - (1.1f * _e142))), 1f);
    let _e147 = (*uv_2);
    param_16 = _e147;
    let _e148 = getToColor((&param_16));
    col_1 = _e148;
    let _e149 = Q_1;
    let _e151 = fall1_;
    param_17 = ((_e149 - vec2<f32>(0.02f, -0.03f)) + vec2<f32>(0f, _e151));
    let _e154 = T1_;
    param_18 = _e154;
    let _e155 = an1_;
    param_19 = _e155;
    param_20 = -1f;
    let _e156 = bend((&param_17), (&param_18), (&param_19), (&param_20));
    param_21 = _e156;
    param_22 = -1f;
    let _e157 = shadowOf((&param_21), (&param_22));
    let _e158 = Q_1;
    let _e160 = fall2_;
    param_23 = ((_e158 - vec2<f32>(0.02f, -0.03f)) + vec2<f32>(0f, _e160));
    let _e163 = T2_;
    param_24 = _e163;
    let _e164 = an2_;
    param_25 = _e164;
    param_26 = 1f;
    let _e165 = bend((&param_23), (&param_24), (&param_25), (&param_26));
    param_27 = _e165;
    param_28 = 1f;
    let _e166 = shadowOf((&param_27), (&param_28));
    sh = max(_e157, _e166);
    let _e168 = sh;
    let _e171 = col_1;
    let _e173 = (_e171.xyz * (1f - (0.5f * _e168)));
    col_1[0u] = _e173.x;
    col_1[1u] = _e173.y;
    col_1[2u] = _e173.z;
    let _e180 = Q_1;
    let _e181 = fall1_;
    param_29 = (_e180 + vec2<f32>(0f, _e181));
    let _e184 = T1_;
    param_30 = _e184;
    let _e185 = an1_;
    param_31 = _e185;
    param_32 = -1f;
    let _e186 = bend((&param_29), (&param_30), (&param_31), (&param_32));
    let _e187 = col_1;
    param_33 = _e187;
    param_34 = _e186;
    param_35 = -1f;
    let _e189 = T1_[0u];
    param_36 = _e189;
    let _e190 = drawPiece((&param_33), (&param_34), (&param_35), (&param_36));
    col_1 = _e190;
    let _e191 = Q_1;
    let _e192 = fall2_;
    param_37 = (_e191 + vec2<f32>(0f, _e192));
    let _e195 = T2_;
    param_38 = _e195;
    let _e196 = an2_;
    param_39 = _e196;
    param_40 = 1f;
    let _e197 = bend((&param_37), (&param_38), (&param_39), (&param_40));
    let _e198 = col_1;
    param_41 = _e198;
    param_42 = _e197;
    param_43 = 1f;
    let _e200 = T1_[0u];
    param_44 = _e200;
    let _e201 = drawPiece((&param_41), (&param_42), (&param_43), (&param_44));
    col_1 = _e201;
    let _e202 = col_1;
    return _e202;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.wave = params.wave;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
