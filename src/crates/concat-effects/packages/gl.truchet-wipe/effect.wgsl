// Adapted from gl-transitions@3.7.0 (TruchetWipe)
struct Params {
    cells: f32,
    outline: f32,
    spread: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    cells: f32,
    outline: f32,
    spread: f32,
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

fn hash12(v: ptr<function, vec2<f32>>) -> f32 {
    var v3_: vec3<f32>;

    let _e41 = (*v);
    v3_ = fract((_e41.xyx * 0.1031f));
    let _e45 = v3_;
    let _e46 = v3_;
    let _e51 = v3_;
    v3_ = (_e51 + vec3(dot(_e45, (_e46.yzx + vec3(33.33f)))));
    let _e55 = v3_[0u];
    let _e57 = v3_[1u];
    let _e60 = v3_[2u];
    return fract(((_e55 + _e57) * _e60));
}

fn vnoise(v_1: ptr<function, vec2<f32>>) -> f32 {
    var i: vec2<f32>;
    var f: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;

    let _e46 = (*v_1);
    i = floor(_e46);
    let _e48 = (*v_1);
    f = fract(_e48);
    let _e50 = f;
    let _e51 = f;
    let _e53 = f;
    f = ((_e50 * _e51) * (vec2(3f) - (_e53 * 2f)));
    let _e58 = i;
    param = _e58;
    let _e59 = hash12((&param));
    let _e60 = i;
    param_1 = (_e60 + vec2<f32>(1f, 0f));
    let _e62 = hash12((&param_1));
    let _e64 = f[0u];
    let _e66 = i;
    param_2 = (_e66 + vec2<f32>(0f, 1f));
    let _e68 = hash12((&param_2));
    let _e69 = i;
    param_3 = (_e69 + vec2<f32>(1f, 1f));
    let _e71 = hash12((&param_3));
    let _e73 = f[0u];
    let _e76 = f[1u];
    return mix(mix(_e59, _e62, _e64), mix(_e68, _e71, _e73), _e76);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var n: f32;
    var p: vec2<f32>;
    var g: vec2<f32>;
    var cell: vec2<f32>;
    var q: vec2<f32>;
    var param_4: vec2<f32>;
    var d: f32;
    var T: f32;
    var param_5: vec2<f32>;
    var lag: f32;
    var s: f32;
    var aa: f32;
    var k: f32;
    var w: f32;
    var e: f32;
    var band: f32;
    var gap: f32;
    var fall: f32;
    var edge: f32;
    var shade: f32;
    var a: vec4<f32>;
    var param_6: vec2<f32>;
    var b: vec4<f32>;
    var param_7: vec2<f32>;
    var o: vec4<f32>;
    var local: vec4<f32>;

    let _e67 = uniforms.cells;
    n = max(floor((_e67 + 0.5f)), 1f);
    let _e71 = (*uv_2);
    let _e75 = uniforms.ratio;
    p = ((_e71 - vec2(0.5f)) * vec2<f32>(_e75, 1f));
    let _e78 = p;
    let _e79 = n;
    g = ((_e78 * _e79) + vec2(0.5f));
    let _e83 = g;
    cell = floor(_e83);
    let _e85 = g;
    q = fract(_e85);
    let _e87 = cell;
    param_4 = (_e87 + vec2(17f));
    let _e90 = hash12((&param_4));
    if (_e90 > 0.5f) {
        let _e93 = q[0u];
        q[0u] = (1f - _e93);
    }
    let _e96 = q;
    let _e100 = q;
    d = min(abs((length(_e96) - 0.5f)), abs((length((_e100 - vec2(1f))) - 0.5f)));
    let _e107 = p;
    let _e110 = uniforms.ratio;
    let _e115 = p;
    param_5 = ((_e115 * 3f) + vec2(4f));
    let _e119 = vnoise((&param_5));
    T = clamp(((length(_e107) / (0.5f * length(vec2<f32>(_e110, 1f)))) + (0.4f * (_e119 - 0.5f))), 0f, 1f);
    let _e125 = uniforms.spread;
    lag = (0.8f * clamp(_e125, 0f, 1f));
    let _e129 = uniforms.progress;
    let _e130 = lag;
    let _e131 = T;
    let _e134 = lag;
    s = clamp(((_e129 - (_e130 * _e131)) / (0.95f - _e134)), 0f, 1f);
    let _e138 = n;
    aa = (0.0012f * _e138);
    let _e140 = s;
    k = clamp(((_e140 - 0.25f) / 0.75f), 0f, 1f);
    let _e144 = s;
    let _e147 = n;
    let _e150 = aa;
    let _e154 = k;
    let _e156 = k;
    w = ((0.08f * smoothstep(0f, 0.3f, _e144)) + (((((0.5f + (0.003f * _e147)) + (3f * _e150)) - 0.08f) * _e154) * _e156));
    let _e159 = d;
    let _e160 = w;
    e = (_e159 - _e160);
    let _e162 = aa;
    let _e164 = e;
    band = (1f - smoothstep((-2f * _e162), 0f, _e164));
    let _e167 = e;
    let _e168 = aa;
    gap = max((_e167 + _e168), 0f);
    let _e171 = n;
    let _e173 = gap;
    fall = (1f - smoothstep(0f, (0.025f * _e171), _e173));
    let _e176 = n;
    let _e178 = n;
    let _e180 = aa;
    let _e183 = gap;
    let _e187 = fall;
    let _e189 = fall;
    edge = max((0.8f * (1f - smoothstep((0.003f * _e176), ((0.003f * _e178) + (2f * _e180)), _e183))), ((0.4f * _e187) * _e189));
    let _e193 = uniforms.outline;
    let _e195 = w;
    let _e198 = edge;
    shade = ((clamp(_e193, 0f, 1f) * smoothstep(0f, 0.08f, _e195)) * _e198);
    let _e200 = (*uv_2);
    param_6 = _e200;
    let _e201 = getFromColor((&param_6));
    a = _e201;
    let _e202 = shade;
    let _e204 = a;
    let _e206 = (_e204.xyz * (1f - _e202));
    a[0u] = _e206.x;
    a[1u] = _e206.y;
    a[2u] = _e206.z;
    let _e213 = (*uv_2);
    param_7 = _e213;
    let _e214 = getToColor((&param_7));
    b = _e214;
    let _e215 = a;
    let _e218 = a[3u];
    let _e219 = (_e215.xyz * _e218);
    let _e221 = a[3u];
    let _e226 = b;
    let _e229 = b[3u];
    let _e230 = (_e226.xyz * _e229);
    let _e232 = b[3u];
    let _e237 = band;
    o = mix(vec4<f32>(_e219.x, _e219.y, _e219.z, _e221), vec4<f32>(_e230.x, _e230.y, _e230.z, _e232), vec4(_e237));
    let _e241 = o[3u];
    if (_e241 > 0f) {
        let _e243 = o;
        let _e246 = o[3u];
        let _e248 = (_e243.xyz / vec3(_e246));
        let _e250 = o[3u];
        local = vec4<f32>(_e248.x, _e248.y, _e248.z, _e250);
    } else {
        local = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e255 = local;
    return _e255;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.cells = params.cells;
    uniforms.outline = params.outline;
    uniforms.spread = params.spread;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
