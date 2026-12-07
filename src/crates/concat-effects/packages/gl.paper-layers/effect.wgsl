// Adapted from gl-transitions@3.7.0 (PaperLayers)
struct Params {
    layers: f32,
    colorful: f32,
    shadow: f32,
    paper: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    layers: i32,
    colorful: f32,
    shadow: f32,
    paper: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn plHash(p: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e63 = (*p);
    p3_ = fract((_e63.xyx * 0.1031f));
    let _e67 = p3_;
    let _e68 = p3_;
    let _e73 = p3_;
    p3_ = (_e73 + vec3(dot(_e67, (_e68.yzx + vec3(33.33f)))));
    let _e77 = p3_[0u];
    let _e79 = p3_[1u];
    let _e82 = p3_[2u];
    return fract(((_e77 + _e79) * _e82));
}

fn grain(p_1: ptr<function, vec2<f32>>) -> f32 {
    var i: vec2<f32>;
    var f: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;

    let _e68 = (*p_1);
    i = floor(_e68);
    let _e70 = (*p_1);
    f = fract(_e70);
    let _e72 = f;
    let _e73 = f;
    let _e75 = f;
    f = ((_e72 * _e73) * (vec2(3f) - (_e75 * 2f)));
    let _e80 = i;
    param = _e80;
    let _e81 = plHash((&param));
    let _e82 = i;
    param_1 = (_e82 + vec2<f32>(1f, 0f));
    let _e84 = plHash((&param_1));
    let _e86 = f[0u];
    let _e88 = i;
    param_2 = (_e88 + vec2<f32>(0f, 1f));
    let _e90 = plHash((&param_2));
    let _e91 = i;
    param_3 = (_e91 + vec2<f32>(1f, 1f));
    let _e93 = plHash((&param_3));
    let _e95 = f[0u];
    let _e98 = f[1u];
    return mix(mix(_e81, _e84, _e86), mix(_e90, _e93, _e95), _e98);
}

fn gl_luma(c: ptr<function, vec4<f32>>) -> f32 {
    let _e62 = (*c);
    return dot(_e62.xyz, vec3<f32>(0.299f, 0.587f, 0.114f));
}

fn cut(k: ptr<function, f32>, n: ptr<function, f32>, l: ptr<function, f32>, soft: ptr<function, f32>) -> f32 {
    var thr: f32;

    let _e66 = (*k);
    if (_e66 < 0.5f) {
        return 1f;
    }
    let _e68 = (*k);
    let _e69 = (*n);
    thr = (_e68 / _e69);
    let _e71 = thr;
    let _e72 = (*soft);
    let _e74 = thr;
    let _e75 = (*soft);
    let _e77 = (*l);
    return smoothstep((_e71 - _e72), (_e74 + _e75), _e77);
}

fn getFromColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn mirror(v: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e62 = (*v);
    let _e63 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e62 - (floor((_e62 / _e63)) * _e63)))));
}

fn getToColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn softLuma(p_2: ptr<function, vec2<f32>>, c_1: ptr<function, vec4<f32>>, radius: ptr<function, f32>, aspect: ptr<function, vec2<f32>>) -> f32 {
    var r: vec2<f32>;
    var l_1: f32;
    var param_4: vec4<f32>;
    var param_5: vec2<f32>;
    var param_6: vec2<f32>;
    var param_7: vec4<f32>;
    var param_8: vec2<f32>;
    var param_9: vec2<f32>;
    var param_10: vec4<f32>;
    var param_11: vec2<f32>;
    var param_12: vec2<f32>;
    var param_13: vec4<f32>;

    let _e77 = (*radius);
    let _e78 = (*aspect);
    r = (vec2(_e77) / _e78);
    let _e81 = (*c_1);
    param_4 = _e81;
    let _e82 = gl_luma((&param_4));
    l_1 = _e82;
    let _e83 = (*p_2);
    let _e84 = r;
    param_5 = (_e83 + (_e84 * vec2<f32>(0f, 1f)));
    let _e87 = mirror((&param_5));
    param_6 = _e87;
    let _e88 = getToColor((&param_6));
    param_7 = _e88;
    let _e89 = gl_luma((&param_7));
    let _e90 = l_1;
    l_1 = (_e90 + _e89);
    let _e92 = (*p_2);
    let _e93 = r;
    param_8 = (_e92 + (_e93 * vec2<f32>(0.866f, -0.5f)));
    let _e96 = mirror((&param_8));
    param_9 = _e96;
    let _e97 = getToColor((&param_9));
    param_10 = _e97;
    let _e98 = gl_luma((&param_10));
    let _e99 = l_1;
    l_1 = (_e99 + _e98);
    let _e101 = (*p_2);
    let _e102 = r;
    param_11 = (_e101 + (_e102 * vec2<f32>(-0.866f, -0.5f)));
    let _e105 = mirror((&param_11));
    param_12 = _e105;
    let _e106 = getToColor((&param_12));
    param_13 = _e106;
    let _e107 = gl_luma((&param_13));
    let _e108 = l_1;
    l_1 = (_e108 + _e107);
    let _e110 = l_1;
    return (_e110 / 4f);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var n_1: f32;
    var sh: f32;
    var aspect_1: vec2<f32>;
    var shadowOffset: vec2<f32>;
    var toPhoto: f32;
    var rest: vec4<f32>;
    var param_14: vec2<f32>;
    var restLuma: f32;
    var restShadowColor: vec4<f32>;
    var restShadow: f32;
    var n1_: f32;
    var slide: f32;
    var spacing: f32;
    var param_15: vec2<f32>;
    var param_16: vec4<f32>;
    var param_17: f32;
    var param_18: vec2<f32>;
    var ps: vec2<f32>;
    var param_19: vec2<f32>;
    var param_20: vec2<f32>;
    var param_21: vec2<f32>;
    var param_22: vec4<f32>;
    var param_23: f32;
    var param_24: vec2<f32>;
    var color: vec4<f32>;
    var param_25: vec2<f32>;
    var k_1: f32;
    var t: f32;
    var e: f32;
    var lift: f32;
    var q: vec2<f32>;
    var so: vec2<f32>;
    var src: vec4<f32>;
    var l_2: f32;
    var ls: f32;
    var shadowAlpha: f32;
    var param_26: vec2<f32>;
    var param_27: vec2<f32>;
    var param_28: vec2<f32>;
    var param_29: vec4<f32>;
    var param_30: f32;
    var param_31: vec2<f32>;
    var cs: vec4<f32>;
    var param_32: vec2<f32>;
    var param_33: vec2<f32>;
    var param_34: vec2<f32>;
    var param_35: vec4<f32>;
    var param_36: f32;
    var param_37: vec2<f32>;
    var m: f32;
    var param_38: f32;
    var param_39: f32;
    var param_40: f32;
    var param_41: f32;
    var s: f32;
    var param_42: f32;
    var param_43: f32;
    var param_44: f32;
    var param_45: f32;
    var level: f32;
    var plain: vec3<f32>;
    var tinted: vec3<f32>;
    var param_46: vec4<f32>;
    var sheet: vec3<f32>;
    var param_47: vec2<f32>;

    let _e128 = uniforms.layers;
    n_1 = clamp(f32(_e128), 2f, 8f);
    let _e132 = uniforms.shadow;
    sh = clamp(_e132, 0f, 1f);
    let _e135 = uniforms.ratio;
    aspect_1 = vec2<f32>(_e135, 1f);
    let _e137 = aspect_1;
    shadowOffset = (vec2<f32>(0.012f, -0.018f) / _e137);
    let _e140 = uniforms.progress;
    toPhoto = smoothstep(0.71f, 1f, _e140);
    let _e142 = (*uv_2);
    param_14 = _e142;
    let _e143 = getToColor((&param_14));
    rest = _e143;
    restLuma = 0f;
    restShadowColor = vec4<f32>(0f, 0f, 0f, 0f);
    restShadow = 0f;
    let _e144 = n_1;
    n1_ = (_e144 - 1f);
    let _e146 = n1_;
    slide = min(0.2f, (1.48f / (_e146 + 2f)));
    let _e150 = slide;
    let _e152 = n1_;
    spacing = ((0.74f - _e150) / _e152);
    let _e155 = uniforms.progress;
    let _e156 = slide;
    if (_e155 >= _e156) {
        let _e158 = (*uv_2);
        param_15 = _e158;
        let _e159 = rest;
        param_16 = _e159;
        param_17 = 0.004f;
        let _e160 = aspect_1;
        param_18 = _e160;
        let _e161 = softLuma((&param_15), (&param_16), (&param_17), (&param_18));
        restLuma = _e161;
        let _e162 = (*uv_2);
        let _e163 = shadowOffset;
        ps = (_e162 - _e163);
        let _e165 = ps;
        param_19 = _e165;
        let _e166 = mirror((&param_19));
        param_20 = _e166;
        let _e167 = getToColor((&param_20));
        restShadowColor = _e167;
        let _e168 = ps;
        param_21 = _e168;
        let _e169 = restShadowColor;
        param_22 = _e169;
        param_23 = 0.01f;
        let _e170 = aspect_1;
        param_24 = _e170;
        let _e171 = softLuma((&param_21), (&param_22), (&param_23), (&param_24));
        restShadow = _e171;
    }
    let _e172 = (*uv_2);
    param_25 = _e172;
    let _e173 = getFromColor((&param_25));
    color = _e173;
    k_1 = 0f;
    loop {
        let _e174 = k_1;
        if (_e174 < 8f) {
            let _e176 = k_1;
            let _e177 = n_1;
            if (_e176 < _e177) {
                let _e180 = uniforms.progress;
                let _e181 = k_1;
                let _e182 = spacing;
                let _e185 = slide;
                t = clamp(((_e180 - (_e181 * _e182)) / _e185), 0f, 1f);
                let _e188 = t;
                if (_e188 > 0f) {
                    let _e190 = t;
                    let _e192 = t;
                    let _e195 = t;
                    e = (1f - (((1f - _e190) * (1f - _e192)) * (1f - _e195)));
                    let _e199 = t;
                    lift = (1f - smoothstep(0.5f, 1f, _e199));
                    let _e202 = (*uv_2);
                    let _e205 = lift;
                    q = (((_e202 - vec2(0.5f)) / vec2((1f + (0.03f * _e205)))) + vec2(0.5f));
                    let _e212 = e;
                    let _e216 = q[1u];
                    q[1u] = (_e216 - ((1f - _e212) * 1.15f));
                    let _e219 = shadowOffset;
                    let _e220 = lift;
                    so = (_e219 * (1f + (3f * _e220)));
                    let _e224 = rest;
                    src = _e224;
                    let _e225 = restLuma;
                    l_2 = _e225;
                    let _e226 = restShadow;
                    ls = _e226;
                    let _e228 = restShadowColor[3u];
                    shadowAlpha = _e228;
                    let _e229 = t;
                    if (_e229 < 1f) {
                        let _e231 = q;
                        param_26 = _e231;
                        let _e232 = mirror((&param_26));
                        param_27 = _e232;
                        let _e233 = getToColor((&param_27));
                        src = _e233;
                        let _e234 = q;
                        param_28 = _e234;
                        let _e235 = src;
                        param_29 = _e235;
                        param_30 = 0.004f;
                        let _e236 = aspect_1;
                        param_31 = _e236;
                        let _e237 = softLuma((&param_28), (&param_29), (&param_30), (&param_31));
                        l_2 = _e237;
                        let _e238 = q;
                        let _e239 = so;
                        param_32 = (_e238 - _e239);
                        let _e241 = mirror((&param_32));
                        param_33 = _e241;
                        let _e242 = getToColor((&param_33));
                        cs = _e242;
                        let _e243 = q;
                        let _e244 = so;
                        param_34 = (_e243 - _e244);
                        let _e246 = cs;
                        param_35 = _e246;
                        param_36 = 0.01f;
                        let _e247 = aspect_1;
                        param_37 = _e247;
                        let _e248 = softLuma((&param_34), (&param_35), (&param_36), (&param_37));
                        ls = _e248;
                        let _e250 = cs[3u];
                        shadowAlpha = _e250;
                    }
                    let _e251 = k_1;
                    param_38 = _e251;
                    let _e252 = n_1;
                    param_39 = _e252;
                    let _e253 = l_2;
                    param_40 = _e253;
                    param_41 = 0.012f;
                    let _e254 = cut((&param_38), (&param_39), (&param_40), (&param_41));
                    let _e256 = src[3u];
                    let _e259 = q[1u];
                    m = ((_e254 * _e256) * smoothstep(-0.0015f, 0.0015f, _e259));
                    let _e262 = k_1;
                    param_42 = _e262;
                    let _e263 = n_1;
                    param_43 = _e263;
                    let _e264 = ls;
                    param_44 = _e264;
                    param_45 = 0.05f;
                    let _e265 = cut((&param_42), (&param_43), (&param_44), (&param_45));
                    let _e266 = shadowAlpha;
                    let _e269 = q[1u];
                    let _e271 = so[1u];
                    s = ((_e265 * _e266) * smoothstep(-0.0015f, 0.0015f, (_e269 - _e271)));
                    let _e275 = sh;
                    let _e276 = toPhoto;
                    let _e279 = lift;
                    let _e283 = s;
                    let _e285 = m;
                    let _e289 = color;
                    let _e291 = (_e289.xyz * (1f - ((((_e275 * (1f - _e276)) * (0.7f - (0.35f * _e279))) * _e283) * (1f - _e285))));
                    color[0u] = _e291.x;
                    color[1u] = _e291.y;
                    color[2u] = _e291.z;
                    let _e298 = k_1;
                    let _e300 = n1_;
                    level = (0.25f + ((0.75f * _e298) / _e300));
                    let _e304 = uniforms.paper;
                    let _e306 = level;
                    plain = (_e304.xyz * _e306);
                    let _e308 = level;
                    let _e309 = src;
                    let _e311 = src;
                    param_46 = _e311;
                    let _e312 = gl_luma((&param_46));
                    tinted = clamp((vec3(_e308) + ((_e309.xyz - vec3(_e312)) * 1.25f)), vec3(0f), vec3(1f));
                    let _e321 = plain;
                    let _e322 = tinted;
                    let _e324 = uniforms.colorful;
                    sheet = mix(_e321, _e322, vec3((0.9f * clamp(_e324, 0f, 1f))));
                    let _e329 = q;
                    let _e330 = aspect_1;
                    let _e333 = k_1;
                    param_47 = (((_e329 * _e330) * 160f) + vec2((_e333 * 37f)));
                    let _e337 = grain((&param_47));
                    let _e340 = sheet;
                    sheet = (_e340 * (0.975f + (0.05f * _e337)));
                    let _e342 = color;
                    let _e343 = sheet;
                    let _e346 = uniforms.paper[3u];
                    let _e351 = m;
                    color = mix(_e342, vec4<f32>(_e343.x, _e343.y, _e343.z, _e346), vec4(_e351));
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e354 = k_1;
            k_1 = (_e354 + 1f);
        }
    }
    let _e356 = color;
    let _e357 = rest;
    let _e358 = toPhoto;
    return mix(_e356, _e357, vec4(_e358));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.layers = i32(round(params.layers));
    uniforms.colorful = params.colorful;
    uniforms.shadow = params.shadow;
    uniforms.paper = params.paper;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
