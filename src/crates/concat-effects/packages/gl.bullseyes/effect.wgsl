// Adapted from gl-transitions@3.7.0 (Bullseyes)
struct Params {
    count: f32,
    split: f32,
    spread: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    count: f32,
    split: f32,
    spread: f32,
}

var<private> uniforms: GlUniforms;


fn premultiplied(c: ptr<function, vec4<f32>>) -> vec4<f32> {
    let _e48 = (*c);
    let _e51 = (*c)[3u];
    let _e52 = (_e48.xyz * _e51);
    let _e54 = (*c)[3u];
    return vec4<f32>(_e52.x, _e52.y, _e52.z, _e54);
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

fn flatColor(c_1: ptr<function, vec2<f32>>, e: ptr<function, vec2<f32>>, incoming: ptr<function, bool>) -> vec4<f32> {
    var s: vec4<f32>;
    var i: i32;
    var st: vec2<f32>;
    var local: vec4<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec4<f32>;

    s = vec4<f32>(0f, 0f, 0f, 0f);
    i = 0i;
    loop {
        let _e57 = i;
        if (_e57 < 4i) {
            let _e59 = (*c_1);
            let _e60 = (*e);
            let _e61 = i;
            let _e64 = i;
            let _e66 = i;
            st = (_e59 + (_e60 * vec2<f32>(select(1f, -1f, (_e61 < 2i)), select(-1f, 1f, ((_e64 == 1i) || (_e66 == 3i))))));
            let _e73 = (*incoming);
            if _e73 {
                let _e74 = st;
                param = _e74;
                let _e75 = getToColor((&param));
                local = _e75;
            } else {
                let _e76 = st;
                param_1 = _e76;
                let _e77 = getFromColor((&param_1));
                local = _e77;
            }
            let _e78 = local;
            param_2 = _e78;
            let _e79 = premultiplied((&param_2));
            let _e81 = s;
            s = (_e81 + (_e79 * 0.25f));
            continue;
        } else {
            break;
        }
        continuing {
            let _e83 = i;
            i = (_e83 + 1i);
        }
    }
    let _e85 = s;
    return _e85;
}

fn metric(q: ptr<function, vec2<f32>>, kind: ptr<function, f32>) -> f32 {
    let _e49 = (*q);
    (*q) = abs(_e49);
    let _e51 = (*kind);
    if (_e51 < 0.45f) {
        let _e53 = (*q);
        return (length(_e53) / 1.4143f);
    }
    let _e56 = (*kind);
    if (_e56 < 0.75f) {
        let _e59 = (*q)[0u];
        let _e61 = (*q)[1u];
        return max(_e59, _e61);
    }
    let _e64 = (*q)[0u];
    let _e66 = (*q)[1u];
    return (0.5f * (_e64 + _e66));
}

fn hash12(v: ptr<function, vec2<f32>>) -> f32 {
    var v3_: vec3<f32>;

    let _e49 = (*v);
    v3_ = fract((_e49.xyx * 0.1031f));
    let _e53 = v3_;
    let _e54 = v3_;
    let _e59 = v3_;
    v3_ = (_e59 + vec3(dot(_e53, (_e54.yzx + vec3(33.33f)))));
    let _e63 = v3_[0u];
    let _e65 = v3_[1u];
    let _e68 = v3_[2u];
    return fract(((_e63 + _e65) * _e68));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var n: f32;
    var res: vec2<f32>;
    var g: vec2<f32>;
    var cell: vec2<f32>;
    var salt: f32;
    var param_3: vec2<f32>;
    var seed: f32;
    var param_4: vec2<f32>;
    var kind_1: f32;
    var param_5: vec2<f32>;
    var q_1: vec2<f32>;
    var c_2: vec2<f32>;
    var asp: vec2<f32>;
    var away: f32;
    var delay: f32;
    var life: f32;
    var d: f32;
    var param_6: vec2<f32>;
    var param_7: f32;
    var aa: f32;
    var off: vec2<f32>;
    var col: vec4<f32>;
    var param_8: vec2<f32>;
    var param_9: vec4<f32>;
    var i_1: i32;
    var s_1: f32;
    var local_1: f32;
    var r: f32;
    var m: f32;
    var l: vec4<f32>;
    var param_10: vec2<f32>;
    var param_11: vec4<f32>;
    var o: vec2<f32>;
    var local_2: vec2<f32>;
    var local_3: vec2<f32>;
    var param_12: vec2<f32>;
    var param_13: vec2<f32>;
    var param_14: bool;
    var local_4: vec4<f32>;

    let _e88 = uniforms.count;
    n = max(floor((_e88 + 0.5f)), 1f);
    let _e92 = n;
    let _e94 = uniforms.ratio;
    let _e97 = uniforms.ratio;
    res = floor(((vec2<f32>(max(_e94, 1f), max((1f / _e97), 1f)) * _e92) + vec2(0.5f)));
    let _e105 = (*uv_2);
    let _e106 = res;
    g = (_e105 * _e106);
    let _e108 = g;
    cell = floor(_e108);
    salt = 1f;
    let _e110 = cell;
    param_3 = (_e110 + vec2(3f));
    let _e113 = hash12((&param_3));
    let _e115 = uniforms.split;
    if (_e113 < _e115) {
        salt = 2f;
        let _e117 = res;
        res = (_e117 * 2f);
        let _e119 = (*uv_2);
        let _e120 = res;
        g = (_e119 * _e120);
        let _e122 = g;
        cell = floor(_e122);
    }
    let _e124 = cell;
    let _e125 = salt;
    param_4 = (_e124 + vec2((7f * _e125)));
    let _e129 = hash12((&param_4));
    seed = _e129;
    let _e130 = cell;
    let _e131 = salt;
    param_5 = (_e130 + vec2((31f * _e131)));
    let _e135 = hash12((&param_5));
    kind_1 = _e135;
    let _e136 = g;
    let _e137 = cell;
    q_1 = (((_e136 - _e137) * 2f) - vec2(1f));
    let _e142 = cell;
    let _e145 = res;
    c_2 = ((_e142 + vec2(0.5f)) / _e145);
    let _e148 = uniforms.ratio;
    asp = vec2<f32>(_e148, 1f);
    let _e150 = c_2;
    let _e153 = asp;
    let _e156 = asp;
    away = (length(((_e150 - vec2(0.5f)) * _e153)) / (0.5f * length(_e156)));
    let _e161 = uniforms.spread;
    let _e163 = away;
    let _e164 = seed;
    delay = ((0.45f * _e161) * clamp(((1.25f * mix(_e163, _e164, 0.3f)) - 0.25f), 0f, 1f));
    let _e171 = uniforms.spread;
    life = (1f - (0.45f * _e171));
    let _e174 = q_1;
    param_6 = _e174;
    let _e175 = kind_1;
    param_7 = _e175;
    let _e176 = metric((&param_6), (&param_7));
    d = _e176;
    let _e178 = res[1u];
    let _e180 = kind_1;
    let _e182 = kind_1;
    aa = ((0.0028f * _e178) * select(1f, 0.7071f, ((_e180 < 0.45f) || (_e182 >= 0.75f))));
    let _e187 = res;
    off = (vec2(0.3f) / _e187);
    let _e190 = (*uv_2);
    param_8 = _e190;
    let _e191 = getFromColor((&param_8));
    param_9 = _e191;
    let _e192 = premultiplied((&param_9));
    col = _e192;
    i_1 = 0i;
    loop {
        let _e193 = i_1;
        if (_e193 < 5i) {
            let _e196 = uniforms.progress;
            let _e197 = delay;
            let _e199 = life;
            let _e201 = i_1;
            s_1 = clamp(((((_e196 - _e197) / _e199) - (0.13f * f32(_e201))) / 0.48f), 0f, 1f);
            let _e207 = i_1;
            if (_e207 < 4i) {
                let _e209 = s_1;
                let _e210 = s_1;
                local_1 = (_e209 * (1.6f - (0.6f * _e210)));
            } else {
                let _e214 = s_1;
                let _e215 = s_1;
                let _e217 = s_1;
                local_1 = (_e214 * (0.55f + ((0.45f * _e215) * _e217)));
            }
            let _e221 = local_1;
            s_1 = _e221;
            let _e222 = s_1;
            let _e223 = aa;
            let _e227 = aa;
            r = ((_e222 * (1f + (2f * _e223))) - _e227);
            let _e229 = r;
            let _e230 = aa;
            let _e232 = r;
            let _e233 = aa;
            let _e235 = d;
            m = (1f - smoothstep((_e229 - _e230), (_e232 + _e233), _e235));
            let _e238 = i_1;
            if (_e238 == 4i) {
                let _e240 = m;
                let _e241 = s_1;
                m = max(_e240, smoothstep(0.7f, 0.96f, _e241));
            }
            let _e244 = m;
            if (_e244 > 0f) {
                let _e246 = i_1;
                if (_e246 == 4i) {
                    let _e248 = (*uv_2);
                    param_10 = _e248;
                    let _e249 = getToColor((&param_10));
                    param_11 = _e249;
                    let _e250 = premultiplied((&param_11));
                    l = _e250;
                } else {
                    let _e251 = i_1;
                    if (_e251 == 0i) {
                        local_2 = vec2<f32>(0f, 0f);
                    } else {
                        let _e253 = i_1;
                        if (_e253 == 1i) {
                            local_3 = vec2<f32>(1f, 1f);
                        } else {
                            let _e255 = i_1;
                            local_3 = select(vec2<f32>(-1f, -1f), vec2<f32>(-1f, 1f), vec2((_e255 == 2i)));
                        }
                        let _e259 = local_3;
                        local_2 = _e259;
                    }
                    let _e260 = local_2;
                    o = _e260;
                    let _e261 = c_2;
                    let _e262 = off;
                    let _e263 = o;
                    let _e266 = res;
                    let _e269 = i_1;
                    let _e271 = i_1;
                    param_12 = (_e261 + (_e262 * _e263));
                    param_13 = (vec2(0.06f) / _e266);
                    param_14 = ((_e269 == 0i) || (_e271 == 2i));
                    let _e274 = flatColor((&param_12), (&param_13), (&param_14));
                    l = _e274;
                }
                let _e275 = col;
                let _e276 = l;
                let _e277 = m;
                col = mix(_e275, _e276, vec4(_e277));
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e280 = i_1;
            i_1 = (_e280 + 1i);
        }
    }
    let _e283 = col[3u];
    if (_e283 > 0f) {
        let _e285 = col;
        let _e288 = col[3u];
        let _e290 = (_e285.xyz / vec3(_e288));
        let _e292 = col[3u];
        local_4 = vec4<f32>(_e290.x, _e290.y, _e290.z, _e292);
    } else {
        local_4 = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e297 = local_4;
    return _e297;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.count = params.count;
    uniforms.split = params.split;
    uniforms.spread = params.spread;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
