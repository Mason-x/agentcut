// Adapted from gl-transitions@3.7.0 (FullHouse)
struct Params {
    flash: f32,
    grid_color: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    flash: f32,
    gridColor: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn pulse(t: ptr<function, f32>) -> f32 {
    var x: f32;
    var local: f32;

    let _e66 = uniforms.progress;
    let _e67 = (*t);
    x = ((_e66 - _e67) / 0.13f);
    let _e70 = x;
    let _e72 = x;
    if ((_e70 > 0f) && (_e72 < 1f)) {
        let _e75 = x;
        let _e77 = x;
        let _e80 = x;
        local = (((1f - _e75) * (1f - _e77)) * smoothstep(0f, 0.15f, _e80));
    } else {
        local = 0f;
    }
    let _e83 = local;
    return _e83;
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

fn gl_hash(p: ptr<function, vec2<f32>>) -> f32 {
    var q: vec3<f32>;

    let _e64 = (*p);
    q = fract((_e64.xyx * 0.1031f));
    let _e68 = q;
    let _e69 = q;
    let _e74 = q;
    q = (_e74 + vec3(dot(_e68, (_e69.yzx + vec3(33.33f)))));
    let _e78 = q[0u];
    let _e80 = q[1u];
    let _e83 = q[2u];
    return fract(((_e78 + _e80) * _e83));
}

fn boxRank(b: ptr<function, vec2<f32>>) -> f32 {
    var i: f32;
    var lo: vec4<f32>;
    var hi: vec4<f32>;
    var v: vec4<f32>;

    let _e68 = (*b)[0u];
    let _e70 = (*b)[1u];
    i = (_e68 + (3f * _e70));
    lo = vec4<f32>(4f, 0f, 7f, 2f);
    hi = vec4<f32>(8f, 1f, 5f, 3f);
    let _e73 = i;
    if (_e73 > 7.5f) {
        return 6f;
    }
    let _e75 = i;
    let _e77 = lo;
    let _e78 = hi;
    v = select(_e78, _e77, vec4((_e75 < 3.5f)));
    let _e81 = v;
    let _e82 = i;
    return dot(_e81, max(vec4<f32>(0f, 0f, 0f, 0f), (vec4(1f) - abs((vec4<f32>(0f, 1f, 2f, 3f) - vec4((_e82 - (floor((_e82 / 4f)) * 4f))))))));
}

fn fillTime(c: ptr<function, vec2<f32>>) -> f32 {
    var param: vec2<f32>;
    var param_1: vec2<f32>;

    let _e65 = (*c);
    param = floor(((_e65 + vec2(0.5f)) / vec2(3f)));
    let _e71 = boxRank((&param));
    let _e74 = (*c);
    param_1 = (_e74 + vec2<f32>(13f, 17f));
    let _e76 = gl_hash((&param_1));
    return (0.05f + (0.75f * (((_e71 / 8f) * 0.55f) + (_e76 * 0.45f))));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var g: vec2<f32>;
    var c_1: vec2<f32>;
    var f: vec2<f32>;
    var b0_: vec2<f32>;
    var rowDone: f32;
    var colDone: f32;
    var boxDone: f32;
    var i_1: i32;
    var k: f32;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var by: f32;
    var param_4: vec2<f32>;
    var t_1: f32;
    var param_5: vec2<f32>;
    var s: f32;
    var d: vec2<f32>;
    var hs: vec2<f32>;
    var r: f32;
    var q_1: vec2<f32>;
    var sd: f32;
    var into: f32;
    var local_1: f32;
    var env: f32;
    var from_: vec4<f32>;
    var param_6: vec2<f32>;
    var col: vec4<f32>;
    var param_7: vec2<f32>;
    var pr: f32;
    var param_8: f32;
    var pc: f32;
    var param_9: f32;
    var pb: f32;
    var param_10: f32;
    var sweepR: f32;
    var sweepC: f32;
    var glow: f32;
    var e: vec2<f32>;
    var bf: vec2<f32>;
    var thin: f32;
    var thick: f32;

    let _e104 = (*uv_2);
    g = (_e104 * 9f);
    let _e106 = g;
    c_1 = min(floor(_e106), vec2(8f));
    let _e110 = g;
    let _e111 = c_1;
    f = (_e110 - _e111);
    let _e113 = c_1;
    b0_ = (floor(((_e113 + vec2(0.5f)) / vec2(3f))) * 3f);
    rowDone = 0f;
    colDone = 0f;
    boxDone = 0f;
    i_1 = 0i;
    loop {
        let _e120 = i_1;
        if (_e120 < 9i) {
            let _e122 = i_1;
            k = f32(_e122);
            let _e124 = rowDone;
            let _e125 = k;
            let _e127 = c_1[1u];
            param_2 = vec2<f32>(_e125, _e127);
            let _e129 = fillTime((&param_2));
            rowDone = max(_e124, _e129);
            let _e131 = colDone;
            let _e133 = c_1[0u];
            let _e134 = k;
            param_3 = vec2<f32>(_e133, _e134);
            let _e136 = fillTime((&param_3));
            colDone = max(_e131, _e136);
            let _e138 = k;
            by = floor(((_e138 + 0.5f) / 3f));
            let _e142 = boxDone;
            let _e143 = b0_;
            let _e144 = k;
            let _e145 = by;
            let _e148 = by;
            param_4 = (_e143 + vec2<f32>((_e144 - (3f * _e145)), _e148));
            let _e151 = fillTime((&param_4));
            boxDone = max(_e142, _e151);
            continue;
        } else {
            break;
        }
        continuing {
            let _e153 = i_1;
            i_1 = (_e153 + 1i);
        }
    }
    let _e156 = uniforms.progress;
    let _e157 = c_1;
    param_5 = _e157;
    let _e158 = fillTime((&param_5));
    t_1 = clamp(((_e156 - _e158) / 0.05f), 0f, 1f);
    let _e162 = t_1;
    let _e163 = t_1;
    s = (_e162 * (1f + (0.25f * sin((3.1415927f * _e163)))));
    let _e169 = f;
    let _e174 = uniforms.ratio;
    d = ((abs((_e169 - vec2(0.5f))) * vec2<f32>(_e174, 1f)) / vec2(9f));
    let _e180 = uniforms.ratio;
    let _e184 = s;
    hs = ((vec2<f32>(_e180, 1f) / vec2(18f)) * _e184);
    let _e186 = t_1;
    r = (0.012f * (1f - _e186));
    let _e189 = d;
    let _e190 = hs;
    let _e192 = r;
    q_1 = ((_e189 - _e190) + vec2(_e192));
    let _e195 = q_1;
    let _e200 = q_1[0u];
    let _e202 = q_1[1u];
    let _e206 = r;
    sd = ((length(max(_e195, vec2(0f))) + min(max(_e200, _e202), 0f)) - _e206);
    let _e208 = t_1;
    if (_e208 >= 1f) {
        local_1 = 1f;
    } else {
        let _e210 = sd;
        let _e214 = t_1;
        local_1 = (clamp((0.5f - (_e210 * 900f)), 0f, 1f) * step(0.0001f, _e214));
    }
    let _e217 = local_1;
    into = _e217;
    let _e219 = uniforms.progress;
    let _e222 = uniforms.progress;
    env = (smoothstep(0f, 0.05f, _e219) * (1f - smoothstep(0.88f, 1f, _e222)));
    let _e226 = (*uv_2);
    param_6 = _e226;
    let _e227 = getFromColor((&param_6));
    from_ = _e227;
    let _e228 = from_;
    let _e230 = from_;
    let _e234 = env;
    let _e238 = env;
    let _e241 = (mix(_e228.xyz, vec3(dot(_e230.xyz, vec3<f32>(0.3f, 0.59f, 0.11f))), vec3((0.6f * _e234))) * (1f - (0.3f * _e238)));
    from_[0u] = _e241.x;
    from_[1u] = _e241.y;
    from_[2u] = _e241.z;
    let _e248 = from_;
    let _e249 = (*uv_2);
    param_7 = _e249;
    let _e250 = getToColor((&param_7));
    let _e251 = into;
    col = mix(_e248, _e250, vec4(_e251));
    let _e254 = rowDone;
    param_8 = (_e254 + 0.05f);
    let _e256 = pulse((&param_8));
    pr = _e256;
    let _e257 = colDone;
    param_9 = (_e257 + 0.05f);
    let _e259 = pulse((&param_9));
    pc = _e259;
    let _e260 = boxDone;
    param_10 = (_e260 + 0.05f);
    let _e262 = pulse((&param_10));
    pb = _e262;
    let _e264 = (*uv_2)[0u];
    let _e266 = uniforms.progress;
    let _e267 = rowDone;
    sweepR = (1f - smoothstep(0f, 0.25f, abs((_e264 - clamp((((_e266 - _e267) - 0.05f) / 0.13f), 0f, 1f)))));
    let _e277 = (*uv_2)[1u];
    let _e280 = uniforms.progress;
    let _e281 = colDone;
    sweepC = (1f - smoothstep(0f, 0.25f, abs(((_e277 - 1f) + clamp((((_e280 - _e281) - 0.05f) / 0.13f), 0f, 1f)))));
    let _e290 = pr;
    let _e291 = sweepR;
    let _e295 = pc;
    let _e296 = sweepC;
    let _e301 = pb;
    glow = max(max((_e290 * (0.4f + (0.6f * _e291))), (_e295 * (0.4f + (0.6f * _e296)))), (_e301 * 0.8f));
    let _e304 = col;
    let _e307 = uniforms.flash;
    let _e308 = glow;
    let _e311 = mix(_e304.xyz, vec3<f32>(1f, 0.96f, 0.82f), vec3((_e307 * _e308)));
    col[0u] = _e311.x;
    col[1u] = _e311.y;
    col[2u] = _e311.z;
    let _e318 = f;
    let _e319 = f;
    let _e324 = uniforms.ratio;
    e = (((min(_e318, (vec2(1f) - _e319)) * vec2<f32>(_e324, 1f)) / vec2(9f)) * 1080f);
    let _e330 = g;
    let _e332 = (_e330 + vec2(1.5f));
    let _e333 = vec2(3f);
    let _e342 = uniforms.ratio;
    bf = (((abs(((_e332 - (floor((_e332 / _e333)) * _e333)) - vec2(1.5f))) * vec2<f32>(_e342, 1f)) / vec2(9f)) * 1080f);
    let _e349 = e[0u];
    let _e351 = e[1u];
    thin = clamp((1.5f - min(_e349, _e351)), 0f, 1f);
    let _e356 = bf[0u];
    let _e358 = bf[1u];
    thick = clamp((3.5f - min(_e356, _e358)), 0f, 1f);
    let _e362 = col;
    let _e365 = uniforms.gridColor;
    let _e367 = env;
    let _e368 = thin;
    let _e370 = thick;
    let _e375 = mix(_e362.xyz, _e365.xyz, vec3((_e367 * max((_e368 * 0.6f), (_e370 * 0.9f)))));
    col[0u] = _e375.x;
    col[1u] = _e375.y;
    col[2u] = _e375.z;
    let _e382 = col;
    return _e382;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.flash = params.flash;
    uniforms.gridColor = params.grid_color;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
