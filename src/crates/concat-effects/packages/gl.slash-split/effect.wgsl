// Adapted from gl-transitions@3.7.0 (SlashSplit)
struct Params {
    angle: f32,
    separation: f32,
    flash: vec4<f32>,
    shadow: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    angle: f32,
    separation: f32,
    flash: vec4<f32>,
    shadow: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn getFromColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn boxDistance(q: ptr<function, vec2<f32>>) -> f32 {
    var d: vec2<f32>;

    let _e49 = (*q);
    let _e52 = uniforms.ratio;
    d = (abs(_e49) - (vec2<f32>(_e52, 1f) * 0.5f));
    let _e56 = d;
    let _e61 = d[0u];
    let _e63 = d[1u];
    return (length(max(_e56, vec2(0f))) + min(max(_e61, _e63), 0f));
}

fn piece(q_1: ptr<function, vec2<f32>>, v: ptr<function, vec2<f32>>, n: ptr<function, vec2<f32>>, s: ptr<function, f32>) -> vec3<f32> {
    var y: vec2<f32>;
    var param: vec2<f32>;

    let _e53 = (*q_1);
    let _e54 = (*v);
    y = (_e53 - _e54);
    let _e56 = y;
    let _e57 = y;
    param = _e57;
    let _e58 = boxDistance((&param));
    let _e59 = (*s);
    let _e61 = y;
    let _e62 = (*n);
    return vec3<f32>(_e56.x, _e56.y, (max(_e58, (-(_e59) * dot(_e61, _e62))) - 0.00075f));
}

fn getToColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p: f32;
    var a: f32;
    var T: vec2<f32>;
    var N: vec2<f32>;
    var q_2: vec2<f32>;
    var d_1: f32;
    var along: f32;
    var t: f32;
    var open: f32;
    var margin: f32;
    var exitX: f32;
    var exitY: f32;
    var slide: f32;
    var vUp: vec2<f32>;
    var to: vec4<f32>;
    var param_1: vec2<f32>;
    var sq: vec2<f32>;
    var sdUp: f32;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<f32>;
    var param_5: f32;
    var sdDown: f32;
    var param_6: vec2<f32>;
    var param_7: vec2<f32>;
    var param_8: vec2<f32>;
    var param_9: f32;
    var sh: f32;
    var c: vec4<f32>;
    var reach: f32;
    var k: f32;
    var head: f32;
    var behind: f32;
    var drawn: f32;
    var rim: f32;
    var i: i32;
    var s_1: f32;
    var h: vec3<f32>;
    var param_10: vec2<f32>;
    var param_11: vec2<f32>;
    var param_12: vec2<f32>;
    var param_13: f32;
    var cover: f32;
    var col: vec4<f32>;
    var param_14: vec2<f32>;
    var e: f32;
    var tail: f32;
    var env: f32;
    var core: f32;
    var spark: f32;
    var glow: f32;
    var burst: f32;

    let _e101 = uniforms.progress;
    p = _e101;
    let _e103 = uniforms.angle;
    a = radians(_e103);
    let _e105 = a;
    let _e107 = a;
    T = vec2<f32>(cos(_e105), sin(_e107));
    let _e111 = T[1u];
    let _e114 = T[0u];
    N = vec2<f32>(-(_e111), _e114);
    let _e116 = (*uv_2);
    let _e120 = uniforms.ratio;
    q_2 = ((_e116 - vec2(0.5f)) * vec2<f32>(_e120, 1f));
    let _e123 = q_2;
    let _e124 = N;
    d_1 = dot(_e123, _e124);
    let _e126 = q_2;
    let _e127 = T;
    along = dot(_e126, _e127);
    let _e129 = p;
    t = clamp(((_e129 - 0.144f) / 0.856f), 0f, 1f);
    let _e134 = uniforms.separation;
    let _e135 = t;
    open = (_e134 * (1f - pow((1f - _e135), 3f)));
    margin = 0.06462705f;
    let _e141 = uniforms.ratio;
    let _e143 = uniforms.separation;
    let _e145 = margin;
    let _e148 = T[0u];
    exitX = (((_e141 + _e143) + _e145) / max(abs(_e148), 0.001f));
    let _e153 = uniforms.separation;
    let _e155 = margin;
    let _e158 = T[1u];
    exitY = (((1f + _e153) + _e155) / max(abs(_e158), 0.001f));
    let _e162 = exitX;
    let _e163 = exitY;
    let _e165 = t;
    let _e167 = t;
    let _e169 = t;
    slide = (((min(_e162, _e163) * _e165) * _e167) * (1.5f - (0.5f * _e169)));
    let _e173 = T;
    let _e174 = slide;
    let _e176 = N;
    let _e177 = open;
    vUp = ((_e173 * _e174) + (_e176 * _e177));
    let _e180 = (*uv_2);
    param_1 = _e180;
    let _e181 = getToColor((&param_1));
    to = _e181;
    let _e182 = q_2;
    sq = (_e182 - vec2<f32>(0.015f, -0.022f));
    let _e184 = sq;
    param_2 = _e184;
    let _e185 = vUp;
    param_3 = _e185;
    let _e186 = N;
    param_4 = _e186;
    param_5 = 1f;
    let _e187 = piece((&param_2), (&param_3), (&param_4), (&param_5));
    sdUp = _e187.z;
    let _e189 = vUp;
    let _e191 = sq;
    param_6 = _e191;
    param_7 = -(_e189);
    let _e192 = N;
    param_8 = _e192;
    param_9 = -1f;
    let _e193 = piece((&param_6), (&param_7), (&param_8), (&param_9));
    sdDown = _e193.z;
    let _e197 = uniforms.shadow[3u];
    let _e198 = t;
    let _e201 = sdUp;
    let _e202 = sdDown;
    sh = ((_e197 * smoothstep(0f, 0.1f, _e198)) * (1f - smoothstep(-0.0175f, 0.035f, min(_e201, _e202))));
    let _e207 = to;
    let _e210 = uniforms.shadow;
    let _e212 = sh;
    let _e214 = mix(_e207.xyz, _e210.xyz, vec3(_e212));
    let _e216 = to[3u];
    c = vec4<f32>(_e214.x, _e214.y, _e214.z, _e216);
    let _e222 = uniforms.ratio;
    reach = ((0.5f * length(vec2<f32>(_e222, 1f))) + 0.1f);
    let _e227 = p;
    k = clamp((_e227 / 0.18f), 0f, 1f);
    let _e230 = reach;
    let _e232 = reach;
    let _e233 = k;
    let _e235 = k;
    head = mix(-(_e230), _e232, (1f - ((1f - _e233) * (1f - _e235))));
    let _e240 = head;
    let _e241 = along;
    behind = (_e240 - _e241);
    let _e243 = behind;
    drawn = clamp((0.5f + (_e243 / 0.0015f)), 0f, 1f);
    let _e249 = uniforms.flash[3u];
    let _e250 = p;
    let _e253 = t;
    let _e257 = drawn;
    rim = (((_e249 * smoothstep(0f, 0.18f, _e250)) * (1f - (0.6f * _e253))) * _e257);
    i = 0i;
    loop {
        let _e259 = i;
        if (_e259 < 2i) {
            let _e261 = i;
            s_1 = select(-1f, 1f, (_e261 == 0i));
            let _e264 = s_1;
            let _e265 = vUp;
            let _e267 = q_2;
            param_10 = _e267;
            param_11 = (_e265 * _e264);
            let _e268 = N;
            param_12 = _e268;
            let _e269 = s_1;
            param_13 = _e269;
            let _e270 = piece((&param_10), (&param_11), (&param_12), (&param_13));
            h = _e270;
            let _e272 = h[2u];
            cover = clamp((0.5f - (_e272 / 0.0015f)), 0f, 1f);
            let _e276 = h;
            let _e279 = uniforms.ratio;
            param_14 = clamp(((_e276.xy / vec2<f32>(_e279, 1f)) + vec2(0.5f)), vec2(0f), vec2(1f));
            let _e287 = getFromColor((&param_14));
            col = _e287;
            let _e288 = s_1;
            let _e289 = h;
            let _e291 = N;
            e = max((_e288 * dot(_e289.xy, _e291)), 0f);
            let _e295 = col;
            let _e298 = uniforms.flash;
            let _e300 = rim;
            let _e301 = e;
            let _e307 = col[3u];
            let _e310 = mix(_e295.xyz, _e298.xyz, vec3(((_e300 * exp((-(_e301) / 0.004f))) * _e307)));
            col[0u] = _e310.x;
            col[1u] = _e310.y;
            col[2u] = _e310.z;
            let _e317 = c;
            let _e318 = col;
            let _e319 = cover;
            c = mix(_e317, _e318, vec4(_e319));
            continue;
        } else {
            break;
        }
        continuing {
            let _e322 = i;
            i = (_e322 + 1i);
        }
    }
    let _e324 = drawn;
    let _e325 = behind;
    tail = (_e324 * (0.35f + (0.65f * exp((-(max(_e325, 0f)) * 4f)))));
    let _e333 = p;
    let _e335 = p;
    env = (smoothstep(0f, 0.03f, _e333) * (1f - smoothstep(0.18f, 0.3f, _e335)));
    let _e339 = d_1;
    let _e344 = d_1;
    core = (exp((-(abs(_e339)) / 0.0025f)) + (0.35f * exp((-(abs(_e344)) / 0.02f))));
    let _e351 = behind;
    let _e352 = d_1;
    let _e358 = k;
    spark = (exp((-(length(vec2<f32>(_e351, _e352))) / 0.03f)) * (1f - _e358));
    let _e363 = uniforms.flash[3u];
    let _e364 = env;
    let _e366 = core;
    let _e367 = tail;
    let _e369 = spark;
    glow = ((_e363 * _e364) * ((_e366 * _e367) + _e369));
    let _e374 = uniforms.flash[3u];
    let _e376 = p;
    let _e379 = p;
    burst = (((_e374 * 0.25f) * smoothstep(0.108f, 0.18f, _e376)) * (1f - smoothstep(0.18f, 0.33f, _e379)));
    let _e383 = c;
    let _e386 = uniforms.flash;
    let _e388 = burst;
    let _e390 = c[3u];
    let _e393 = mix(_e383.xyz, _e386.xyz, vec3((_e388 * _e390)));
    c[0u] = _e393.x;
    c[1u] = _e393.y;
    c[2u] = _e393.z;
    let _e401 = uniforms.flash;
    let _e403 = glow;
    let _e406 = c[3u];
    let _e408 = c;
    let _e410 = (_e408.xyz + ((_e401.xyz * _e403) * _e406));
    c[0u] = _e410.x;
    c[1u] = _e410.y;
    c[2u] = _e410.z;
    let _e417 = c;
    return _e417;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.angle = params.angle;
    uniforms.separation = params.separation;
    uniforms.flash = params.flash;
    uniforms.shadow = params.shadow;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
