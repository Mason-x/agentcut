// Adapted from gl-transitions@3.7.0 (CardDeal)
struct Params {
    grid_x: f32,
    grid_y: f32,
    deck_x: f32,
    deck_y: f32,
    spin: f32,
    shadow: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    grid: vec2<i32>,
    deck: vec2<f32>,
    spin: f32,
    shadow: f32,
}

var<private> uniforms: GlUniforms;


fn cardDist(q: ptr<function, vec2<f32>>, size: ptr<function, vec2<f32>>) -> f32 {
    var e: vec2<f32>;

    let _e60 = (*q);
    let _e61 = (*q);
    let _e65 = (*size);
    e = (min(_e60, (vec2(1f) - _e61)) * _e65);
    let _e68 = e[0u];
    let _e70 = e[1u];
    return min(_e68, _e70);
}

fn gl_hash(n: ptr<function, f32>) -> f32 {
    var p: vec2<f32>;

    let _e59 = (*n);
    p = fract((vec2(_e59) * vec2<f32>(0.1031f, 0.103f)));
    let _e63 = p;
    let _e64 = p;
    let _e69 = p;
    p = (_e69 + vec2(dot(_e63, (_e64.yx + vec2(33.33f)))));
    let _e73 = p[0u];
    let _e75 = p[1u];
    let _e78 = p[0u];
    return fract(((_e73 + _e75) * _e78));
}

fn cardCell(j: ptr<function, f32>, g: ptr<function, vec2<f32>>) -> vec2<f32> {
    var row: f32;

    let _e60 = (*j);
    let _e62 = (*g)[0u];
    row = floor((_e60 / _e62));
    let _e65 = (*j);
    let _e66 = row;
    let _e68 = (*g)[0u];
    let _e72 = (*g)[1u];
    let _e74 = row;
    return vec2<f32>((_e65 - (_e66 * _e68)), ((_e72 - 1f) - _e74));
}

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

fn cardTime(j_1: ptr<function, f32>, n_1: ptr<function, f32>) -> f32 {
    var flight: f32;

    let _e60 = (*n_1);
    flight = (1f / (1f + ((_e60 - 1f) * 0.16f)));
    let _e66 = uniforms.progress;
    let _e67 = (*j_1);
    let _e69 = flight;
    let _e72 = flight;
    return clamp(((_e66 - ((_e67 * 0.16f) * _e69)) / _e72), 0f, 1f);
}

fn gridSize_u0028_() -> vec2<f32> {
    let _e58 = uniforms.grid;
    return clamp(vec2<f32>(_e58), vec2(1f), vec2(6f));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var g_1: vec2<f32>;
    var n_2: f32;
    var asp: vec2<f32>;
    var size_1: vec2<f32>;
    var p_1: vec2<f32>;
    var origin: vec2<f32>;
    var darkness: f32;
    var own: vec2<f32>;
    var ownIndex: f32;
    var col: vec4<f32>;
    var param: f32;
    var param_1: f32;
    var local: vec4<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var i: i32;
    var j_2: f32;
    var u: f32;
    var param_4: f32;
    var param_5: f32;
    var cell: vec2<f32>;
    var param_6: f32;
    var param_7: vec2<f32>;
    var target_: vec2<f32>;
    var way: vec2<f32>;
    var len: f32;
    var side: vec2<f32>;
    var r1_: f32;
    var param_8: f32;
    var r2_: f32;
    var param_9: f32;
    var turn: f32;
    var slide: f32;
    var a: f32;
    var s: f32;
    var v1_: f32;
    var f: f32;
    var e_1: f32;
    var local_1: f32;
    var c: vec2<f32>;
    var h: f32;
    var angle: f32;
    var tilt: f32;
    var air: f32;
    var fade: f32;
    var sp: vec2<f32>;
    var ca: f32;
    var sa: f32;
    var rot: mat2x2<f32>;
    var sq: vec2<f32>;
    var soft: f32;
    var sh: f32;
    var param_10: vec2<f32>;
    var param_11: vec2<f32>;
    var dark: f32;
    var d: vec2<f32>;
    var ct: f32;
    var st: f32;
    var den: f32;
    var k: f32;
    var local_2: f32;
    var q_1: vec2<f32>;
    var edge: f32;
    var m: f32;
    var param_12: vec2<f32>;
    var param_13: vec2<f32>;
    var face: vec4<f32>;
    var param_14: vec2<f32>;
    var light: f32;
    var rim: f32;
    var param_15: vec2<f32>;
    var param_16: vec2<f32>;

    let _e130 = gridSize_u0028_();
    g_1 = _e130;
    let _e132 = g_1[0u];
    let _e134 = g_1[1u];
    n_2 = (_e132 * _e134);
    let _e137 = uniforms.ratio;
    asp = vec2<f32>(_e137, 1f);
    let _e139 = asp;
    let _e140 = g_1;
    size_1 = (_e139 / _e140);
    let _e142 = (*uv_2);
    let _e143 = asp;
    p_1 = (_e142 * _e143);
    let _e146 = uniforms.deck;
    let _e147 = asp;
    origin = (_e146 * _e147);
    let _e150 = uniforms.shadow;
    darkness = clamp(_e150, 0f, 1f);
    let _e152 = (*uv_2);
    let _e153 = g_1;
    let _e156 = g_1;
    own = min(floor((_e152 * _e153)), (_e156 - vec2(1f)));
    let _e161 = g_1[1u];
    let _e164 = own[1u];
    let _e167 = g_1[0u];
    let _e170 = own[0u];
    ownIndex = ((((_e161 - 1f) - _e164) * _e167) + _e170);
    let _e172 = ownIndex;
    param = _e172;
    let _e173 = n_2;
    param_1 = _e173;
    let _e174 = cardTime((&param), (&param_1));
    if (_e174 >= 1f) {
        let _e176 = (*uv_2);
        param_2 = _e176;
        let _e177 = getToColor((&param_2));
        local = _e177;
    } else {
        let _e178 = (*uv_2);
        param_3 = _e178;
        let _e179 = getFromColor((&param_3));
        local = _e179;
    }
    let _e180 = local;
    col = _e180;
    i = 0i;
    loop {
        let _e181 = i;
        if (_e181 < 36i) {
            let _e183 = i;
            j_2 = f32(_e183);
            let _e185 = j_2;
            let _e186 = n_2;
            if (_e185 >= _e186) {
                break;
            }
            let _e188 = j_2;
            param_4 = _e188;
            let _e189 = n_2;
            param_5 = _e189;
            let _e190 = cardTime((&param_4), (&param_5));
            u = _e190;
            let _e191 = u;
            if (_e191 <= 0f) {
                break;
            }
            let _e193 = u;
            if (_e193 >= 1f) {
                continue;
            }
            let _e195 = j_2;
            param_6 = _e195;
            let _e196 = g_1;
            param_7 = _e196;
            let _e197 = cardCell((&param_6), (&param_7));
            cell = _e197;
            let _e198 = cell;
            let _e201 = size_1;
            target_ = ((_e198 + vec2(0.5f)) * _e201);
            let _e203 = target_;
            let _e204 = origin;
            way = (_e203 - _e204);
            let _e206 = way;
            len = max(length(_e206), 0.001f);
            let _e210 = way[1u];
            let _e213 = way[0u];
            side = vec2<f32>(-(_e210), _e213);
            let _e215 = j_2;
            param_8 = (_e215 + 1f);
            let _e217 = gl_hash((&param_8));
            r1_ = _e217;
            let _e218 = j_2;
            param_9 = (_e218 + 60f);
            let _e220 = gl_hash((&param_9));
            r2_ = _e220;
            let _e221 = r2_;
            turn = select(1f, -1f, (_e221 < 0.5f));
            let _e225 = size_1[1u];
            let _e227 = len;
            slide = min(((0.35f * _e225) / _e227), 0.5f);
            let _e230 = u;
            a = min((_e230 / 0.55f), 1f);
            let _e233 = u;
            s = clamp(((_e233 - 0.55f) / 0.45f), 0f, 1f);
            let _e237 = slide;
            let _e240 = slide;
            v1_ = (((2f * _e237) * 0.55f) / (0.45f * (1f - _e240)));
            let _e244 = a;
            let _e247 = a;
            let _e249 = a;
            let _e251 = a;
            let _e252 = a;
            let _e254 = a;
            let _e256 = a;
            let _e258 = a;
            let _e261 = a;
            let _e265 = v1_;
            let _e266 = a;
            let _e267 = a;
            let _e269 = a;
            let _e271 = a;
            let _e272 = a;
            f = (((((3f - (2f * _e244)) * _e247) * _e249) + (2.2f * ((((_e251 * _e252) * _e254) - ((2f * _e256) * _e258)) + _e261))) + (_e265 * (((_e266 * _e267) * _e269) - (_e271 * _e272))));
            let _e277 = u;
            if (_e277 < 0.55f) {
                let _e279 = slide;
                let _e281 = f;
                local_1 = ((1f - _e279) * _e281);
            } else {
                let _e283 = slide;
                let _e284 = s;
                let _e287 = s;
                local_1 = (1f - ((_e283 * (1f - _e284)) * (1f - _e287)));
            }
            let _e291 = local_1;
            e_1 = _e291;
            let _e292 = origin;
            let _e293 = way;
            let _e294 = e_1;
            let _e297 = side;
            let _e298 = turn;
            let _e300 = r1_;
            let _e304 = e_1;
            c = ((_e292 + (_e293 * _e294)) + (((_e297 * _e298) * (0.05f + (0.05f * _e300))) * sin((3.1415927f * _e304))));
            let _e309 = r1_;
            let _e313 = a;
            let _e317 = a;
            h = (((0.45f * (0.7f + (0.3f * _e309))) * sin((3.1415927f * _e313))) * (1f - (0.35f * _e317)));
            let _e321 = turn;
            let _e323 = uniforms.spin;
            let _e325 = r2_;
            let _e331 = e_1;
            angle = (((((_e321 * _e323) * (0.8f + (0.4f * _e325))) * 2f) * 3.1415927f) * (1f - _e331));
            let _e334 = a;
            let _e338 = angle;
            let _e340 = r1_;
            tilt = ((0.45f * sin((3.1415927f * _e334))) * cos(((_e338 * 0.5f) + (6f * _e340))));
            let _e345 = a;
            let _e346 = a;
            air = (1f - (_e345 * _e346));
            let _e349 = u;
            fade = smoothstep(0f, 0.05f, _e349);
            let _e351 = p_1;
            let _e352 = c;
            let _e354 = h;
            sp = (((_e351 - _e352) - (vec2<f32>(0.18f, -0.3f) * _e354)) - vec2<f32>(0.002f, -0.003f));
            let _e358 = angle;
            ca = cos(_e358);
            let _e360 = angle;
            sa = sin(_e360);
            let _e362 = ca;
            let _e363 = sa;
            let _e365 = sa;
            let _e366 = ca;
            rot = mat2x2<f32>(vec2<f32>(_e362, -(_e363)), vec2<f32>(_e365, _e366));
            let _e370 = rot;
            let _e371 = sp;
            let _e373 = size_1;
            sq = (((_e370 * _e371) / _e373) + vec2(0.5f));
            let _e377 = h;
            soft = (0.006f + (0.08f * _e377));
            let _e380 = soft;
            let _e382 = soft;
            let _e383 = sq;
            param_10 = _e383;
            let _e384 = size_1;
            param_11 = _e384;
            let _e385 = cardDist((&param_10), (&param_11));
            sh = smoothstep(-(_e380), _e382, _e385);
            let _e387 = s;
            let _e390 = h;
            let _e394 = air;
            dark = mix((0.8f * (1f - _e387)), (0.65f - ((0.3f * _e390) / 0.45f)), _e394);
            let _e396 = fade;
            let _e397 = darkness;
            let _e399 = dark;
            let _e401 = sh;
            let _e404 = col;
            let _e406 = (_e404.xyz * (1f - (((_e396 * _e397) * _e399) * _e401)));
            col[0u] = _e406.x;
            col[1u] = _e406.y;
            col[2u] = _e406.z;
            let _e413 = rot;
            let _e414 = p_1;
            let _e415 = c;
            let _e418 = h;
            d = (((_e413 * (_e414 - _e415)) * (2.4f - _e418)) / vec2(2.4f));
            let _e423 = tilt;
            ct = cos(_e423);
            let _e425 = tilt;
            st = sin(_e425);
            let _e427 = ct;
            let _e430 = d[1u];
            let _e431 = st;
            den = ((2.4f * _e427) + (_e430 * _e431));
            let _e434 = den;
            if (_e434 > 0.001f) {
                let _e436 = ct;
                let _e438 = den;
                local_2 = ((2.4f * _e436) / _e438);
            } else {
                local_2 = 1000f;
            }
            let _e440 = local_2;
            k = _e440;
            let _e441 = k;
            let _e443 = d[0u];
            let _e445 = k;
            let _e447 = d[1u];
            let _e449 = ct;
            let _e451 = k;
            let _e454 = st;
            let _e458 = size_1;
            q_1 = ((vec2<f32>((_e441 * _e443), (((_e445 * _e447) * _e449) + ((2.4f * (1f - _e451)) * _e454))) / _e458) + vec2(0.5f));
            let _e462 = air;
            let _e466 = s;
            edge = ((0.0015f * (1f + (2f * _e462))) * min((10f * (1f - _e466)), 1f));
            let _e471 = fade;
            let _e472 = q_1;
            param_12 = _e472;
            let _e473 = size_1;
            param_13 = _e473;
            let _e474 = cardDist((&param_12), (&param_13));
            let _e475 = edge;
            m = (_e471 * clamp(((_e474 / max(_e475, 0.000001f)) + 0.5f), 0f, 1f));
            let _e481 = m;
            if (_e481 > 0f) {
                let _e483 = cell;
                let _e484 = q_1;
                let _e489 = g_1;
                param_14 = ((_e483 + clamp(_e484, vec2(0f), vec2(1f))) / _e489);
                let _e491 = getToColor((&param_14));
                face = _e491;
                let _e492 = st;
                let _e494 = turn;
                let _e496 = angle;
                light = (1f + ((0.6f * _e492) * (0.6f - ((0.4f * _e494) * sin(_e496)))));
                let _e502 = q_1;
                param_15 = _e502;
                let _e503 = size_1;
                param_16 = _e503;
                let _e504 = cardDist((&param_15), (&param_16));
                rim = (1f - smoothstep(0f, 0.008f, _e504));
                let _e507 = face;
                let _e509 = light;
                let _e512 = face[3u];
                let _e516 = face[3u];
                let _e518 = air;
                let _e520 = rim;
                let _e523 = mix(min((_e507.xyz * _e509), vec3(_e512)), vec3(_e516), vec3(((0.45f * _e518) * _e520)));
                face[0u] = _e523.x;
                face[1u] = _e523.y;
                face[2u] = _e523.z;
                let _e530 = col;
                let _e531 = face;
                let _e532 = m;
                col = mix(_e530, _e531, vec4(_e532));
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e535 = i;
            i = (_e535 + 1i);
        }
    }
    let _e537 = col;
    return _e537;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.grid = vec2<i32>(i32(round(params.grid_x)), i32(round(params.grid_y)));
    uniforms.deck = vec2<f32>(params.deck_x, params.deck_y);
    uniforms.spin = params.spin;
    uniforms.shadow = params.shadow;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
