// Adapted from gl-transitions@3.7.0 (Bite)
struct Params {
    bites: f32,
    jolt: f32,
    shading: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    bites: i32,
    jolt: f32,
    shading: f32,
}

var<private> uniforms: GlUniforms;


fn getToColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn hash2(p: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e86 = (*p);
    p3_ = fract((_e86.xyx * 0.1031f));
    let _e90 = p3_;
    let _e91 = p3_;
    let _e96 = p3_;
    p3_ = (_e96 + vec3(dot(_e90, (_e91.yzx + vec3(33.33f)))));
    let _e100 = p3_[0u];
    let _e102 = p3_[1u];
    let _e105 = p3_[2u];
    return fract(((_e100 + _e102) * _e105));
}

fn noise(p_1: ptr<function, vec2<f32>>) -> f32 {
    var i: vec2<f32>;
    var f: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;

    let _e91 = (*p_1);
    i = floor(_e91);
    let _e93 = (*p_1);
    let _e94 = i;
    f = (_e93 - _e94);
    let _e96 = f;
    let _e97 = f;
    let _e99 = f;
    f = ((_e96 * _e97) * (vec2(3f) - (_e99 * 2f)));
    let _e104 = i;
    param = _e104;
    let _e105 = hash2((&param));
    let _e106 = i;
    param_1 = (_e106 + vec2<f32>(1f, 0f));
    let _e108 = hash2((&param_1));
    let _e110 = f[0u];
    let _e112 = i;
    param_2 = (_e112 + vec2<f32>(0f, 1f));
    let _e114 = hash2((&param_2));
    let _e115 = i;
    param_3 = (_e115 + vec2<f32>(1f, 1f));
    let _e117 = hash2((&param_3));
    let _e119 = f[0u];
    let _e122 = f[1u];
    return mix(mix(_e105, _e108, _e110), mix(_e114, _e117, _e119), _e122);
}

fn getFromColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn mirror(v: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e85 = (*v);
    let _e86 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e85 - (floor((_e85 / _e86)) * _e86)))));
}

fn gl_hash(n: ptr<function, f32>) -> f32 {
    let _e85 = (*n);
    (*n) = fract((_e85 * 0.1031f));
    let _e88 = (*n);
    let _e90 = (*n);
    (*n) = (_e90 * (_e88 + 33.33f));
    let _e92 = (*n);
    let _e93 = (*n);
    let _e95 = (*n);
    (*n) = (_e95 * (_e92 + _e93));
    let _e97 = (*n);
    return fract(_e97);
}

fn scale_u0028_() -> f32 {
    let _e85 = uniforms.ratio;
    return min(_e85, 1f);
}

fn biteCount_u0028_() -> f32 {
    let _e85 = uniforms.bites;
    return clamp(f32(_e85), 1f, 9f);
}

fn biteRadius(k: ptr<function, f32>) -> f32 {
    let _e85 = (*k);
    let _e87 = biteCount_u0028_();
    let _e90 = scale_u0028_();
    return ((0.28f + ((0.22f * _e85) / _e87)) * _e90);
}

fn biteDir(k_1: ptr<function, f32>) -> vec2<f32> {
    var a: f32;

    let _e86 = (*k_1);
    a = ((2.39996f * _e86) + 0.6f);
    let _e89 = a;
    let _e91 = a;
    return vec2<f32>(cos(_e89), sin(_e91));
}

fn biteCenter(k_2: ptr<function, f32>) -> vec2<f32> {
    var d: vec2<f32>;
    var param_4: f32;
    var h: vec2<f32>;
    var e: f32;
    var r: f32;
    var param_5: f32;

    let _e91 = (*k_2);
    param_4 = _e91;
    let _e92 = biteDir((&param_4));
    d = _e92;
    let _e94 = uniforms.ratio;
    h = vec2<f32>((0.5f * _e94), 0.5f);
    let _e98 = h[0u];
    let _e100 = d[0u];
    let _e105 = h[1u];
    let _e107 = d[1u];
    e = min((_e98 / max(abs(_e100), 0.0001f)), (_e105 / max(abs(_e107), 0.0001f)));
    let _e112 = (*k_2);
    param_5 = _e112;
    let _e113 = biteRadius((&param_5));
    r = _e113;
    let _e114 = h;
    let _e115 = d;
    let _e116 = e;
    let _e117 = r;
    let _e119 = r;
    let _e120 = (*k_2);
    let _e122 = biteCount_u0028_();
    return (_e114 + (_e115 * ((_e116 + _e117) - (_e119 * (0.55f + ((0.6f * _e120) / _e122))))));
}

fn growth(t0_: ptr<function, f32>) -> f32 {
    var t: f32;

    let _e87 = uniforms.progress;
    let _e88 = (*t0_);
    t = (1f - clamp(((_e87 - _e88) / 0.06f), 0f, 1f));
    let _e93 = t;
    let _e94 = t;
    let _e96 = t;
    let _e101 = uniforms.progress;
    let _e102 = (*t0_);
    let _e104 = (*t0_);
    return ((0.92f * (1f - ((_e93 * _e94) * _e96))) + (0.08f * clamp(((_e101 - _e102) / (0.74f - _e104)), 0f, 1f)));
}

fn teeth(d_1: ptr<function, vec2<f32>>, r_1: ptr<function, f32>, seed: ptr<function, f32>) -> f32 {
    var n_1: vec2<f32>;
    var lobes: f32;
    var local: f32;
    var param_6: vec2<f32>;

    let _e91 = (*d_1);
    let _e92 = (*d_1);
    n_1 = (_e91 / vec2(max(length(_e92), 0.00001f)));
    let _e98 = (*d_1)[1u];
    let _e100 = (*d_1)[0u];
    if (abs(_e100) < 0.000001f) {
        local = 0.000001f;
    } else {
        let _e104 = (*d_1)[0u];
        local = _e104;
    }
    let _e105 = local;
    let _e108 = (*seed);
    lobes = abs(sin(((atan2(_e98, _e105) * 12f) + _e108)));
    let _e112 = (*d_1);
    let _e114 = (*r_1);
    let _e115 = lobes;
    let _e118 = n_1;
    let _e120 = (*seed);
    param_6 = ((_e118 * 9f) + vec2((_e120 * 3.7f)));
    let _e124 = noise((&param_6));
    return (length(_e112) - (_e114 * ((1f + (0.04f * _e115)) + (0.03f * _e124))));
}

fn biteStart(k_3: ptr<function, f32>) -> f32 {
    let _e85 = (*k_3);
    let _e87 = biteCount_u0028_();
    return (0.04f + ((_e85 * 0.7f) / _e87));
}

fn kick(tau: ptr<function, f32>, toward: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e86 = (*tau);
    let _e88 = (*tau);
    let _e94 = (*tau);
    let _e98 = (*toward);
    return (_e98 * ((step(0f, _e86) * exp((-(max(_e88, 0f)) * 28f))) * sin((_e94 * 85f))));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var s: f32;
    var P: vec2<f32>;
    var hc: vec2<f32>;
    var off: vec2<f32>;
    var cl: vec2<f32>;
    var rl: f32;
    var tl: f32;
    var lastGrowth: f32;
    var shake: vec2<f32>;
    var param_7: f32;
    var param_8: vec2<f32>;
    var k_4: i32;
    var fk: f32;
    var param_9: f32;
    var param_10: f32;
    var param_11: f32;
    var param_12: vec2<f32>;
    var Q: vec2<f32>;
    var dm: f32;
    var param_13: vec2<f32>;
    var param_14: f32;
    var param_15: f32;
    var sh: f32;
    var param_16: vec2<f32>;
    var param_17: f32;
    var param_18: f32;
    var crumbUV: vec2<f32>;
    var crumbShade: f32;
    var ca: f32;
    var k_5: i32;
    var fk_1: f32;
    var t0_1: f32;
    var param_19: f32;
    var g: f32;
    var param_20: f32;
    var c: vec2<f32>;
    var param_21: f32;
    var r_2: f32;
    var param_22: f32;
    var param_23: vec2<f32>;
    var param_24: f32;
    var param_25: f32;
    var param_26: vec2<f32>;
    var param_27: f32;
    var param_28: f32;
    var tau_1: f32;
    var inward: vec2<f32>;
    var base: f32;
    var j: i32;
    var fj: f32;
    var h1_: f32;
    var param_29: f32;
    var h2_: f32;
    var param_30: f32;
    var h3_: f32;
    var param_31: f32;
    var a_1: f32;
    var o: vec2<f32>;
    var pos: vec2<f32>;
    var sz: f32;
    var rot: f32;
    var q: vec2<f32>;
    var cd: f32;
    var m: f32;
    var a_2: vec4<f32>;
    var param_32: vec2<f32>;
    var param_33: vec2<f32>;
    var rimW: f32;
    var rim: f32;
    var param_34: vec2<f32>;
    var b: vec4<f32>;
    var param_35: vec2<f32>;
    var caster: f32;
    var param_36: vec2<f32>;
    var param_37: vec2<f32>;
    var cover: f32;
    var col: vec4<f32>;
    var cr: vec4<f32>;
    var param_38: vec2<f32>;
    var param_39: vec2<f32>;
    var local_1: vec4<f32>;

    let _e166 = scale_u0028_();
    s = _e166;
    let _e168 = (*uv_2)[0u];
    let _e170 = uniforms.ratio;
    let _e173 = (*uv_2)[1u];
    P = vec2<f32>((_e168 * _e170), _e173);
    let _e176 = uniforms.ratio;
    hc = vec2<f32>((0.5f * _e176), 0.5f);
    let _e179 = s;
    off = (vec2<f32>(0.012f, -0.02f) * _e179);
    let _e181 = s;
    cl = vec2<f32>((-0.12f * _e181), 0.9f);
    let _e185 = uniforms.ratio;
    let _e187 = cl;
    rl = (length((vec2<f32>(_e185, 0f) - _e187)) + 0.1f);
    let _e192 = uniforms.progress;
    tl = (1f - clamp(((_e192 - 0.74f) / 0.26f), 0f, 1f));
    let _e197 = tl;
    let _e198 = tl;
    lastGrowth = (1f - (_e197 * _e198));
    let _e202 = uniforms.progress;
    let _e204 = cl;
    let _e205 = hc;
    param_7 = (_e202 - 0.74f);
    param_8 = normalize((_e204 - _e205));
    let _e208 = kick((&param_7), (&param_8));
    shake = _e208;
    k_4 = 0i;
    loop {
        let _e209 = k_4;
        if (_e209 < 9i) {
            let _e211 = k_4;
            fk = f32(_e211);
            let _e213 = fk;
            let _e214 = biteCount_u0028_();
            if (_e213 >= _e214) {
                break;
            }
            let _e217 = uniforms.progress;
            let _e218 = fk;
            param_9 = _e218;
            let _e219 = biteStart((&param_9));
            let _e221 = fk;
            param_10 = _e221;
            let _e222 = biteDir((&param_10));
            param_11 = (_e217 - _e219);
            param_12 = _e222;
            let _e223 = kick((&param_11), (&param_12));
            let _e224 = shake;
            shake = (_e224 + _e223);
            continue;
        } else {
            break;
        }
        continuing {
            let _e226 = k_4;
            k_4 = (_e226 + 1i);
        }
    }
    let _e228 = P;
    let _e229 = shake;
    let _e232 = uniforms.jolt;
    let _e234 = s;
    Q = (_e228 - (((_e229 * 0.018f) * _e232) * _e234));
    let _e237 = Q;
    let _e238 = cl;
    let _e240 = rl;
    let _e241 = lastGrowth;
    param_13 = (_e237 - _e238);
    param_14 = (_e240 * _e241);
    param_15 = 3f;
    let _e243 = teeth((&param_13), (&param_14), (&param_15));
    let _e244 = lastGrowth;
    dm = (_e243 + (0.05f * (1f - _e244)));
    let _e248 = Q;
    let _e249 = off;
    let _e251 = cl;
    let _e253 = rl;
    let _e254 = lastGrowth;
    param_16 = ((_e248 - _e249) - _e251);
    param_17 = (_e253 * _e254);
    param_18 = 3f;
    let _e256 = teeth((&param_16), (&param_17), (&param_18));
    let _e257 = lastGrowth;
    sh = (_e256 + (0.05f * (1f - _e257)));
    crumbUV = vec2<f32>(0f, 0f);
    crumbShade = 1f;
    ca = 0f;
    k_5 = 0i;
    loop {
        let _e261 = k_5;
        if (_e261 < 9i) {
            let _e263 = k_5;
            fk_1 = f32(_e263);
            let _e265 = fk_1;
            let _e266 = biteCount_u0028_();
            if (_e265 >= _e266) {
                break;
            }
            let _e268 = fk_1;
            param_19 = _e268;
            let _e269 = biteStart((&param_19));
            t0_1 = _e269;
            let _e271 = uniforms.progress;
            let _e272 = t0_1;
            if (_e271 < _e272) {
                break;
            }
            let _e274 = t0_1;
            param_20 = _e274;
            let _e275 = growth((&param_20));
            g = _e275;
            let _e276 = fk_1;
            param_21 = _e276;
            let _e277 = biteCenter((&param_21));
            c = _e277;
            let _e278 = fk_1;
            param_22 = _e278;
            let _e279 = biteRadius((&param_22));
            r_2 = _e279;
            let _e280 = dm;
            let _e281 = Q;
            let _e282 = c;
            let _e284 = r_2;
            let _e285 = g;
            param_23 = (_e281 - _e282);
            param_24 = (_e284 * _e285);
            let _e287 = fk_1;
            param_25 = _e287;
            let _e288 = teeth((&param_23), (&param_24), (&param_25));
            let _e289 = g;
            dm = min(_e280, (_e288 + (0.05f * (1f - _e289))));
            let _e294 = sh;
            let _e295 = Q;
            let _e296 = off;
            let _e298 = c;
            let _e300 = r_2;
            let _e301 = g;
            param_26 = ((_e295 - _e296) - _e298);
            param_27 = (_e300 * _e301);
            let _e303 = fk_1;
            param_28 = _e303;
            let _e304 = teeth((&param_26), (&param_27), (&param_28));
            let _e305 = g;
            sh = min(_e294, (_e304 + (0.05f * (1f - _e305))));
            let _e311 = uniforms.progress;
            let _e312 = t0_1;
            tau_1 = (_e311 - _e312);
            let _e314 = tau_1;
            let _e316 = tau_1;
            if ((_e314 > 0f) && (_e316 < 0.26f)) {
                let _e319 = hc;
                let _e320 = c;
                inward = (_e319 - _e320);
                let _e323 = inward[1u];
                let _e325 = inward[0u];
                base = atan2(_e323, _e325);
                j = 0i;
                loop {
                    let _e327 = j;
                    if (_e327 < 5i) {
                        let _e329 = j;
                        fj = f32(_e329);
                        let _e331 = fk_1;
                        let _e333 = fj;
                        param_29 = ((_e331 * 7.13f) + (_e333 * 1.37f));
                        let _e336 = gl_hash((&param_29));
                        h1_ = _e336;
                        let _e337 = fk_1;
                        let _e339 = fj;
                        param_30 = (((_e337 * 3.71f) + (_e339 * 5.19f)) + 11f);
                        let _e343 = gl_hash((&param_30));
                        h2_ = _e343;
                        let _e344 = fk_1;
                        let _e346 = fj;
                        param_31 = (((_e344 * 9.17f) + (_e346 * 2.31f)) + 23f);
                        let _e350 = gl_hash((&param_31));
                        h3_ = _e350;
                        let _e351 = base;
                        let _e352 = h1_;
                        a_1 = (_e351 + ((_e352 - 0.5f) * 1.6f));
                        let _e356 = c;
                        let _e357 = a_1;
                        let _e359 = a_1;
                        let _e362 = r_2;
                        let _e364 = g;
                        o = (_e356 + (((vec2<f32>(cos(_e357), sin(_e359)) * _e362) * _e364) * 0.98f));
                        let _e368 = o;
                        let _e369 = h2_;
                        let _e372 = h3_;
                        let _e375 = tau_1;
                        let _e377 = s;
                        let _e380 = tau_1;
                        let _e382 = tau_1;
                        pos = ((_e368 + ((vec2<f32>(((_e369 - 0.5f) * 0.5f), (0.25f * _e372)) * _e375) * _e377)) - vec2<f32>(0f, ((3.2f * _e380) * _e382)));
                        let _e386 = h3_;
                        let _e389 = s;
                        sz = ((0.007f + (0.01f * _e386)) * _e389);
                        let _e391 = h2_;
                        let _e393 = tau_1;
                        let _e394 = h1_;
                        rot = ((_e391 * 6.283f) + ((_e393 * (_e394 - 0.5f)) * 30f));
                        let _e399 = rot;
                        let _e401 = rot;
                        let _e403 = rot;
                        let _e406 = rot;
                        let _e411 = Q;
                        let _e412 = pos;
                        q = (mat2x2<f32>(vec2<f32>(cos(_e399), sin(_e401)), vec2<f32>(-(sin(_e403)), cos(_e406))) * (_e411 - _e412));
                        let _e415 = q;
                        let _e418 = q[0u];
                        let _e421 = q[1u];
                        let _e426 = sz;
                        cd = (mix(length(_e415), max(abs(_e418), abs((_e421 * 1.3f))), 0.6f) - _e426);
                        let _e428 = cd;
                        let _e431 = tau_1;
                        let _e434 = tau_1;
                        m = (((1f - smoothstep(-0.0015f, 0.0015f, _e428)) * smoothstep(0f, 0.06f, _e431)) * (1f - smoothstep(0.156f, 0.26f, _e434)));
                        let _e438 = m;
                        let _e439 = ca;
                        if (_e438 > _e439) {
                            let _e441 = m;
                            ca = _e441;
                            let _e442 = o;
                            let _e444 = uniforms.ratio;
                            crumbUV = (_e442 / vec2<f32>(_e444, 1f));
                            let _e448 = q[1u];
                            let _e450 = sz;
                            crumbShade = (0.62f + (0.3f * clamp((0.5f + ((0.5f * _e448) / _e450)), 0f, 1f)));
                        }
                        continue;
                    } else {
                        break;
                    }
                    continuing {
                        let _e456 = j;
                        j = (_e456 + 1i);
                    }
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e458 = k_5;
            k_5 = (_e458 + 1i);
        }
    }
    let _e460 = Q;
    let _e462 = uniforms.ratio;
    param_32 = (_e460 / vec2<f32>(_e462, 1f));
    let _e465 = mirror((&param_32));
    param_33 = _e465;
    let _e466 = getFromColor((&param_33));
    a_2 = _e466;
    let _e467 = s;
    rimW = (0.016f * _e467);
    let _e469 = rimW;
    let _e470 = dm;
    rim = (1f - smoothstep(0f, _e469, _e470));
    let _e474 = uniforms.shading;
    let _e476 = rim;
    let _e478 = rim;
    let _e480 = Q;
    param_34 = (_e480 * 60f);
    let _e482 = noise((&param_34));
    let _e487 = a_2;
    let _e489 = (_e487.xyz * (1f - ((((_e474 * 0.55f) * _e476) * _e478) * (0.7f + (0.3f * _e482)))));
    a_2[0u] = _e489.x;
    a_2[1u] = _e489.y;
    a_2[2u] = _e489.z;
    let _e496 = (*uv_2);
    param_35 = _e496;
    let _e497 = getToColor((&param_35));
    b = _e497;
    let _e498 = Q;
    let _e499 = off;
    let _e502 = uniforms.ratio;
    param_36 = ((_e498 - _e499) / vec2<f32>(_e502, 1f));
    let _e505 = mirror((&param_36));
    param_37 = _e505;
    let _e506 = getFromColor((&param_37));
    caster = _e506.w;
    let _e509 = uniforms.shading;
    let _e511 = caster;
    let _e513 = sh;
    let _e517 = b;
    let _e519 = (_e517.xyz * (1f - (((_e509 * 0.5f) * _e511) * smoothstep(-0.035f, 0.01f, _e513))));
    b[0u] = _e519.x;
    b[1u] = _e519.y;
    b[2u] = _e519.z;
    let _e526 = dm;
    cover = clamp(((_e526 * 400f) + 0.5f), 0f, 1f);
    let _e530 = b;
    let _e533 = b[3u];
    let _e534 = (_e530.xyz * _e533);
    let _e536 = b[3u];
    let _e541 = a_2;
    let _e544 = a_2[3u];
    let _e545 = (_e541.xyz * _e544);
    let _e547 = a_2[3u];
    let _e552 = cover;
    col = mix(vec4<f32>(_e534.x, _e534.y, _e534.z, _e536), vec4<f32>(_e545.x, _e545.y, _e545.z, _e547), vec4(_e552));
    let _e555 = crumbUV;
    param_38 = _e555;
    let _e556 = mirror((&param_38));
    param_39 = _e556;
    let _e557 = getFromColor((&param_39));
    cr = _e557;
    let _e558 = ca;
    let _e560 = cr[3u];
    cr[3u] = (_e560 * _e558);
    let _e563 = cr;
    let _e565 = crumbShade;
    let _e568 = cr[3u];
    let _e569 = ((_e563.xyz * _e565) * _e568);
    let _e571 = cr[3u];
    let _e576 = col;
    let _e578 = cr[3u];
    col = (vec4<f32>(_e569.x, _e569.y, _e569.z, _e571) + (_e576 * (1f - _e578)));
    let _e583 = col[3u];
    if (_e583 > 0f) {
        let _e585 = col;
        let _e588 = col[3u];
        let _e590 = (_e585.xyz / vec3(_e588));
        let _e592 = col[3u];
        local_1 = vec4<f32>(_e590.x, _e590.y, _e590.z, _e592);
    } else {
        local_1 = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e597 = local_1;
    return _e597;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.bites = i32(round(params.bites));
    uniforms.jolt = params.jolt;
    uniforms.shading = params.shading;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
