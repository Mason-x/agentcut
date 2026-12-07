// Adapted from gl-transitions@3.7.0 (HeatShrink)
struct Params {
    bead: f32,
    creases: f32,
    heat: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    bead: f32,
    creases: f32,
    heat: f32,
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

fn mirror(p: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e76 = (*p);
    let _e77 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e76 - (floor((_e76 / _e77)) * _e77)))));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var asp: vec2<f32>;
    var q: vec2<f32>;
    var reach: f32;
    var dmin: f32;
    var sw: f32;
    var sg: f32;
    var sR: f32;
    var scr: f32;
    var pk: f32;
    var hot: f32;
    var ssrc: vec2<f32>;
    var sn: vec2<f32>;
    var pull: vec2<f32>;
    var i: i32;
    var fi: f32;
    var cu: vec2<f32>;
    var c: vec2<f32>;
    var t0_: f32;
    var x: f32;
    var rl: vec2<f32>;
    var r: f32;
    var n: vec2<f32>;
    var a: f32;
    var wob: f32;
    var R: f32;
    var g: f32;
    var d: f32;
    var w: f32;
    var u: f32;
    var r0_: f32;
    var pre: f32;
    var fall: f32;
    var fold: f32;
    var cr: f32;
    var wt: f32;
    var sc: f32;
    var ds: f32;
    var g_1: f32;
    var R_1: f32;
    var cr_1: f32;
    var grad: vec2<f32>;
    var w_1: f32;
    var u_1: f32;
    var src: vec2<f32>;
    var film: vec4<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var bwid: f32;
    var e: f32;
    var bh: f32;
    var L: vec2<f32>;
    var slope: f32;
    var lit: f32;
    var spec: f32;
    var col: vec3<f32>;
    var to: vec4<f32>;
    var param_2: vec2<f32>;
    var sd: f32;
    var inside: f32;

    let _e136 = uniforms.ratio;
    asp = vec2<f32>(_e136, 1f);
    let _e138 = (*uv_2);
    let _e141 = asp;
    q = ((_e138 - vec2(0.5f)) * _e141);
    let _e143 = asp;
    let _e147 = uniforms.ratio;
    reach = (((0.36f * length(_e143)) + (0.12f * min(_e147, 1f))) + 0.07f);
    dmin = 100000f;
    sw = 0f;
    sg = 0f;
    sR = 0f;
    scr = 0f;
    pk = 0f;
    hot = 0f;
    ssrc = vec2<f32>(0f, 0f);
    sn = vec2<f32>(0f, 0f);
    pull = vec2<f32>(0f, 0f);
    i = 0i;
    loop {
        let _e152 = i;
        if (_e152 < 5i) {
            let _e154 = i;
            fi = f32(_e154);
            let _e156 = fi;
            let _e162 = fi;
            cu = vec2<f32>((0.5f + (0.34f * cos(((_e156 * 2.4f) + 0.7f)))), (0.5f + (0.3f * sin(((_e162 * 2.4f) + 0.7f)))));
            let _e169 = i;
            if (_e169 == 0i) {
                cu = vec2<f32>(0.42f, 0.56f);
            }
            let _e171 = cu;
            let _e174 = asp;
            c = ((_e171 - vec2(0.5f)) * _e174);
            let _e176 = fi;
            t0_ = (0.03f + (_e176 * 0.1f));
            let _e180 = uniforms.progress;
            let _e181 = t0_;
            let _e183 = t0_;
            x = clamp(((_e180 - _e181) / (1f - _e183)), 0f, 1f);
            let _e187 = q;
            let _e188 = c;
            rl = (_e187 - _e188);
            let _e190 = rl;
            r = length(_e190);
            let _e192 = rl;
            let _e193 = r;
            n = (_e192 / vec2(max(_e193, 0.0001f)));
            let _e198 = rl[1u];
            let _e200 = rl[0u];
            a = atan2(_e198, (_e200 + 0.000001f));
            let _e203 = a;
            let _e205 = fi;
            let _e210 = a;
            let _e212 = fi;
            let _e218 = a;
            let _e220 = fi;
            wob = (((0.1f * sin(((3f * _e203) + (_e205 * 1.7f)))) + (0.06f * sin(((5f * _e210) + (_e212 * 4.1f))))) + (0.03f * sin(((11f * _e218) + _e220))));
            let _e225 = reach;
            let _e226 = x;
            let _e228 = x;
            let _e232 = wob;
            R = (((_e225 * _e226) * (0.3f + (0.7f * _e228))) * (1f + _e232));
            let _e235 = R;
            g = smoothstep(0f, 0.025f, _e235);
            let _e237 = r;
            let _e238 = R;
            let _e240 = g;
            d = ((_e237 - _e238) + (0.06f * (1f - _e240)));
            let _e244 = R;
            w = (0.03f + (0.25f * _e244));
            let _e247 = r;
            let _e248 = R;
            let _e250 = w;
            u = clamp(((_e247 - _e248) / _e250), 0f, 1f);
            let _e253 = r;
            let _e254 = u;
            let _e255 = u;
            let _e257 = u;
            let _e261 = R;
            let _e262 = w;
            let _e265 = g;
            let _e266 = r;
            let _e267 = R;
            let _e269 = w;
            r0_ = mix(_e253, (((_e254 * _e255) * (3f - (2f * _e257))) * (_e261 + _e262)), (_e265 * step((_e266 - _e267), _e269)));
            let _e273 = t0_;
            let _e275 = t0_;
            let _e277 = uniforms.progress;
            let _e279 = t0_;
            let _e280 = t0_;
            let _e283 = uniforms.progress;
            let _e288 = uniforms.progress;
            pre = ((smoothstep((_e273 - 0.12f), _e275, _e277) * (1f - smoothstep(_e279, (_e280 + 0.2f), _e283))) * smoothstep(0f, 0.05f, _e288));
            let _e291 = r;
            let _e293 = r;
            let _e297 = pre;
            let _e300 = uniforms.heat;
            let _e302 = g;
            fall = (((exp(((-(_e291) * _e293) / 0.012f)) * _e297) * _e300) * (1f - _e302));
            let _e305 = a;
            let _e307 = a;
            let _e309 = fi;
            let _e314 = r;
            fold = sin((((_e305 * 7f) + (1.5f * sin(((_e307 * 3f) + _e309)))) + (8f * _e314)));
            let _e318 = rl;
            let _e319 = fall;
            let _e321 = fold;
            let _e325 = pull;
            pull = (_e325 + ((_e318 * _e319) * (0.35f + (0.08f * _e321))));
            let _e327 = a;
            let _e329 = a;
            let _e335 = d;
            let _e338 = w;
            let _e343 = g;
            cr = ((sin(((_e327 * 46f) + (3f * sin((_e329 * 7f))))) * exp((-(max(_e335, 0f)) / (0.5f * _e338)))) * _e343);
            let _e345 = fold;
            let _e346 = fall;
            let _e348 = r;
            let _e351 = pk;
            pk = (_e351 + ((_e345 * _e346) * smoothstep(0.01f, 0.08f, _e348)));
            let _e353 = fall;
            let _e354 = hot;
            hot = (_e354 + _e353);
            let _e356 = d;
            let _e357 = dmin;
            let _e358 = d;
            wt = exp((-((_e356 - min(_e357, _e358))) / 0.012f));
            let _e364 = dmin;
            let _e365 = d;
            let _e367 = dmin;
            let _e368 = d;
            sc = exp((-((max(_e364, _e365) - min(_e367, _e368))) / 0.012f));
            let _e374 = d;
            let _e375 = dmin;
            if (_e374 < _e375) {
                let _e377 = sc;
                let _e378 = sw;
                sw = (_e378 * _e377);
                let _e380 = sc;
                let _e381 = sg;
                sg = (_e381 * _e380);
                let _e383 = sc;
                let _e384 = sR;
                sR = (_e384 * _e383);
                let _e386 = sc;
                let _e387 = scr;
                scr = (_e387 * _e386);
                let _e389 = sc;
                let _e390 = ssrc;
                ssrc = (_e390 * _e389);
                let _e392 = sc;
                let _e393 = sn;
                sn = (_e393 * _e392);
                let _e395 = d;
                dmin = _e395;
            }
            let _e396 = wt;
            let _e397 = sw;
            sw = (_e397 + _e396);
            let _e399 = wt;
            let _e400 = g;
            let _e402 = sg;
            sg = (_e402 + (_e399 * _e400));
            let _e404 = wt;
            let _e405 = R;
            let _e407 = sR;
            sR = (_e407 + (_e404 * _e405));
            let _e409 = wt;
            let _e410 = cr;
            let _e412 = scr;
            scr = (_e412 + (_e409 * _e410));
            let _e414 = wt;
            let _e415 = c;
            let _e416 = n;
            let _e417 = r0_;
            let _e421 = ssrc;
            ssrc = (_e421 + ((_e415 + (_e416 * _e417)) * _e414));
            let _e423 = wt;
            let _e424 = n;
            let _e426 = sn;
            sn = (_e426 + (_e424 * _e423));
            continue;
        } else {
            break;
        }
        continuing {
            let _e428 = i;
            i = (_e428 + 1i);
        }
    }
    let _e430 = dmin;
    let _e431 = sw;
    ds = (_e430 - (0.012f * log(_e431)));
    let _e435 = sg;
    let _e436 = sw;
    g_1 = (_e435 / _e436);
    let _e438 = sR;
    let _e439 = sw;
    R_1 = (_e438 / _e439);
    let _e441 = scr;
    let _e442 = sw;
    let _e445 = uniforms.creases;
    cr_1 = ((_e441 / _e442) * _e445);
    let _e447 = sn;
    let _e448 = sw;
    grad = (_e447 / vec2(_e448));
    let _e451 = R_1;
    w_1 = (0.03f + (0.25f * _e451));
    let _e454 = ds;
    let _e455 = w_1;
    u_1 = clamp((_e454 / _e455), 0f, 1f);
    let _e458 = ssrc;
    let _e459 = sw;
    let _e462 = pull;
    let _e465 = q[1u];
    let _e468 = uniforms.progress;
    let _e473 = q[0u];
    let _e476 = uniforms.progress;
    let _e482 = hot;
    src = (((_e458 / vec2(_e459)) + _e462) + ((vec2<f32>(sin(((_e465 * 70f) - (_e468 * 24f))), sin(((_e473 * 55f) + (_e476 * 19f)))) * 0.006f) * _e482));
    let _e485 = src;
    let _e486 = asp;
    param = ((_e485 / _e486) + vec2(0.5f));
    let _e490 = mirror((&param));
    param_1 = _e490;
    let _e491 = getFromColor((&param_1));
    film = _e491;
    let _e492 = R_1;
    let _e497 = uniforms.bead;
    let _e499 = g_1;
    bwid = ((((0.008f + (0.045f * min(_e492, 0.5f))) * _e497) * _e499) + 0.0001f);
    let _e502 = ds;
    let _e503 = bwid;
    let _e505 = bwid;
    e = ((_e502 - _e503) / _e505);
    let _e507 = e;
    let _e509 = e;
    let _e513 = uniforms.bead;
    bh = (exp((-(_e507) * _e509)) * smoothstep(0f, 0.1f, _e513));
    L = vec2<f32>(-0.6f, 0.8f);
    let _e516 = e;
    let _e518 = bh;
    let _e520 = grad;
    let _e521 = L;
    slope = (((-2f * _e516) * _e518) * dot(_e520, _e521));
    let _e524 = slope;
    let _e526 = g_1;
    let _e528 = cr_1;
    let _e530 = bh;
    let _e534 = pk;
    let _e536 = uniforms.creases;
    lit = ((((_e524 * 0.25f) * _e526) + ((_e528 * 0.1f) * (0.4f + _e530))) + ((_e534 * _e536) * 0.15f));
    let _e540 = slope;
    let _e544 = g_1;
    spec = ((pow(max(0f, _e540), 4f) * 0.7f) * _e544);
    let _e546 = film;
    let _e548 = bh;
    let _e550 = g_1;
    let _e552 = slope;
    let _e558 = lit;
    let _e561 = spec;
    col = (((_e546.xyz * (1f - (((0.25f * _e548) * _e550) * (1f - max(_e552, 0f))))) + vec3(_e558)) + vec3(_e561));
    let _e564 = col;
    let _e565 = col;
    let _e567 = u_1;
    let _e570 = g_1;
    col = mix(_e564, (_e565 * vec3<f32>(1.03f, 0.98f, 0.92f)), vec3(((0.2f * (1f - _e567)) * _e570)));
    let _e574 = (*uv_2);
    param_2 = _e574;
    let _e575 = getToColor((&param_2));
    to = _e575;
    let _e576 = ds;
    let _e578 = bwid;
    sd = (min(_e576, 0f) / ((_e578 * 1.5f) + 0.004f));
    let _e582 = sd;
    let _e584 = sd;
    let _e588 = g_1;
    let _e590 = grad;
    let _e591 = L;
    let _e599 = to;
    let _e601 = (_e599.xyz * (1f - (((0.35f * exp((-(_e582) * _e584))) * _e588) * (0.2f + (0.8f * clamp((dot(_e590, _e591) + 0.3f), 0f, 1f))))));
    to[0u] = _e601.x;
    to[1u] = _e601.y;
    to[2u] = _e601.z;
    let _e608 = ds;
    inside = (1f - smoothstep(-0.0015f, 0.0015f, _e608));
    let _e611 = col;
    let _e614 = clamp(_e611, vec3(0f), vec3(1f));
    let _e616 = film[3u];
    let _e621 = to;
    let _e622 = inside;
    return mix(vec4<f32>(_e614.x, _e614.y, _e614.z, _e616), _e621, vec4(_e622));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.bead = params.bead;
    uniforms.creases = params.creases;
    uniforms.heat = params.heat;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
