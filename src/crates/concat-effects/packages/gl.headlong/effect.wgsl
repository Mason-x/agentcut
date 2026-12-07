// Adapted from gl-transitions@3.7.0 (Headlong)
struct Params {
    depth: f32,
    vivid: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    depth: f32,
    vivid: f32,
}

var<private> uniforms: GlUniforms;


fn gl_luma(c: ptr<function, vec3<f32>>) -> f32 {
    let _e72 = (*c);
    return dot(_e72, vec3<f32>(0.299f, 0.587f, 0.114f));
}

fn inkOf(sum: ptr<function, vec4<f32>>) -> vec3<f32> {
    var c_1: vec3<f32>;
    var param: vec3<f32>;
    var param_1: vec3<f32>;

    let _e75 = (*sum);
    let _e78 = (*sum)[3u];
    c_1 = (_e75.xyz / vec3(_e78));
    let _e81 = c_1;
    param = _e81;
    let _e82 = gl_luma((&param));
    let _e85 = uniforms.vivid;
    let _e86 = c_1;
    let _e87 = c_1;
    param_1 = _e87;
    let _e88 = gl_luma((&param_1));
    return clamp((vec3((0.8f * _e82)) + ((_e86 - vec3(_e88)) * _e85)), vec3(0f), vec3(1f));
}

fn pageOf(sum_1: ptr<function, vec4<f32>>) -> vec3<f32> {
    var c_2: vec3<f32>;
    var param_2: vec3<f32>;
    var param_3: vec3<f32>;

    let _e75 = (*sum_1);
    let _e78 = (*sum_1)[3u];
    c_2 = (_e75.xyz / vec3(_e78));
    let _e81 = c_2;
    param_2 = _e81;
    let _e82 = gl_luma((&param_2));
    let _e86 = uniforms.vivid;
    let _e88 = c_2;
    let _e89 = c_2;
    param_3 = _e89;
    let _e90 = gl_luma((&param_3));
    return clamp((vec3((0.3f + (0.65f * _e82))) + ((_e88 - vec3(_e90)) * (0.87f * _e86))), vec3(0f), vec3(1f));
}

fn rim(q: ptr<function, vec2<f32>>) -> f32 {
    var d: vec2<f32>;
    var n: f32;

    let _e74 = (*q);
    d = abs(((_e74 * 2f) - vec2(1f)));
    let _e79 = d;
    let _e80 = d;
    let _e82 = d;
    d = (_e82 * (_e79 * _e80));
    let _e84 = d;
    let _e85 = d;
    d = (_e85 * _e84);
    let _e88 = (*q)[0u];
    let _e91 = (*q)[1u];
    let _e98 = (*q)[1u];
    let _e101 = (*q)[0u];
    n = (sin(((_e88 * 11f) + (2f * sin((_e91 * 7f))))) + sin(((_e98 * 13f) - (1.5f * sin((_e101 * 9f))))));
    let _e109 = d[0u];
    let _e111 = d[1u];
    let _e113 = n;
    return smoothstep(0.35f, 0.95f, ((_e109 + _e111) + (0.09f * _e113)));
}

fn fold(p: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e72 = (*p);
    let _e73 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e72 - (floor((_e72 / _e73)) * _e73)))));
}

fn ease(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
    let _e74 = (*x);
    let _e75 = (*a);
    let _e77 = (*b);
    let _e78 = (*a);
    (*x) = clamp(((_e74 - _e75) / (_e77 - _e78)), 0f, 1f);
    let _e82 = (*x);
    let _e83 = (*x);
    let _e85 = (*x);
    let _e87 = (*x);
    let _e88 = (*x);
    return (((_e82 * _e83) * _e85) * ((_e87 * ((_e88 * 6f) - 15f)) + 10f));
}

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

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var da: vec4<f32>;
    var db: vec4<f32>;
    var la: vec4<f32>;
    var lb: vec4<f32>;
    var ga: vec3<f32>;
    var gb: vec3<f32>;
    var stats: vec4<f32>;
    var i: i32;
    var q_1: vec2<f32>;
    var ca: vec4<f32>;
    var param_4: vec2<f32>;
    var cb: vec4<f32>;
    var param_5: vec2<f32>;
    var ya: f32;
    var param_6: vec3<f32>;
    var yb: f32;
    var param_7: vec3<f32>;
    var d_1: vec2<f32>;
    var l: vec2<f32>;
    var oa: vec2<f32>;
    var ob: vec2<f32>;
    var focus: vec2<f32>;
    var za: f32;
    var zb: f32;
    var param_8: f32;
    var param_9: f32;
    var param_10: f32;
    var pa: vec2<f32>;
    var pb: vec2<f32>;
    var ca_1: vec4<f32>;
    var param_11: vec2<f32>;
    var cb_1: vec4<f32>;
    var param_12: vec2<f32>;
    var param_13: vec2<f32>;
    var own: vec4<f32>;
    var param_14: vec3<f32>;
    var mean: vec2<f32>;
    var soft: f32;
    var y: vec4<f32>;
    var i_1: i32;
    var n_1: f32;
    var o: vec2<f32>;
    var ta: vec4<f32>;
    var param_15: vec2<f32>;
    var param_16: vec2<f32>;
    var tb: vec4<f32>;
    var param_17: vec2<f32>;
    var param_18: vec2<f32>;
    var param_19: vec3<f32>;
    var param_20: vec3<f32>;
    var wa: f32;
    var inkA: f32;
    var param_21: f32;
    var param_22: f32;
    var param_23: f32;
    var edge: f32;
    var d_2: vec2<f32>;
    var outside: f32;
    var param_24: vec2<f32>;
    var inkB: f32;
    var param_25: f32;
    var param_26: f32;
    var param_27: f32;
    var col: vec3<f32>;
    var param_28: vec4<f32>;
    var param_29: vec4<f32>;
    var param_30: vec4<f32>;
    var param_31: vec4<f32>;
    var late: bool;
    var flatness: f32;
    var local: vec3<f32>;

    da = vec4<f32>(0f, 0f, 0f, 0f);
    let _e143 = da;
    db = _e143;
    let _e144 = da;
    la = _e144;
    let _e145 = da;
    lb = _e145;
    ga = vec3<f32>(0.00005f, 0.00005f, 0.0001f);
    let _e146 = ga;
    gb = _e146;
    stats = vec4<f32>(0f, 0f, 0f, 0f);
    i = 0i;
    loop {
        let _e147 = i;
        if (_e147 < 9i) {
            let _e149 = i;
            q_1 = fract(((vec2<f32>(0.754878f, 0.56984f) * f32(_e149)) + vec2(0.4f)));
            let _e155 = q_1;
            param_4 = _e155;
            let _e156 = getFromColor((&param_4));
            ca = _e156;
            let _e157 = q_1;
            param_5 = _e157;
            let _e158 = getToColor((&param_5));
            cb = _e158;
            let _e159 = ca;
            param_6 = _e159.xyz;
            let _e161 = gl_luma((&param_6));
            ya = _e161;
            let _e162 = cb;
            param_7 = _e162.xyz;
            let _e164 = gl_luma((&param_7));
            yb = _e164;
            let _e165 = ya;
            let _e167 = ca[3u];
            let _e170 = ca[3u];
            let _e171 = yb;
            let _e173 = cb[3u];
            let _e176 = cb[3u];
            let _e178 = stats;
            stats = (_e178 + vec4<f32>((_e165 * _e167), _e170, (_e171 * _e173), _e176));
            let _e180 = ya;
            let _e181 = yb;
            let _e186 = ca[3u];
            let _e188 = cb[3u];
            d_1 = (exp((vec2<f32>(_e180, _e181) * -8f)) * vec2<f32>(_e186, _e188));
            let _e191 = ya;
            let _e192 = yb;
            let _e197 = ca[3u];
            let _e199 = cb[3u];
            l = (exp((vec2<f32>(_e191, _e192) * 8f)) * vec2<f32>(_e197, _e199));
            let _e202 = ca;
            let _e203 = _e202.xyz;
            let _e209 = d_1[0u];
            let _e211 = da;
            da = (_e211 + (vec4<f32>(_e203.x, _e203.y, _e203.z, 1f) * _e209));
            let _e213 = cb;
            let _e214 = _e213.xyz;
            let _e220 = d_1[1u];
            let _e222 = db;
            db = (_e222 + (vec4<f32>(_e214.x, _e214.y, _e214.z, 1f) * _e220));
            let _e224 = ca;
            let _e225 = _e224.xyz;
            let _e231 = l[0u];
            let _e233 = la;
            la = (_e233 + (vec4<f32>(_e225.x, _e225.y, _e225.z, 1f) * _e231));
            let _e235 = cb;
            let _e236 = _e235.xyz;
            let _e242 = l[1u];
            let _e244 = lb;
            lb = (_e244 + (vec4<f32>(_e236.x, _e236.y, _e236.z, 1f) * _e242));
            let _e246 = q_1;
            let _e251 = l[0u];
            let _e253 = ga;
            ga = (_e253 + (vec3<f32>(_e246.x, _e246.y, 1f) * _e251));
            let _e255 = q_1;
            let _e260 = l[1u];
            let _e262 = gb;
            gb = (_e262 + (vec3<f32>(_e255.x, _e255.y, 1f) * _e260));
            continue;
        } else {
            break;
        }
        continuing {
            let _e264 = i;
            i = (_e264 + 1i);
        }
    }
    let _e266 = ga;
    let _e269 = ga[2u];
    oa = (_e266.xy / vec2(_e269));
    let _e272 = gb;
    let _e275 = gb[2u];
    ob = (_e272.xy / vec2(_e275));
    let _e278 = ob;
    focus = mix(_e278, vec2<f32>(0.5f, 0.5f), vec2(0.6f));
    let _e282 = uniforms.depth;
    let _e285 = uniforms.progress;
    let _e288 = uniforms.progress;
    let _e291 = uniforms.progress;
    za = exp((((-(_e282) * _e285) * _e288) * (3f - (2f * _e291))));
    param_8 = -0.2f;
    param_9 = 0.9f;
    let _e297 = uniforms.progress;
    param_10 = _e297;
    let _e298 = ease((&param_8), (&param_9), (&param_10));
    zb = exp((3.2f * (1f - _e298)));
    let _e302 = oa;
    let _e303 = (*uv_2);
    let _e304 = oa;
    let _e306 = za;
    pa = (_e302 + ((_e303 - _e304) * _e306));
    let _e309 = focus;
    let _e310 = (*uv_2);
    let _e311 = oa;
    let _e314 = focus;
    let _e316 = uniforms.progress;
    let _e321 = zb;
    pb = (_e309 + ((_e310 - mix(mix(_e311, vec2<f32>(0.5f, 0.5f), vec2(0.35f)), _e314, vec2(smoothstep(0.1f, 0.9f, _e316)))) * _e321));
    let _e324 = pa;
    param_11 = _e324;
    let _e325 = getFromColor((&param_11));
    ca_1 = _e325;
    let _e326 = pb;
    param_12 = _e326;
    let _e327 = fold((&param_12));
    param_13 = _e327;
    let _e328 = getToColor((&param_13));
    cb_1 = _e328;
    let _e329 = ca_1;
    let _e332 = ca_1[3u];
    let _e334 = cb_1;
    let _e337 = cb_1[3u];
    let _e341 = ca_1[3u];
    let _e343 = cb_1[3u];
    let _e347 = (((_e329.xyz * _e332) + (_e334.xyz * _e337)) / vec3(max((_e341 + _e343), 0.0001f)));
    own = (vec4<f32>(_e347.x, _e347.y, _e347.z, 1f) * 0.000001f);
    let _e353 = own;
    let _e354 = da;
    da = (_e354 + _e353);
    let _e356 = own;
    let _e357 = db;
    db = (_e357 + _e356);
    let _e359 = own;
    let _e360 = la;
    la = (_e360 + _e359);
    let _e362 = own;
    let _e363 = lb;
    lb = (_e363 + _e362);
    let _e365 = own;
    param_14 = _e365.xyz;
    let _e367 = gl_luma((&param_14));
    let _e370 = stats;
    stats = (_e370 + vec2<f32>(_e367, 0.000001f).xyxy);
    let _e372 = stats;
    let _e374 = stats;
    mean = (_e372.xz / _e374.yw);
    let _e378 = uniforms.progress;
    let _e382 = uniforms.progress;
    soft = ((0.02f * smoothstep(0f, 0.2f, _e378)) * (1f - smoothstep(0.8f, 1f, _e382)));
    y = vec4<f32>(0.00001f, 0.00001f, 0.00001f, 0.00001f);
    i_1 = 0i;
    loop {
        let _e386 = i_1;
        if (_e386 < 5i) {
            let _e388 = i_1;
            n_1 = (1.25664f * f32(_e388));
            let _e391 = soft;
            let _e392 = n_1;
            let _e394 = n_1;
            let _e399 = uniforms.ratio;
            o = ((vec2<f32>(cos(_e392), sin(_e394)) * _e391) / vec2<f32>(_e399, 1f));
            let _e402 = pa;
            let _e403 = o;
            param_15 = (_e402 + _e403);
            let _e405 = fold((&param_15));
            param_16 = _e405;
            let _e406 = getFromColor((&param_16));
            ta = _e406;
            let _e407 = pb;
            let _e408 = o;
            param_17 = (_e407 + _e408);
            let _e410 = fold((&param_17));
            param_18 = _e410;
            let _e411 = getToColor((&param_18));
            tb = _e411;
            let _e412 = ta;
            param_19 = _e412.xyz;
            let _e414 = gl_luma((&param_19));
            let _e416 = ta[3u];
            let _e419 = ta[3u];
            let _e420 = tb;
            param_20 = _e420.xyz;
            let _e422 = gl_luma((&param_20));
            let _e424 = tb[3u];
            let _e427 = tb[3u];
            let _e429 = y;
            y = (_e429 + vec4<f32>((_e414 * _e416), _e419, (_e422 * _e424), _e427));
            continue;
        } else {
            break;
        }
        continuing {
            let _e431 = i_1;
            i_1 = (_e431 + 1i);
        }
    }
    let _e433 = y;
    let _e435 = y;
    let _e438 = mean;
    let _e439 = ((_e433.xz / _e435.yw) - _e438);
    y[0u] = _e439.x;
    y[2u] = _e439.y;
    let _e445 = uniforms.progress;
    wa = (0.03f + (0.03f * smoothstep(0.2f, 0.5f, _e445)));
    let _e449 = wa;
    let _e451 = wa;
    let _e453 = y[0u];
    param_21 = 0.35f;
    param_22 = 0.62f;
    let _e455 = uniforms.progress;
    param_23 = _e455;
    let _e456 = ease((&param_21), (&param_22), (&param_23));
    inkA = (1f - smoothstep(-(_e449), _e451, (_e453 + (0.5f * _e456))));
    let _e462 = uniforms.progress;
    edge = (1f - smoothstep(0.76f, 0.92f, _e462));
    let _e465 = pb;
    d_2 = abs((_e465 - vec2(0.5f)));
    let _e469 = pb;
    param_24 = _e469;
    let _e470 = rim((&param_24));
    let _e473 = d_2[0u];
    let _e475 = d_2[1u];
    outside = ((0.5f * _e470) + (4f * smoothstep(0.5f, 0.52f, max(_e473, _e475))));
    let _e481 = y[2u];
    let _e482 = outside;
    let _e483 = edge;
    param_25 = 0.4f;
    param_26 = 0.2f;
    let _e487 = uniforms.progress;
    param_27 = _e487;
    let _e488 = ease((&param_25), (&param_26), (&param_27));
    inkB = (1f - smoothstep(-0.02f, 0.02f, ((_e481 + (_e482 * _e483)) + _e488)));
    let _e492 = la;
    param_28 = _e492;
    let _e493 = pageOf((&param_28));
    let _e494 = lb;
    param_29 = _e494;
    let _e495 = pageOf((&param_29));
    let _e497 = uniforms.progress;
    col = mix(_e493, _e495, vec3(smoothstep(0.35f, 0.65f, _e497)));
    let _e501 = col;
    let _e502 = da;
    param_30 = _e502;
    let _e503 = inkOf((&param_30));
    let _e504 = inkA;
    col = mix(_e501, _e503, vec3(_e504));
    let _e507 = col;
    let _e508 = db;
    param_31 = _e508;
    let _e509 = inkOf((&param_31));
    let _e510 = inkB;
    col = mix(_e507, _e509, vec3(_e510));
    let _e514 = uniforms.progress;
    late = (_e514 > 0.5f);
    let _e517 = uniforms.progress;
    let _e520 = uniforms.progress;
    flatness = (smoothstep(0.02f, 0.2f, _e517) * (1f - smoothstep(0.82f, 0.99f, _e520)));
    let _e524 = late;
    if _e524 {
        let _e525 = cb_1;
        local = _e525.xyz;
    } else {
        let _e527 = ca_1;
        local = _e527.xyz;
    }
    let _e529 = local;
    let _e530 = col;
    let _e531 = flatness;
    let _e533 = mix(_e529, _e530, vec3(_e531));
    let _e535 = ca_1[3u];
    let _e537 = cb_1[3u];
    let _e539 = uniforms.progress;
    return vec4<f32>(_e533.x, _e533.y, _e533.z, mix(_e535, _e537, smoothstep(0.35f, 0.65f, _e539)));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.depth = params.depth;
    uniforms.vivid = params.vivid;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
