// Adapted from gl-transitions@3.7.0 (SlitStretch)
struct Params {
    size: f32,
    stretch: f32,
    shading: f32,
    neck: f32,
    horizontal: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    size: f32,
    stretch: f32,
    shading: f32,
    neck: f32,
    horizontal: i32,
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

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var t: f32;
    var q: f32;
    var param: vec2<f32>;
    var asp: vec2<f32>;
    var p: vec2<f32>;
    var Sy: f32;
    var ys: f32;
    var local: f32;
    var hw: f32;
    var local_1: f32;
    var wf: f32;
    var side: f32;
    var a: f32;
    var b: f32;
    var j: f32;
    var xo: f32;
    var i: f32;
    var c: vec2<f32>;
    var d: vec2<f32>;
    var d2_: vec2<f32>;
    var local_2: f32;
    var local_3: f32;
    var grow: f32;
    var A: f32;
    var H: f32;
    var f: f32;
    var dist: f32;
    var e: f32;
    var hole: f32;
    var img: vec4<f32>;
    var sp: vec2<f32>;
    var param_1: vec2<f32>;
    var facet: f32;
    var rim: f32;
    var bg: vec4<f32>;
    var param_2: vec2<f32>;
    var sh: f32;

    let _e78 = uniforms.progress;
    t = _e78;
    let _e79 = t;
    let _e80 = t;
    let _e82 = t;
    q = ((_e79 * _e80) * (3f - (2f * _e82)));
    let _e86 = q;
    if (_e86 <= 0f) {
        let _e88 = (*uv_2);
        param = _e88;
        let _e89 = getFromColor((&param));
        return _e89;
    }
    let _e91 = uniforms.ratio;
    asp = vec2<f32>(_e91, 1f);
    let _e93 = (*uv_2);
    let _e96 = asp;
    p = ((_e93 - vec2(0.5f)) * _e96);
    let _e99 = uniforms.horizontal;
    if (_e99 != 0i) {
        let _e101 = p;
        p = _e101.yx;
    }
    let _e104 = uniforms.stretch;
    let _e105 = q;
    Sy = (1f + (_e104 * _e105));
    let _e109 = p[1u];
    let _e110 = Sy;
    let _e112 = uniforms.horizontal;
    if (_e112 != 0i) {
        let _e115 = uniforms.ratio;
        local = _e115;
    } else {
        local = 1f;
    }
    let _e116 = local;
    ys = clamp((_e109 / (_e110 * _e116)), -0.5f, 0.5f);
    let _e121 = uniforms.horizontal;
    if (_e121 != 0i) {
        local_1 = 1f;
    } else {
        let _e124 = uniforms.ratio;
        local_1 = _e124;
    }
    let _e125 = local_1;
    hw = (0.5f * _e125);
    let _e128 = uniforms.neck;
    let _e130 = q;
    let _e132 = ys;
    let _e134 = ys;
    wf = (1f - (((0.7f * _e128) * _e130) * (1f - ((4f * _e132) * _e134))));
    let _e139 = hw;
    let _e140 = wf;
    let _e143 = p[0u];
    let _e146 = q;
    side = (((_e139 * _e140) - abs(_e143)) / ((0.003f * min(1f, (200f * _e146))) + 0.0000001f));
    let _e152 = wf;
    let _e154 = p[0u];
    p[0u] = (_e154 / _e152);
    let _e158 = uniforms.size;
    a = (0.5f * _e158);
    let _e161 = uniforms.size;
    let _e163 = Sy;
    b = ((0.22f * _e161) * _e163);
    let _e166 = p[1u];
    let _e167 = b;
    j = floor(((_e166 / _e167) + 0.5f));
    let _e171 = j;
    let _e176 = a;
    xo = ((_e171 - (floor((_e171 / 2f)) * 2f)) * _e176);
    let _e179 = p[0u];
    let _e180 = xo;
    let _e182 = a;
    i = floor((((_e179 - _e180) / (2f * _e182)) + 0.5f));
    let _e187 = i;
    let _e189 = a;
    let _e191 = xo;
    let _e193 = j;
    let _e194 = b;
    c = vec2<f32>((((_e187 * 2f) * _e189) + _e191), (_e193 * _e194));
    let _e197 = p;
    let _e198 = c;
    d = (_e197 - _e198);
    let _e200 = p;
    let _e202 = c[0u];
    let _e204 = p[0u];
    let _e206 = c[0u];
    if (_e204 > _e206) {
        let _e208 = a;
        local_2 = _e208;
    } else {
        let _e209 = a;
        local_2 = -(_e209);
    }
    let _e211 = local_2;
    let _e214 = c[1u];
    let _e216 = p[1u];
    let _e218 = c[1u];
    if (_e216 > _e218) {
        let _e220 = b;
        local_3 = _e220;
    } else {
        let _e221 = b;
        local_3 = -(_e221);
    }
    let _e223 = local_3;
    d2_ = (_e200 - vec2<f32>((_e202 + _e211), (_e214 + _e223)));
    let _e228 = d2_[0u];
    let _e230 = a;
    let _e233 = d2_[1u];
    let _e235 = b;
    let _e239 = d[0u];
    let _e241 = a;
    let _e244 = d[1u];
    let _e246 = b;
    if (((abs(_e228) / _e230) + (abs(_e233) / _e235)) < ((abs(_e239) / _e241) + (abs(_e244) / _e246))) {
        let _e250 = d2_;
        d = _e250;
    }
    let _e251 = q;
    grow = (1f + (0.12f * _e251));
    let _e254 = a;
    let _e255 = q;
    let _e258 = grow;
    A = max(((_e254 * mix(0.72f, 1f, _e255)) * _e258), 0.0001f);
    let _e261 = b;
    let _e262 = q;
    let _e265 = grow;
    H = max(((_e261 * sqrt(_e262)) * _e265), 0.00001f);
    let _e269 = d[0u];
    let _e271 = A;
    let _e274 = d[1u];
    let _e276 = H;
    f = (((abs(_e269) / _e271) + (abs(_e274) / _e276)) - 1f);
    let _e280 = f;
    let _e281 = A;
    let _e282 = A;
    let _e285 = H;
    let _e286 = H;
    dist = (_e280 / sqrt(((1f / (_e281 * _e282)) + (1f / (_e285 * _e286)))));
    e = 0.004f;
    let _e292 = e;
    let _e293 = e;
    let _e294 = q;
    let _e296 = q;
    let _e298 = q;
    let _e300 = q;
    let _e302 = dist;
    let _e305 = side;
    hole = max(smoothstep(0f, _e292, (((((_e293 * _e294) * _e296) * _e298) * _e300) - _e302)), clamp((0.5f - _e305), 0f, 1f));
    img = vec4<f32>(0f, 0f, 0f, 0f);
    let _e309 = hole;
    if (_e309 < 1f) {
        let _e312 = p[0u];
        let _e314 = p[1u];
        let _e315 = Sy;
        sp = vec2<f32>(_e312, (_e314 / _e315));
        let _e319 = uniforms.horizontal;
        if (_e319 != 0i) {
            let _e321 = sp;
            sp = _e321.yx;
        }
        let _e323 = sp;
        let _e324 = asp;
        param_1 = clamp(((_e323 / _e324) + vec2(0.5f)), vec2(0f), vec2(1f));
        let _e331 = getFromColor((&param_1));
        img = _e331;
        let _e333 = d[0u];
        let _e335 = d[1u];
        let _e337 = a;
        let _e339 = b;
        facet = clamp(((_e333 * _e335) / (((0.25f * _e337) * _e339) + 0.000001f)), -1f, 1f);
        let _e344 = dist;
        let _e345 = b;
        rim = clamp((1f - (_e344 / ((0.25f * _e345) + 0.00001f))), 0f, 1f);
        let _e352 = uniforms.shading;
        let _e353 = q;
        let _e355 = facet;
        let _e357 = rim;
        let _e362 = img;
        let _e364 = (_e362.xyz * (1f + ((_e352 * _e353) * ((0.35f * _e355) - (0.25f * _e357)))));
        img[0u] = _e364.x;
        img[1u] = _e364.y;
        img[2u] = _e364.z;
        let _e371 = hole;
        if (_e371 <= 0f) {
            let _e373 = img;
            return _e373;
        }
    }
    let _e374 = (*uv_2);
    param_2 = _e374;
    let _e375 = getToColor((&param_2));
    bg = _e375;
    let _e376 = b;
    let _e378 = e;
    let _e380 = dist;
    let _e384 = side;
    sh = ((1f - smoothstep(0f, ((0.25f * _e376) + _e378), -(_e380))) * clamp((0.5f + _e384), 0f, 1f));
    let _e389 = uniforms.shading;
    let _e391 = sh;
    let _e393 = q;
    let _e397 = bg;
    let _e399 = (_e397.xyz * (1f - (((0.45f * _e389) * _e391) * (1f - _e393))));
    bg[0u] = _e399.x;
    bg[1u] = _e399.y;
    bg[2u] = _e399.z;
    let _e406 = img;
    let _e407 = bg;
    let _e408 = hole;
    return mix(_e406, _e407, vec4(_e408));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.size = params.size;
    uniforms.stretch = params.stretch;
    uniforms.shading = params.shading;
    uniforms.neck = params.neck;
    uniforms.horizontal = select(0i, 1i, params.horizontal >= 0.5);
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
