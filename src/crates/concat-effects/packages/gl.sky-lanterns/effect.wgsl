// Adapted from gl-transitions@3.7.0 (SkyLanterns)
struct Params {
    dusk: f32,
    glow: f32,
    flame: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    dusk: f32,
    glow: f32,
    flame: vec3<f32>,
}

var<private> uniforms: GlUniforms;


fn getFromColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn profile(y: ptr<function, f32>, lip: ptr<function, f32>) -> f32 {
    var v: f32;
    var t: f32;
    var b: f32;
    var w: f32;
    var m: f32;

    let _e111 = (*y);
    v = clamp(_e111, -1f, 1f);
    let _e113 = v;
    t = max(_e113, 0f);
    let _e115 = v;
    b = max(-(_e115), 0f);
    let _e118 = t;
    let _e119 = t;
    let _e121 = t;
    let _e123 = t;
    let _e129 = b;
    let _e131 = b;
    w = ((0.72f * sqrt(max((1f - (((_e118 * _e119) * _e121) * _e123)), 0f))) * (1f - ((0.3f * _e129) * _e131)));
    let _e135 = (*lip);
    let _e137 = v;
    let _e140 = (*lip);
    m = (max(((_e135 - 1f) - _e137), 0f) / _e140);
    let _e142 = w;
    let _e143 = m;
    let _e144 = m;
    return (_e142 * sqrt(max((1f - (_e143 * _e144)), 0f)));
}

fn paper(l: ptr<function, vec2<f32>>, w_1: ptr<function, f32>, k: ptr<function, f32>, lip_1: ptr<function, f32>, flick: ptr<function, f32>) -> vec4<f32> {
    var mouth: f32;
    var param: f32;
    var param_1: f32;
    var x: f32;
    var turn: f32;
    var bx: f32;
    var crop: vec2<f32>;
    var c: vec4<f32>;
    var param_2: vec2<f32>;
    var f: vec2<f32>;
    var core: f32;
    var lit: vec3<f32>;
    var e: vec2<f32>;
    var r: f32;
    var inside: f32;
    var hole: vec3<f32>;

    let _e126 = uniforms.ratio;
    let _e127 = (*lip_1);
    param = (_e127 - 1f);
    let _e129 = (*lip_1);
    param_1 = _e129;
    let _e130 = profile((&param), (&param_1));
    let _e131 = (*k);
    mouth = mix(_e126, _e130, _e131);
    let _e134 = (*l)[0u];
    let _e136 = (*l)[1u];
    let _e137 = (*lip_1);
    let _e140 = mouth;
    let _e141 = (*w_1);
    x = clamp((_e134 / max(select(_e141, _e140, (_e136 < (_e137 - 1f))), 0.0001f)), -1f, 1f);
    let _e146 = x;
    turn = asin((_e146 * 0.999f));
    let _e149 = x;
    let _e150 = turn;
    let _e152 = (*k);
    bx = mix(_e149, (_e150 * 0.6366f), _e152);
    let _e155 = uniforms.ratio;
    let _e158 = uniforms.ratio;
    let _e163 = (*k);
    crop = mix(vec2<f32>(1f, 1f), min(vec2<f32>((0.8f / _e155), (_e158 / 0.8f)), vec2(1f)), vec2(_e163));
    let _e166 = bx;
    let _e168 = (*l)[1u];
    let _e171 = crop;
    param_2 = clamp((vec2(0.5f) + ((vec2<f32>(_e166, _e168) * 0.5f) * _e171)), vec2(0f), vec2(1f));
    let _e178 = getFromColor((&param_2));
    c = _e178;
    let _e179 = (*l);
    f = ((_e179 + vec2<f32>(0f, 0.7f)) * vec2<f32>(1.25f, 0.72f));
    let _e182 = f;
    let _e183 = f;
    let _e187 = (*flick);
    core = (exp(-(dot(_e182, _e183))) * _e187);
    let _e189 = c;
    let _e193 = uniforms.flame;
    let _e197 = uniforms.flame;
    let _e201 = core;
    lit = (((_e189.xyz * 0.75f) + (_e193 * 0.2f)) * mix(vec3<f32>(0.7f, 0.58f, 0.56f), (vec3(0.55f) + (_e197 * 1.3f)), vec3(_e201)));
    let _e206 = uniforms.flame;
    let _e208 = core;
    let _e210 = core;
    let _e212 = lit;
    lit = (_e212 + (((_e206 * 0.3f) * _e208) * _e210));
    let _e214 = x;
    let _e216 = x;
    let _e218 = x;
    let _e220 = x;
    let _e223 = lit;
    lit = (_e223 * (1f - ((((0.45f * _e214) * _e216) * _e218) * _e220)));
    let _e226 = (*l)[1u];
    let _e232 = lit;
    lit = (_e232 * (1f - (0.13f * smoothstep(0.88f, 1f, cos((_e226 * 20f))))));
    let _e234 = turn;
    let _e240 = lit;
    lit = (_e240 * (1f - (0.07f * smoothstep(0.92f, 1f, cos((_e234 * 9f))))));
    let _e243 = (*l)[0u];
    let _e244 = mouth;
    let _e247 = (*l)[1u];
    let _e249 = (*lip_1);
    let _e251 = (*lip_1);
    e = vec2<f32>((_e243 / _e244), (((_e247 + 1f) - _e249) / _e251));
    let _e254 = e;
    r = length(_e254);
    let _e256 = r;
    inside = (1f - smoothstep(0.82f, 0.92f, _e256));
    let _e260 = uniforms.flame;
    let _e261 = e;
    let _e262 = e;
    let _e270 = (*flick);
    hole = ((_e260 * (0.45f + (0.95f * exp((-(dot(_e261, _e262)) * 2.5f))))) * _e270);
    let _e272 = lit;
    let _e274 = uniforms.flame;
    let _e276 = r;
    lit = mix(_e272, (_e274 * vec3<f32>(0.45f, 0.36f, 0.3f)), vec3((1f - smoothstep(0.98f, 1.06f, _e276))));
    let _e281 = lit;
    let _e282 = hole;
    let _e283 = inside;
    lit = mix(_e281, _e282, vec3(_e283));
    let _e286 = c;
    let _e288 = lit;
    let _e289 = (*k);
    let _e293 = c[3u];
    let _e294 = (mix(_e286.xyz, _e288, vec3(_e289)) * _e293);
    let _e296 = c[3u];
    return vec4<f32>(_e294.x, _e294.y, _e294.z, _e296);
}

fn steep(y_1: ptr<function, f32>, lip_2: ptr<function, f32>) -> f32 {
    var g: f32;
    var param_3: f32;
    var param_4: f32;
    var param_5: f32;
    var param_6: f32;

    let _e111 = (*y_1);
    param_3 = (_e111 + 0.01f);
    let _e113 = (*lip_2);
    param_4 = _e113;
    let _e114 = profile((&param_3), (&param_4));
    let _e115 = (*y_1);
    param_5 = (_e115 - 0.01f);
    let _e117 = (*lip_2);
    param_6 = _e117;
    let _e118 = profile((&param_5), (&param_6));
    g = ((_e114 - _e118) * 50f);
    let _e121 = g;
    let _e122 = g;
    return sqrt((1f + (_e121 * _e122)));
}

fn gl_hash(p: ptr<function, f32>) -> f32 {
    let _e105 = (*p);
    (*p) = fract((_e105 * 0.1031f));
    let _e108 = (*p);
    let _e110 = (*p);
    (*p) = (_e110 * (_e108 + 33.33f));
    let _e112 = (*p);
    let _e113 = (*p);
    let _e115 = (*p);
    (*p) = (_e115 * (_e112 + _e113));
    let _e117 = (*p);
    return fract(_e117);
}

fn getToColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p_1: f32;
    var asp: vec2<f32>;
    var q: vec2<f32>;
    var side: f32;
    var night: f32;
    var c_1: vec4<f32>;
    var param_7: vec2<f32>;
    var lum: f32;
    var moon: vec3<f32>;
    var halo: vec3<f32>;
    var i: i32;
    var f_1: f32;
    var z: f32;
    var sz: f32;
    var t_1: f32;
    var param_8: f32;
    var v_1: f32;
    var x_1: f32;
    var y_2: f32;
    var d: vec2<f32>;
    var sw: f32;
    var on: f32;
    var flick_1: f32;
    var w_2: f32;
    var param_9: f32;
    var param_10: f32;
    var m_1: f32;
    var param_11: f32;
    var param_12: f32;
    var s: vec4<f32>;
    var param_13: vec2<f32>;
    var param_14: f32;
    var param_15: f32;
    var param_16: f32;
    var param_17: f32;
    var k_1: f32;
    var up: f32;
    var S: f32;
    var lip_3: f32;
    var pos: vec2<f32>;
    var d_1: vec2<f32>;
    var sw_1: f32;
    var flick_2: f32;
    var w_3: f32;
    var param_18: f32;
    var param_19: f32;
    var slack: f32;
    var m_2: f32;
    var param_20: f32;
    var param_21: f32;
    var s_1: vec4<f32>;
    var param_22: vec2<f32>;
    var param_23: f32;
    var param_24: f32;
    var param_25: f32;
    var param_26: f32;
    var local: vec4<f32>;
    var phi_674_: bool;

    let _e163 = uniforms.progress;
    p_1 = _e163;
    let _e165 = uniforms.ratio;
    asp = vec2<f32>(_e165, 1f);
    let _e167 = (*uv_2);
    let _e170 = asp;
    q = ((_e167 - vec2(0.5f)) * _e170);
    let _e173 = uniforms.ratio;
    side = min(_e173, 1f);
    let _e175 = p_1;
    let _e177 = p_1;
    night = (smoothstep(0f, 0.25f, _e175) * (1f - smoothstep(0.66f, 1f, _e177)));
    let _e181 = (*uv_2);
    param_7 = _e181;
    let _e182 = getToColor((&param_7));
    c_1 = _e182;
    let _e183 = c_1;
    lum = dot(_e183.xyz, vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e186 = lum;
    let _e188 = c_1;
    moon = ((mix(vec3(_e186), _e188.xyz, vec3(0.6f)) * vec3<f32>(0.32f, 0.42f, 0.78f)) + vec3<f32>(0.02f, 0.03f, 0.08f));
    let _e194 = c_1;
    let _e196 = moon;
    let _e198 = uniforms.dusk;
    let _e199 = night;
    let _e204 = c_1[3u];
    let _e205 = (mix(_e194.xyz, _e196, vec3((_e198 * _e199))) * _e204);
    c_1[0u] = _e205.x;
    c_1[1u] = _e205.y;
    c_1[2u] = _e205.z;
    halo = vec3<f32>(0f, 0f, 0f);
    i = 0i;
    loop {
        let _e212 = i;
        if (_e212 < 18i) {
            let _e214 = i;
            f_1 = f32(_e214);
            let _e216 = f_1;
            z = (0.2f + ((0.8f * _e216) / 17f));
            let _e220 = z;
            let _e221 = z;
            let _e224 = side;
            sz = (mix(0.028f, 0.115f, (_e220 * _e221)) * mix(_e224, 1f, 0.15f));
            let _e227 = p_1;
            let _e229 = f_1;
            param_8 = (_e229 + 3f);
            let _e231 = gl_hash((&param_8));
            t_1 = ((_e227 - 0.17f) - (0.2f * _e231));
            let _e234 = t_1;
            if (_e234 <= 0f) {
                continue;
            }
            let _e236 = f_1;
            v_1 = ((fract(((_e236 * 0.618034f) + 0.2f)) * 2f) - 1f);
            let _e243 = uniforms.ratio;
            let _e246 = v_1;
            let _e249 = v_1;
            let _e251 = v_1;
            let _e255 = z;
            x_1 = (((0.5f * (_e243 + 0.06f)) * sign(_e246)) * mix(abs(_e249), (0.5f + (0.5f * abs(_e251))), smoothstep(0.25f, 0.5f, _e255)));
            let _e259 = side;
            let _e261 = p_1;
            let _e263 = f_1;
            let _e268 = x_1;
            x_1 = (_e268 + ((0.025f * _e259) * sin(((_e261 * 8f) + (_e263 * 2.1f)))));
            let _e270 = sz;
            let _e273 = t_1;
            let _e274 = z;
            let _e279 = t_1;
            let _e281 = t_1;
            y_2 = (((-0.5f - (1.3f * _e270)) + (_e273 * (1.5f + (1.4f * _e274)))) + ((0.7f * _e279) * _e281));
            let _e284 = q;
            let _e285 = x_1;
            let _e286 = y_2;
            d = (_e284 - vec2<f32>(_e285, _e286));
            let _e289 = p_1;
            let _e291 = f_1;
            sw = (0.1f * sin(((_e289 * 9f) + (_e291 * 1.7f))));
            let _e297 = d[0u];
            let _e298 = sw;
            let _e300 = d[1u];
            let _e304 = d[1u];
            let _e305 = sw;
            let _e307 = d[0u];
            let _e311 = sz;
            d = (vec2<f32>((_e297 + (_e298 * _e300)), (_e304 - (_e305 * _e307))) / vec2(_e311));
            let _e314 = t_1;
            on = smoothstep(0f, 0.06f, _e314);
            let _e316 = p_1;
            let _e318 = f_1;
            flick_1 = (0.92f + (0.08f * sin(((_e316 * 60f) + (_e318 * 4f)))));
            let _e324 = on;
            let _e326 = uniforms.flame;
            let _e328 = d;
            let _e329 = d;
            let _e335 = d;
            let _e343 = flick_1;
            let _e345 = halo;
            halo = (_e345 + (((_e326 * _e324) * ((0.3f * exp((-(dot(_e328, _e329)) * 0.55f))) + (0.06f * exp((-(length(_e335)) * 0.7f))))) * _e343));
            let _e348 = d[0u];
            let _e350 = (abs(_e348) < 0.8f);
            phi_674_ = _e350;
            if _e350 {
                let _e352 = d[1u];
                phi_674_ = (abs(_e352) < 1f);
            }
            let _e356 = phi_674_;
            if _e356 {
                let _e358 = d[1u];
                param_9 = _e358;
                param_10 = 0.09f;
                let _e359 = profile((&param_9), (&param_10));
                w_2 = _e359;
                let _e360 = sz;
                let _e363 = d[1u];
                param_11 = _e363;
                param_12 = 0.09f;
                let _e364 = steep((&param_11), (&param_12));
                let _e366 = w_2;
                let _e368 = d[0u];
                m_1 = smoothstep(0f, ((0.003f / _e360) * _e364), (_e366 - abs(_e368)));
                let _e372 = d;
                param_13 = _e372;
                let _e373 = w_2;
                param_14 = _e373;
                param_15 = 1f;
                param_16 = 0.09f;
                let _e374 = flick_1;
                param_17 = _e374;
                let _e375 = paper((&param_13), (&param_14), (&param_15), (&param_16), (&param_17));
                s = _e375;
                let _e376 = s;
                let _e378 = s;
                let _e383 = s[3u];
                let _e386 = z;
                let _e389 = mix(_e376.xyz, (((_e378.xyz * 0.75f) * vec3<f32>(0.8f, 0.85f, 1f)) + (vec3<f32>(0.03f, 0.03f, 0.06f) * _e383)), vec3((1f - _e386)));
                s[0u] = _e389.x;
                s[1u] = _e389.y;
                s[2u] = _e389.z;
                let _e396 = s;
                let _e397 = m_1;
                let _e399 = c_1;
                let _e401 = s[3u];
                let _e402 = m_1;
                c_1 = ((_e396 * _e397) + (_e399 * (1f - (_e401 * _e402))));
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e407 = i;
            i = (_e407 + 1i);
        }
    }
    let _e409 = p_1;
    k_1 = smoothstep(0.01f, 0.3f, _e409);
    let _e411 = p_1;
    up = smoothstep(0.2f, 0.92f, _e411);
    let _e413 = side;
    let _e415 = p_1;
    S = mix(0.5f, (0.15f * _e413), smoothstep(0f, 0.6f, _e415));
    let _e418 = k_1;
    lip_3 = max((0.09f * _e418), 0.001f);
    let _e422 = uniforms.ratio;
    let _e424 = p_1;
    let _e427 = side;
    let _e429 = p_1;
    let _e433 = k_1;
    let _e436 = up;
    let _e438 = up;
    let _e440 = up;
    let _e443 = k_1;
    let _e445 = up;
    pos = vec2<f32>((((0.26f * _e422) * smoothstep(0.08f, 0.55f, _e424)) + (((0.03f * _e427) * sin((_e429 * 8f))) * _e433)), ((((1f * _e436) * _e438) + (0.1f * _e440)) - ((0.03f * _e443) * (1f - _e445))));
    let _e450 = q;
    let _e451 = pos;
    d_1 = (_e450 - _e451);
    let _e453 = p_1;
    let _e457 = k_1;
    sw_1 = ((0.08f * sin((_e453 * 9f))) * _e457);
    let _e460 = d_1[0u];
    let _e461 = sw_1;
    let _e463 = d_1[1u];
    let _e467 = d_1[1u];
    let _e468 = sw_1;
    let _e470 = d_1[0u];
    let _e474 = S;
    d_1 = (vec2<f32>((_e460 + (_e461 * _e463)), (_e467 - (_e468 * _e470))) / vec2(_e474));
    let _e477 = p_1;
    flick_2 = (0.94f + (0.06f * sin((_e477 * 50f))));
    let _e483 = uniforms.ratio;
    let _e485 = d_1[1u];
    param_18 = _e485;
    let _e486 = lip_3;
    param_19 = _e486;
    let _e487 = profile((&param_18), (&param_19));
    let _e488 = k_1;
    w_3 = mix(_e483, _e487, _e488);
    let _e490 = S;
    let _e492 = k_1;
    let _e495 = p_1;
    slack = (((0.004f / _e490) * (1f - _e492)) + (0.03f * (1f - smoothstep(0f, 0.05f, _e495))));
    let _e500 = S;
    let _e503 = d_1[1u];
    param_20 = _e503;
    let _e504 = lip_3;
    param_21 = _e504;
    let _e505 = steep((&param_20), (&param_21));
    let _e506 = k_1;
    let _e509 = w_3;
    let _e510 = slack;
    let _e513 = d_1[0u];
    let _e517 = S;
    let _e519 = slack;
    let _e522 = d_1[1u];
    m_2 = (smoothstep(0f, ((0.004f / _e500) * mix(1f, _e505, _e506)), ((_e509 + _e510) - abs(_e513))) * smoothstep(0f, (0.004f / _e517), ((1f + _e519) - abs(_e522))));
    let _e527 = k_1;
    let _e529 = uniforms.flame;
    let _e531 = d_1;
    let _e532 = d_1;
    let _e538 = d_1;
    let _e546 = flick_2;
    let _e548 = halo;
    halo = (_e548 + (((_e529 * _e527) * ((0.5f * exp((-(dot(_e531, _e532)) * 0.5f))) + (0.12f * exp((-(length(_e538)) * 0.6f))))) * _e546));
    let _e551 = uniforms.glow;
    let _e552 = night;
    let _e555 = halo;
    let _e558 = c_1[3u];
    let _e560 = c_1;
    let _e565 = c_1;
    let _e567 = (_e565.xyz + ((_e555 * ((_e551 * _e552) * 0.55f)) * (vec3((0.35f * _e558)) + _e560.xyz)));
    c_1[0u] = _e567.x;
    c_1[1u] = _e567.y;
    c_1[2u] = _e567.z;
    let _e574 = d_1;
    param_22 = _e574;
    let _e575 = w_3;
    param_23 = _e575;
    let _e576 = k_1;
    param_24 = _e576;
    let _e577 = lip_3;
    param_25 = _e577;
    let _e578 = flick_2;
    param_26 = _e578;
    let _e579 = paper((&param_22), (&param_23), (&param_24), (&param_25), (&param_26));
    s_1 = _e579;
    let _e580 = s_1;
    let _e581 = m_2;
    let _e583 = c_1;
    let _e584 = m_2;
    let _e586 = s_1[3u];
    let _e587 = k_1;
    c_1 = ((_e580 * _e581) + (_e583 * (1f - (_e584 * mix(1f, _e586, _e587)))));
    let _e594 = c_1[3u];
    if (_e594 > 0f) {
        let _e596 = c_1;
        let _e599 = c_1[3u];
        let _e601 = (_e596.xyz / vec3(_e599));
        let _e603 = c_1[3u];
        local = vec4<f32>(_e601.x, _e601.y, _e601.z, _e603);
    } else {
        local = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e608 = local;
    return _e608;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.dusk = params.dusk;
    uniforms.glow = params.glow;
    uniforms.flame = params.flame.rgb;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
