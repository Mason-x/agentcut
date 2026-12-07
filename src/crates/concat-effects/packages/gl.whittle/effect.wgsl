// Adapted from gl-transitions@3.7.0 (Whittle)
struct Params {
    cuts: f32,
    score: vec4<f32>,
    shadow: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    cuts: i32,
    score: vec4<f32>,
    shadow: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn offsetOf(k: ptr<function, f32>, n: ptr<function, f32>, r: ptr<function, f32>) -> f32 {
    let _e56 = (*r);
    let _e58 = (*k);
    let _e59 = (*n);
    let _e65 = (*k);
    return (((0.42f * _e56) * (0.35f + (0.65f * (1f - (_e58 / _e59))))) * (0.8f + (0.2f * fract((_e65 * 0.618f)))));
}

fn startOf(k_1: ptr<function, f32>, n_1: ptr<function, f32>) -> f32 {
    let _e55 = (*k_1);
    let _e57 = (*n_1);
    return (0.08f + ((_e55 * 0.92f) / (_e57 + 2.2f)));
}

fn getFromColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn normalOf(k_2: ptr<function, f32>) -> vec2<f32> {
    var a: f32;

    let _e55 = (*k_2);
    a = ((_e55 * 2.39996f) + 0.7f);
    let _e58 = a;
    let _e60 = a;
    return vec2<f32>(cos(_e58), sin(_e60));
}

fn boxDistance(q: ptr<function, vec2<f32>>) -> f32 {
    var d: vec2<f32>;

    let _e55 = (*q);
    let _e58 = uniforms.ratio;
    d = (abs(_e55) - (vec2<f32>(_e58, 1f) * 0.5f));
    let _e62 = d;
    let _e67 = d[0u];
    let _e69 = d[1u];
    return (length(max(_e62, vec2(0f))) + min(max(_e67, _e69), 0f));
}

fn pieceDistance(q_1: ptr<function, vec2<f32>>, k_3: ptr<function, i32>, nc: ptr<function, i32>, n_2: ptr<function, f32>, r_1: ptr<function, f32>) -> f32 {
    var sd: f32;
    var param: vec2<f32>;
    var m: i32;
    var fm: f32;
    var param_1: f32;
    var param_2: f32;
    var param_3: f32;
    var param_4: f32;
    var param_5: f32;
    var param_6: f32;
    var param_7: f32;
    var param_8: f32;

    let _e70 = (*q_1);
    param = _e70;
    let _e71 = boxDistance((&param));
    sd = _e71;
    m = 0i;
    loop {
        let _e72 = m;
        if (_e72 < 6i) {
            let _e74 = m;
            let _e75 = (*k_3);
            if (_e74 >= _e75) {
                break;
            }
            let _e77 = m;
            fm = f32(_e77);
            let _e79 = sd;
            let _e80 = (*q_1);
            let _e81 = fm;
            param_1 = _e81;
            let _e82 = normalOf((&param_1));
            let _e84 = fm;
            param_2 = _e84;
            let _e85 = (*n_2);
            param_3 = _e85;
            let _e86 = (*r_1);
            param_4 = _e86;
            let _e87 = offsetOf((&param_2), (&param_3), (&param_4));
            sd = max(_e79, (dot(_e80, _e82) - _e87));
            continue;
        } else {
            break;
        }
        continuing {
            let _e90 = m;
            m = (_e90 + 1i);
        }
    }
    let _e92 = (*k_3);
    let _e93 = (*nc);
    if (_e92 < _e93) {
        let _e95 = sd;
        let _e96 = (*k_3);
        param_5 = f32(_e96);
        let _e98 = (*n_2);
        param_6 = _e98;
        let _e99 = (*r_1);
        param_7 = _e99;
        let _e100 = offsetOf((&param_5), (&param_6), (&param_7));
        let _e101 = (*q_1);
        let _e102 = (*k_3);
        param_8 = f32(_e102);
        let _e104 = normalOf((&param_8));
        sd = max(_e95, (_e100 - dot(_e101, _e104)));
    }
    let _e108 = sd;
    return _e108;
}

fn slideOf(k_4: ptr<function, f32>, n_3: ptr<function, f32>) -> f32 {
    var param_9: f32;
    var param_10: f32;

    let _e58 = uniforms.progress;
    let _e59 = (*k_4);
    param_9 = _e59;
    let _e60 = (*n_3);
    param_10 = _e60;
    let _e61 = startOf((&param_9), (&param_10));
    let _e63 = (*n_3);
    return clamp((((_e58 - _e61) * (_e63 + 2.2f)) / 2.024f), 0f, 1f);
}

fn slideDir(k_5: ptr<function, f32>, nk: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e56 = (*nk)[1u];
    let _e59 = (*nk)[0u];
    let _e61 = (*k_5);
    return (vec2<f32>(-(_e56), _e59) * select(-1f, 1f, ((_e61 - (floor((_e61 / 2f)) * 2f)) < 0.5f)));
}

fn getToColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var P: vec2<f32>;
    var nc_1: i32;
    var n_4: f32;
    var r_2: f32;
    var travel: f32;
    var c: vec4<f32>;
    var param_11: vec2<f32>;
    var k_6: i32;
    var fk: f32;
    var last: bool;
    var nk_1: vec2<f32>;
    var local: f32;
    var param_12: f32;
    var dk: vec2<f32>;
    var param_13: f32;
    var param_14: vec2<f32>;
    var g: f32;
    var param_15: f32;
    var param_16: f32;
    var lift: f32;
    var shift: vec2<f32>;
    var local_1: vec2<f32>;
    var scale: f32;
    var Q: vec2<f32>;
    var S: vec2<f32>;
    var blur: f32;
    var sh: f32;
    var param_17: vec2<f32>;
    var param_18: i32;
    var param_19: i32;
    var param_20: f32;
    var param_21: f32;
    var cover: f32;
    var param_22: vec2<f32>;
    var param_23: i32;
    var param_24: i32;
    var param_25: f32;
    var param_26: f32;
    var col: vec4<f32>;
    var param_27: vec2<f32>;
    var m_1: i32;
    var fm_1: f32;
    var nm: vec2<f32>;
    var param_28: f32;
    var dm: vec2<f32>;
    var param_29: f32;
    var param_30: vec2<f32>;
    var run: f32;
    var param_31: f32;
    var param_32: f32;
    var head: f32;
    var behind: f32;
    var drawn: f32;
    var param_33: f32;
    var param_34: f32;
    var e: f32;
    var param_35: f32;
    var param_36: f32;
    var param_37: f32;
    var line: f32;
    var tip: f32;

    let _e115 = (*uv_2);
    let _e119 = uniforms.ratio;
    P = ((_e115 - vec2(0.5f)) * vec2<f32>(_e119, 1f));
    let _e123 = uniforms.cuts;
    nc_1 = i32(clamp(f32(_e123), 2f, 6f));
    let _e127 = nc_1;
    n_4 = f32(_e127);
    let _e130 = uniforms.ratio;
    let _e133 = uniforms.ratio;
    r_2 = (min(_e130, 1f) + (0.25f * abs((_e133 - 1f))));
    let _e139 = uniforms.ratio;
    travel = (length(vec2<f32>(_e139, 1f)) + 0.1f);
    let _e143 = (*uv_2);
    param_11 = _e143;
    let _e144 = getToColor((&param_11));
    c = _e144;
    k_6 = 6i;
    loop {
        let _e145 = k_6;
        if (_e145 >= 0i) {
            let _e147 = k_6;
            let _e148 = nc_1;
            if (_e147 > _e148) {
                continue;
            }
            let _e150 = k_6;
            fk = f32(_e150);
            let _e152 = k_6;
            let _e153 = nc_1;
            last = (_e152 == _e153);
            let _e155 = last;
            if _e155 {
                let _e156 = fk;
                local = (_e156 - 1f);
            } else {
                let _e158 = fk;
                local = _e158;
            }
            let _e159 = local;
            param_12 = _e159;
            let _e160 = normalOf((&param_12));
            nk_1 = _e160;
            let _e161 = fk;
            param_13 = _e161;
            let _e162 = nk_1;
            param_14 = _e162;
            let _e163 = slideDir((&param_13), (&param_14));
            dk = _e163;
            let _e164 = fk;
            param_15 = _e164;
            let _e165 = n_4;
            param_16 = _e165;
            let _e166 = slideOf((&param_15), (&param_16));
            g = _e166;
            let _e167 = g;
            if (_e167 >= 1f) {
                continue;
            }
            let _e169 = g;
            lift = smoothstep(0f, 0.35f, _e169);
            let _e171 = dk;
            let _e172 = travel;
            let _e174 = g;
            let _e176 = g;
            let _e178 = g;
            let _e180 = last;
            if _e180 {
                local_1 = vec2<f32>(0f, 0f);
            } else {
                let _e181 = nk_1;
                let _e183 = lift;
                local_1 = ((_e181 * 0.012f) * _e183);
            }
            let _e185 = local_1;
            shift = (((((_e171 * _e172) * _e174) * _e176) * _e178) + _e185);
            let _e187 = lift;
            let _e189 = g;
            scale = (1f + ((0.025f * _e187) * (1f - _e189)));
            let _e193 = P;
            let _e194 = shift;
            let _e196 = scale;
            Q = ((_e193 - _e194) / vec2(_e196));
            let _e199 = P;
            let _e200 = shift;
            let _e202 = lift;
            let _e205 = scale;
            S = (((_e199 - _e200) - (vec2<f32>(0.014f, -0.022f) * _e202)) / vec2(_e205));
            let _e208 = lift;
            if (_e208 > 0f) {
                let _e210 = lift;
                blur = (0.03f * (0.3f + _e210));
                let _e213 = lift;
                let _e214 = blur;
                let _e216 = blur;
                let _e217 = S;
                param_17 = _e217;
                let _e218 = k_6;
                param_18 = _e218;
                let _e219 = nc_1;
                param_19 = _e219;
                let _e220 = n_4;
                param_20 = _e220;
                let _e221 = r_2;
                param_21 = _e221;
                let _e222 = pieceDistance((&param_17), (&param_18), (&param_19), (&param_20), (&param_21));
                sh = (_e213 * (1f - smoothstep(-(_e214), _e216, _e222)));
                let _e226 = c;
                let _e229 = uniforms.shadow;
                let _e233 = uniforms.shadow[3u];
                let _e234 = sh;
                let _e237 = mix(_e226.xyz, _e229.xyz, vec3((_e233 * _e234)));
                c[0u] = _e237.x;
                c[1u] = _e237.y;
                c[2u] = _e237.z;
            }
            let _e244 = Q;
            param_22 = _e244;
            let _e245 = k_6;
            param_23 = _e245;
            let _e246 = nc_1;
            param_24 = _e246;
            let _e247 = n_4;
            param_25 = _e247;
            let _e248 = r_2;
            param_26 = _e248;
            let _e249 = pieceDistance((&param_22), (&param_23), (&param_24), (&param_25), (&param_26));
            cover = clamp((0.5f - ((_e249 - 0.0018f) / 0.0018f)), 0f, 1f);
            let _e254 = cover;
            if (_e254 <= 0f) {
                continue;
            }
            let _e256 = Q;
            let _e258 = uniforms.ratio;
            param_27 = clamp(((_e256 / vec2<f32>(_e258, 1f)) + vec2(0.5f)), vec2(0f), vec2(1f));
            let _e266 = getFromColor((&param_27));
            col = _e266;
            m_1 = 0i;
            loop {
                let _e267 = m_1;
                if (_e267 < 6i) {
                    let _e269 = m_1;
                    let _e270 = k_6;
                    let _e272 = m_1;
                    let _e273 = nc_1;
                    if ((_e269 > _e270) || (_e272 >= _e273)) {
                        break;
                    }
                    let _e276 = m_1;
                    fm_1 = f32(_e276);
                    let _e278 = fm_1;
                    param_28 = _e278;
                    let _e279 = normalOf((&param_28));
                    nm = _e279;
                    let _e280 = fm_1;
                    param_29 = _e280;
                    let _e281 = nm;
                    param_30 = _e281;
                    let _e282 = slideDir((&param_29), (&param_30));
                    dm = _e282;
                    let _e284 = uniforms.progress;
                    let _e285 = fm_1;
                    param_31 = _e285;
                    let _e286 = n_4;
                    param_32 = _e286;
                    let _e287 = startOf((&param_31), (&param_32));
                    run = clamp((((_e284 - _e287) + 0.075f) / 0.075f), 0f, 1f);
                    let _e292 = run;
                    let _e294 = dm;
                    let _e297 = uniforms.ratio;
                    head = (mix(-1f, 1f, _e292) * ((0.5f * dot(abs(_e294), vec2<f32>(_e297, 1f))) + 0.02f));
                    let _e303 = head;
                    let _e304 = Q;
                    let _e305 = dm;
                    behind = (_e303 - dot(_e304, _e305));
                    let _e308 = behind;
                    let _e312 = fm_1;
                    param_33 = _e312;
                    let _e313 = n_4;
                    param_34 = _e313;
                    let _e314 = slideOf((&param_33), (&param_34));
                    drawn = (clamp((0.5f + (_e308 / 0.0018f)), 0f, 1f) * (1f - smoothstep(0f, 0.25f, _e314)));
                    let _e318 = Q;
                    let _e319 = nm;
                    let _e321 = fm_1;
                    param_35 = _e321;
                    let _e322 = n_4;
                    param_36 = _e322;
                    let _e323 = r_2;
                    param_37 = _e323;
                    let _e324 = offsetOf((&param_35), (&param_36), (&param_37));
                    e = abs((dot(_e318, _e319) - _e324));
                    let _e327 = e;
                    let _e331 = e;
                    line = (exp((-(_e327) / 0.0016f)) + (0.3f * exp((-(_e331) / 0.008f))));
                    let _e337 = behind;
                    let _e338 = e;
                    let _e344 = run;
                    let _e348 = run;
                    tip = ((exp((-(length(vec2<f32>(_e337, _e338))) / 0.012f)) * min((_e344 * 20f), 1f)) * (1f - _e348));
                    let _e351 = col;
                    let _e354 = uniforms.score;
                    let _e358 = uniforms.score[3u];
                    let _e359 = drawn;
                    let _e361 = line;
                    let _e362 = behind;
                    let _e370 = tip;
                    let _e375 = mix(_e351.xyz, _e354.xyz, vec3(clamp(((_e358 * _e359) * ((_e361 * (0.6f + (0.4f * exp((-(max(_e362, 0f)) * 3f))))) + _e370)), 0f, 1f)));
                    col[0u] = _e375.x;
                    col[1u] = _e375.y;
                    col[2u] = _e375.z;
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e382 = m_1;
                    m_1 = (_e382 + 1i);
                }
            }
            let _e384 = c;
            let _e385 = col;
            let _e386 = cover;
            c = mix(_e384, _e385, vec4(_e386));
            continue;
        } else {
            break;
        }
        continuing {
            let _e389 = k_6;
            k_6 = (_e389 - 1i);
        }
    }
    let _e391 = c;
    return _e391;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.cuts = i32(round(params.cuts));
    uniforms.score = params.score;
    uniforms.shadow = params.shadow;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
