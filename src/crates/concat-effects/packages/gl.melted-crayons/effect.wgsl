// Adapted from gl-transitions@3.7.0 (MeltedCrayons)
struct Params {
    crayons: f32,
    wax: f32,
    color_a: vec4<f32>,
    color_b: vec4<f32>,
    color_c: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    crayons: f32,
    wax: f32,
    colorA: vec4<f32>,
    colorB: vec4<f32>,
    colorC: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn getToColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn mirror(v: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e71 = (*v);
    let _e72 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e71 - (floor((_e71 / _e72)) * _e72)))));
}

fn getFromColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn smin(a: ptr<function, f32>, b: ptr<function, f32>, k: ptr<function, f32>) -> f32 {
    var h: f32;

    let _e74 = (*b);
    let _e75 = (*a);
    let _e78 = (*k);
    h = clamp((0.5f + ((0.5f * (_e74 - _e75)) / _e78)), 0f, 1f);
    let _e82 = (*b);
    let _e83 = (*a);
    let _e84 = h;
    let _e86 = (*k);
    let _e87 = h;
    let _e89 = h;
    return (mix(_e82, _e83, _e84) - ((_e86 * _e87) * (1f - _e89)));
}

fn hash3(n: ptr<function, f32>) -> vec3<f32> {
    var p: vec3<f32>;

    let _e72 = (*n);
    p = fract((vec3(_e72) * vec3<f32>(0.1031f, 0.103f, 0.0973f)));
    let _e76 = p;
    let _e77 = p;
    let _e82 = p;
    p = (_e82 + vec3(dot(_e76, (_e77.yzx + vec3(33.33f)))));
    let _e85 = p;
    let _e87 = p;
    let _e90 = p;
    return fract(((_e85.xxy + _e87.yzz) * _e90.zyx));
}

fn crayonColor(k_1: ptr<function, f32>) -> vec4<f32> {
    var u: f32;
    var c: vec4<f32>;

    let _e73 = (*k_1);
    u = (fract(((_e73 * 0.382f) + 0.05f)) * 3f);
    let _e79 = uniforms.colorA;
    let _e81 = uniforms.colorB;
    let _e82 = u;
    c = mix(_e79, _e81, vec4(clamp(_e82, 0f, 1f)));
    let _e86 = c;
    let _e88 = uniforms.colorC;
    let _e89 = u;
    c = mix(_e86, _e88, vec4(clamp((_e89 - 1f), 0f, 1f)));
    let _e94 = c;
    let _e96 = uniforms.colorA;
    let _e97 = u;
    return mix(_e94, _e96, vec4(clamp((_e97 - 2f), 0f, 1f)));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var t: f32;
    var sp: f32;
    var x: f32;
    var y: f32;
    var cx: f32;
    var k0_: f32;
    var e: f32;
    var base: f32;
    var sheet: f32;
    var dS: f32;
    var dD: f32;
    var dq: f32;
    var dcol: vec4<f32>;
    var aa: f32;
    var i: i32;
    var k_2: f32;
    var kcol: vec4<f32>;
    var param: f32;
    var j: i32;
    var g: vec3<f32>;
    var param_1: f32;
    var r: f32;
    var xc: f32;
    var tip: f32;
    var rb: f32;
    var s: f32;
    var rr: f32;
    var d: f32;
    var hd: f32;
    var param_2: f32;
    var param_3: f32;
    var param_4: f32;
    var dd: f32;
    var param_5: f32;
    var param_6: f32;
    var param_7: f32;
    var mask: f32;
    var inDrip: f32;
    var fresh: f32;
    var rim: f32;
    var bead: f32;
    var off: vec2<f32>;
    var a_1: vec4<f32>;
    var param_8: vec2<f32>;
    var b_1: vec4<f32>;
    var param_9: vec2<f32>;
    var param_10: vec2<f32>;
    var c0_: f32;
    var col: vec4<f32>;
    var param_11: f32;
    var param_12: f32;
    var lum: f32;
    var stained: vec3<f32>;

    let _e125 = uniforms.progress;
    t = _e125;
    let _e127 = uniforms.ratio;
    let _e130 = uniforms.crayons;
    sp = (max(_e127, 1f) / _e130);
    let _e133 = (*uv_2)[0u];
    let _e135 = uniforms.ratio;
    x = (_e133 * _e135);
    let _e138 = (*uv_2)[1u];
    y = (1f - _e138);
    let _e140 = x;
    let _e141 = sp;
    cx = (_e140 / _e141);
    let _e143 = cx;
    k0_ = floor(_e143);
    let _e145 = t;
    let _e146 = t;
    e = (_e145 * (0.45f + (0.55f * _e146)));
    let _e150 = e;
    base = mix(-0.02f, 1.08f, _e150);
    let _e152 = base;
    let _e153 = cx;
    let _e158 = x;
    let _e164 = t;
    sheet = (_e152 + (((0.035f * sin(((_e153 * 6.2832f) + 1.3f))) + (0.02f * sin(((_e158 * 7.1f) + 2f)))) * min((_e164 * 6f), 1f)));
    let _e169 = y;
    let _e170 = sheet;
    dS = (_e169 - _e170);
    dD = 1000f;
    dq = 0f;
    dcol = vec4<f32>(0f, 0f, 0f, 0f);
    aa = 0.0015f;
    i = -1i;
    loop {
        let _e172 = i;
        if (_e172 <= 1i) {
            let _e174 = k0_;
            let _e175 = i;
            k_2 = (_e174 + f32(_e175));
            let _e178 = k_2;
            param = _e178;
            let _e179 = crayonColor((&param));
            kcol = _e179;
            j = 0i;
            loop {
                let _e180 = j;
                if (_e180 < 2i) {
                    let _e182 = k_2;
                    let _e184 = j;
                    param_1 = (((_e182 * 2f) + f32(_e184)) + 17f);
                    let _e188 = hash3((&param_1));
                    g = _e188;
                    let _e189 = sp;
                    let _e191 = g[0u];
                    let _e194 = j;
                    r = ((_e189 * mix(0.07f, 0.13f, _e191)) * (1f - (0.4f * f32(_e194))));
                    let _e199 = k_2;
                    let _e201 = j;
                    let _e207 = g[1u];
                    let _e211 = sp;
                    xc = ((((_e199 + 0.5f) + ((f32(_e201) - 0.5f) * 0.5f)) + (0.2f * (_e207 - 0.5f))) * _e211);
                    let _e213 = y;
                    let _e216 = g[2u];
                    let _e221 = y;
                    let _e224 = g[0u];
                    let _e230 = sp;
                    let _e234 = xc;
                    xc = (_e234 + (((0.006f * sin(((_e213 * 9f) + (_e216 * 6.28f)))) + (0.003f * sin(((_e221 * 23f) + (_e224 * 6.28f))))) * min((_e230 * 4f), 1f)));
                    let _e236 = base;
                    let _e238 = g[2u];
                    let _e240 = t;
                    let _e242 = t;
                    tip = (_e236 + ((mix(0.2f, 1f, _e238) * _e240) * (2f - _e242)));
                    let _e246 = r;
                    rb = (_e246 * 1.35f);
                    let _e248 = tip;
                    let _e249 = y;
                    s = (_e248 - _e249);
                    let _e251 = rb;
                    let _e252 = r;
                    let _e253 = rb;
                    let _e254 = rb;
                    let _e256 = s;
                    rr = mix(_e251, _e252, smoothstep(_e253, (3f * _e254), _e256));
                    let _e259 = x;
                    let _e260 = xc;
                    let _e262 = y;
                    let _e263 = y;
                    let _e264 = base;
                    let _e266 = tip;
                    let _e267 = rb;
                    let _e270 = tip;
                    let _e271 = rb;
                    let _e277 = rr;
                    d = (length(vec2<f32>((_e259 - _e260), (_e262 - clamp(_e263, min((_e264 - 0.2f), (_e266 - _e267)), (_e270 - _e271))))) - _e277);
                    let _e279 = dD;
                    let _e280 = d;
                    hd = clamp((0.5f + ((0.5f * (_e279 - _e280)) / 0.01f)), 0f, 1f);
                    let _e286 = dq;
                    let _e287 = x;
                    let _e288 = xc;
                    let _e290 = rr;
                    let _e293 = hd;
                    dq = mix(_e286, clamp(((_e287 - _e288) / _e290), -1f, 1f), _e293);
                    let _e295 = dcol;
                    let _e296 = kcol;
                    let _e297 = hd;
                    dcol = mix(_e295, _e296, vec4(_e297));
                    let _e300 = dD;
                    param_2 = _e300;
                    let _e301 = d;
                    param_3 = _e301;
                    param_4 = 0.01f;
                    let _e302 = smin((&param_2), (&param_3), (&param_4));
                    dD = _e302;
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e303 = j;
                    j = (_e303 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e305 = i;
            i = (_e305 + 1i);
        }
    }
    let _e307 = dS;
    param_5 = _e307;
    let _e308 = dD;
    param_6 = _e308;
    param_7 = 0.03f;
    let _e309 = smin((&param_5), (&param_6), (&param_7));
    dd = _e309;
    let _e310 = aa;
    let _e312 = aa;
    let _e313 = dd;
    mask = (1f - smoothstep(-(_e310), _e312, _e313));
    let _e316 = dD;
    let _e317 = dS;
    inDrip = (1f - smoothstep(-0.02f, 0f, (_e316 - _e317)));
    let _e321 = dS;
    let _e326 = inDrip;
    let _e328 = t;
    let _e329 = t;
    let _e331 = t;
    fresh = (mix((0.4f - (0.4f * smoothstep(0f, 0.25f, -(_e321)))), 1f, _e326) * (1f - ((_e328 * _e329) * _e331)));
    let _e335 = dd;
    rim = smoothstep(-0.03f, 0f, _e335);
    let _e337 = dq;
    let _e338 = dq;
    bead = sqrt((1f - (_e337 * _e338)));
    let _e342 = dq;
    let _e343 = bead;
    let _e345 = inDrip;
    let _e348 = uniforms.ratio;
    let _e350 = rim;
    let _e352 = inDrip;
    let _e358 = uniforms.wax;
    let _e360 = fresh;
    off = (((vec2<f32>((((_e342 * _e343) * _e345) / _e348), (-(_e350) * (1f - _e352))) * 0.015f) * _e358) * _e360);
    let _e362 = (*uv_2);
    param_8 = _e362;
    let _e363 = getFromColor((&param_8));
    a_1 = _e363;
    let _e364 = (*uv_2);
    let _e365 = off;
    param_9 = (_e364 + _e365);
    let _e367 = mirror((&param_9));
    param_10 = _e367;
    let _e368 = getToColor((&param_10));
    b_1 = _e368;
    let _e369 = cx;
    c0_ = floor((_e369 - 0.5f));
    let _e372 = c0_;
    param_11 = _e372;
    let _e373 = crayonColor((&param_11));
    let _e374 = c0_;
    param_12 = (_e374 + 1f);
    let _e376 = crayonColor((&param_12));
    let _e377 = cx;
    let _e379 = c0_;
    col = mix(_e373, _e376, vec4(smoothstep(0.3f, 0.7f, ((_e377 - 0.5f) - _e379))));
    let _e384 = col;
    let _e385 = dcol;
    let _e386 = inDrip;
    col = mix(_e384, _e385, vec4(_e386));
    let _e389 = b_1;
    lum = dot(_e389.xyz, vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e392 = col;
    let _e394 = lum;
    let _e398 = bead;
    let _e400 = dq;
    let _e403 = inDrip;
    stained = ((_e392.xyz * (0.5f + (0.65f * _e394))) + vec3((((0.1f * _e398) * -(_e400)) * _e403)));
    let _e407 = b_1;
    let _e409 = stained;
    let _e411 = uniforms.wax;
    let _e413 = col[3u];
    let _e415 = fresh;
    let _e419 = mix(_e407.xyz, _e409, vec3((((_e411 * _e413) * _e415) * 0.8f)));
    b_1[0u] = _e419.x;
    b_1[1u] = _e419.y;
    b_1[2u] = _e419.z;
    let _e426 = a_1;
    let _e427 = b_1;
    let _e428 = mask;
    return mix(_e426, _e427, vec4(_e428));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.crayons = params.crayons;
    uniforms.wax = params.wax;
    uniforms.colorA = params.color_a;
    uniforms.colorB = params.color_b;
    uniforms.colorC = params.color_c;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
