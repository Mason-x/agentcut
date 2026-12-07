// Adapted from gl-transitions@3.7.0 (FalseReflection)
struct Params {
    ripples: f32,
    tint: f32,
    clockwise: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    ripples: f32,
    tint: f32,
    clockwise: i32,
}

var<private> uniforms: GlUniforms;


fn getToColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn pm(c: ptr<function, vec4<f32>>) -> vec4<f32> {
    let _e67 = (*c);
    let _e70 = (*c)[3u];
    let _e71 = (_e67.xyz * _e70);
    let _e73 = (*c)[3u];
    return vec4<f32>(_e71.x, _e71.y, _e71.z, _e73);
}

fn getFromColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn mirror(v: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e67 = (*v);
    let _e68 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e67 - (floor((_e67 / _e68)) * _e68)))));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p: f32;
    var asp: vec2<f32>;
    var near: f32;
    var a: f32;
    var ca: f32;
    var sa: f32;
    var zoom: f32;
    var q: vec2<f32>;
    var s: vec2<f32>;
    var d: f32;
    var low: f32;
    var upright: f32;
    var wet: f32;
    var lz: f32;
    var w1_: f32;
    var w2_: f32;
    var wave: f32;
    var field: f32;
    var x: vec2<f32>;
    var t: vec2<f32>;
    var shown: vec2<f32>;
    var m: f32;
    var c_1: vec4<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec4<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<f32>;
    var param_5: vec4<f32>;
    var local: vec4<f32>;

    let _e98 = uniforms.progress;
    p = _e98;
    let _e100 = uniforms.ratio;
    asp = vec2<f32>(_e100, 1f);
    let _e102 = p;
    let _e104 = p;
    near = (smoothstep(0f, 0.22f, _e102) * (1f - smoothstep(0.78f, 1f, _e104)));
    let _e108 = p;
    let _e112 = uniforms.clockwise;
    a = ((3.1415927f * smoothstep(0.2f, 0.8f, _e108)) * select(1f, -1f, (_e112 != 0i)));
    let _e116 = a;
    ca = cos(_e116);
    let _e118 = a;
    sa = sin(_e118);
    let _e120 = ca;
    let _e121 = ca;
    let _e123 = sa;
    let _e125 = sa;
    let _e129 = sa;
    let _e132 = uniforms.ratio;
    let _e134 = uniforms.ratio;
    zoom = (sqrt(((_e120 * _e121) + ((0.02f * _e123) * _e125))) + (abs(_e129) * max(_e132, (1f / _e134))));
    let _e139 = (*uv_2);
    let _e142 = asp;
    let _e144 = zoom;
    q = (((_e139 - vec2(0.5f)) * _e142) / vec2(_e144));
    let _e147 = ca;
    let _e149 = q[0u];
    let _e151 = sa;
    let _e153 = q[1u];
    let _e156 = ca;
    let _e158 = q[1u];
    let _e160 = sa;
    let _e162 = q[0u];
    s = vec2<f32>(((_e147 * _e149) + (_e151 * _e153)), ((_e156 * _e158) - (_e160 * _e162)));
    let _e167 = s[1u];
    d = abs(_e167);
    let _e170 = s[1u];
    low = (1f - smoothstep(-0.0015f, 0.0015f, _e170));
    let _e173 = ca;
    upright = smoothstep(-0.4f, 0.4f, _e173);
    let _e175 = near;
    let _e176 = upright;
    let _e178 = upright;
    let _e179 = low;
    wet = (_e175 * mix((1f - _e176), _e178, _e179));
    let _e182 = d;
    lz = log((_e182 + 0.04f));
    let _e185 = lz;
    let _e187 = p;
    let _e191 = s[0u];
    let _e193 = p;
    w1_ = sin((((_e185 * 17f) + (_e187 * 34f)) + (2.5f * sin(((_e191 * 4f) + (_e193 * 6f))))));
    let _e200 = lz;
    let _e202 = p;
    let _e206 = s[0u];
    let _e210 = s[0u];
    let _e212 = p;
    w2_ = sin(((((_e200 * 31f) + (_e202 * 47f)) - (_e206 * 9f)) + (2f * sin(((_e210 * 7f) - (_e212 * 5f))))));
    let _e219 = w1_;
    let _e220 = w2_;
    wave = (_e219 + (0.6f * _e220));
    let _e223 = wave;
    let _e225 = wet;
    let _e228 = uniforms.ripples;
    let _e230 = d;
    let _e233 = s;
    s = (_e233 + ((((vec2<f32>(0.012f, 0.02f) * _e223) * _e225) * _e228) * smoothstep(0f, 0.2f, _e230)));
    let _e235 = lz;
    let _e237 = p;
    let _e241 = s[0u];
    let _e249 = lz;
    let _e251 = p;
    let _e255 = s[0u];
    let _e261 = w2_;
    field = (((0.5f * sin((((_e235 * 9f) + (_e237 * 10f)) + (2f * sin(((_e241 * 3.5f) + 1f)))))) + (0.35f * sin((((_e249 * 15f) - (_e251 * 9f)) + (_e255 * 8f))))) + (0.15f * _e261));
    let _e264 = p;
    let _e266 = p;
    x = clamp((vec2<f32>((1f - _e264), _e266) / vec2(0.3f)), vec2(0f), vec2(1f));
    let _e273 = x;
    let _e274 = x;
    let _e277 = x;
    let _e278 = x;
    t = (_e273 * ((vec2(1f) + _e274) - (_e277 * _e278)));
    let _e283 = t[0u];
    t[0u] = (1f - _e283);
    let _e286 = field;
    let _e288 = t;
    shown = smoothstep(vec2(-0.25f), vec2(0.25f), (vec2((_e286 - 1.26f)) + (_e288 * 2.52f)));
    let _e296 = shown[0u];
    let _e298 = shown[1u];
    let _e299 = low;
    m = mix(_e296, _e298, _e299);
    let _e301 = s;
    let _e302 = asp;
    param = ((_e301 / _e302) + vec2(0.5f));
    let _e306 = mirror((&param));
    param_1 = _e306;
    let _e307 = getFromColor((&param_1));
    param_2 = _e307;
    let _e308 = pm((&param_2));
    let _e309 = s;
    let _e310 = asp;
    param_3 = (vec2(0.5f) - (_e309 / _e310));
    let _e314 = mirror((&param_3));
    param_4 = _e314;
    let _e315 = getToColor((&param_4));
    param_5 = _e315;
    let _e316 = pm((&param_5));
    let _e317 = m;
    c_1 = mix(_e308, _e316, vec4(_e317));
    let _e320 = wet;
    let _e322 = uniforms.tint;
    let _e326 = c_1;
    let _e328 = (_e326.xyz * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.66f, 0.84f, 0.95f), vec3((_e320 * _e322))));
    c_1[0u] = _e328.x;
    c_1[1u] = _e328.y;
    c_1[2u] = _e328.z;
    let _e335 = wet;
    let _e338 = uniforms.tint;
    let _e340 = d;
    let _e346 = c_1;
    let _e348 = (_e346.xyz * (1f - (((0.5f * _e335) * _e338) * exp((-(_e340) * 25f)))));
    c_1[0u] = _e348.x;
    c_1[1u] = _e348.y;
    c_1[2u] = _e348.z;
    let _e356 = c_1[3u];
    let _e358 = wet;
    let _e361 = uniforms.ripples;
    let _e363 = wave;
    let _e366 = d;
    let _e369 = c_1;
    let _e372 = (_e369.xyz + vec3((((((0.12f * _e356) * _e358) * _e361) * smoothstep(0.8f, 1.5f, _e363)) * smoothstep(0f, 0.1f, _e366))));
    c_1[0u] = _e372.x;
    c_1[1u] = _e372.y;
    c_1[2u] = _e372.z;
    let _e380 = c_1[3u];
    let _e383 = uniforms.ripples;
    let _e385 = near;
    let _e387 = d;
    let _e392 = c_1;
    let _e395 = (_e392.xyz + vec3(((((0.5f * _e380) * _e383) * _e385) * exp((-(_e387) * 180f)))));
    c_1[0u] = _e395.x;
    c_1[1u] = _e395.y;
    c_1[2u] = _e395.z;
    let _e403 = c_1[3u];
    if (_e403 > 0f) {
        let _e405 = c_1;
        let _e408 = c_1[3u];
        let _e410 = (_e405.xyz / vec3(_e408));
        let _e412 = c_1[3u];
        local = vec4<f32>(_e410.x, _e410.y, _e410.z, _e412);
    } else {
        local = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e417 = local;
    return _e417;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.ripples = params.ripples;
    uniforms.tint = params.tint;
    uniforms.clockwise = select(0i, 1i, params.clockwise >= 0.5);
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
