// Adapted from gl-transitions@3.7.0 (Multitude)
struct Params {
    tint: f32,
    bounce: f32,
    punch: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    tint: f32,
    bounce: f32,
    punch: f32,
}

var<private> uniforms: GlUniforms;


fn getToColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn toPre(p: ptr<function, vec2<f32>>) -> vec4<f32> {
    var c: vec4<f32>;
    var param: vec2<f32>;

    let _e49 = (*p);
    param = (vec2(1f) - abs((vec2(1f) - abs(_e49))));
    let _e56 = getToColor((&param));
    c = _e56;
    let _e57 = c;
    let _e60 = c[3u];
    let _e61 = (_e57.xyz * _e60);
    let _e63 = c[3u];
    return vec4<f32>(_e61.x, _e61.y, _e61.z, _e63);
}

fn getFromColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn fromPre(p_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    var c_1: vec4<f32>;
    var param_1: vec2<f32>;

    let _e49 = (*p_1);
    param_1 = _e49;
    let _e50 = getFromColor((&param_1));
    c_1 = _e50;
    let _e51 = c_1;
    let _e54 = c_1[3u];
    let _e55 = (_e51.xyz * _e54);
    let _e57 = c_1[3u];
    return vec4<f32>(_e55.x, _e55.y, _e55.z, _e57);
}

fn hit(t0_: ptr<function, f32>, d: ptr<function, f32>) -> f32 {
    var x: f32;

    let _e50 = uniforms.progress;
    let _e51 = (*t0_);
    let _e53 = (*d);
    x = (clamp(((_e50 - _e51) / _e53), 0f, 1f) - 1f);
    let _e57 = x;
    let _e58 = x;
    let _e61 = uniforms.bounce;
    let _e63 = x;
    let _e66 = uniforms.bounce;
    return (1f + ((_e57 * _e58) * (((1f + _e61) * _e63) + _e66)));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var e: f32;
    var param_2: f32;
    var param_3: f32;
    var param_4: f32;
    var param_5: f32;
    var param_6: f32;
    var param_7: f32;
    var param_8: f32;
    var param_9: f32;
    var settle: f32;
    var p_2: vec2<f32>;
    var s: f32;
    var g: vec2<f32>;
    var n: vec2<f32>;
    var w: vec2<f32>;
    var a: vec4<f32>;
    var j: i32;
    var i: i32;
    var param_10: vec2<f32>;
    var b: vec4<f32>;
    var j_1: i32;
    var i_1: i32;
    var o: vec2<f32>;
    var q: vec2<f32>;
    var param_11: vec2<f32>;
    var m: vec4<f32>;
    var j_2: i32;
    var i_2: i32;
    var param_12: vec2<f32>;
    var d_1: vec4<f32>;
    var c_2: vec4<f32>;
    var param_13: vec2<f32>;
    var alpha: f32;

    param_2 = 0.04f;
    param_3 = 0.17f;
    let _e80 = hit((&param_2), (&param_3));
    param_4 = 0.22f;
    param_5 = 0.17f;
    let _e81 = hit((&param_4), (&param_5));
    param_6 = 0.42f;
    param_7 = 0.17f;
    let _e83 = hit((&param_6), (&param_7));
    param_8 = 0.62f;
    param_9 = 0.16f;
    let _e85 = hit((&param_8), (&param_9));
    e = (((_e80 + _e81) + _e83) + _e85);
    let _e88 = uniforms.progress;
    settle = clamp(((1f - _e88) / 0.17f), 0f, 1f);
    let _e92 = (*uv_2);
    let _e96 = uniforms.punch;
    let _e98 = uniforms.progress;
    let _e101 = settle;
    let _e103 = settle;
    let _e105 = settle;
    p_2 = (((_e92 - vec2(0.5f)) * (1f - ((((_e96 * smoothstep(0.77f, 0.83f, _e98)) * _e101) * _e103) * _e105))) + vec2(0.5f));
    let _e111 = e;
    s = exp((_e111 * 1.0986123f));
    let _e114 = p_2;
    let _e117 = s;
    g = (((_e114 - vec2(0.5f)) * _e117) + vec2(0.5f));
    let _e121 = g;
    n = floor((_e121 - vec2(0.5f)));
    let _e125 = g;
    let _e128 = n;
    w = ((_e125 - vec2(0.5f)) - _e128);
    let _e130 = w;
    let _e134 = w;
    let _e135 = e;
    w = mix(smoothstep(vec2(0.1f), vec2(0.9f), _e130), _e134, vec2(smoothstep(2f, 4f, _e135)));
    a = vec4<f32>(0f, 0f, 0f, 0f);
    j = 0i;
    loop {
        let _e139 = j;
        if (_e139 < 3i) {
            i = 0i;
            loop {
                let _e141 = i;
                if (_e141 < 3i) {
                    let _e143 = g;
                    let _e144 = i;
                    let _e146 = j;
                    let _e152 = s;
                    param_10 = fract((_e143 + (((vec2<f32>(f32(_e144), f32(_e146)) - vec2(1f)) * 0.00055f) * (_e152 - 1f))));
                    let _e157 = fromPre((&param_10));
                    let _e160 = a;
                    a = (_e160 + (_e157 / vec4(9f)));
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e162 = i;
                    i = (_e162 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e164 = j;
            j = (_e164 + 1i);
        }
    }
    b = vec4<f32>(0f, 0f, 0f, 0f);
    j_1 = 0i;
    loop {
        let _e166 = j_1;
        if (_e166 < 4i) {
            i_1 = 0i;
            loop {
                let _e168 = i_1;
                if (_e168 < 4i) {
                    let _e170 = i_1;
                    let _e172 = j_1;
                    o = vec2<f32>(f32(_e170), f32(_e172));
                    let _e175 = w;
                    let _e178 = w;
                    let _e179 = o;
                    q = (mix((vec2(1f) - _e175), _e178, step(vec2(1.5f), _e179)) * 0.5f);
                    let _e185 = q[0u];
                    let _e187 = q[1u];
                    let _e189 = n;
                    let _e192 = o;
                    let _e195 = s;
                    param_11 = ((((_e189 - vec2(0.25f)) + (_e192 * 0.5f)) / vec2(_e195)) + vec2(0.5f));
                    let _e200 = toPre((&param_11));
                    let _e202 = b;
                    b = (_e202 + (_e200 * (_e185 * _e187)));
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e204 = i_1;
                    i_1 = (_e204 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e206 = j_1;
            j_1 = (_e206 + 1i);
        }
    }
    m = vec4<f32>(0f, 0f, 0f, 0f);
    j_2 = 0i;
    loop {
        let _e208 = j_2;
        if (_e208 < 2i) {
            i_2 = 0i;
            loop {
                let _e210 = i_2;
                if (_e210 < 2i) {
                    let _e212 = i_2;
                    let _e214 = j_2;
                    param_12 = (vec2(0.25f) + (vec2<f32>(f32(_e212), f32(_e214)) * 0.5f));
                    let _e220 = fromPre((&param_12));
                    let _e222 = m;
                    m = (_e222 + (_e220 * 0.25f));
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e224 = i_2;
                    i_2 = (_e224 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e226 = j_2;
            j_2 = (_e226 + 1i);
        }
    }
    let _e228 = a;
    let _e229 = m;
    let _e231 = e;
    d_1 = ((_e228 - _e229) * mix(1f, 0.35f, smoothstep(2f, 4f, _e231)));
    let _e235 = d_1;
    let _e237 = d_1;
    let _e242 = mix(_e235.xyz, vec3(dot(_e237.xyz, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(0.4f));
    d_1[0u] = _e242.x;
    d_1[1u] = _e242.y;
    d_1[2u] = _e242.z;
    let _e249 = a;
    let _e250 = b;
    let _e251 = d_1;
    let _e254 = uniforms.tint;
    let _e255 = e;
    c_2 = mix(_e249, (_e250 + _e251), vec4((_e254 * smoothstep(0.3f, 2f, _e255))));
    let _e260 = c_2;
    let _e261 = p_2;
    param_13 = _e261;
    let _e262 = toPre((&param_13));
    let _e264 = uniforms.progress;
    c_2 = mix(_e260, _e262, vec4(smoothstep(0.78f, 0.86f, _e264)));
    let _e269 = c_2[3u];
    alpha = clamp(_e269, 0f, 1f);
    let _e271 = c_2;
    let _e273 = alpha;
    let _e280 = alpha;
    let _e282 = (clamp((_e271.xyz / vec3(max(_e273, 0.0001f))), vec3(0f), vec3(1f)) * step(0.0001f, _e280));
    let _e283 = alpha;
    return vec4<f32>(_e282.x, _e282.y, _e282.z, _e283);
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.tint = params.tint;
    uniforms.bounce = params.bounce;
    uniforms.punch = params.punch;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
