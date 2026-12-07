// Adapted from gl-transitions@3.7.0 (LaserClean)
struct Params {
    strokes: f32,
    sputter: f32,
    beam_color: vec4<f32>,
    heat_color: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    strokes: f32,
    sputter: f32,
    beamColor: vec4<f32>,
    heatColor: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn lcHash(p: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e82 = (*p);
    p3_ = fract((_e82.xyx * 0.1031f));
    let _e86 = p3_;
    let _e87 = p3_;
    let _e92 = p3_;
    p3_ = (_e92 + vec3(dot(_e86, (_e87.yzx + vec3(33.33f)))));
    let _e96 = p3_[0u];
    let _e98 = p3_[1u];
    let _e101 = p3_[2u];
    return fract(((_e96 + _e98) * _e101));
}

fn lcSparks(rel: ptr<function, vec2<f32>>, hw: ptr<function, f32>, slot: ptr<function, f32>, amount: ptr<function, f32>) -> f32 {
    var g: vec2<f32>;
    var shift: f32;
    var param: vec2<f32>;
    var id: vec2<f32>;
    var seed: vec2<f32>;
    var c: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var pc: vec2<f32>;
    var pos: vec2<f32>;
    var d: vec2<f32>;
    var r: f32;
    var param_3: vec2<f32>;
    var l: f32;
    var param_4: vec2<f32>;
    var t: f32;
    var dist: f32;
    var on: f32;
    var param_5: vec2<f32>;

    let _e103 = (*rel);
    g = (_e103 / vec2(0.06f));
    let _e107 = g[1u];
    let _e109 = (*slot);
    param = vec2<f32>(floor(_e107), (_e109 + 5.1f));
    let _e112 = lcHash((&param));
    shift = _e112;
    let _e113 = shift;
    let _e115 = g[0u];
    g[0u] = (_e115 + _e113);
    let _e118 = g;
    id = floor(_e118);
    let _e120 = id;
    let _e121 = (*slot);
    seed = (_e120 + (vec2<f32>(7.31f, 3.17f) * _e121));
    let _e124 = seed;
    param_1 = (_e124 + vec2(11.3f));
    let _e127 = lcHash((&param_1));
    let _e128 = seed;
    param_2 = (_e128 + vec2(23.9f));
    let _e131 = lcHash((&param_2));
    c = (vec2(0.32f) + (vec2<f32>(_e127, _e131) * 0.36f));
    let _e136 = g;
    let _e137 = id;
    let _e139 = c;
    pc = ((_e136 - _e137) - _e139);
    let _e141 = id;
    let _e142 = c;
    let _e144 = shift;
    pos = (((_e141 + _e142) - vec2<f32>(_e144, 0f)) * 0.06f);
    let _e149 = pos[0u];
    let _e151 = pos[1u];
    let _e154 = pos[1u];
    let _e156 = (*hw);
    d = normalize((vec2<f32>(_e149, (sign(_e151) * max((abs(_e154) - _e156), 0f))) + vec2(0.0001f)));
    let _e164 = seed;
    param_3 = (_e164 + vec2(41.7f));
    let _e167 = lcHash((&param_3));
    r = (0.9f * (_e167 - 0.5f));
    let _e171 = d[0u];
    let _e172 = r;
    let _e176 = d[1u];
    let _e177 = r;
    let _e182 = d[0u];
    let _e183 = r;
    let _e187 = d[1u];
    let _e188 = r;
    d = vec2<f32>(((_e171 * cos(_e172)) - (_e176 * sin(_e177))), ((_e182 * sin(_e183)) + (_e187 * cos(_e188))));
    let _e193 = seed;
    param_4 = (_e193 + vec2(57.1f));
    let _e196 = lcHash((&param_4));
    l = (0.06f + (0.19f * _e196));
    let _e199 = pc;
    let _e200 = d;
    let _e202 = l;
    let _e204 = l;
    t = clamp(dot(_e199, _e200), -(_e202), _e204);
    let _e206 = pc;
    let _e207 = d;
    let _e208 = t;
    dist = length((_e206 - (_e207 * _e208)));
    let _e212 = (*amount);
    let _e214 = seed;
    param_5 = _e214;
    let _e215 = lcHash((&param_5));
    on = step((1f - _e212), _e215);
    let _e217 = on;
    let _e218 = dist;
    let _e224 = t;
    let _e225 = l;
    let _e228 = l;
    return ((_e217 * min(1f, (1.8f * (1f - smoothstep(0.02f, 0.07f, _e218))))) * (0.5f + ((0.5f * (_e224 + _e225)) / (2f * _e228))));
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

fn lcPass(k: ptr<function, f32>, s: ptr<function, f32>, len: ptr<function, f32>, n: ptr<function, f32>) -> f32 {
    var f: f32;

    let _e85 = (*s);
    let _e87 = (*len);
    f = ((_e85 + 0.15f) / (_e87 + 0.3f));
    let _e90 = (*k);
    if ((_e90 - (floor((_e90 / 2f)) * 2f)) > 0.5f) {
        let _e96 = f;
        f = (1f - _e96);
    }
    let _e98 = (*k);
    let _e99 = f;
    let _e102 = (*n);
    return (((_e98 + _e99) * 0.93f) / _e102);
}

fn lcNoise(x: ptr<function, f32>) -> f32 {
    var i: f32;
    var f_1: f32;
    var param_6: vec2<f32>;
    var param_7: vec2<f32>;

    let _e85 = (*x);
    i = floor(_e85);
    let _e87 = (*x);
    let _e88 = i;
    f_1 = (_e87 - _e88);
    let _e90 = f_1;
    let _e91 = f_1;
    let _e93 = f_1;
    f_1 = ((_e90 * _e91) * (3f - (2f * _e93)));
    let _e97 = i;
    param_6 = vec2<f32>(_e97, 3.7f);
    let _e99 = lcHash((&param_6));
    let _e100 = i;
    param_7 = vec2<f32>((_e100 + 1f), 3.7f);
    let _e103 = lcHash((&param_7));
    let _e104 = f_1;
    return mix(_e99, _e103, _e104);
}

fn lcCenter(k_1: ptr<function, f32>, s_1: ptr<function, f32>, n_1: ptr<function, f32>) -> f32 {
    var param_8: f32;

    let _e84 = (*k_1);
    let _e86 = (*n_1);
    let _e88 = (*n_1);
    let _e90 = (*s_1);
    let _e92 = (*k_1);
    let _e98 = (*n_1);
    let _e100 = (*s_1);
    let _e102 = (*k_1);
    param_8 = ((_e100 * 9f) + (_e102 * 17f));
    let _e105 = lcNoise((&param_8));
    return ((((_e84 + 0.5f) / _e86) + ((0.05f / _e88) * sin(((_e90 * 4f) + (_e92 * 2.3f))))) + ((0.04f / _e98) * (_e105 - 0.5f)));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var n_2: f32;
    var tall: bool;
    var len_1: f32;
    var local: f32;
    var a: vec2<f32>;
    var local_1: vec2<f32>;
    var s_2: f32;
    var q: f32;
    var k0_: f32;
    var hw_1: f32;
    var tc: f32;
    var j: i32;
    var k_2: f32;
    var w: f32;
    var param_9: f32;
    var param_10: f32;
    var param_11: f32;
    var param_12: f32;
    var param_13: f32;
    var param_14: f32;
    var param_15: f32;
    var param_16: f32;
    var param_17: f32;
    var age: f32;
    var clean: f32;
    var col: vec4<f32>;
    var param_18: vec2<f32>;
    var param_19: vec2<f32>;
    var fade: f32;
    var slot_1: f32;
    var flick: f32;
    var param_20: vec2<f32>;
    var ahead: f32;
    var since: f32;
    var heat: f32;
    var hot: vec3<f32>;
    var kc: f32;
    var lt: f32;
    var sb: f32;
    var lit: f32;
    var rel_1: vec2<f32>;
    var param_21: f32;
    var param_22: f32;
    var param_23: f32;
    var du: f32;
    var dv: f32;
    var band: f32;
    var dseg: f32;
    var bloom: f32;
    var rowFlick: f32;
    var param_24: vec2<f32>;
    var glow: f32;
    var spray: f32;
    var spark: f32;
    var param_25: vec2<f32>;
    var param_26: f32;
    var param_27: f32;
    var param_28: f32;
    var grit: f32;
    var param_29: vec2<f32>;
    var light: f32;
    var sparkColor: vec4<f32>;
    var phi_468_: bool;

    let _e144 = uniforms.strokes;
    n_2 = floor((_e144 + 0.5f));
    let _e148 = uniforms.ratio;
    tall = (_e148 < 1f);
    let _e150 = tall;
    if _e150 {
        let _e152 = uniforms.ratio;
        local = (1f / _e152);
    } else {
        let _e155 = uniforms.ratio;
        local = _e155;
    }
    let _e156 = local;
    len_1 = _e156;
    let _e157 = tall;
    if _e157 {
        let _e159 = (*uv_2)[1u];
        let _e162 = uniforms.ratio;
        let _e165 = (*uv_2)[0u];
        local_1 = vec2<f32>(((1f - _e159) / _e162), _e165);
    } else {
        let _e168 = (*uv_2)[0u];
        let _e170 = uniforms.ratio;
        let _e173 = (*uv_2)[1u];
        local_1 = vec2<f32>((_e168 * _e170), (1f - _e173));
    }
    let _e176 = local_1;
    a = _e176;
    let _e178 = a[0u];
    s_2 = _e178;
    let _e180 = a[1u];
    q = _e180;
    let _e181 = q;
    let _e182 = n_2;
    k0_ = floor((_e181 * _e182));
    let _e185 = n_2;
    hw_1 = (0.62f / _e185);
    tc = 9f;
    j = -1i;
    loop {
        let _e187 = j;
        if (_e187 <= 1i) {
            let _e189 = k0_;
            let _e190 = j;
            k_2 = (_e189 + f32(_e190));
            let _e193 = k_2;
            let _e194 = (_e193 < 0f);
            phi_468_ = _e194;
            if !(_e194) {
                let _e196 = k_2;
                let _e197 = n_2;
                phi_468_ = (_e196 > (_e197 - 1f));
            }
            let _e201 = phi_468_;
            if _e201 {
                continue;
            }
            let _e202 = hw_1;
            let _e203 = s_2;
            let _e205 = k_2;
            param_9 = ((_e203 * 60f) + (_e205 * 5f));
            let _e208 = lcNoise((&param_9));
            w = (_e202 + (0.012f * (_e208 - 0.5f)));
            let _e212 = q;
            let _e213 = k_2;
            param_10 = _e213;
            let _e214 = s_2;
            param_11 = _e214;
            let _e215 = n_2;
            param_12 = _e215;
            let _e216 = lcCenter((&param_10), (&param_11), (&param_12));
            let _e219 = w;
            if (abs((_e212 - _e216)) < _e219) {
                let _e221 = tc;
                let _e222 = k_2;
                param_13 = _e222;
                let _e223 = s_2;
                param_14 = _e223;
                let _e224 = len_1;
                param_15 = _e224;
                let _e225 = n_2;
                param_16 = _e225;
                let _e226 = lcPass((&param_13), (&param_14), (&param_15), (&param_16));
                tc = min(_e221, _e226);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e228 = j;
            j = (_e228 + 1i);
        }
    }
    let _e230 = q;
    param_17 = (_e230 * 90f);
    let _e232 = lcNoise((&param_17));
    let _e235 = tc;
    tc = (_e235 + (0.0025f * (_e232 - 0.5f)));
    let _e238 = uniforms.progress;
    let _e239 = tc;
    age = (_e238 - _e239);
    let _e241 = age;
    clean = smoothstep(0f, 0.004f, _e241);
    let _e243 = (*uv_2);
    param_18 = _e243;
    let _e244 = getFromColor((&param_18));
    let _e245 = (*uv_2);
    param_19 = _e245;
    let _e246 = getToColor((&param_19));
    let _e247 = clean;
    col = mix(_e244, _e246, vec4(_e247));
    let _e251 = uniforms.progress;
    let _e254 = uniforms.progress;
    fade = (smoothstep(0f, 0.03f, _e251) * (1f - smoothstep(0.91f, 1f, _e254)));
    let _e259 = uniforms.progress;
    slot_1 = floor((_e259 * 240f));
    let _e262 = slot_1;
    param_20 = vec2<f32>(_e262, 1.9f);
    let _e264 = lcHash((&param_20));
    flick = (0.8f + (0.2f * _e264));
    let _e267 = age;
    let _e269 = clean;
    let _e272 = fade;
    ahead = ((smoothstep(-0.01f, 0f, _e267) * (1f - _e269)) * _e272);
    let _e274 = ahead;
    let _e277 = col;
    let _e279 = (_e277.xyz * (1f - (0.7f * _e274)));
    col[0u] = _e279.x;
    col[1u] = _e279.y;
    col[2u] = _e279.z;
    let _e286 = age;
    since = max(_e286, 0f);
    let _e288 = clean;
    let _e289 = since;
    let _e294 = fade;
    heat = ((_e288 * exp((-(_e289) * 28f))) * _e294);
    let _e297 = uniforms.heatColor;
    let _e299 = since;
    hot = mix(_e297.xyz, vec3<f32>(1f, 1f, 1f), vec3(exp((-(_e299) * 400f))));
    let _e305 = col;
    let _e307 = col;
    let _e310 = hot;
    let _e312 = heat;
    let _e316 = uniforms.heatColor[3u];
    let _e319 = col[3u];
    let _e322 = mix(_e305.xyz, ((_e307.xyz * 0.35f) + _e310), vec3((((0.85f * _e312) * _e316) * _e319)));
    col[0u] = _e322.x;
    col[1u] = _e322.y;
    col[2u] = _e322.z;
    let _e330 = uniforms.progress;
    let _e331 = n_2;
    let _e335 = n_2;
    kc = clamp(floor(((_e330 * _e331) / 0.93f)), 0f, (_e335 - 1f));
    let _e339 = uniforms.progress;
    let _e340 = n_2;
    let _e343 = kc;
    lt = clamp((((_e339 * _e340) / 0.93f) - _e343), 0f, 1f);
    let _e346 = kc;
    if ((_e346 - (floor((_e346 / 2f)) * 2f)) > 0.5f) {
        let _e352 = lt;
        lt = (1f - _e352);
    }
    let _e354 = lt;
    let _e355 = len_1;
    sb = (-0.15f + (_e354 * (_e355 + 0.3f)));
    let _e359 = fade;
    let _e360 = sb;
    let _e363 = len_1;
    let _e365 = len_1;
    let _e367 = sb;
    lit = ((_e359 * smoothstep(-0.15f, -0.02f, _e360)) * (1f - smoothstep((_e363 + 0.02f), (_e365 + 0.15f), _e367)));
    let _e371 = s_2;
    let _e372 = sb;
    let _e374 = q;
    let _e375 = kc;
    param_21 = _e375;
    let _e376 = sb;
    param_22 = _e376;
    let _e377 = n_2;
    param_23 = _e377;
    let _e378 = lcCenter((&param_21), (&param_22), (&param_23));
    rel_1 = vec2<f32>((_e371 - _e372), (_e374 - _e378));
    let _e382 = rel_1[0u];
    du = abs(_e382);
    let _e385 = rel_1[1u];
    let _e387 = hw_1;
    dv = max((abs(_e385) - _e387), 0f);
    let _e390 = dv;
    band = (1f - smoothstep(0f, 0.01f, _e390));
    let _e393 = du;
    let _e394 = dv;
    dseg = length(vec2<f32>(_e393, _e394));
    let _e397 = dseg;
    let _e401 = flick;
    let _e403 = lit;
    bloom = ((exp((-(_e397) / 0.16f)) * _e401) * _e403);
    let _e405 = bloom;
    let _e407 = uniforms.beamColor;
    let _e412 = uniforms.beamColor[3u];
    let _e416 = col;
    let _e418 = (_e416.xyz * (vec3(1f) + ((_e407.xyz * _e405) * _e412)));
    col[0u] = _e418.x;
    col[1u] = _e418.y;
    col[2u] = _e418.z;
    let _e425 = q;
    let _e428 = slot_1;
    param_24 = vec2<f32>(floor((_e425 * 120f)), _e428);
    let _e430 = lcHash((&param_24));
    rowFlick = (0.7f + (0.3f * _e430));
    let _e433 = band;
    let _e434 = du;
    let _e438 = rowFlick;
    let _e440 = du;
    let _e447 = dseg;
    let _e452 = flick;
    glow = ((_e433 * ((exp((-(_e434) / 0.004f)) * _e438) + (0.45f * exp((-(_e440) / 0.02f))))) + ((0.35f * exp((-(_e447) / 0.05f))) * _e452));
    let _e455 = dseg;
    spray = exp((-(_e455) / 0.08f));
    let _e460 = uniforms.sputter;
    let _e462 = rel_1;
    param_25 = _e462;
    let _e463 = hw_1;
    param_26 = _e463;
    let _e464 = slot_1;
    param_27 = _e464;
    param_28 = (0.7f * _e460);
    let _e465 = lcSparks((&param_25), (&param_26), (&param_27), (&param_28));
    let _e466 = spray;
    let _e468 = lit;
    spark = ((_e465 * _e466) * _e468);
    let _e471 = uniforms.sputter;
    let _e474 = s_2;
    let _e475 = q;
    let _e479 = slot_1;
    param_29 = (floor((vec2<f32>(_e474, _e475) * 220f)) + vec2((_e479 * 7.31f)));
    let _e483 = lcHash((&param_29));
    let _e485 = du;
    let _e490 = band;
    grit = ((step((1f - (0.15f * _e471)), _e483) * exp((-(_e485) / 0.03f))) * _e490);
    let _e492 = glow;
    let _e493 = grit;
    let _e495 = lit;
    light = min(((_e492 + _e493) * _e495), 1f);
    let _e499 = uniforms.beamColor;
    let _e501 = uniforms.heatColor;
    sparkColor = mix(_e499, _e501, vec4(0.75f));
    let _e504 = light;
    let _e506 = uniforms.beamColor;
    let _e511 = uniforms.beamColor[3u];
    let _e513 = spark;
    let _e514 = sparkColor;
    let _e520 = sparkColor[3u];
    let _e523 = col;
    let _e525 = (_e523.xyz + (((_e506.xyz * _e504) * _e511) + ((mix(_e514.xyz, vec3<f32>(1f, 1f, 1f), vec3(0.3f)) * _e513) * _e520)));
    col[0u] = _e525.x;
    col[1u] = _e525.y;
    col[2u] = _e525.z;
    let _e533 = col[3u];
    let _e534 = light;
    let _e537 = uniforms.beamColor[3u];
    let _e539 = spark;
    let _e541 = sparkColor[3u];
    col[3u] = max(_e533, min(((_e534 * _e537) + (_e539 * _e541)), 1f));
    let _e547 = col;
    return _e547;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.strokes = params.strokes;
    uniforms.sputter = params.sputter;
    uniforms.beamColor = params.beam_color;
    uniforms.heatColor = params.heat_color;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
