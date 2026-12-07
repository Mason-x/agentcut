// Adapted from gl-transitions@3.7.0 (AirShow)
struct Params {
    stagger: f32,
    billow: f32,
    leader_color: vec4<f32>,
    inner_color: vec4<f32>,
    outer_color: vec4<f32>,
    jet_color: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    stagger: f32,
    billow: f32,
    leaderColor: vec4<f32>,
    innerColor: vec4<f32>,
    outerColor: vec4<f32>,
    jetColor: vec4<f32>,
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

fn asJet(d: ptr<function, vec2<f32>>) -> f32 {
    var aa: f32;
    var body: f32;
    var wing: f32;
    var tail: f32;

    aa = 0.18f;
    let _e91 = aa;
    let _e93 = aa;
    let _e95 = (*d)[1u];
    let _e98 = (*d)[0u];
    let _e104 = (*d)[0u];
    let _e107 = (*d)[0u];
    body = (1f - smoothstep(-(_e91), _e93, max((abs(_e95) - (0.26f * (1f - smoothstep(0.2f, 1.6f, _e98)))), max((_e104 - 1.6f), (-3.2f - _e107)))));
    let _e113 = aa;
    let _e115 = aa;
    let _e117 = (*d)[1u];
    let _e121 = (*d)[0u];
    let _e125 = (*d)[0u];
    let _e129 = (*d)[1u];
    wing = (1f - smoothstep(-(_e113), _e115, max(max((((abs(_e117) * 0.9f) + _e121) + 0.3f), (-2.5f - _e125)), (abs(_e129) - 1.7f))));
    let _e135 = aa;
    let _e137 = aa;
    let _e139 = (*d)[1u];
    let _e143 = (*d)[0u];
    let _e147 = (*d)[0u];
    let _e151 = (*d)[1u];
    tail = (1f - smoothstep(-(_e135), _e137, max(max((((abs(_e139) * 0.9f) + _e143) + 2.4f), (-3.2f - _e147)), (abs(_e151) - 0.75f))));
    let _e157 = body;
    let _e158 = wing;
    let _e159 = tail;
    return max(_e157, max(_e158, _e159));
}

fn asHash(p: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e88 = (*p);
    p3_ = fract((_e88.xyx * 0.1031f));
    let _e92 = p3_;
    let _e93 = p3_;
    let _e98 = p3_;
    p3_ = (_e98 + vec3(dot(_e92, (_e93.yzx + vec3(33.33f)))));
    let _e102 = p3_[0u];
    let _e104 = p3_[1u];
    let _e107 = p3_[2u];
    return fract(((_e102 + _e104) * _e107));
}

fn asNoise(p_1: ptr<function, vec2<f32>>) -> f32 {
    var i: vec2<f32>;
    var f: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;

    let _e93 = (*p_1);
    i = floor(_e93);
    let _e95 = (*p_1);
    let _e96 = i;
    f = (_e95 - _e96);
    let _e98 = f;
    let _e99 = f;
    let _e101 = f;
    f = ((_e98 * _e99) * (vec2(3f) - (_e101 * 2f)));
    let _e106 = i;
    param = _e106;
    let _e107 = asHash((&param));
    let _e108 = i;
    param_1 = (_e108 + vec2<f32>(1f, 0f));
    let _e110 = asHash((&param_1));
    let _e112 = f[0u];
    let _e114 = i;
    param_2 = (_e114 + vec2<f32>(0f, 1f));
    let _e116 = asHash((&param_2));
    let _e117 = i;
    param_3 = (_e117 + vec2<f32>(1f, 1f));
    let _e119 = asHash((&param_3));
    let _e121 = f[0u];
    let _e124 = f[1u];
    return mix(mix(_e107, _e110, _e112), mix(_e116, _e119, _e121), _e124);
}

fn asFbm(p_2: ptr<function, vec2<f32>>) -> f32 {
    var s: f32;
    var w: f32;
    var i_1: i32;
    var param_4: vec2<f32>;

    s = 0f;
    w = 0.5f;
    i_1 = 0i;
    loop {
        let _e91 = i_1;
        if (_e91 < 4i) {
            let _e93 = w;
            let _e94 = (*p_2);
            param_4 = _e94;
            let _e95 = asNoise((&param_4));
            let _e97 = s;
            s = (_e97 + (_e93 * _e95));
            let _e99 = (*p_2);
            (*p_2) = ((mat2x2<f32>(vec2<f32>(1.6f, 1.2f), vec2<f32>(-1.2f, 1.6f)) * _e99) + vec2(5.3f));
            let _e103 = w;
            w = (_e103 * 0.5f);
            continue;
        } else {
            break;
        }
        continuing {
            let _e105 = i_1;
            i_1 = (_e105 + 1i);
        }
    }
    let _e107 = s;
    return (_e107 / 0.9375f);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var t: f32;
    var p_3: vec2<f32>;
    var a: vec2<f32>;
    var back: f32;
    var edge: f32;
    var speed: f32;
    var lead: f32;
    var wind: vec2<f32>;
    var s_1: vec2<f32>;
    var n1_: f32;
    var param_5: vec2<f32>;
    var pq: vec2<f32>;
    var param_6: vec2<f32>;
    var pf: f32;
    var param_7: vec2<f32>;
    var lat: f32;
    var jet: f32;
    var jetSide: f32;
    var dens: f32;
    var dsq: f32;
    var reach: f32;
    var col: vec4<f32>;
    var i_2: i32;
    var c: f32;
    var ac: f32;
    var hx: f32;
    var y0_: f32;
    var jd: vec2<f32>;
    var jv: f32;
    var param_8: vec2<f32>;
    var age: f32;
    var grow: f32;
    var w_1: f32;
    var dy: f32;
    var prof: f32;
    var d_1: f32;
    var sc: vec4<f32>;
    var local: vec4<f32>;
    var local_1: vec4<f32>;
    var thin: f32;
    var keep: f32;
    var alpha: f32;
    var r: f32;
    var a0_: vec4<f32>;
    var param_9: vec2<f32>;
    var b0_: vec4<f32>;
    var param_10: vec2<f32>;
    var base: vec4<f32>;
    var local_2: vec4<f32>;
    var lit: f32;
    var param_11: vec2<f32>;
    var param_12: vec2<f32>;
    var smoke: vec3<f32>;
    var outc: vec4<f32>;
    var jc: vec3<f32>;
    var phi_467_: bool;
    var phi_473_: bool;

    let _e143 = uniforms.progress;
    t = _e143;
    let _e145 = (*uv_2)[0u];
    let _e148 = uniforms.ratio;
    let _e151 = (*uv_2)[1u];
    p_3 = vec2<f32>(((_e145 - 0.5f) * _e148), (_e151 - 0.5f));
    let _e155 = p_3[0u];
    let _e158 = p_3[1u];
    let _e162 = p_3[0u];
    let _e165 = p_3[1u];
    a = vec2<f32>(((0.9903f * _e155) + (0.1392f * _e158)), ((-0.1392f * _e162) + (0.9903f * _e165)));
    let _e170 = uniforms.stagger;
    back = (0.072f * (0.3f + (1.7f * _e170)));
    let _e175 = uniforms.ratio;
    edge = ((0.5f * _e175) / 0.9903f);
    let _e178 = edge;
    let _e180 = back;
    let _e185 = uniforms.ratio;
    speed = (((((2f * _e178) + (4f * _e180)) + 0.07f) + (0.07f * _e185)) / 0.6f);
    let _e189 = edge;
    let _e192 = speed;
    let _e193 = t;
    lead = ((-(_e189) - 0.034f) + (_e192 * _e193));
    wind = vec2<f32>(0.05f, 0.06f);
    let _e196 = a;
    let _e197 = wind;
    let _e198 = t;
    s_1 = (_e196 - (_e197 * _e198));
    let _e201 = s_1;
    let _e203 = t;
    param_5 = ((_e201 * 2.2f) + vec2<f32>(0f, (0.3f * _e203)));
    let _e207 = asFbm((&param_5));
    n1_ = _e207;
    let _e208 = s_1;
    let _e210 = n1_;
    let _e211 = s_1;
    param_6 = ((_e211 * 2.2f) + vec2(7.1f));
    let _e215 = asNoise((&param_6));
    let _e219 = t;
    let _e221 = t;
    pq = (((_e208 * 7f) + (vec2<f32>(_e210, _e215) * 1.2f)) - vec2<f32>((0.4f * _e219), (-0.6f * _e221)));
    let _e225 = pq;
    param_7 = _e225;
    let _e226 = asFbm((&param_7));
    pf = smoothstep(0.2f, 0.8f, _e226);
    let _e229 = uniforms.billow;
    let _e230 = n1_;
    lat = ((_e229 * (_e230 - 0.5f)) * 0.25f);
    jet = 0f;
    jetSide = 0f;
    dens = 0f;
    dsq = 0f;
    reach = 0f;
    col = vec4<f32>(0f, 0f, 0f, 0f);
    i_2 = 0i;
    loop {
        let _e234 = i_2;
        if (_e234 < 9i) {
            let _e236 = i_2;
            c = (f32(_e236) - 4f);
            let _e239 = c;
            ac = abs(_e239);
            let _e241 = lead;
            let _e242 = ac;
            let _e243 = back;
            hx = (_e241 - (_e242 * _e243));
            let _e246 = c;
            y0_ = (_e246 * 0.072f);
            let _e249 = a[0u];
            let _e250 = hx;
            let _e253 = a[1u];
            let _e254 = y0_;
            jd = (vec2<f32>((_e249 - _e250), (_e253 - _e254)) / vec2(0.017f));
            let _e260 = jd[1u];
            let _e262 = (abs(_e260) < 2f);
            phi_467_ = _e262;
            if _e262 {
                let _e264 = jd[0u];
                phi_467_ = (_e264 > -3.5f);
            }
            let _e267 = phi_467_;
            phi_473_ = _e267;
            if _e267 {
                let _e269 = jd[0u];
                phi_473_ = (_e269 < 2f);
            }
            let _e272 = phi_473_;
            if _e272 {
                let _e273 = jd;
                param_8 = _e273;
                let _e274 = asJet((&param_8));
                jv = _e274;
                let _e275 = jv;
                let _e276 = jet;
                if (_e275 > _e276) {
                    let _e278 = jv;
                    jet = _e278;
                    let _e280 = jd[1u];
                    jetSide = _e280;
                }
            }
            let _e281 = hx;
            let _e284 = a[0u];
            let _e286 = speed;
            age = max((((_e281 - 0.051f) - _e284) / _e286), 0f);
            let _e289 = age;
            grow = smoothstep(0f, 0.35f, _e289);
            let _e291 = age;
            let _e293 = n1_;
            let _e297 = age;
            w_1 = (0.005f + (((0.85f * _e291) * (0.7f + (0.6f * _e293))) / (1f + (1.4f * _e297))));
            let _e303 = a[1u];
            let _e304 = y0_;
            let _e307 = wind[1u];
            let _e308 = age;
            let _e311 = lat;
            let _e312 = grow;
            let _e315 = w_1;
            let _e318 = uniforms.billow;
            let _e319 = pf;
            let _e323 = grow;
            dy = (((((_e303 - _e304) - (_e307 * _e308)) + (_e311 * _e312)) / _e315) + (((_e318 * (_e319 - 0.5f)) * 2.2f) * _e323));
            let _e326 = dy;
            let _e328 = dy;
            let _e331 = age;
            prof = (exp((-(_e326) * _e328)) * smoothstep(0f, 0.02f, _e331));
            let _e334 = prof;
            let _e336 = w_1;
            d_1 = ((_e334 * 0.08f) / (_e336 + 0.02f));
            let _e339 = d_1;
            let _e340 = dens;
            dens = (_e340 + _e339);
            let _e342 = d_1;
            let _e343 = d_1;
            let _e345 = dsq;
            dsq = (_e345 + (_e342 * _e343));
            let _e347 = ac;
            if (_e347 < 0.5f) {
                let _e350 = uniforms.leaderColor;
                local = _e350;
            } else {
                let _e351 = ac;
                if (_e351 < 2.5f) {
                    let _e354 = uniforms.innerColor;
                    local_1 = _e354;
                } else {
                    let _e356 = uniforms.outerColor;
                    local_1 = _e356;
                }
                let _e357 = local_1;
                local = _e357;
            }
            let _e358 = local;
            sc = _e358;
            let _e359 = sc;
            let _e360 = d_1;
            let _e362 = d_1;
            let _e364 = col;
            col = (_e364 + ((_e359 * _e360) * _e362));
            let _e366 = dy;
            let _e368 = dy;
            let _e371 = age;
            let _e374 = reach;
            reach = (_e374 + (exp(((-0.5f * _e366) * _e368)) * smoothstep(0.05f, 0.3f, _e371)));
            continue;
        } else {
            break;
        }
        continuing {
            let _e376 = i_2;
            i_2 = (_e376 + 1i);
        }
    }
    let _e378 = dsq;
    let _e380 = col;
    col = (_e380 / vec4(max(_e378, 0.000001f)));
    let _e383 = t;
    let _e387 = pf;
    thin = ((((_e383 - 0.5f) / 0.5f) * 1.6f) - (0.6f * _e387));
    let _e390 = thin;
    keep = (1f - smoothstep(0f, 1f, _e390));
    let _e393 = dens;
    let _e395 = pf;
    let _e402 = keep;
    alpha = ((0.94f * (1f - exp((-(_e393) * (1.2f + (3f * _e395)))))) * _e402);
    let _e404 = reach;
    let _e406 = thin;
    r = max(smoothstep(0.3f, 0.9f, _e404), smoothstep(0f, 1f, (_e406 + 0.35f)));
    let _e410 = (*uv_2);
    param_9 = _e410;
    let _e411 = getFromColor((&param_9));
    a0_ = _e411;
    let _e412 = (*uv_2);
    param_10 = _e412;
    let _e413 = getToColor((&param_10));
    b0_ = _e413;
    let _e414 = a0_;
    let _e417 = a0_[3u];
    let _e418 = (_e414.xyz * _e417);
    let _e420 = a0_[3u];
    let _e425 = b0_;
    let _e428 = b0_[3u];
    let _e429 = (_e425.xyz * _e428);
    let _e431 = b0_[3u];
    let _e436 = r;
    base = mix(vec4<f32>(_e418.x, _e418.y, _e418.z, _e420), vec4<f32>(_e429.x, _e429.y, _e429.z, _e431), vec4(_e436));
    let _e440 = base[3u];
    if (_e440 > 0f) {
        let _e442 = base;
        let _e445 = base[3u];
        let _e447 = (_e442.xyz / vec3(_e445));
        let _e449 = base[3u];
        local_2 = vec4<f32>(_e447.x, _e447.y, _e447.z, _e449);
    } else {
        local_2 = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e454 = local_2;
    base = _e454;
    let _e455 = pq;
    param_11 = (_e455 * 0.6f);
    let _e457 = asNoise((&param_11));
    let _e458 = pq;
    param_12 = ((_e458 * 0.6f) - vec2<f32>(0f, 0.3f));
    let _e461 = asNoise((&param_12));
    let _e465 = pf;
    lit = ((1f + (0.7f * (_e457 - _e461))) + (0.12f * (_e465 - 0.5f)));
    let _e469 = col;
    let _e471 = pf;
    let _e476 = lit;
    smoke = clamp((mix(_e469.xyz, vec3<f32>(0.95f, 0.95f, 0.95f), vec3((0.25f + (0.2f * _e471)))) * _e476), vec3(0f), vec3(1f));
    let _e481 = base;
    let _e482 = smoke;
    let _e484 = col[3u];
    let _e489 = alpha;
    outc = mix(_e481, vec4<f32>(_e482.x, _e482.y, _e482.z, _e484), vec4(_e489));
    let _e493 = uniforms.jetColor;
    let _e495 = jetSide;
    jc = (_e493.xyz * mix(0.55f, 1f, smoothstep(-0.3f, 0.3f, _e495)));
    let _e499 = outc;
    let _e500 = jc;
    let _e503 = uniforms.jetColor[3u];
    let _e508 = jet;
    return mix(_e499, vec4<f32>(_e500.x, _e500.y, _e500.z, _e503), vec4(_e508));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.stagger = params.stagger;
    uniforms.billow = params.billow;
    uniforms.leaderColor = params.leader_color;
    uniforms.innerColor = params.inner_color;
    uniforms.outerColor = params.outer_color;
    uniforms.jetColor = params.jet_color;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
