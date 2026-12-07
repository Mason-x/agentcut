// Adapted from gl-transitions@3.7.0 (StarTrails)
struct Params {
    turn: f32,
    density: f32,
    glow: f32,
    pole_x: f32,
    pole_y: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    turn: f32,
    density: f32,
    glow: f32,
    pole: vec2<f32>,
}

var<private> uniforms: GlUniforms;


fn premultiplied(c: ptr<function, vec4<f32>>) -> vec4<f32> {
    let _e56 = (*c);
    let _e59 = (*c)[3u];
    let _e60 = (_e56.xyz * _e59);
    let _e62 = (*c)[3u];
    return vec4<f32>(_e60.x, _e60.y, _e60.z, _e62);
}

fn getToColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn mirrored(u: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e56 = (*u);
    let _e57 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e56 - (floor((_e56 / _e57)) * _e57)))));
}

fn toAt(v: ptr<function, vec2<f32>>) -> vec4<f32> {
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec4<f32>;

    let _e59 = (*v);
    let _e61 = uniforms.ratio;
    let _e65 = uniforms.pole;
    param = ((_e59 / vec2<f32>(_e61, 1f)) + _e65);
    let _e67 = mirrored((&param));
    param_1 = _e67;
    let _e68 = getToColor((&param_1));
    param_2 = _e68;
    let _e69 = premultiplied((&param_2));
    return _e69;
}

fn burn(c_1: ptr<function, vec4<f32>>, k: ptr<function, f32>) -> f32 {
    let _e57 = (*k);
    let _e59 = (*c_1);
    let _e61 = (*c_1);
    return (1f + (((2.5f * _e57) * dot(_e59.xyz, _e61.xyz)) / 3f));
}

fn incoming(a: ptr<function, f32>) -> f32 {
    let _e56 = (*a);
    return smoothstep(0.3f, 0.7f, _e56);
}

fn getFromColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn fromAt(v_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    var param_3: vec2<f32>;
    var param_4: vec2<f32>;
    var param_5: vec4<f32>;

    let _e59 = (*v_1);
    let _e61 = uniforms.ratio;
    let _e65 = uniforms.pole;
    param_3 = ((_e59 / vec2<f32>(_e61, 1f)) + _e65);
    let _e67 = mirrored((&param_3));
    param_4 = _e67;
    let _e68 = getFromColor((&param_4));
    param_5 = _e68;
    let _e69 = premultiplied((&param_5));
    return _e69;
}

fn rot(v_2: ptr<function, vec2<f32>>, a_1: ptr<function, f32>) -> vec2<f32> {
    var c_2: f32;
    var s: f32;

    let _e59 = (*a_1);
    c_2 = cos(_e59);
    let _e61 = (*a_1);
    s = sin(_e61);
    let _e64 = (*v_2)[0u];
    let _e65 = c_2;
    let _e68 = (*v_2)[1u];
    let _e69 = s;
    let _e73 = (*v_2)[0u];
    let _e74 = s;
    let _e77 = (*v_2)[1u];
    let _e78 = c_2;
    return vec2<f32>(((_e64 * _e65) - (_e68 * _e69)), ((_e73 * _e74) + (_e77 * _e78)));
}

fn gl_hash(p: ptr<function, vec2<f32>>) -> f32 {
    var q: vec3<f32>;

    let _e57 = (*p);
    q = fract((_e57.xyx * 0.1031f));
    let _e61 = q;
    let _e62 = q;
    let _e67 = q;
    q = (_e67 + vec3(dot(_e61, (_e62.yzx + vec3(33.33f)))));
    let _e71 = q[0u];
    let _e73 = q[1u];
    let _e76 = q[2u];
    return fract(((_e71 + _e73) * _e76));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var head: f32;
    var tail: f32;
    var k_1: f32;
    var d: vec2<f32>;
    var r: f32;
    var f: vec2<f32>;
    var g: vec2<f32>;
    var shift: f32;
    var param_6: vec2<f32>;
    var sum: vec4<f32>;
    var total: f32;
    var i: i32;
    var u_1: f32;
    var a_2: f32;
    var c_3: vec4<f32>;
    var param_7: vec2<f32>;
    var param_8: f32;
    var param_9: vec2<f32>;
    var w: f32;
    var param_10: f32;
    var param_11: vec4<f32>;
    var param_12: f32;
    var param_13: vec2<f32>;
    var param_14: f32;
    var param_15: vec2<f32>;
    var param_16: f32;
    var param_17: vec4<f32>;
    var param_18: f32;
    var col: vec4<f32>;
    var e: vec2<f32>;
    var middle: f32;
    var reach: f32;
    var l: i32;
    var w_1: f32;
    var ring: f32;
    var x: f32;
    var rim: f32;
    var best: f32;
    var at: f32;
    var home: vec2<f32>;
    var j: i32;
    var id: vec2<f32>;
    var rc: f32;
    var param_19: vec2<f32>;
    var ta: f32;
    var param_20: vec2<f32>;
    var q_1: vec2<f32>;
    var param_21: vec2<f32>;
    var param_22: f32;
    var off: f32;
    var local: f32;
    var on: f32;
    var dist: f32;
    var mag: f32;
    var param_23: vec2<f32>;
    var wide: f32;
    var aged: f32;
    var lit: f32;
    var c_4: vec4<f32>;
    var param_24: vec2<f32>;
    var param_25: vec2<f32>;
    var param_26: f32;
    var param_27: vec2<f32>;
    var local_1: f32;
    var param_28: f32;

    let _e122 = uniforms.progress;
    head = smoothstep(0f, 0.76f, _e122);
    let _e125 = uniforms.progress;
    tail = smoothstep(0.24f, 1f, _e125);
    let _e127 = head;
    let _e128 = tail;
    k_1 = smoothstep(0.03f, 0.45f, (_e127 - _e128));
    let _e131 = (*uv_2);
    let _e133 = uniforms.pole;
    let _e136 = uniforms.ratio;
    d = ((_e131 - _e133) * vec2<f32>(_e136, 1f));
    let _e139 = d;
    r = length(_e139);
    let _e141 = tail;
    let _e142 = head;
    f = min(vec2<f32>(_e141, _e142), vec2(0.7f));
    let _e146 = tail;
    let _e147 = head;
    g = max(vec2<f32>(_e146, _e147), vec2(0.3f));
    let _e152 = f[1u];
    let _e154 = f[0u];
    f[1u] = max(_e152, (_e154 + 0.00001f));
    let _e159 = g[1u];
    let _e161 = g[0u];
    g[1u] = max(_e159, (_e161 + 0.00001f));
    let _e165 = r;
    param_6 = vec2<f32>(floor((_e165 * 300f)), 7f);
    let _e169 = gl_hash((&param_6));
    shift = _e169;
    sum = vec4<f32>(0f, 0f, 0f, 0f);
    total = 0f;
    i = 0i;
    loop {
        let _e170 = i;
        if (_e170 < 13i) {
            let _e172 = i;
            let _e174 = shift;
            u_1 = ((f32(_e172) + _e174) / 13f);
            let _e178 = f[0u];
            let _e180 = f[1u];
            let _e181 = u_1;
            a_2 = mix(_e178, _e180, _e181);
            let _e183 = a_2;
            let _e186 = uniforms.turn;
            let _e188 = d;
            param_7 = _e188;
            param_8 = (-(_e183) * _e186);
            let _e189 = rot((&param_7), (&param_8));
            param_9 = _e189;
            let _e190 = fromAt((&param_9));
            c_3 = _e190;
            let _e192 = f[1u];
            let _e194 = f[0u];
            let _e196 = a_2;
            param_10 = _e196;
            let _e197 = incoming((&param_10));
            let _e200 = c_3;
            param_11 = _e200;
            let _e201 = k_1;
            param_12 = _e201;
            let _e202 = burn((&param_11), (&param_12));
            w = (((_e192 - _e194) * (1f - _e197)) * _e202);
            let _e204 = w;
            let _e205 = c_3;
            let _e207 = sum;
            sum = (_e207 + (_e205 * _e204));
            let _e209 = w;
            let _e210 = total;
            total = (_e210 + _e209);
            let _e213 = g[0u];
            let _e215 = g[1u];
            let _e216 = u_1;
            a_2 = mix(_e213, _e215, _e216);
            let _e218 = a_2;
            let _e221 = uniforms.turn;
            let _e223 = d;
            param_13 = _e223;
            param_14 = ((1f - _e218) * _e221);
            let _e224 = rot((&param_13), (&param_14));
            param_15 = _e224;
            let _e225 = toAt((&param_15));
            c_3 = _e225;
            let _e227 = g[1u];
            let _e229 = g[0u];
            let _e231 = a_2;
            param_16 = _e231;
            let _e232 = incoming((&param_16));
            let _e234 = c_3;
            param_17 = _e234;
            let _e235 = k_1;
            param_18 = _e235;
            let _e236 = burn((&param_17), (&param_18));
            w = (((_e227 - _e229) * _e232) * _e236);
            let _e238 = w;
            let _e239 = c_3;
            let _e241 = sum;
            sum = (_e241 + (_e239 * _e238));
            let _e243 = w;
            let _e244 = total;
            total = (_e244 + _e243);
            continue;
        } else {
            break;
        }
        continuing {
            let _e246 = i;
            i = (_e246 + 1i);
        }
    }
    let _e248 = sum;
    let _e249 = total;
    col = (_e248 / vec4(_e249));
    let _e253 = col[3u];
    if (_e253 <= 0f) {
        return vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e255 = k_1;
    let _e258 = col;
    let _e260 = (_e258.xyz * (1f - (0.45f * _e255)));
    col[0u] = _e260.x;
    col[1u] = _e260.y;
    col[2u] = _e260.z;
    let _e267 = d;
    let _e268 = r;
    e = (_e267 / vec2(max(_e268, 0.0001f)));
    let _e272 = head;
    let _e273 = tail;
    let _e277 = uniforms.turn;
    middle = ((0.5f * (_e272 + _e273)) * _e277);
    let _e279 = head;
    let _e280 = tail;
    let _e284 = uniforms.turn;
    reach = ((0.5f * (_e279 - _e280)) * abs(_e284));
    l = 0i;
    loop {
        let _e287 = l;
        if (_e287 < 2i) {
            let _e289 = l;
            let _e293 = uniforms.density;
            w_1 = (select(0.027f, 0.014f, (_e289 == 0i)) / max(_e293, 0.1f));
            let _e296 = r;
            let _e297 = w_1;
            ring = floor((_e296 / _e297));
            let _e300 = r;
            let _e301 = w_1;
            let _e303 = ring;
            x = ((_e300 / _e301) - _e303);
            let _e305 = x;
            let _e306 = x;
            rim = smoothstep(0f, 0.2f, min(_e305, (1f - _e306)));
            best = 0f;
            at = 0f;
            home = vec2<f32>(0f, 0f);
            j = 0i;
            loop {
                let _e310 = j;
                if (_e310 < 6i) {
                    let _e312 = ring;
                    let _e313 = l;
                    let _e317 = j;
                    id = vec2<f32>((_e312 + (400f * f32(_e313))), f32(_e317));
                    let _e320 = ring;
                    let _e322 = id;
                    param_19 = (_e322 + vec2(5f));
                    let _e325 = gl_hash((&param_19));
                    let _e328 = w_1;
                    rc = (((_e320 + 0.3f) + (0.4f * _e325)) * _e328);
                    let _e330 = j;
                    let _e332 = id;
                    param_20 = _e332;
                    let _e333 = gl_hash((&param_20));
                    ta = ((6.2831855f * (f32(_e330) + _e333)) / 6f);
                    let _e337 = ta;
                    let _e339 = middle;
                    let _e341 = e;
                    param_21 = _e341;
                    param_22 = (-(_e337) - _e339);
                    let _e342 = rot((&param_21), (&param_22));
                    q_1 = _e342;
                    let _e344 = q_1[0u];
                    if (_e344 < -0.9f) {
                        local = 3f;
                    } else {
                        let _e347 = q_1[1u];
                        let _e349 = q_1[0u];
                        local = atan2(_e347, _e349);
                    }
                    let _e351 = local;
                    off = _e351;
                    let _e352 = off;
                    let _e353 = reach;
                    let _e355 = reach;
                    on = clamp(_e352, -(_e353), _e355);
                    let _e357 = r;
                    let _e358 = rc;
                    let _e360 = off;
                    let _e361 = on;
                    let _e363 = r;
                    dist = length(vec2<f32>((_e357 - _e358), ((_e360 - _e361) * _e363)));
                    let _e367 = id;
                    param_23 = (_e367 + vec2(31f));
                    let _e370 = gl_hash((&param_23));
                    mag = _e370;
                    let _e371 = w_1;
                    let _e372 = mag;
                    let _e373 = mag;
                    wide = (_e371 * mix(0.1f, 0.24f, (_e372 * _e373)));
                    let _e377 = on;
                    let _e380 = uniforms.turn;
                    let _e383 = reach;
                    aged = mix(0.4f, 1f, (0.5f + (((0.5f * _e377) * sign(_e380)) / max(_e383, 0.0001f))));
                    let _e388 = dist;
                    let _e390 = dist;
                    let _e392 = wide;
                    let _e393 = wide;
                    let _e397 = mag;
                    let _e401 = aged;
                    let _e403 = rim;
                    lit = (((exp(((-(_e388) * _e390) / (_e392 * _e393))) * (0.3f + (0.9f * _e397))) * _e401) * _e403);
                    let _e405 = lit;
                    let _e406 = best;
                    if (_e405 > _e406) {
                        let _e408 = lit;
                        best = _e408;
                        let _e409 = on;
                        at = _e409;
                        let _e410 = rc;
                        let _e411 = ta;
                        let _e413 = ta;
                        home = (vec2<f32>(cos(_e411), sin(_e413)) * _e410);
                    }
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e417 = j;
                    j = (_e417 + 1i);
                }
            }
            let _e419 = home;
            param_24 = _e419;
            let _e420 = fromAt((&param_24));
            let _e421 = home;
            param_25 = _e421;
            let _e423 = uniforms.turn;
            param_26 = _e423;
            let _e424 = rot((&param_25), (&param_26));
            param_27 = _e424;
            let _e425 = toAt((&param_27));
            let _e426 = head;
            let _e427 = tail;
            let _e430 = at;
            let _e432 = uniforms.turn;
            if (abs(_e432) < 0.001f) {
                local_1 = 0.001f;
            } else {
                let _e436 = uniforms.turn;
                local_1 = _e436;
            }
            let _e437 = local_1;
            param_28 = ((0.5f * (_e426 + _e427)) + (_e430 / _e437));
            let _e440 = incoming((&param_28));
            c_4 = mix(_e420, _e425, vec4(_e440));
            let _e443 = k_1;
            let _e445 = uniforms.glow;
            let _e447 = best;
            let _e449 = c_4;
            let _e452 = c_4;
            let _e458 = col;
            let _e460 = (_e458.xyz + ((_e449.xyz * ((_e443 * _e445) * _e447)) * (0.5f + (1.1f * dot(_e452.xyz, vec3<f32>(0.333f, 0.333f, 0.333f))))));
            col[0u] = _e460.x;
            col[1u] = _e460.y;
            col[2u] = _e460.z;
            continue;
        } else {
            break;
        }
        continuing {
            let _e467 = l;
            l = (_e467 + 1i);
        }
    }
    let _e469 = col;
    let _e472 = col[3u];
    let _e476 = min((_e469.xyz / vec3(_e472)), vec3(1f));
    let _e478 = col[3u];
    return vec4<f32>(_e476.x, _e476.y, _e476.z, _e478);
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.turn = params.turn;
    uniforms.density = params.density;
    uniforms.glow = params.glow;
    uniforms.pole = vec2<f32>(params.pole_x, params.pole_y);
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
