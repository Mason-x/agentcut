// Adapted from gl-transitions@3.7.0 (CryoJets)
struct Params {
    jets: f32,
    chase: f32,
    fog_color: vec4<f32>,
    shade_color: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    jets: f32,
    chase: f32,
    fogColor: vec4<f32>,
    shadeColor: vec4<f32>,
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

fn cjHash2(v: ptr<function, vec2<f32>>) -> f32 {
    var v3_: vec3<f32>;

    let _e68 = (*v);
    v3_ = fract((_e68.xyx * 0.1031f));
    let _e72 = v3_;
    let _e73 = v3_;
    let _e78 = v3_;
    v3_ = (_e78 + vec3(dot(_e72, (_e73.yzx + vec3(33.33f)))));
    let _e82 = v3_[0u];
    let _e84 = v3_[1u];
    let _e87 = v3_[2u];
    return fract(((_e82 + _e84) * _e87));
}

fn cjNoise(v_1: ptr<function, vec2<f32>>) -> f32 {
    var i: vec2<f32>;
    var f: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;

    let _e73 = (*v_1);
    i = floor(_e73);
    let _e75 = (*v_1);
    f = fract(_e75);
    let _e77 = f;
    let _e78 = f;
    let _e80 = f;
    f = ((_e77 * _e78) * (vec2(3f) - (_e80 * 2f)));
    let _e85 = i;
    param = _e85;
    let _e86 = cjHash2((&param));
    let _e87 = i;
    param_1 = (_e87 + vec2<f32>(1f, 0f));
    let _e89 = cjHash2((&param_1));
    let _e91 = f[0u];
    let _e93 = i;
    param_2 = (_e93 + vec2<f32>(0f, 1f));
    let _e95 = cjHash2((&param_2));
    let _e96 = i;
    param_3 = (_e96 + vec2<f32>(1f, 1f));
    let _e98 = cjHash2((&param_3));
    let _e100 = f[0u];
    let _e103 = f[1u];
    return mix(mix(_e86, _e89, _e91), mix(_e95, _e98, _e100), _e103);
}

fn cjFbm(v_2: ptr<function, vec2<f32>>) -> f32 {
    var s: f32;
    var w: f32;
    var i_1: i32;
    var param_4: vec2<f32>;

    s = 0f;
    w = 0.5f;
    i_1 = 0i;
    loop {
        let _e71 = i_1;
        if (_e71 < 4i) {
            let _e73 = w;
            let _e74 = (*v_2);
            param_4 = _e74;
            let _e75 = cjNoise((&param_4));
            let _e77 = s;
            s = (_e77 + (_e73 * _e75));
            let _e79 = (*v_2);
            (*v_2) = ((mat2x2<f32>(vec2<f32>(1.6f, 1.2f), vec2<f32>(-1.2f, 1.6f)) * _e79) + vec2(5.3f));
            let _e83 = w;
            w = (_e83 * 0.5f);
            continue;
        } else {
            break;
        }
        continuing {
            let _e85 = i_1;
            i_1 = (_e85 + 1i);
        }
    }
    let _e87 = s;
    return (_e87 / 0.9375f);
}

fn cjGrow(a: ptr<function, f32>, y: ptr<function, f32>, sp: ptr<function, f32>) -> f32 {
    let _e69 = (*sp);
    let _e70 = (*a);
    let _e72 = (*a);
    let _e74 = (*a);
    let _e78 = (*y);
    let _e79 = (*a);
    let _e83 = (*sp);
    return (_e69 * (1f - exp((-(((0.08f + _e70) + ((30f * _e72) * _e74))) - ((_e78 * (0.2f + (0.6f * _e79))) / _e83)))));
}

fn cjTop(a_1: ptr<function, f32>) -> f32 {
    let _e67 = (*a_1);
    return (1.7f * (1f - exp((-(_e67) * 9f))));
}

fn cjHash(p: ptr<function, f32>) -> f32 {
    let _e67 = (*p);
    (*p) = fract((_e67 * 0.1031f));
    let _e70 = (*p);
    let _e72 = (*p);
    (*p) = (_e72 * (_e70 + 33.33f));
    let _e74 = (*p);
    let _e75 = (*p);
    let _e77 = (*p);
    (*p) = (_e77 * (_e74 + _e75));
    let _e79 = (*p);
    return fract(_e79);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p_1: f32;
    var n: f32;
    var sp_1: f32;
    var P: vec2<f32>;
    var k0_: f32;
    var minOff: f32;
    var span: f32;
    var fog: f32;
    var lit: f32;
    var wsum: f32;
    var rev: f32;
    var j: i32;
    var k: f32;
    var valid: f32;
    var dx: f32;
    var order: f32;
    var t0_: f32;
    var param_5: f32;
    var a_2: f32;
    var an: f32;
    var x: f32;
    var rise: f32;
    var yc: f32;
    var top: f32;
    var param_6: f32;
    var grow: f32;
    var param_7: f32;
    var param_8: f32;
    var param_9: f32;
    var c0_: f32;
    var h: f32;
    var q: vec2<f32>;
    var param_10: f32;
    var b: f32;
    var param_11: vec2<f32>;
    var y_1: f32;
    var m: f32;
    var erode: f32;
    var d: f32;
    var aR: f32;
    var topR: f32;
    var param_12: f32;
    var r: f32;
    var param_13: f32;
    var param_14: f32;
    var param_15: f32;
    var base: vec4<f32>;
    var param_16: vec2<f32>;
    var param_17: vec2<f32>;
    var c: vec4<f32>;

    let _e118 = uniforms.progress;
    p_1 = _e118;
    let _e120 = uniforms.jets;
    let _e122 = uniforms.ratio;
    n = max(2f, floor(((_e120 * sqrt((_e122 / 1.778f))) + 0.5f)));
    let _e130 = uniforms.ratio;
    let _e131 = n;
    sp_1 = (_e130 / _e131);
    let _e134 = (*uv_2)[0u];
    let _e136 = uniforms.ratio;
    let _e139 = (*uv_2)[1u];
    P = vec2<f32>((_e134 * _e136), _e139);
    let _e142 = P[0u];
    let _e143 = sp_1;
    k0_ = floor((_e142 / _e143));
    let _e146 = n;
    minOff = (0.5f - (0.5f * (_e146 - (floor((_e146 / 2f)) * 2f))));
    let _e154 = uniforms.chase;
    span = (0.06f + (0.22f * _e154));
    fog = 0f;
    lit = 0f;
    wsum = 0f;
    rev = 0f;
    j = -1i;
    loop {
        let _e157 = j;
        if (_e157 <= 1i) {
            let _e159 = k0_;
            let _e160 = j;
            k = (_e159 + f32(_e160));
            let _e163 = k;
            let _e165 = k;
            let _e166 = n;
            valid = (step(0f, _e163) * step(_e165, (_e166 - 1f)));
            let _e171 = P[0u];
            let _e172 = k;
            let _e174 = sp_1;
            dx = (_e171 - ((_e172 + 0.5f) * _e174));
            let _e177 = k;
            let _e179 = n;
            let _e183 = minOff;
            let _e185 = n;
            let _e188 = minOff;
            order = ((abs(((_e177 + 0.5f) - (0.5f * _e179))) - _e183) / max((((0.5f * _e185) - 0.5f) - _e188), 0.5f));
            let _e192 = span;
            let _e193 = order;
            let _e195 = k;
            param_5 = (_e195 + 7f);
            let _e197 = cjHash((&param_5));
            t0_ = ((_e192 * _e193) * (0.85f + (0.15f * _e197)));
            let _e201 = p_1;
            let _e202 = t0_;
            a_2 = max((_e201 - _e202), 0f);
            let _e205 = a_2;
            let _e206 = t0_;
            an = (_e205 / (1f - _e206));
            let _e209 = an;
            x = (max((_e209 - 0.12f), 0f) / 0.88f);
            let _e213 = x;
            let _e215 = x;
            rise = ((1.05f * _e213) * (0.6f + (0.4f * _e215)));
            let _e220 = P[1u];
            let _e221 = rise;
            yc = (_e220 - _e221);
            let _e223 = a_2;
            param_6 = _e223;
            let _e224 = cjTop((&param_6));
            top = _e224;
            let _e225 = yc;
            let _e227 = a_2;
            param_7 = _e227;
            param_8 = max(_e225, 0f);
            let _e228 = sp_1;
            param_9 = _e228;
            let _e229 = cjGrow((&param_7), (&param_8), (&param_9));
            grow = _e229;
            let _e230 = sp_1;
            c0_ = (0.1f + (0.4f * _e230));
            let _e233 = yc;
            let _e235 = c0_;
            let _e239 = yc;
            let _e241 = c0_;
            h = (log((1f + (max(_e233, 0f) / _e235))) + (min(_e239, 0f) / _e241));
            let _e244 = dx;
            let _e245 = grow;
            let _e248 = k;
            param_10 = _e248;
            let _e249 = cjHash((&param_10));
            let _e252 = h;
            let _e254 = a_2;
            let _e257 = k;
            q = vec2<f32>((((_e244 / _e245) * 1.6f) + (_e249 * 9f)), (((_e252 * 3.4f) - (_e254 * 9f)) + (_e257 * 3.7f)));
            let _e261 = q;
            param_11 = _e261;
            let _e262 = cjFbm((&param_11));
            b = _e262;
            let _e263 = yc;
            let _e264 = b;
            let _e267 = top;
            y_1 = (_e263 + (((_e264 - 0.5f) * 0.3f) * _e267));
            let _e270 = dx;
            let _e272 = grow;
            let _e274 = b;
            let _e280 = top;
            let _e282 = top;
            let _e283 = y_1;
            m = ((1f - smoothstep(0.6f, 1.05f, ((abs(_e270) / _e272) + ((_e274 - 0.5f) * 1.4f)))) * (1f - smoothstep((_e280 - 0.25f), _e282, _e283)));
            let _e287 = dx;
            let _e289 = sp_1;
            let _e293 = yc;
            let _e294 = b;
            let _e297 = rise;
            let _e304 = m;
            m = (_e304 * ((1f - smoothstep(1.2f, 1.45f, (abs(_e287) / _e289))) * smoothstep(-0.15f, 0f, (_e293 + (((_e294 - 0.5f) * 0.5f) * min((_e297 * 4f), 1f))))));
            let _e306 = an;
            let _e308 = an;
            let _e310 = an;
            let _e311 = an;
            erode = (-0.4f + ((0.7f * _e306) * (sqrt(_e308) + (_e310 * _e311))));
            let _e316 = erode;
            let _e317 = erode;
            let _e319 = m;
            let _e320 = b;
            let _e324 = m;
            let _e327 = valid;
            d = ((smoothstep(_e316, (_e317 + 0.28f), (_e319 * smoothstep(0.15f, 0.85f, _e320))) * smoothstep(0f, 0.2f, _e324)) * _e327);
            let _e329 = fog;
            let _e331 = d;
            fog = (1f - ((1f - _e329) * (1f - _e331)));
            let _e335 = d;
            let _e336 = b;
            let _e338 = lit;
            lit = (_e338 + (_e335 * _e336));
            let _e340 = d;
            let _e341 = wsum;
            wsum = (_e341 + _e340);
            let _e343 = a_2;
            aR = min(_e343, 0.3f);
            let _e345 = aR;
            param_12 = _e345;
            let _e346 = cjTop((&param_12));
            topR = (_e346 - 0.45f);
            let _e348 = dx;
            let _e350 = aR;
            param_13 = _e350;
            let _e352 = P[1u];
            param_14 = _e352;
            let _e353 = sp_1;
            param_15 = _e353;
            let _e354 = cjGrow((&param_13), (&param_14), (&param_15));
            let _e358 = topR;
            let _e360 = topR;
            let _e362 = P[1u];
            r = ((1f - smoothstep(0.6f, 0.7f, (abs(_e348) / _e354))) * (1f - smoothstep((_e358 - 0.1f), _e360, _e362)));
            let _e366 = rev;
            let _e367 = r;
            let _e368 = valid;
            rev = max(_e366, (_e367 * _e368));
            continue;
        } else {
            break;
        }
        continuing {
            let _e371 = j;
            j = (_e371 + 1i);
        }
    }
    let _e373 = rev;
    let _e374 = p_1;
    rev = max(_e373, smoothstep(0.6f, 0.85f, _e374));
    let _e377 = (*uv_2);
    param_16 = _e377;
    let _e378 = getFromColor((&param_16));
    let _e379 = (*uv_2);
    param_17 = _e379;
    let _e380 = getToColor((&param_17));
    let _e381 = rev;
    base = mix(_e378, _e380, vec4(_e381));
    let _e385 = uniforms.shadeColor;
    let _e387 = uniforms.fogColor;
    let _e388 = lit;
    let _e389 = wsum;
    let _e394 = (*uv_2)[1u];
    c = mix(_e385, _e387, vec4((smoothstep(0.35f, 0.7f, (_e388 / max(_e389, 0.001f))) * (0.75f + (0.25f * _e394)))));
    let _e400 = base;
    let _e401 = c;
    let _e402 = fog;
    return mix(_e400, _e401, vec4(_e402));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.jets = params.jets;
    uniforms.chase = params.chase;
    uniforms.fogColor = params.fog_color;
    uniforms.shadeColor = params.shade_color;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
