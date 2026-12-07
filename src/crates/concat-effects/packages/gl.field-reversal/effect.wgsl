// Adapted from gl-transitions@3.7.0 (FieldReversal)
struct Params {
    needles: f32,
    stretch: f32,
    relief: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    needles: f32,
    stretch: f32,
    relief: f32,
}

var<private> uniforms: GlUniforms;
struct Needle {
    rank: f32,
    cover: f32,
    side: f32,
    lit: f32,
    at: vec2<f32>,
}



fn pm(c: ptr<function, vec4<f32>>) -> vec4<f32> {
    let _e54 = (*c);
    let _e57 = (*c)[3u];
    let _e58 = (_e54.xyz * _e57);
    let _e60 = (*c)[3u];
    return vec4<f32>(_e58.x, _e58.y, _e58.z, _e60);
}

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

fn over(col: ptr<function, vec4<f32>>, k: ptr<function, Needle>, s: ptr<function, vec2<f32>>) -> vec4<f32> {
    var uv_2: vec2<f32>;
    var c_1: vec4<f32>;
    var local: vec4<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec4<f32>;

    let _e63 = (*k).at;
    let _e64 = (*s);
    uv_2 = clamp(((_e63 / _e64) + vec2(0.5f)), vec2(0f), vec2(1f));
    let _e72 = (*k).side;
    if (_e72 > 0f) {
        let _e74 = uv_2;
        param = _e74;
        let _e75 = getFromColor((&param));
        local = _e75;
    } else {
        let _e76 = uv_2;
        param_1 = _e76;
        let _e77 = getToColor((&param_1));
        local = _e77;
    }
    let _e78 = local;
    param_2 = _e78;
    let _e79 = pm((&param_2));
    c_1 = _e79;
    let _e81 = (*k).lit;
    let _e83 = c_1;
    let _e85 = (_e83.xyz * (1f + _e81));
    c_1[0u] = _e85.x;
    c_1[1u] = _e85.y;
    c_1[2u] = _e85.z;
    let _e92 = (*col);
    let _e93 = c_1;
    let _e95 = (*k).cover;
    return mix(_e92, _e93, vec4(_e95));
}

fn hold(x: ptr<function, vec2<f32>>, d: ptr<function, vec2<f32>>) -> f32 {
    var far: f32;
    var late: f32;
    var y: f32;

    let _e58 = (*x);
    let _e59 = (*d);
    let _e62 = (*x);
    let _e63 = (*d);
    far = min(length((_e58 - _e59)), length((_e62 + _e63)));
    let _e67 = far;
    let _e69 = far;
    late = ((0.08f * _e67) / (_e69 + 0.4f));
    let _e73 = uniforms.progress;
    let _e75 = uniforms.progress;
    let _e78 = late;
    y = clamp(((min(_e73, (1f - _e75)) - _e78) / 0.2f), 0f, 1f);
    let _e82 = y;
    let _e83 = y;
    let _e85 = y;
    let _e86 = y;
    return (_e82 * ((1f + _e83) - (_e85 * _e86)));
}

fn field(x_1: ptr<function, vec2<f32>>, d_1: ptr<function, vec2<f32>>) -> vec2<f32> {
    var u: vec2<f32>;
    var v: vec2<f32>;
    var f: vec2<f32>;

    let _e58 = (*x_1);
    let _e59 = (*d_1);
    u = (_e58 - _e59);
    let _e61 = (*x_1);
    let _e62 = (*d_1);
    v = (_e61 + _e62);
    let _e64 = u;
    let _e65 = u;
    let _e66 = u;
    let _e71 = v;
    let _e72 = v;
    let _e73 = v;
    f = ((_e64 / vec2((dot(_e65, _e66) + 0.004f))) - (_e71 / vec2((dot(_e72, _e73) + 0.004f))));
    let _e79 = f;
    let _e80 = f;
    return (_e79 / vec2(max(length(_e80), 0.0001f)));
}

fn hash2(p: ptr<function, vec2<f32>>) -> vec2<f32> {
    var q: vec3<f32>;

    let _e55 = (*p);
    q = fract((_e55.xyx * vec3<f32>(0.1031f, 0.103f, 0.0973f)));
    let _e59 = q;
    let _e60 = q;
    let _e65 = q;
    q = (_e65 + vec3(dot(_e59, (_e60.yzx + vec3(33.33f)))));
    let _e68 = q;
    let _e70 = q;
    let _e73 = q;
    return fract(((_e68.xx + _e70.yz) * _e73.zy));
}

fn pole(a: ptr<function, f32>) -> vec2<f32> {
    let _e54 = (*a);
    let _e56 = (*a);
    return (vec2<f32>(cos(_e54), sin(_e56)) * 0.3f);
}

fn gl_transition(uv_3: ptr<function, vec2<f32>>) -> vec4<f32> {
    var s_1: vec2<f32>;
    var x_2: vec2<f32>;
    var n: f32;
    var e: f32;
    var d0_: vec2<f32>;
    var param_3: f32;
    var d1_: vec2<f32>;
    var param_4: f32;
    var cell: vec2<f32>;
    var px: f32;
    var k1_: Needle;
    var k2_: Needle;
    var k3_: Needle;
    var j: i32;
    var i: i32;
    var id: vec2<f32>;
    var h: vec2<f32>;
    var param_5: vec2<f32>;
    var c_2: vec2<f32>;
    var b: vec2<f32>;
    var param_6: vec2<f32>;
    var param_7: vec2<f32>;
    var d_2: vec2<f32>;
    var u_1: f32;
    var v_1: f32;
    var turned: f32;
    var param_8: vec2<f32>;
    var param_9: vec2<f32>;
    var w: f32;
    var cov: f32;
    var g: f32;
    var param_10: vec2<f32>;
    var param_11: vec2<f32>;
    var sheen: f32;
    var lit: f32;
    var k_1: Needle;
    var g_1: f32;
    var param_12: vec2<f32>;
    var param_13: vec2<f32>;
    var col_1: vec4<f32>;
    var param_14: vec2<f32>;
    var param_15: vec4<f32>;
    var param_16: vec2<f32>;
    var param_17: vec4<f32>;
    var param_18: vec2<f32>;
    var param_19: vec2<f32>;
    var param_20: vec2<f32>;
    var param_21: vec2<f32>;
    var param_22: vec4<f32>;
    var param_23: Needle;
    var param_24: vec2<f32>;
    var param_25: vec4<f32>;
    var param_26: Needle;
    var param_27: vec2<f32>;
    var param_28: vec4<f32>;
    var param_29: Needle;
    var param_30: vec2<f32>;
    var local_1: vec4<f32>;
    var phi_436_: bool;

    let _e113 = uniforms.ratio;
    let _e116 = uniforms.ratio;
    s_1 = (vec2<f32>(_e113, 1f) / vec2(min(_e116, 1f)));
    let _e120 = (*uv_3);
    let _e123 = s_1;
    x_2 = ((_e120 - vec2(0.5f)) * _e123);
    let _e126 = uniforms.needles;
    n = max(_e126, 1f);
    let _e129 = uniforms.progress;
    e = smoothstep(0.09f, 0.91f, _e129);
    param_3 = 0.35f;
    let _e131 = pole((&param_3));
    d0_ = _e131;
    let _e132 = e;
    let _e133 = e;
    param_4 = (0.35f + (3.1415927f * (_e132 + (0.03f * sin((6.2831855f * _e133))))));
    let _e140 = pole((&param_4));
    d1_ = _e140;
    let _e141 = x_2;
    let _e142 = n;
    cell = floor((_e141 * _e142));
    let _e145 = n;
    px = (0.04f + (0.002f * _e145));
    let _e148 = x_2;
    k1_ = Needle(-1f, 0f, 1f, 0f, _e148);
    let _e150 = k1_;
    k2_ = _e150;
    let _e151 = k1_;
    k3_ = _e151;
    j = -2i;
    loop {
        let _e152 = j;
        if (_e152 <= 2i) {
            i = -2i;
            loop {
                let _e154 = i;
                if (_e154 <= 2i) {
                    let _e156 = cell;
                    let _e157 = i;
                    let _e159 = j;
                    id = (_e156 + vec2<f32>(f32(_e157), f32(_e159)));
                    let _e163 = id;
                    param_5 = (_e163 + vec2(107f));
                    let _e166 = hash2((&param_5));
                    h = _e166;
                    let _e168 = h[0u];
                    let _e170 = k3_.rank;
                    if (_e168 <= _e170) {
                        continue;
                    }
                    let _e172 = id;
                    let _e175 = h;
                    let _e178 = n;
                    c_2 = (((_e172 + vec2(0.15f)) + (_e175 * 0.7f)) / vec2(_e178));
                    let _e181 = c_2;
                    param_6 = _e181;
                    let _e182 = d1_;
                    param_7 = _e182;
                    let _e183 = field((&param_6), (&param_7));
                    b = _e183;
                    let _e184 = x_2;
                    let _e185 = c_2;
                    let _e187 = n;
                    d_2 = ((_e184 - _e185) * _e187);
                    let _e189 = d_2;
                    let _e190 = b;
                    let _e193 = uniforms.stretch;
                    u_1 = (dot(_e189, _e190) / clamp(_e193, 0.1f, 2f));
                    let _e197 = b[0u];
                    let _e199 = d_2[1u];
                    let _e202 = b[1u];
                    let _e204 = d_2[0u];
                    v_1 = ((_e197 * _e199) - (_e202 * _e204));
                    let _e207 = u_1;
                    let _e209 = (abs(_e207) >= 1f);
                    phi_436_ = _e209;
                    if !(_e209) {
                        let _e211 = v_1;
                        phi_436_ = (abs(_e211) >= 0.5f);
                    }
                    let _e215 = phi_436_;
                    if _e215 {
                        continue;
                    }
                    let _e216 = b;
                    let _e217 = c_2;
                    param_8 = _e217;
                    let _e218 = d0_;
                    param_9 = _e218;
                    let _e219 = field((&param_8), (&param_9));
                    turned = dot(_e216, _e219);
                    let _e221 = turned;
                    w = (0.5f * mix(0.45f, 1f, smoothstep(0f, 0.5f, abs(_e221))));
                    let _e226 = w;
                    let _e227 = u_1;
                    let _e228 = u_1;
                    let _e233 = v_1;
                    let _e236 = px;
                    cov = clamp((((_e226 * sqrt((1f - (_e227 * _e228)))) - abs(_e233)) / _e236), 0f, 1f);
                    let _e239 = cov;
                    if (_e239 <= 0f) {
                        continue;
                    }
                    let _e241 = c_2;
                    param_10 = _e241;
                    let _e242 = d0_;
                    param_11 = _e242;
                    let _e243 = hold((&param_10), (&param_11));
                    g = _e243;
                    let _e244 = b;
                    let _e246 = b;
                    sheen = (1f - (dot(_e244, vec2<f32>(0.5547f, 0.8321f)) * dot(_e246, vec2<f32>(0.5547f, 0.8321f))));
                    let _e250 = g;
                    let _e252 = uniforms.relief;
                    let _e254 = sheen;
                    let _e256 = sheen;
                    let _e259 = v_1;
                    let _e260 = w;
                    let _e266 = v_1;
                    let _e268 = w;
                    let _e271 = b[0u];
                    let _e274 = u_1;
                    lit = ((_e250 * _e252) * (((((((0.28f * _e254) * _e256) + 0.1f) * (1f - (2f * abs((_e259 / _e260))))) + (((0.35f * _e266) / _e268) * _e271)) + (0.1f * _e274)) - 0.06f));
                    let _e280 = h[0u];
                    let _e281 = cov;
                    let _e282 = turned;
                    let _e283 = lit;
                    let _e284 = x_2;
                    let _e285 = c_2;
                    let _e286 = g;
                    k_1 = Needle(_e280, _e281, _e282, _e283, mix(_e284, _e285, vec2(_e286)));
                    let _e291 = h[0u];
                    let _e293 = k1_.rank;
                    if (_e291 > _e293) {
                        let _e295 = k2_;
                        k3_ = _e295;
                        let _e296 = k1_;
                        k2_ = _e296;
                        let _e297 = k_1;
                        k1_ = _e297;
                    } else {
                        let _e299 = h[0u];
                        let _e301 = k2_.rank;
                        if (_e299 > _e301) {
                            let _e303 = k2_;
                            k3_ = _e303;
                            let _e304 = k_1;
                            k2_ = _e304;
                        } else {
                            let _e305 = k_1;
                            k3_ = _e305;
                        }
                    }
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e306 = i;
                    i = (_e306 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e308 = j;
            j = (_e308 + 1i);
        }
    }
    let _e310 = x_2;
    param_12 = _e310;
    let _e311 = d0_;
    param_13 = _e311;
    let _e312 = hold((&param_12), (&param_13));
    g_1 = _e312;
    let _e313 = (*uv_3);
    param_14 = _e313;
    let _e314 = getToColor((&param_14));
    param_15 = _e314;
    let _e315 = pm((&param_15));
    let _e316 = (*uv_3);
    param_16 = _e316;
    let _e317 = getFromColor((&param_16));
    param_17 = _e317;
    let _e318 = pm((&param_17));
    let _e319 = x_2;
    param_18 = _e319;
    let _e320 = d1_;
    param_19 = _e320;
    let _e321 = field((&param_18), (&param_19));
    let _e322 = x_2;
    param_20 = _e322;
    let _e323 = d0_;
    param_21 = _e323;
    let _e324 = field((&param_20), (&param_21));
    col_1 = mix(_e315, _e318, vec4(smoothstep(-0.15f, 0.15f, dot(_e321, _e324))));
    let _e329 = g_1;
    let _e332 = col_1;
    let _e334 = (_e332.xyz * (1f - (0.65f * _e329)));
    col_1[0u] = _e334.x;
    col_1[1u] = _e334.y;
    col_1[2u] = _e334.z;
    let _e341 = g_1;
    let _e344 = uniforms.relief;
    let _e347 = k2_.lit;
    k2_.lit = (_e347 - ((0.35f * _e341) * _e344));
    let _e350 = g_1;
    let _e353 = uniforms.relief;
    let _e356 = k3_.lit;
    k3_.lit = (_e356 - ((0.5f * _e350) * _e353));
    let _e359 = col_1;
    param_22 = _e359;
    let _e360 = k3_;
    param_23 = _e360;
    let _e361 = s_1;
    param_24 = _e361;
    let _e362 = over((&param_22), (&param_23), (&param_24));
    param_25 = _e362;
    let _e363 = k2_;
    param_26 = _e363;
    let _e364 = s_1;
    param_27 = _e364;
    let _e365 = over((&param_25), (&param_26), (&param_27));
    param_28 = _e365;
    let _e366 = k1_;
    param_29 = _e366;
    let _e367 = s_1;
    param_30 = _e367;
    let _e368 = over((&param_28), (&param_29), (&param_30));
    col_1 = _e368;
    let _e370 = col_1[3u];
    if (_e370 > 0f) {
        let _e372 = col_1;
        let _e375 = col_1[3u];
        let _e377 = (_e372.xyz / vec3(_e375));
        let _e379 = col_1[3u];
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
    uniforms.needles = params.needles;
    uniforms.stretch = params.stretch;
    uniforms.relief = params.relief;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
