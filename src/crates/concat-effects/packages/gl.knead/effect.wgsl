// Adapted from gl-transitions@3.7.0 (Knead)
struct Params {
    kneads: f32,
    shadow: f32,
    back_color: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    kneads: i32,
    shadow: f32,
    backColor: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn layerShade(t: ptr<function, f32>, amount: ptr<function, f32>) -> f32 {
    var c: f32;
    var c2_: f32;

    let _e50 = (*t);
    c = ((2f * _e50) - 1f);
    let _e53 = c;
    let _e54 = c;
    c2_ = (_e53 * _e54);
    let _e56 = (*amount);
    let _e57 = c;
    let _e59 = c2_;
    let _e62 = c2_;
    let _e64 = c2_;
    return (1f + (_e56 * (((0.25f * _e57) * (1f - _e59)) - ((0.55f * _e62) * _e64))));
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

fn unkneadRow(x: ptr<function, f32>, row: ptr<function, f32>, t_1: ptr<function, f32>, n: ptr<function, i32>) -> vec2<f32> {
    var h: f32;
    var i: i32;
    var hi: f32;

    let _e53 = (*n);
    h = exp2(f32(_e53));
    i = 0i;
    loop {
        let _e56 = i;
        if (_e56 < 5i) {
            let _e58 = i;
            let _e59 = (*n);
            if (_e58 >= _e59) {
                break;
            }
            let _e61 = h;
            h = (_e61 * 0.5f);
            let _e63 = h;
            let _e64 = (*row);
            hi = step(_e63, _e64);
            let _e66 = hi;
            let _e67 = h;
            let _e69 = (*row);
            (*row) = (_e69 - (_e66 * _e67));
            let _e71 = (*x);
            let _e73 = hi;
            (*x) = ((0.5f * _e71) + (0.5f * _e73));
            continue;
        } else {
            break;
        }
        continuing {
            let _e76 = i;
            i = (_e76 + 1i);
        }
    }
    let _e78 = (*x);
    let _e79 = (*t_1);
    return vec2<f32>(_e78, _e79);
}

fn interleave(uv_2: ptr<function, vec2<f32>>, n_1: ptr<function, i32>, w: ptr<function, f32>, g: ptr<function, f32>) -> vec4<f32> {
    var rows: f32;
    var amount_1: f32;
    var y: f32;
    var row_1: f32;
    var t_2: f32;
    var side: f32;
    var local: f32;
    var f: f32;
    var tIn: f32;
    var tOut: f32;
    var a: vec4<f32>;
    var param: f32;
    var param_1: f32;
    var param_2: f32;
    var param_3: i32;
    var param_4: vec2<f32>;
    var b: vec4<f32>;
    var param_5: f32;
    var param_6: f32;
    var param_7: f32;
    var param_8: i32;
    var param_9: vec2<f32>;
    var param_10: f32;
    var param_11: f32;
    var param_12: f32;
    var param_13: f32;
    var edge: f32;

    let _e77 = (*n_1);
    rows = exp2(f32(_e77));
    let _e81 = uniforms.shadow;
    let _e82 = (*g);
    amount_1 = (_e81 * _e82);
    let _e85 = (*uv_2)[1u];
    let _e86 = rows;
    y = (_e85 * _e86);
    let _e88 = y;
    row_1 = floor(_e88);
    let _e90 = y;
    let _e91 = row_1;
    t_2 = (_e90 - _e91);
    let _e93 = row_1;
    if ((_e93 - (floor((_e93 / 2f)) * 2f)) < 1f) {
        let _e100 = (*uv_2)[0u];
        local = _e100;
    } else {
        let _e102 = (*uv_2)[0u];
        local = (1f - _e102);
    }
    let _e104 = local;
    side = _e104;
    let _e105 = (*w);
    let _e107 = side;
    f = smoothstep(0f, 1f, clamp(((1.7f * _e105) - (0.7f * _e107)), 0f, 1f));
    let _e112 = t_2;
    let _e113 = f;
    tIn = clamp((_e112 / max(_e113, 0.0001f)), 0f, 1f);
    let _e117 = t_2;
    let _e118 = f;
    let _e120 = f;
    tOut = clamp(((_e117 - _e118) / max((1f - _e120), 0.0001f)), 0f, 1f);
    let _e126 = (*uv_2)[0u];
    param = _e126;
    let _e127 = row_1;
    param_1 = _e127;
    let _e128 = tIn;
    param_2 = _e128;
    let _e129 = (*n_1);
    param_3 = _e129;
    let _e130 = unkneadRow((&param), (&param_1), (&param_2), (&param_3));
    param_4 = _e130;
    let _e131 = getToColor((&param_4));
    a = _e131;
    let _e133 = (*uv_2)[0u];
    param_5 = _e133;
    let _e134 = row_1;
    param_6 = _e134;
    let _e135 = tOut;
    param_7 = _e135;
    let _e136 = (*n_1);
    param_8 = _e136;
    let _e137 = unkneadRow((&param_5), (&param_6), (&param_7), (&param_8));
    param_9 = _e137;
    let _e138 = getFromColor((&param_9));
    b = _e138;
    let _e139 = tIn;
    param_10 = _e139;
    let _e140 = amount_1;
    param_11 = _e140;
    let _e141 = layerShade((&param_10), (&param_11));
    let _e142 = a;
    let _e144 = (_e142.xyz * _e141);
    a[0u] = _e144.x;
    a[1u] = _e144.y;
    a[2u] = _e144.z;
    let _e151 = tOut;
    param_12 = _e151;
    let _e152 = amount_1;
    param_13 = _e152;
    let _e153 = layerShade((&param_12), (&param_13));
    let _e154 = b;
    let _e156 = (_e154.xyz * _e153);
    b[0u] = _e156.x;
    b[1u] = _e156.y;
    b[2u] = _e156.z;
    let _e164 = uniforms.shadow;
    let _e166 = f;
    let _e171 = a;
    let _e173 = (_e171.xyz * (1f - ((0.4f * _e164) * (1f - smoothstep(0f, 0.5f, _e166)))));
    a[0u] = _e173.x;
    a[1u] = _e173.y;
    a[2u] = _e173.z;
    let _e181 = uniforms.shadow;
    let _e183 = f;
    let _e189 = b;
    let _e191 = (_e189.xyz * (1f - ((0.4f * _e181) * (1f - smoothstep(0f, 0.5f, (1f - _e183))))));
    b[0u] = _e191.x;
    b[1u] = _e191.y;
    b[2u] = _e191.z;
    let _e198 = f;
    let _e200 = f;
    edge = ((0.0015f * min(1f, ((8f * _e198) * (1f - _e200)))) + 0.000001f);
    let _e206 = a;
    let _e207 = b;
    let _e208 = edge;
    let _e210 = edge;
    let _e211 = t_2;
    let _e212 = f;
    let _e214 = rows;
    let _e216 = edge;
    let _e217 = f;
    return mix(_e206, _e207, vec4(smoothstep(-(_e208), _e210, (((_e211 - _e212) / _e214) + (_e216 * (1f - (2f * _e217)))))));
}

fn box(p: ptr<function, vec2<f32>>, lo: ptr<function, vec2<f32>>, hi_1: ptr<function, vec2<f32>>, soft: ptr<function, vec2<f32>>) -> f32 {
    var d: vec2<f32>;

    let _e51 = (*p);
    let _e52 = (*lo);
    let _e54 = (*hi_1);
    let _e55 = (*p);
    let _e58 = (*soft);
    d = (min((_e51 - _e52), (_e54 - _e55)) / _e58);
    let _e61 = d[0u];
    let _e63 = d[1u];
    return clamp(min(_e61, _e63), 0f, 1f);
}

fn creases(y_1: ptr<function, f32>, rows_1: ptr<function, f32>, amount_2: ptr<function, f32>) -> f32 {
    var param_14: f32;
    var param_15: f32;

    let _e51 = (*y_1);
    let _e52 = (*rows_1);
    param_14 = fract((_e51 * _e52));
    let _e55 = (*amount_2);
    param_15 = _e55;
    let _e56 = layerShade((&param_14), (&param_15));
    return _e56;
}

fn img(q: ptr<function, vec2<f32>>, incoming: ptr<function, bool>) -> vec4<f32> {
    var local_1: vec4<f32>;
    var param_16: vec2<f32>;
    var param_17: vec2<f32>;

    let _e51 = (*incoming);
    if _e51 {
        let _e52 = (*q);
        param_16 = _e52;
        let _e53 = getToColor((&param_16));
        local_1 = _e53;
    } else {
        let _e54 = (*q);
        param_17 = _e54;
        let _e55 = getFromColor((&param_17));
        local_1 = _e55;
    }
    let _e56 = local_1;
    return _e56;
}

fn unknead(q_1: ptr<function, vec2<f32>>, n_2: ptr<function, i32>) -> vec2<f32> {
    var i_1: i32;
    var local_2: vec2<f32>;

    i_1 = 0i;
    loop {
        let _e50 = i_1;
        if (_e50 < 5i) {
            let _e52 = i_1;
            let _e53 = (*n_2);
            if (_e52 >= _e53) {
                break;
            }
            let _e56 = (*q_1)[1u];
            if (_e56 < 0.5f) {
                let _e59 = (*q_1)[0u];
                let _e62 = (*q_1)[1u];
                local_2 = vec2<f32>((0.5f * _e59), (2f * _e62));
            } else {
                let _e66 = (*q_1)[0u];
                let _e70 = (*q_1)[1u];
                local_2 = vec2<f32>((0.5f + (0.5f * _e66)), ((2f * _e70) - 1f));
            }
            let _e74 = local_2;
            (*q_1) = _e74;
            continue;
        } else {
            break;
        }
        continuing {
            let _e75 = i_1;
            i_1 = (_e75 + 1i);
        }
    }
    let _e77 = (*q_1);
    return _e77;
}

fn kneaded(uv_3: ptr<function, vec2<f32>>, n_3: ptr<function, i32>, s: ptr<function, f32>, incoming_1: ptr<function, bool>, g_1: ptr<function, f32>) -> vec4<f32> {
    var env: f32;
    var rows_2: f32;
    var amount_3: f32;
    var st: vec2<f32>;
    var soft_1: vec2<f32>;
    var hiL: vec2<f32>;
    var loR: vec2<f32>;
    var l: vec2<f32>;
    var r: vec2<f32>;
    var xs: vec2<f32>;
    var lift: f32;
    var bottom: vec4<f32>;
    var param_18: vec2<f32>;
    var param_19: i32;
    var param_20: vec2<f32>;
    var param_21: bool;
    var param_22: f32;
    var param_23: f32;
    var param_24: f32;
    var c_1: vec4<f32>;
    var param_25: vec2<f32>;
    var param_26: vec2<f32>;
    var param_27: vec2<f32>;
    var param_28: vec2<f32>;
    var off: vec2<f32>;
    var sh: f32;
    var top: vec4<f32>;
    var param_29: vec2<f32>;
    var param_30: i32;
    var param_31: vec2<f32>;
    var param_32: bool;
    var param_33: f32;
    var param_34: f32;
    var param_35: f32;
    var param_36: vec2<f32>;
    var param_37: vec2<f32>;
    var param_38: vec2<f32>;
    var param_39: vec2<f32>;

    let _e89 = (*s);
    let _e91 = (*s);
    env = ((4f * _e89) * (1f - _e91));
    let _e94 = (*n_3);
    rows_2 = exp2(f32(_e94));
    let _e98 = uniforms.shadow;
    let _e99 = (*g_1);
    amount_3 = (_e98 * _e99);
    let _e101 = (*s);
    let _e103 = (*s);
    st = vec2<f32>(smoothstep(0f, 0.75f, _e101), smoothstep(0.25f, 1f, _e103));
    let _e107 = uniforms.ratio;
    let _e111 = st[0u];
    let _e115 = st[1u];
    soft_1 = (((vec2<f32>((0.004f / _e107), 0.004f) * smoothstep(0f, 0.3f, _e111)) * smoothstep(0f, 0.3f, (1f - _e115))) + vec2(0.000001f));
    let _e122 = st[0u];
    let _e126 = st[1u];
    hiL = vec2<f32>((0.5f + (0.5f * _e122)), (1f - (0.5f * _e126)));
    let _e131 = st[0u];
    let _e135 = st[1u];
    loR = vec2<f32>((0.5f - (0.5f * _e131)), (0.5f * _e135));
    let _e138 = (*uv_3);
    let _e139 = hiL;
    l = (_e138 / _e139);
    let _e141 = (*uv_3);
    let _e142 = loR;
    let _e144 = loR;
    r = ((_e141 - _e142) / (vec2(1f) - _e144));
    let _e149 = uniforms.ratio;
    xs = vec2<f32>((0.1f / _e149), 0.1f);
    let _e152 = env;
    let _e154 = st[0u];
    lift = (_e152 * smoothstep(0f, 0.3f, _e154));
    let _e158 = l[0u];
    let _e161 = l[1u];
    param_18 = vec2<f32>((0.5f * _e158), _e161);
    let _e163 = (*n_3);
    param_19 = _e163;
    let _e164 = unknead((&param_18), (&param_19));
    param_20 = _e164;
    let _e165 = (*incoming_1);
    param_21 = _e165;
    let _e166 = img((&param_20), (&param_21));
    bottom = _e166;
    let _e168 = l[1u];
    param_22 = _e168;
    let _e169 = rows_2;
    param_23 = _e169;
    let _e170 = amount_3;
    param_24 = _e170;
    let _e171 = creases((&param_22), (&param_23), (&param_24));
    let _e173 = uniforms.shadow;
    let _e175 = lift;
    let _e178 = xs[0u];
    let _e180 = hiL[0u];
    let _e182 = (*uv_3)[0u];
    let _e189 = bottom;
    let _e191 = (_e189.xyz * (_e171 * (1f - (((0.7f * _e173) * _e175) * (1f - smoothstep(0f, _e178, (_e180 - _e182)))))));
    bottom[0u] = _e191.x;
    bottom[1u] = _e191.y;
    bottom[2u] = _e191.z;
    let _e199 = uniforms.backColor;
    let _e200 = bottom;
    let _e201 = hiL;
    let _e202 = soft_1;
    let _e204 = (*uv_3);
    param_25 = _e204;
    param_26 = vec2<f32>(-1f, -1f);
    param_27 = (_e201 + _e202);
    let _e205 = soft_1;
    param_28 = _e205;
    let _e206 = box((&param_25), (&param_26), (&param_27), (&param_28));
    c_1 = mix(_e199, _e200, vec4(_e206));
    let _e210 = uniforms.ratio;
    let _e213 = lift;
    off = (vec2<f32>((0.02f / _e210), -0.03f) * _e213);
    let _e216 = uniforms.ratio;
    let _e218 = (*uv_3)[0u];
    let _e220 = off[0u];
    let _e223 = loR[0u];
    let _e226 = (*uv_3)[0u];
    let _e229 = off[0u];
    let _e234 = (*uv_3)[1u];
    let _e236 = off[1u];
    let _e239 = loR[1u];
    let _e242 = (*uv_3)[1u];
    let _e245 = off[1u];
    sh = (1f - smoothstep(0f, 0.05f, -(min((_e216 * min(((_e218 - _e220) - _e223), ((1f - _e226) + _e229))), min(((_e234 - _e236) - _e239), ((1f - _e242) + _e245))))));
    let _e253 = uniforms.shadow;
    let _e255 = lift;
    let _e257 = sh;
    let _e260 = c_1;
    let _e262 = (_e260.xyz * (1f - (((_e253 * 0.6f) * _e255) * _e257)));
    c_1[0u] = _e262.x;
    c_1[1u] = _e262.y;
    c_1[2u] = _e262.z;
    let _e270 = r[0u];
    let _e274 = r[1u];
    param_29 = vec2<f32>((0.5f + (0.5f * _e270)), _e274);
    let _e276 = (*n_3);
    param_30 = _e276;
    let _e277 = unknead((&param_29), (&param_30));
    param_31 = _e277;
    let _e278 = (*incoming_1);
    param_32 = _e278;
    let _e279 = img((&param_31), (&param_32));
    top = _e279;
    let _e281 = r[1u];
    param_33 = _e281;
    let _e282 = rows_2;
    param_34 = _e282;
    let _e283 = amount_3;
    param_35 = _e283;
    let _e284 = creases((&param_33), (&param_34), (&param_35));
    let _e285 = lift;
    let _e290 = uniforms.shadow;
    let _e292 = lift;
    let _e295 = xs[0u];
    let _e297 = (*uv_3)[0u];
    let _e299 = loR[0u];
    let _e306 = top;
    let _e308 = (_e306.xyz * ((_e284 * (1f + (0.08f * _e285))) * (1f - (((0.7f * _e290) * _e292) * (1f - smoothstep(0f, _e295, (_e297 - _e299)))))));
    top[0u] = _e308.x;
    top[1u] = _e308.y;
    top[2u] = _e308.z;
    let _e315 = c_1;
    let _e316 = top;
    let _e317 = (*uv_3);
    param_36 = _e317;
    let _e318 = loR;
    param_37 = _e318;
    param_38 = vec2<f32>(2f, 2f);
    let _e319 = soft_1;
    param_39 = _e319;
    let _e320 = box((&param_36), (&param_37), (&param_38), (&param_39));
    return mix(_e315, _e316, vec4(_e320));
}

fn gl_transition(uv_4: ptr<function, vec2<f32>>) -> vec4<f32> {
    var kn: i32;
    var n_4: f32;
    var g_2: f32;
    var u: f32;
    var k: f32;
    var param_40: vec2<f32>;
    var param_41: i32;
    var param_42: f32;
    var param_43: bool;
    var param_44: f32;
    var v: f32;
    var k_1: f32;
    var param_45: vec2<f32>;
    var param_46: i32;
    var param_47: f32;
    var param_48: bool;
    var param_49: f32;
    var param_50: vec2<f32>;
    var param_51: i32;
    var param_52: f32;
    var param_53: f32;

    let _e69 = uniforms.kneads;
    kn = i32(clamp(f32(_e69), 1f, 5f));
    let _e73 = kn;
    n_4 = f32(_e73);
    let _e76 = uniforms.progress;
    let _e79 = uniforms.progress;
    g_2 = (smoothstep(0f, 0.12f, _e76) * smoothstep(0f, 0.12f, (1f - _e79)));
    let _e84 = uniforms.progress;
    let _e85 = n_4;
    u = (_e84 * ((2f * _e85) + 1.2f));
    let _e89 = u;
    let _e90 = n_4;
    if (_e89 < _e90) {
        let _e92 = u;
        k = floor(_e92);
        let _e94 = k;
        let _e96 = u;
        let _e97 = k;
        let _e100 = (*uv_4);
        param_40 = _e100;
        param_41 = i32(_e94);
        param_42 = smoothstep(0f, 1f, (_e96 - _e97));
        param_43 = false;
        let _e101 = g_2;
        param_44 = _e101;
        let _e102 = kneaded((&param_40), (&param_41), (&param_42), (&param_43), (&param_44));
        return _e102;
    }
    let _e103 = n_4;
    let _e106 = u;
    v = (((2f * _e103) + 1.2f) - _e106);
    let _e108 = v;
    let _e109 = n_4;
    if (_e108 < _e109) {
        let _e111 = v;
        k_1 = floor(_e111);
        let _e113 = k_1;
        let _e115 = v;
        let _e116 = k_1;
        let _e119 = (*uv_4);
        param_45 = _e119;
        param_46 = i32(_e113);
        param_47 = smoothstep(0f, 1f, (_e115 - _e116));
        param_48 = true;
        let _e120 = g_2;
        param_49 = _e120;
        let _e121 = kneaded((&param_45), (&param_46), (&param_47), (&param_48), (&param_49));
        return _e121;
    }
    let _e122 = u;
    let _e123 = n_4;
    let _e126 = (*uv_4);
    param_50 = _e126;
    let _e127 = kn;
    param_51 = _e127;
    param_52 = ((_e122 - _e123) / 1.2f);
    let _e128 = g_2;
    param_53 = _e128;
    let _e129 = interleave((&param_50), (&param_51), (&param_52), (&param_53));
    return _e129;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.kneads = i32(round(params.kneads));
    uniforms.shadow = params.shadow;
    uniforms.backColor = params.back_color;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
