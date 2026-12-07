// Adapted from gl-transitions@3.7.0 (Captcha)
struct Params {
    tiles: f32,
    span: f32,
    gutter: vec4<f32>,
    badge: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    tiles: f32,
    span: f32,
    gutter: vec4<f32>,
    badge: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn segment(p: ptr<function, vec2<f32>>, a: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>) -> f32 {
    var pa: vec2<f32>;
    var ba: vec2<f32>;

    let _e56 = (*p);
    let _e57 = (*a);
    pa = (_e56 - _e57);
    let _e59 = (*b);
    let _e60 = (*a);
    ba = (_e59 - _e60);
    let _e62 = pa;
    let _e63 = ba;
    let _e64 = pa;
    let _e65 = ba;
    let _e67 = ba;
    let _e68 = ba;
    return length((_e62 - (_e63 * clamp((dot(_e64, _e65) / dot(_e67, _e68)), 0f, 1f))));
}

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
    var portrait: bool;
    var st: vec2<f32>;
    var local: vec2<f32>;
    var aspect: f32;
    var rows: f32;
    var grid: vec2<f32>;
    var cell: vec2<f32>;
    var shape: vec2<f32>;
    var q: vec2<f32>;
    var halfSize: vec2<f32>;
    var px: f32;
    var gap: f32;
    var rank: f32;
    var t0_: f32;
    var u: f32;
    var dip: f32;
    var scale: f32;
    var wash: f32;
    var lq: vec2<f32>;
    var tuv: vec2<f32>;
    var img: vec4<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var d: vec2<f32>;
    var inside: f32;
    var col: vec4<f32>;
    var pop: f32;
    var corner: vec2<f32>;
    var bq: vec2<f32>;
    var r: f32;
    var disc: f32;
    var ta: vec2<f32>;
    var tb: vec2<f32>;
    var tc: vec2<f32>;
    var tick: f32;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<f32>;
    var param_5: vec2<f32>;
    var param_6: vec2<f32>;
    var param_7: vec2<f32>;
    var mark: f32;

    let _e95 = uniforms.ratio;
    portrait = (_e95 < 1f);
    let _e97 = portrait;
    if _e97 {
        let _e98 = (*uv_2);
        local = _e98.yx;
    } else {
        let _e100 = (*uv_2);
        local = _e100;
    }
    let _e101 = local;
    st = _e101;
    let _e103 = uniforms.ratio;
    let _e105 = uniforms.ratio;
    aspect = max(_e103, (1f / _e105));
    let _e109 = uniforms.tiles;
    rows = max(floor((_e109 + 0.5f)), 1f);
    let _e113 = rows;
    let _e114 = aspect;
    let _e118 = rows;
    grid = vec2<f32>(floor(((_e113 * _e114) + 0.5f)), _e118);
    let _e120 = st;
    let _e121 = grid;
    let _e124 = grid;
    cell = min(floor((_e120 * _e121)), (_e124 - vec2(1f)));
    let _e128 = aspect;
    let _e130 = grid[1u];
    let _e133 = grid[0u];
    shape = vec2<f32>(((_e128 * _e130) / _e133), 1f);
    let _e136 = st;
    let _e137 = grid;
    let _e139 = cell;
    let _e143 = shape;
    q = ((((_e136 * _e137) - _e139) - vec2(0.5f)) * _e143);
    let _e145 = shape;
    halfSize = (_e145 * 0.5f);
    let _e148 = grid[1u];
    px = (_e148 / 500f);
    let _e151 = uniforms.progress;
    let _e155 = uniforms.progress;
    gap = ((0.04f * smoothstep(0f, 0.08f, _e151)) * (1f - smoothstep(0.92f, 1f, _e155)));
    let _e160 = cell[1u];
    let _e162 = grid[0u];
    let _e165 = cell[0u];
    rank = fract((((_e160 * _e162) + _e165) * 0.618034f));
    let _e170 = uniforms.span;
    let _e172 = rank;
    t0_ = (0.02f + ((0.96f - _e170) * _e172));
    let _e176 = uniforms.progress;
    let _e177 = t0_;
    let _e180 = uniforms.span;
    u = clamp(((_e176 - _e177) / _e180), 0f, 1f);
    let _e183 = u;
    dip = sin((3.1415927f * smoothstep(0f, 1f, _e183)));
    let _e187 = dip;
    let _e190 = gap;
    scale = ((1f - (0.2f * _e187)) - _e190);
    let _e192 = u;
    let _e195 = u;
    wash = ((0.7f * smoothstep(0.25f, 0.5f, _e192)) * (1f - smoothstep(0.5f, 0.8f, _e195)));
    let _e199 = q;
    let _e200 = scale;
    lq = (_e199 / vec2(_e200));
    let _e203 = cell;
    let _e206 = lq;
    let _e207 = shape;
    let _e213 = grid;
    tuv = (((_e203 + vec2(0.5f)) + clamp((_e206 / _e207), vec2(-0.5f), vec2(0.5f))) / _e213);
    let _e215 = portrait;
    if _e215 {
        let _e216 = tuv;
        tuv = _e216.yx;
    }
    let _e218 = tuv;
    param = _e218;
    let _e219 = getFromColor((&param));
    let _e220 = tuv;
    param_1 = _e220;
    let _e221 = getToColor((&param_1));
    let _e222 = u;
    img = mix(_e219, _e221, vec4(smoothstep(0.38f, 0.62f, _e222)));
    let _e226 = lq;
    let _e228 = halfSize;
    d = (abs(_e226) - _e228);
    let _e230 = px;
    let _e233 = d[0u];
    let _e235 = d[1u];
    let _e237 = scale;
    inside = (1f - smoothstep(0f, (2f * _e230), (max(_e233, _e235) * _e237)));
    let _e242 = uniforms.gutter;
    let _e243 = img;
    let _e245 = uniforms.gutter;
    let _e246 = wash;
    let _e249 = inside;
    col = mix(_e242, mix(_e243, _e245, vec4(_e246)), vec4(_e249));
    let _e252 = u;
    let _e254 = u;
    pop = (smoothstep(0.03f, 0.2f, _e252) * (1f - smoothstep(0.38f, 0.5f, _e254)));
    let _e258 = portrait;
    corner = select(vec2<f32>(-1f, 1f), vec2<f32>(1f, -1f), vec2(_e258));
    let _e261 = q;
    let _e262 = corner;
    let _e263 = halfSize;
    let _e264 = scale;
    bq = (_e261 - (_e262 * ((_e263 * _e264) - vec2(0.1f))));
    let _e270 = portrait;
    if _e270 {
        let _e271 = bq;
        bq = _e271.yx;
    }
    let _e273 = pop;
    let _e276 = pop;
    r = (0.085f * ((0.6f + (0.4f * _e273)) + (0.15f * sin((3.1415927f * _e276)))));
    let _e282 = r;
    let _e283 = px;
    let _e285 = r;
    let _e286 = px;
    let _e288 = bq;
    let _e292 = pop;
    disc = ((1f - smoothstep((_e282 - _e283), (_e285 + _e286), length(_e288))) * _e292);
    let _e294 = r;
    ta = (vec2<f32>(-0.45f, 0f) * _e294);
    let _e296 = r;
    tb = (vec2<f32>(-0.12f, -0.35f) * _e296);
    let _e298 = r;
    tc = (vec2<f32>(0.48f, 0.32f) * _e298);
    let _e300 = bq;
    param_2 = _e300;
    let _e301 = ta;
    param_3 = _e301;
    let _e302 = tb;
    param_4 = _e302;
    let _e303 = segment((&param_2), (&param_3), (&param_4));
    let _e304 = bq;
    param_5 = _e304;
    let _e305 = tb;
    param_6 = _e305;
    let _e306 = tc;
    param_7 = _e306;
    let _e307 = segment((&param_5), (&param_6), (&param_7));
    tick = min(_e303, _e307);
    let _e309 = r;
    let _e311 = px;
    let _e313 = r;
    let _e315 = px;
    let _e317 = tick;
    mark = (1f - smoothstep(((0.11f * _e309) - _e311), ((0.11f * _e313) + _e315), _e317));
    let _e320 = col;
    let _e322 = uniforms.badge;
    let _e324 = uniforms.gutter;
    let _e325 = mark;
    let _e328 = disc;
    return mix(_e320, mix(_e322, _e324, vec4(_e325)), vec4(_e328));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.tiles = params.tiles;
    uniforms.span = params.span;
    uniforms.gutter = params.gutter;
    uniforms.badge = params.badge;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
