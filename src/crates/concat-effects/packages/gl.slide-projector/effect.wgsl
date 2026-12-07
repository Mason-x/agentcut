// Adapted from gl-transitions@3.7.0 (SlideProjector)
struct Params {
    bounce: f32,
    defocus: f32,
    flicker: f32,
    lamp_color: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    bounce: f32,
    defocus: f32,
    flicker: f32,
    lampColor: vec4<f32>,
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

fn band(y: ptr<function, f32>, a: ptr<function, f32>, b: ptr<function, f32>, aa: ptr<function, f32>) -> f32 {
    let _e61 = (*y);
    let _e62 = (*a);
    let _e64 = (*b);
    let _e65 = (*y);
    let _e68 = (*aa);
    return clamp(((min((_e61 - _e62), (_e64 - _e65)) / _e68) + 0.5f), 0f, 1f);
}

fn gate(q: ptr<function, vec2<f32>>, yf: ptr<function, f32>, yt: ptr<function, f32>, light: ptr<function, f32>, shade: ptr<function, f32>) -> vec4<f32> {
    var af: f32;
    var at: f32;
    var c: vec4<f32>;
    var mf: f32;
    var param: f32;
    var param_1: f32;
    var param_2: f32;
    var param_3: f32;
    var mt: f32;
    var param_4: f32;
    var param_5: f32;
    var param_6: f32;
    var param_7: f32;
    var pf: f32;
    var param_8: f32;
    var param_9: f32;
    var param_10: f32;
    var param_11: f32;
    var t: vec4<f32>;
    var param_12: vec2<f32>;
    var pt: f32;
    var param_13: f32;
    var param_14: f32;
    var param_15: f32;
    var param_16: f32;
    var t_1: vec4<f32>;
    var param_17: vec2<f32>;

    let _e89 = (*yf);
    af = ((0.0015f * min((abs(_e89) * 400f), 1f)) + 0.000001f);
    let _e95 = (*yt);
    at = ((0.0015f * min((abs(_e95) * 400f), 1f)) + 0.000001f);
    let _e102 = uniforms.lampColor;
    let _e106 = uniforms.lampColor[3u];
    let _e108 = (*light);
    let _e109 = ((_e102.xyz * _e106) * _e108);
    let _e112 = uniforms.lampColor[3u];
    c = vec4<f32>(_e109.x, _e109.y, _e109.z, _e112);
    let _e117 = (*yf);
    let _e119 = (*yf);
    let _e123 = (*q)[1u];
    param = _e123;
    param_1 = (_e117 - 0.07f);
    param_2 = ((_e119 + 1f) + 0.07f);
    let _e124 = af;
    param_3 = _e124;
    let _e125 = band((&param), (&param_1), (&param_2), (&param_3));
    mf = _e125;
    let _e126 = (*yt);
    let _e128 = (*yt);
    let _e132 = (*q)[1u];
    param_4 = _e132;
    param_5 = (_e126 - 0.07f);
    param_6 = ((_e128 + 1f) + 0.07f);
    let _e133 = at;
    param_7 = _e133;
    let _e134 = band((&param_4), (&param_5), (&param_6), (&param_7));
    mt = _e134;
    let _e135 = mf;
    let _e136 = mt;
    let _e140 = c;
    let _e142 = (_e140.xyz * (1f - (0.96f * max(_e135, _e136))));
    c[0u] = _e142.x;
    c[1u] = _e142.y;
    c[2u] = _e142.z;
    let _e149 = (*yf);
    let _e152 = (*q)[1u];
    param_8 = _e152;
    let _e153 = (*yf);
    param_9 = _e153;
    param_10 = (_e149 + 1f);
    let _e154 = af;
    param_11 = _e154;
    let _e155 = band((&param_8), (&param_9), (&param_10), (&param_11));
    pf = _e155;
    let _e156 = pf;
    if (_e156 > 0f) {
        let _e159 = (*q)[0u];
        let _e161 = (*q)[1u];
        let _e162 = (*yf);
        param_12 = vec2<f32>(_e159, (_e161 - _e162));
        let _e165 = getFromColor((&param_12));
        t = _e165;
        let _e166 = c;
        let _e167 = t;
        let _e170 = t[3u];
        let _e172 = (*shade);
        let _e173 = ((_e167.xyz * _e170) * _e172);
        let _e175 = t[3u];
        let _e180 = pf;
        c = mix(_e166, vec4<f32>(_e173.x, _e173.y, _e173.z, _e175), vec4(_e180));
    }
    let _e183 = (*yt);
    let _e186 = (*q)[1u];
    param_13 = _e186;
    let _e187 = (*yt);
    param_14 = _e187;
    param_15 = (_e183 + 1f);
    let _e188 = at;
    param_16 = _e188;
    let _e189 = band((&param_13), (&param_14), (&param_15), (&param_16));
    pt = _e189;
    let _e190 = pt;
    if (_e190 > 0f) {
        let _e193 = (*q)[0u];
        let _e195 = (*q)[1u];
        let _e196 = (*yt);
        param_17 = vec2<f32>(_e193, (_e195 - _e196));
        let _e199 = getToColor((&param_17));
        t_1 = _e199;
        let _e200 = c;
        let _e201 = t_1;
        let _e204 = t_1[3u];
        let _e206 = (*shade);
        let _e207 = ((_e201.xyz * _e204) * _e206);
        let _e209 = t_1[3u];
        let _e214 = pt;
        c = mix(_e200, vec4<f32>(_e207.x, _e207.y, _e207.z, _e209), vec4(_e214));
    }
    let _e217 = c;
    return _e217;
}

fn gl_hash(n: ptr<function, f32>) -> f32 {
    var p3_: vec3<f32>;

    let _e59 = (*n);
    p3_ = fract((vec3(_e59) * 0.1031f));
    let _e63 = p3_;
    let _e64 = p3_;
    let _e69 = p3_;
    p3_ = (_e69 + vec3(dot(_e63, (_e64.yzx + vec3(33.33f)))));
    let _e73 = p3_[0u];
    let _e75 = p3_[1u];
    let _e78 = p3_[2u];
    return fract(((_e73 + _e75) * _e78));
}

fn blurAmount(p: ptr<function, f32>) -> f32 {
    var s: f32;
    var k: f32;
    var hunt: f32;

    let _e61 = (*p);
    s = clamp(((_e61 - 0.56f) / 0.4f), 0f, 1f);
    let _e65 = s;
    k = (1f - _e65);
    let _e67 = s;
    let _e72 = k;
    hunt = (abs(cos(((_e67 * 3.1415927f) * 1.5f))) * _e72);
    let _e74 = (*p);
    let _e76 = (*p);
    let _e78 = hunt;
    return (smoothstep(0.04f, 0.3f, _e74) * select(_e78, 1f, (_e76 < 0.56f)));
}

fn dropIn(p_1: ptr<function, f32>) -> f32 {
    var v: f32;
    var y_1: f32;
    var w: f32;
    var h: f32;
    var s1_: f32;
    var s2_: f32;

    let _e64 = (*p_1);
    v = clamp(((_e64 - 0.37f) / 0.19f), 0f, 1f);
    let _e68 = v;
    let _e69 = v;
    y_1 = (1.07f * (1f - (_e68 * _e69)));
    let _e73 = (*p_1);
    w = clamp(((_e73 - 0.56f) / 0.22f), 0f, 1f);
    let _e78 = uniforms.bounce;
    h = (0.06f * _e78);
    let _e80 = w;
    s1_ = clamp((_e80 / 0.72f), 0f, 1f);
    let _e83 = w;
    s2_ = clamp(((_e83 - 0.72f) / 0.28f), 0f, 1f);
    let _e87 = y_1;
    let _e88 = h;
    let _e90 = s1_;
    let _e92 = s1_;
    let _e96 = h;
    let _e99 = s2_;
    let _e101 = s2_;
    return ((_e87 + (((_e88 * 4f) * _e90) * (1f - _e92))) + ((((_e96 * 0.15f) * 4f) * _e99) * (1f - _e101)));
}

fn liftOut(p_2: ptr<function, f32>) -> f32 {
    var u: f32;
    var d: f32;
    var s_1: f32;

    let _e61 = (*p_2);
    u = clamp(((_e61 - 0.05f) / 0.3f), 0f, 1f);
    let _e65 = (*p_2);
    d = clamp((_e65 / 0.12f), 0f, 1f);
    let _e68 = d;
    s_1 = sin((3.1415927f * _e68));
    let _e71 = u;
    let _e73 = u;
    let _e75 = u;
    let _e80 = uniforms.bounce;
    let _e83 = s_1;
    let _e85 = s_1;
    return ((((1.07f * _e71) * _e73) * (0.6f + (0.4f * _e75))) - (((0.004f + (0.012f * _e80)) * _e83) * _e85));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p_3: f32;
    var yf_1: f32;
    var param_18: f32;
    var yt_1: f32;
    var param_19: f32;
    var dp: f32;
    var vf: f32;
    var param_20: f32;
    var param_21: f32;
    var vt: f32;
    var param_22: f32;
    var param_23: f32;
    var smear: f32;
    var b_1: f32;
    var param_24: f32;
    var radius: f32;
    var zoom: f32;
    var c0_: vec2<f32>;
    var env: f32;
    var fc: f32;
    var fl: f32;
    var param_25: f32;
    var param_26: f32;
    var d_1: vec2<f32>;
    var light_1: f32;
    var shade_1: f32;
    var c_1: vec4<f32>;
    var param_27: vec2<f32>;
    var param_28: f32;
    var param_29: f32;
    var param_30: f32;
    var param_31: f32;
    var local: vec4<f32>;
    var i: i32;
    var fi: f32;
    var a_1: f32;
    var o: vec2<f32>;
    var q_1: vec2<f32>;
    var param_32: vec2<f32>;
    var param_33: f32;
    var param_34: f32;
    var param_35: f32;
    var param_36: f32;
    var local_1: vec4<f32>;

    let _e103 = uniforms.progress;
    p_3 = _e103;
    let _e104 = p_3;
    param_18 = _e104;
    let _e105 = liftOut((&param_18));
    yf_1 = _e105;
    let _e106 = p_3;
    param_19 = _e106;
    let _e107 = dropIn((&param_19));
    yt_1 = _e107;
    dp = 0.004f;
    let _e108 = p_3;
    let _e109 = dp;
    param_20 = (_e108 + _e109);
    let _e111 = liftOut((&param_20));
    let _e112 = p_3;
    let _e113 = dp;
    param_21 = (_e112 - _e113);
    let _e115 = liftOut((&param_21));
    let _e117 = dp;
    vf = ((_e111 - _e115) / (2f * _e117));
    let _e120 = p_3;
    let _e121 = dp;
    param_22 = (_e120 + _e121);
    let _e123 = dropIn((&param_22));
    let _e124 = p_3;
    let _e125 = dp;
    param_23 = (_e124 - _e125);
    let _e127 = dropIn((&param_23));
    let _e129 = dp;
    vt = ((_e123 - _e127) / (2f * _e129));
    let _e132 = vf;
    let _e134 = vt;
    smear = min((max(abs(_e132), abs(_e134)) * 0.012f), 0.07f);
    let _e139 = p_3;
    param_24 = _e139;
    let _e140 = blurAmount((&param_24));
    b_1 = _e140;
    let _e142 = uniforms.defocus;
    let _e144 = b_1;
    radius = ((_e142 * 0.02f) * _e144);
    let _e147 = uniforms.defocus;
    let _e149 = b_1;
    zoom = (1f + ((0.025f * _e147) * _e149));
    let _e152 = (*uv_2);
    let _e155 = zoom;
    c0_ = (((_e152 - vec2(0.5f)) / vec2(_e155)) + vec2(0.5f));
    let _e160 = p_3;
    let _e162 = p_3;
    env = (smoothstep(0f, 0.12f, _e160) * (1f - smoothstep(0.72f, 1f, _e162)));
    let _e166 = p_3;
    fc = (_e166 * 30f);
    let _e168 = fc;
    param_25 = floor(_e168);
    let _e170 = gl_hash((&param_25));
    let _e171 = fc;
    param_26 = (floor(_e171) + 1f);
    let _e174 = gl_hash((&param_26));
    let _e175 = fc;
    fl = mix(_e170, _e174, smoothstep(0.3f, 0.7f, fract(_e175)));
    let _e179 = (*uv_2);
    let _e183 = uniforms.ratio;
    let _e187 = uniforms.ratio;
    let _e189 = uniforms.ratio;
    d_1 = (((_e179 - vec2(0.5f)) * vec2<f32>(_e183, 1f)) / vec2((0.5f * sqrt(((_e187 * _e189) + 1f)))));
    let _e196 = d_1;
    let _e197 = d_1;
    let _e202 = uniforms.flicker;
    let _e204 = fl;
    let _e206 = env;
    light_1 = ((1f - (0.3f * dot(_e196, _e197))) * (1f - (((0.3f * _e202) * _e204) * _e206)));
    let _e210 = light_1;
    let _e212 = env;
    shade_1 = mix(1f, (0.92f * _e210), _e212);
    let _e214 = radius;
    let _e215 = smear;
    if ((_e214 + _e215) < 0.0001f) {
        let _e218 = c0_;
        param_27 = _e218;
        let _e219 = yf_1;
        param_28 = _e219;
        let _e220 = yt_1;
        param_29 = _e220;
        let _e221 = light_1;
        param_30 = _e221;
        let _e222 = shade_1;
        param_31 = _e222;
        let _e223 = gate((&param_27), (&param_28), (&param_29), (&param_30), (&param_31));
        c_1 = _e223;
        let _e225 = c_1[3u];
        if (_e225 > 0f) {
            let _e227 = c_1;
            let _e230 = c_1[3u];
            let _e232 = (_e227.xyz / vec3(_e230));
            let _e234 = c_1[3u];
            local = vec4<f32>(_e232.x, _e232.y, _e232.z, _e234);
        } else {
            local = vec4<f32>(0f, 0f, 0f, 0f);
        }
        let _e239 = local;
        return _e239;
    }
    c_1 = vec4<f32>(0f, 0f, 0f, 0f);
    i = 0i;
    loop {
        let _e240 = i;
        if (_e240 < 16i) {
            let _e242 = i;
            fi = f32(_e242);
            let _e244 = fi;
            a_1 = (_e244 * 2.39996f);
            let _e246 = fi;
            let _e250 = a_1;
            let _e253 = uniforms.ratio;
            let _e255 = a_1;
            let _e259 = radius;
            o = ((vec2<f32>((cos(_e250) / _e253), sin(_e255)) * sqrt(((_e246 + 0.5f) / 16f))) * _e259);
            let _e261 = fi;
            let _e265 = smear;
            let _e268 = o[1u];
            o[1u] = (_e268 + ((((_e261 + 0.5f) / 16f) - 0.5f) * _e265));
            let _e271 = c0_;
            let _e272 = o;
            q_1 = (vec2(1f) - abs((vec2(1f) - abs((_e271 + _e272)))));
            let _e280 = q_1;
            param_32 = _e280;
            let _e281 = yf_1;
            param_33 = _e281;
            let _e282 = yt_1;
            param_34 = _e282;
            let _e283 = light_1;
            param_35 = _e283;
            let _e284 = shade_1;
            param_36 = _e284;
            let _e285 = gate((&param_32), (&param_33), (&param_34), (&param_35), (&param_36));
            let _e286 = c_1;
            c_1 = (_e286 + _e285);
            continue;
        } else {
            break;
        }
        continuing {
            let _e288 = i;
            i = (_e288 + 1i);
        }
    }
    let _e290 = c_1;
    c_1 = (_e290 / vec4(16f));
    let _e294 = c_1[3u];
    if (_e294 > 0f) {
        let _e296 = c_1;
        let _e299 = c_1[3u];
        let _e301 = (_e296.xyz / vec3(_e299));
        let _e303 = c_1[3u];
        local_1 = vec4<f32>(_e301.x, _e301.y, _e301.z, _e303);
    } else {
        local_1 = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e308 = local_1;
    return _e308;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.bounce = params.bounce;
    uniforms.defocus = params.defocus;
    uniforms.flicker = params.flicker;
    uniforms.lampColor = params.lamp_color;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
