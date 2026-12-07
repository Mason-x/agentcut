// Adapted from gl-transitions@3.7.0 (GoldenAngle)
struct Params {
    seeds: f32,
    drift: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    seeds: f32,
    drift: f32,
}

var<private> uniforms: GlUniforms;


fn premultiply(c: ptr<function, vec4<f32>>) -> vec4<f32> {
    let _e60 = (*c);
    let _e63 = (*c)[3u];
    let _e64 = (_e60.xyz * _e63);
    let _e66 = (*c)[3u];
    return vec4<f32>(_e64.x, _e64.y, _e64.z, _e66);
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

fn fold(p: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e60 = (*p);
    let _e61 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e60 - (floor((_e60 / _e61)) * _e61)))));
}

fn paint(s: ptr<function, vec3<f32>>, a: ptr<function, vec2<f32>>, r: ptr<function, f32>) -> vec4<f32> {
    var m: f32;
    var acc: vec4<f32>;
    var i: i32;
    var o: vec2<f32>;
    var q: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec4<f32>;
    var param_3: vec2<f32>;
    var param_4: vec4<f32>;

    let _e73 = uniforms.progress;
    let _e76 = (*s)[2u];
    m = smoothstep(0f, 0.14f, ((_e73 - 0.26f) - (0.34f * fract((((_e76 - (floor((_e76 / 13f)) * 13f)) * 5f) / 13f)))));
    acc = vec4<f32>(0f, 0f, 0f, 0f);
    i = 0i;
    loop {
        let _e87 = i;
        if (_e87 < 4i) {
            let _e89 = i;
            let _e90 = f32(_e89);
            let _e95 = i;
            o = (vec2<f32>((_e90 - (floor((_e90 / 2f)) * 2f)), floor((f32(_e95) / 2f))) - vec2(0.5f));
            let _e102 = (*s);
            let _e104 = o;
            let _e105 = (*r);
            let _e108 = (*a);
            param = (((_e102.xy + (_e104 * _e105)) / _e108) + vec2(0.5f));
            let _e112 = fold((&param));
            q = _e112;
            let _e113 = q;
            param_1 = _e113;
            let _e114 = getFromColor((&param_1));
            param_2 = _e114;
            let _e115 = premultiply((&param_2));
            let _e116 = q;
            param_3 = _e116;
            let _e117 = getToColor((&param_3));
            param_4 = _e117;
            let _e118 = premultiply((&param_4));
            let _e119 = m;
            let _e122 = acc;
            acc = (_e122 + mix(_e115, _e118, vec4(_e119)));
            continue;
        } else {
            break;
        }
        continuing {
            let _e124 = i;
            i = (_e124 + 1i);
        }
    }
    let _e126 = acc;
    return (_e126 * 0.25f);
}

fn gl_hash(n: ptr<function, f32>) -> f32 {
    var q_1: f32;

    let _e61 = (*n);
    q_1 = fract((_e61 * 0.1031f));
    let _e64 = q_1;
    let _e66 = q_1;
    q_1 = (_e66 * (_e64 + 33.33f));
    let _e68 = q_1;
    let _e69 = q_1;
    let _e70 = q_1;
    return fract((_e68 * (_e69 + _e70)));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var a_1: vec2<f32>;
    var P: vec2<f32>;
    var r_1: f32;
    var c_1: f32;
    var w: f32;
    var turn: f32;
    var flow: f32;
    var first: f32;
    var k: f32;
    var core: bool;
    var ray: vec2<f32>;
    var bend: f32;
    var arm: vec2<f32>;
    var arm2_: f32;
    var s1_: vec3<f32>;
    var s2_: vec3<f32>;
    var d1_: f32;
    var d2_: f32;
    var n_1: f32;
    var i_1: i32;
    var an: f32;
    var u: vec2<f32>;
    var off: f32;
    var v: vec2<f32>;
    var an_1: f32;
    var s_1: vec3<f32>;
    var d: f32;
    var gap: f32;
    var edge: f32;
    var h: f32;
    var param_5: f32;
    var on: f32;
    var disc: f32;
    var seed: vec4<f32>;
    var param_6: vec3<f32>;
    var param_7: vec2<f32>;
    var param_8: f32;
    var param_9: vec3<f32>;
    var param_10: vec2<f32>;
    var param_11: f32;
    var line: f32;
    var col: vec4<f32>;
    var local: vec4<f32>;
    var param_12: vec2<f32>;
    var param_13: vec2<f32>;
    var param_14: vec4<f32>;

    let _e107 = uniforms.ratio;
    a_1 = vec2<f32>(_e107, 1f);
    let _e109 = (*uv_2);
    let _e112 = a_1;
    P = ((_e109 - vec2(0.5f)) * _e112);
    let _e114 = P;
    r_1 = max(length(_e114), 0.0001f);
    let _e117 = a_1;
    let _e121 = uniforms.seeds;
    c_1 = ((0.5f * length(_e117)) / sqrt(max(_e121, 1f)));
    let _e126 = uniforms.progress;
    w = ((2f * _e126) - 1f);
    let _e129 = w;
    let _e130 = w;
    let _e135 = uniforms.drift;
    turn = (0.00696601f + ((0.954f + ((_e129 * mix(0.45f, 1f, abs(_e130))) * _e135)) / 360f));
    let _e141 = uniforms.progress;
    flow = (10f * smoothstep(0f, 1f, _e141));
    let _e144 = flow;
    first = ceil(-(_e144));
    let _e147 = r_1;
    let _e148 = r_1;
    let _e150 = c_1;
    let _e151 = c_1;
    let _e154 = flow;
    k = floor(((((_e147 * _e148) / (_e150 * _e151)) - _e154) + 0.5f));
    let _e158 = k;
    core = (_e158 < 40f);
    let _e160 = P;
    let _e161 = r_1;
    ray = (_e160 / vec2(_e161));
    let _e164 = turn;
    bend = (fract(((13f * _e164) + 0.375f)) - 0.5f);
    let _e169 = c_1;
    let _e171 = c_1;
    let _e173 = r_1;
    let _e175 = r_1;
    let _e177 = bend;
    arm = vec2<f32>((((6.5f * _e169) * _e171) / _e173), ((6.2831855f * _e175) * _e177));
    let _e180 = arm;
    let _e181 = arm;
    arm2_ = max(dot(_e180, _e181), 0.000000001f);
    s1_ = vec3<f32>(0f, 0f, 0f);
    s2_ = vec3<f32>(0f, 0f, 0f);
    d1_ = 1000000000f;
    d2_ = 1000000000f;
    n_1 = 0f;
    i_1 = 0i;
    loop {
        let _e184 = i_1;
        if (_e184 < 64i) {
            let _e186 = core;
            if _e186 {
                let _e187 = first;
                let _e188 = i_1;
                n_1 = (_e187 + f32(_e188));
            } else {
                let _e191 = i_1;
                if (_e191 > 25i) {
                    break;
                }
                let _e193 = i_1;
                let _e194 = f32(_e193);
                if ((_e194 - (floor((_e194 / 2f)) * 2f)) < 0.5f) {
                    let _e200 = k;
                    let _e201 = i_1;
                    n_1 = ((_e200 + floor((f32(_e201) * 0.5f))) - 6f);
                    let _e207 = n_1;
                    let _e210 = n_1;
                    let _e211 = turn;
                    an = (6.2831855f * fract((fract((_e207 * 0.375f)) + (_e210 * _e211))));
                    let _e216 = an;
                    let _e218 = an;
                    u = vec2<f32>(cos(_e216), sin(_e218));
                    let _e222 = ray[0u];
                    let _e224 = u[1u];
                    let _e227 = ray[1u];
                    let _e229 = u[0u];
                    let _e232 = ray;
                    let _e233 = u;
                    off = atan2(((_e222 * _e224) - (_e227 * _e229)), dot(_e232, _e233));
                    let _e236 = c_1;
                    let _e237 = n_1;
                    let _e238 = flow;
                    let _e243 = r_1;
                    let _e245 = r_1;
                    let _e246 = off;
                    v = vec2<f32>(((_e236 * sqrt(max((_e237 + _e238), 0f))) - _e243), (_e245 * _e246));
                    let _e249 = v;
                    let _e250 = arm;
                    let _e253 = arm2_;
                    let _e257 = n_1;
                    n_1 = (_e257 + (13f * floor((-(dot(_e249, _e250)) / _e253))));
                } else {
                    let _e259 = n_1;
                    n_1 = (_e259 + 13f);
                }
            }
            let _e261 = n_1;
            let _e262 = first;
            if (_e261 < _e262) {
                continue;
            }
            let _e264 = n_1;
            let _e267 = n_1;
            let _e268 = turn;
            an_1 = (6.2831855f * fract((fract((_e264 * 0.375f)) + (_e267 * _e268))));
            let _e273 = c_1;
            let _e274 = n_1;
            let _e275 = flow;
            let _e279 = an_1;
            let _e281 = an_1;
            let _e284 = (vec2<f32>(cos(_e279), sin(_e281)) * (_e273 * sqrt((_e274 + _e275))));
            let _e285 = n_1;
            s_1 = vec3<f32>(_e284.x, _e284.y, _e285);
            let _e289 = s_1;
            let _e291 = P;
            let _e293 = s_1;
            let _e295 = P;
            d = dot((_e289.xy - _e291), (_e293.xy - _e295));
            let _e298 = d;
            let _e299 = d1_;
            if (_e298 < _e299) {
                let _e301 = d1_;
                d2_ = _e301;
                let _e302 = s1_;
                s2_ = _e302;
                let _e303 = d;
                d1_ = _e303;
                let _e304 = s_1;
                s1_ = _e304;
            } else {
                let _e305 = d;
                let _e306 = d2_;
                if (_e305 < _e306) {
                    let _e308 = d;
                    d2_ = _e308;
                    let _e309 = s_1;
                    s2_ = _e309;
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e310 = i_1;
            i_1 = (_e310 + 1i);
        }
    }
    let _e312 = s2_;
    let _e314 = s1_;
    gap = max(length((_e312.xy - _e314.xy)), 0.00001f);
    let _e319 = d2_;
    let _e320 = d1_;
    let _e323 = gap;
    edge = ((0.5f * (_e319 - _e320)) / _e323);
    let _e326 = s1_[2u];
    param_5 = (_e326 + 100f);
    let _e328 = gl_hash((&param_5));
    h = _e328;
    let _e330 = uniforms.progress;
    let _e332 = h;
    let _e337 = h;
    let _e341 = uniforms.progress;
    on = (smoothstep(0f, 1f, (((_e330 - 0.02f) - (0.1f * _e332)) / 0.2f)) * smoothstep(0f, 1f, (((0.98f - (0.1f * _e337)) - _e341) / 0.2f)));
    let _e346 = on;
    let _e348 = c_1;
    let _e350 = on;
    let _e353 = d1_;
    let _e356 = on;
    disc = smoothstep(-0.0012f, 0.0012f, (((((_e346 * 2.2f) * _e348) + smoothstep(0.7f, 1f, _e350)) - sqrt(_e353)) - (0.0024f * (1f - _e356))));
    let _e361 = on;
    let _e363 = disc;
    disc = (_e363 * smoothstep(0f, 0.1f, _e361));
    let _e365 = c_1;
    let _e367 = s1_;
    param_6 = _e367;
    let _e368 = a_1;
    param_7 = _e368;
    param_8 = (0.5f * _e365);
    let _e369 = paint((&param_6), (&param_7), (&param_8));
    let _e370 = c_1;
    let _e372 = s2_;
    param_9 = _e372;
    let _e373 = a_1;
    param_10 = _e373;
    param_11 = (0.5f * _e370);
    let _e374 = paint((&param_9), (&param_10), (&param_11));
    let _e375 = edge;
    seed = mix(_e369, _e374, vec4((0.5f - (0.5f * smoothstep(0f, 0.0012f, _e375)))));
    let _e381 = on;
    let _e383 = on;
    let _e385 = gap;
    let _e386 = arm2_;
    line = (((0.28f * _e381) * _e383) * smoothstep(0.008f, 0.022f, min(_e385, sqrt(_e386))));
    let _e391 = line;
    let _e392 = edge;
    let _e397 = seed;
    let _e399 = (_e397.xyz * (1f - (_e391 * (1f - smoothstep(0f, 0.0048f, _e392)))));
    seed[0u] = _e399.x;
    seed[1u] = _e399.y;
    seed[2u] = _e399.z;
    let _e407 = uniforms.progress;
    if (_e407 < 0.5f) {
        let _e409 = (*uv_2);
        param_12 = _e409;
        let _e410 = getFromColor((&param_12));
        local = _e410;
    } else {
        let _e411 = (*uv_2);
        param_13 = _e411;
        let _e412 = getToColor((&param_13));
        local = _e412;
    }
    let _e413 = local;
    param_14 = _e413;
    let _e414 = premultiply((&param_14));
    let _e415 = seed;
    let _e416 = disc;
    col = mix(_e414, _e415, vec4(_e416));
    let _e419 = col;
    let _e422 = col[3u];
    let _e425 = (_e419.xyz / vec3(max(_e422, 0.00001f)));
    let _e427 = col[3u];
    return vec4<f32>(_e425.x, _e425.y, _e425.z, _e427);
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.seeds = params.seeds;
    uniforms.drift = params.drift;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
