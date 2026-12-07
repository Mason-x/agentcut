// Adapted from gl-transitions@3.7.0 (Gape)
struct Params {
    center_x: f32,
    center_y: f32,
    slit: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    center: vec2<f32>,
    slit: f32,
}

var<private> uniforms: GlUniforms;


fn getToColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn rim(p: ptr<function, vec2<f32>>, A: ptr<function, vec2<f32>>) -> f32 {
    var q: vec2<f32>;
    var r: f32;
    var n: vec2<f32>;
    var local: vec2<f32>;

    let _e49 = (*p);
    let _e50 = (*A);
    q = (_e49 / _e50);
    let _e52 = q;
    r = length(_e52);
    let _e54 = r;
    if (_e54 > 0f) {
        let _e56 = q;
        let _e57 = r;
        local = (_e56 / vec2(_e57));
    } else {
        local = vec2<f32>(1f, 0f);
    }
    let _e60 = local;
    n = _e60;
    let _e61 = r;
    let _e63 = n;
    let _e64 = (*A);
    return ((_e61 - 1f) / length((_e63 / _e64)));
}

fn getFromColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var t: f32;
    var c: vec2<f32>;
    var p_1: vec2<f32>;
    var open: f32;
    var reach: f32;
    var ay: f32;
    var ax: f32;
    var A_1: vec2<f32>;
    var tall: bool;
    var pp: vec2<f32>;
    var local_1: vec2<f32>;
    var M: f32;
    var m: f32;
    var F2_: f32;
    var sq: f32;
    var D: f32;
    var b2_: f32;
    var local_2: f32;
    var b: f32;
    var a: f32;
    var k: f32;
    var b02_: f32;
    var pp0_: vec2<f32>;
    var from_: vec4<f32>;
    var local_3: vec2<f32>;
    var param: vec2<f32>;
    var edge: f32;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var grown: f32;
    var cover: f32;
    var lip: f32;
    var up: f32;
    var to: vec4<f32>;
    var param_3: vec2<f32>;
    var depth: f32;
    var param_4: vec2<f32>;
    var param_5: vec2<f32>;
    var big: f32;

    let _e84 = uniforms.progress;
    t = _e84;
    let _e86 = uniforms.center;
    let _e90 = uniforms.ratio;
    c = ((_e86 - vec2(0.5f)) * vec2<f32>(_e90, 1f));
    let _e93 = (*uv_2);
    let _e97 = uniforms.ratio;
    let _e100 = c;
    p_1 = (((_e93 - vec2(0.5f)) * vec2<f32>(_e97, 1f)) - _e100);
    let _e102 = t;
    open = smoothstep(0.03f, 0.55f, _e102);
    let _e105 = uniforms.ratio;
    let _e108 = c[0u];
    let _e113 = c[1u];
    reach = (1.04f * length(vec2<f32>((((0.5f * _e105) + abs(_e108)) / 1.8f), (0.5f + abs(_e113)))));
    let _e120 = uniforms.slit;
    let _e122 = t;
    let _e125 = reach;
    let _e126 = t;
    ay = (mix(((0.5f * _e120) * smoothstep(0f, 0.12f, _e122)), _e125, pow(_e126, 2.2f)) + 0.0001f);
    let _e130 = ay;
    let _e131 = open;
    ax = (_e130 * mix(0.04f, 1.8f, _e131));
    let _e134 = ax;
    let _e135 = ay;
    A_1 = vec2<f32>(_e134, _e135);
    let _e137 = ay;
    let _e138 = ax;
    tall = (_e137 > _e138);
    let _e140 = tall;
    if _e140 {
        let _e141 = p_1;
        local_1 = _e141.yx;
    } else {
        let _e143 = p_1;
        local_1 = _e143;
    }
    let _e144 = local_1;
    pp = _e144;
    let _e145 = ax;
    let _e146 = ay;
    M = max(_e145, _e146);
    let _e148 = ax;
    let _e149 = ay;
    m = min(_e148, _e149);
    let _e151 = M;
    let _e152 = M;
    let _e154 = m;
    let _e155 = m;
    F2_ = ((_e151 * _e152) - (_e154 * _e155));
    let _e158 = pp;
    let _e159 = pp;
    let _e161 = F2_;
    sq = (dot(_e158, _e159) - _e161);
    let _e163 = sq;
    let _e164 = sq;
    let _e167 = pp[1u];
    let _e170 = pp[1u];
    let _e172 = F2_;
    D = sqrt(((_e163 * _e164) + (((4f * _e167) * _e170) * _e172)));
    let _e176 = sq;
    if (_e176 >= 0f) {
        let _e178 = sq;
        let _e179 = D;
        local_2 = (0.5f * (_e178 + _e179));
    } else {
        let _e183 = pp[1u];
        let _e186 = pp[1u];
        let _e188 = F2_;
        let _e190 = D;
        let _e191 = sq;
        local_2 = ((((2f * _e183) * _e186) * _e188) / max((_e190 - _e191), 0.00000001f));
    }
    let _e195 = local_2;
    b2_ = _e195;
    let _e196 = b2_;
    b = sqrt(_e196);
    let _e198 = b2_;
    let _e199 = F2_;
    a = sqrt((_e198 + _e199));
    let _e202 = a;
    let _e203 = b;
    let _e205 = M;
    let _e206 = m;
    k = max(((_e202 * _e203) - (_e205 * _e206)), 0f);
    let _e210 = k;
    let _e212 = k;
    let _e214 = F2_;
    let _e215 = F2_;
    let _e216 = F2_;
    let _e218 = k;
    let _e220 = k;
    b02_ = (((2f * _e210) * _e212) / max((_e214 + sqrt(((_e215 * _e216) + ((4f * _e218) * _e220)))), 0.00000001f));
    let _e227 = pp;
    let _e228 = b02_;
    let _e229 = F2_;
    let _e232 = a;
    let _e235 = b02_;
    let _e237 = b;
    pp0_ = (_e227 * vec2<f32>((sqrt((_e228 + _e229)) / max(_e232, 0.000001f)), (sqrt(_e235) / max(_e237, 0.000001f))));
    let _e242 = tall;
    if _e242 {
        let _e243 = pp0_;
        local_3 = _e243.yx;
    } else {
        let _e245 = pp0_;
        local_3 = _e245;
    }
    let _e246 = local_3;
    let _e247 = c;
    let _e250 = uniforms.ratio;
    param = (((_e246 + _e247) / vec2<f32>(_e250, 1f)) + vec2(0.5f));
    let _e255 = getFromColor((&param));
    from_ = _e255;
    let _e256 = p_1;
    param_1 = _e256;
    let _e257 = A_1;
    param_2 = _e257;
    let _e258 = rim((&param_1), (&param_2));
    edge = _e258;
    let _e259 = ax;
    grown = smoothstep(0f, 0.02f, _e259);
    let _e261 = grown;
    let _e264 = edge;
    let _e266 = t;
    cover = max(smoothstep(0f, ((0.003f * _e261) + 0.000001f), _e264), (1f - smoothstep(0f, 0.01f, _e266)));
    let _e270 = grown;
    let _e271 = edge;
    lip = (_e270 * exp((-(max(_e271, 0f)) / 0.006f)));
    let _e277 = p_1;
    let _e278 = A_1;
    up = normalize(((_e277 / _e278) + vec2<f32>(0f, 0.000001f))).y;
    let _e283 = lip;
    let _e285 = up;
    let _e289 = from_;
    let _e291 = (_e289.xyz * (1f - ((0.3f * _e283) * smoothstep(-0.2f, 0.6f, _e285))));
    from_[0u] = _e291.x;
    from_[1u] = _e291.y;
    from_[2u] = _e291.z;
    let _e298 = lip;
    let _e301 = from_[3u];
    let _e303 = from_;
    let _e308 = up;
    let _e312 = from_;
    let _e314 = (_e312.xyz + (((vec3(1f) - _e303.xyz) * ((0.18f * _e298) * _e301)) * smoothstep(0f, 0.6f, -(_e308))));
    from_[0u] = _e314.x;
    from_[1u] = _e314.y;
    from_[2u] = _e314.z;
    let _e321 = grown;
    let _e323 = edge;
    let _e329 = up;
    let _e333 = from_;
    let _e335 = (_e333.xyz * (1f - (((0.12f * _e321) * exp((-(max(_e323, 0f)) / 0.05f))) * smoothstep(0f, 0.5f, _e329))));
    from_[0u] = _e335.x;
    from_[1u] = _e335.y;
    from_[2u] = _e335.z;
    let _e342 = (*uv_2);
    param_3 = _e342;
    let _e343 = getToColor((&param_3));
    to = _e343;
    let _e344 = p_1;
    param_4 = (_e344 - vec2<f32>(0.006f, -0.01f));
    let _e346 = A_1;
    param_5 = _e346;
    let _e347 = rim((&param_4), (&param_5));
    depth = -(_e347);
    let _e349 = ax;
    let _e350 = ay;
    big = smoothstep(0.02f, 0.15f, min(_e349, _e350));
    let _e353 = big;
    let _e355 = t;
    let _e358 = depth;
    let _e363 = to;
    let _e365 = (_e363.xyz * (1f - (((0.3f * _e353) * (1f - _e355)) * (1f - smoothstep(0f, 0.03f, _e358)))));
    to[0u] = _e365.x;
    to[1u] = _e365.y;
    to[2u] = _e365.z;
    let _e372 = to;
    let _e373 = from_;
    let _e374 = cover;
    return mix(_e372, _e373, vec4(_e374));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.center = vec2<f32>(params.center_x, params.center_y);
    uniforms.slit = params.slit;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
