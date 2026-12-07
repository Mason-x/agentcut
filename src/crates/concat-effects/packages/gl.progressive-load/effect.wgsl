// Adapted from gl-transitions@3.7.0 (ProgressiveLoad)
struct Params {
    blocks: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    blocks: i32,
}

var<private> uniforms: GlUniforms;


fn gl_luma(c: ptr<function, vec3<f32>>) -> f32 {
    let _e37 = (*c);
    return dot(_e37, vec3<f32>(0.299f, 0.587f, 0.114f));
}

fn getFromColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn decoded(row: ptr<function, f32>, rows: ptr<function, f32>, start: ptr<function, f32>, dur: ptr<function, f32>) -> f32 {
    let _e40 = (*row);
    let _e43 = uniforms.progress;
    let _e44 = (*start);
    let _e46 = (*dur);
    let _e49 = (*rows);
    return step((_e40 + 1f), floor((clamp(((_e43 - _e44) / _e46), 0f, 1f) * (_e49 + 0.999f))));
}

fn getToColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var rows_1: f32;
    var grid: vec2<f32>;
    var bs: vec2<f32>;
    var cell: vec2<f32>;
    var org: vec2<f32>;
    var f: vec2<f32>;
    var a: vec4<f32>;
    var param: vec2<f32>;
    var b: vec4<f32>;
    var param_1: vec2<f32>;
    var c_1: vec4<f32>;
    var param_2: vec2<f32>;
    var d: vec4<f32>;
    var param_3: vec2<f32>;
    var dc: vec4<f32>;
    var w: vec2<f32>;
    var lo: vec4<f32>;
    var s0_: f32;
    var param_4: f32;
    var param_5: f32;
    var param_6: f32;
    var param_7: f32;
    var s1_: f32;
    var param_8: f32;
    var param_9: f32;
    var param_10: f32;
    var param_11: f32;
    var s2_: f32;
    var param_12: f32;
    var param_13: f32;
    var param_14: f32;
    var param_15: f32;
    var s3_: f32;
    var param_16: f32;
    var param_17: f32;
    var param_18: f32;
    var param_19: f32;
    var col: vec4<f32>;
    var param_20: vec2<f32>;
    var param_21: vec3<f32>;
    var param_22: vec2<f32>;

    let _e79 = uniforms.blocks;
    rows_1 = max(f32(_e79), 1f);
    let _e82 = rows_1;
    let _e84 = uniforms.ratio;
    let _e89 = rows_1;
    grid = vec2<f32>(max(floor(((_e82 * _e84) + 0.5f)), 1f), _e89);
    let _e91 = grid;
    bs = (vec2(1f) / _e91);
    let _e95 = (*uv_2)[0u];
    let _e97 = (*uv_2)[1u];
    let _e100 = grid;
    let _e103 = grid;
    cell = min(floor((vec2<f32>(_e95, (1f - _e97)) * _e100)), (_e103 - vec2(1f)));
    let _e108 = cell[0u];
    let _e110 = bs[0u];
    let _e113 = cell[1u];
    let _e116 = bs[1u];
    org = vec2<f32>((_e108 * _e110), (1f - ((_e113 + 1f) * _e116)));
    let _e120 = (*uv_2);
    let _e121 = org;
    let _e123 = bs;
    f = ((_e120 - _e121) / _e123);
    let _e125 = org;
    let _e126 = bs;
    param = (_e125 + (_e126 * vec2<f32>(0.25f, 0.25f)));
    let _e129 = getToColor((&param));
    a = _e129;
    let _e130 = org;
    let _e131 = bs;
    param_1 = (_e130 + (_e131 * vec2<f32>(0.75f, 0.25f)));
    let _e134 = getToColor((&param_1));
    b = _e134;
    let _e135 = org;
    let _e136 = bs;
    param_2 = (_e135 + (_e136 * vec2<f32>(0.25f, 0.75f)));
    let _e139 = getToColor((&param_2));
    c_1 = _e139;
    let _e140 = org;
    let _e141 = bs;
    param_3 = (_e140 + (_e141 * vec2<f32>(0.75f, 0.75f)));
    let _e144 = getToColor((&param_3));
    d = _e144;
    let _e145 = a;
    let _e146 = b;
    let _e148 = c_1;
    let _e150 = d;
    dc = ((((_e145 + _e146) + _e148) + _e150) * 0.25f);
    let _e153 = f;
    w = clamp(((_e153 * 2f) - vec2(0.5f)), vec2(-0.5f), vec2(1.5f));
    let _e160 = a;
    let _e161 = b;
    let _e163 = w[0u];
    let _e166 = c_1;
    let _e167 = d;
    let _e169 = w[0u];
    let _e173 = w[1u];
    lo = clamp(mix(mix(_e160, _e161, vec4(_e163)), mix(_e166, _e167, vec4(_e169)), vec4(_e173)), vec4(0f), vec4(1f));
    let _e180 = cell[1u];
    param_4 = _e180;
    let _e181 = rows_1;
    param_5 = _e181;
    param_6 = 0.02f;
    param_7 = 0.32f;
    let _e182 = decoded((&param_4), (&param_5), (&param_6), (&param_7));
    s0_ = _e182;
    let _e184 = cell[1u];
    param_8 = _e184;
    let _e185 = rows_1;
    param_9 = _e185;
    param_10 = 0.34f;
    param_11 = 0.2f;
    let _e186 = decoded((&param_8), (&param_9), (&param_10), (&param_11));
    s1_ = _e186;
    let _e188 = cell[1u];
    param_12 = _e188;
    let _e189 = rows_1;
    param_13 = _e189;
    param_14 = 0.54f;
    param_15 = 0.2f;
    let _e190 = decoded((&param_12), (&param_13), (&param_14), (&param_15));
    s2_ = _e190;
    let _e192 = cell[1u];
    param_16 = _e192;
    let _e193 = rows_1;
    param_17 = _e193;
    param_18 = 0.74f;
    param_19 = 0.24f;
    let _e194 = decoded((&param_16), (&param_17), (&param_18), (&param_19));
    s3_ = _e194;
    let _e195 = (*uv_2);
    param_20 = _e195;
    let _e196 = getFromColor((&param_20));
    col = _e196;
    let _e197 = col;
    let _e198 = dc;
    param_21 = _e198.xyz;
    let _e200 = gl_luma((&param_21));
    let _e201 = vec3(_e200);
    let _e203 = dc[3u];
    let _e208 = s0_;
    col = mix(_e197, vec4<f32>(_e201.x, _e201.y, _e201.z, _e203), vec4(_e208));
    let _e211 = col;
    let _e212 = dc;
    let _e213 = s1_;
    col = mix(_e211, _e212, vec4(_e213));
    let _e216 = col;
    let _e217 = lo;
    let _e218 = s2_;
    col = mix(_e216, _e217, vec4(_e218));
    let _e221 = col;
    let _e222 = (*uv_2);
    param_22 = _e222;
    let _e223 = getToColor((&param_22));
    let _e224 = s3_;
    return mix(_e221, _e223, vec4(_e224));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.blocks = i32(round(params.blocks));
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
