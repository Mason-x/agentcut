// Adapted from gl-transitions@3.7.0 (BoxClose)
struct Params {
    boxes: f32,
    thickness: f32,
    pen: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    boxes: f32,
    thickness: f32,
    pen: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn side(l: ptr<function, vec2<f32>>, t0_: ptr<function, f32>, w: ptr<function, f32>, flip: ptr<function, f32>, len: ptr<function, f32>) -> f32 {
    var k: f32;
    var x: f32;
    var d: f32;

    let _e59 = uniforms.progress;
    let _e60 = (*t0_);
    k = clamp(((_e59 - _e60) / 0.06f), 0f, 1f);
    let _e65 = (*l)[0u];
    let _e67 = (*l)[0u];
    let _e69 = (*flip);
    let _e71 = (*len);
    x = (mix(_e65, (1f - _e67), _e69) * _e71);
    let _e73 = x;
    let _e74 = k;
    let _e75 = (*len);
    let _e80 = (*l)[1u];
    d = length(vec2<f32>(max((_e73 - (_e74 * _e75)), 0f), _e80));
    let _e83 = (*w);
    let _e86 = (*w);
    let _e89 = d;
    let _e92 = k;
    return ((1f - smoothstep(((_e83 * 0.5f) - 0.0012f), ((_e86 * 0.5f) + 0.0012f), _e89)) * step(0.0001f, _e92));
}

fn gl_hash(p: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e52 = (*p);
    p3_ = fract((_e52.xyx * 0.1031f));
    let _e56 = p3_;
    let _e57 = p3_;
    let _e62 = p3_;
    p3_ = (_e62 + vec3(dot(_e56, (_e57.yzx + vec3(33.33f)))));
    let _e66 = p3_[0u];
    let _e68 = p3_[1u];
    let _e71 = p3_[2u];
    return fract(((_e66 + _e68) * _e71));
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

fn sideStart(id: ptr<function, vec2<f32>>, vertical: ptr<function, f32>) -> f32 {
    var h: f32;
    var param: vec2<f32>;

    let _e54 = (*id);
    let _e55 = (*vertical);
    param = (_e54 + (vec2<f32>(17f, 29f) * _e55));
    let _e58 = gl_hash((&param));
    h = _e58;
    let _e59 = h;
    let _e61 = h;
    let _e63 = h;
    return (0.04f + (((0.74f * _e59) * _e61) * _e63));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var n: f32;
    var frame: vec2<f32>;
    var local: vec2<f32>;
    var grid: vec2<f32>;
    var cs: vec2<f32>;
    var p_1: vec2<f32>;
    var id_1: vec2<f32>;
    var q: vec2<f32>;
    var env: f32;
    var w_1: f32;
    var tB: f32;
    var param_1: vec2<f32>;
    var param_2: f32;
    var tT: f32;
    var param_3: vec2<f32>;
    var param_4: f32;
    var tL: f32;
    var param_5: vec2<f32>;
    var param_6: f32;
    var tR: f32;
    var param_7: vec2<f32>;
    var param_8: f32;
    var closed: f32;
    var k_1: f32;
    var c: vec2<f32>;
    var r: f32;
    var inBox: f32;
    var col: vec4<f32>;
    var param_9: vec2<f32>;
    var param_10: vec2<f32>;
    var ink: f32;
    var param_11: vec2<f32>;
    var param_12: vec2<f32>;
    var param_13: f32;
    var param_14: f32;
    var param_15: f32;
    var param_16: f32;
    var param_17: vec2<f32>;
    var param_18: vec2<f32>;
    var param_19: f32;
    var param_20: f32;
    var param_21: f32;
    var param_22: f32;
    var param_23: vec2<f32>;
    var param_24: vec2<f32>;
    var param_25: f32;
    var param_26: f32;
    var param_27: f32;
    var param_28: f32;
    var param_29: vec2<f32>;
    var param_30: vec2<f32>;
    var param_31: f32;
    var param_32: f32;
    var param_33: f32;
    var param_34: f32;
    var dc: vec2<f32>;

    let _e108 = uniforms.boxes;
    n = floor(_e108);
    let _e111 = uniforms.ratio;
    if (_e111 < 1f) {
        let _e114 = uniforms.ratio;
        local = vec2<f32>(1f, (1f / _e114));
    } else {
        let _e118 = uniforms.ratio;
        local = vec2<f32>(_e118, 1f);
    }
    let _e120 = local;
    frame = _e120;
    let _e121 = n;
    let _e122 = frame;
    grid = max(vec2<f32>(1f, 1f), floor(((_e122 * _e121) + vec2(0.5f))));
    let _e128 = frame;
    let _e129 = grid;
    cs = (_e128 / _e129);
    let _e131 = (*uv_2);
    let _e132 = grid;
    p_1 = (_e131 * _e132);
    let _e134 = p_1;
    id_1 = floor(_e134);
    let _e136 = p_1;
    let _e137 = id_1;
    q = (_e136 - _e137);
    let _e140 = uniforms.progress;
    let _e143 = uniforms.progress;
    env = (smoothstep(0f, 0.03f, _e140) * (1f - smoothstep(0.93f, 1f, _e143)));
    let _e148 = uniforms.thickness;
    let _e149 = env;
    w_1 = (_e148 * _e149);
    let _e151 = id_1;
    param_1 = _e151;
    param_2 = 0f;
    let _e152 = sideStart((&param_1), (&param_2));
    tB = _e152;
    let _e153 = id_1;
    param_3 = (_e153 + vec2<f32>(0f, 1f));
    param_4 = 0f;
    let _e155 = sideStart((&param_3), (&param_4));
    tT = _e155;
    let _e156 = id_1;
    param_5 = _e156;
    param_6 = 1f;
    let _e157 = sideStart((&param_5), (&param_6));
    tL = _e157;
    let _e158 = id_1;
    param_7 = (_e158 + vec2<f32>(1f, 0f));
    param_8 = 1f;
    let _e160 = sideStart((&param_7), (&param_8));
    tR = _e160;
    let _e161 = tB;
    let _e162 = tT;
    let _e164 = tL;
    let _e165 = tR;
    closed = (max(max(_e161, _e162), max(_e164, _e165)) + 0.06f);
    let _e169 = closed;
    let _e170 = closed;
    let _e173 = uniforms.progress;
    k_1 = smoothstep(_e169, (_e170 + 0.05f), _e173);
    let _e175 = q;
    let _e179 = cs;
    c = (abs((_e175 - vec2(0.5f))) * _e179);
    let _e181 = k_1;
    let _e184 = cs[0u];
    let _e186 = cs[1u];
    r = (((_e181 * 0.5f) * max(_e184, _e186)) * 1.5f);
    let _e190 = r;
    let _e192 = r;
    let _e194 = c[0u];
    let _e196 = c[1u];
    let _e199 = c[0u];
    let _e201 = c[1u];
    let _e204 = k_1;
    inBox = (1f - smoothstep((_e190 - 0.004f), _e192, (max(_e194, _e196) + ((0.3f * min(_e199, _e201)) * (1f - _e204)))));
    let _e210 = (*uv_2);
    param_9 = _e210;
    let _e211 = getFromColor((&param_9));
    let _e212 = (*uv_2);
    param_10 = _e212;
    let _e213 = getToColor((&param_10));
    let _e214 = inBox;
    col = mix(_e211, _e213, vec4(_e214));
    let _e218 = uniforms.progress;
    let _e219 = closed;
    let _e225 = k_1;
    let _e228 = col;
    let _e230 = (_e228.xyz * (1f + ((0.35f * (1f - smoothstep(0f, 0.08f, ((_e218 - _e219) - 0.05f)))) * _e225)));
    col[0u] = _e230.x;
    col[1u] = _e230.y;
    col[2u] = _e230.z;
    let _e238 = q[0u];
    let _e240 = q[1u];
    let _e242 = cs[1u];
    let _e245 = id_1;
    param_11 = (_e245 + vec2<f32>(41f, 73f));
    let _e247 = gl_hash((&param_11));
    param_12 = vec2<f32>(_e238, (_e240 * _e242));
    let _e249 = tB;
    param_13 = _e249;
    let _e250 = w_1;
    param_14 = _e250;
    param_15 = step(0.5f, _e247);
    let _e252 = cs[0u];
    param_16 = _e252;
    let _e253 = side((&param_12), (&param_13), (&param_14), (&param_15), (&param_16));
    ink = _e253;
    let _e254 = ink;
    let _e256 = q[0u];
    let _e258 = q[1u];
    let _e261 = cs[1u];
    let _e264 = id_1;
    param_17 = (_e264 + vec2<f32>(41f, 74f));
    let _e266 = gl_hash((&param_17));
    param_18 = vec2<f32>(_e256, ((1f - _e258) * _e261));
    let _e268 = tT;
    param_19 = _e268;
    let _e269 = w_1;
    param_20 = _e269;
    param_21 = step(0.5f, _e266);
    let _e271 = cs[0u];
    param_22 = _e271;
    let _e272 = side((&param_18), (&param_19), (&param_20), (&param_21), (&param_22));
    ink = max(_e254, _e272);
    let _e274 = ink;
    let _e276 = q[1u];
    let _e278 = q[0u];
    let _e280 = cs[0u];
    let _e283 = id_1;
    param_23 = (_e283 + vec2<f32>(59f, 23f));
    let _e285 = gl_hash((&param_23));
    param_24 = vec2<f32>(_e276, (_e278 * _e280));
    let _e287 = tL;
    param_25 = _e287;
    let _e288 = w_1;
    param_26 = _e288;
    param_27 = step(0.5f, _e285);
    let _e290 = cs[1u];
    param_28 = _e290;
    let _e291 = side((&param_24), (&param_25), (&param_26), (&param_27), (&param_28));
    ink = max(_e274, _e291);
    let _e293 = ink;
    let _e295 = q[1u];
    let _e297 = q[0u];
    let _e300 = cs[0u];
    let _e303 = id_1;
    param_29 = (_e303 + vec2<f32>(60f, 23f));
    let _e305 = gl_hash((&param_29));
    param_30 = vec2<f32>(_e295, ((1f - _e297) * _e300));
    let _e307 = tR;
    param_31 = _e307;
    let _e308 = w_1;
    param_32 = _e308;
    param_33 = step(0.5f, _e305);
    let _e310 = cs[1u];
    param_34 = _e310;
    let _e311 = side((&param_30), (&param_31), (&param_32), (&param_33), (&param_34));
    ink = max(_e293, _e311);
    let _e313 = q;
    let _e314 = q;
    let _e318 = cs;
    dc = (min(_e313, (vec2(1f) - _e314)) * _e318);
    let _e320 = ink;
    let _e321 = w_1;
    let _e324 = w_1;
    let _e327 = dc;
    ink = max(_e320, (1f - smoothstep(((_e321 * 1.1f) - 0.0012f), ((_e324 * 1.1f) + 0.0012f), length(_e327))));
    let _e332 = col;
    let _e334 = uniforms.pen;
    let _e335 = ink;
    let _e336 = env;
    let _e340 = uniforms.pen[3u];
    return mix(_e332, _e334, vec4(((_e335 * _e336) * _e340)));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.boxes = params.boxes;
    uniforms.thickness = params.thickness;
    uniforms.pen = params.pen;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
