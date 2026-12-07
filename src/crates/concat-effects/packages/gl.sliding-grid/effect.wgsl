// Adapted from gl-transitions@3.7.0 (SlidingGrid)
struct Params {
    thickness: f32,
    line_color: vec4<f32>,
    shift: f32,
    vivid: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    thickness: f32,
    lineColor: vec4<f32>,
    shift: f32,
    vivid: f32,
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

fn pixel(p: ptr<function, vec2<f32>>, incoming: ptr<function, bool>) -> vec4<f32> {
    var local: vec4<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;

    let _e78 = (*incoming);
    if _e78 {
        let _e79 = (*p);
        param = _e79;
        let _e80 = getToColor((&param));
        local = _e80;
    } else {
        let _e81 = (*p);
        param_1 = _e81;
        let _e82 = getFromColor((&param_1));
        local = _e82;
    }
    let _e83 = local;
    return _e83;
}

fn paint(lo: ptr<function, vec2<f32>>, hi: ptr<function, vec2<f32>>, incoming_1: ptr<function, bool>) -> vec4<f32> {
    var acc: vec4<f32>;
    var total: f32;
    var i: i32;
    var c: vec4<f32>;
    var param_2: vec2<f32>;
    var param_3: bool;
    var w: f32;
    var c_1: vec3<f32>;
    var y: f32;

    acc = vec4<f32>(0f, 0f, 0f, 0f);
    total = 0f;
    i = 0i;
    loop {
        let _e85 = i;
        if (_e85 < 7i) {
            let _e87 = (*lo);
            let _e88 = (*hi);
            let _e89 = i;
            param_2 = mix(_e87, _e88, (vec2(0.15f) + (fract(((vec2<f32>(0.754878f, 0.56984f) * f32(_e89)) + vec2(0.4f))) * 0.7f)));
            let _e99 = (*incoming_1);
            param_3 = _e99;
            let _e100 = pixel((&param_2), (&param_3));
            c = _e100;
            let _e102 = c[0u];
            let _e104 = c[1u];
            let _e106 = c[2u];
            let _e111 = c[0u];
            let _e113 = c[1u];
            let _e115 = c[2u];
            w = ((0.05f + max(_e102, max(_e104, _e106))) - min(_e111, min(_e113, _e115)));
            let _e119 = w;
            let _e120 = w;
            w = (_e120 * _e119);
            let _e122 = c;
            let _e125 = c[3u];
            let _e126 = (_e122.xyz * _e125);
            let _e128 = c[3u];
            let _e133 = w;
            let _e135 = acc;
            acc = (_e135 + (vec4<f32>(_e126.x, _e126.y, _e126.z, _e128) * _e133));
            let _e137 = w;
            let _e138 = total;
            total = (_e138 + _e137);
            continue;
        } else {
            break;
        }
        continuing {
            let _e140 = i;
            i = (_e140 + 1i);
        }
    }
    let _e142 = acc;
    let _e145 = acc[3u];
    c_1 = (_e142.xyz / vec3(max(_e145, 0.00001f)));
    let _e149 = c_1;
    y = dot(_e149, vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e151 = y;
    let _e152 = c_1;
    let _e153 = y;
    let _e157 = uniforms.vivid;
    let _e164 = clamp((vec3(_e151) + ((_e152 - vec3(_e153)) * (1f + _e157))), vec3(0f), vec3(1f));
    let _e166 = acc[3u];
    let _e167 = total;
    return vec4<f32>(_e164.x, _e164.y, _e164.z, (_e166 / _e167));
}

fn fold(p_1: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e74 = (*p_1);
    let _e75 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e74 - (floor((_e74 / _e75)) * _e75)))));
}

fn gl_hash(n: ptr<function, f32>) -> f32 {
    let _e74 = (*n);
    (*n) = fract((_e74 * 0.1031f));
    let _e77 = (*n);
    let _e79 = (*n);
    (*n) = (_e79 * (_e77 + 33.33f));
    let _e81 = (*n);
    let _e82 = (*n);
    let _e84 = (*n);
    (*n) = (_e84 * (_e81 + _e82));
    let _e86 = (*n);
    return fract(_e86);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var late: bool;
    var u: f32;
    var local_1: f32;
    var frame: vec2<f32>;
    var p_2: vec2<f32>;
    var lo_1: vec2<f32>;
    var hi_1: vec2<f32>;
    var restLo: vec2<f32>;
    var restHi: vec2<f32>;
    var id: f32;
    var edge: f32;
    var width: f32;
    var l: i32;
    var param_4: f32;
    var rest: f32;
    var param_5: f32;
    var s: f32;
    var param_6: f32;
    var param_7: f32;
    var enter: f32;
    var param_8: f32;
    var axis: vec2<f32>;
    var at: vec2<f32>;
    var restAt: vec2<f32>;
    var v: f32;
    var side: f32;
    var sunk: f32;
    var here: vec4<f32>;
    var param_9: vec2<f32>;
    var param_10: bool;
    var acc_1: vec4<f32>;
    var r: f32;
    var i_1: i32;
    var a: f32;
    var c_2: vec4<f32>;
    var param_11: vec2<f32>;
    var param_12: vec2<f32>;
    var param_13: bool;
    var soft: vec4<f32>;
    var pour: f32;
    var param_14: f32;
    var way: f32;
    var param_15: f32;
    var q: vec2<f32>;
    var local_2: vec2<f32>;
    var tall: bool;
    var len: f32;
    var local_3: f32;
    var front: f32;
    var local_4: f32;
    var flow: f32;
    var flat0_: vec4<f32>;
    var param_16: vec2<f32>;
    var param_17: vec2<f32>;
    var param_18: bool;
    var flat1_: vec4<f32>;
    var param_19: vec2<f32>;
    var param_20: vec2<f32>;
    var param_21: bool;
    var col: vec4<f32>;
    var sink: f32;
    var ink: f32;
    var phi_322_: bool;

    let _e137 = uniforms.progress;
    late = (_e137 > 0.5f);
    let _e139 = late;
    if _e139 {
        let _e141 = uniforms.progress;
        local_1 = (1f - _e141);
    } else {
        let _e144 = uniforms.progress;
        local_1 = _e144;
    }
    let _e145 = local_1;
    u = _e145;
    let _e147 = uniforms.ratio;
    frame = vec2<f32>(_e147, 1f);
    let _e149 = (*uv_2);
    let _e150 = frame;
    p_2 = (_e149 * _e150);
    lo_1 = vec2<f32>(0f, 0f);
    let _e152 = frame;
    hi_1 = _e152;
    let _e153 = lo_1;
    restLo = _e153;
    let _e154 = hi_1;
    restHi = _e154;
    id = 1f;
    edge = 1f;
    let _e156 = uniforms.thickness;
    let _e159 = uniforms.ratio;
    let _e162 = u;
    width = (((0.5f * _e156) * min(_e159, 1f)) * smoothstep(0f, 0.15f, _e162));
    l = 0i;
    loop {
        let _e165 = l;
        if (_e165 < 4i) {
            let _e167 = l;
            let _e168 = (_e167 == 3i);
            phi_322_ = _e168;
            if _e168 {
                let _e169 = id;
                param_4 = (_e169 + 11f);
                let _e171 = gl_hash((&param_4));
                phi_322_ = (_e171 < 0.45f);
            }
            let _e174 = phi_322_;
            if _e174 {
                let _e175 = id;
                id = (_e175 * 2f);
                continue;
            }
            let _e177 = id;
            param_5 = (_e177 + 2f);
            let _e179 = gl_hash((&param_5));
            rest = (0.3f + (0.4f * _e179));
            let _e182 = rest;
            let _e184 = uniforms.shift;
            let _e186 = id;
            param_6 = (_e186 + 60f);
            let _e188 = gl_hash((&param_6));
            let _e192 = uniforms.progress;
            let _e195 = id;
            param_7 = (_e195 + 80f);
            let _e197 = gl_hash((&param_7));
            s = (_e182 + ((0.26f * _e184) * sin((((select(-6f, 6f, (_e188 > 0.5f)) * (_e192 - 0.5f)) + (2f * _e197)) - 1f))));
            let _e204 = u;
            let _e205 = l;
            enter = smoothstep(0f, 0.28f, (_e204 - (0.025f * f32(_e205))));
            let _e210 = id;
            param_8 = (_e210 + 31f);
            let _e212 = gl_hash((&param_8));
            let _e214 = late;
            let _e217 = s;
            let _e218 = enter;
            s = mix(select(-0.06f, 1.06f, ((_e212 > 0.5f) != _e214)), _e217, _e218);
            let _e220 = l;
            let _e221 = f32(_e220);
            let _e228 = uniforms.ratio;
            axis = select(vec2<f32>(0f, 1f), vec2<f32>(1f, 0f), vec2((((_e221 - (floor((_e221 / 2f)) * 2f)) < 0.5f) == (_e228 >= 1f))));
            let _e233 = lo_1;
            let _e234 = hi_1;
            let _e235 = s;
            at = mix(_e233, _e234, vec2(_e235));
            let _e238 = restLo;
            let _e239 = restHi;
            let _e240 = rest;
            restAt = mix(_e238, _e239, vec2(_e240));
            let _e243 = p_2;
            let _e244 = at;
            let _e246 = axis;
            v = dot((_e243 - _e244), _e246);
            let _e248 = edge;
            let _e249 = v;
            let _e251 = width;
            edge = min(_e248, (abs(_e249) - _e251));
            let _e254 = v;
            side = step(0f, _e254);
            let _e256 = lo_1;
            let _e257 = at;
            let _e258 = axis;
            let _e259 = side;
            lo_1 = mix(_e256, _e257, (_e258 * _e259));
            let _e262 = hi_1;
            let _e263 = at;
            let _e264 = axis;
            let _e265 = side;
            hi_1 = mix(_e262, _e263, (_e264 * (1f - _e265)));
            let _e269 = restLo;
            let _e270 = restAt;
            let _e271 = axis;
            let _e272 = side;
            restLo = mix(_e269, _e270, (_e271 * _e272));
            let _e275 = restHi;
            let _e276 = restAt;
            let _e277 = axis;
            let _e278 = side;
            restHi = mix(_e275, _e276, (_e277 * (1f - _e278)));
            let _e282 = id;
            let _e284 = side;
            id = ((_e282 * 2f) + _e284);
            continue;
        } else {
            break;
        }
        continuing {
            let _e286 = l;
            l = (_e286 + 1i);
        }
    }
    let _e288 = u;
    sunk = clamp(((_e288 - 0.08f) / 0.32f), 0f, 1f);
    let _e292 = (*uv_2);
    param_9 = _e292;
    let _e293 = late;
    param_10 = _e293;
    let _e294 = pixel((&param_9), (&param_10));
    here = _e294;
    let _e295 = here;
    let _e296 = _e295.xyz;
    let _e302 = here[3u];
    acc_1 = ((vec4<f32>(_e296.x, _e296.y, _e296.z, 1f) * _e302) + vec4<f32>(0f, 0f, 0f, 0.00001f));
    let _e305 = u;
    r = (0.03f * smoothstep(0.02f, 0.3f, _e305));
    i_1 = 0i;
    loop {
        let _e308 = i_1;
        if (_e308 < 16i) {
            let _e310 = i_1;
            a = (2.399963f * f32(_e310));
            let _e313 = (*uv_2);
            let _e314 = r;
            let _e315 = i_1;
            let _e321 = a;
            let _e323 = a;
            let _e327 = frame;
            param_11 = (_e313 + ((vec2<f32>(cos(_e321), sin(_e323)) * (_e314 * sqrt(((f32(_e315) + 0.5f) / 16f)))) / _e327));
            let _e330 = fold((&param_11));
            param_12 = _e330;
            let _e331 = late;
            param_13 = _e331;
            let _e332 = pixel((&param_12), (&param_13));
            c_2 = _e332;
            let _e333 = c_2;
            let _e334 = _e333.xyz;
            let _e340 = c_2[3u];
            let _e342 = acc_1;
            acc_1 = (_e342 + (vec4<f32>(_e334.x, _e334.y, _e334.z, 1f) * _e340));
            continue;
        } else {
            break;
        }
        continuing {
            let _e344 = i_1;
            i_1 = (_e344 + 1i);
        }
    }
    let _e346 = acc_1;
    let _e349 = acc_1[3u];
    let _e351 = (_e346.xyz / vec3(_e349));
    let _e353 = here[3u];
    soft = vec4<f32>(_e351.x, _e351.y, _e351.z, _e353);
    let _e358 = here;
    let _e360 = soft;
    let _e362 = u;
    let _e365 = mix(_e358.xyz, _e360.xyz, vec3(smoothstep(0f, 0.1f, _e362)));
    soft[0u] = _e365.x;
    soft[1u] = _e365.y;
    soft[2u] = _e365.z;
    let _e373 = uniforms.progress;
    let _e375 = id;
    param_14 = (_e375 + 90f);
    let _e377 = gl_hash((&param_14));
    pour = smoothstep(0f, 1f, (((_e373 - 0.38f) - (0.1f * _e377)) / 0.14f));
    let _e382 = id;
    param_15 = (_e382 + 70f);
    let _e384 = gl_hash((&param_15));
    way = _e384;
    let _e385 = p_2;
    let _e386 = lo_1;
    let _e388 = hi_1;
    let _e389 = lo_1;
    q = ((_e385 - _e386) / max((_e388 - _e389), vec2(0.0001f)));
    let _e394 = way;
    if (_e394 < 0.5f) {
        let _e396 = q;
        local_2 = _e396;
    } else {
        let _e397 = q;
        local_2 = (vec2(1f) - _e397);
    }
    let _e400 = local_2;
    q = _e400;
    let _e402 = hi_1[1u];
    let _e404 = lo_1[1u];
    let _e407 = hi_1[0u];
    let _e409 = lo_1[0u];
    tall = ((_e402 - _e404) > (_e407 - _e409));
    let _e412 = tall;
    if _e412 {
        let _e414 = hi_1[1u];
        let _e416 = lo_1[1u];
        local_3 = (_e414 - _e416);
    } else {
        let _e419 = hi_1[0u];
        let _e421 = lo_1[0u];
        local_3 = (_e419 - _e421);
    }
    let _e423 = local_3;
    len = _e423;
    let _e424 = tall;
    if _e424 {
        let _e426 = q[1u];
        local_4 = _e426;
    } else {
        let _e428 = q[0u];
        local_4 = _e428;
    }
    let _e429 = local_4;
    let _e430 = pour;
    let _e432 = len;
    front = ((_e429 - _e430) * _e432);
    let _e434 = front;
    let _e435 = pour;
    flow = (1f - smoothstep(-0.0015f, 0.0015f, (_e434 + mix(0.0015f, -0.0015f, _e435))));
    let _e440 = frame;
    let _e441 = restLo;
    restLo = (_e441 / _e440);
    let _e443 = frame;
    let _e444 = restHi;
    restHi = (_e444 / _e443);
    let _e446 = restLo;
    param_16 = _e446;
    let _e447 = restHi;
    param_17 = _e447;
    param_18 = false;
    let _e448 = paint((&param_16), (&param_17), (&param_18));
    flat0_ = _e448;
    let _e449 = restLo;
    param_19 = _e449;
    let _e450 = restHi;
    param_20 = _e450;
    param_21 = true;
    let _e451 = paint((&param_19), (&param_20), (&param_21));
    flat1_ = _e451;
    let _e452 = late;
    let _e453 = flat1_;
    let _e454 = flat0_;
    col = select(_e454, _e453, vec4(_e452));
    let _e457 = sunk;
    let _e459 = sunk;
    let _e461 = soft;
    let _e463 = col;
    sink = smoothstep(0f, 0.12f, (((1.9f * _e457) * _e459) - length((_e461.xyz - _e463.xyz))));
    let _e469 = flat0_;
    let _e470 = flat1_;
    let _e471 = flow;
    col = mix(_e469, _e470, vec4(_e471));
    let _e474 = soft;
    let _e476 = col;
    let _e478 = sink;
    let _e480 = mix(_e474.xyz, _e476.xyz, vec3(_e478));
    col[0u] = _e480.x;
    col[1u] = _e480.y;
    col[2u] = _e480.z;
    let _e488 = here[3u];
    let _e490 = col[3u];
    let _e491 = sink;
    col[3u] = mix(_e488, _e490, _e491);
    let _e494 = edge;
    ink = (1f - smoothstep(-0.0015f, 0.0015f, _e494));
    let _e497 = width;
    let _e499 = ink;
    ink = (_e499 * smoothstep(0f, 0.002f, _e497));
    let _e501 = col;
    let _e503 = uniforms.lineColor;
    let _e504 = _e503.xyz;
    let _e507 = uniforms.lineColor[3u];
    let _e509 = col[3u];
    let _e515 = ink;
    return mix(_e501, vec4<f32>(_e504.x, _e504.y, _e504.z, (_e507 * _e509)), vec4(_e515));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.thickness = params.thickness;
    uniforms.lineColor = params.line_color;
    uniforms.shift = params.shift;
    uniforms.vivid = params.vivid;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
