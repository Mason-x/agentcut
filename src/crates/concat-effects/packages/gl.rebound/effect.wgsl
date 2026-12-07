// Adapted from gl-transitions@3.7.0 (Rebound)
struct Params {
    rows: f32,
    speed: f32,
    ball_color: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    rows: f32,
    speed: f32,
    ballColor: vec4<f32>,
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

fn tri(x: ptr<function, f32>) -> f32 {
    let _e58 = (*x);
    return (1f - abs((1f - (_e58 - (floor((_e58 / 2f)) * 2f)))));
}

fn ball(t: ptr<function, f32>, rx: ptr<function, f32>, ry: ptr<function, f32>, n: ptr<function, f32>) -> vec2<f32> {
    var T: f32;
    var T0_: f32;
    var D: f32;
    var u: vec2<f32>;
    var b: vec2<f32>;
    var param: f32;
    var param_1: f32;

    let _e68 = (*t);
    let _e70 = (*t);
    let _e72 = (*t);
    let _e76 = uniforms.speed;
    T = (((2.6f * _e68) + ((2.6f * _e70) * _e72)) * _e76);
    let _e79 = uniforms.speed;
    T0_ = (1.014f * _e79);
    let _e81 = (*n);
    let _e82 = T;
    let _e83 = T0_;
    D = (_e81 * (_e82 - _e83));
    let _e86 = T;
    let _e87 = D;
    let _e89 = D;
    let _e94 = uniforms.ratio;
    let _e97 = T;
    let _e98 = D;
    let _e100 = D;
    u = vec2<f32>((0.5f + ((((_e86 - _e87) - (1.25f * _e89)) * 1.6f) / _e94)), (0.02f + (((_e97 - _e98) + (0.85f * _e100)) * 1.31f)));
    let _e107 = u[0u];
    param = _e107;
    let _e108 = tri((&param));
    let _e110 = u[1u];
    param_1 = _e110;
    let _e111 = tri((&param_1));
    b = vec2<f32>(_e108, _e111);
    let _e113 = (*rx);
    let _e114 = (*ry);
    let _e116 = b;
    let _e117 = (*rx);
    let _e120 = (*ry);
    return (vec2<f32>(_e113, _e114) + (_e116 * vec2<f32>((1f - (2f * _e117)), (1f - (2f * _e120)))));
}

fn gl_hash(p: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e59 = (*p);
    p3_ = fract((_e59.xyx * 0.1031f));
    let _e63 = p3_;
    let _e64 = p3_;
    let _e69 = p3_;
    p3_ = (_e69 + vec3(dot(_e63, (_e64.yzx + vec3(33.33f)))));
    let _e73 = p3_[0u];
    let _e75 = p3_[1u];
    let _e78 = p3_[2u];
    return fract(((_e73 + _e75) * _e78));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var cols: f32;
    var grid: vec2<f32>;
    var cell: vec2<f32>;
    var lo: vec2<f32>;
    var hi: vec2<f32>;
    var rad: f32;
    var rx_1: f32;
    var hit: f32;
    var param_2: vec2<f32>;
    var k: i32;
    var n_1: f32;
    var pk: f32;
    var b_1: vec2<f32>;
    var param_3: f32;
    var param_4: f32;
    var param_5: f32;
    var param_6: f32;
    var inb: vec2<f32>;
    var age: f32;
    var gone: f32;
    var c: vec2<f32>;
    var hs: vec2<f32>;
    var d: vec2<f32>;
    var gut: f32;
    var edgeD: vec2<f32>;
    var inside: f32;
    var flat0_: f32;
    var fuv: vec2<f32>;
    var A: vec4<f32>;
    var param_7: vec2<f32>;
    var flash: f32;
    var bevel: f32;
    var B: vec4<f32>;
    var param_8: vec2<f32>;
    var col: vec4<f32>;
    var show: f32;
    var q: vec2<f32>;
    var glow: f32;
    var j: i32;
    var n_2: f32;
    var lag: f32;
    var b_2: vec2<f32>;
    var param_9: f32;
    var param_10: f32;
    var param_11: f32;
    var param_12: f32;
    var r: f32;
    var on: f32;
    var local: f32;
    var dd: f32;

    let _e109 = uniforms.rows;
    let _e111 = uniforms.ratio;
    cols = max(3f, floor(((_e109 * _e111) + 0.5f)));
    let _e116 = cols;
    let _e118 = uniforms.rows;
    grid = vec2<f32>(_e116, _e118);
    let _e120 = (*uv_2);
    let _e121 = grid;
    cell = floor((_e120 * _e121));
    let _e124 = cell;
    let _e125 = grid;
    lo = (_e124 / _e125);
    let _e127 = cell;
    let _e130 = grid;
    hi = ((_e127 + vec2(1f)) / _e130);
    rad = 0.03f;
    let _e132 = rad;
    let _e134 = uniforms.ratio;
    rx_1 = (_e132 / _e134);
    let _e136 = cell;
    param_2 = (_e136 + vec2(3.1f));
    let _e139 = gl_hash((&param_2));
    hit = (0.84f + (0.06f * _e139));
    k = 0i;
    loop {
        let _e142 = k;
        if (_e142 < 52i) {
            let _e144 = k;
            let _e145 = f32(_e144);
            n_1 = (_e145 - (floor((_e145 / 2f)) * 2f));
            let _e150 = n_1;
            let _e153 = n_1;
            let _e156 = k;
            pk = ((0.04f + (_e150 * 0.26f)) + (((0.8f - (_e153 * 0.26f)) * floor((f32(_e156) / 2f))) / 25f));
            let _e163 = pk;
            param_3 = _e163;
            let _e164 = rx_1;
            param_4 = _e164;
            let _e165 = rad;
            param_5 = _e165;
            let _e166 = n_1;
            param_6 = _e166;
            let _e167 = ball((&param_3), (&param_4), (&param_5), (&param_6));
            b_1 = _e167;
            let _e168 = lo;
            let _e169 = rx_1;
            let _e170 = rad;
            let _e173 = b_1;
            let _e175 = b_1;
            let _e176 = hi;
            let _e177 = rx_1;
            let _e178 = rad;
            inb = (step((_e168 - vec2<f32>(_e169, _e170)), _e173) * step(_e175, (_e176 + vec2<f32>(_e177, _e178))));
            let _e184 = inb[0u];
            let _e186 = inb[1u];
            if ((_e184 * _e186) > 0.5f) {
                let _e189 = hit;
                let _e190 = pk;
                hit = min(_e189, _e190);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e192 = k;
            k = (_e192 + 1i);
        }
    }
    let _e195 = uniforms.progress;
    let _e196 = hit;
    age = (_e195 - _e196);
    let _e198 = age;
    gone = smoothstep(0f, 0.07f, _e198);
    let _e200 = lo;
    let _e201 = hi;
    c = ((_e200 + _e201) * 0.5f);
    let _e204 = hi;
    let _e205 = lo;
    let _e208 = gone;
    hs = (((_e204 - _e205) * 0.5f) * (1f - _e208));
    let _e211 = (*uv_2);
    let _e212 = c;
    d = abs((_e211 - _e212));
    let _e216 = uniforms.progress;
    gut = (0.003f * smoothstep(0f, 0.06f, _e216));
    let _e219 = hs;
    let _e220 = d;
    let _e223 = uniforms.ratio;
    edgeD = ((_e219 - _e220) * vec2<f32>(_e223, 1f));
    let _e226 = gut;
    let _e227 = gut;
    let _e230 = edgeD[0u];
    let _e232 = edgeD[1u];
    let _e235 = gone;
    inside = (smoothstep(_e226, (_e227 + 0.002f), min(_e230, _e232)) * (1f - step(0.999f, _e235)));
    let _e240 = uniforms.progress;
    flat0_ = (1f - smoothstep(0f, 0.02f, _e240));
    let _e243 = inside;
    let _e244 = flat0_;
    let _e245 = gone;
    inside = max(_e243, (_e244 * (1f - _e245)));
    let _e249 = c;
    let _e250 = (*uv_2);
    let _e251 = c;
    let _e253 = gone;
    fuv = (_e249 + ((_e250 - _e251) / vec2(max((1f - _e253), 0.001f))));
    let _e259 = fuv;
    param_7 = clamp(_e259, vec2(0f), vec2(1f));
    let _e263 = getFromColor((&param_7));
    A = _e263;
    let _e264 = age;
    let _e269 = age;
    flash = (exp((-(max(_e264, 0f)) * 45f)) * step(0f, _e269));
    let _e272 = A;
    let _e274 = flash;
    let _e277 = mix(_e272.xyz, vec3<f32>(1f, 1f, 1f), vec3((0.7f * _e274)));
    A[0u] = _e277.x;
    A[1u] = _e277.y;
    A[2u] = _e277.z;
    let _e285 = edgeD[0u];
    let _e287 = edgeD[1u];
    bevel = clamp((min(_e285, _e287) / 0.02f), 0f, 1f);
    let _e291 = bevel;
    let _e293 = uniforms.progress;
    let _e297 = A;
    let _e299 = (_e297.xyz * mix(0.82f, 1f, mix(1f, _e291, smoothstep(0f, 0.06f, _e293))));
    A[0u] = _e299.x;
    A[1u] = _e299.y;
    A[2u] = _e299.z;
    let _e306 = (*uv_2);
    param_8 = _e306;
    let _e307 = getToColor((&param_8));
    B = _e307;
    let _e308 = B;
    let _e309 = A;
    let _e310 = inside;
    col = mix(_e308, _e309, vec4(_e310));
    let _e314 = uniforms.progress;
    let _e317 = uniforms.progress;
    show = (smoothstep(0.02f, 0.05f, _e314) * (1f - smoothstep(0.84f, 0.88f, _e317)));
    let _e321 = (*uv_2);
    let _e323 = uniforms.ratio;
    q = (_e321 * vec2<f32>(_e323, 1f));
    glow = 0f;
    j = 0i;
    loop {
        let _e326 = j;
        if (_e326 < 8i) {
            let _e328 = j;
            let _e329 = f32(_e328);
            n_2 = (_e329 - (floor((_e329 / 2f)) * 2f));
            let _e334 = j;
            lag = (floor((f32(_e334) / 2f)) * 0.0035f);
            let _e340 = uniforms.progress;
            let _e341 = lag;
            param_9 = max((_e340 - _e341), 0f);
            let _e344 = rx_1;
            param_10 = _e344;
            let _e345 = rad;
            param_11 = _e345;
            let _e346 = n_2;
            param_12 = _e346;
            let _e347 = ball((&param_9), (&param_10), (&param_11), (&param_12));
            let _e349 = uniforms.ratio;
            b_2 = (_e347 * vec2<f32>(_e349, 1f));
            let _e352 = rad;
            let _e353 = j;
            r = (_e352 * (1f - (floor((f32(_e353) / 2f)) * 0.12f)));
            let _e360 = n_2;
            if (_e360 < 0.5f) {
                let _e362 = show;
                local = _e362;
            } else {
                let _e363 = show;
                let _e365 = uniforms.progress;
                local = (_e363 * smoothstep(0.28f, 0.31f, _e365));
            }
            let _e368 = local;
            on = _e368;
            let _e369 = q;
            let _e370 = b_2;
            dd = length((_e369 - _e370));
            let _e373 = glow;
            let _e374 = on;
            let _e375 = r;
            let _e377 = r;
            let _e379 = dd;
            let _e383 = j;
            glow = max(_e373, ((_e374 * (1f - smoothstep((_e375 - 0.003f), (_e377 + 0.001f), _e379))) * (1f - (floor((f32(_e383) / 2f)) * 0.22f))));
            let _e391 = on;
            let _e393 = dd;
            let _e395 = dd;
            let _e397 = rad;
            let _e398 = rad;
            let _e404 = j;
            let _e408 = col;
            let _e411 = (_e408.xyz + vec3((((_e391 * 0.25f) * exp(((-(_e393) * _e395) / ((_e397 * _e398) * 4f)))) * step(f32(_e404), 1.5f))));
            col[0u] = _e411.x;
            col[1u] = _e411.y;
            col[2u] = _e411.z;
            continue;
        } else {
            break;
        }
        continuing {
            let _e418 = j;
            j = (_e418 + 1i);
        }
    }
    let _e420 = col;
    let _e422 = uniforms.ballColor;
    let _e423 = glow;
    col = mix(_e420, _e422, vec4(_e423));
    let _e426 = col;
    return _e426;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.rows = params.rows;
    uniforms.speed = params.speed;
    uniforms.ballColor = params.ball_color;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
