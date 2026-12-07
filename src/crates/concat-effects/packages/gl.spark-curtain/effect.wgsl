// Adapted from gl-transitions@3.7.0 (SparkCurtain)
struct Params {
    density: f32,
    streak: f32,
    hot_color: vec4<f32>,
    cool_color: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    density: f32,
    streak: f32,
    hotColor: vec4<f32>,
    coolColor: vec4<f32>,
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

fn scHash(p: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e77 = (*p);
    p3_ = fract((_e77.xyx * 0.1031f));
    let _e81 = p3_;
    let _e82 = p3_;
    let _e87 = p3_;
    p3_ = (_e87 + vec3(dot(_e81, (_e82.yzx + vec3(33.33f)))));
    let _e91 = p3_[0u];
    let _e93 = p3_[1u];
    let _e96 = p3_[2u];
    return fract(((_e91 + _e93) * _e96));
}

fn scNoise(p_1: ptr<function, vec2<f32>>) -> f32 {
    var i: vec2<f32>;
    var f: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;

    let _e82 = (*p_1);
    i = floor(_e82);
    let _e84 = (*p_1);
    let _e85 = i;
    f = (_e84 - _e85);
    let _e87 = f;
    let _e88 = f;
    let _e90 = f;
    f = ((_e87 * _e88) * (vec2(3f) - (_e90 * 2f)));
    let _e95 = i;
    param = _e95;
    let _e96 = scHash((&param));
    let _e97 = i;
    param_1 = (_e97 + vec2<f32>(1f, 0f));
    let _e99 = scHash((&param_1));
    let _e101 = f[0u];
    let _e103 = i;
    param_2 = (_e103 + vec2<f32>(0f, 1f));
    let _e105 = scHash((&param_2));
    let _e106 = i;
    param_3 = (_e106 + vec2<f32>(1f, 1f));
    let _e108 = scHash((&param_3));
    let _e110 = f[0u];
    let _e113 = f[1u];
    return mix(mix(_e96, _e99, _e101), mix(_e105, _e108, _e110), _e113);
}

fn scEmit(te: ptr<function, f32>, ign: ptr<function, f32>) -> f32 {
    let _e77 = (*ign);
    let _e78 = (*ign);
    let _e80 = (*te);
    let _e82 = (*ign);
    let _e85 = (*ign);
    let _e87 = (*te);
    return (smoothstep(_e77, (_e78 + 0.025f), _e80) * (1f - smoothstep(((_e82 + 0.6f) - 0.1f), (_e85 + 0.6f), _e87)));
}

fn scIgnite(x: ptr<function, f32>) -> f32 {
    let _e76 = (*x);
    return ((0.1f * abs((_e76 - 0.5f))) * 2f);
}

fn scAge(y: ptr<function, f32>) -> f32 {
    var d: f32;

    let _e77 = (*y);
    d = (1f - _e77);
    let _e79 = d;
    return ((sqrt((6.25f + (24f * _e79))) - 2.5f) / 12f);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var t: f32;
    var age: f32;
    var param_4: f32;
    var te_1: f32;
    var ign_1: f32;
    var param_5: f32;
    var v: f32;
    var sparks: f32;
    var glow: f32;
    var shutter: f32;
    var l: i32;
    var fl: f32;
    var cw: f32;
    var period: f32;
    var px: f32;
    var ci: f32;
    var win: f32;
    var ph: f32;
    var param_6: vec2<f32>;
    var q: f32;
    var k: f32;
    var f_1: f32;
    var j: i32;
    var kk: f32;
    var ff: f32;
    var h1_: f32;
    var param_7: vec2<f32>;
    var h2_: f32;
    var param_8: vec2<f32>;
    var h3_: f32;
    var param_9: vec2<f32>;
    var sx: f32;
    var dx: f32;
    var emitT: f32;
    var on: f32;
    var param_10: f32;
    var param_11: f32;
    var param_12: f32;
    var dt: f32;
    var dy: f32;
    var w: f32;
    var tail: f32;
    var b: f32;
    var cool: f32;
    var curtain: f32;
    var param_13: f32;
    var param_14: f32;
    var passed: f32;
    var nq: vec2<f32>;
    var n: f32;
    var param_15: vec2<f32>;
    var param_16: vec2<f32>;
    var m: f32;
    var ca: vec4<f32>;
    var param_17: vec2<f32>;
    var cb: vec4<f32>;
    var param_18: vec2<f32>;
    var bg: vec4<f32>;
    var hot: vec4<f32>;
    var warm: vec4<f32>;
    var fr: f32;
    var front: f32;
    var fy: f32;
    var burning: f32;
    var param_19: f32;
    var param_20: f32;
    var fuse: f32;
    var light: vec4<f32>;
    var prem: vec3<f32>;
    var alpha: f32;
    var local: vec3<f32>;

    let _e148 = uniforms.progress;
    t = _e148;
    let _e150 = (*uv_2)[1u];
    param_4 = _e150;
    let _e151 = scAge((&param_4));
    age = _e151;
    let _e152 = t;
    let _e153 = age;
    te_1 = (_e152 - _e153);
    let _e156 = (*uv_2)[0u];
    param_5 = _e156;
    let _e157 = scIgnite((&param_5));
    ign_1 = _e157;
    let _e158 = age;
    v = (2.5f + (12f * _e158));
    sparks = 0f;
    glow = 0f;
    let _e162 = uniforms.streak;
    shutter = (0.003f + (0.012f * _e162));
    l = 0i;
    loop {
        let _e165 = l;
        if (_e165 < 3i) {
            let _e167 = l;
            fl = f32(_e167);
            let _e169 = fl;
            cw = (0.008f + (0.003f * _e169));
            let _e172 = fl;
            period = (0.011f + (0.005f * _e172));
            let _e176 = (*uv_2)[0u];
            let _e178 = uniforms.ratio;
            let _e180 = fl;
            px = ((_e176 * _e178) + (0.37f * _e180));
            let _e183 = px;
            let _e184 = cw;
            ci = floor((_e183 / _e184));
            let _e187 = px;
            let _e188 = cw;
            let _e190 = ci;
            win = (1f - smoothstep(0.3f, 0.5f, abs((((_e187 / _e188) - _e190) - 0.5f))));
            let _e196 = ci;
            let _e197 = fl;
            param_6 = vec2<f32>(_e196, (3.1f + _e197));
            let _e200 = scHash((&param_6));
            ph = _e200;
            let _e201 = te_1;
            let _e202 = period;
            let _e204 = ph;
            q = ((_e201 / _e202) + _e204);
            let _e206 = q;
            k = floor(_e206);
            let _e208 = q;
            let _e209 = k;
            f_1 = (_e208 - _e209);
            j = 0i;
            loop {
                let _e211 = j;
                if (_e211 < 3i) {
                    let _e213 = k;
                    let _e214 = j;
                    kk = (_e213 - f32(_e214));
                    let _e217 = f_1;
                    let _e218 = j;
                    ff = (_e217 + f32(_e218));
                    let _e221 = ci;
                    let _e222 = kk;
                    let _e225 = fl;
                    param_7 = vec2<f32>(_e221, (((_e222 * 1.37f) + 11f) + _e225));
                    let _e228 = scHash((&param_7));
                    h1_ = _e228;
                    let _e229 = ci;
                    let _e231 = fl;
                    let _e233 = kk;
                    param_8 = vec2<f32>(((_e229 + 27f) + _e231), (_e233 * 0.73f));
                    let _e236 = scHash((&param_8));
                    h2_ = _e236;
                    let _e237 = ci;
                    let _e240 = fl;
                    let _e242 = kk;
                    param_9 = vec2<f32>((((_e237 * 0.31f) + 41f) + _e240), _e242);
                    let _e244 = scHash((&param_9));
                    h3_ = _e244;
                    let _e245 = ci;
                    let _e247 = h1_;
                    let _e251 = h3_;
                    let _e254 = age;
                    let _e257 = cw;
                    sx = ((((_e245 + 0.5f) + (0.3f * (_e247 - 0.5f))) + ((0.8f * (_e251 - 0.5f)) * _e254)) * _e257);
                    let _e259 = px;
                    let _e260 = sx;
                    dx = (_e259 - _e260);
                    let _e262 = kk;
                    let _e263 = ph;
                    let _e265 = period;
                    emitT = ((_e262 - _e263) * _e265);
                    let _e268 = uniforms.density;
                    let _e269 = sx;
                    let _e270 = fl;
                    let _e274 = uniforms.ratio;
                    param_10 = ((_e269 - (0.37f * _e270)) / _e274);
                    let _e276 = scIgnite((&param_10));
                    let _e277 = emitT;
                    param_11 = _e277;
                    param_12 = _e276;
                    let _e278 = scEmit((&param_11), (&param_12));
                    let _e281 = h2_;
                    let _e283 = h1_;
                    on = step((1f - (_e268 * _e278)), (((_e281 * 0.998f) + (0.001f * _e283)) + 0.001f));
                    let _e288 = ff;
                    let _e289 = period;
                    dt = (_e288 * _e289);
                    let _e291 = dt;
                    let _e292 = v;
                    dy = (_e291 * _e292);
                    let _e294 = h3_;
                    w = (0.0008f + (0.0005f * _e294));
                    let _e297 = dt;
                    let _e299 = shutter;
                    let _e302 = ff;
                    tail = (exp((-(_e297) / _e299)) * (1f - smoothstep(2.2f, 3f, _e302)));
                    let _e306 = win;
                    let _e307 = on;
                    let _e309 = h1_;
                    let _e311 = h1_;
                    let _e314 = h1_;
                    let _e319 = age;
                    let _e321 = h1_;
                    b = (((_e306 * _e307) * ((0.4f + ((0.6f * _e309) * _e311)) + (1.5f * step(0.93f, _e314)))) * (0.7f + (0.3f * sin(((_e319 * 70f) + (_e321 * 40f))))));
                    let _e328 = b;
                    let _e329 = dx;
                    let _e331 = dx;
                    let _e333 = w;
                    let _e334 = w;
                    let _e338 = tail;
                    let _e340 = dx;
                    let _e341 = dx;
                    let _e343 = dy;
                    let _e344 = dy;
                    let _e348 = w;
                    let _e350 = w;
                    let _e357 = sparks;
                    sparks = (_e357 + (_e328 * ((exp(((-(_e329) * _e331) / (_e333 * _e334))) * _e338) + (2.5f * exp((-(((_e340 * _e341) + (_e343 * _e344))) / ((4f * _e348) * _e350)))))));
                    let _e359 = b;
                    let _e360 = dx;
                    let _e362 = dx;
                    let _e367 = tail;
                    let _e369 = glow;
                    glow = (_e369 + ((_e359 * exp(((-(_e360) * _e362) / 0.000008f))) * _e367));
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e371 = j;
                    j = (_e371 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e373 = l;
            l = (_e373 + 1i);
        }
    }
    let _e375 = age;
    cool = smoothstep(0f, 0.2f, _e375);
    let _e377 = cool;
    let _e380 = sparks;
    sparks = (_e380 * (1f - (0.35f * _e377)));
    let _e382 = te_1;
    param_13 = _e382;
    let _e383 = ign_1;
    param_14 = _e383;
    let _e384 = scEmit((&param_13), (&param_14));
    curtain = _e384;
    let _e385 = te_1;
    let _e386 = ign_1;
    passed = clamp((((_e385 - _e386) - 0.1f) / 0.36f), 0f, 1f);
    let _e391 = (*uv_2);
    let _e393 = uniforms.ratio;
    nq = (_e391 * vec2<f32>(_e393, 1f));
    let _e396 = nq;
    param_15 = (_e396 * vec2<f32>(28f, 3f));
    let _e398 = scNoise((&param_15));
    let _e400 = nq;
    param_16 = (_e400 * vec2<f32>(7f, 5f));
    let _e402 = scNoise((&param_16));
    n = ((0.6f * _e398) + (0.4f * _e402));
    let _e405 = passed;
    let _e408 = n;
    m = smoothstep(0f, 0.25f, (((1.5f * _e405) - 0.25f) + (0.4f * (_e408 - 0.5f))));
    let _e413 = (*uv_2);
    param_17 = _e413;
    let _e414 = getFromColor((&param_17));
    ca = _e414;
    let _e415 = (*uv_2);
    param_18 = _e415;
    let _e416 = getToColor((&param_18));
    cb = _e416;
    let _e417 = ca;
    let _e420 = ca[3u];
    let _e421 = (_e417.xyz * _e420);
    let _e423 = ca[3u];
    let _e428 = cb;
    let _e431 = cb[3u];
    let _e432 = (_e428.xyz * _e431);
    let _e434 = cb[3u];
    let _e439 = m;
    bg = mix(vec4<f32>(_e421.x, _e421.y, _e421.z, _e423), vec4<f32>(_e432.x, _e432.y, _e432.z, _e434), vec4(_e439));
    let _e443 = uniforms.hotColor;
    let _e447 = uniforms.hotColor[3u];
    let _e448 = (_e443.xyz * _e447);
    let _e451 = uniforms.hotColor[3u];
    hot = vec4<f32>(_e448.x, _e448.y, _e448.z, _e451);
    let _e457 = uniforms.coolColor;
    let _e461 = uniforms.coolColor[3u];
    let _e462 = (_e457.xyz * _e461);
    let _e465 = uniforms.coolColor[3u];
    warm = vec4<f32>(_e462.x, _e462.y, _e462.z, _e465);
    let _e470 = t;
    let _e471 = ign_1;
    fr = ((_e470 - _e471) / 0.008f);
    let _e474 = fr;
    let _e476 = fr;
    let _e479 = t;
    front = (exp((-(_e474) * _e476)) * smoothstep(0f, 0.03f, _e479));
    let _e483 = (*uv_2)[1u];
    fy = ((1f - _e483) / 0.004f);
    let _e486 = t;
    param_19 = _e486;
    let _e487 = ign_1;
    param_20 = _e487;
    let _e488 = scEmit((&param_19), (&param_20));
    burning = _e488;
    let _e489 = burning;
    let _e491 = front;
    let _e494 = fy;
    let _e496 = fy;
    let _e500 = burning;
    let _e502 = front;
    let _e506 = (*uv_2)[1u];
    fuse = ((((0.8f * _e489) + (1.5f * _e491)) * exp((-(_e494) * _e496))) + (((0.22f * _e500) + (0.5f * _e502)) * exp((-((1f - _e506)) * 9f))));
    let _e513 = sparks;
    let _e515 = hot;
    let _e516 = warm;
    let _e517 = cool;
    let _e521 = glow;
    let _e523 = curtain;
    let _e526 = warm;
    let _e529 = fuse;
    let _e530 = hot;
    light = clamp((((mix(_e515, _e516, vec4(_e517)) * min(_e513, 1f)) + (_e526 * ((0.25f * _e521) + (0.1f * _e523)))) + (_e530 * _e529)), vec4(0f), vec4(1f));
    let _e536 = bg;
    let _e538 = curtain;
    prem = (_e536.xyz * (1f - (0.3f * _e538)));
    let _e542 = prem;
    let _e545 = light;
    prem = (vec3(1f) - ((vec3(1f) - _e542) * (vec3(1f) - _e545.xyz)));
    let _e553 = bg[3u];
    let _e555 = light[3u];
    let _e557 = bg[3u];
    alpha = (_e553 + (_e555 * (1f - _e557)));
    let _e561 = alpha;
    if (_e561 > 0f) {
        let _e563 = prem;
        let _e564 = alpha;
        local = min((_e563 / vec3(_e564)), vec3(1f));
    } else {
        local = vec3<f32>(0f, 0f, 0f);
    }
    let _e569 = local;
    let _e570 = alpha;
    return vec4<f32>(_e569.x, _e569.y, _e569.z, _e570);
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.density = params.density;
    uniforms.streak = params.streak;
    uniforms.hotColor = params.hot_color;
    uniforms.coolColor = params.cool_color;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
