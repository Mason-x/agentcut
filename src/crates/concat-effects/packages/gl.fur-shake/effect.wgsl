// Adapted from gl-transitions@3.7.0 (FurShake)
struct Params {
    fur: f32,
    density: f32,
    shake: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    fur: f32,
    density: f32,
    shake: f32,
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

fn image(st: ptr<function, vec2<f32>>, s: ptr<function, f32>) -> vec4<f32> {
    var a: vec4<f32>;
    var param: vec2<f32>;
    var b: vec4<f32>;
    var param_1: vec2<f32>;
    var c: vec4<f32>;
    var local: vec4<f32>;

    let _e85 = (*st);
    param = _e85;
    let _e86 = getFromColor((&param));
    a = _e86;
    let _e87 = (*st);
    param_1 = _e87;
    let _e88 = getToColor((&param_1));
    b = _e88;
    let _e89 = a;
    let _e92 = a[3u];
    let _e93 = (_e89.xyz * _e92);
    let _e95 = a[3u];
    let _e100 = b;
    let _e103 = b[3u];
    let _e104 = (_e100.xyz * _e103);
    let _e106 = b[3u];
    let _e111 = (*s);
    c = mix(vec4<f32>(_e93.x, _e93.y, _e93.z, _e95), vec4<f32>(_e104.x, _e104.y, _e104.z, _e106), vec4(_e111));
    let _e115 = c[3u];
    if (_e115 > 0f) {
        let _e117 = c;
        let _e120 = c[3u];
        let _e122 = (_e117.xyz / vec3(_e120));
        let _e124 = c[3u];
        local = vec4<f32>(_e122.x, _e122.y, _e122.z, _e124);
    } else {
        local = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e129 = local;
    return _e129;
}

fn mirror(v: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e78 = (*v);
    let _e79 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e78 - (floor((_e78 / _e79)) * _e79)))));
}

fn hash2(p: ptr<function, vec2<f32>>) -> vec2<f32> {
    var p3_: vec3<f32>;

    let _e79 = (*p);
    p3_ = fract((_e79.xyx * vec3<f32>(0.1031f, 0.103f, 0.0973f)));
    let _e83 = p3_;
    let _e84 = p3_;
    let _e89 = p3_;
    p3_ = (_e89 + vec3(dot(_e83, (_e84.yzx + vec3(7.31f)))));
    let _e92 = p3_;
    let _e94 = p3_;
    let _e97 = p3_;
    return fract(((_e92.xx + _e94.yz) * _e97.zy));
}

fn noise(p_1: ptr<function, vec2<f32>>) -> f32 {
    var i: vec2<f32>;
    var f: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<f32>;
    var param_5: vec2<f32>;

    let _e84 = (*p_1);
    i = floor(_e84);
    let _e86 = (*p_1);
    let _e87 = i;
    f = (_e86 - _e87);
    let _e89 = f;
    let _e90 = f;
    let _e92 = f;
    f = ((_e89 * _e90) * (vec2(3f) - (_e92 * 2f)));
    let _e97 = i;
    param_2 = _e97;
    let _e98 = hash2((&param_2));
    let _e100 = i;
    param_3 = (_e100 + vec2<f32>(1f, 0f));
    let _e102 = hash2((&param_3));
    let _e105 = f[0u];
    let _e107 = i;
    param_4 = (_e107 + vec2<f32>(0f, 1f));
    let _e109 = hash2((&param_4));
    let _e111 = i;
    param_5 = (_e111 + vec2<f32>(1f, 1f));
    let _e113 = hash2((&param_5));
    let _e116 = f[0u];
    let _e119 = f[1u];
    return mix(mix(_e98.x, _e102.x, _e105), mix(_e109.x, _e113.x, _e116), _e119);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p_2: f32;
    var asp: vec2<f32>;
    var g: f32;
    var e: f32;
    var ph: f32;
    var q: vec2<f32>;
    var lag: f32;
    var roll: f32;
    var whip: f32;
    var lie: vec2<f32>;
    var param_6: vec2<f32>;
    var param_7: vec2<f32>;
    var n: f32;
    var cover: f32;
    var hh: f32;
    var across: f32;
    var tuft: f32;
    var id: f32;
    var shift: vec2<f32>;
    var i_1: i32;
    var h: f32;
    var at: vec2<f32>;
    var cl: vec2<f32>;
    var dc: vec2<f32>;
    var param_8: vec2<f32>;
    var g2_: vec2<f32>;
    var row: f32;
    var slide: f32;
    var param_9: vec2<f32>;
    var c_1: vec2<f32>;
    var r2_: vec2<f32>;
    var param_10: vec2<f32>;
    var o: vec2<f32>;
    var len: f32;
    var rad: f32;
    var v_1: vec2<f32>;
    var m: f32;
    var root: vec2<f32>;
    var st_1: vec2<f32>;
    var param_11: vec2<f32>;
    var when: f32;
    var param_12: vec2<f32>;
    var clock: f32;
    var s_1: f32;
    var col: vec4<f32>;
    var param_13: vec2<f32>;
    var param_14: f32;
    var lit: f32;
    var sheen: f32;
    var furry: vec3<f32>;

    let _e129 = uniforms.progress;
    p_2 = _e129;
    let _e131 = uniforms.ratio;
    asp = vec2<f32>(_e131, 1f);
    let _e133 = p_2;
    let _e135 = p_2;
    g = (smoothstep(0f, 0.24f, _e133) * (1f - smoothstep(0.74f, 1f, _e135)));
    let _e139 = p_2;
    let _e141 = p_2;
    e = (smoothstep(0.14f, 0.36f, _e139) * (1f - smoothstep(0.6f, 0.88f, _e141)));
    let _e145 = p_2;
    ph = (15.707963f * _e145);
    let _e147 = (*uv_2);
    let _e150 = asp;
    q = ((_e147 - vec2(0.5f)) * _e150);
    let _e153 = q[1u];
    lag = (1.5f * _e153);
    let _e156 = uniforms.shake;
    let _e157 = e;
    let _e159 = ph;
    let _e160 = lag;
    roll = ((_e156 * _e157) * sin((_e159 + _e160)));
    let _e165 = uniforms.shake;
    let _e166 = e;
    let _e168 = ph;
    let _e169 = lag;
    whip = ((_e165 * _e166) * sin(((_e168 + _e169) - 1.1f)));
    let _e174 = roll;
    let _e177 = q[0u];
    q[0u] = (_e177 - (0.09f * _e174));
    let _e181 = uniforms.shake;
    let _e183 = e;
    let _e185 = ph;
    let _e186 = lag;
    let _e191 = q[0u];
    let _e194 = q[1u];
    q[1u] = (_e194 - ((((0.03f * _e181) * _e183) * cos((_e185 + _e186))) * _e191));
    let _e197 = q;
    param_6 = ((_e197 * 2.3f) + vec2(11f));
    let _e201 = noise((&param_6));
    let _e204 = q;
    param_7 = ((_e204 * 2f) + vec2(7f));
    let _e208 = noise((&param_7));
    lie = vec2<f32>((1.1f * (_e201 - 0.5f)), (-0.75f + (0.5f * (_e208 - 0.5f))));
    let _e213 = whip;
    let _e216 = lie[0u];
    lie[0u] = (_e216 + (1.5f * _e213));
    let _e220 = uniforms.fur;
    let _e221 = g;
    let _e224 = lie;
    lie = (_e224 * (_e220 * mix(0.4f, 1f, _e221)));
    let _e227 = uniforms.density;
    n = max(_e227, 10f);
    cover = 0f;
    hh = 0f;
    across = 0f;
    tuft = 0f;
    id = 0f;
    shift = vec2<f32>(0f, 0f);
    i_1 = 0i;
    loop {
        let _e229 = i_1;
        if (_e229 < 18i) {
            let _e231 = i_1;
            h = (1f - ((f32(_e231) + 0.5f) / 18f));
            let _e236 = q;
            let _e237 = lie;
            let _e238 = h;
            let _e240 = h;
            at = (_e236 - ((_e237 * _e238) * sqrt(_e240)));
            let _e244 = at;
            let _e245 = n;
            cl = floor(((_e244 * _e245) / vec2(7f)));
            let _e250 = at;
            let _e251 = cl;
            let _e254 = cl;
            param_8 = (_e254 + vec2(103f));
            let _e257 = hash2((&param_8));
            let _e261 = n;
            dc = (_e250 - ((((_e251 + vec2(0.25f)) + (_e257 * 0.5f)) * 7f) / vec2(_e261)));
            let _e265 = dc;
            let _e267 = h;
            let _e269 = h;
            let _e271 = at;
            at = (_e271 + (((_e265 * 0.45f) * _e267) * _e269));
            let _e273 = at;
            let _e274 = n;
            g2_ = (_e273 * _e274);
            let _e277 = g2_[1u];
            row = floor(_e277);
            let _e279 = row;
            param_9 = vec2<f32>(_e279, 57f);
            let _e281 = hash2((&param_9));
            slide = _e281.x;
            let _e283 = slide;
            let _e285 = g2_[0u];
            g2_[0u] = (_e285 + _e283);
            let _e288 = g2_;
            c_1 = floor(_e288);
            let _e290 = c_1;
            param_10 = (_e290 + vec2(31f));
            let _e293 = hash2((&param_10));
            r2_ = _e293;
            let _e294 = g2_;
            let _e295 = c_1;
            let _e299 = r2_;
            o = (((_e294 - _e295) - vec2(0.3f)) - (_e299 * 0.4f));
            let _e303 = r2_[0u];
            let _e306 = r2_[1u];
            len = (0.5f + (0.5f * fract(((_e303 * 7.3f) + (_e306 * 3.1f)))));
            let _e312 = h;
            let _e313 = len;
            rad = (0.62f * (1f - (_e312 / _e313)));
            let _e317 = rad;
            if (_e317 > 0f) {
                let _e319 = lie;
                let _e320 = n;
                let _e323 = h;
                v_1 = ((((_e319 * _e320) * 1.5f) * sqrt(_e323)) / vec2(18f));
                let _e328 = v_1;
                let _e329 = o;
                let _e330 = v_1;
                let _e332 = v_1;
                let _e333 = v_1;
                let _e339 = o;
                o = (_e339 - (_e328 * clamp((dot(_e329, _e330) / max(dot(_e332, _e333), 0.00001f)), -0.5f, 0.5f)));
                let _e341 = cover;
                let _e343 = rad;
                let _e344 = o;
                let _e351 = rad;
                m = (((1f - _e341) * clamp((0.5f + ((_e343 - length(_e344)) * 6f)), 0f, 1f)) * smoothstep(0f, 0.1f, _e351));
                let _e354 = m;
                let _e355 = cover;
                cover = (_e355 + _e354);
                let _e357 = m;
                let _e358 = h;
                let _e360 = hh;
                hh = (_e360 + (_e357 * _e358));
                let _e362 = m;
                let _e364 = o[0u];
                let _e366 = rad;
                let _e368 = across;
                across = (_e368 + ((_e362 * _e364) / _e366));
                let _e370 = m;
                let _e371 = dc;
                let _e374 = n;
                let _e377 = tuft;
                tuft = (_e377 + (((_e370 * length(_e371)) * _e374) / 7f));
                let _e379 = m;
                let _e381 = r2_[1u];
                let _e383 = id;
                id = (_e383 + (_e379 * _e381));
                let _e385 = m;
                let _e386 = c_1;
                let _e389 = slide;
                let _e392 = n;
                let _e395 = q;
                let _e398 = shift;
                shift = (_e398 + (((((_e386 + vec2(0.5f)) - vec2<f32>(_e389, 0f)) / vec2(_e392)) - _e395) * _e385));
            }
            let _e400 = cover;
            if (_e400 > 0.97f) {
                break;
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e402 = i_1;
            i_1 = (_e402 + 1i);
        }
    }
    let _e404 = cover;
    let _e407 = id;
    id = (_e407 + (0.5f * (1f - _e404)));
    let _e409 = q;
    let _e410 = shift;
    root = (_e409 + _e410);
    let _e412 = q;
    let _e413 = g;
    let _e414 = shift;
    let _e417 = asp;
    param_11 = (((_e412 + (_e414 * _e413)) / _e417) + vec2(0.5f));
    let _e421 = mirror((&param_11));
    st_1 = _e421;
    let _e422 = root;
    param_12 = ((_e422 * 4f) + vec2(20f));
    let _e426 = noise((&param_12));
    let _e428 = id;
    when = (0.34f + (0.32f * ((0.65f * _e426) + (0.35f * _e428))));
    let _e433 = p_2;
    let _e435 = uniforms.shake;
    let _e437 = e;
    let _e439 = ph;
    let _e440 = lag;
    clock = (_e433 + (((0.03f * _e435) * _e437) * sin((2f * ((_e439 + _e440) - 1.1f)))));
    let _e447 = when;
    let _e449 = when;
    let _e451 = clock;
    let _e452 = hh;
    s_1 = smoothstep((_e447 - 0.05f), (_e449 + 0.05f), (_e451 + (0.06f * (_e452 - 0.5f))));
    let _e457 = st_1;
    param_13 = _e457;
    let _e458 = s_1;
    param_14 = _e458;
    let _e459 = image((&param_13), (&param_14));
    col = _e459;
    let _e460 = hh;
    let _e463 = id;
    let _e466 = tuft;
    let _e469 = hh;
    lit = ((mix(0.45f, 1.12f, smoothstep(0f, 0.6f, _e460)) * mix(0.82f, 1.12f, _e463)) * (1f - ((0.35f * smoothstep(0.2f, 0.8f, _e466)) * _e469)));
    let _e473 = roll;
    let _e476 = q[0u];
    let _e481 = lit;
    lit = (_e481 * (1f - ((0.16f * _e473) * sin((_e476 * 3f)))));
    let _e483 = across;
    sheen = max(0f, (1f - abs((_e483 + 0.35f))));
    let _e488 = col;
    let _e490 = lit;
    let _e492 = sheen;
    let _e494 = sheen;
    let _e496 = hh;
    let _e499 = col[3u];
    let _e501 = col;
    furry = ((_e488.xyz * _e490) + ((vec3((0.3f * _e499)) + _e501.xyz) * (((0.18f * _e492) * _e494) * _e496)));
    let _e507 = col;
    let _e509 = furry;
    let _e510 = g;
    let _e512 = mix(_e507.xyz, _e509, vec3(_e510));
    let _e514 = col[3u];
    return vec4<f32>(_e512.x, _e512.y, _e512.z, _e514);
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.fur = params.fur;
    uniforms.density = params.density;
    uniforms.shake = params.shake;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
