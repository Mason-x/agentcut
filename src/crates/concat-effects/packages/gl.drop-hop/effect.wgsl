// Adapted from gl-transitions@3.7.0 (DropHop)
struct Params {
    steps: f32,
    gloss: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    steps: f32,
    gloss: f32,
}

var<private> uniforms: GlUniforms;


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

fn mirrored(v: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e63 = (*v);
    return (vec2(1f) - abs((vec2(1f) - abs(_e63))));
}

fn sdBox(p: ptr<function, vec2<f32>>, h: ptr<function, vec2<f32>>, r: ptr<function, f32>) -> f32 {
    var q: vec2<f32>;

    let _e66 = (*p);
    let _e68 = (*h);
    let _e70 = (*r);
    q = ((abs(_e66) - _e68) + vec2(_e70));
    let _e73 = q;
    let _e78 = q[0u];
    let _e80 = q[1u];
    let _e84 = (*r);
    return ((length(max(_e73, vec2(0f))) + min(max(_e78, _e80), 0f)) - _e84);
}

fn spot(k: ptr<function, f32>, rr: ptr<function, f32>, r0_: ptr<function, f32>) -> vec2<f32> {
    var c: vec2<f32>;
    var xmax: f32;
    var local: vec2<f32>;

    let _e68 = (*rr);
    let _e70 = (*k);
    let _e75 = (*k);
    let _e81 = (*k);
    c = (vec2<f32>(((0.3f * _e68) * cos(((2.2f * _e70) + 0.6f))), (0.16f * sin(((2.2f * _e75) + 0.6f)))) * (1f - (0.1f * _e81)));
    let _e86 = uniforms.ratio;
    let _e88 = (*r0_);
    let _e90 = (*k);
    xmax = max(((0.5f * _e86) - ((1.3f * _e88) * pow(0.65f, _e90))), 0f);
    let _e95 = (*k);
    if (_e95 < 0.5f) {
        local = vec2<f32>(0f, 0f);
    } else {
        let _e98 = c[0u];
        let _e99 = xmax;
        let _e101 = xmax;
        let _e104 = c[1u];
        local = vec2<f32>(clamp(_e98, -(_e99), _e101), _e104);
    }
    let _e106 = local;
    return _e106;
}

fn stageEnd(k_1: ptr<function, f32>, n: ptr<function, f32>) -> f32 {
    let _e64 = (*k_1);
    let _e65 = (*n);
    return (0.94f * (1f - pow(max((1f - (_e64 / _e65)), 0f), 1.4f)));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var n_1: f32;
    var frame: vec2<f32>;
    var p_1: vec2<f32>;
    var aa: f32;
    var rr_1: f32;
    var r0_1: f32;
    var s: f32;
    var rnd: f32;
    var hgt: f32;
    var fade: f32;
    var c_1: vec2<f32>;
    var ripple: vec2<f32>;
    var glint: f32;
    var i: i32;
    var k_2: f32;
    var t0_: f32;
    var param: f32;
    var param_1: f32;
    var t1_: f32;
    var param_2: f32;
    var param_3: f32;
    var t: f32;
    var last: bool;
    var s0_: f32;
    var s1_: f32;
    var c0_: vec2<f32>;
    var param_4: f32;
    var param_5: f32;
    var param_6: f32;
    var c1_: vec2<f32>;
    var param_7: f32;
    var param_8: f32;
    var param_9: f32;
    var drain: f32;
    var v_1: f32;
    var dip: f32;
    var melt: f32;
    var h_1: f32;
    var age: f32;
    var d: f32;
    var amp: f32;
    var env: f32;
    var hb: vec2<f32>;
    var cr: f32;
    var lp: vec2<f32>;
    var sd: f32;
    var param_10: vec2<f32>;
    var param_11: vec2<f32>;
    var param_12: f32;
    var inside: f32;
    var pool: vec4<f32>;
    var param_13: vec2<f32>;
    var param_14: vec2<f32>;
    var sp: vec2<f32>;
    var ssd: f32;
    var param_15: vec2<f32>;
    var param_16: vec2<f32>;
    var param_17: f32;
    var soft: f32;
    var col: vec4<f32>;
    var param_18: vec2<f32>;
    var rim: f32;
    var h_2: f32;
    var edge: f32;
    var lit: f32;
    var hp: vec2<f32>;

    let _e130 = uniforms.steps;
    n_1 = floor(clamp(_e130, 2f, 5f));
    let _e134 = uniforms.ratio;
    frame = (vec2<f32>(_e134, 1f) * 0.5f);
    let _e137 = (*uv_2);
    let _e141 = uniforms.ratio;
    p_1 = ((_e137 - vec2(0.5f)) * vec2<f32>(_e141, 1f));
    aa = 0.0075f;
    let _e145 = uniforms.ratio;
    rr_1 = min(_e145, 1f);
    let _e147 = rr_1;
    r0_1 = (0.45f * _e147);
    s = 1f;
    rnd = 0f;
    hgt = 0f;
    fade = 0f;
    c_1 = vec2<f32>(0f, 0f);
    ripple = vec2<f32>(0f, 0f);
    glint = 0f;
    i = 0i;
    loop {
        let _e149 = i;
        if (_e149 < 5i) {
            let _e151 = i;
            k_2 = f32(_e151);
            let _e153 = k_2;
            let _e154 = n_1;
            if (_e153 >= _e154) {
                break;
            }
            let _e156 = k_2;
            param = _e156;
            let _e157 = n_1;
            param_1 = _e157;
            let _e158 = stageEnd((&param), (&param_1));
            t0_ = _e158;
            let _e159 = k_2;
            param_2 = (_e159 + 1f);
            let _e161 = n_1;
            param_3 = _e161;
            let _e162 = stageEnd((&param_2), (&param_3));
            t1_ = _e162;
            let _e164 = uniforms.progress;
            let _e165 = t0_;
            let _e167 = t1_;
            let _e168 = t0_;
            t = clamp(((_e164 - _e165) / (_e167 - _e168)), 0f, 1f);
            let _e172 = k_2;
            let _e174 = n_1;
            last = ((_e172 + 1f) >= _e174);
            let _e176 = k_2;
            s0_ = pow(0.65f, _e176);
            let _e178 = s0_;
            s1_ = (_e178 * 0.65f);
            let _e180 = k_2;
            param_4 = _e180;
            let _e181 = rr_1;
            param_5 = _e181;
            let _e182 = r0_1;
            param_6 = _e182;
            let _e183 = spot((&param_4), (&param_5), (&param_6));
            c0_ = _e183;
            let _e184 = k_2;
            param_7 = (_e184 + 1f);
            let _e186 = rr_1;
            param_8 = _e186;
            let _e187 = r0_1;
            param_9 = _e187;
            let _e188 = spot((&param_7), (&param_8), (&param_9));
            c1_ = _e188;
            let _e189 = i;
            let _e192 = t;
            drain = smoothstep(select(0.15f, 0.36f, (_e189 == 0i)), 0.58f, _e192);
            let _e194 = t;
            v_1 = smoothstep(0.55f, 1f, _e194);
            let _e197 = uniforms.progress;
            let _e198 = t0_;
            if (_e197 >= _e198) {
                let _e200 = t;
                dip = (1f - (0.3f * sin((3.1415927f * clamp(((_e200 - 0.35f) / 0.25f), 0f, 1f)))));
                let _e208 = last;
                if _e208 {
                    let _e209 = t;
                    melt = smoothstep(0.3f, 0.9f, _e209);
                    let _e211 = s0_;
                    let _e212 = melt;
                    let _e216 = dip;
                    let _e217 = melt;
                    s = ((_e211 * (1f + (0.35f * _e212))) * mix(_e216, 1f, _e217));
                    let _e220 = melt;
                    fade = _e220;
                    hgt = 0f;
                    let _e221 = c0_;
                    c_1 = _e221;
                } else {
                    let _e222 = v_1;
                    h_1 = sin((3.1415927f * _e222));
                    let _e225 = s0_;
                    let _e226 = s1_;
                    let _e227 = drain;
                    let _e228 = drain;
                    let _e231 = dip;
                    let _e233 = h_1;
                    s = ((mix(_e225, _e226, (_e227 * _e228)) * _e231) * (1f + (0.3f * _e233)));
                    let _e237 = h_1;
                    let _e238 = s1_;
                    hgt = ((_e237 * _e238) * 2f);
                    let _e241 = c0_;
                    let _e242 = c1_;
                    let _e243 = v_1;
                    c_1 = mix(_e241, _e242, vec2(_e243));
                }
                let _e246 = i;
                if (_e246 == 0i) {
                    let _e248 = t;
                    rnd = smoothstep(0f, 0.4f, _e248);
                }
            }
            let _e251 = uniforms.progress;
            let _e252 = t0_;
            let _e253 = t1_;
            let _e254 = last;
            age = (_e251 - mix(_e252, _e253, select(0.5f, 0.6f, _e254)));
            let _e258 = p_1;
            let _e259 = c0_;
            let _e262 = s0_;
            let _e263 = r0_1;
            let _e266 = age;
            d = (length((_e258 - _e259)) - (((_e262 * _e263) * 0.9f) + (_e266 * 0.9f)));
            let _e270 = s0_;
            let _e273 = age;
            let _e276 = age;
            let _e282 = uniforms.progress;
            amp = ((((0.03f * sqrt(_e270)) * smoothstep(0f, 0.03f, _e273)) * exp((-(_e276) * 4f))) * min(1f, (8f * (1f - _e282))));
            let _e287 = d;
            let _e289 = d;
            env = exp(((-(_e287) * _e289) / 0.003f));
            let _e293 = p_1;
            let _e294 = c0_;
            let _e299 = amp;
            let _e301 = env;
            let _e303 = d;
            let _e307 = ripple;
            ripple = (_e307 + (((normalize(((_e293 - _e294) + vec2(0.00001f))) * _e299) * _e301) * sin((_e303 * 60f))));
            let _e309 = amp;
            let _e311 = env;
            let _e313 = d;
            let _e317 = glint;
            glint = (_e317 + (((_e309 * 12f) * _e311) * cos((_e313 * 60f))));
            continue;
        } else {
            break;
        }
        continuing {
            let _e319 = i;
            i = (_e319 + 1i);
        }
    }
    let _e321 = s;
    let _e322 = frame;
    let _e323 = aa;
    let _e327 = r0_1;
    let _e329 = rnd;
    let _e333 = aa;
    hb = ((mix((_e322 + vec2((3f * _e323))), vec2(_e327), vec2(_e329)) * _e321) - vec2((2f * _e333)));
    let _e337 = rnd;
    let _e339 = hb[0u];
    let _e341 = hb[1u];
    cr = (_e337 * min(_e339, _e341));
    let _e344 = p_1;
    let _e345 = c_1;
    lp = (_e344 - _e345);
    let _e347 = lp;
    param_10 = _e347;
    let _e348 = hb;
    param_11 = _e348;
    let _e349 = cr;
    param_12 = _e349;
    let _e350 = sdBox((&param_10), (&param_11), (&param_12));
    sd = _e350;
    let _e351 = aa;
    let _e352 = aa;
    let _e354 = sd;
    let _e356 = fade;
    inside = (smoothstep(_e351, -(_e352), _e354) * (1f - _e356));
    let _e359 = (*uv_2);
    let _e360 = ripple;
    let _e362 = uniforms.gloss;
    let _e365 = uniforms.ratio;
    param_13 = (_e359 + ((_e360 * _e362) / vec2<f32>(_e365, 1f)));
    let _e369 = mirrored((&param_13));
    param_14 = _e369;
    let _e370 = getToColor((&param_14));
    pool = _e370;
    let _e371 = glint;
    let _e373 = uniforms.gloss;
    let _e376 = pool;
    let _e378 = (_e376.xyz * (1f + (_e371 * _e373)));
    pool[0u] = _e378.x;
    pool[1u] = _e378.y;
    pool[2u] = _e378.z;
    let _e385 = lp;
    let _e386 = hgt;
    let _e387 = s;
    let _e389 = rnd;
    sp = (_e385 - (vec2<f32>(0.12f, -0.16f) * (_e386 + ((0.08f * _e387) * _e389))));
    let _e394 = sp;
    param_15 = _e394;
    let _e395 = hb;
    param_16 = _e395;
    let _e396 = cr;
    param_17 = _e396;
    let _e397 = sdBox((&param_15), (&param_16), (&param_17));
    ssd = _e397;
    let _e398 = hgt;
    soft = (0.02f + (0.06f * _e398));
    let _e402 = uniforms.gloss;
    let _e404 = rnd;
    let _e406 = fade;
    let _e409 = soft;
    let _e410 = soft;
    let _e412 = ssd;
    let _e415 = hgt;
    let _e420 = pool;
    let _e422 = (_e420.xyz * (1f - (((((0.45f * _e402) * _e404) * (1f - _e406)) * smoothstep(_e409, -(_e410), _e412)) / (1f + (3f * _e415)))));
    pool[0u] = _e422.x;
    pool[1u] = _e422.y;
    pool[2u] = _e422.z;
    let _e429 = lp;
    let _e430 = s;
    let _e435 = uniforms.ratio;
    param_18 = clamp((((_e429 / vec2(max(_e430, 0.001f))) / vec2<f32>(_e435, 1f)) + vec2(0.5f)), vec2(0f), vec2(1f));
    let _e443 = getFromColor((&param_18));
    col = _e443;
    let _e444 = s;
    rim = (0.07f * max(_e444, 0.15f));
    let _e447 = sd;
    let _e449 = rim;
    h_2 = clamp((-(_e447) / _e449), 0f, 1f);
    let _e452 = h_2;
    let _e454 = h_2;
    let _e460 = rnd;
    edge = ((1f - sqrt((1f - ((1f - _e452) * (1f - _e454))))) * _e460);
    let _e462 = lp;
    lit = dot(normalize((_e462 + vec2(0.00001f))), vec2<f32>(-0.6f, 0.8f));
    let _e468 = uniforms.gloss;
    let _e470 = edge;
    let _e472 = lit;
    let _e477 = col;
    let _e479 = (_e477.xyz * (1f - (((0.45f * _e468) * _e470) * (0.6f - (0.4f * _e472)))));
    col[0u] = _e479.x;
    col[1u] = _e479.y;
    col[2u] = _e479.z;
    let _e487 = uniforms.gloss;
    let _e488 = edge;
    let _e490 = lit;
    let _e494 = col;
    let _e497 = (_e494.xyz + vec3((((_e487 * _e488) * smoothstep(0.4f, 1f, _e490)) * 0.6f)));
    col[0u] = _e497.x;
    col[1u] = _e497.y;
    col[2u] = _e497.z;
    let _e504 = lp;
    let _e505 = hb;
    let _e509 = hb[0u];
    let _e511 = hb[1u];
    hp = ((_e504 - (_e505 * vec2<f32>(-0.45f, 0.45f))) / vec2(max(min(_e509, _e511), 0.001f)));
    let _e517 = uniforms.gloss;
    let _e518 = rnd;
    let _e521 = hp;
    let _e527 = col;
    let _e530 = (_e527.xyz + vec3((((_e517 * _e518) * 0.5f) * (1f - smoothstep(0f, 0.35f, (length(_e521) * 2.5f))))));
    col[0u] = _e530.x;
    col[1u] = _e530.y;
    col[2u] = _e530.z;
    let _e537 = pool;
    let _e538 = col;
    let _e539 = inside;
    return mix(_e537, _e538, vec4(_e539));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.steps = params.steps;
    uniforms.gloss = params.gloss;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
