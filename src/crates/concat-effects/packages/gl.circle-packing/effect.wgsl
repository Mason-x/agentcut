// Adapted from gl-transitions@3.7.0 (CirclePacking)
struct Params {
    depth: f32,
    line_color: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    depth: f32,
    lineColor: vec4<f32>,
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

fn rot(v: ptr<function, vec2<f32>>, a: ptr<function, f32>) -> vec2<f32> {
    var c: f32;
    var s: f32;

    let _e66 = (*a);
    c = cos(_e66);
    let _e68 = (*a);
    s = sin(_e68);
    let _e70 = c;
    let _e72 = (*v)[0u];
    let _e74 = s;
    let _e76 = (*v)[1u];
    let _e79 = s;
    let _e81 = (*v)[0u];
    let _e83 = c;
    let _e85 = (*v)[1u];
    return vec2<f32>(((_e70 * _e72) - (_e74 * _e76)), ((_e79 * _e81) + (_e83 * _e85)));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p: f32;
    var asp: vec2<f32>;
    var Rd: f32;
    var turn: f32;
    var z: vec2<f32>;
    var param: vec2<f32>;
    var param_1: f32;
    var a_1: vec2<f32>;
    var k: f32;
    var d: vec2<f32>;
    var w: vec2<f32>;
    var P: vec2<f32>;
    var cc: vec2<f32>;
    var cr: f32;
    var level: i32;
    var i: i32;
    var n: f32;
    var o: vec2<f32>;
    var steps: array<vec3<f32>, 12>;
    var c_1: vec2<f32>;
    var r: f32;
    var j: i32;
    var i_1: i32;
    var s_1: vec3<f32>;
    var q: f32;
    var q_1: f32;
    var local: f32;
    var rad: f32;
    var rho: f32;
    var t: f32;
    var thr: f32;
    var local_1: f32;
    var fill: f32;
    var aa: f32;
    var e: f32;
    var m: f32;
    var dust: f32;
    var open: f32;
    var line: f32;
    var rw: f32;
    var rim: f32;
    var center: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: f32;
    var tuv: vec2<f32>;
    var from_: vec4<f32>;
    var param_4: vec2<f32>;
    var to: vec4<f32>;
    var param_5: vec2<f32>;
    var dir: vec2<f32>;
    var param_6: vec2<f32>;
    var param_7: f32;
    var inner: f32;
    var c_2: vec4<f32>;
    var local_2: vec4<f32>;

    let _e119 = uniforms.progress;
    p = _e119;
    let _e121 = uniforms.ratio;
    asp = vec2<f32>(_e121, 1f);
    let _e123 = asp;
    Rd = ((0.5f * length(_e123)) * 1.04f);
    let _e127 = p;
    turn = (0.35f - (0.25f * _e127));
    let _e130 = (*uv_2);
    let _e133 = asp;
    let _e135 = Rd;
    param = (((_e130 - vec2(0.5f)) * _e133) / vec2(_e135));
    let _e138 = turn;
    param_1 = _e138;
    let _e139 = rot((&param), (&param_1));
    z = _e139;
    a_1 = vec2<f32>(0f, -1f);
    k = 1.7320509f;
    let _e140 = z;
    let _e141 = a_1;
    d = (_e140 - _e141);
    let _e143 = d;
    let _e144 = k;
    let _e146 = d;
    let _e147 = d;
    w = ((_e143 * _e144) / vec2(max(dot(_e146, _e147), 0.000001f)));
    let _e153 = w[0u];
    let _e156 = w[1u];
    let _e157 = k;
    P = vec2<f32>((_e153 + 0.5f), (_e156 - (0.5f * _e157)));
    cc = vec2<f32>(0f, -0.5358984f);
    cr = 0.4641016f;
    level = -1i;
    let _e162 = P[1u];
    if (_e162 <= 1f) {
        i = 0i;
        loop {
            let _e164 = i;
            if (_e164 < 12i) {
                let _e167 = P[0u];
                n = floor((_e167 + 0.5f));
                let _e170 = n;
                let _e172 = P[0u];
                P[0u] = (_e172 - _e170);
                let _e175 = P;
                o = (_e175 - vec2<f32>(0f, 0.5f));
                let _e177 = i;
                let _e178 = n;
                steps[_e177] = vec3<f32>(_e178, 0f, 0f);
                let _e181 = o;
                let _e182 = o;
                if (dot(_e181, _e182) < 0.25f) {
                    let _e185 = i;
                    level = _e185;
                    break;
                }
                let _e186 = i;
                let _e188 = P[1u];
                steps[_e186][1u] = step(0.5f, _e188);
                let _e193 = P[1u];
                if (_e193 > 0.5f) {
                    let _e196 = P[1u];
                    P[1u] = (1f - _e196);
                }
                let _e199 = i;
                let _e201 = P[0u];
                steps[_e199][2u] = step(_e201, 0f);
                let _e206 = P[0u];
                P[0u] = abs(_e206);
                let _e209 = P;
                let _e210 = P;
                let _e213 = P;
                P = (_e213 / vec2(max(dot(_e209, _e210), 0.000001f)));
                continue;
            } else {
                break;
            }
            continuing {
                let _e216 = i;
                i = (_e216 + 1i);
            }
        }
        c_1 = vec2<f32>(0f, 0.5f);
        r = 0.5f;
        j = 0i;
        loop {
            let _e218 = j;
            if (_e218 < 12i) {
                let _e220 = j;
                i_1 = (11i - _e220);
                let _e222 = j;
                let _e225 = steps[(11i - _e222)];
                s_1 = _e225;
                let _e226 = i_1;
                let _e227 = level;
                if (_e226 < _e227) {
                    let _e229 = c_1;
                    let _e230 = c_1;
                    let _e232 = r;
                    let _e233 = r;
                    q = (dot(_e229, _e230) - (_e232 * _e233));
                    let _e236 = q;
                    let _e237 = c_1;
                    c_1 = (_e237 / vec2(_e236));
                    let _e240 = q;
                    let _e242 = r;
                    r = (_e242 / abs(_e240));
                    let _e245 = s_1[2u];
                    if (_e245 > 0.5f) {
                        let _e248 = c_1[0u];
                        c_1[0u] = -(_e248);
                    }
                    let _e252 = s_1[1u];
                    if (_e252 > 0.5f) {
                        let _e255 = c_1[1u];
                        c_1[1u] = (1f - _e255);
                    }
                }
                let _e258 = i_1;
                let _e259 = level;
                if (_e258 <= _e259) {
                    let _e262 = s_1[0u];
                    let _e264 = c_1[0u];
                    c_1[0u] = (_e264 + _e262);
                }
                continue;
            } else {
                break;
            }
            continuing {
                let _e267 = j;
                j = (_e267 + 1i);
            }
        }
        let _e270 = c_1[0u];
        let _e273 = c_1[1u];
        let _e274 = k;
        c_1 = vec2<f32>((_e270 - 0.5f), (_e273 + (0.5f * _e274)));
        let _e278 = c_1;
        let _e279 = c_1;
        let _e281 = r;
        let _e282 = r;
        q_1 = (dot(_e278, _e279) - (_e281 * _e282));
        let _e285 = a_1;
        let _e286 = k;
        let _e287 = c_1;
        let _e289 = q_1;
        cc = (_e285 + ((_e287 * _e286) / vec2(_e289)));
        let _e293 = level;
        if (_e293 < 0i) {
            local = 0.0001f;
        } else {
            let _e295 = k;
            let _e296 = r;
            let _e298 = q_1;
            local = ((_e295 * _e296) / abs(_e298));
        }
        let _e301 = local;
        cr = _e301;
    }
    let _e302 = cr;
    let _e303 = Rd;
    rad = (_e302 * _e303);
    let _e305 = z;
    let _e306 = cc;
    let _e309 = cr;
    rho = (length((_e305 - _e306)) / _e309);
    let _e311 = p;
    t = clamp((_e311 / 0.95f), 0f, 1f);
    let _e314 = t;
    let _e316 = t;
    t = (_e316 * sqrt(_e314));
    let _e318 = Rd;
    let _e322 = t;
    thr = mix(log(((0.4641016f * _e318) * 1.02f)), -5.809143f, _e322);
    let _e324 = rad;
    let _e326 = thr;
    local_1 = clamp((log(_e324) - _e326), 0f, 1f);
    let _e329 = local_1;
    fill = (1f - pow((1f - _e329), 2.5f));
    aa = 0.0025f;
    let _e333 = fill;
    let _e334 = rho;
    let _e336 = rad;
    let _e338 = aa;
    let _e339 = fill;
    e = (((_e333 - _e334) * _e336) + (_e338 * smoothstep(0.85f, 1f, _e339)));
    let _e343 = aa;
    let _e345 = aa;
    let _e346 = e;
    let _e348 = fill;
    m = (smoothstep(-(_e343), _e345, _e346) * smoothstep(0f, 0.05f, _e348));
    let _e351 = p;
    dust = smoothstep(0.78f, 0.99f, _e351);
    let _e353 = local_1;
    open = (1f - smoothstep(0.75f, 1f, _e353));
    let _e356 = rho;
    let _e359 = rad;
    line = (1f - smoothstep(0.0005f, 0.0025f, (abs((1f - _e356)) * _e359)));
    let _e363 = p;
    let _e365 = thr;
    let _e367 = thr;
    let _e368 = rad;
    let _e372 = rad;
    let _e375 = m;
    let _e378 = dust;
    let _e381 = line;
    line = (_e381 * ((((smoothstep(0f, 0.12f, _e363) * smoothstep((_e365 - 2f), _e367, log(_e368))) * smoothstep(0.002f, 0.012f, _e372)) * (1f - _e375)) * (1f - _e378)));
    let _e383 = rad;
    rw = (0.0015f + (0.004f * smoothstep(0f, 0.2f, _e383)));
    let _e387 = rw;
    let _e389 = rw;
    let _e391 = e;
    let _e395 = local_1;
    let _e398 = open;
    let _e400 = rad;
    rim = ((((1f - smoothstep((_e387 - 0.0015f), (_e389 + 0.0015f), abs(_e391))) * smoothstep(0f, 0.03f, _e395)) * _e398) * smoothstep(0.002f, 0.02f, _e400));
    let _e403 = turn;
    let _e405 = cc;
    param_2 = _e405;
    param_3 = -(_e403);
    let _e406 = rot((&param_2), (&param_3));
    let _e407 = Rd;
    let _e409 = asp;
    center = clamp((((_e406 * _e407) / _e409) + vec2(0.5f)), vec2(0f), vec2(1f));
    let _e416 = (*uv_2);
    let _e417 = center;
    let _e418 = level;
    let _e422 = uniforms.depth;
    let _e424 = fill;
    let _e428 = dust;
    tuv = mix(_e416, _e417, vec2((((select(0.3f, 0f, (_e418 < 0i)) * _e422) * (1f - smoothstep(0f, 1f, _e424))) * (1f - _e428))));
    let _e433 = (*uv_2);
    param_4 = _e433;
    let _e434 = getFromColor((&param_4));
    from_ = _e434;
    let _e435 = tuv;
    param_5 = _e435;
    let _e436 = getToColor((&param_5));
    to = _e436;
    let _e437 = z;
    let _e438 = cc;
    let _e440 = turn;
    param_6 = (_e437 - _e438);
    param_7 = -(_e440);
    let _e442 = rot((&param_6), (&param_7));
    let _e443 = cr;
    let _e444 = rho;
    dir = (_e442 / vec2(max((_e443 * _e444), 0.000001f)));
    let _e449 = rad;
    let _e453 = e;
    let _e456 = dir;
    inner = ((1f - smoothstep(0f, ((0.07f * smoothstep(0f, 0.15f, _e449)) + 0.0001f), _e453)) * (0.6f + (0.4f * dot(_e456, vec2<f32>(-0.6f, 0.8f)))));
    let _e462 = uniforms.depth;
    let _e464 = inner;
    let _e466 = open;
    let _e468 = dust;
    let _e472 = to;
    let _e474 = (_e472.xyz * (1f - ((((0.6f * _e462) * _e464) * _e466) * (1f - _e468))));
    to[0u] = _e474.x;
    to[1u] = _e474.y;
    to[2u] = _e474.z;
    let _e481 = from_;
    let _e484 = from_[3u];
    let _e485 = (_e481.xyz * _e484);
    let _e487 = from_[3u];
    let _e492 = to;
    let _e495 = to[3u];
    let _e496 = (_e492.xyz * _e495);
    let _e498 = to[3u];
    let _e503 = m;
    let _e504 = dust;
    c_2 = mix(vec4<f32>(_e485.x, _e485.y, _e485.z, _e487), vec4<f32>(_e496.x, _e496.y, _e496.z, _e498), vec4(max(_e503, _e504)));
    let _e508 = c_2;
    let _e510 = uniforms.lineColor;
    let _e511 = _e510.xyz;
    let _e518 = uniforms.lineColor[3u];
    let _e519 = line;
    let _e520 = rim;
    let _e521 = dust;
    c_2 = mix(_e508, vec4<f32>(_e511.x, _e511.y, _e511.z, 1f), vec4((_e518 * max(_e519, (_e520 * (1f - _e521))))));
    let _e529 = c_2[3u];
    if (_e529 > 0f) {
        let _e531 = c_2;
        let _e534 = c_2[3u];
        let _e536 = (_e531.xyz / vec3(_e534));
        let _e538 = c_2[3u];
        local_2 = vec4<f32>(_e536.x, _e536.y, _e536.z, _e538);
    } else {
        local_2 = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e543 = local_2;
    return _e543;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.depth = params.depth;
    uniforms.lineColor = params.line_color;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
