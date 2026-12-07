// Adapted from gl-transitions@3.7.0 (Simmer)
struct Params {
    density: f32,
    gloss: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    density: f32,
    gloss: f32,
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
    let _e95 = (*v);
    let _e96 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e95 - (floor((_e95 / _e96)) * _e96)))));
}

fn hash2(p: ptr<function, vec2<f32>>) -> vec2<f32> {
    var p3_: vec3<f32>;

    let _e96 = (*p);
    p3_ = fract((_e96.xyx * vec3<f32>(0.1031f, 0.103f, 0.0973f)));
    let _e100 = p3_;
    let _e101 = p3_;
    let _e106 = p3_;
    p3_ = (_e106 + vec3(dot(_e100, (_e101.yzx + vec3(33.33f)))));
    let _e109 = p3_;
    let _e111 = p3_;
    let _e114 = p3_;
    return fract(((_e109.xx + _e111.yz) * _e114.zy));
}

fn simmer(w: ptr<function, vec2<f32>>, reveal: ptr<function, f32>, ramp: ptr<function, f32>) -> vec4<f32> {
    var h: f32;
    var hs: vec4<f32>;
    var cov: f32;
    var k: i32;
    var fk: f32;
    var v_1: vec2<f32>;
    var i: vec2<f32>;
    var ix: vec4<f32>;
    var iy: vec4<f32>;
    var first: vec2<f32>;
    var last: vec2<f32>;
    var y: i32;
    var x: i32;
    var o: vec2<f32>;
    var on: f32;
    var ons: vec4<f32>;
    var c: vec2<f32>;
    var born: f32;
    var param: vec2<f32>;
    var grow: f32;
    var t: f32;
    var d: vec2<f32>;
    var param_1: vec2<f32>;
    var l2_: f32;
    var l: f32;
    var s: f32;
    var param_2: vec2<f32>;
    var R: f32;
    var l2s: vec4<f32>;
    var rad: f32;
    var ls: vec4<f32>;
    var z: f32;
    var zs: vec4<f32>;
    var x1_: f32;
    var x1s: vec4<f32>;
    var u: f32;
    var fade: f32;
    var ringR: f32;
    var ringW: f32;
    var x2_: f32;
    var x2s: vec4<f32>;
    var jet: f32;
    var phi_305_: bool;
    var phi_410_: bool;
    var phi_411_: bool;
    var phi_657_: bool;

    h = 0f;
    hs = vec4<f32>(0f, 0f, 0f, 0f);
    cov = 0f;
    k = 0i;
    loop {
        let _e139 = k;
        if (_e139 < 3i) {
            let _e141 = k;
            fk = f32(_e141);
            let _e144 = uniforms.progress;
            let _e146 = fk;
            if ((0.86f * _e144) <= (0.01f + (0.13f * _e146))) {
                let _e150 = h;
                h = max(_e150, 0f);
                let _e152 = hs;
                hs = max(_e152, vec4(0f));
                break;
            }
            let _e155 = (*w);
            let _e156 = fk;
            v_1 = (_e155 + (vec2<f32>(0.37f, 0.61f) * _e156));
            let _e159 = v_1;
            i = floor(_e159);
            let _e162 = v_1[0u];
            let _e167 = i[0u];
            ix = (floor((vec4(_e162) + vec4<f32>(0.018f, -0.018f, 0f, 0f))) - vec4(_e167));
            let _e171 = v_1[1u];
            let _e176 = i[1u];
            iy = (floor((vec4(_e171) + vec4<f32>(0f, 0f, 0.018f, -0.018f))) - vec4(_e176));
            let _e180 = ix[1u];
            let _e183 = iy[3u];
            first = (vec2<f32>(min(_e180, 0f), min(_e183, 0f)) - vec2(1f));
            let _e189 = ix[0u];
            let _e192 = iy[2u];
            last = (vec2<f32>(max(_e189, 0f), max(_e192, 0f)) + vec2(1f));
            y = 0i;
            loop {
                let _e197 = y;
                if (_e197 < 4i) {
                    x = 0i;
                    loop {
                        let _e199 = x;
                        if (_e199 < 4i) {
                            let _e201 = first;
                            let _e202 = x;
                            let _e204 = y;
                            o = (_e201 + vec2<f32>(f32(_e202), f32(_e204)));
                            let _e209 = o[0u];
                            let _e211 = last[0u];
                            let _e212 = (_e209 > _e211);
                            phi_305_ = _e212;
                            if !(_e212) {
                                let _e215 = o[1u];
                                let _e217 = last[1u];
                                phi_305_ = (_e215 > _e217);
                            }
                            let _e220 = phi_305_;
                            if _e220 {
                                continue;
                            }
                            let _e222 = o[0u];
                            let _e225 = o[1u];
                            on = step(max(abs(_e222), abs(_e225)), 1f);
                            let _e230 = o[0u];
                            let _e231 = ix;
                            let _e236 = o[1u];
                            let _e237 = iy;
                            ons = step(max(abs((vec4(_e230) - _e231)), abs((vec4(_e236) - _e237))), vec4<f32>(1f, 1f, 1f, 1f));
                            let _e243 = i;
                            let _e244 = o;
                            c = (_e243 + _e244);
                            let _e246 = fk;
                            let _e249 = c;
                            let _e252 = fk;
                            param = ((_e249 + vec2(3f)) + vec2((5f * _e252)));
                            let _e256 = hash2((&param));
                            born = ((0.01f + (0.13f * _e246)) + (0.26f * _e256.y));
                            let _e261 = uniforms.progress;
                            let _e263 = born;
                            grow = clamp((((0.86f * _e261) - _e263) / 0.16f), 0f, 1f);
                            let _e268 = uniforms.progress;
                            let _e270 = born;
                            t = (((0.86f * _e268) - _e270) - 0.16f);
                            let _e273 = t;
                            if (_e273 < 0f) {
                                let _e275 = h;
                                let _e276 = h;
                                let _e278 = on;
                                h = mix(_e275, max(_e276, 0f), _e278);
                                let _e280 = hs;
                                let _e281 = hs;
                                let _e284 = ons;
                                hs = mix(_e280, max(_e281, vec4(0f)), _e284);
                            }
                            let _e286 = grow;
                            if (_e286 <= 0f) {
                                continue;
                            }
                            let _e288 = t;
                            let _e289 = (_e288 > 0.2f);
                            phi_411_ = _e289;
                            if _e289 {
                                let _e290 = on;
                                let _e291 = (_e290 < 0.5f);
                                phi_410_ = _e291;
                                if !(_e291) {
                                    let _e293 = cov;
                                    let _e294 = (*reveal);
                                    let _e296 = (*ramp);
                                    phi_410_ = (((_e293 * _e294) + _e296) > 0.56f);
                                }
                                let _e300 = phi_410_;
                                phi_411_ = _e300;
                            }
                            let _e302 = phi_411_;
                            if _e302 {
                                continue;
                            }
                            let _e303 = v_1;
                            let _e304 = c;
                            let _e308 = c;
                            let _e309 = fk;
                            param_1 = (_e308 + vec2((31f * _e309)));
                            let _e313 = hash2((&param_1));
                            d = (((_e303 - _e304) - vec2(0.2f)) - (_e313 * 0.6f));
                            let _e316 = d;
                            let _e317 = d;
                            l2_ = dot(_e316, _e317);
                            let _e319 = l2_;
                            l = sqrt(_e319);
                            let _e321 = t;
                            let _e323 = l;
                            if ((_e321 < 0f) && (_e323 > 0.94f)) {
                                continue;
                            }
                            let _e326 = c;
                            let _e329 = fk;
                            param_2 = ((_e326 + vec2(7f)) + vec2((13f * _e329)));
                            let _e333 = hash2((&param_2));
                            s = _e333.x;
                            let _e335 = s;
                            let _e337 = fk;
                            R = (mix(0.24f, 0.56f, _e335) * select(1f, 0.8f, (_e337 > 1.5f)));
                            let _e341 = l2_;
                            let _e343 = d[0u];
                            let _e345 = d[0u];
                            let _e348 = d[1u];
                            let _e350 = d[1u];
                            l2s = max(((vec4(_e341) + (vec4<f32>(_e343, -(_e345), _e348, -(_e350)) * 0.036f)) + vec4(0.000324f)), vec4(0f));
                            let _e360 = t;
                            if (_e360 < 0f) {
                                let _e362 = R;
                                let _e363 = grow;
                                rad = (_e362 * sqrt(_e363));
                                let _e366 = l;
                                let _e367 = rad;
                                if (_e366 > ((_e367 * 1.1f) + 0.32f)) {
                                    continue;
                                }
                                let _e371 = l2s;
                                ls = sqrt(_e371);
                                let _e373 = l2_;
                                let _e374 = rad;
                                let _e375 = rad;
                                z = max((1f - (_e373 / max((_e374 * _e375), 0.0001f))), 0f);
                                let _e381 = l2s;
                                let _e382 = rad;
                                let _e383 = rad;
                                zs = max((vec4(1f) - (_e381 / vec4(max((_e382 * _e383), 0.0001f)))), vec4(0f));
                                let _e392 = l;
                                let _e393 = rad;
                                x1_ = ((_e392 - (_e393 * 1.1f)) / 0.08f);
                                let _e397 = ls;
                                let _e398 = rad;
                                x1s = ((_e397 - vec4((_e398 * 1.1f))) / vec4(0.08f));
                                let _e404 = h;
                                let _e405 = h;
                                let _e406 = rad;
                                let _e408 = z;
                                let _e411 = z;
                                let _e415 = rad;
                                let _e417 = x1_;
                                let _e419 = x1_;
                                let _e424 = on;
                                h = mix(_e404, (max(_e405, (((_e406 * 1.25f) * sqrt(_e408)) * smoothstep(0f, 0.3f, _e411))) + ((0.05f * _e415) * exp((-(_e417) * _e419)))), _e424);
                                let _e426 = hs;
                                let _e427 = hs;
                                let _e428 = rad;
                                let _e430 = zs;
                                let _e433 = zs;
                                let _e439 = rad;
                                let _e441 = x1s;
                                let _e443 = x1s;
                                let _e448 = ons;
                                hs = mix(_e426, (max(_e427, ((sqrt(_e430) * (_e428 * 1.25f)) * smoothstep(vec4(0f), vec4(0.3f), _e433))) + (exp((-(_e441) * _e443)) * (0.05f * _e439))), _e448);
                            } else {
                                let _e450 = on;
                                let _e451 = l2_;
                                let _e453 = R;
                                let _e454 = R;
                                let _e456 = t;
                                let _e463 = cov;
                                cov = (_e463 + (_e450 * exp((-(_e451) / ((_e453 * _e454) * (0.35f + (6.5f * _e456)))))));
                                let _e465 = t;
                                u = clamp((_e465 / 0.2f), 0f, 1f);
                                let _e468 = u;
                                let _e470 = u;
                                fade = ((1f - _e468) * (1f - _e470));
                                let _e473 = R;
                                let _e474 = u;
                                ringR = (_e473 * (0.95f + (1.1f * sqrt(_e474))));
                                let _e479 = u;
                                ringW = (0.1f + (0.1f * _e479));
                                let _e482 = fade;
                                let _e483 = (_e482 > 0f);
                                phi_657_ = _e483;
                                if _e483 {
                                    let _e484 = l;
                                    let _e485 = ringR;
                                    let _e486 = ringW;
                                    let _e489 = R;
                                    phi_657_ = (_e484 < max((_e485 + (3.2f * _e486)), (2.2f * _e489)));
                                }
                                let _e494 = phi_657_;
                                if _e494 {
                                    let _e495 = l;
                                    let _e496 = ringR;
                                    let _e498 = ringW;
                                    x2_ = ((_e495 - _e496) / _e498);
                                    let _e500 = l2s;
                                    let _e502 = ringR;
                                    let _e505 = ringW;
                                    x2s = ((sqrt(_e500) - vec4(_e502)) / vec4(_e505));
                                    let _e508 = on;
                                    let _e509 = R;
                                    let _e511 = fade;
                                    let _e513 = x2_;
                                    let _e515 = x2_;
                                    let _e519 = l2_;
                                    let _e521 = R;
                                    let _e522 = R;
                                    let _e530 = h;
                                    h = (_e530 + (((_e508 * _e509) * _e511) * ((0.6f * exp((-(_e513) * _e515))) - (0.55f * exp((-(_e519) / ((_e521 * _e522) * 0.45f)))))));
                                    let _e532 = ons;
                                    let _e533 = R;
                                    let _e535 = fade;
                                    let _e537 = x2s;
                                    let _e539 = x2s;
                                    let _e543 = l2s;
                                    let _e545 = R;
                                    let _e546 = R;
                                    let _e555 = hs;
                                    hs = (_e555 + (((_e532 * _e533) * _e535) * ((exp((-(_e537) * _e539)) * 0.6f) - (exp((-(_e543) / vec4(((_e545 * _e546) * 0.45f)))) * 0.55f))));
                                }
                                let _e557 = u;
                                let _e559 = u;
                                jet = (smoothstep(0f, 0.25f, _e557) * (1f - smoothstep(0.3f, 0.6f, _e559)));
                                let _e563 = jet;
                                let _e565 = l;
                                let _e566 = R;
                                if ((_e563 > 0f) && (_e565 < _e566)) {
                                    let _e569 = on;
                                    let _e570 = R;
                                    let _e573 = jet;
                                    let _e575 = l2_;
                                    let _e577 = R;
                                    let _e578 = R;
                                    let _e584 = h;
                                    h = (_e584 + ((((_e569 * _e570) * 1.1f) * _e573) * exp((-(_e575) / ((_e577 * _e578) * 0.06f)))));
                                    let _e586 = ons;
                                    let _e587 = R;
                                    let _e590 = jet;
                                    let _e592 = l2s;
                                    let _e594 = R;
                                    let _e595 = R;
                                    let _e602 = hs;
                                    hs = (_e602 + ((((_e586 * _e587) * 1.1f) * _e590) * exp((-(_e592) / vec4(((_e594 * _e595) * 0.06f))))));
                                }
                            }
                            continue;
                        } else {
                            break;
                        }
                        continuing {
                            let _e604 = x;
                            x = (_e604 + 1i);
                        }
                    }
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e606 = y;
                    y = (_e606 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e608 = k;
            k = (_e608 + 1i);
        }
    }
    let _e610 = h;
    let _e611 = cov;
    let _e612 = hs;
    let _e614 = hs;
    let _e618 = ((_e612.xz - _e614.yw) / vec2(0.036f));
    return vec4<f32>(_e610, _e611, _e618.x, _e618.y);
}

fn noise(p_1: ptr<function, vec2<f32>>) -> f32 {
    var i_1: vec2<f32>;
    var f: vec2<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<f32>;
    var param_5: vec2<f32>;
    var param_6: vec2<f32>;

    let _e101 = (*p_1);
    i_1 = floor(_e101);
    let _e103 = (*p_1);
    let _e104 = i_1;
    f = (_e103 - _e104);
    let _e106 = f;
    let _e107 = f;
    let _e109 = f;
    f = ((_e106 * _e107) * (vec2(3f) - (_e109 * 2f)));
    let _e114 = i_1;
    param_3 = _e114;
    let _e115 = hash2((&param_3));
    let _e117 = i_1;
    param_4 = (_e117 + vec2<f32>(1f, 0f));
    let _e119 = hash2((&param_4));
    let _e122 = f[0u];
    let _e124 = i_1;
    param_5 = (_e124 + vec2<f32>(0f, 1f));
    let _e126 = hash2((&param_5));
    let _e128 = i_1;
    param_6 = (_e128 + vec2<f32>(1f, 1f));
    let _e130 = hash2((&param_6));
    let _e133 = f[0u];
    let _e136 = f[1u];
    return mix(mix(_e115.x, _e119.x, _e122), mix(_e126.x, _e130.x, _e133), _e136);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p_2: f32;
    var asp: vec2<f32>;
    var q: vec2<f32>;
    var g: f32;
    var w_1: vec2<f32>;
    var param_7: vec2<f32>;
    var param_8: vec2<f32>;
    var reveal_1: f32;
    var ramp_1: f32;
    var s_1: vec4<f32>;
    var param_9: vec2<f32>;
    var param_10: f32;
    var param_11: f32;
    var grad: vec2<f32>;
    var n: vec3<f32>;
    var m: f32;
    var bend: vec2<f32>;
    var st: vec2<f32>;
    var param_12: vec2<f32>;
    var a: vec4<f32>;
    var param_13: vec2<f32>;
    var b: vec4<f32>;
    var param_14: vec2<f32>;
    var col: vec4<f32>;
    var r: vec3<f32>;
    var win: f32;
    var rim: f32;
    var L: vec3<f32>;
    var dif: f32;
    var lit: vec3<f32>;
    var seam: f32;
    var local: vec4<f32>;

    let _e128 = uniforms.progress;
    p_2 = _e128;
    let _e130 = uniforms.ratio;
    asp = vec2<f32>(_e130, 1f);
    let _e132 = (*uv_2);
    let _e135 = asp;
    q = ((_e132 - vec2(0.5f)) * _e135);
    let _e137 = p_2;
    let _e139 = p_2;
    g = (smoothstep(0f, 0.14f, _e137) * (1f - smoothstep(0.8f, 1f, _e139)));
    let _e143 = q;
    let _e145 = uniforms.density;
    w_1 = (_e143 * _e145);
    let _e147 = g;
    let _e149 = w_1;
    let _e151 = p_2;
    param_7 = ((_e149 * 1.7f) + vec2((_e151 * 5f)));
    let _e155 = noise((&param_7));
    let _e156 = w_1;
    let _e158 = p_2;
    param_8 = (((_e156 * 1.7f) - vec2((_e158 * 5f))) + vec2(9f));
    let _e164 = noise((&param_8));
    let _e169 = w_1;
    w_1 = (_e169 + ((vec2<f32>(_e155, _e164) - vec2(0.5f)) * (0.12f * _e147)));
    let _e171 = p_2;
    reveal_1 = smoothstep(0f, 0.1f, _e171);
    let _e173 = p_2;
    ramp_1 = (smoothstep(0.52f, 0.86f, _e173) * 1.1f);
    let _e176 = w_1;
    param_9 = _e176;
    let _e177 = reveal_1;
    param_10 = _e177;
    let _e178 = ramp_1;
    param_11 = _e178;
    let _e179 = simmer((&param_9), (&param_10), (&param_11));
    s_1 = _e179;
    let _e180 = s_1;
    grad = _e180.zw;
    let _e182 = grad;
    let _e183 = grad;
    grad = (_e182 / vec2((1f + (0.25f * length(_e183)))));
    let _e189 = grad;
    let _e191 = g;
    let _e192 = (-(_e189) * _e191);
    n = normalize(vec3<f32>(_e192.x, _e192.y, 1f));
    let _e198 = s_1[1u];
    let _e199 = reveal_1;
    let _e201 = ramp_1;
    m = smoothstep(0.44f, 0.56f, ((_e198 * _e199) + _e201));
    let _e204 = n;
    let _e209 = uniforms.density;
    let _e212 = g;
    bend = (((-(_e204.xy) * 0.22f) / vec2(_e209)) * _e212);
    let _e214 = q;
    let _e215 = bend;
    let _e218 = asp;
    param_12 = (((_e214 + (_e215 * 0.6f)) / _e218) + vec2(0.5f));
    let _e222 = mirror((&param_12));
    st = _e222;
    let _e223 = st;
    param_13 = _e223;
    let _e224 = getFromColor((&param_13));
    a = _e224;
    let _e225 = st;
    param_14 = _e225;
    let _e226 = getToColor((&param_14));
    b = _e226;
    let _e227 = a;
    let _e230 = a[3u];
    let _e231 = (_e227.xyz * _e230);
    let _e233 = a[3u];
    let _e238 = b;
    let _e241 = b[3u];
    let _e242 = (_e238.xyz * _e241);
    let _e244 = b[3u];
    let _e249 = m;
    col = mix(vec4<f32>(_e231.x, _e231.y, _e231.z, _e233), vec4<f32>(_e242.x, _e242.y, _e242.z, _e244), vec4(_e249));
    let _e252 = n;
    r = reflect(vec3<f32>(0f, 0f, -1f), _e252);
    let _e255 = r[1u];
    let _e258 = r[1u];
    let _e263 = r[0u];
    let _e267 = r[0u];
    win = (((smoothstep(0.35f, 0.55f, _e255) * (1f - smoothstep(0.8f, 0.98f, _e258))) * smoothstep(-0.95f, -0.8f, _e263)) * (1f - smoothstep(0f, 0.12f, _e267)));
    let _e272 = r[0u];
    let _e274 = r[1u];
    rim = smoothstep(0.55f, 0.95f, (_e272 - (0.5f * _e274)));
    L = vec3<f32>(-0.4617571f, 0.5541085f, 0.69263566f);
    let _e278 = n;
    let _e279 = L;
    dif = (0.45f + (0.75f * max(dot(_e278, _e279), 0f)));
    let _e284 = col;
    let _e286 = dif;
    let _e288 = s_1[0u];
    let _e294 = uniforms.gloss;
    let _e296 = col[3u];
    let _e298 = win;
    let _e300 = rim;
    lit = ((_e284.xyz * (_e286 + (0.25f * max(_e288, 0f)))) + ((vec3((0.42f * _e298)) + (vec3<f32>(0.8f, 0.9f, 1f) * (0.18f * _e300))) * (_e294 * _e296)));
    let _e307 = m;
    let _e308 = m;
    seam = ((_e307 * (1f - _e308)) * 4f);
    let _e312 = seam;
    let _e315 = lit;
    lit = (_e315 * (1f - (0.25f * _e312)));
    let _e317 = col;
    let _e319 = lit;
    let _e320 = g;
    let _e322 = mix(_e317.xyz, _e319, vec3(_e320));
    col[0u] = _e322.x;
    col[1u] = _e322.y;
    col[2u] = _e322.z;
    let _e330 = col[3u];
    if (_e330 > 0f) {
        let _e332 = col;
        let _e335 = col[3u];
        let _e339 = min((_e332.xyz / vec3(_e335)), vec3(1f));
        let _e341 = col[3u];
        local = vec4<f32>(_e339.x, _e339.y, _e339.z, _e341);
    } else {
        local = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e346 = local;
    return _e346;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.density = params.density;
    uniforms.gloss = params.gloss;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
