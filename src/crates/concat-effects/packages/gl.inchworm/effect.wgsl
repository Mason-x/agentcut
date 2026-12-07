// Adapted from gl-transitions@3.7.0 (Inchworm)
struct Params {
    arch: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    arch: f32,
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

fn iwHump(x: ptr<function, f32>, a: ptr<function, f32>, span: ptr<function, f32>, h: ptr<function, f32>) -> f32 {
    var u: f32;
    var s: f32;

    let _e55 = (*x);
    let _e56 = (*a);
    let _e58 = (*span);
    u = clamp(((_e55 - _e56) / _e58), 0f, 1f);
    let _e61 = u;
    s = sin((3.1415927f * pow(_e61, 0.8f)));
    let _e65 = (*h);
    let _e66 = s;
    let _e68 = s;
    return ((_e65 * _e66) * _e68);
}

fn iwEase(x_1: ptr<function, f32>) -> f32 {
    let _e50 = (*x_1);
    (*x_1) = clamp(_e50, 0f, 1f);
    let _e52 = (*x_1);
    let _e53 = (*x_1);
    let _e55 = (*x_1);
    return ((_e52 * _e53) * (3f - (2f * _e55)));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var t: f32;
    var g: f32;
    var param: f32;
    var param_1: f32;
    var reach: f32;
    var param_2: f32;
    var a_1: f32;
    var span_1: f32;
    var h_1: f32;
    var eye: vec3<f32>;
    var ray: vec3<f32>;
    var s0_: f32;
    var sl: f32;
    var fl: f32;
    var param_3: f32;
    var param_4: f32;
    var param_5: f32;
    var param_6: f32;
    var sr: f32;
    var side: i32;
    var i: i32;
    var s_1: f32;
    var f: f32;
    var param_7: f32;
    var param_8: f32;
    var param_9: f32;
    var param_10: f32;
    var y: f32;
    var fr: f32;
    var param_11: f32;
    var param_12: f32;
    var param_13: f32;
    var param_14: f32;
    var i_1: i32;
    var sm: f32;
    var fm: f32;
    var param_15: f32;
    var param_16: f32;
    var param_17: f32;
    var param_18: f32;
    var sh: f32;
    var local: f32;
    var hit: vec3<f32>;
    var len: f32;
    var tot: f32;
    var prev: f32;
    var i_2: i32;
    var x_2: f32;
    var z: f32;
    var param_19: f32;
    var param_20: f32;
    var param_21: f32;
    var param_22: f32;
    var seg: f32;
    var e: f32;
    var dz: f32;
    var param_23: f32;
    var param_24: f32;
    var param_25: f32;
    var param_26: f32;
    var param_27: f32;
    var param_28: f32;
    var param_29: f32;
    var param_30: f32;
    var n: vec3<f32>;
    var light: f32;
    var sheet: vec4<f32>;
    var param_31: vec2<f32>;
    var cov: f32;
    var local_1: f32;
    var occ: f32;
    var i_3: i32;
    var z_1: f32;
    var x_3: f32;
    var y_1: f32;
    var inside: f32;
    var param_32: f32;
    var param_33: f32;
    var param_34: f32;
    var param_35: f32;
    var floorColor: vec4<f32>;
    var param_36: vec2<f32>;
    var ao: f32;
    var param_37: f32;
    var param_38: f32;
    var param_39: f32;
    var param_40: f32;

    let _e138 = uniforms.progress;
    t = (_e138 * 3f);
    let _e140 = t;
    param = (_e140 / 1.2f);
    let _e142 = iwEase((&param));
    let _e143 = t;
    param_1 = ((_e143 - 1.8f) / 1.2f);
    let _e146 = iwEase((&param_1));
    g = (_e142 + _e146);
    let _e148 = t;
    param_2 = ((_e148 - 0.8f) / 1.4f);
    let _e151 = iwEase((&param_2));
    reach = _e151;
    let _e152 = g;
    let _e155 = uniforms.ratio;
    let _e157 = g;
    a_1 = (((0.5f * _e152) * _e155) + (0.003f * _e157));
    let _e160 = reach;
    let _e164 = uniforms.ratio;
    let _e166 = a_1;
    span_1 = (((1f + (0.5f * _e160)) * _e164) - _e166);
    let _e169 = uniforms.arch;
    let _e172 = uniforms.ratio;
    let _e173 = span_1;
    let _e177 = uniforms.ratio;
    let _e178 = span_1;
    let _e181 = uniforms.ratio;
    h_1 = (((_e169 * 0.55f) * (_e172 - _e173)) * sqrt(((_e177 + _e178) / _e181)));
    let _e185 = h_1;
    let _e186 = h_1;
    h_1 = min((_e185 / (1f + (0.5f * _e186))), 1.2f);
    let _e192 = uniforms.ratio;
    eye = vec3<f32>((0.5f * _e192), -1f, 1.8f);
    let _e196 = (*uv_2)[0u];
    let _e198 = uniforms.ratio;
    let _e201 = (*uv_2)[1u];
    let _e203 = eye;
    ray = (vec3<f32>((_e196 * _e198), _e201, 0f) - _e203);
    let _e205 = h_1;
    let _e208 = eye[2u];
    s0_ = (1f - ((_e205 + 0.001f) / _e208));
    let _e211 = s0_;
    sl = _e211;
    let _e213 = eye[2u];
    let _e214 = s0_;
    let _e218 = eye[0u];
    let _e219 = s0_;
    let _e221 = ray[0u];
    param_3 = (_e218 + (_e219 * _e221));
    let _e224 = a_1;
    param_4 = _e224;
    let _e225 = span_1;
    param_5 = _e225;
    let _e226 = h_1;
    param_6 = _e226;
    let _e227 = iwHump((&param_3), (&param_4), (&param_5), (&param_6));
    fl = ((_e213 * (1f - _e214)) - _e227);
    sr = 1f;
    side = 0i;
    i = 1i;
    loop {
        let _e229 = i;
        if (_e229 <= 40i) {
            let _e231 = s0_;
            let _e232 = i;
            s_1 = mix(_e231, 1f, (f32(_e232) / 40f));
            let _e237 = eye[2u];
            let _e238 = s_1;
            let _e242 = eye[0u];
            let _e243 = s_1;
            let _e245 = ray[0u];
            param_7 = (_e242 + (_e243 * _e245));
            let _e248 = a_1;
            param_8 = _e248;
            let _e249 = span_1;
            param_9 = _e249;
            let _e250 = h_1;
            param_10 = _e250;
            let _e251 = iwHump((&param_7), (&param_8), (&param_9), (&param_10));
            f = ((_e237 * (1f - _e238)) - _e251);
            let _e254 = eye[1u];
            let _e255 = s_1;
            let _e257 = ray[1u];
            y = (_e254 + (_e255 * _e257));
            let _e260 = fl;
            let _e262 = f;
            let _e265 = y;
            let _e268 = y;
            if ((((_e260 > 0f) != (_e262 > 0f)) && (_e265 > -0.004f)) && (_e268 < 1.004f)) {
                let _e271 = s_1;
                sr = _e271;
                let _e272 = fl;
                side = select(2i, 1i, (_e272 > 0f));
                break;
            }
            let _e275 = s_1;
            sl = _e275;
            let _e276 = f;
            fl = _e276;
            continue;
        } else {
            break;
        }
        continuing {
            let _e277 = i;
            i = (_e277 + 1i);
        }
    }
    let _e280 = eye[2u];
    let _e281 = sr;
    let _e285 = eye[0u];
    let _e286 = sr;
    let _e288 = ray[0u];
    param_11 = (_e285 + (_e286 * _e288));
    let _e291 = a_1;
    param_12 = _e291;
    let _e292 = span_1;
    param_13 = _e292;
    let _e293 = h_1;
    param_14 = _e293;
    let _e294 = iwHump((&param_11), (&param_12), (&param_13), (&param_14));
    fr = ((_e280 * (1f - _e281)) - _e294);
    i_1 = 0i;
    loop {
        let _e296 = i_1;
        if (_e296 < 5i) {
            let _e298 = sl;
            let _e299 = sr;
            sm = (0.5f * (_e298 + _e299));
            let _e303 = eye[2u];
            let _e304 = sm;
            let _e308 = eye[0u];
            let _e309 = sm;
            let _e311 = ray[0u];
            param_15 = (_e308 + (_e309 * _e311));
            let _e314 = a_1;
            param_16 = _e314;
            let _e315 = span_1;
            param_17 = _e315;
            let _e316 = h_1;
            param_18 = _e316;
            let _e317 = iwHump((&param_15), (&param_16), (&param_17), (&param_18));
            fm = ((_e303 * (1f - _e304)) - _e317);
            let _e319 = fm;
            let _e321 = fl;
            if ((_e319 > 0f) == (_e321 > 0f)) {
                let _e324 = sm;
                sl = _e324;
                let _e325 = fm;
                fl = _e325;
            } else {
                let _e326 = sm;
                sr = _e326;
                let _e327 = fm;
                fr = _e327;
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e328 = i_1;
            i_1 = (_e328 + 1i);
        }
    }
    let _e330 = fl;
    let _e331 = fr;
    if (abs((_e330 - _e331)) > 0.000001f) {
        let _e335 = sl;
        let _e336 = sr;
        let _e337 = sl;
        let _e339 = fl;
        let _e341 = fl;
        let _e342 = fr;
        local = (_e335 + (((_e336 - _e337) * _e339) / (_e341 - _e342)));
    } else {
        let _e346 = sr;
        local = _e346;
    }
    let _e347 = local;
    sh = _e347;
    let _e348 = eye;
    let _e349 = sh;
    let _e350 = ray;
    hit = (_e348 + (_e350 * _e349));
    len = 0f;
    tot = 0f;
    prev = 0f;
    i_2 = 1i;
    loop {
        let _e353 = i_2;
        if (_e353 <= 24i) {
            let _e355 = a_1;
            let _e356 = span_1;
            let _e357 = i_2;
            x_2 = (_e355 + ((_e356 * f32(_e357)) / 24f));
            let _e362 = x_2;
            param_19 = _e362;
            let _e363 = a_1;
            param_20 = _e363;
            let _e364 = span_1;
            param_21 = _e364;
            let _e365 = h_1;
            param_22 = _e365;
            let _e366 = iwHump((&param_19), (&param_20), (&param_21), (&param_22));
            z = _e366;
            let _e367 = span_1;
            let _e368 = span_1;
            let _e371 = z;
            let _e372 = prev;
            let _e374 = z;
            let _e375 = prev;
            seg = sqrt((((_e367 * _e368) / 576f) + ((_e371 - _e372) * (_e374 - _e375))));
            let _e380 = seg;
            let _e381 = tot;
            tot = (_e381 + _e380);
            let _e383 = seg;
            let _e385 = hit[0u];
            let _e386 = x_2;
            let _e389 = span_1;
            let _e394 = len;
            len = (_e394 + (_e383 * clamp(((((_e385 - _e386) * 24f) / _e389) + 1f), 0f, 1f)));
            let _e396 = z;
            prev = _e396;
            continue;
        } else {
            break;
        }
        continuing {
            let _e397 = i_2;
            i_2 = (_e397 + 1i);
        }
    }
    let _e400 = uniforms.ratio;
    e = (0.002f * _e400);
    let _e403 = hit[0u];
    let _e404 = e;
    param_23 = (_e403 + _e404);
    let _e406 = a_1;
    param_24 = _e406;
    let _e407 = span_1;
    param_25 = _e407;
    let _e408 = h_1;
    param_26 = _e408;
    let _e409 = iwHump((&param_23), (&param_24), (&param_25), (&param_26));
    let _e411 = hit[0u];
    let _e412 = e;
    param_27 = (_e411 - _e412);
    let _e414 = a_1;
    param_28 = _e414;
    let _e415 = span_1;
    param_29 = _e415;
    let _e416 = h_1;
    param_30 = _e416;
    let _e417 = iwHump((&param_27), (&param_28), (&param_29), (&param_30));
    let _e419 = e;
    dz = ((_e409 - _e417) / (2f * _e419));
    let _e422 = dz;
    n = normalize(vec3<f32>(-(_e422), 0f, 1f));
    let _e426 = n;
    light = ((0.45f + (0.55f * max(dot(_e426, vec3<f32>(-0.5847f, 0.3118f, 0.7484f)), 0f))) / 0.86162f);
    let _e432 = side;
    let _e434 = light;
    light = select(_e434, 0.35f, (_e432 == 2i));
    let _e436 = len;
    let _e437 = tot;
    let _e441 = hit[1u];
    param_31 = vec2<f32>((_e436 / max(_e437, 0.000001f)), clamp(_e441, 0f, 1f));
    let _e444 = getFromColor((&param_31));
    sheet = _e444;
    let _e445 = light;
    let _e446 = sheet;
    let _e448 = (_e446.xyz * _e445);
    sheet[0u] = _e448.x;
    sheet[1u] = _e448.y;
    sheet[2u] = _e448.z;
    let _e455 = side;
    if (_e455 > 0i) {
        let _e458 = hit[1u];
        let _e461 = hit[1u];
        let _e465 = a_1;
        let _e467 = a_1;
        let _e469 = hit[0u];
        local_1 = ((smoothstep(-0.004f, 0f, _e458) * smoothstep(-0.004f, 0f, (1f - _e461))) * smoothstep((_e465 - 0.004f), _e467, _e469));
    } else {
        local_1 = 0f;
    }
    let _e472 = local_1;
    cov = _e472;
    occ = 0f;
    i_3 = 1i;
    loop {
        let _e473 = i_3;
        if (_e473 <= 8i) {
            let _e475 = h_1;
            let _e476 = i_3;
            z_1 = ((_e475 * f32(_e476)) / 8f);
            let _e481 = (*uv_2)[0u];
            let _e483 = uniforms.ratio;
            let _e485 = z_1;
            x_3 = ((_e481 * _e483) + ((_e485 * -0.5847f) / 0.7484f));
            let _e490 = (*uv_2)[1u];
            let _e491 = z_1;
            y_1 = (_e490 + ((_e491 * 0.3118f) / 0.7484f));
            let _e495 = y_1;
            let _e497 = y_1;
            inside = (smoothstep(-0.02f, 0f, _e495) * smoothstep(-0.02f, 0f, (1f - _e497)));
            let _e501 = occ;
            let _e502 = inside;
            let _e503 = x_3;
            param_32 = _e503;
            let _e504 = a_1;
            param_33 = _e504;
            let _e505 = span_1;
            param_34 = _e505;
            let _e506 = h_1;
            param_35 = _e506;
            let _e507 = iwHump((&param_32), (&param_33), (&param_34), (&param_35));
            let _e508 = z_1;
            occ = max(_e501, (_e502 * smoothstep(0f, 0.04f, (_e507 - _e508))));
            continue;
        } else {
            break;
        }
        continuing {
            let _e513 = i_3;
            i_3 = (_e513 + 1i);
        }
    }
    let _e515 = (*uv_2);
    param_36 = _e515;
    let _e516 = getToColor((&param_36));
    floorColor = _e516;
    let _e518 = (*uv_2)[0u];
    let _e520 = uniforms.ratio;
    param_37 = (_e518 * _e520);
    let _e522 = a_1;
    param_38 = _e522;
    let _e523 = span_1;
    param_39 = _e523;
    let _e524 = h_1;
    param_40 = _e524;
    let _e525 = iwHump((&param_37), (&param_38), (&param_39), (&param_40));
    ao = smoothstep(0f, 0.3f, _e525);
    let _e527 = occ;
    let _e530 = ao;
    let _e534 = floorColor;
    let _e536 = (_e534.xyz * ((1f - (0.5f * _e527)) * (1f - (0.3f * _e530))));
    floorColor[0u] = _e536.x;
    floorColor[1u] = _e536.y;
    floorColor[2u] = _e536.z;
    let _e543 = floorColor;
    let _e544 = sheet;
    let _e545 = cov;
    return mix(_e543, _e544, vec4(_e545));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.arch = params.arch;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
