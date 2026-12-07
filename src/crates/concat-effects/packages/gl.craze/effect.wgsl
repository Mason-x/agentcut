// Adapted from gl-transitions@3.7.0 (Craze)
struct Params {
    levels: f32,
    shadow: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    levels: i32,
    shadow: f32,
}

var<private> uniforms: GlUniforms;


fn getToColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn gl_hash(n: ptr<function, f32>) -> f32 {
    let _e63 = (*n);
    (*n) = fract((_e63 * 0.1031f));
    let _e66 = (*n);
    let _e68 = (*n);
    (*n) = (_e68 * (_e66 + 33.33f));
    let _e70 = (*n);
    let _e71 = (*n);
    let _e73 = (*n);
    (*n) = (_e73 * (_e70 + _e71));
    let _e75 = (*n);
    return fract(_e75);
}

fn crackTime(j: ptr<function, i32>, L: ptr<function, i32>) -> f32 {
    var lv: i32;
    var k: i32;
    var i: i32;
    var param: f32;
    var phi_165_: bool;

    let _e68 = (*L);
    lv = (_e68 - 1i);
    let _e70 = (*j);
    k = _e70;
    i = 0i;
    loop {
        let _e71 = i;
        if (_e71 < 4i) {
            let _e73 = k;
            let _e74 = (_e73 > 0i);
            phi_165_ = _e74;
            if _e74 {
                let _e75 = k;
                let _e76 = k;
                phi_165_ = ((_e75 - (2i * (_e76 / 2i))) == 0i);
            }
            let _e82 = phi_165_;
            if _e82 {
                let _e83 = k;
                k = (_e83 / 2i);
                let _e85 = lv;
                lv = (_e85 - 1i);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e87 = i;
            i = (_e87 + 1i);
        }
    }
    let _e89 = lv;
    let _e92 = (*L);
    let _e96 = (*j);
    param = (f32(_e96) * 3.7f);
    let _e99 = gl_hash((&param));
    return ((0.12f + ((0.36f * f32(_e89)) / f32(_e92))) + (0.04f * _e99));
}

fn crackFront(j_1: ptr<function, i32>, L_1: ptr<function, i32>) -> f32 {
    var param_1: i32;
    var param_2: i32;

    let _e67 = uniforms.progress;
    let _e68 = (*j_1);
    param_1 = _e68;
    let _e69 = (*L_1);
    param_2 = _e69;
    let _e70 = crackTime((&param_1), (&param_2));
    return (1f - (clamp((((_e67 - _e70) + 0.06f) / 0.06f), 0f, 1f) * 1.02f));
}

fn getFromColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn zigzag(x: ptr<function, f32>) -> f32 {
    var i_1: f32;
    var param_3: f32;
    var param_4: f32;

    let _e66 = (*x);
    i_1 = floor(_e66);
    let _e68 = i_1;
    param_3 = _e68;
    let _e69 = gl_hash((&param_3));
    let _e70 = i_1;
    param_4 = (_e70 + 1f);
    let _e72 = gl_hash((&param_4));
    let _e73 = (*x);
    let _e74 = i_1;
    return mix(_e69, _e72, (_e73 - _e74));
}

fn jag(j_2: ptr<function, i32>, y: ptr<function, f32>) -> f32 {
    var s: f32;
    var param_5: f32;
    var param_6: f32;

    let _e67 = (*j_2);
    s = (f32(_e67) * 7.13f);
    let _e70 = (*y);
    let _e72 = s;
    param_5 = ((_e70 * 7f) + _e72);
    let _e74 = zigzag((&param_5));
    let _e77 = (*y);
    let _e79 = s;
    param_6 = ((_e77 * 23f) + _e79);
    let _e81 = zigzag((&param_6));
    return ((0.022f * (_e74 - 0.5f)) + (0.012f * (_e81 - 0.5f)));
}

fn gapW(j_3: ptr<function, i32>, L_2: ptr<function, i32>, fN: ptr<function, f32>) -> f32 {
    var t: f32;
    var param_7: i32;
    var param_8: i32;

    let _e69 = uniforms.progress;
    let _e70 = (*j_3);
    param_7 = _e70;
    let _e71 = (*L_2);
    param_8 = _e71;
    let _e72 = crackTime((&param_7), (&param_8));
    t = max((_e69 - _e72), 0f);
    let _e76 = uniforms.ratio;
    let _e78 = (*L_2);
    let _e81 = t;
    let _e87 = t;
    let _e89 = (*fN);
    return ((((0.09f * _e76) / f32(_e78)) * (1f - exp((-(_e81) * 9f)))) + ((1.12f * _e87) / _e89));
}

fn ease(x_1: ptr<function, f32>) -> f32 {
    let _e63 = (*x_1);
    (*x_1) = clamp(_e63, 0f, 1f);
    let _e65 = (*x_1);
    let _e66 = (*x_1);
    let _e68 = (*x_1);
    return ((_e65 * _e66) * (3f - (2f * _e68)));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var L_3: i32;
    var local: i32;
    var local_1: i32;
    var N: i32;
    var local_2: i32;
    var local_3: i32;
    var fN_1: f32;
    var X: f32;
    var p: f32;
    var first: f32;
    var param_9: i32;
    var param_10: i32;
    var strain: f32;
    var param_11: f32;
    var param_12: f32;
    var shadeIn: f32;
    var total: f32;
    var j_4: i32;
    var param_13: i32;
    var param_14: i32;
    var param_15: f32;
    var w: f32;
    var x_2: f32;
    var col: vec4<f32>;
    var cov: f32;
    var shade: f32;
    var i_2: i32;
    var fi: f32;
    var t0_: f32;
    var param_16: f32;
    var ft: f32;
    var fall: f32;
    var a: f32;
    var param_17: f32;
    var sw: f32;
    var piv: vec2<f32>;
    var s_1: i32;
    var o: vec2<f32>;
    var local_4: vec2<f32>;
    var d: vec2<f32>;
    var u: f32;
    var y_1: f32;
    var lo: f32;
    var local_5: f32;
    var param_18: i32;
    var param_19: f32;
    var hi: f32;
    var local_6: f32;
    var param_20: i32;
    var param_21: f32;
    var sharp: f32;
    var m: f32;
    var q: vec2<f32>;
    var c: vec4<f32>;
    var param_22: vec2<f32>;
    var k_1: i32;
    var j_5: i32;
    var cx: f32;
    var param_23: i32;
    var param_24: f32;
    var dl: f32;
    var open: f32;
    var param_25: i32;
    var param_26: i32;
    var param_27: f32;
    var line: f32;
    var param_28: i32;
    var param_29: i32;
    var add: f32;
    var local_7: f32;
    var param_30: i32;
    var param_31: i32;
    var param_32: f32;
    var to: vec4<f32>;
    var param_33: vec2<f32>;

    let _e139 = uniforms.levels;
    if (_e139 < 1i) {
        local = 1i;
    } else {
        let _e142 = uniforms.levels;
        if (_e142 > 4i) {
            local_1 = 4i;
        } else {
            let _e145 = uniforms.levels;
            local_1 = _e145;
        }
        let _e146 = local_1;
        local = _e146;
    }
    let _e147 = local;
    L_3 = _e147;
    let _e148 = L_3;
    if (_e148 == 1i) {
        local_2 = 2i;
    } else {
        let _e150 = L_3;
        if (_e150 == 2i) {
            local_3 = 4i;
        } else {
            let _e152 = L_3;
            local_3 = select(16i, 8i, (_e152 == 3i));
        }
        let _e155 = local_3;
        local_2 = _e155;
    }
    let _e156 = local_2;
    N = _e156;
    let _e157 = N;
    fN_1 = f32(_e157);
    let _e160 = (*uv_2)[0u];
    let _e162 = uniforms.ratio;
    X = (_e160 * _e162);
    let _e165 = uniforms.progress;
    p = _e165;
    let _e166 = N;
    param_9 = (_e166 / 2i);
    let _e168 = L_3;
    param_10 = _e168;
    let _e169 = crackTime((&param_9), (&param_10));
    first = _e169;
    let _e170 = p;
    param_11 = (_e170 / 0.14f);
    let _e172 = ease((&param_11));
    let _e174 = p;
    let _e175 = first;
    param_12 = ((_e174 - _e175) / 0.1f);
    let _e178 = ease((&param_12));
    strain = ((0.07f * _e172) * (1f - _e178));
    let _e181 = p;
    let _e182 = first;
    shadeIn = clamp(((_e181 - _e182) * 8f), 0f, 1f);
    total = 0f;
    j_4 = 1i;
    loop {
        let _e186 = j_4;
        if (_e186 < 16i) {
            let _e188 = j_4;
            let _e189 = N;
            if (_e188 >= _e189) {
                break;
            }
            let _e191 = j_4;
            param_13 = _e191;
            let _e192 = L_3;
            param_14 = _e192;
            let _e193 = fN_1;
            param_15 = _e193;
            let _e194 = gapW((&param_13), (&param_14), (&param_15));
            let _e195 = total;
            total = (_e195 + _e194);
            continue;
        } else {
            break;
        }
        continuing {
            let _e197 = j_4;
            j_4 = (_e197 + 1i);
        }
    }
    let _e200 = uniforms.ratio;
    let _e201 = fN_1;
    w = (_e200 / _e201);
    let _e204 = uniforms.ratio;
    let _e207 = uniforms.ratio;
    let _e208 = strain;
    let _e211 = total;
    x_2 = ((0.5f * _e204) - (0.5f * ((_e207 * (1f + _e208)) + _e211)));
    col = vec4<f32>(0f, 0f, 0f, 0f);
    cov = 0f;
    shade = 0f;
    i_2 = 0i;
    loop {
        let _e215 = i_2;
        if (_e215 < 16i) {
            let _e217 = i_2;
            let _e218 = N;
            if (_e217 >= _e218) {
                break;
            }
            let _e220 = i_2;
            fi = f32(_e220);
            let _e222 = fi;
            let _e224 = fN_1;
            param_16 = ((_e222 * 1.7f) + _e224);
            let _e226 = gl_hash((&param_16));
            t0_ = (0.52f + (0.2f * _e226));
            let _e229 = p;
            let _e230 = t0_;
            let _e233 = t0_;
            ft = (max((_e229 - _e230), 0f) / (1f - _e233));
            let _e236 = ft;
            let _e238 = ft;
            fall = ((1.6f * _e236) * _e238);
            let _e240 = ft;
            let _e242 = ft;
            let _e244 = fi;
            let _e246 = fN_1;
            param_17 = ((_e244 * 5.3f) + _e246);
            let _e248 = gl_hash((&param_17));
            a = (((0.35f * _e240) * _e242) * (_e248 - 0.5f));
            let _e251 = w;
            let _e252 = strain;
            sw = (_e251 * (1f + _e252));
            let _e255 = x_2;
            let _e256 = sw;
            let _e259 = fall;
            piv = vec2<f32>((_e255 + (0.5f * _e256)), (0.5f - _e259));
            s_1 = 0i;
            loop {
                let _e262 = s_1;
                if (_e262 < 2i) {
                    let _e264 = s_1;
                    if (_e264 == 0i) {
                        let _e266 = ft;
                        local_4 = (vec2<f32>(0.012f, -0.018f) * (1f + (3f * _e266)));
                    } else {
                        local_4 = vec2<f32>(0f, 0f);
                    }
                    let _e270 = local_4;
                    o = _e270;
                    let _e271 = X;
                    let _e273 = (*uv_2)[1u];
                    let _e275 = piv;
                    let _e277 = o;
                    d = ((vec2<f32>(_e271, _e273) - _e275) - _e277);
                    let _e279 = a;
                    let _e282 = d[0u];
                    let _e284 = a;
                    let _e287 = d[1u];
                    let _e290 = a;
                    let _e294 = d[0u];
                    let _e296 = a;
                    let _e299 = d[1u];
                    d = vec2<f32>(((cos(_e279) * _e282) + (sin(_e284) * _e287)), ((-(sin(_e290)) * _e294) + (cos(_e296) * _e299)));
                    let _e304 = d[0u];
                    let _e305 = sw;
                    let _e308 = sw;
                    u = ((_e304 + (0.5f * _e305)) / _e308);
                    let _e311 = d[1u];
                    y_1 = (_e311 + 0.5f);
                    let _e313 = i_2;
                    if (_e313 == 0i) {
                        local_5 = -1f;
                    } else {
                        let _e315 = i_2;
                        param_18 = _e315;
                        let _e316 = y_1;
                        param_19 = _e316;
                        let _e317 = jag((&param_18), (&param_19));
                        let _e318 = w;
                        local_5 = (_e317 / _e318);
                    }
                    let _e320 = local_5;
                    lo = _e320;
                    let _e321 = i_2;
                    let _e322 = N;
                    if (_e321 == (_e322 - 1i)) {
                        local_6 = 2f;
                    } else {
                        let _e325 = i_2;
                        param_20 = (_e325 + 1i);
                        let _e327 = y_1;
                        param_21 = _e327;
                        let _e328 = jag((&param_20), (&param_21));
                        let _e329 = w;
                        local_6 = (1f + (_e328 / _e329));
                    }
                    let _e332 = local_6;
                    hi = _e332;
                    let _e333 = s_1;
                    sharp = select(400f, 50f, (_e333 == 0i));
                    let _e336 = u;
                    let _e337 = lo;
                    let _e339 = hi;
                    let _e340 = u;
                    let _e343 = sw;
                    let _e345 = sharp;
                    let _e348 = y_1;
                    let _e349 = y_1;
                    let _e352 = sharp;
                    m = clamp(min((((min((_e336 - _e337), (_e339 - _e340)) * _e343) * _e345) + 0.5f), ((min(_e348, (1f - _e349)) * _e352) + 1f)), 0f, 1f);
                    let _e357 = s_1;
                    if (_e357 == 0i) {
                        let _e359 = shade;
                        let _e360 = m;
                        let _e361 = shadeIn;
                        shade = max(_e359, (_e360 * _e361));
                    } else {
                        let _e364 = m;
                        if (_e364 > 0f) {
                            let _e366 = fi;
                            let _e367 = u;
                            let _e369 = fN_1;
                            let _e371 = y_1;
                            q = vec2<f32>(((_e366 + _e367) / _e369), _e371);
                            let _e373 = q;
                            param_22 = _e373;
                            let _e374 = getFromColor((&param_22));
                            c = _e374;
                            let _e375 = a;
                            let _e379 = c;
                            let _e381 = (_e379.xyz * (1f - (0.9f * abs(_e375))));
                            c[0u] = _e381.x;
                            c[1u] = _e381.y;
                            c[2u] = _e381.z;
                            k_1 = 0i;
                            loop {
                                let _e388 = k_1;
                                if (_e388 < 2i) {
                                    let _e390 = i_2;
                                    let _e391 = k_1;
                                    j_5 = (_e390 + _e391);
                                    let _e393 = j_5;
                                    let _e395 = j_5;
                                    let _e396 = N;
                                    if ((_e393 > 0i) && (_e395 < _e396)) {
                                        let _e399 = fi;
                                        let _e400 = fN_1;
                                        let _e402 = j_5;
                                        param_23 = _e402;
                                        let _e403 = y_1;
                                        param_24 = _e403;
                                        let _e404 = jag((&param_23), (&param_24));
                                        let _e406 = uniforms.ratio;
                                        let _e409 = k_1;
                                        let _e411 = fN_1;
                                        cx = (((_e399 / _e400) + (_e404 / _e406)) + (f32(_e409) / _e411));
                                        let _e415 = q[0u];
                                        let _e416 = cx;
                                        let _e420 = uniforms.ratio;
                                        dl = (abs((_e415 - _e416)) * _e420);
                                        let _e422 = j_5;
                                        param_25 = _e422;
                                        let _e423 = L_3;
                                        param_26 = _e423;
                                        let _e424 = fN_1;
                                        param_27 = _e424;
                                        let _e425 = gapW((&param_25), (&param_26), (&param_27));
                                        open = clamp((_e425 * 200f), 0f, 1f);
                                        let _e428 = dl;
                                        let _e431 = j_5;
                                        param_28 = _e431;
                                        let _e432 = L_3;
                                        param_29 = _e432;
                                        let _e433 = crackFront((&param_28), (&param_29));
                                        let _e434 = y_1;
                                        line = ((1f - smoothstep(0f, 0.006f, _e428)) * step(_e433, _e434));
                                        let _e437 = line;
                                        let _e439 = open;
                                        let _e443 = c;
                                        let _e445 = (_e443.xyz * (1f - ((0.6f * _e437) * (1f - _e439))));
                                        c[0u] = _e445.x;
                                        c[1u] = _e445.y;
                                        c[2u] = _e445.z;
                                        let _e452 = c;
                                        let _e454 = dl;
                                        let _e458 = open;
                                        let _e461 = mix(_e452.xyz, vec3<f32>(0.95f, 0.95f, 0.95f), vec3(((0.6f * (1f - smoothstep(0f, 0.005f, _e454))) * _e458)));
                                        c[0u] = _e461.x;
                                        c[1u] = _e461.y;
                                        c[2u] = _e461.z;
                                    }
                                    continue;
                                } else {
                                    break;
                                }
                                continuing {
                                    let _e468 = k_1;
                                    k_1 = (_e468 + 1i);
                                }
                            }
                            let _e470 = m;
                            let _e471 = cov;
                            add = min(_e470, (1f - _e471));
                            let _e474 = c;
                            let _e475 = add;
                            let _e477 = col;
                            col = (_e477 + (_e474 * _e475));
                            let _e479 = add;
                            let _e480 = cov;
                            cov = (_e480 + _e479);
                        }
                    }
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e482 = s_1;
                    s_1 = (_e482 + 1i);
                }
            }
            let _e484 = sw;
            let _e485 = i_2;
            let _e486 = N;
            if (_e485 < (_e486 - 1i)) {
                let _e489 = i_2;
                param_30 = (_e489 + 1i);
                let _e491 = L_3;
                param_31 = _e491;
                let _e492 = fN_1;
                param_32 = _e492;
                let _e493 = gapW((&param_30), (&param_31), (&param_32));
                local_7 = _e493;
            } else {
                local_7 = 0f;
            }
            let _e494 = local_7;
            let _e496 = x_2;
            x_2 = (_e496 + (_e484 + _e494));
            continue;
        } else {
            break;
        }
        continuing {
            let _e498 = i_2;
            i_2 = (_e498 + 1i);
        }
    }
    let _e500 = (*uv_2);
    param_33 = _e500;
    let _e501 = getToColor((&param_33));
    to = _e501;
    let _e503 = uniforms.shadow;
    let _e504 = shade;
    let _e507 = to;
    let _e509 = (_e507.xyz * (1f - (_e503 * _e504)));
    to[0u] = _e509.x;
    to[1u] = _e509.y;
    to[2u] = _e509.z;
    let _e516 = to;
    let _e517 = col;
    let _e518 = cov;
    let _e522 = cov;
    return mix(_e516, (_e517 / vec4(max(_e518, 0.0001f))), vec4(_e522));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.levels = i32(round(params.levels));
    uniforms.shadow = params.shadow;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
