// Adapted from gl-transitions@3.7.0 (ParallaxPush)
struct Params {
    direction_x: f32,
    direction_y: f32,
    parallax: f32,
    width: f32,
    blur: f32,
    pillar: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    direction: vec2<f32>,
    parallax: f32,
    width: f32,
    blur: f32,
    pillar: vec4<f32>,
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

fn mirror(v: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e41 = (*v);
    let _e42 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e41 - (floor((_e41 / _e42)) * _e42)))));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var d: vec2<f32>;
    var local: vec2<f32>;
    var len: f32;
    var local_1: f32;
    var u: f32;
    var v_1: f32;
    var local_2: f32;
    var p: f32;
    var e: f32;
    var speed: f32;
    var drift: f32;
    var da: f32;
    var db: f32;
    var a: vec4<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var b: vec4<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var w: f32;
    var bl: f32;
    var defocus: f32;
    var smear: f32;
    var soft: f32;
    var reach: f32;
    var c: f32;
    var x: f32;
    var edge: f32;
    var cover: f32;
    var bg: vec4<f32>;
    var xs: f32;
    var n: f32;
    var lambert: f32;
    var spec: f32;
    var rim: f32;
    var side: vec4<f32>;
    var lit: vec3<f32>;
    var pa: f32;
    var col: vec4<f32>;
    var local_3: vec4<f32>;

    let _e83 = uniforms.direction[0u];
    let _e87 = uniforms.direction[1u];
    if (abs(_e83) >= abs(_e87)) {
        let _e92 = uniforms.direction[0u];
        local = vec2<f32>(select(-1f, 1f, (_e92 > 0f)), 0f);
    } else {
        let _e98 = uniforms.direction[1u];
        local = vec2<f32>(0f, select(-1f, 1f, (_e98 > 0f)));
    }
    let _e102 = local;
    d = _e102;
    let _e104 = d[0u];
    if (_e104 != 0f) {
        let _e107 = uniforms.ratio;
        local_1 = _e107;
    } else {
        local_1 = 1f;
    }
    let _e108 = local_1;
    len = _e108;
    let _e109 = (*uv_2);
    let _e112 = d;
    let _e115 = len;
    u = ((dot((_e109 - vec2(0.5f)), _e112) + 0.5f) * _e115);
    let _e118 = d[0u];
    if (_e118 != 0f) {
        let _e121 = (*uv_2)[1u];
        local_2 = _e121;
    } else {
        let _e123 = (*uv_2)[0u];
        local_2 = _e123;
    }
    let _e124 = local_2;
    v_1 = _e124;
    let _e126 = uniforms.progress;
    p = _e126;
    let _e127 = p;
    let _e129 = p;
    let _e131 = p;
    let _e135 = p;
    e = ((((0.7f * _e127) * _e129) * (3f - (2f * _e131))) + (0.3f * _e135));
    let _e138 = p;
    let _e140 = p;
    speed = (((4.2f * _e138) * (1f - _e140)) + 0.3f);
    let _e145 = uniforms.parallax;
    drift = clamp(_e145, 0f, 0.25f);
    let _e147 = drift;
    let _e148 = e;
    da = (_e147 * _e148);
    let _e150 = drift;
    let _e151 = e;
    db = (_e150 * (1f - _e151));
    let _e154 = (*uv_2);
    let _e157 = da;
    let _e163 = d;
    let _e164 = da;
    param = ((vec2(0.5f) + ((_e154 - vec2(0.5f)) * (1f - (2f * _e157)))) - (_e163 * _e164));
    let _e167 = mirror((&param));
    param_1 = _e167;
    let _e168 = getFromColor((&param_1));
    a = _e168;
    let _e169 = (*uv_2);
    let _e172 = db;
    let _e178 = d;
    let _e179 = db;
    param_2 = ((vec2(0.5f) + ((_e169 - vec2(0.5f)) * (1f - (2f * _e172)))) + (_e178 * _e179));
    let _e182 = mirror((&param_2));
    param_3 = _e182;
    let _e183 = getToColor((&param_3));
    b = _e183;
    let _e185 = uniforms.width;
    let _e188 = uniforms.ratio;
    w = (clamp(_e185, 0.1f, 1f) * min(_e188, 1f));
    let _e192 = uniforms.blur;
    bl = clamp(_e192, 0f, 1f);
    let _e194 = w;
    let _e195 = bl;
    defocus = (_e194 * (0.02f + (0.08f * _e195)));
    let _e199 = bl;
    let _e201 = len;
    let _e202 = w;
    smear = ((0.035f * _e199) * (_e201 + _e202));
    let _e205 = defocus;
    let _e206 = smear;
    let _e207 = speed;
    let _e210 = w;
    soft = min((_e205 + (_e206 * _e207)), (0.8f * _e210));
    let _e213 = w;
    let _e215 = defocus;
    let _e216 = smear;
    let _e219 = w;
    reach = (((0.5f * _e213) + (0.5f * min((_e215 + (_e216 * 0.3f)), (0.8f * _e219)))) + 0.001f);
    let _e225 = reach;
    let _e227 = len;
    let _e228 = reach;
    let _e231 = e;
    c = (-(_e225) + ((_e227 + (2f * _e228)) * _e231));
    let _e234 = c;
    let _e235 = u;
    let _e237 = w;
    x = ((_e234 - _e235) / (0.5f * _e237));
    let _e240 = soft;
    let _e241 = w;
    edge = (_e240 / _e241);
    let _e243 = edge;
    let _e245 = edge;
    let _e247 = x;
    cover = (1f - smoothstep((1f - _e243), (1f + _e245), abs(_e247)));
    let _e251 = cover;
    if (_e251 <= 0f) {
        let _e253 = u;
        let _e254 = c;
        let _e256 = b;
        let _e257 = a;
        return select(_e257, _e256, vec4((_e253 < _e254)));
    }
    let _e260 = a;
    let _e261 = b;
    let _e262 = x;
    bg = mix(_e260, _e261, vec4(smoothstep(-0.8f, 0.8f, _e262)));
    let _e266 = x;
    xs = clamp(_e266, -1f, 1f);
    let _e268 = xs;
    let _e269 = xs;
    n = sqrt(max((1f - (_e268 * _e269)), 0f));
    let _e274 = n;
    let _e276 = xs;
    lambert = max(((0.5f * _e274) - (0.85f * _e276)), 0f);
    let _e280 = n;
    let _e282 = xs;
    spec = pow(max(((0.6f * _e280) - (0.8f * _e282)), 0f), 12f);
    let _e287 = xs;
    let _e290 = cover;
    rim = (smoothstep(0.6f, 1f, abs(_e287)) * (1f - _e290));
    let _e293 = xs;
    let _e295 = a;
    let _e296 = b;
    side = select(_e296, _e295, vec4((_e293 < 0f)));
    let _e300 = uniforms.pillar;
    let _e302 = lambert;
    let _e306 = v_1;
    let _e310 = spec;
    lit = (((_e300.xyz * (0.35f + (1.1f * _e302))) * (0.6f + (0.5f * _e306))) + vec3((0.12f * _e310)));
    let _e314 = rim;
    let _e316 = side;
    let _e320 = side[3u];
    let _e322 = lit;
    lit = (_e322 + ((_e316.xyz * (0.25f * _e314)) * _e320));
    let _e326 = uniforms.pillar[3u];
    let _e327 = cover;
    pa = (_e326 * _e327);
    let _e329 = lit;
    let _e330 = pa;
    let _e332 = bg;
    let _e335 = bg[3u];
    let _e337 = pa;
    let _e340 = ((_e329 * _e330) + ((_e332.xyz * _e335) * (1f - _e337)));
    let _e341 = pa;
    let _e343 = bg[3u];
    let _e344 = pa;
    col = vec4<f32>(_e340.x, _e340.y, _e340.z, (_e341 + (_e343 * (1f - _e344))));
    let _e353 = col[3u];
    if (_e353 > 0f) {
        let _e355 = col;
        let _e358 = col[3u];
        let _e360 = (_e355.xyz / vec3(_e358));
        let _e362 = col[3u];
        local_3 = vec4<f32>(_e360.x, _e360.y, _e360.z, _e362);
    } else {
        local_3 = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e367 = local_3;
    return _e367;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.direction = vec2<f32>(params.direction_x, params.direction_y);
    uniforms.parallax = params.parallax;
    uniforms.width = params.width;
    uniforms.blur = params.blur;
    uniforms.pillar = params.pillar;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
