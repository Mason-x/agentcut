// Adapted from gl-transitions@3.7.0 (SawtoothWipe)
struct Params {
    direction_x: f32,
    direction_y: f32,
    teeth: f32,
    depth: f32,
    jaws: f32,
    smoothness: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    direction: vec2<f32>,
    teeth: i32,
    depth: f32,
    jaws: i32,
    smoothness: f32,
}

var<private> uniforms: GlUniforms;


fn zigzag(q: ptr<function, vec2<f32>>, w: ptr<function, f32>, h: ptr<function, f32>) -> f32 {
    var x: f32;
    var a: vec2<f32>;
    var ab: vec2<f32>;
    var aq: vec2<f32>;
    var d: f32;
    var local: f32;

    let _e38 = (*q)[0u];
    let _e39 = (*w);
    let _e44 = (*w);
    x = (abs((fract((_e38 / _e39)) - 0.5f)) * _e44);
    let _e46 = (*h);
    a = vec2<f32>(0f, (-0.5f * _e46));
    let _e49 = (*w);
    let _e51 = (*h);
    ab = vec2<f32>((0.5f * _e49), _e51);
    let _e53 = x;
    let _e55 = (*q)[1u];
    let _e57 = a;
    aq = (vec2<f32>(_e53, _e55) - _e57);
    let _e59 = aq;
    let _e60 = ab;
    let _e61 = aq;
    let _e62 = ab;
    let _e64 = ab;
    let _e65 = ab;
    d = length((_e59 - (_e60 * clamp((dot(_e61, _e62) / dot(_e64, _e65)), 0f, 1f))));
    let _e73 = (*q)[1u];
    let _e74 = (*h);
    let _e75 = x;
    let _e77 = (*w);
    if (_e73 > (_e74 * (((2f * _e75) / _e77) - 0.5f))) {
        let _e82 = d;
        local = _e82;
    } else {
        let _e83 = d;
        local = -(_e83);
    }
    let _e85 = local;
    return _e85;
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
    var a_1: vec4<f32>;
    var param: vec2<f32>;
    var b: vec4<f32>;
    var param_1: vec2<f32>;
    var dir: vec2<f32>;
    var local_1: vec2<f32>;
    var p: vec2<f32>;
    var e: f32;
    var w_1: f32;
    var period: f32;
    var local_2: i32;
    var q_1: vec2<f32>;
    var h_1: f32;
    var s: f32;
    var t: f32;
    var overlap: f32;
    var o: f32;
    var d_1: f32;
    var param_2: vec2<f32>;
    var param_3: f32;
    var param_4: f32;
    var param_5: vec2<f32>;
    var param_6: f32;
    var param_7: f32;
    var c: f32;
    var param_8: vec2<f32>;
    var param_9: f32;
    var param_10: f32;
    var m: f32;
    var c_1: vec4<f32>;
    var local_3: vec4<f32>;

    let _e60 = (*uv_2);
    param = _e60;
    let _e61 = getFromColor((&param));
    a_1 = _e61;
    let _e62 = (*uv_2);
    param_1 = _e62;
    let _e63 = getToColor((&param_1));
    b = _e63;
    let _e65 = uniforms.direction;
    if (length(_e65) > 0f) {
        let _e69 = uniforms.direction;
        local_1 = normalize(_e69);
    } else {
        local_1 = vec2<f32>(1f, 0f);
    }
    let _e71 = local_1;
    dir = _e71;
    let _e72 = (*uv_2);
    let _e76 = uniforms.ratio;
    p = ((_e72 - vec2(0.5f)) * vec2<f32>(_e76, 1f));
    let _e80 = dir[0u];
    let _e83 = uniforms.ratio;
    let _e86 = dir[1u];
    e = (0.5f * ((abs(_e80) * _e83) + abs(_e86)));
    let _e91 = dir[1u];
    let _e94 = uniforms.ratio;
    let _e97 = dir[0u];
    w_1 = (0.5f * ((abs(_e91) * _e94) + abs(_e97)));
    let _e101 = w_1;
    let _e104 = uniforms.teeth;
    if (_e104 < 1i) {
        local_2 = 1i;
    } else {
        let _e107 = uniforms.teeth;
        local_2 = _e107;
    }
    let _e108 = local_2;
    period = ((2f * _e101) / f32(_e108));
    let _e111 = p;
    let _e113 = dir[1u];
    let _e116 = dir[0u];
    let _e119 = w_1;
    let _e121 = period;
    let _e124 = p;
    let _e125 = dir;
    q_1 = vec2<f32>(((dot(_e111, vec2<f32>(-(_e113), _e116)) + _e119) + (0.5f * _e121)), dot(_e124, _e125));
    let _e129 = uniforms.depth;
    let _e131 = period;
    h_1 = (max(_e129, 0f) * _e131);
    let _e134 = uniforms.smoothness;
    let _e135 = period;
    s = max(min(_e134, (0.25f * _e135)), 0.0015f);
    let _e140 = uniforms.progress;
    let _e142 = uniforms.progress;
    let _e144 = uniforms.progress;
    let _e147 = uniforms.progress;
    t = mix(_e140, ((_e142 * _e144) * (3f - (2f * _e147))), 0.35f);
    let _e153 = uniforms.jaws;
    if (_e153 != 0i) {
        let _e155 = s;
        let _e156 = h_1;
        let _e158 = h_1;
        let _e160 = period;
        let _e161 = period;
        overlap = (_e155 * sqrt((1f + (((4f * _e156) * _e158) / (_e160 * _e161)))));
        let _e167 = overlap;
        let _e169 = e;
        let _e170 = h_1;
        let _e173 = s;
        let _e175 = t;
        o = mix(-(_e167), ((_e169 + (0.5f * _e170)) + _e173), _e175);
        let _e177 = q_1;
        let _e178 = o;
        param_2 = (_e177 - vec2<f32>(0f, _e178));
        let _e181 = period;
        param_3 = _e181;
        let _e182 = h_1;
        param_4 = _e182;
        let _e183 = zigzag((&param_2), (&param_3), (&param_4));
        let _e184 = q_1;
        let _e185 = o;
        param_5 = (_e184 + vec2<f32>(0f, _e185));
        let _e188 = period;
        param_6 = _e188;
        let _e189 = h_1;
        param_7 = _e189;
        let _e190 = zigzag((&param_5), (&param_6), (&param_7));
        d_1 = max(_e183, -(_e190));
    } else {
        let _e193 = e;
        let _e195 = h_1;
        let _e198 = s;
        let _e200 = e;
        let _e201 = h_1;
        let _e204 = s;
        let _e206 = t;
        c = mix(((-(_e193) - (0.5f * _e195)) - _e198), ((_e200 + (0.5f * _e201)) + _e204), _e206);
        let _e208 = q_1;
        let _e209 = c;
        param_8 = (_e208 - vec2<f32>(0f, _e209));
        let _e212 = period;
        param_9 = _e212;
        let _e213 = h_1;
        param_10 = _e213;
        let _e214 = zigzag((&param_8), (&param_9), (&param_10));
        d_1 = _e214;
    }
    let _e215 = s;
    let _e217 = s;
    let _e218 = d_1;
    m = (1f - smoothstep(-(_e215), _e217, _e218));
    let _e221 = a_1;
    let _e224 = a_1[3u];
    let _e225 = (_e221.xyz * _e224);
    let _e227 = a_1[3u];
    let _e232 = b;
    let _e235 = b[3u];
    let _e236 = (_e232.xyz * _e235);
    let _e238 = b[3u];
    let _e243 = m;
    c_1 = mix(vec4<f32>(_e225.x, _e225.y, _e225.z, _e227), vec4<f32>(_e236.x, _e236.y, _e236.z, _e238), vec4(_e243));
    let _e247 = c_1[3u];
    if (_e247 > 0f) {
        let _e249 = c_1;
        let _e252 = c_1[3u];
        let _e254 = (_e249.xyz / vec3(_e252));
        let _e256 = c_1[3u];
        local_3 = vec4<f32>(_e254.x, _e254.y, _e254.z, _e256);
    } else {
        local_3 = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e261 = local_3;
    return _e261;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.direction = vec2<f32>(params.direction_x, params.direction_y);
    uniforms.teeth = i32(round(params.teeth));
    uniforms.depth = params.depth;
    uniforms.jaws = select(0i, 1i, params.jaws >= 0.5);
    uniforms.smoothness = params.smoothness;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
