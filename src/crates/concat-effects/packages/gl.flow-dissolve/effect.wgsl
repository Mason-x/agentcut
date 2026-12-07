// Adapted from gl-transitions@3.7.0 (FlowDissolve)
struct Params {
    direction_x: f32,
    direction_y: f32,
    travel: f32,
    swirl: f32,
    seed: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    direction: vec2<f32>,
    travel: f32,
    swirl: f32,
    seed: f32,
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

fn fold(p: ptr<function, vec2<f32>>, s: ptr<function, vec2<f32>>) -> vec2<f32> {
    var u: vec2<f32>;

    let _e55 = (*p);
    let _e56 = (*s);
    u = ((_e55 / _e56) + vec2(0.5f));
    let _e60 = u;
    let _e61 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e60 - (floor((_e60 / _e61)) * _e61)))));
}

fn stir(x: ptr<function, vec2<f32>>, e: ptr<function, mat3x3<f32>>) -> vec2<f32> {
    var rx: vec3<f32>;
    var ry: vec3<f32>;
    var g: vec3<f32>;

    let _e58 = (*x)[0u];
    let _e60 = (*e)[0];
    rx = (vec3(_e58) - _e60);
    let _e64 = (*x)[1u];
    let _e66 = (*e)[1];
    ry = (vec3(_e64) - _e66);
    let _e70 = (*e)[2];
    let _e71 = rx;
    let _e72 = rx;
    let _e74 = ry;
    let _e75 = ry;
    g = (_e70 * exp((-(((_e71 * _e72) + (_e74 * _e75))) / vec3(0.0289f))));
    let _e83 = g;
    let _e84 = ry;
    let _e87 = g;
    let _e88 = rx;
    return vec2<f32>(-(dot(_e83, _e84)), dot(_e87, _e88));
}

fn gl_hash(p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
    var p3_: vec3<f32>;

    let _e54 = (*p_1);
    p3_ = fract((_e54.xyx * vec3<f32>(0.1031f, 0.103f, 0.0973f)));
    let _e58 = p3_;
    let _e59 = p3_;
    let _e64 = p3_;
    p3_ = (_e64 + vec3(dot(_e58, (_e59.yxz + vec3(33.33f)))));
    let _e67 = p3_;
    let _e69 = p3_;
    let _e72 = p3_;
    return fract(((_e67.xxy + _e69.yzz) * _e72.zyx));
}

fn eddy(c: ptr<function, vec2<f32>>) -> vec3<f32> {
    var h: vec3<f32>;
    var param: vec2<f32>;

    let _e55 = (*c);
    let _e57 = uniforms.seed;
    param = (_e55 + vec2((47f * _e57)));
    let _e61 = gl_hash((&param));
    h = _e61;
    let _e62 = (*c);
    let _e65 = h;
    let _e71 = (((_e62 + vec2(0.5f)) + ((_e65.xy - vec2(0.5f)) * 0.4f)) * 0.5f);
    let _e73 = h[2u];
    let _e77 = h[2u];
    return vec3<f32>(_e71.x, _e71.y, (select(1f, -1f, (_e73 < 0.5f)) * (0.7f + (0.6f * abs((_e77 - 0.5f))))));
}

fn eddies(c_1: ptr<function, vec2<f32>>) -> mat3x3<f32> {
    var l: vec3<f32>;
    var param_1: vec2<f32>;
    var m: vec3<f32>;
    var param_2: vec2<f32>;
    var r: vec3<f32>;
    var param_3: vec2<f32>;

    let _e59 = (*c_1);
    param_1 = (_e59 - vec2<f32>(1f, 0f));
    let _e61 = eddy((&param_1));
    l = _e61;
    let _e62 = (*c_1);
    param_2 = _e62;
    let _e63 = eddy((&param_2));
    m = _e63;
    let _e64 = (*c_1);
    param_3 = (_e64 + vec2<f32>(1f, 0f));
    let _e66 = eddy((&param_3));
    r = _e66;
    let _e68 = l[0u];
    let _e70 = m[0u];
    let _e72 = r[0u];
    let _e74 = l[1u];
    let _e76 = m[1u];
    let _e78 = r[1u];
    let _e80 = l[2u];
    let _e82 = m[2u];
    let _e84 = r[2u];
    return mat3x3<f32>(vec3<f32>(_e68, _e70, _e72), vec3<f32>(_e74, _e76, _e78), vec3<f32>(_e80, _e82, _e84));
}

fn flow(x_1: ptr<function, vec2<f32>>, drift: ptr<function, vec2<f32>>, cell: ptr<function, vec2<f32>>, e0_: ptr<function, mat3x3<f32>>, e1_: ptr<function, mat3x3<f32>>, e2_: ptr<function, mat3x3<f32>>) -> vec2<f32> {
    var c_2: vec2<f32>;
    var param_4: vec2<f32>;
    var param_5: vec2<f32>;
    var param_6: vec2<f32>;
    var param_7: vec2<f32>;
    var param_8: mat3x3<f32>;
    var param_9: vec2<f32>;
    var param_10: mat3x3<f32>;
    var param_11: vec2<f32>;
    var param_12: mat3x3<f32>;

    let _e68 = (*x_1);
    c_2 = floor((_e68 / vec2(0.5f)));
    let _e72 = c_2;
    let _e73 = (*cell);
    if any((_e72 != _e73)) {
        let _e76 = c_2;
        (*cell) = _e76;
        let _e77 = c_2;
        param_4 = (_e77 - vec2<f32>(0f, 1f));
        let _e79 = eddies((&param_4));
        (*e0_) = _e79;
        let _e80 = c_2;
        param_5 = _e80;
        let _e81 = eddies((&param_5));
        (*e1_) = _e81;
        let _e82 = c_2;
        param_6 = (_e82 + vec2<f32>(0f, 1f));
        let _e84 = eddies((&param_6));
        (*e2_) = _e84;
    }
    let _e85 = (*drift);
    let _e87 = uniforms.swirl;
    let _e89 = (*x_1);
    param_7 = _e89;
    let _e90 = (*e0_);
    param_8 = _e90;
    let _e91 = stir((&param_7), (&param_8));
    let _e92 = (*x_1);
    param_9 = _e92;
    let _e93 = (*e1_);
    param_10 = _e93;
    let _e94 = stir((&param_9), (&param_10));
    let _e96 = (*x_1);
    param_11 = _e96;
    let _e97 = (*e2_);
    param_12 = _e97;
    let _e98 = stir((&param_11), (&param_12));
    return (_e85 + (((_e91 + _e94) + _e98) * (_e87 * 9f)));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var d: vec2<f32>;
    var s_1: vec2<f32>;
    var x_2: vec2<f32>;
    var e_1: f32;
    var ha: f32;
    var hb: f32;
    var hf: f32;
    var cell_1: vec2<f32>;
    var e0_1: mat3x3<f32>;
    var e1_1: mat3x3<f32>;
    var e2_1: mat3x3<f32>;
    var xf: vec2<f32>;
    var i: i32;
    var mid: vec2<f32>;
    var param_13: vec2<f32>;
    var param_14: vec2<f32>;
    var param_15: vec2<f32>;
    var param_16: mat3x3<f32>;
    var param_17: mat3x3<f32>;
    var param_18: mat3x3<f32>;
    var param_19: vec2<f32>;
    var param_20: vec2<f32>;
    var param_21: vec2<f32>;
    var param_22: mat3x3<f32>;
    var param_23: mat3x3<f32>;
    var param_24: mat3x3<f32>;
    var ext: f32;
    var f: f32;
    var m_1: f32;
    var xa: vec2<f32>;
    var xb: vec2<f32>;
    var a: vec4<f32>;
    var b: vec4<f32>;
    var wsum: f32;
    var i_1: i32;
    var t: f32;
    var t2_: f32;
    var t4_: f32;
    var w: f32;
    var param_25: vec2<f32>;
    var param_26: vec2<f32>;
    var param_27: vec2<f32>;
    var param_28: mat3x3<f32>;
    var param_29: mat3x3<f32>;
    var param_30: mat3x3<f32>;
    var c_3: vec4<f32>;
    var param_31: vec2<f32>;
    var param_32: vec2<f32>;
    var param_33: vec2<f32>;
    var param_34: vec2<f32>;
    var param_35: vec2<f32>;
    var param_36: vec2<f32>;
    var param_37: mat3x3<f32>;
    var param_38: mat3x3<f32>;
    var param_39: mat3x3<f32>;
    var c_4: vec4<f32>;
    var param_40: vec2<f32>;
    var param_41: vec2<f32>;
    var param_42: vec2<f32>;
    var c_5: vec4<f32>;
    var local: vec4<f32>;

    let _e115 = uniforms.direction;
    d = normalize(_e115);
    let _e118 = uniforms.ratio;
    let _e121 = uniforms.ratio;
    s_1 = (vec2<f32>(_e118, 1f) / vec2(min(_e121, 1f)));
    let _e125 = (*uv_2);
    let _e128 = s_1;
    x_2 = ((_e125 - vec2(0.5f)) * _e128);
    let _e131 = uniforms.progress;
    let _e133 = uniforms.progress;
    let _e136 = uniforms.progress;
    e_1 = ((_e131 * _e133) * (3f - (2f * _e136)));
    let _e141 = uniforms.travel;
    let _e143 = e_1;
    ha = ((-(_e141) * _e143) / 16f);
    let _e147 = uniforms.travel;
    let _e148 = e_1;
    hb = ((_e147 * (1f - _e148)) / 16f);
    let _e153 = uniforms.progress;
    hf = (-0.07f * sin((3.1415927f * _e153)));
    cell_1 = vec2<f32>(100000f, 100000f);
    e0_1 = mat3x3<f32>(vec3<f32>(0f, 0f, 0f), vec3<f32>(0f, 0f, 0f), vec3<f32>(0f, 0f, 0f));
    e1_1 = mat3x3<f32>(vec3<f32>(0f, 0f, 0f), vec3<f32>(0f, 0f, 0f), vec3<f32>(0f, 0f, 0f));
    e2_1 = mat3x3<f32>(vec3<f32>(0f, 0f, 0f), vec3<f32>(0f, 0f, 0f), vec3<f32>(0f, 0f, 0f));
    let _e157 = x_2;
    xf = _e157;
    i = 0i;
    loop {
        let _e158 = i;
        if (_e158 < 16i) {
            let _e160 = xf;
            let _e161 = hf;
            let _e163 = xf;
            param_13 = _e163;
            param_14 = vec2<f32>(0f, 0f);
            let _e164 = cell_1;
            param_15 = _e164;
            let _e165 = e0_1;
            param_16 = _e165;
            let _e166 = e1_1;
            param_17 = _e166;
            let _e167 = e2_1;
            param_18 = _e167;
            let _e168 = flow((&param_13), (&param_14), (&param_15), (&param_16), (&param_17), (&param_18));
            let _e169 = param_15;
            cell_1 = _e169;
            let _e170 = param_16;
            e0_1 = _e170;
            let _e171 = param_17;
            e1_1 = _e171;
            let _e172 = param_18;
            e2_1 = _e172;
            mid = (_e160 + (_e168 * (0.5f * _e161)));
            let _e175 = hf;
            let _e176 = mid;
            param_19 = _e176;
            param_20 = vec2<f32>(0f, 0f);
            let _e177 = cell_1;
            param_21 = _e177;
            let _e178 = e0_1;
            param_22 = _e178;
            let _e179 = e1_1;
            param_23 = _e179;
            let _e180 = e2_1;
            param_24 = _e180;
            let _e181 = flow((&param_19), (&param_20), (&param_21), (&param_22), (&param_23), (&param_24));
            let _e182 = param_21;
            cell_1 = _e182;
            let _e183 = param_22;
            e0_1 = _e183;
            let _e184 = param_23;
            e1_1 = _e184;
            let _e185 = param_24;
            e2_1 = _e185;
            let _e187 = xf;
            xf = (_e187 + (_e181 * _e175));
            continue;
        } else {
            break;
        }
        continuing {
            let _e189 = i;
            i = (_e189 + 1i);
        }
    }
    let _e191 = d;
    let _e193 = s_1;
    ext = ((0.5f * dot(abs(_e191), _e193)) + 0.02f);
    let _e197 = ext;
    let _e199 = ext;
    let _e201 = uniforms.progress;
    let _e202 = e_1;
    let _e206 = xf;
    let _e207 = d;
    f = (mix(-(_e197), _e199, (0.5f * (_e201 + _e202))) - dot(_e206, _e207));
    let _e210 = f;
    m_1 = smoothstep(-0.006f, 0.006f, _e210);
    let _e212 = x_2;
    xa = _e212;
    let _e213 = x_2;
    xb = _e213;
    a = vec4<f32>(0f, 0f, 0f, 0f);
    b = vec4<f32>(0f, 0f, 0f, 0f);
    wsum = 0f;
    i_1 = 1i;
    loop {
        let _e214 = i_1;
        if (_e214 <= 16i) {
            let _e216 = i_1;
            t = (f32(_e216) / 16f);
            let _e219 = t;
            let _e220 = t;
            t2_ = (_e219 * _e220);
            let _e222 = t2_;
            let _e223 = t2_;
            t4_ = (_e222 * _e223);
            let _e225 = t4_;
            let _e226 = t4_;
            w = (0.02f + (_e225 * _e226));
            let _e229 = w;
            let _e230 = wsum;
            wsum = (_e230 + _e229);
            let _e232 = m_1;
            if (_e232 < 1f) {
                let _e234 = ha;
                let _e235 = d;
                let _e237 = xa;
                param_25 = _e237;
                param_26 = (_e235 * 0.5f);
                let _e238 = cell_1;
                param_27 = _e238;
                let _e239 = e0_1;
                param_28 = _e239;
                let _e240 = e1_1;
                param_29 = _e240;
                let _e241 = e2_1;
                param_30 = _e241;
                let _e242 = flow((&param_25), (&param_26), (&param_27), (&param_28), (&param_29), (&param_30));
                let _e243 = param_27;
                cell_1 = _e243;
                let _e244 = param_28;
                e0_1 = _e244;
                let _e245 = param_29;
                e1_1 = _e245;
                let _e246 = param_30;
                e2_1 = _e246;
                let _e248 = xa;
                xa = (_e248 + (_e242 * _e234));
                let _e250 = xa;
                param_31 = _e250;
                let _e251 = s_1;
                param_32 = _e251;
                let _e252 = fold((&param_31), (&param_32));
                param_33 = _e252;
                let _e253 = getFromColor((&param_33));
                c_3 = _e253;
                let _e254 = w;
                let _e255 = c_3;
                let _e258 = c_3[3u];
                let _e259 = (_e255.xyz * _e258);
                let _e261 = c_3[3u];
                let _e267 = a;
                a = (_e267 + (vec4<f32>(_e259.x, _e259.y, _e259.z, _e261) * _e254));
            }
            let _e269 = m_1;
            if (_e269 > 0f) {
                let _e271 = hb;
                let _e272 = d;
                let _e274 = xb;
                param_34 = _e274;
                param_35 = (_e272 * 0.5f);
                let _e275 = cell_1;
                param_36 = _e275;
                let _e276 = e0_1;
                param_37 = _e276;
                let _e277 = e1_1;
                param_38 = _e277;
                let _e278 = e2_1;
                param_39 = _e278;
                let _e279 = flow((&param_34), (&param_35), (&param_36), (&param_37), (&param_38), (&param_39));
                let _e280 = param_36;
                cell_1 = _e280;
                let _e281 = param_37;
                e0_1 = _e281;
                let _e282 = param_38;
                e1_1 = _e282;
                let _e283 = param_39;
                e2_1 = _e283;
                let _e285 = xb;
                xb = (_e285 + (_e279 * _e271));
                let _e287 = xb;
                param_40 = _e287;
                let _e288 = s_1;
                param_41 = _e288;
                let _e289 = fold((&param_40), (&param_41));
                param_42 = _e289;
                let _e290 = getToColor((&param_42));
                c_4 = _e290;
                let _e291 = w;
                let _e292 = c_4;
                let _e295 = c_4[3u];
                let _e296 = (_e292.xyz * _e295);
                let _e298 = c_4[3u];
                let _e304 = b;
                b = (_e304 + (vec4<f32>(_e296.x, _e296.y, _e296.z, _e298) * _e291));
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e306 = i_1;
            i_1 = (_e306 + 1i);
        }
    }
    let _e308 = a;
    let _e309 = b;
    let _e310 = m_1;
    let _e313 = wsum;
    c_5 = (mix(_e308, _e309, vec4(_e310)) / vec4(_e313));
    let _e316 = m_1;
    let _e319 = f;
    let _e326 = uniforms.progress;
    let _e331 = c_5;
    let _e333 = (_e331.xyz * (1f - (((0.3f * (1f - _e316)) * exp((-(abs(_e319)) / 0.03f))) * sin((3.1415927f * _e326)))));
    c_5[0u] = _e333.x;
    c_5[1u] = _e333.y;
    c_5[2u] = _e333.z;
    let _e341 = c_5[3u];
    if (_e341 > 0f) {
        let _e343 = c_5;
        let _e346 = c_5[3u];
        let _e348 = (_e343.xyz / vec3(_e346));
        let _e350 = c_5[3u];
        local = vec4<f32>(_e348.x, _e348.y, _e348.z, _e350);
    } else {
        local = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e355 = local;
    return _e355;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.direction = vec2<f32>(params.direction_x, params.direction_y);
    uniforms.travel = params.travel;
    uniforms.swirl = params.swirl;
    uniforms.seed = params.seed;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
