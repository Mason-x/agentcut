// Adapted from gl-transitions@3.7.0 (Swell)
struct Params {
    radius: f32,
    order: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    radius: f32,
    order: f32,
}

var<private> uniforms: GlUniforms;


fn disc(d: ptr<function, f32>, r: ptr<function, f32>) -> f32 {
    let _e56 = (*r);
    let _e58 = (*r);
    let _e60 = (*d);
    let _e63 = (*r);
    return ((1f - smoothstep((_e56 - 0.0016f), (_e58 + 0.0016f), _e60)) * smoothstep(0f, 0.0016f, _e63));
}

fn ease(x: ptr<function, f32>) -> f32 {
    let _e55 = (*x);
    (*x) = clamp(_e55, 0f, 1f);
    let _e57 = (*x);
    let _e58 = (*x);
    let _e60 = (*x);
    return ((_e57 * _e58) * (3f - (2f * _e60)));
}

fn pop(x_1: ptr<function, f32>) -> f32 {
    let _e55 = (*x_1);
    (*x_1) = clamp(_e55, 0f, 1f);
    let _e57 = (*x_1);
    let _e58 = (*x_1);
    let _e61 = (*x_1);
    return ((_e57 * (2f - _e58)) * mix(0.8f, 1f, _e61));
}

fn bright(c: ptr<function, vec4<f32>>) -> f32 {
    var l: f32;

    let _e56 = (*c);
    let _e61 = (*c)[0u];
    let _e63 = (*c)[1u];
    let _e65 = (*c)[2u];
    let _e71 = (*c)[0u];
    let _e73 = (*c)[1u];
    let _e75 = (*c)[2u];
    l = (((0.6f * dot(_e56.xyz, vec3<f32>(0.299f, 0.587f, 0.114f))) + (0.6f * max(_e61, max(_e63, _e65)))) - (0.2f * min(_e71, min(_e73, _e75))));
    let _e80 = l;
    let _e83 = (*c)[3u];
    return (clamp(_e80, 0f, 1f) * _e83);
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

fn mirror(v: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e55 = (*v);
    let _e56 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e55 - (floor((_e55 / _e56)) * _e56)))));
}

fn hash3(p: ptr<function, vec2<f32>>) -> vec3<f32> {
    var q: vec3<f32>;

    let _e56 = (*p);
    q = fract((_e56.xyx * vec3<f32>(0.1031f, 0.103f, 0.0973f)));
    let _e60 = q;
    let _e61 = q;
    let _e66 = q;
    q = (_e66 + vec3(dot(_e60, (_e61.yzx + vec3(33.33f)))));
    let _e69 = q;
    let _e71 = q;
    let _e74 = q;
    return fract(((_e69.xxy + _e71.yzz) * _e74.zyx));
}

fn discs(p_1: ptr<function, vec2<f32>>, below: ptr<function, vec4<f32>>, inner: ptr<function, vec4<f32>>, incoming: ptr<function, bool>) -> vec4<f32> {
    var size: f32;
    var k: vec2<f32>;
    var full: f32;
    var shift: vec2<f32>;
    var g: vec2<f32>;
    var cell: vec2<f32>;
    var c1_: vec4<f32>;
    var c2_: vec4<f32>;
    var c3_: vec4<f32>;
    var k1_: f32;
    var k2_: f32;
    var k3_: f32;
    var m1_: f32;
    var m2_: f32;
    var m3_: f32;
    var gaps: f32;
    var j: i32;
    var i: i32;
    var id: vec2<f32>;
    var h: vec3<f32>;
    var param: vec2<f32>;
    var c_1: vec2<f32>;
    var d_1: f32;
    var top: f32;
    var local: f32;
    var st: vec2<f32>;
    var param_1: vec2<f32>;
    var col: vec4<f32>;
    var local_1: vec4<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var l_1: f32;
    var param_4: vec4<f32>;
    var t: f32;
    var r_1: f32;
    var param_5: f32;
    var w: f32;
    var param_6: f32;
    var param_7: f32;
    var m: f32;
    var param_8: f32;
    var param_9: f32;
    var key: f32;
    var w2_: f32;
    var w3_: f32;
    var s: f32;

    let _e105 = uniforms.radius;
    size = (max(_e105, 0.02f) / 1.25f);
    let _e109 = uniforms.ratio;
    k = vec2<f32>(_e109, 1f);
    let _e111 = size;
    full = ((_e111 * 1.25f) - 0.0016f);
    let _e114 = (*incoming);
    shift = select(vec2<f32>(0f, 0f), vec2<f32>(0.5f, 0.37f), vec2(_e114));
    let _e117 = (*p_1);
    let _e118 = size;
    let _e121 = shift;
    g = ((_e117 / vec2(_e118)) + _e121);
    let _e123 = g;
    cell = floor(_e123);
    c1_ = vec4<f32>(0f, 0f, 0f, 0f);
    c2_ = vec4<f32>(0f, 0f, 0f, 0f);
    c3_ = vec4<f32>(0f, 0f, 0f, 0f);
    k1_ = -1f;
    k2_ = -1f;
    k3_ = -1f;
    m1_ = 0f;
    m2_ = 0f;
    m3_ = 0f;
    gaps = 1f;
    j = -1i;
    loop {
        let _e125 = j;
        if (_e125 <= 1i) {
            i = -1i;
            loop {
                let _e127 = i;
                if (_e127 <= 1i) {
                    let _e129 = cell;
                    let _e130 = i;
                    let _e132 = j;
                    id = (_e129 + vec2<f32>(f32(_e130), f32(_e132)));
                    let _e136 = id;
                    let _e137 = (*incoming);
                    param = (_e136 + vec2(select(50f, 170f, _e137)));
                    let _e141 = hash3((&param));
                    h = _e141;
                    let _e142 = id;
                    let _e145 = h;
                    c_1 = ((_e142 + vec2(0.25f)) + (_e145.xy * 0.5f));
                    let _e149 = g;
                    let _e150 = c_1;
                    let _e153 = size;
                    d_1 = (length((_e149 - _e150)) * _e153);
                    let _e155 = full;
                    let _e156 = (*incoming);
                    if _e156 {
                        local = 1f;
                    } else {
                        let _e158 = h[2u];
                        local = mix(0.55f, 1f, _e158);
                    }
                    let _e160 = local;
                    top = (_e155 * _e160);
                    let _e162 = d_1;
                    let _e163 = top;
                    if (_e162 >= (_e163 + 0.0016f)) {
                        continue;
                    }
                    let _e166 = c_1;
                    let _e167 = shift;
                    let _e169 = size;
                    let _e171 = k;
                    param_1 = (((_e166 - _e167) * _e169) / _e171);
                    let _e173 = mirror((&param_1));
                    st = _e173;
                    let _e174 = (*incoming);
                    if _e174 {
                        let _e175 = st;
                        param_2 = _e175;
                        let _e176 = getToColor((&param_2));
                        local_1 = _e176;
                    } else {
                        let _e177 = st;
                        param_3 = _e177;
                        let _e178 = getFromColor((&param_3));
                        local_1 = _e178;
                    }
                    let _e179 = local_1;
                    col = _e179;
                    let _e180 = col;
                    param_4 = _e180;
                    let _e181 = bright((&param_4));
                    l_1 = _e181;
                    let _e183 = uniforms.progress;
                    let _e185 = h[2u];
                    let _e186 = l_1;
                    let _e189 = h[2u];
                    let _e192 = uniforms.order;
                    t = (_e183 - (mix(_e185, mix((1f - _e186), _e189, 0.2f), _e192) * 0.24f));
                    let _e196 = (*incoming);
                    if _e196 {
                        let _e197 = top;
                        let _e198 = t;
                        param_5 = ((_e198 - 0.3f) / 0.34f);
                        let _e201 = pop((&param_5));
                        r_1 = (_e197 * _e201);
                        let _e203 = full;
                        let _e204 = t;
                        param_6 = ((_e204 - 0.44f) / 0.32f);
                        let _e207 = ease((&param_6));
                        w = (_e203 * ((1.5f * _e207) - 0.5f));
                    } else {
                        let _e211 = top;
                        let _e212 = t;
                        param_7 = (_e212 / 0.36f);
                        let _e214 = pop((&param_7));
                        r_1 = (_e211 * _e214);
                        let _e216 = full;
                        w = -(_e216);
                    }
                    let _e218 = d_1;
                    param_8 = _e218;
                    let _e219 = r_1;
                    param_9 = _e219;
                    let _e220 = disc((&param_8), (&param_9));
                    m = _e220;
                    let _e221 = m;
                    if (_e221 > 0f) {
                        let _e223 = m;
                        let _e225 = gaps;
                        gaps = (_e225 * (1f - _e223));
                        let _e227 = col;
                        let _e230 = col[3u];
                        let _e231 = (_e227.xyz * _e230);
                        let _e233 = col[3u];
                        let _e238 = (*inner);
                        let _e239 = w;
                        let _e240 = w;
                        let _e241 = full;
                        let _e244 = d_1;
                        col = mix(vec4<f32>(_e231.x, _e231.y, _e231.z, _e233), _e238, vec4((1f - smoothstep(_e239, (_e240 + (0.5f * _e241)), _e244))));
                        let _e249 = l_1;
                        let _e251 = h[2u];
                        key = (_e249 + (0.35f * _e251));
                        let _e254 = key;
                        let _e255 = k1_;
                        if (_e254 > _e255) {
                            let _e257 = c2_;
                            c3_ = _e257;
                            let _e258 = k2_;
                            k3_ = _e258;
                            let _e259 = m2_;
                            m3_ = _e259;
                            let _e260 = c1_;
                            c2_ = _e260;
                            let _e261 = k1_;
                            k2_ = _e261;
                            let _e262 = m1_;
                            m2_ = _e262;
                            let _e263 = col;
                            c1_ = _e263;
                            let _e264 = key;
                            k1_ = _e264;
                            let _e265 = m;
                            m1_ = _e265;
                        } else {
                            let _e266 = key;
                            let _e267 = k2_;
                            if (_e266 > _e267) {
                                let _e269 = c2_;
                                c3_ = _e269;
                                let _e270 = k2_;
                                k3_ = _e270;
                                let _e271 = m2_;
                                m3_ = _e271;
                                let _e272 = col;
                                c2_ = _e272;
                                let _e273 = key;
                                k2_ = _e273;
                                let _e274 = m;
                                m2_ = _e274;
                            } else {
                                let _e275 = key;
                                let _e276 = k3_;
                                if (_e275 > _e276) {
                                    let _e278 = col;
                                    c3_ = _e278;
                                    let _e279 = key;
                                    k3_ = _e279;
                                    let _e280 = m;
                                    m3_ = _e280;
                                }
                            }
                        }
                    }
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e281 = i;
                    i = (_e281 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e283 = j;
            j = (_e283 + 1i);
        }
    }
    let _e285 = m1_;
    let _e287 = m2_;
    w2_ = ((1f - _e285) * _e287);
    let _e289 = m1_;
    let _e291 = m2_;
    let _e294 = m3_;
    w3_ = (((1f - _e289) * (1f - _e291)) * _e294);
    let _e296 = m1_;
    let _e297 = w2_;
    let _e299 = w3_;
    s = ((_e296 + _e297) + _e299);
    let _e301 = s;
    if (_e301 <= 0f) {
        let _e303 = (*below);
        return _e303;
    }
    let _e304 = (*below);
    let _e305 = c1_;
    let _e306 = m1_;
    let _e308 = c2_;
    let _e309 = w2_;
    let _e312 = c3_;
    let _e313 = w3_;
    let _e316 = s;
    let _e319 = gaps;
    return mix(_e304, ((((_e305 * _e306) + (_e308 * _e309)) + (_e312 * _e313)) / vec4(_e316)), vec4((1f - _e319)));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p_2: vec2<f32>;
    var a: vec4<f32>;
    var param_10: vec2<f32>;
    var b: vec4<f32>;
    var param_11: vec2<f32>;
    var col_1: vec4<f32>;
    var param_12: vec2<f32>;
    var param_13: vec4<f32>;
    var param_14: vec4<f32>;
    var param_15: bool;
    var param_16: vec2<f32>;
    var param_17: vec4<f32>;
    var param_18: vec4<f32>;
    var param_19: bool;
    var local_2: vec4<f32>;

    let _e70 = (*uv_2);
    let _e72 = uniforms.ratio;
    p_2 = (_e70 * vec2<f32>(_e72, 1f));
    let _e75 = (*uv_2);
    param_10 = _e75;
    let _e76 = getFromColor((&param_10));
    a = _e76;
    let _e77 = (*uv_2);
    param_11 = _e77;
    let _e78 = getToColor((&param_11));
    b = _e78;
    let _e80 = a[3u];
    let _e81 = a;
    let _e83 = (_e81.xyz * _e80);
    a[0u] = _e83.x;
    a[1u] = _e83.y;
    a[2u] = _e83.z;
    let _e91 = b[3u];
    let _e92 = b;
    let _e94 = (_e92.xyz * _e91);
    b[0u] = _e94.x;
    b[1u] = _e94.y;
    b[2u] = _e94.z;
    let _e101 = p_2;
    param_12 = _e101;
    let _e102 = a;
    param_13 = _e102;
    let _e103 = a;
    param_14 = _e103;
    param_15 = false;
    let _e104 = discs((&param_12), (&param_13), (&param_14), (&param_15));
    let _e105 = p_2;
    param_16 = _e105;
    param_17 = _e104;
    let _e106 = b;
    param_18 = _e106;
    param_19 = true;
    let _e107 = discs((&param_16), (&param_17), (&param_18), (&param_19));
    col_1 = _e107;
    let _e109 = col_1[3u];
    if (_e109 > 0f) {
        let _e111 = col_1;
        let _e114 = col_1[3u];
        let _e116 = (_e111.xyz / vec3(_e114));
        let _e118 = col_1[3u];
        local_2 = vec4<f32>(_e116.x, _e116.y, _e116.z, _e118);
    } else {
        local_2 = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e123 = local_2;
    return _e123;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.radius = params.radius;
    uniforms.order = params.order;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
