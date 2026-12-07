// Adapted from gl-transitions@3.7.0 (LayoutGrid)
struct Params {
    gutter: f32,
    overlap: f32,
    band: f32,
    shadow: f32,
    paper: vec4<f32>,
    accent: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    gutter: f32,
    overlap: f32,
    band: f32,
    shadow: f32,
    paper: vec4<f32>,
    accent: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn easeInOut(t: ptr<function, f32>) -> f32 {
    var local: f32;

    let _e71 = (*t);
    if (_e71 < 0.5f) {
        let _e73 = (*t);
        let _e75 = (*t);
        let _e77 = (*t);
        local = (((4f * _e73) * _e75) * _e77);
    } else {
        let _e79 = (*t);
        let _e82 = (*t);
        let _e85 = (*t);
        local = (1f - (((4f * (1f - _e79)) * (1f - _e82)) * (1f - _e85)));
    }
    let _e89 = local;
    return _e89;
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

fn panelDir(i: ptr<function, i32>, portrait: ptr<function, bool>) -> vec2<f32> {
    let _e71 = (*portrait);
    if _e71 {
        let _e72 = (*i);
        if (_e72 == 0i) {
            return vec2<f32>(1f, 0f);
        }
        let _e74 = (*i);
        if (_e74 == 1i) {
            return vec2<f32>(0f, -1f);
        }
        let _e76 = (*i);
        if (_e76 == 2i) {
            return vec2<f32>(-1f, 0f);
        }
        let _e78 = (*i);
        if (_e78 == 3i) {
            return vec2<f32>(0f, 1f);
        }
        let _e80 = (*i);
        if (_e80 == 4i) {
            return vec2<f32>(1f, 0f);
        }
        return vec2<f32>(-1f, 0f);
    }
    let _e82 = (*i);
    if (_e82 == 0i) {
        return vec2<f32>(0f, -1f);
    }
    let _e84 = (*i);
    if (_e84 == 1i) {
        return vec2<f32>(-1f, 0f);
    }
    let _e86 = (*i);
    if (_e86 == 2i) {
        return vec2<f32>(0f, 1f);
    }
    let _e88 = (*i);
    if (_e88 == 3i) {
        return vec2<f32>(1f, 0f);
    }
    let _e90 = (*i);
    if (_e90 == 4i) {
        return vec2<f32>(-1f, 0f);
    }
    return vec2<f32>(1f, 0f);
}

fn span1(x: ptr<function, f32>, lo: ptr<function, f32>, hi: ptr<function, f32>, aa: ptr<function, f32>) -> f32 {
    let _e73 = (*lo);
    let _e74 = (*aa);
    let _e76 = (*lo);
    let _e77 = (*aa);
    let _e79 = (*x);
    let _e81 = (*hi);
    let _e82 = (*aa);
    let _e84 = (*hi);
    let _e85 = (*aa);
    let _e87 = (*x);
    return (smoothstep((_e73 - _e74), (_e76 + _e77), _e79) * (1f - smoothstep((_e81 - _e82), (_e84 + _e85), _e87)));
}

fn boxDist(p: ptr<function, vec2<f32>>, lo_1: ptr<function, vec2<f32>>, hi_1: ptr<function, vec2<f32>>) -> f32 {
    var d: vec2<f32>;

    let _e73 = (*p);
    let _e74 = (*lo_1);
    let _e75 = (*hi_1);
    let _e80 = (*hi_1);
    let _e81 = (*lo_1);
    d = (abs((_e73 - ((_e74 + _e75) * 0.5f))) - ((_e80 - _e81) * 0.5f));
    let _e85 = d;
    let _e90 = d[0u];
    let _e92 = d[1u];
    return (length(max(_e85, vec2(0f))) + min(max(_e90, _e92), 0f));
}

fn panelRect(i_1: ptr<function, i32>, portrait_1: ptr<function, bool>) -> vec4<f32> {
    let _e71 = (*portrait_1);
    if _e71 {
        let _e72 = (*i_1);
        if (_e72 == 0i) {
            return vec4<f32>(0f, 0.68f, 0.62f, 1f);
        }
        let _e74 = (*i_1);
        if (_e74 == 1i) {
            return vec4<f32>(0.62f, 0.68f, 1f, 1f);
        }
        let _e76 = (*i_1);
        if (_e76 == 2i) {
            return vec4<f32>(0f, 0.36f, 1f, 0.68f);
        }
        let _e78 = (*i_1);
        if (_e78 == 3i) {
            return vec4<f32>(0f, 0f, 0.46f, 0.36f);
        }
        let _e80 = (*i_1);
        if (_e80 == 4i) {
            return vec4<f32>(0.46f, 0.17f, 1f, 0.36f);
        }
        return vec4<f32>(0.46f, 0f, 1f, 0.17f);
    }
    let _e82 = (*i_1);
    if (_e82 == 0i) {
        return vec4<f32>(0f, 0.42f, 0.4f, 1f);
    }
    let _e84 = (*i_1);
    if (_e84 == 1i) {
        return vec4<f32>(0.4f, 0.64f, 1f, 1f);
    }
    let _e86 = (*i_1);
    if (_e86 == 2i) {
        return vec4<f32>(0.4f, 0f, 0.7f, 0.64f);
    }
    let _e88 = (*i_1);
    if (_e88 == 3i) {
        return vec4<f32>(0.7f, 0.32f, 1f, 0.64f);
    }
    let _e90 = (*i_1);
    if (_e90 == 4i) {
        return vec4<f32>(0.7f, 0f, 1f, 0.32f);
    }
    return vec4<f32>(0f, 0f, 0.4f, 0.42f);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var portrait_2: bool;
    var aspect: vec2<f32>;
    var p_1: vec2<f32>;
    var open: f32;
    var g: f32;
    var ov: f32;
    var span: f32;
    var color: vec4<f32>;
    var cover: f32;
    var shade: f32;
    var i_2: i32;
    var r: vec4<f32>;
    var param: i32;
    var param_1: bool;
    var lo_2: vec2<f32>;
    var hi_2: vec2<f32>;
    var t_1: f32;
    var lift: f32;
    var sd: f32;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<f32>;
    var inside: f32;
    var param_5: f32;
    var param_6: f32;
    var param_7: f32;
    var param_8: f32;
    var param_9: f32;
    var param_10: f32;
    var param_11: f32;
    var param_12: f32;
    var dir: vec2<f32>;
    var param_13: i32;
    var param_14: bool;
    var c: vec4<f32>;
    var param_15: vec2<f32>;
    var param_16: vec2<f32>;
    var e: f32;
    var param_17: f32;
    var len: f32;
    var w: f32;
    var q: vec2<f32>;
    var a: f32;
    var local_1: vec2<f32>;
    var af: f32;
    var wf: f32;
    var fromW: f32;
    var toW: f32;
    var bandShade: f32;
    var b: vec4<f32>;
    var param_18: vec2<f32>;
    var param_19: vec2<f32>;
    var bg: vec4<f32>;

    let _e124 = uniforms.ratio;
    portrait_2 = (_e124 < 1f);
    let _e127 = uniforms.ratio;
    let _e130 = uniforms.ratio;
    aspect = (vec2<f32>(_e127, 1f) / vec2(min(_e130, 1f)));
    let _e134 = (*uv_2);
    let _e135 = aspect;
    p_1 = (_e134 * _e135);
    let _e138 = uniforms.progress;
    let _e141 = uniforms.progress;
    open = (smoothstep(0f, 0.28f, _e138) * (1f - smoothstep(0.72f, 1f, _e141)));
    let _e146 = uniforms.gutter;
    let _e147 = open;
    g = (_e146 * _e147);
    let _e150 = uniforms.overlap;
    ov = clamp(_e150, 0f, 0.9f);
    let _e152 = ov;
    span = (0.8f / (1f + (5f * (1f - _e152))));
    color = vec4<f32>(0f, 0f, 0f, 0f);
    cover = 0f;
    shade = 0f;
    i_2 = 0i;
    loop {
        let _e157 = i_2;
        if (_e157 < 6i) {
            let _e159 = i_2;
            param = _e159;
            let _e160 = portrait_2;
            param_1 = _e160;
            let _e161 = panelRect((&param), (&param_1));
            r = _e161;
            let _e162 = r;
            let _e164 = aspect;
            let _e166 = g;
            lo_2 = ((_e162.xy * _e164) + vec2((0.5f * _e166)));
            let _e170 = r;
            let _e172 = aspect;
            let _e174 = g;
            hi_2 = ((_e170.zw * _e172) - vec2((0.5f * _e174)));
            let _e178 = lo_2;
            let _e179 = r;
            lo_2 = mix(_e178, vec2<f32>(-1f, -1f), step(_e179.xy, vec2<f32>(0f, 0f)));
            let _e183 = hi_2;
            let _e184 = aspect;
            let _e187 = r;
            hi_2 = mix(_e183, (_e184 + vec2(1f)), step(vec2<f32>(1f, 1f), _e187.zw));
            let _e192 = uniforms.progress;
            let _e194 = i_2;
            let _e196 = span;
            let _e198 = ov;
            let _e202 = span;
            t_1 = clamp((((_e192 - 0.1f) - ((f32(_e194) * _e196) * (1f - _e198))) / _e202), 0f, 1f);
            let _e205 = t_1;
            lift = (1f + (1.2f * sin((3.1415927f * _e205))));
            let _e210 = p_1;
            let _e211 = g;
            let _e213 = lift;
            param_2 = (_e210 - ((vec2<f32>(0.2f, -0.35f) * _e211) * _e213));
            let _e216 = lo_2;
            param_3 = _e216;
            let _e217 = hi_2;
            param_4 = _e217;
            let _e218 = boxDist((&param_2), (&param_3), (&param_4));
            sd = _e218;
            let _e219 = shade;
            let _e220 = g;
            let _e222 = g;
            let _e224 = lift;
            let _e227 = sd;
            let _e230 = lift;
            shade = max(_e219, ((1f - smoothstep((-0.2f * _e220), (((0.6f * _e222) * _e224) + 0.0001f), _e227)) / sqrt(_e230)));
            let _e235 = p_1[0u];
            param_5 = _e235;
            let _e237 = lo_2[0u];
            param_6 = _e237;
            let _e239 = hi_2[0u];
            param_7 = _e239;
            param_8 = 0.0025f;
            let _e240 = span1((&param_5), (&param_6), (&param_7), (&param_8));
            let _e242 = p_1[1u];
            param_9 = _e242;
            let _e244 = lo_2[1u];
            param_10 = _e244;
            let _e246 = hi_2[1u];
            param_11 = _e246;
            param_12 = 0.0025f;
            let _e247 = span1((&param_9), (&param_10), (&param_11), (&param_12));
            inside = (_e240 * _e247);
            let _e249 = inside;
            if (_e249 > 0f) {
                let _e251 = i_2;
                param_13 = _e251;
                let _e252 = portrait_2;
                param_14 = _e252;
                let _e253 = panelDir((&param_13), (&param_14));
                dir = _e253;
                let _e254 = t_1;
                if (_e254 <= 0f) {
                    let _e256 = (*uv_2);
                    param_15 = _e256;
                    let _e257 = getFromColor((&param_15));
                    c = _e257;
                } else {
                    let _e258 = t_1;
                    if (_e258 >= 1f) {
                        let _e260 = (*uv_2);
                        param_16 = _e260;
                        let _e261 = getToColor((&param_16));
                        c = _e261;
                    } else {
                        let _e262 = t_1;
                        param_17 = _e262;
                        let _e263 = easeInOut((&param_17));
                        e = _e263;
                        let _e264 = r;
                        let _e266 = r;
                        let _e269 = dir;
                        len = abs(dot((_e264.zw - _e266.xy), _e269));
                        let _e273 = uniforms.band;
                        let _e274 = len;
                        w = (_e273 * _e274);
                        let _e276 = (*uv_2);
                        let _e277 = dir;
                        let _e278 = e;
                        let _e280 = len;
                        let _e281 = w;
                        q = (_e276 - ((_e277 * _e278) * (_e280 + _e281)));
                        let _e285 = q;
                        let _e287 = dir[0u];
                        let _e289 = dir[1u];
                        if ((_e287 + _e289) < 0f) {
                            let _e292 = r;
                            local_1 = _e292.zw;
                        } else {
                            let _e294 = r;
                            local_1 = _e294.xy;
                        }
                        let _e296 = local_1;
                        let _e298 = dir;
                        a = dot((_e285 - _e296), _e298);
                        let _e300 = a;
                        let _e301 = aspect;
                        let _e302 = dir;
                        af = (_e300 * abs(dot(_e301, _e302)));
                        let _e306 = w;
                        let _e307 = aspect;
                        let _e308 = dir;
                        wf = (_e306 * abs(dot(_e307, _e308)));
                        let _e312 = af;
                        fromW = smoothstep(-0.0025f, 0f, _e312);
                        let _e314 = wf;
                        let _e316 = wf;
                        let _e319 = af;
                        toW = (1f - smoothstep(-(_e314), (-(_e316) + 0.0025f), _e319));
                        let _e323 = uniforms.shadow;
                        let _e325 = wf;
                        let _e327 = wf;
                        let _e329 = wf;
                        let _e333 = af;
                        bandShade = (1f - ((_e323 * 0.5f) * (1f - smoothstep(-(_e325), ((-(_e327) + (0.35f * _e329)) + 0.0001f), _e333))));
                        let _e339 = uniforms.accent;
                        let _e341 = bandShade;
                        let _e342 = (_e339.xyz * _e341);
                        let _e345 = uniforms.accent[3u];
                        b = vec4<f32>(_e342.x, _e342.y, _e342.z, _e345);
                        let _e350 = b;
                        let _e351 = q;
                        let _e352 = r;
                        let _e354 = r;
                        param_18 = clamp(_e351, _e352.xy, _e354.zw);
                        let _e357 = getFromColor((&param_18));
                        let _e358 = fromW;
                        c = mix(_e350, _e357, vec4(_e358));
                        let _e361 = c;
                        let _e362 = q;
                        let _e363 = dir;
                        let _e364 = len;
                        let _e365 = w;
                        let _e369 = r;
                        let _e371 = r;
                        param_19 = clamp((_e362 + (_e363 * (_e364 + _e365))), _e369.xy, _e371.zw);
                        let _e374 = getToColor((&param_19));
                        let _e375 = toW;
                        c = mix(_e361, _e374, vec4(_e375));
                    }
                }
                let _e378 = c;
                let _e379 = inside;
                let _e381 = color;
                color = (_e381 + (_e378 * _e379));
                let _e383 = inside;
                let _e384 = cover;
                cover = (_e384 + _e383);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e386 = i_2;
            i_2 = (_e386 + 1i);
        }
    }
    let _e388 = cover;
    let _e390 = color;
    color = (_e390 / vec4(max(_e388, 1f)));
    let _e393 = cover;
    cover = min(_e393, 1f);
    let _e396 = uniforms.paper;
    let _e399 = uniforms.shadow;
    let _e400 = shade;
    let _e402 = open;
    let _e405 = (_e396.xyz * (1f - ((_e399 * _e400) * _e402)));
    let _e408 = uniforms.paper[3u];
    bg = vec4<f32>(_e405.x, _e405.y, _e405.z, _e408);
    let _e413 = color;
    let _e414 = bg;
    let _e415 = cover;
    return (_e413 + (_e414 * (1f - _e415)));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.gutter = params.gutter;
    uniforms.overlap = params.overlap;
    uniforms.band = params.band;
    uniforms.shadow = params.shadow;
    uniforms.paper = params.paper;
    uniforms.accent = params.accent;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
