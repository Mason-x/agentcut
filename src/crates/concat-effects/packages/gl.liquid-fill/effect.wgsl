// Adapted from gl-transitions@3.7.0 (LiquidFill)
struct Params {
    direction_x: f32,
    direction_y: f32,
    amplitude: f32,
    waves: f32,
    highlight: vec4<f32>,
    refraction: f32,
    bubbles: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    direction: vec2<f32>,
    amplitude: f32,
    waves: f32,
    highlight: vec4<f32>,
    refraction: f32,
    bubbles: f32,
}

var<private> uniforms: GlUniforms;


fn gl_hash(p: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e68 = (*p);
    p3_ = fract((_e68.xyx * 0.1031f));
    let _e72 = p3_;
    let _e73 = p3_;
    let _e78 = p3_;
    p3_ = (_e78 + vec3(dot(_e72, (_e73.yzx + vec3(33.33f)))));
    let _e82 = p3_[0u];
    let _e84 = p3_[1u];
    let _e87 = p3_[2u];
    return fract(((_e82 + _e84) * _e87));
}

fn getToColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn surface(x: ptr<function, f32>, t: ptr<function, f32>) -> f32 {
    var k: f32;

    let _e70 = uniforms.waves;
    k = (3.1415927f * max(_e70, 0.01f));
    let _e73 = k;
    let _e74 = (*x);
    let _e79 = (*t);
    let _e83 = k;
    let _e85 = (*x);
    let _e87 = (*t);
    return (((0.6f * sin(((_e73 * _e74) + 1.5707964f))) * cos((8.168141f * _e79))) + (0.4f * sin(((((1.7f * _e83) * _e85) - (9f * _e87)) + 1.3f))));
}

fn getFromColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var a: vec4<f32>;
    var param: vec2<f32>;
    var dir: vec2<f32>;
    var local: vec2<f32>;
    var across: vec2<f32>;
    var p_1: vec2<f32>;
    var e: f32;
    var w: f32;
    var d: f32;
    var x_1: f32;
    var t_1: f32;
    var stir: f32;
    var amp: f32;
    var margin: f32;
    var mean: f32;
    var level: f32;
    var param_1: f32;
    var param_2: f32;
    var depth: f32;
    var m: f32;
    var bend: f32;
    var offset: vec2<f32>;
    var b: vec4<f32>;
    var param_3: vec2<f32>;
    var glow: f32;
    var rise: f32;
    var bq: vec2<f32>;
    var cell: vec2<f32>;
    var hs: f32;
    var param_4: vec2<f32>;
    var r: f32;
    var param_5: vec2<f32>;
    var px: f32;
    var c: vec2<f32>;
    var param_6: vec2<f32>;
    var param_7: vec2<f32>;
    var dist: f32;
    var rim: f32;
    var glint: f32;
    var line: f32;
    var light: f32;
    var c_1: vec4<f32>;
    var local_1: vec4<f32>;

    let _e110 = (*uv_2);
    param = _e110;
    let _e111 = getFromColor((&param));
    a = _e111;
    let _e113 = uniforms.direction;
    if (length(_e113) > 0f) {
        let _e117 = uniforms.direction;
        local = normalize(_e117);
    } else {
        local = vec2<f32>(0f, 1f);
    }
    let _e119 = local;
    dir = _e119;
    let _e121 = dir[1u];
    let _e124 = dir[0u];
    across = vec2<f32>(-(_e121), _e124);
    let _e126 = (*uv_2);
    let _e130 = uniforms.ratio;
    p_1 = ((_e126 - vec2(0.5f)) * vec2<f32>(_e130, 1f));
    let _e134 = dir[0u];
    let _e137 = uniforms.ratio;
    let _e140 = dir[1u];
    e = (0.5f * ((abs(_e134) * _e137) + abs(_e140)));
    let _e145 = dir[1u];
    let _e148 = uniforms.ratio;
    let _e151 = dir[0u];
    w = (0.5f * ((abs(_e145) * _e148) + abs(_e151)));
    let _e155 = p_1;
    let _e156 = dir;
    d = dot(_e155, _e156);
    let _e158 = p_1;
    let _e159 = across;
    x_1 = dot(_e158, _e159);
    let _e162 = uniforms.progress;
    t_1 = _e162;
    let _e163 = t_1;
    stir = sin((3.1415927f * _e163));
    let _e167 = uniforms.amplitude;
    let _e169 = stir;
    amp = (max(_e167, 0f) * (0.35f + (0.65f * _e169)));
    let _e174 = uniforms.amplitude;
    margin = ((max(_e174, 0f) + 0.012f) + 0.0015f);
    let _e178 = e;
    let _e180 = margin;
    let _e182 = e;
    let _e183 = margin;
    let _e185 = t_1;
    let _e186 = t_1;
    let _e187 = t_1;
    let _e189 = t_1;
    mean = mix((-(_e178) - _e180), (_e182 + _e183), mix(_e185, ((_e186 * _e187) * (3f - (2f * _e189))), 0.5f));
    let _e195 = mean;
    let _e196 = amp;
    let _e197 = x_1;
    let _e198 = w;
    param_1 = (_e197 / _e198);
    let _e200 = t_1;
    param_2 = _e200;
    let _e201 = surface((&param_1), (&param_2));
    level = (_e195 + (_e196 * _e201));
    let _e204 = level;
    let _e205 = d;
    depth = (_e204 - _e205);
    let _e207 = depth;
    m = smoothstep(-0.0015f, 0.0015f, _e207);
    let _e210 = uniforms.refraction;
    let _e211 = stir;
    let _e213 = depth;
    bend = ((_e210 * _e211) * exp((-(max(_e213, 0f)) / 0.06f)));
    let _e219 = bend;
    let _e220 = dir;
    let _e221 = x_1;
    let _e223 = t_1;
    let _e228 = across;
    let _e229 = x_1;
    let _e231 = t_1;
    offset = (((_e220 * sin(((18f * _e221) - (7f * _e223)))) + (_e228 * cos(((13f * _e229) + (5f * _e231))))) * _e219);
    let _e238 = (*uv_2);
    let _e239 = offset;
    let _e241 = uniforms.ratio;
    param_3 = clamp((_e238 + (_e239 / vec2<f32>(_e241, 1f))), vec2(0f), vec2(1f));
    let _e248 = getToColor((&param_3));
    b = _e248;
    glow = 0f;
    let _e249 = mean;
    let _e250 = t_1;
    rise = (_e249 + (0.5f * _e250));
    let _e253 = x_1;
    let _e254 = d;
    let _e255 = rise;
    bq = (vec2<f32>(_e253, (_e254 - _e255)) / vec2(0.08f));
    let _e260 = bq;
    cell = floor(_e260);
    let _e262 = cell;
    param_4 = (_e262 + vec2(7.1f));
    let _e265 = gl_hash((&param_4));
    hs = _e265;
    let _e266 = cell;
    param_5 = (_e266 + vec2(3.7f));
    let _e269 = gl_hash((&param_5));
    let _e272 = stir;
    r = ((0.12f + (0.18f * _e269)) * _e272);
    px = 0.01875f;
    let _e274 = hs;
    let _e276 = uniforms.bubbles;
    let _e279 = r;
    let _e280 = px;
    if ((_e274 < (_e276 * 0.6f)) && (_e279 > _e280)) {
        let _e283 = cell;
        let _e286 = r;
        let _e288 = px;
        let _e290 = cell;
        param_6 = (_e290 + vec2(1.3f));
        let _e293 = gl_hash((&param_6));
        let _e294 = cell;
        param_7 = (_e294 + vec2(9.4f));
        let _e297 = gl_hash((&param_7));
        c = ((_e283 + vec2(0.5f)) + (((vec2<f32>(_e293, _e297) * 2f) - vec2(1f)) * ((0.42f - _e286) - _e288)));
        let _e304 = t_1;
        let _e306 = hs;
        let _e312 = c[0u];
        c[0u] = (_e312 + (0.08f * sin(((6f * _e304) + (6.28f * _e306)))));
        let _e315 = bq;
        let _e316 = c;
        dist = length((_e315 - _e316));
        let _e319 = r;
        let _e321 = px;
        let _e323 = r;
        let _e325 = px;
        let _e327 = dist;
        let _e329 = r;
        let _e330 = px;
        let _e332 = r;
        let _e333 = px;
        let _e335 = dist;
        rim = (smoothstep(((0.7f * _e319) - _e321), ((0.7f * _e323) + _e325), _e327) * (1f - smoothstep((_e329 - _e330), (_e332 + _e333), _e335)));
        let _e339 = r;
        let _e341 = px;
        let _e343 = r;
        let _e345 = px;
        let _e347 = bq;
        let _e348 = c;
        let _e350 = r;
        glint = (1f - smoothstep(((0.25f * _e339) - _e341), ((0.25f * _e343) + _e345), length(((_e347 - _e348) - (vec2<f32>(-0.7f, 0.7f) * (0.45f * _e350))))));
        let _e357 = rim;
        let _e359 = glint;
        let _e361 = depth;
        let _e364 = stir;
        glow = ((max((_e357 * 0.6f), _e359) * smoothstep(0f, 0.05f, _e361)) * _e364);
    }
    let _e366 = depth;
    line = (1f - smoothstep(0.0045f, 0.0075f, abs((_e366 - 0.006f))));
    let _e371 = stir;
    let _e373 = depth;
    let _e379 = m;
    let _e381 = line;
    line = (_e381 + (((0.35f * _e371) * exp((-(max(_e373, 0f)) / 0.03f))) * _e379));
    let _e385 = uniforms.highlight[3u];
    let _e386 = line;
    let _e387 = glow;
    let _e391 = stir;
    light = ((_e385 * clamp(max(_e386, _e387), 0f, 1f)) * (0.4f + (0.6f * _e391)));
    let _e395 = b;
    let _e398 = uniforms.highlight;
    let _e400 = light;
    let _e402 = mix(_e395.xyz, _e398.xyz, vec3(_e400));
    b[0u] = _e402.x;
    b[1u] = _e402.y;
    b[2u] = _e402.z;
    let _e409 = a;
    let _e412 = a[3u];
    let _e413 = (_e409.xyz * _e412);
    let _e415 = a[3u];
    let _e420 = b;
    let _e423 = b[3u];
    let _e424 = (_e420.xyz * _e423);
    let _e426 = b[3u];
    let _e431 = m;
    c_1 = mix(vec4<f32>(_e413.x, _e413.y, _e413.z, _e415), vec4<f32>(_e424.x, _e424.y, _e424.z, _e426), vec4(_e431));
    let _e435 = c_1[3u];
    if (_e435 > 0f) {
        let _e437 = c_1;
        let _e440 = c_1[3u];
        let _e442 = (_e437.xyz / vec3(_e440));
        let _e444 = c_1[3u];
        local_1 = vec4<f32>(_e442.x, _e442.y, _e442.z, _e444);
    } else {
        local_1 = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e449 = local_1;
    return _e449;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.direction = vec2<f32>(params.direction_x, params.direction_y);
    uniforms.amplitude = params.amplitude;
    uniforms.waves = params.waves;
    uniforms.highlight = params.highlight;
    uniforms.refraction = params.refraction;
    uniforms.bubbles = params.bubbles;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
