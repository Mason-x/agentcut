// Adapted from gl-transitions@3.7.0 (PointCharges)
struct Params {
    charges: f32,
    turns: f32,
    rim: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    charges: f32,
    turns: f32,
    rim: f32,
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

fn mirrorUv(u: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e56 = (*u);
    let _e57 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e56 - (floor((_e56 / _e57)) * _e57)))));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p: f32;
    var asp: vec2<f32>;
    var m: f32;
    var R: f32;
    var L: f32;
    var n: f32;
    var enter: f32;
    var g0_: f32;
    var world: f32;
    var s: f32;
    var left: f32;
    var turn: f32;
    var e: f32;
    var aa: f32;
    var spread: vec2<f32>;
    var push: f32;
    var z: vec2<f32>;
    var zx: vec4<f32>;
    var zy: vec4<f32>;
    var wx: vec4<f32>;
    var wy: vec4<f32>;
    var i: i32;
    var k: f32;
    var x: f32;
    var q: f32;
    var a: f32;
    var c: vec2<f32>;
    var dx: vec4<f32>;
    var dy: vec4<f32>;
    var d: vec4<f32>;
    var sum: vec4<f32>;
    var j: i32;
    var w: vec2<f32>;
    var local: vec2<f32>;
    var local_1: vec2<f32>;
    var local_2: vec2<f32>;
    var l: f32;
    var g: f32;
    var f: vec4<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var t: vec4<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var col: vec4<f32>;
    var local_3: vec4<f32>;

    let _e103 = uniforms.progress;
    p = _e103;
    let _e105 = uniforms.ratio;
    asp = vec2<f32>(_e105, 1f);
    let _e108 = uniforms.ratio;
    m = min(_e108, 1f);
    let _e110 = m;
    R = (0.5f * _e110);
    let _e112 = asp;
    let _e115 = R;
    L = log(((0.53f * length(_e112)) / _e115));
    let _e119 = uniforms.charges;
    n = clamp(floor((_e119 + 0.5f)), 2f, 6f);
    let _e123 = p;
    enter = smoothstep(0f, 0.28f, _e123);
    let _e125 = L;
    let _e126 = enter;
    let _e128 = L;
    let _e130 = p;
    g0_ = mix(mix(_e125, 0.45f, _e126), -(_e128), smoothstep(0.4f, 1f, _e130));
    let _e133 = L;
    let _e136 = enter;
    let _e139 = p;
    world = (exp((-((_e133 + 0.2f)) * _e136)) * (1f - smoothstep(0.35f, 1f, _e139)));
    let _e143 = p;
    s = smoothstep(0.34f, 0.95f, _e143);
    let _e145 = p;
    left = (1f - smoothstep(0.45f, 0.9f, _e145));
    let _e149 = uniforms.turns;
    let _e151 = p;
    turn = ((6.2831855f * _e149) * smoothstep(0f, 1f, _e151));
    let _e155 = uniforms.rim;
    let _e156 = p;
    let _e159 = p;
    e = ((_e155 * smoothstep(0f, 0.15f, _e156)) * (1f - smoothstep(0.8f, 1f, _e159)));
    let _e163 = p;
    let _e166 = p;
    aa = ((0.001f * smoothstep(0f, 0.1f, _e163)) * (1f - smoothstep(0.9f, 1f, _e166)));
    let _e170 = asp;
    let _e171 = m;
    let _e175 = R;
    spread = (min(_e170, vec2((1.35f * _e171))) / vec2(_e175));
    let _e179 = uniforms.ratio;
    let _e182 = m;
    push = ((2f * max(_e179, 1f)) / _e182);
    let _e184 = (*uv_2);
    let _e187 = asp;
    let _e191 = R;
    z = ((((_e184 - vec2(0.5f)) * _e187) + vec2(0.00001f)) / vec2(_e191));
    let _e195 = z[0u];
    let _e196 = aa;
    let _e197 = R;
    zx = (vec4(_e195) + (vec4<f32>(1.5f, 0.5f, -0.5f, -1.5f) * (_e196 / _e197)));
    let _e203 = z[1u];
    let _e204 = aa;
    let _e205 = R;
    zy = (vec4(_e203) + (vec4<f32>(0.5f, -1.5f, 1.5f, -0.5f) * (_e204 / _e205)));
    let _e210 = world;
    let _e211 = zx;
    wx = (_e211 * _e210);
    let _e213 = world;
    let _e214 = zy;
    wy = (_e214 * _e213);
    i = 0i;
    loop {
        let _e216 = i;
        if (_e216 < 6i) {
            let _e218 = i;
            k = f32(_e218);
            let _e220 = k;
            let _e221 = n;
            if (_e220 >= _e221) {
                break;
            }
            let _e223 = p;
            let _e224 = k;
            x = clamp(((_e223 - (0.03f * _e224)) / 0.4f), 0f, 1f);
            let _e229 = n;
            let _e232 = x;
            let _e234 = x;
            let _e236 = x;
            let _e239 = x;
            q = ((((min((1f / _e229), 0.4f) * _e232) * _e234) * (2f - _e236)) / (_e239 + 0.03f));
            let _e242 = k;
            let _e243 = n;
            let _e247 = turn;
            a = ((6.2831855f * ((_e242 / _e243) + 0.11f)) + _e247);
            let _e249 = k;
            let _e255 = a;
            let _e257 = a;
            let _e261 = spread;
            c = ((vec2<f32>(cos(_e255), sin(_e257)) * (0.31f - (0.05f * cos(((6.2831855f * _e249) * 0.618f))))) * _e261);
            let _e263 = i;
            if (_e263 == 0i) {
                let _e265 = q;
                let _e266 = s;
                q = mix(_e265, 1f, _e266);
                let _e268 = s;
                let _e270 = c;
                c = (_e270 * (1f - _e268));
            } else {
                let _e272 = left;
                let _e273 = q;
                q = (_e273 * _e272);
                let _e275 = push;
                let _e276 = s;
                let _e279 = c;
                c = (_e279 * (1f + (_e275 * _e276)));
            }
            let _e281 = zx;
            let _e283 = c[0u];
            dx = (_e281 - vec4(_e283));
            let _e286 = zy;
            let _e288 = c[1u];
            dy = (_e286 - vec4(_e288));
            let _e291 = q;
            let _e292 = dx;
            let _e293 = dx;
            let _e295 = dy;
            let _e296 = dy;
            d = (vec4(_e291) / max(((_e292 * _e293) + (_e295 * _e296)), vec4(0.000000000001f)));
            let _e303 = d;
            let _e304 = dx;
            let _e306 = wx;
            wx = (_e306 + (_e303 * _e304));
            let _e308 = d;
            let _e309 = dy;
            let _e311 = wy;
            wy = (_e311 - (_e308 * _e309));
            continue;
        } else {
            break;
        }
        continuing {
            let _e313 = i;
            i = (_e313 + 1i);
        }
    }
    sum = vec4<f32>(0f, 0f, 0f, 0f);
    j = 0i;
    loop {
        let _e315 = j;
        if (_e315 < 4i) {
            let _e317 = j;
            if (_e317 == 0i) {
                let _e320 = wx[0u];
                let _e322 = wy[0u];
                local = vec2<f32>(_e320, _e322);
            } else {
                let _e324 = j;
                if (_e324 == 1i) {
                    let _e327 = wx[1u];
                    let _e329 = wy[1u];
                    local_1 = vec2<f32>(_e327, _e329);
                } else {
                    let _e331 = j;
                    if (_e331 == 2i) {
                        let _e334 = wx[2u];
                        let _e336 = wy[2u];
                        local_2 = vec2<f32>(_e334, _e336);
                    } else {
                        let _e339 = wx[3u];
                        let _e341 = wy[3u];
                        local_2 = vec2<f32>(_e339, _e341);
                    }
                    let _e343 = local_2;
                    local_1 = _e343;
                }
                let _e344 = local_1;
                local = _e344;
            }
            let _e345 = local;
            w = _e345;
            let _e346 = w;
            let _e347 = w;
            l = max(dot(_e346, _e347), 0.000000001f);
            let _e350 = l;
            let _e353 = g0_;
            g = ((0.5f * log(_e350)) - _e353);
            let _e355 = w;
            let _e356 = R;
            let _e358 = asp;
            param = (((_e355 * _e356) / _e358) + vec2(0.5f));
            let _e362 = mirrorUv((&param));
            param_1 = _e362;
            let _e363 = getFromColor((&param_1));
            f = _e363;
            let _e365 = w[0u];
            let _e367 = w[1u];
            let _e370 = l;
            let _e373 = R;
            let _e375 = asp;
            param_2 = ((((vec2<f32>(_e365, -(_e367)) / vec2(_e370)) * _e373) / _e375) + vec2(0.5f));
            let _e379 = mirrorUv((&param_2));
            param_3 = _e379;
            let _e380 = getToColor((&param_3));
            t = _e380;
            let _e381 = f;
            let _e384 = f[3u];
            let _e385 = (_e381.xyz * _e384);
            let _e387 = f[3u];
            let _e392 = t;
            let _e395 = t[3u];
            let _e396 = (_e392.xyz * _e395);
            let _e398 = t[3u];
            let _e403 = g;
            col = mix(vec4<f32>(_e385.x, _e385.y, _e385.z, _e387), vec4<f32>(_e396.x, _e396.y, _e396.z, _e398), vec4(smoothstep(-0.02f, 0.02f, _e403)));
            let _e407 = e;
            let _e409 = g;
            let _e416 = col;
            let _e418 = (_e416.xyz * (1f - ((0.5f * _e407) * exp((-(abs(_e409)) * 6f)))));
            col[0u] = _e418.x;
            col[1u] = _e418.y;
            col[2u] = _e418.z;
            let _e425 = e;
            let _e427 = g;
            let _e430 = g;
            let _e437 = col[3u];
            let _e439 = col;
            let _e442 = (_e439.xyz + vec3((((0.45f * _e425) * exp(((-((_e427 - 0.12f)) * (_e430 - 0.12f)) * 200f))) * _e437)));
            col[0u] = _e442.x;
            col[1u] = _e442.y;
            col[2u] = _e442.z;
            let _e449 = col;
            let _e450 = sum;
            sum = (_e450 + _e449);
            continue;
        } else {
            break;
        }
        continuing {
            let _e452 = j;
            j = (_e452 + 1i);
        }
    }
    let _e455 = sum[3u];
    if (_e455 > 0f) {
        let _e457 = sum;
        let _e460 = sum[3u];
        let _e462 = (_e457.xyz / vec3(_e460));
        let _e464 = sum[3u];
        local_3 = vec4<f32>(_e462.x, _e462.y, _e462.z, (0.25f * _e464));
    } else {
        local_3 = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e470 = local_3;
    return _e470;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.charges = params.charges;
    uniforms.turns = params.turns;
    uniforms.rim = params.rim;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
