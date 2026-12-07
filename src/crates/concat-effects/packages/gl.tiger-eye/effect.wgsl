// Adapted from gl-transitions@3.7.0 (TigerEye)
struct Params {
    strength: f32,
    fibers: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    strength: f32,
    fibers: f32,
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

fn fold(p: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e63 = (*p);
    let _e64 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e63 - (floor((_e63 / _e64)) * _e64)))));
}

fn hash2(p_1: ptr<function, vec2<f32>>) -> vec2<f32> {
    var q: vec3<f32>;

    let _e64 = (*p_1);
    q = fract((_e64.xyx * vec3<f32>(0.1031f, 0.103f, 0.0973f)));
    let _e68 = q;
    let _e69 = q;
    let _e74 = q;
    q = (_e74 + vec3(dot(_e68, (_e69.yzx + vec3(33.33f)))));
    let _e77 = q;
    let _e79 = q;
    let _e82 = q;
    return fract(((_e77.xx + _e79.yz) * _e82.zy));
}

fn noise(p_2: ptr<function, vec2<f32>>) -> f32 {
    var i: vec2<f32>;
    var f: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;

    let _e69 = (*p_2);
    i = floor(_e69);
    let _e71 = (*p_2);
    let _e72 = i;
    f = (_e71 - _e72);
    let _e74 = f;
    let _e75 = f;
    let _e77 = f;
    f = ((_e74 * _e75) * (vec2(3f) - (_e77 * 2f)));
    let _e82 = i;
    param = _e82;
    let _e83 = hash2((&param));
    let _e85 = i;
    param_1 = (_e85 + vec2<f32>(1f, 0f));
    let _e87 = hash2((&param_1));
    let _e90 = f[0u];
    let _e92 = i;
    param_2 = (_e92 + vec2<f32>(0f, 1f));
    let _e94 = hash2((&param_2));
    let _e96 = i;
    param_3 = (_e96 + vec2(1f));
    let _e99 = hash2((&param_3));
    let _e102 = f[0u];
    let _e105 = f[1u];
    return mix(mix(_e83.x, _e87.x, _e90), mix(_e94.x, _e99.x, _e102), _e105);
}

fn fiber(uv_2: ptr<function, vec2<f32>>, i_1: ptr<function, f32>, v: ptr<function, f32>, slope: ptr<function, f32>, env: ptr<function, f32>) -> vec4<f32> {
    var s: f32;
    var h: f32;
    var param_4: vec2<f32>;
    var slide: f32;
    var param_5: vec2<f32>;
    var facing: f32;
    var param_6: vec2<f32>;
    var y: f32;
    var off: vec2<f32>;
    var q_1: vec2<f32>;
    var param_7: vec2<f32>;
    var a: vec4<f32>;
    var param_8: vec2<f32>;
    var b: vec4<f32>;
    var param_9: vec2<f32>;
    var c: vec4<f32>;
    var silk: f32;
    var uneven: f32;
    var param_10: vec2<f32>;

    let _e86 = (*i_1);
    let _e89 = uniforms.fibers;
    s = ((_e86 + 0.5f) / _e89);
    let _e91 = (*i_1);
    param_4 = vec2<f32>(_e91, 2f);
    let _e93 = hash2((&param_4));
    h = (_e93.x - 0.5f);
    let _e96 = h;
    let _e98 = (*i_1);
    param_5 = vec2<f32>((_e98 * 0.31f), 8f);
    let _e101 = noise((&param_5));
    slide = ((0.4f * _e96) + (0.7f * (_e101 - 0.5f)));
    let _e105 = (*slope);
    let _e106 = h;
    let _e109 = s;
    param_6 = vec2<f32>((_e109 * 6f), 3f);
    let _e112 = noise((&param_6));
    facing = clamp(((_e105 + (0.5f * _e106)) + (0.9f * (_e112 - 0.5f))), -2.4f, 2.4f);
    let _e118 = uniforms.progress;
    let _e120 = facing;
    y = (mix(-2.6f, 2.6f, _e118) - _e120);
    let _e123 = uniforms.strength;
    let _e124 = (*env);
    let _e126 = (*slope);
    let _e131 = slide;
    let _e133 = (*v);
    off = ((((normalize(vec2<f32>(1f, -(_e126))) * 0.1f) * _e131) + (vec2<f32>(0f, 0.016f) * _e133)) * (_e123 * _e124));
    let _e137 = (*uv_2);
    let _e139 = off[0u];
    let _e142 = off[1u];
    let _e146 = off[1u];
    let _e149 = off[0u];
    let _e154 = uniforms.ratio;
    param_7 = (_e137 + (vec2<f32>(((0.87758f * _e139) + (0.47943f * _e142)), ((0.87758f * _e146) - (0.47943f * _e149))) / vec2<f32>(_e154, 1f)));
    let _e158 = fold((&param_7));
    q_1 = _e158;
    let _e159 = q_1;
    param_8 = _e159;
    let _e160 = getFromColor((&param_8));
    a = _e160;
    let _e161 = q_1;
    param_9 = _e161;
    let _e162 = getToColor((&param_9));
    b = _e162;
    let _e164 = a[3u];
    let _e165 = a;
    let _e167 = (_e165.xyz * _e164);
    a[0u] = _e167.x;
    a[1u] = _e167.y;
    a[2u] = _e167.z;
    let _e175 = b[3u];
    let _e176 = b;
    let _e178 = (_e176.xyz * _e175);
    b[0u] = _e178.x;
    b[1u] = _e178.y;
    b[2u] = _e178.z;
    let _e185 = a;
    let _e186 = b;
    let _e187 = y;
    c = mix(_e185, _e186, vec4(smoothstep(-0.14f, 0.14f, _e187)));
    let _e191 = (*v);
    let _e193 = (*v);
    silk = (1f - ((4f * _e191) * _e193));
    let _e196 = (*i_1);
    param_10 = vec2<f32>(_e196, 5f);
    let _e198 = hash2((&param_10));
    uneven = (0.4f + (1.2f * _e198.y));
    let _e203 = uniforms.strength;
    let _e204 = (*env);
    let _e206 = y;
    let _e208 = y;
    let _e212 = silk;
    let _e216 = uneven;
    let _e218 = silk;
    let _e224 = c;
    let _e226 = (_e224.xyz * (1f + ((_e203 * _e204) * (((0.55f * exp(((-7f * _e206) * _e208))) * (0.5f + (0.5f * _e212))) + ((0.26f * _e216) * (_e218 - 0.75f))))));
    c[0u] = _e226.x;
    c[1u] = _e226.y;
    c[2u] = _e226.z;
    let _e233 = c;
    return _e233;
}

fn bend(p_3: ptr<function, vec2<f32>>) -> f32 {
    var param_11: vec2<f32>;
    var param_12: vec2<f32>;

    let _e66 = (*p_3)[0u];
    let _e71 = (*p_3);
    param_11 = ((_e71 * 1.9f) + vec2(3f));
    let _e75 = noise((&param_11));
    let _e79 = (*p_3);
    param_12 = (_e79 * 4.6f);
    let _e81 = noise((&param_12));
    return (((0.2f * sin(((_e66 * 2.6f) + 1f))) + (0.42f * (_e75 - 0.5f))) + (0.1f * _e81));
}

fn gl_transition(uv_3: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p_4: vec2<f32>;
    var env_1: f32;
    var slope_1: f32;
    var param_13: vec2<f32>;
    var param_14: vec2<f32>;
    var k: f32;
    var param_15: vec2<f32>;
    var param_16: vec2<f32>;
    var i_2: f32;
    var f_1: f32;
    var c_1: vec4<f32>;
    var param_17: vec2<f32>;
    var param_18: f32;
    var param_19: f32;
    var param_20: f32;
    var param_21: f32;
    var param_22: vec2<f32>;
    var param_23: f32;
    var param_24: f32;
    var param_25: f32;
    var param_26: f32;
    var local: vec4<f32>;

    let _e85 = (*uv_3);
    let _e89 = uniforms.ratio;
    p_4 = ((_e85 - vec2(0.5f)) * vec2<f32>(_e89, 1f));
    let _e93 = p_4[0u];
    let _e96 = p_4[1u];
    let _e100 = p_4[0u];
    let _e103 = p_4[1u];
    p_4 = vec2<f32>(((0.87758f * _e93) - (0.47943f * _e96)), ((0.47943f * _e100) + (0.87758f * _e103)));
    let _e108 = uniforms.progress;
    let _e111 = uniforms.progress;
    env_1 = (smoothstep(0f, 0.3f, _e108) * (1f - smoothstep(0.7f, 1f, _e111)));
    let _e115 = p_4;
    param_13 = (_e115 + vec2<f32>(0.03f, 0f));
    let _e117 = bend((&param_13));
    let _e118 = p_4;
    param_14 = (_e118 - vec2<f32>(0.03f, 0f));
    let _e120 = bend((&param_14));
    slope_1 = ((_e117 - _e120) / 0.06f);
    let _e124 = p_4[1u];
    let _e125 = p_4;
    param_15 = _e125;
    let _e126 = bend((&param_15));
    let _e129 = uniforms.fibers;
    k = ((_e124 + _e126) * _e129);
    let _e131 = k;
    param_16 = vec2<f32>((_e131 * 0.4f), 6f);
    let _e134 = noise((&param_16));
    let _e137 = k;
    k = (_e137 + ((0.8f * _e134) - 0.5f));
    let _e139 = k;
    i_2 = floor(_e139);
    let _e141 = k;
    let _e142 = i_2;
    f_1 = (_e141 - _e142);
    let _e144 = f_1;
    let _e146 = (*uv_3);
    param_17 = _e146;
    let _e147 = i_2;
    param_18 = _e147;
    param_19 = min(_e144, 0.5f);
    let _e148 = slope_1;
    param_20 = _e148;
    let _e149 = env_1;
    param_21 = _e149;
    let _e150 = fiber((&param_17), (&param_18), (&param_19), (&param_20), (&param_21));
    let _e151 = i_2;
    let _e153 = f_1;
    let _e156 = (*uv_3);
    param_22 = _e156;
    param_23 = (_e151 + 1f);
    param_24 = max((_e153 - 1f), -0.5f);
    let _e157 = slope_1;
    param_25 = _e157;
    let _e158 = env_1;
    param_26 = _e158;
    let _e159 = fiber((&param_22), (&param_23), (&param_24), (&param_25), (&param_26));
    let _e160 = f_1;
    c_1 = mix(_e150, _e159, vec4(smoothstep(0.25f, 0.75f, _e160)));
    let _e165 = c_1[3u];
    if (_e165 > 0f) {
        let _e167 = c_1;
        let _e170 = c_1[3u];
        let _e174 = min((_e167.xyz / vec3(_e170)), vec3(1f));
        let _e176 = c_1[3u];
        local = vec4<f32>(_e174.x, _e174.y, _e174.z, _e176);
    } else {
        local = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e181 = local;
    return _e181;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.strength = params.strength;
    uniforms.fibers = params.fibers;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
