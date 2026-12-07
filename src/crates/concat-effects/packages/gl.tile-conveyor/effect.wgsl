// Adapted from gl-transitions@3.7.0 (TileConveyor)
struct Params {
    order: f32,
    gap: f32,
    shading: f32,
    tray: vec4<f32>,
    track: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    order: i32,
    gap: f32,
    shading: f32,
    tray: vec4<f32>,
    track: vec4<f32>,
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

fn mirror(v: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e53 = (*v);
    return (vec2(1f) - abs((vec2(1f) - abs(_e53))));
}

fn sdBox(p: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>, r: ptr<function, f32>) -> f32 {
    var q: vec2<f32>;

    let _e56 = (*p);
    let _e58 = (*b);
    let _e60 = (*r);
    q = ((abs(_e56) - _e58) + vec2(_e60));
    let _e63 = q;
    let _e68 = q[0u];
    let _e70 = q[1u];
    let _e74 = (*r);
    return ((length(max(_e63, vec2(0f))) + min(max(_e68, _e70), 0f)) - _e74);
}

fn turns(a: ptr<function, vec2<f32>>, c: ptr<function, vec2<f32>>, b_1: ptr<function, vec2<f32>>) -> f32 {
    let _e55 = (*c);
    let _e56 = (*a);
    (*a) = (_e56 - _e55);
    let _e58 = (*c);
    let _e59 = (*b_1);
    (*b_1) = (_e59 - _e58);
    let _e62 = (*a)[0u];
    let _e64 = (*b_1)[1u];
    let _e67 = (*a)[1u];
    let _e69 = (*b_1)[0u];
    return abs(((_e62 * _e64) - (_e67 * _e69)));
}

fn sdSegment(p_1: ptr<function, vec2<f32>>, a_1: ptr<function, vec2<f32>>, b_2: ptr<function, vec2<f32>>) -> f32 {
    var pa: vec2<f32>;
    var ba: vec2<f32>;

    let _e57 = (*p_1);
    let _e58 = (*a_1);
    pa = (_e57 - _e58);
    let _e60 = (*b_2);
    let _e61 = (*a_1);
    ba = (_e60 - _e61);
    let _e63 = pa;
    let _e64 = ba;
    let _e65 = pa;
    let _e66 = ba;
    let _e68 = ba;
    let _e69 = ba;
    return length((_e63 - (_e64 * clamp((dot(_e65, _e66) / dot(_e68, _e69)), 0f, 1f))));
}

fn cellAt(d: ptr<function, f32>, n: ptr<function, f32>) -> vec2<f32> {
    var p_2: vec2<f32>;
    var t: f32;
    var s: f32;
    var i: i32;
    var rx: f32;
    var ry: f32;

    let _e60 = (*d);
    if (_e60 < 0f) {
        return vec2<f32>(-1f, 0f);
    }
    let _e62 = (*d);
    let _e63 = (*n);
    let _e64 = (*n);
    if (_e62 > ((_e63 * _e64) - 0.5f)) {
        let _e68 = (*n);
        return vec2<f32>(_e68, 0f);
    }
    p_2 = vec2<f32>(0f, 0f);
    let _e70 = (*d);
    t = _e70;
    s = 1f;
    i = 0i;
    loop {
        let _e71 = i;
        if (_e71 < 3i) {
            let _e73 = s;
            let _e74 = (*n);
            if (_e73 < _e74) {
                let _e76 = t;
                let _e78 = floor((_e76 / 2f));
                rx = (_e78 - (floor((_e78 / 2f)) * 2f));
                let _e83 = t;
                let _e88 = rx;
                ry = abs(((_e83 - (floor((_e83 / 2f)) * 2f)) - _e88));
                let _e91 = ry;
                if (_e91 < 0.5f) {
                    let _e93 = rx;
                    if (_e93 > 0.5f) {
                        let _e95 = s;
                        let _e97 = p_2;
                        p_2 = (vec2((_e95 - 1f)) - _e97);
                    }
                    let _e100 = p_2;
                    p_2 = _e100.yx;
                }
                let _e102 = s;
                let _e103 = rx;
                let _e104 = ry;
                let _e107 = p_2;
                p_2 = (_e107 + (vec2<f32>(_e103, _e104) * _e102));
                let _e109 = t;
                t = floor((_e109 / 4f));
                let _e112 = s;
                s = (_e112 * 2f);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e114 = i;
            i = (_e114 + 1i);
        }
    }
    let _e116 = p_2;
    return _e116;
}

fn indexAt(c_1: ptr<function, vec2<f32>>, n_1: ptr<function, f32>) -> f32 {
    var d_1: f32;
    var p_3: vec2<f32>;
    var s_1: f32;
    var i_1: i32;
    var rx_1: f32;
    var ry_1: f32;
    var local: f32;

    d_1 = 0f;
    let _e61 = (*c_1);
    p_3 = _e61;
    let _e62 = (*n_1);
    s_1 = (_e62 / 2f);
    i_1 = 0i;
    loop {
        let _e64 = i_1;
        if (_e64 < 3i) {
            let _e66 = s_1;
            if (_e66 >= 1f) {
                let _e69 = p_3[0u];
                let _e70 = s_1;
                let _e72 = floor((_e69 / _e70));
                rx_1 = (_e72 - (floor((_e72 / 2f)) * 2f));
                let _e78 = p_3[1u];
                let _e79 = s_1;
                let _e81 = floor((_e78 / _e79));
                ry_1 = (_e81 - (floor((_e81 / 2f)) * 2f));
                let _e86 = s_1;
                let _e87 = s_1;
                let _e89 = rx_1;
                if (_e89 > 0.5f) {
                    let _e91 = ry_1;
                    local = (3f - _e91);
                } else {
                    let _e93 = ry_1;
                    local = _e93;
                }
                let _e94 = local;
                let _e96 = d_1;
                d_1 = (_e96 + ((_e86 * _e87) * _e94));
                let _e98 = ry_1;
                if (_e98 < 0.5f) {
                    let _e100 = rx_1;
                    if (_e100 > 0.5f) {
                        let _e102 = (*n_1);
                        let _e104 = p_3;
                        p_3 = (vec2((_e102 - 1f)) - _e104);
                    }
                    let _e107 = p_3;
                    p_3 = _e107.yx;
                }
                let _e109 = s_1;
                s_1 = (_e109 / 2f);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e111 = i_1;
            i_1 = (_e111 + 1i);
        }
    }
    let _e113 = d_1;
    return _e113;
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var n_2: f32;
    var N: f32;
    var asp: vec2<f32>;
    var open: f32;
    var q_1: f32;
    var D: f32;
    var K: f32;
    var f: f32;
    var g: vec2<f32>;
    var cell: vec2<f32>;
    var dc: f32;
    var param: vec2<f32>;
    var param_1: f32;
    var px: f32;
    var hs: f32;
    var radius: f32;
    var gs: vec2<f32>;
    var tw: f32;
    var cc: vec2<f32>;
    var dl: f32;
    var param_2: f32;
    var param_3: f32;
    var param_4: vec2<f32>;
    var param_5: vec2<f32>;
    var param_6: vec2<f32>;
    var param_7: f32;
    var param_8: f32;
    var param_9: vec2<f32>;
    var param_10: vec2<f32>;
    var param_11: vec2<f32>;
    var col: vec4<f32>;
    var shadow: f32;
    var acc: vec4<f32>;
    var alpha: f32;
    var i_2: i32;
    var nc: vec2<f32>;
    var entry: bool;
    var k: f32;
    var local_1: f32;
    var param_12: vec2<f32>;
    var param_13: f32;
    var j: f32;
    var c1_: vec2<f32>;
    var param_14: f32;
    var param_15: f32;
    var lc: vec2<f32>;
    var lp: vec2<f32>;
    var lim: f32;
    var h: f32;
    var param_16: f32;
    var param_17: f32;
    var param_18: vec2<f32>;
    var param_19: vec2<f32>;
    var param_20: vec2<f32>;
    var param_21: f32;
    var param_22: f32;
    var param_23: vec2<f32>;
    var param_24: vec2<f32>;
    var param_25: vec2<f32>;
    var local_2: f32;
    var hb: vec2<f32>;
    var sd: f32;
    var param_26: vec2<f32>;
    var param_27: vec2<f32>;
    var param_28: f32;
    var fade: f32;
    var param_29: vec2<f32>;
    var param_30: vec2<f32>;
    var param_31: f32;
    var cover: f32;
    var src: vec2<f32>;
    var local_3: f32;
    var param_32: f32;
    var param_33: f32;
    var suv: vec2<f32>;
    var param_34: vec2<f32>;
    var c_2: vec4<f32>;
    var local_4: vec4<f32>;
    var param_35: vec2<f32>;
    var param_36: vec2<f32>;
    var rim: f32;
    var lit: f32;
    var phi_542_: bool;
    var phi_564_: bool;
    var phi_565_: bool;

    let _e136 = uniforms.order;
    n_2 = floor((exp2(clamp(f32(_e136), 1f, 3f)) + 0.5f));
    let _e142 = n_2;
    let _e143 = n_2;
    N = (_e142 * _e143);
    let _e146 = uniforms.ratio;
    asp = vec2<f32>(_e146, 1f);
    let _e149 = uniforms.progress;
    let _e152 = uniforms.progress;
    open = (smoothstep(0f, 0.12f, _e149) * (1f - smoothstep(0.88f, 1f, _e152)));
    let _e157 = uniforms.progress;
    q_1 = clamp(((_e157 - 0.07f) / 0.86f), 0f, 1f);
    let _e161 = N;
    let _e162 = q_1;
    let _e163 = q_1;
    let _e164 = q_1;
    let _e166 = q_1;
    D = (_e161 * mix(_e162, ((_e163 * _e164) * (3f - (2f * _e166))), 0.7f));
    let _e172 = D;
    K = floor(_e172);
    let _e174 = D;
    let _e175 = K;
    f = (_e174 - _e175);
    let _e177 = f;
    let _e182 = f;
    f = (_e182 - ((0.5f * sin((6.2831855f * _e177))) / 6.2831855f));
    let _e184 = (*uv_2);
    let _e185 = n_2;
    g = (_e184 * _e185);
    let _e187 = g;
    let _e189 = n_2;
    cell = clamp(floor(_e187), vec2(0f), vec2((_e189 - 1f)));
    let _e194 = cell;
    param = _e194;
    let _e195 = n_2;
    param_1 = _e195;
    let _e196 = indexAt((&param), (&param_1));
    dc = _e196;
    let _e197 = n_2;
    px = (0.0016f * _e197);
    let _e200 = uniforms.gap;
    let _e203 = open;
    hs = (0.5f - ((0.5f * clamp(_e200, 0.05f, 0.4f)) * _e203));
    let _e206 = open;
    radius = (0.1f * _e206);
    let _e208 = g;
    let _e209 = asp;
    gs = (_e208 * _e209);
    let _e212 = uniforms.ratio;
    tw = (0.1f * min(_e212, 1f));
    let _e215 = cell;
    let _e218 = asp;
    cc = ((_e215 + vec2(0.5f)) * _e218);
    let _e220 = dc;
    param_2 = (_e220 - 1f);
    let _e222 = n_2;
    param_3 = _e222;
    let _e223 = cellAt((&param_2), (&param_3));
    let _e226 = asp;
    let _e228 = gs;
    param_4 = _e228;
    let _e229 = cc;
    param_5 = _e229;
    param_6 = ((_e223 + vec2(0.5f)) * _e226);
    let _e230 = sdSegment((&param_4), (&param_5), (&param_6));
    let _e231 = dc;
    param_7 = (_e231 + 1f);
    let _e233 = n_2;
    param_8 = _e233;
    let _e234 = cellAt((&param_7), (&param_8));
    let _e237 = asp;
    let _e239 = gs;
    param_9 = _e239;
    let _e240 = cc;
    param_10 = _e240;
    param_11 = ((_e234 + vec2(0.5f)) * _e237);
    let _e241 = sdSegment((&param_9), (&param_10), (&param_11));
    dl = min(_e230, _e241);
    let _e244 = uniforms.tray;
    let _e246 = uniforms.track;
    let _e247 = tw;
    let _e248 = px;
    let _e250 = tw;
    let _e251 = px;
    let _e253 = dl;
    let _e256 = tw;
    let _e258 = dl;
    col = mix(_e244, _e246, vec4(((1f - smoothstep((_e247 - _e248), (_e250 + _e251), _e253)) * (0.65f + (0.35f * smoothstep(0f, (0.35f * _e256), _e258))))));
    shadow = 0f;
    acc = vec4<f32>(0f, 0f, 0f, 0f);
    alpha = 0f;
    i_2 = 0i;
    loop {
        let _e265 = i_2;
        if (_e265 < 9i) {
            let _e267 = cell;
            let _e268 = i_2;
            let _e269 = f32(_e268);
            let _e274 = i_2;
            nc = ((_e267 + vec2<f32>((_e269 - (floor((_e269 / 3f)) * 3f)), floor((f32(_e274) / 3f)))) - vec2(1f));
            let _e283 = nc[0u];
            let _e284 = (_e283 == -1f);
            phi_542_ = _e284;
            if _e284 {
                let _e286 = nc[1u];
                phi_542_ = (_e286 == 0f);
            }
            let _e289 = phi_542_;
            entry = _e289;
            let _e290 = entry;
            let _e291 = !(_e290);
            phi_565_ = _e291;
            if _e291 {
                let _e293 = nc[0u];
                let _e295 = nc[1u];
                let _e297 = (min(_e293, _e295) < 0f);
                phi_564_ = _e297;
                if !(_e297) {
                    let _e300 = nc[0u];
                    let _e302 = nc[1u];
                    let _e304 = n_2;
                    phi_564_ = (max(_e300, _e302) > (_e304 - 1f));
                }
                let _e308 = phi_564_;
                phi_565_ = _e308;
            }
            let _e310 = phi_565_;
            if _e310 {
                continue;
            }
            let _e311 = entry;
            if _e311 {
                local_1 = -1f;
            } else {
                let _e312 = nc;
                param_12 = _e312;
                let _e313 = n_2;
                param_13 = _e313;
                let _e314 = indexAt((&param_12), (&param_13));
                local_1 = _e314;
            }
            let _e315 = local_1;
            k = _e315;
            let _e316 = k;
            let _e317 = K;
            j = (_e316 - _e317);
            let _e319 = j;
            let _e320 = N;
            if (_e319 < -(_e320)) {
                continue;
            }
            let _e323 = k;
            param_14 = (_e323 + 1f);
            let _e325 = n_2;
            param_15 = _e325;
            let _e326 = cellAt((&param_14), (&param_15));
            c1_ = _e326;
            let _e327 = g;
            let _e330 = nc;
            let _e331 = c1_;
            let _e332 = f;
            lc = ((_e327 - vec2(0.5f)) - mix(_e330, _e331, vec2(_e332)));
            let _e336 = lc;
            let _e337 = asp;
            lp = (_e336 * _e337);
            let _e339 = f;
            let _e341 = f;
            let _e349 = open;
            lim = mix(0.5f, (0.25f + (0.5f * (sqrt((((_e339 - 0.5f) * (_e341 - 0.5f)) + 0.0025f)) - 0.05f))), _e349);
            let _e351 = k;
            param_16 = (_e351 - 1f);
            let _e353 = n_2;
            param_17 = _e353;
            let _e354 = cellAt((&param_16), (&param_17));
            param_18 = _e354;
            let _e355 = nc;
            param_19 = _e355;
            let _e356 = c1_;
            param_20 = _e356;
            let _e357 = turns((&param_18), (&param_19), (&param_20));
            let _e358 = k;
            param_21 = (_e358 + 2f);
            let _e360 = n_2;
            param_22 = _e360;
            let _e361 = cellAt((&param_21), (&param_22));
            let _e362 = nc;
            param_23 = _e362;
            let _e363 = c1_;
            param_24 = _e363;
            param_25 = _e361;
            let _e364 = turns((&param_23), (&param_24), (&param_25));
            if (max(_e357, _e364) > 0.5f) {
                let _e367 = hs;
                let _e368 = lim;
                local_2 = min(_e367, _e368);
            } else {
                let _e370 = hs;
                local_2 = _e370;
            }
            let _e371 = local_2;
            h = _e371;
            let _e372 = h;
            let _e373 = asp;
            let _e375 = px;
            let _e377 = open;
            let _e380 = k;
            let _e382 = k;
            let _e383 = N;
            hb = ((_e373 * _e372) + vec2((((3f * _e375) * (1f - _e377)) * select(-1f, 1f, ((_e380 >= 0f) && (_e382 < _e383))))));
            let _e390 = radius;
            let _e391 = h;
            let _e393 = lp;
            param_26 = _e393;
            let _e394 = hb;
            param_27 = _e394;
            param_28 = (_e390 * _e391);
            let _e395 = sdBox((&param_26), (&param_27), (&param_28));
            sd = _e395;
            let _e397 = lc[0u];
            let _e400 = lc[1u];
            fade = (1f - smoothstep(0.4f, 0.5f, max(abs(_e397), abs(_e400))));
            let _e405 = shadow;
            let _e406 = open;
            let _e407 = fade;
            let _e409 = lp;
            let _e411 = radius;
            let _e412 = h;
            param_29 = (_e409 - vec2<f32>(0.04f, -0.06f));
            let _e414 = hb;
            param_30 = _e414;
            param_31 = (_e411 * _e412);
            let _e415 = sdBox((&param_29), (&param_30), (&param_31));
            shadow = max(_e405, ((_e406 * _e407) * (1f - smoothstep(-0.04f, 0.12f, _e415))));
            let _e420 = px;
            let _e422 = px;
            let _e423 = sd;
            cover = (1f - smoothstep(-(_e420), _e422, _e423));
            let _e426 = cover;
            if (_e426 <= 0f) {
                continue;
            }
            let _e428 = j;
            if (_e428 >= 0f) {
                let _e430 = j;
                local_3 = _e430;
            } else {
                let _e431 = j;
                let _e432 = N;
                local_3 = (_e431 + _e432);
            }
            let _e434 = local_3;
            param_32 = _e434;
            let _e435 = n_2;
            param_33 = _e435;
            let _e436 = cellAt((&param_32), (&param_33));
            src = _e436;
            let _e437 = src;
            let _e440 = lp;
            let _e442 = h;
            let _e443 = asp;
            let _e447 = n_2;
            param_34 = (((_e437 + vec2(0.5f)) + ((_e440 * 0.5f) / (_e443 * _e442))) / vec2(_e447));
            let _e450 = mirror((&param_34));
            suv = _e450;
            let _e451 = j;
            if (_e451 >= 0f) {
                let _e453 = suv;
                param_35 = _e453;
                let _e454 = getFromColor((&param_35));
                local_4 = _e454;
            } else {
                let _e455 = suv;
                param_36 = _e455;
                let _e456 = getToColor((&param_36));
                local_4 = _e456;
            }
            let _e457 = local_4;
            c_2 = _e457;
            let _e458 = sd;
            rim = (1f - smoothstep(0f, 0.05f, -(_e458)));
            let _e462 = lp;
            let _e463 = hb;
            lit = dot(normalize(((_e462 / _e463) + vec2(0.00001f))), vec2<f32>(-0.7071f, 0.7071f));
            let _e470 = uniforms.shading;
            let _e471 = open;
            let _e473 = rim;
            let _e475 = lit;
            let _e477 = rim;
            let _e483 = c_2;
            let _e485 = (_e483.xyz * (1f + ((_e470 * _e471) * (((_e473 * 0.35f) * _e475) - (0.08f * (1f - _e477))))));
            c_2[0u] = _e485.x;
            c_2[1u] = _e485.y;
            c_2[2u] = _e485.z;
            let _e492 = acc;
            let _e493 = c_2;
            let _e494 = cover;
            acc = mix(_e492, _e493, vec4(_e494));
            let _e497 = alpha;
            let _e498 = cover;
            alpha = mix(_e497, 1f, _e498);
            continue;
        } else {
            break;
        }
        continuing {
            let _e500 = i_2;
            i_2 = (_e500 + 1i);
        }
    }
    let _e503 = uniforms.shading;
    let _e505 = shadow;
    let _e508 = col;
    let _e510 = (_e508.xyz * (1f - ((0.6f * _e503) * _e505)));
    col[0u] = _e510.x;
    col[1u] = _e510.y;
    col[2u] = _e510.z;
    let _e517 = col;
    let _e518 = acc;
    let _e519 = alpha;
    let _e523 = alpha;
    return mix(_e517, (_e518 / vec4(max(_e519, 0.0001f))), vec4(_e523));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.order = i32(round(params.order));
    uniforms.gap = params.gap;
    uniforms.shading = params.shading;
    uniforms.tray = params.tray;
    uniforms.track = params.track;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
