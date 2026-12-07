// Adapted from gl-transitions@3.7.0 (Snap)
struct Params {
    sag: f32,
    jaggedness: f32,
    shadow: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    sag: f32,
    jaggedness: f32,
    shadow: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn getFromColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn shade(q: ptr<function, vec2<f32>>, e: ptr<function, f32>, side: ptr<function, f32>, sa: ptr<function, f32>, front: ptr<function, f32>, t: ptr<function, f32>) -> vec4<f32> {
    var col: vec4<f32>;
    var local: f32;
    var param: vec2<f32>;
    var crack: f32;

    let _e58 = (*side);
    if (_e58 > 0f) {
        let _e61 = (*q)[0u];
        let _e63 = uniforms.ratio;
        local = (1f - (_e61 / _e63));
    } else {
        let _e67 = (*q)[0u];
        let _e69 = uniforms.ratio;
        local = (_e67 / _e69);
    }
    let _e71 = local;
    let _e73 = (*q)[1u];
    param = vec2<f32>(_e71, _e73);
    let _e75 = getFromColor((&param));
    col = _e75;
    let _e76 = (*e);
    let _e79 = (*front);
    let _e81 = (*front);
    let _e83 = (*q)[1u];
    crack = ((1f - smoothstep(0f, 0.005f, _e76)) * (1f - smoothstep((_e79 - 0.05f), _e81, _e83)));
    let _e87 = crack;
    let _e89 = (*t);
    let _e94 = (*sa);
    let _e97 = uniforms.ratio;
    let _e100 = (*q)[0u];
    let _e105 = col;
    let _e107 = (_e105.xyz * ((1f - ((0.75f * _e87) * (1f - smoothstep(0f, 0.08f, _e89)))) * (1f - ((0.3f * _e94) * smoothstep(0f, (0.5f * _e97), _e100)))));
    col[0u] = _e107.x;
    col[1u] = _e107.y;
    col[2u] = _e107.z;
    let _e114 = col;
    return _e114;
}

fn getToColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn cover(q_1: ptr<function, vec2<f32>>, e_1: ptr<function, f32>, w: ptr<function, f32>) -> f32 {
    var d: vec2<f32>;

    let _e52 = (*q_1);
    let _e54 = uniforms.ratio;
    let _e56 = (*q_1);
    d = min(_e52, (vec2<f32>(_e54, 1f) - _e56));
    let _e60 = d[0u];
    let _e62 = d[1u];
    let _e64 = (*e_1);
    let _e66 = (*w);
    return clamp(((min(min(_e60, _e62), _e64) / _e66) + 1f), 0f, 1f);
}

fn gl_hash(n: ptr<function, f32>) -> f32 {
    let _e49 = (*n);
    (*n) = fract((_e49 * 0.1031f));
    let _e52 = (*n);
    let _e54 = (*n);
    (*n) = (_e54 * (_e52 + 33.33f));
    let _e56 = (*n);
    let _e57 = (*n);
    let _e59 = (*n);
    (*n) = (_e59 * (_e56 + _e57));
    let _e61 = (*n);
    return fract(_e61);
}

fn jag(y: ptr<function, f32>, freq: ptr<function, f32>, seed: ptr<function, f32>) -> f32 {
    var k: f32;
    var param_1: f32;
    var param_2: f32;

    let _e54 = (*y);
    let _e55 = (*freq);
    k = (_e54 * _e55);
    let _e57 = k;
    let _e59 = (*seed);
    param_1 = (floor(_e57) + _e59);
    let _e61 = gl_hash((&param_1));
    let _e62 = k;
    let _e64 = (*seed);
    param_2 = ((floor(_e62) + _e64) + 1f);
    let _e67 = gl_hash((&param_2));
    let _e68 = k;
    return (mix(_e61, _e67, fract(_e68)) - 0.5f);
}

fn crackX(y_1: ptr<function, f32>) -> f32 {
    var param_3: f32;
    var param_4: f32;
    var param_5: f32;
    var param_6: f32;
    var param_7: f32;
    var param_8: f32;

    let _e56 = uniforms.ratio;
    let _e59 = uniforms.jaggedness;
    let _e60 = (*y_1);
    param_3 = _e60;
    param_4 = 7f;
    param_5 = 3f;
    let _e61 = jag((&param_3), (&param_4), (&param_5));
    let _e62 = (*y_1);
    param_6 = _e62;
    param_7 = 23f;
    param_8 = 41f;
    let _e63 = jag((&param_6), (&param_7), (&param_8));
    return ((0.5f * _e56) + (_e59 * (_e61 + (0.4f * _e63))));
}

fn toCrack(q_2: ptr<function, vec2<f32>>, side_1: ptr<function, f32>) -> f32 {
    var c: f32;
    var param_9: f32;
    var local_1: f32;

    let _e54 = (*q_2)[1u];
    param_9 = _e54;
    let _e55 = crackX((&param_9));
    c = _e55;
    let _e56 = (*side_1);
    if (_e56 > 0f) {
        let _e59 = uniforms.ratio;
        let _e60 = c;
        local_1 = (_e59 - _e60);
    } else {
        let _e62 = c;
        local_1 = _e62;
    }
    let _e63 = local_1;
    let _e65 = (*q_2)[0u];
    return (_e63 - _e65);
}

fn toPiece(p: ptr<function, vec2<f32>>, rot: ptr<function, mat2x2<f32>>, fall: ptr<function, f32>, bend: ptr<function, f32>) -> vec2<f32> {
    var q_3: vec2<f32>;

    let _e53 = (*rot);
    let _e54 = (*p);
    let _e55 = (*fall);
    q_3 = ((_e53 * (_e54 + vec2<f32>(0f, (_e55 - 1f)))) + vec2<f32>(0f, 1f));
    let _e61 = (*bend);
    let _e63 = q_3[0u];
    let _e65 = uniforms.ratio;
    let _e72 = q_3[1u];
    q_3[1u] = (_e72 + (_e61 * sin((3.1415927f * clamp((_e63 / _e65), 0f, 1f)))));
    let _e75 = q_3;
    return _e75;
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p_1: vec2<f32>;
    var m: vec2<f32>;
    var load: f32;
    var t_1: f32;
    var bend_1: f32;
    var front_1: f32;
    var a: f32;
    var d_1: f32;
    var fall_1: f32;
    var ca: f32;
    var sa_1: f32;
    var rot_1: mat2x2<f32>;
    var ql: vec2<f32>;
    var param_10: vec2<f32>;
    var param_11: mat2x2<f32>;
    var param_12: f32;
    var param_13: f32;
    var qr: vec2<f32>;
    var param_14: vec2<f32>;
    var param_15: mat2x2<f32>;
    var param_16: f32;
    var param_17: f32;
    var el: f32;
    var param_18: vec2<f32>;
    var param_19: f32;
    var er: f32;
    var param_20: vec2<f32>;
    var param_21: f32;
    var cl: f32;
    var param_22: vec2<f32>;
    var param_23: f32;
    var param_24: f32;
    var cr: f32;
    var param_25: vec2<f32>;
    var param_26: f32;
    var param_27: f32;
    var lift: f32;
    var o: vec2<f32>;
    var soft: f32;
    var sl: vec2<f32>;
    var param_28: vec2<f32>;
    var param_29: mat2x2<f32>;
    var param_30: f32;
    var param_31: f32;
    var sr: vec2<f32>;
    var param_32: vec2<f32>;
    var param_33: mat2x2<f32>;
    var param_34: f32;
    var param_35: f32;
    var sh: f32;
    var param_36: vec2<f32>;
    var param_37: f32;
    var param_38: vec2<f32>;
    var param_39: f32;
    var param_40: f32;
    var param_41: vec2<f32>;
    var param_42: f32;
    var param_43: vec2<f32>;
    var param_44: f32;
    var param_45: f32;
    var to: vec4<f32>;
    var param_46: vec2<f32>;
    var alpha: f32;
    var col_1: vec4<f32>;
    var param_47: vec2<f32>;
    var param_48: f32;
    var param_49: f32;
    var param_50: f32;
    var param_51: f32;
    var param_52: f32;
    var param_53: vec2<f32>;
    var param_54: f32;
    var param_55: f32;
    var param_56: f32;
    var param_57: f32;
    var param_58: f32;

    let _e126 = (*uv_2)[0u];
    let _e128 = uniforms.ratio;
    let _e131 = (*uv_2)[1u];
    p_1 = vec2<f32>((_e126 * _e128), _e131);
    let _e134 = uniforms.ratio;
    let _e136 = p_1[0u];
    let _e139 = p_1[1u];
    m = vec2<f32>((_e134 - _e136), _e139);
    let _e142 = uniforms.progress;
    load = smoothstep(0f, 0.34f, _e142);
    let _e145 = uniforms.progress;
    t_1 = clamp(((_e145 - 0.34f) / 0.66f), 0f, 1f);
    let _e150 = uniforms.sag;
    let _e151 = load;
    let _e153 = t_1;
    bend_1 = ((_e150 * _e151) * (1f - smoothstep(0f, 0.3f, _e153)));
    let _e158 = uniforms.progress;
    front_1 = ((1.12f * smoothstep(0.12f, 0.34f, _e158)) - 0.06f);
    let _e162 = t_1;
    let _e164 = t_1;
    a = ((1.1f * _e162) * (0.6f + (0.4f * _e164)));
    let _e168 = t_1;
    d_1 = (max((_e168 - 0.25f), 0f) / 0.75f);
    let _e172 = d_1;
    let _e174 = d_1;
    fall_1 = ((1.1f * _e172) * _e174);
    let _e176 = a;
    ca = cos(_e176);
    let _e178 = a;
    sa_1 = sin(_e178);
    let _e180 = ca;
    let _e181 = sa_1;
    let _e182 = sa_1;
    let _e184 = ca;
    rot_1 = mat2x2<f32>(vec2<f32>(_e180, _e181), vec2<f32>(-(_e182), _e184));
    let _e188 = p_1;
    param_10 = _e188;
    let _e189 = rot_1;
    param_11 = _e189;
    let _e190 = fall_1;
    param_12 = _e190;
    let _e191 = bend_1;
    param_13 = _e191;
    let _e192 = toPiece((&param_10), (&param_11), (&param_12), (&param_13));
    ql = _e192;
    let _e193 = m;
    param_14 = _e193;
    let _e194 = rot_1;
    param_15 = _e194;
    let _e195 = fall_1;
    param_16 = _e195;
    let _e196 = bend_1;
    param_17 = _e196;
    let _e197 = toPiece((&param_14), (&param_15), (&param_16), (&param_17));
    qr = _e197;
    let _e198 = ql;
    param_18 = _e198;
    param_19 = -1f;
    let _e199 = toCrack((&param_18), (&param_19));
    el = _e199;
    let _e200 = qr;
    param_20 = _e200;
    param_21 = 1f;
    let _e201 = toCrack((&param_20), (&param_21));
    er = _e201;
    let _e202 = ql;
    param_22 = _e202;
    let _e203 = el;
    param_23 = _e203;
    param_24 = 0.002f;
    let _e204 = cover((&param_22), (&param_23), (&param_24));
    cl = _e204;
    let _e205 = qr;
    param_25 = _e205;
    let _e206 = er;
    param_26 = _e206;
    param_27 = 0.002f;
    let _e207 = cover((&param_25), (&param_26), (&param_27));
    cr = _e207;
    let _e208 = load;
    let _e210 = t_1;
    lift = ((0.3f * _e208) + (0.7f * smoothstep(0f, 0.4f, _e210)));
    let _e214 = lift;
    o = (vec2<f32>(0.015f, -0.03f) * _e214);
    let _e216 = lift;
    soft = (0.004f + (0.05f * _e216));
    let _e219 = p_1;
    let _e220 = o;
    param_28 = (_e219 - _e220);
    let _e222 = rot_1;
    param_29 = _e222;
    let _e223 = fall_1;
    param_30 = _e223;
    let _e224 = bend_1;
    param_31 = _e224;
    let _e225 = toPiece((&param_28), (&param_29), (&param_30), (&param_31));
    sl = _e225;
    let _e226 = m;
    let _e228 = o[0u];
    let _e231 = o[1u];
    param_32 = (_e226 - vec2<f32>(-(_e228), _e231));
    let _e234 = rot_1;
    param_33 = _e234;
    let _e235 = fall_1;
    param_34 = _e235;
    let _e236 = bend_1;
    param_35 = _e236;
    let _e237 = toPiece((&param_32), (&param_33), (&param_34), (&param_35));
    sr = _e237;
    let _e240 = uniforms.shadow[3u];
    let _e241 = lift;
    let _e243 = sl;
    param_36 = _e243;
    param_37 = -1f;
    let _e244 = toCrack((&param_36), (&param_37));
    let _e245 = sl;
    param_38 = _e245;
    param_39 = _e244;
    let _e246 = soft;
    param_40 = _e246;
    let _e247 = cover((&param_38), (&param_39), (&param_40));
    let _e248 = sr;
    param_41 = _e248;
    param_42 = 1f;
    let _e249 = toCrack((&param_41), (&param_42));
    let _e250 = sr;
    param_43 = _e250;
    param_44 = _e249;
    let _e251 = soft;
    param_45 = _e251;
    let _e252 = cover((&param_43), (&param_44), (&param_45));
    sh = ((_e240 * _e241) * max(_e247, _e252));
    let _e255 = (*uv_2);
    param_46 = _e255;
    let _e256 = getToColor((&param_46));
    to = _e256;
    let _e257 = sh;
    let _e259 = to[3u];
    let _e260 = sh;
    alpha = (_e257 + (_e259 * (1f - _e260)));
    let _e265 = uniforms.shadow;
    let _e267 = sh;
    let _e269 = to;
    let _e272 = to[3u];
    let _e274 = sh;
    let _e278 = alpha;
    let _e281 = (((_e265.xyz * _e267) + ((_e269.xyz * _e272) * (1f - _e274))) / vec3(max(_e278, 0.00001f)));
    let _e282 = alpha;
    to = vec4<f32>(_e281.x, _e281.y, _e281.z, _e282);
    let _e287 = to;
    let _e288 = ql;
    param_47 = _e288;
    let _e289 = el;
    param_48 = _e289;
    param_49 = -1f;
    let _e290 = sa_1;
    param_50 = _e290;
    let _e291 = front_1;
    param_51 = _e291;
    let _e292 = t_1;
    param_52 = _e292;
    let _e293 = shade((&param_47), (&param_48), (&param_49), (&param_50), (&param_51), (&param_52));
    let _e294 = cl;
    col_1 = mix(_e287, _e293, vec4(_e294));
    let _e297 = col_1;
    let _e298 = qr;
    param_53 = _e298;
    let _e299 = er;
    param_54 = _e299;
    param_55 = 1f;
    let _e300 = sa_1;
    param_56 = _e300;
    let _e301 = front_1;
    param_57 = _e301;
    let _e302 = t_1;
    param_58 = _e302;
    let _e303 = shade((&param_53), (&param_54), (&param_55), (&param_56), (&param_57), (&param_58));
    let _e304 = cr;
    return mix(_e297, _e303, vec4(_e304));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.sag = params.sag;
    uniforms.jaggedness = params.jaggedness;
    uniforms.shadow = params.shadow;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
