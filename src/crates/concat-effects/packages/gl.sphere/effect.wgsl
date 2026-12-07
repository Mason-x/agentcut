// Adapted from gl-transitions@3.7.0 (Sphere)
struct Params {
    direction_x: f32,
    direction_y: f32,
    size: f32,
    shading: f32,
    shadow: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    direction: vec2<f32>,
    size: f32,
    shading: f32,
    shadow: f32,
}

var<private> uniforms: GlUniforms;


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

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var b: vec4<f32>;
    var param: vec2<f32>;
    var dir: vec2<f32>;
    var local: vec2<f32>;
    var side: vec2<f32>;
    var p: vec2<f32>;
    var shorter: f32;
    var r0_: f32;
    var w: f32;
    var away: f32;
    var wrapped: f32;
    var radius: f32;
    var tight: f32;
    var paper: f32;
    var e: f32;
    var full: f32;
    var travel: f32;
    var center: vec2<f32>;
    var angle: f32;
    var d: vec2<f32>;
    var r: f32;
    var sd: vec2<f32>;
    var sh: f32;
    var bg: vec4<f32>;
    var ball: vec4<f32>;
    var cover: f32;
    var nd: vec2<f32>;
    var n: vec3<f32>;
    var u: f32;
    var s: f32;
    var cu: f32;
    var su: f32;
    var q: vec3<f32>;
    var lq: f32;
    var arc: f32;
    var img: vec2<f32>;
    var local_1: vec2<f32>;
    var iuv: vec2<f32>;
    var edge: vec2<f32>;
    var inside: f32;
    var c: vec4<f32>;
    var param_1: vec2<f32>;
    var diff: f32;
    var spec: f32;
    var k: f32;
    var lit: vec3<f32>;
    var c_1: vec4<f32>;
    var local_2: vec4<f32>;

    let _e98 = (*uv_2);
    param = _e98;
    let _e99 = getToColor((&param));
    b = _e99;
    let _e101 = uniforms.direction;
    if (length(_e101) > 0f) {
        let _e105 = uniforms.direction;
        local = normalize(_e105);
    } else {
        local = vec2<f32>(1f, 0f);
    }
    let _e107 = local;
    dir = _e107;
    let _e109 = dir[1u];
    let _e112 = dir[0u];
    side = vec2<f32>(-(_e109), _e112);
    let _e114 = (*uv_2);
    let _e118 = uniforms.ratio;
    p = ((_e114 - vec2(0.5f)) * vec2<f32>(_e118, 1f));
    let _e122 = uniforms.ratio;
    shorter = min(_e122, 1f);
    let _e125 = uniforms.size;
    let _e127 = shorter;
    r0_ = (clamp(_e125, 0.1f, 0.5f) * _e127);
    let _e130 = uniforms.progress;
    w = clamp((_e130 / 0.45f), 0f, 1f);
    let _e133 = w;
    let _e135 = w;
    w = (1f - ((1f - _e133) * (1f - _e135)));
    let _e140 = uniforms.progress;
    away = smoothstep(0.3f, 1f, _e140);
    let _e142 = away;
    let _e143 = away;
    away = (_e143 * _e142);
    let _e145 = r0_;
    let _e146 = w;
    wrapped = (_e145 / max(_e146, 0.0001f));
    let _e149 = wrapped;
    let _e150 = away;
    radius = (_e149 * mix(1f, 0.5f, _e150));
    let _e153 = shorter;
    let _e155 = r0_;
    let _e159 = w;
    let _e160 = w;
    tight = mix(1f, min(1f, ((0.48f * _e153) / (3.1415927f * _e155))), (_e159 * _e160));
    let _e163 = radius;
    let _e164 = tight;
    paper = (_e163 * _e164);
    let _e167 = dir[0u];
    let _e170 = uniforms.ratio;
    let _e173 = dir[1u];
    e = (0.5f * ((abs(_e167) * _e170) + abs(_e173)));
    let _e177 = e;
    let _e178 = r0_;
    full = ((_e177 + (1.1f * _e178)) + 0.003f);
    let _e182 = away;
    let _e183 = full;
    travel = (_e182 * _e183);
    let _e185 = dir;
    let _e186 = travel;
    center = (_e185 * _e186);
    let _e188 = full;
    let _e190 = away;
    let _e195 = wrapped;
    angle = (((-2f * _e188) * log((1f - (0.5f * _e190)))) / _e195);
    let _e197 = p;
    let _e198 = center;
    d = (_e197 - _e198);
    let _e200 = d;
    r = length(_e200);
    let _e202 = d;
    let _e203 = radius;
    let _e205 = w;
    sd = (_e202 - ((vec2<f32>(0.25f, -0.3f) * _e203) * _e205));
    let _e209 = uniforms.shadow;
    let _e210 = w;
    let _e212 = radius;
    let _e214 = radius;
    let _e216 = sd;
    sh = ((_e209 * _e210) * (1f - smoothstep((0.6f * _e212), (1.4f * _e214), length(_e216))));
    let _e221 = b;
    let _e224 = b[3u];
    let _e226 = sh;
    let _e228 = ((_e221.xyz * _e224) * (1f - _e226));
    let _e230 = b[3u];
    bg = vec4<f32>(_e228.x, _e228.y, _e228.z, _e230);
    ball = vec4<f32>(0f, 0f, 0f, 0f);
    let _e235 = radius;
    let _e237 = radius;
    let _e239 = r;
    cover = (1f - smoothstep((_e235 - 0.0015f), (_e237 + 0.0015f), _e239));
    let _e242 = cover;
    if (_e242 > 0f) {
        let _e244 = d;
        let _e245 = radius;
        nd = (_e244 / vec2(_e245));
        let _e248 = nd;
        let _e249 = nd;
        let _e250 = nd;
        n = vec3<f32>(_e248.x, _e248.y, sqrt(max((1f - dot(_e249, _e250)), 0f)));
        let _e258 = n;
        let _e260 = dir;
        u = dot(_e258.xy, _e260);
        let _e262 = n;
        let _e264 = side;
        s = dot(_e262.xy, _e264);
        let _e266 = angle;
        cu = cos(_e266);
        let _e268 = angle;
        su = sin(_e268);
        let _e270 = u;
        let _e271 = cu;
        let _e274 = n[2u];
        let _e275 = su;
        let _e278 = s;
        let _e279 = u;
        let _e280 = su;
        let _e283 = n[2u];
        let _e284 = cu;
        q = vec3<f32>(((_e270 * _e271) - (_e274 * _e275)), _e278, ((_e279 * _e280) + (_e283 * _e284)));
        let _e288 = q;
        lq = length(_e288.xy);
        let _e291 = lq;
        let _e293 = q[2u];
        let _e295 = paper;
        arc = (atan2(_e291, _e293) * _e295);
        let _e297 = lq;
        if (_e297 > 0f) {
            let _e300 = q[0u];
            let _e301 = dir;
            let _e304 = q[1u];
            let _e305 = side;
            let _e308 = lq;
            let _e311 = arc;
            local_1 = ((((_e301 * _e300) + (_e305 * _e304)) / vec2(_e308)) * _e311);
        } else {
            local_1 = vec2<f32>(0f, 0f);
        }
        let _e313 = local_1;
        img = _e313;
        let _e314 = img;
        let _e316 = uniforms.ratio;
        iuv = ((_e314 / vec2<f32>(_e316, 1f)) + vec2(0.5f));
        let _e321 = iuv;
        let _e322 = iuv;
        let _e327 = uniforms.ratio;
        edge = (min(_e321, (vec2(1f) - _e322)) * vec2<f32>(_e327, 1f));
        let _e330 = cover;
        let _e332 = edge[0u];
        let _e334 = edge[1u];
        inside = (_e330 * smoothstep(-0.0015f, 0.0015f, min(_e332, _e334)));
        let _e338 = inside;
        if (_e338 > 0f) {
            let _e340 = iuv;
            param_1 = clamp(_e340, vec2(0f), vec2(1f));
            let _e344 = getFromColor((&param_1));
            c = _e344;
            let _e345 = n;
            diff = max(dot(_e345, vec3<f32>(-0.39404207f, 0.4728505f, 0.78808415f)), 0f);
            let _e348 = n;
            spec = pow(max(reflect(vec3<f32>(0.39404207f, -0.4728505f, -0.78808415f), _e348).z, 0f), 24f);
            let _e354 = uniforms.shading;
            let _e355 = w;
            k = (_e354 * _e355);
            let _e357 = c;
            let _e359 = diff;
            let _e362 = k;
            let _e365 = k;
            let _e367 = spec;
            lit = ((_e357.xyz * mix(1f, (0.25f + (0.85f * _e359)), _e362)) + vec3(((0.35f * _e365) * _e367)));
            let _e371 = lit;
            let _e376 = c[3u];
            let _e377 = (clamp(_e371, vec3(0f), vec3(1f)) * _e376);
            let _e379 = c[3u];
            let _e384 = inside;
            ball = (vec4<f32>(_e377.x, _e377.y, _e377.z, _e379) * _e384);
        }
    }
    let _e386 = ball;
    let _e387 = bg;
    let _e389 = ball[3u];
    c_1 = (_e386 + (_e387 * (1f - _e389)));
    let _e394 = c_1[3u];
    if (_e394 > 0f) {
        let _e396 = c_1;
        let _e399 = c_1[3u];
        let _e401 = (_e396.xyz / vec3(_e399));
        let _e403 = c_1[3u];
        local_2 = vec4<f32>(_e401.x, _e401.y, _e401.z, _e403);
    } else {
        local_2 = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e408 = local_2;
    return _e408;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.direction = vec2<f32>(params.direction_x, params.direction_y);
    uniforms.size = params.size;
    uniforms.shading = params.shading;
    uniforms.shadow = params.shadow;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
