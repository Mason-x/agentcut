// Adapted from gl-transitions@3.7.0 (SkiTracks)
struct Params {
    spacing: f32,
    powder: f32,
    snow: vec4<f32>,
    shade: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    spacing: f32,
    powder: f32,
    snow: vec4<f32>,
    shade: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn stHash(n: ptr<function, f32>) -> f32 {
    let _e71 = (*n);
    let _e74 = (*n);
    return fract(((fract((_e71 * 0.1031f)) * fract(((_e74 * 0.1031f) + 33.33f))) * 47.53f));
}

fn stNoise(p: ptr<function, vec2<f32>>) -> f32 {
    var i: vec2<f32>;
    var f: vec2<f32>;
    var n_1: f32;
    var param: f32;
    var param_1: f32;
    var param_2: f32;
    var param_3: f32;

    let _e78 = (*p);
    i = floor(_e78);
    let _e80 = (*p);
    let _e81 = i;
    f = (_e80 - _e81);
    let _e83 = f;
    let _e84 = f;
    let _e86 = f;
    f = ((_e83 * _e84) * (vec2(3f) - (_e86 * 2f)));
    let _e92 = i[0u];
    let _e94 = i[1u];
    n_1 = (_e92 + (_e94 * 57f));
    let _e97 = n_1;
    param = _e97;
    let _e98 = stHash((&param));
    let _e99 = n_1;
    param_1 = (_e99 + 1f);
    let _e101 = stHash((&param_1));
    let _e103 = f[0u];
    let _e105 = n_1;
    param_2 = (_e105 + 57f);
    let _e107 = stHash((&param_2));
    let _e108 = n_1;
    param_3 = (_e108 + 58f);
    let _e110 = stHash((&param_3));
    let _e112 = f[0u];
    let _e115 = f[1u];
    return mix(mix(_e98, _e101, _e103), mix(_e107, _e110, _e112), _e115);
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
    var p_1: f32;
    var q: vec2<f32>;
    var lanes: f32;
    var s: f32;
    var amp: f32;
    var wave: f32;
    var v: f32;
    var kk: f32;
    var ka: f32;
    var wEnd: f32;
    var k0_: f32;
    var edge: f32;
    var edge2_: f32;
    var side: f32;
    var spray: f32;
    var twin: f32;
    var i_1: i32;
    var k: f32;
    var delay: f32;
    var param_4: f32;
    var a: f32;
    var param_5: f32;
    var sa: f32;
    var f_1: f32;
    var slope: f32;
    var dx: f32;
    var param_6: f32;
    var d: f32;
    var tr: f32;
    var u: f32;
    var w: f32;
    var dd: f32;
    var local: f32;
    var e: f32;
    var age: f32;
    var outward: f32;
    var fan: f32;
    var tail: f32;
    var a_1: vec4<f32>;
    var param_7: vec2<f32>;
    var b: vec4<f32>;
    var param_8: vec2<f32>;
    var relief: f32;
    var grain: f32;
    var param_9: vec2<f32>;
    var puff: f32;
    var param_10: vec2<f32>;
    var aa: f32;
    var cut: f32;
    var ridge: f32;
    var solo: f32;
    var sh: vec3<f32>;
    var lw: f32;
    var lit: f32;
    var wall: f32;
    var floorCol: vec3<f32>;
    var lo: f32;
    var param_11: vec2<f32>;
    var lip: f32;
    var rim: vec3<f32>;
    var col: vec4<f32>;
    var dust: f32;

    let _e134 = uniforms.progress;
    p_1 = _e134;
    let _e136 = (*uv_2)[0u];
    let _e138 = uniforms.ratio;
    let _e141 = (*uv_2)[1u];
    q = vec2<f32>((_e136 * _e138), _e141);
    let _e144 = uniforms.ratio;
    let _e146 = uniforms.spacing;
    lanes = max(1f, floor(((_e144 / _e146) + 0.5f)));
    let _e152 = uniforms.ratio;
    let _e153 = lanes;
    s = (_e152 / _e153);
    let _e155 = s;
    amp = (0.42f * _e155);
    wave = 8.976f;
    v = 3f;
    kk = 0.6f;
    let _e157 = kk;
    ka = (1f / asin(_e157));
    let _e160 = s;
    let _e162 = amp;
    let _e165 = p_1;
    let _e167 = s;
    wEnd = (((_e160 * 0.54f) + (_e162 * 0.15f)) + ((smoothstep(0.92f, 1f, _e165) * _e167) * 0.12f));
    let _e172 = q[0u];
    let _e173 = s;
    k0_ = floor((_e172 / _e173));
    edge = 9f;
    edge2_ = 9f;
    side = 0f;
    spray = 0f;
    twin = 0f;
    i_1 = 0i;
    loop {
        let _e176 = i_1;
        if (_e176 < 3i) {
            let _e178 = k0_;
            let _e179 = i_1;
            k = ((_e178 + f32(_e179)) - 1f);
            let _e183 = k;
            param_4 = ((_e183 * 7.3f) + 5f);
            let _e186 = stHash((&param_4));
            delay = (0.04f * _e186);
            let _e189 = q[1u];
            let _e190 = wave;
            let _e192 = k;
            param_5 = ((_e192 * 3.7f) + 11f);
            let _e195 = stHash((&param_5));
            a = ((_e189 * _e190) + (0.3f * _e195));
            let _e198 = a;
            sa = sin(_e198);
            let _e200 = kk;
            let _e201 = sa;
            let _e204 = ka;
            f_1 = (asin((_e200 * _e201)) * _e204);
            let _e206 = amp;
            let _e207 = wave;
            let _e209 = kk;
            let _e211 = a;
            let _e214 = ka;
            let _e216 = kk;
            let _e217 = kk;
            let _e219 = sa;
            let _e221 = sa;
            slope = (((((_e206 * _e207) * _e209) * cos(_e211)) * _e214) / sqrt((1f - (((_e216 * _e217) * _e219) * _e221))));
            let _e227 = q[0u];
            let _e228 = k;
            let _e230 = k;
            param_6 = ((_e230 * 5.1f) + 2f);
            let _e233 = stHash((&param_6));
            let _e237 = s;
            let _e240 = amp;
            let _e241 = f_1;
            dx = ((_e227 - ((((_e228 + 0.5f) + (0.24f * _e233)) - 0.12f) * _e237)) - (_e240 * _e241));
            let _e244 = dx;
            let _e246 = slope;
            let _e247 = slope;
            d = (abs(_e244) / sqrt((1f + (_e246 * _e247))));
            let _e252 = p_1;
            let _e253 = delay;
            let _e256 = q[1u];
            let _e258 = v;
            tr = ((_e252 - _e253) - ((1.025f - _e256) / _e258));
            let _e261 = tr;
            let _e262 = tr;
            let _e264 = p_1;
            u = clamp((_e261 / ((_e262 + 1f) - _e264)), 0f, 1f);
            let _e268 = sa;
            let _e272 = wEnd;
            let _e273 = u;
            let _e274 = u;
            w = mix((0.005f + (0.004f * abs(_e268))), _e272, (_e273 * _e274));
            let _e277 = tr;
            if (_e277 > 0f) {
                let _e279 = d;
                let _e280 = dx;
                let _e282 = u;
                local = mix(_e279, abs(_e280), _e282);
            } else {
                let _e284 = d;
                let _e285 = tr;
                let _e286 = v;
                local = length(vec2<f32>(_e284, (_e285 * _e286)));
            }
            let _e290 = local;
            dd = _e290;
            let _e291 = dd;
            let _e292 = w;
            e = (_e291 - _e292);
            let _e294 = e;
            let _e295 = edge;
            if (_e294 < _e295) {
                let _e297 = edge;
                edge2_ = _e297;
                let _e298 = e;
                edge = _e298;
                let _e299 = dx;
                side = sign(_e299);
            } else {
                let _e301 = edge2_;
                let _e302 = e;
                edge2_ = min(_e301, _e302);
            }
            let _e304 = tr;
            age = max(_e304, 0f);
            let _e306 = twin;
            let _e307 = d;
            let _e308 = w;
            let _e314 = age;
            let _e319 = tr;
            twin = max(_e306, (((1f - smoothstep(0.001f, 0.0025f, abs((_e307 - (_e308 * 0.55f))))) * exp((-(_e314) * 6f))) * step(0f, _e319)));
            let _e323 = dx;
            let _e324 = sa;
            let _e327 = w;
            outward = ((_e323 * sign(_e324)) - _e327);
            let _e329 = sa;
            let _e332 = outward;
            let _e335 = age;
            let _e338 = outward;
            fan = ((smoothstep(0.5f, 1f, abs(_e329)) * smoothstep(-0.01f, 0.004f, _e332)) * (1f - smoothstep(0f, (0.02f + (_e335 * 0.9f)), _e338)));
            let _e342 = age;
            let _e345 = d;
            tail = (1f - smoothstep(0f, (0.02f + (_e342 * 0.7f)), _e345));
            let _e348 = spray;
            let _e349 = fan;
            let _e350 = tail;
            let _e352 = age;
            let _e357 = tr;
            let _e360 = s;
            let _e362 = s;
            let _e364 = dx;
            spray = max(_e348, (((max(_e349, _e350) * exp((-(_e352) * 5f))) * smoothstep(-0.006f, 0f, _e357)) * (1f - smoothstep((0.6f * _e360), (0.9f * _e362), abs(_e364)))));
            continue;
        } else {
            break;
        }
        continuing {
            let _e370 = i_1;
            i_1 = (_e370 + 1i);
        }
    }
    let _e372 = (*uv_2);
    param_7 = _e372;
    let _e373 = getFromColor((&param_7));
    a_1 = _e373;
    let _e374 = (*uv_2);
    param_8 = _e374;
    let _e375 = getToColor((&param_8));
    b = _e375;
    let _e376 = p_1;
    relief = (1f - smoothstep(0.62f, 1f, _e376));
    let _e379 = q;
    param_9 = (_e379 * 30f);
    let _e381 = stNoise((&param_9));
    grain = _e381;
    let _e382 = grain;
    let _e384 = q;
    let _e386 = p_1;
    let _e388 = p_1;
    param_10 = ((_e384 * 80f) - vec2<f32>((_e386 * 4f), (-(_e388) * 8f)));
    let _e393 = stNoise((&param_10));
    puff = ((_e382 * 0.4f) + (_e393 * 0.6f));
    let _e396 = grain;
    let _e399 = relief;
    let _e401 = edge;
    edge = (_e401 + (((_e396 - 0.5f) * 0.016f) * _e399));
    aa = 0.0015f;
    let _e403 = aa;
    let _e405 = aa;
    let _e406 = edge;
    cut = (1f - smoothstep(-(_e403), _e405, _e406));
    let _e409 = relief;
    let _e410 = p_1;
    ridge = (_e409 * smoothstep(0f, 0.015f, _e410));
    let _e413 = aa;
    let _e415 = aa;
    let _e416 = edge2_;
    let _e418 = relief;
    solo = (smoothstep(-(_e413), _e415, _e416) * _e418);
    let _e421 = uniforms.shade;
    let _e425 = uniforms.shade[3u];
    sh = mix(vec3<f32>(1f, 1f, 1f), _e421.xyz, vec3(_e425));
    let _e428 = relief;
    lw = (0.007f * _e428);
    let _e430 = side;
    lit = (0.5f + (0.5f * _e430));
    let _e433 = lw;
    let _e434 = aa;
    let _e436 = edge;
    let _e440 = solo;
    wall = ((1f - smoothstep(0f, (_e433 + _e434), -(_e436))) * _e440);
    let _e442 = b;
    let _e444 = b;
    let _e446 = sh;
    let _e448 = relief;
    let _e451 = edge;
    let _e456 = lit;
    let _e459 = solo;
    floorCol = mix(_e442.xyz, (_e444.xyz * _e446), vec3((((0.85f * (1f - smoothstep(0f, ((0.025f * _e448) + 0.0001f), -(_e451)))) * (1f - _e456)) * _e459)));
    let _e463 = floorCol;
    let _e464 = b;
    let _e466 = sh;
    let _e469 = twin;
    let _e471 = relief;
    floorCol = mix(_e463, ((_e464.xyz * _e466) * 0.7f), vec3(((_e469 * 0.7f) * _e471)));
    let _e475 = floorCol;
    let _e477 = uniforms.snow;
    let _e479 = wall;
    let _e480 = lit;
    floorCol = mix(_e475, _e477.xyz, vec3(((_e479 * _e480) * 0.9f)));
    let _e485 = lw;
    let _e486 = q;
    param_11 = (_e486 * 90f);
    let _e488 = stNoise((&param_11));
    lo = (_e485 * (0.4f + (1.2f * _e488)));
    let _e492 = lo;
    let _e493 = aa;
    let _e495 = lo;
    let _e496 = aa;
    let _e498 = edge;
    let _e501 = ridge;
    lip = ((1f - smoothstep((_e492 - _e493), (_e495 + _e496), _e498)) * _e501);
    let _e503 = a_1;
    let _e505 = a_1;
    let _e507 = sh;
    let _e509 = ridge;
    let _e511 = lo;
    let _e512 = lo;
    let _e514 = edge;
    let _e518 = lit;
    rim = mix(_e503.xyz, (_e505.xyz * _e507), vec3((((0.5f * _e509) * (1f - smoothstep(_e511, (_e512 + 0.02f), _e514))) * _e518)));
    let _e522 = rim;
    let _e524 = uniforms.snow;
    let _e526 = sh;
    let _e527 = lit;
    let _e529 = edge;
    let _e531 = lo;
    let _e539 = lip;
    rim = mix(_e522, (_e524.xyz * mix(vec3<f32>(1f, 1f, 1f), _e526, vec3(clamp((0.15f + (((0.6f * _e527) * _e529) / (_e531 + 0.0001f))), 0f, 1f)))), vec3(_e539));
    let _e542 = rim;
    let _e544 = a_1[3u];
    let _e547 = uniforms.snow[3u];
    let _e548 = lip;
    let _e554 = floorCol;
    let _e556 = b[3u];
    let _e559 = uniforms.snow[3u];
    let _e560 = wall;
    let _e561 = lit;
    let _e569 = cut;
    col = mix(vec4<f32>(_e542.x, _e542.y, _e542.z, mix(_e544, _e547, _e548)), vec4<f32>(_e554.x, _e554.y, _e554.z, mix(_e556, _e559, ((_e560 * _e561) * 0.9f))), vec4(_e569));
    let _e572 = relief;
    let _e575 = uniforms.powder;
    let _e577 = spray;
    let _e578 = puff;
    dust = (((0.95f * _e572) * _e575) * smoothstep(0.3f, 0.7f, (_e577 * (0.4f + _e578))));
    let _e583 = col;
    let _e585 = uniforms.snow;
    let _e586 = dust;
    return mix(_e583, _e585, vec4(_e586));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.spacing = params.spacing;
    uniforms.powder = params.powder;
    uniforms.snow = params.snow;
    uniforms.shade = params.shade;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
