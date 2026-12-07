// Adapted from gl-transitions@3.7.0 (SoapFilm)
struct Params {
    swirl: f32,
    iridescence: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    swirl: f32,
    iridescence: f32,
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

fn toUv(uv_2: ptr<function, vec2<f32>>, o: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e73 = (*uv_2);
    let _e74 = (*o);
    let _e76 = uniforms.ratio;
    let _e79 = (_e73 + (_e74 / vec2<f32>(_e76, 1f)));
    let _e80 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e79 - (floor((_e79 / _e80)) * _e80)))));
}

fn gl_hash(p: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e73 = (*p);
    p3_ = fract((_e73.xyx * vec3<f32>(0.1031f, 0.103f, 0.0973f)));
    let _e77 = p3_;
    let _e78 = p3_;
    let _e83 = p3_;
    p3_ = (_e83 + vec3(dot(_e77, (_e78.yxz + vec3(33.33f)))));
    let _e87 = p3_[0u];
    let _e89 = p3_[1u];
    let _e92 = p3_[2u];
    return fract(((_e87 + _e89) * _e92));
}

fn noise(p_1: ptr<function, vec2<f32>>) -> f32 {
    var i: vec2<f32>;
    var f: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;

    let _e78 = (*p_1);
    i = floor(_e78);
    let _e80 = (*p_1);
    f = fract(_e80);
    let _e82 = f;
    let _e83 = f;
    let _e85 = f;
    f = ((_e82 * _e83) * (vec2(3f) - (_e85 * 2f)));
    let _e90 = i;
    param = _e90;
    let _e91 = gl_hash((&param));
    let _e92 = i;
    param_1 = (_e92 + vec2<f32>(1f, 0f));
    let _e94 = gl_hash((&param_1));
    let _e96 = f[0u];
    let _e98 = i;
    param_2 = (_e98 + vec2<f32>(0f, 1f));
    let _e100 = gl_hash((&param_2));
    let _e101 = i;
    param_3 = (_e101 + vec2(1f));
    let _e104 = gl_hash((&param_3));
    let _e106 = f[0u];
    let _e109 = f[1u];
    return mix(mix(_e91, _e94, _e96), mix(_e100, _e104, _e106), _e109);
}

fn flow(q: ptr<function, vec2<f32>>) -> vec2<f32> {
    var r: mat2x2<f32>;
    var a: vec2<f32>;
    var v: vec2<f32>;
    var b: vec2<f32>;

    r = mat2x2<f32>(vec2<f32>(0.88f, 0.48f), vec2<f32>(-0.48f, 0.88f));
    let _e76 = r;
    let _e77 = (*q);
    a = (((_e76 * _e77) * vec2<f32>(5f, 4.2f)) + vec2<f32>(0f, 0.7f));
    let _e82 = a[0u];
    let _e86 = a[1u];
    let _e90 = a[0u];
    let _e94 = a[1u];
    let _e98 = r;
    v = (vec2<f32>(((0.84f * sin(_e82)) * cos(_e86)), (-(cos(_e90)) * sin(_e94))) * _e98);
    let _e100 = (*q);
    b = ((_e100 * vec2<f32>(2.3f, 2.9f)) + vec2(1.7f));
    let _e104 = v;
    let _e106 = b[0u];
    let _e110 = b[1u];
    let _e114 = b[0u];
    let _e118 = b[1u];
    return (_e104 + vec2<f32>(((-0.6f * sin(_e106)) * cos(_e110)), ((0.476f * cos(_e114)) * sin(_e118))));
}

fn advect(q_1: ptr<function, vec2<f32>>, t: ptr<function, f32>) -> vec2<f32> {
    var o_1: vec2<f32>;
    var i_1: i32;
    var param_4: vec2<f32>;

    let _e76 = (*q_1);
    o_1 = _e76;
    i_1 = 0i;
    loop {
        let _e77 = i_1;
        if (_e77 < 5i) {
            let _e79 = o_1;
            param_4 = _e79;
            let _e80 = flow((&param_4));
            let _e81 = (*t);
            let _e84 = o_1;
            o_1 = (_e84 - (_e80 * (_e81 / 5f)));
            continue;
        } else {
            break;
        }
        continuing {
            let _e86 = i_1;
            i_1 = (_e86 + 1i);
        }
    }
    let _e88 = o_1;
    let _e89 = (*q_1);
    return (_e88 - _e89);
}

fn gl_transition(uv_3: ptr<function, vec2<f32>>) -> vec4<f32> {
    var q_2: vec2<f32>;
    var p_2: f32;
    var oa: vec2<f32>;
    var param_5: vec2<f32>;
    var param_6: f32;
    var ob: vec2<f32>;
    var param_7: vec2<f32>;
    var param_8: f32;
    var qt: vec2<f32>;
    var param_9: vec2<f32>;
    var param_10: f32;
    var nn: f32;
    var param_11: vec2<f32>;
    var param_12: vec2<f32>;
    var param_13: vec2<f32>;
    var h: f32;
    var d: f32;
    var refl: vec3<f32>;
    var clear: f32;
    var film: f32;
    var a_1: vec4<f32>;
    var param_14: vec2<f32>;
    var param_15: vec2<f32>;
    var param_16: vec2<f32>;
    var b_1: vec4<f32>;
    var param_17: vec2<f32>;
    var param_18: vec2<f32>;
    var param_19: vec2<f32>;
    var c: vec4<f32>;
    var local: vec3<f32>;
    var tint: vec3<f32>;

    let _e104 = (*uv_3)[0u];
    let _e106 = uniforms.ratio;
    let _e109 = (*uv_3)[1u];
    q_2 = vec2<f32>((_e104 * _e106), _e109);
    let _e112 = uniforms.progress;
    p_2 = _e112;
    let _e114 = uniforms.swirl;
    let _e115 = p_2;
    let _e117 = p_2;
    let _e120 = q_2;
    param_5 = _e120;
    param_6 = (((_e114 * _e115) * _e117) * 1.6f);
    let _e121 = advect((&param_5), (&param_6));
    oa = _e121;
    let _e123 = uniforms.swirl;
    let _e125 = p_2;
    let _e128 = p_2;
    let _e132 = q_2;
    param_7 = _e132;
    param_8 = (((-(_e123) * (1f - _e125)) * (1f - _e128)) * 1.6f);
    let _e133 = advect((&param_7), (&param_8));
    ob = _e133;
    let _e134 = q_2;
    let _e136 = uniforms.swirl;
    let _e139 = p_2;
    let _e142 = q_2;
    param_9 = _e142;
    param_10 = (0.3f + (((0.3f + _e136) * 1.6f) * _e139));
    let _e143 = advect((&param_9), (&param_10));
    qt = (_e134 + _e143);
    let _e145 = qt;
    param_11 = (_e145 * 3f);
    let _e147 = noise((&param_11));
    let _e149 = qt;
    param_12 = ((_e149 * 6.5f) + vec2(3.1f));
    let _e153 = noise((&param_12));
    let _e156 = qt;
    param_13 = ((_e156 * 13f) - vec2(5.7f));
    let _e160 = noise((&param_13));
    nn = (((0.6f * _e147) + (0.3f * _e153)) + (0.1f * _e160));
    let _e163 = p_2;
    let _e166 = nn;
    let _e171 = (*uv_3)[1u];
    h = clamp((((1.1f - (1.9f * _e163)) + (0.8f * (_e166 - 0.5f))) - (0.3f * (_e171 - 0.5f))), 0f, 1f);
    let _e176 = h;
    d = (0.85f * _e176);
    let _e178 = d;
    refl = sin((vec3((8.357f * _e178)) / vec3<f32>(0.62f, 0.53f, 0.45f)));
    let _e183 = refl;
    let _e184 = refl;
    refl = (_e184 * _e183);
    let _e186 = refl;
    let _e187 = refl;
    let _e190 = d;
    refl = mix(_e186, vec3(dot(_e187, vec3<f32>(0.3333f, 0.3333f, 0.3333f))), vec3((0.65f * smoothstep(0.35f, 0.85f, _e190))));
    let _e195 = h;
    clear = (1f - smoothstep(0f, 0.3f, _e195));
    let _e199 = uniforms.iridescence;
    let _e200 = p_2;
    let _e203 = clear;
    film = ((_e199 * smoothstep(0f, 0.35f, _e200)) * (1f - _e203));
    let _e206 = (*uv_3);
    param_14 = _e206;
    let _e207 = oa;
    param_15 = _e207;
    let _e208 = toUv((&param_14), (&param_15));
    param_16 = _e208;
    let _e209 = getFromColor((&param_16));
    a_1 = _e209;
    let _e210 = (*uv_3);
    param_17 = _e210;
    let _e211 = ob;
    param_18 = _e211;
    let _e212 = toUv((&param_17), (&param_18));
    param_19 = _e212;
    let _e213 = getToColor((&param_19));
    b_1 = _e213;
    let _e214 = a_1;
    let _e217 = a_1[3u];
    let _e218 = (_e214.xyz * _e217);
    let _e220 = a_1[3u];
    let _e225 = b_1;
    let _e228 = b_1[3u];
    let _e229 = (_e225.xyz * _e228);
    let _e231 = b_1[3u];
    let _e236 = clear;
    c = mix(vec4<f32>(_e218.x, _e218.y, _e218.z, _e220), vec4<f32>(_e229.x, _e229.y, _e229.z, _e231), vec4(_e236));
    let _e240 = c[3u];
    if (_e240 > 0f) {
        let _e242 = c;
        let _e245 = c[3u];
        local = (_e242.xyz / vec3(_e245));
    } else {
        local = vec3<f32>(0f, 0f, 0f);
    }
    let _e248 = local;
    c[0u] = _e248.x;
    c[1u] = _e248.y;
    c[2u] = _e248.z;
    let _e255 = c;
    let _e257 = refl;
    let _e261 = d;
    let _e266 = refl;
    tint = ((_e255.xyz * mix(vec3<f32>(1f, 1f, 1f), (vec3(0.6f) + (_e257 * 0.75f)), vec3(smoothstep(0.08f, 0.3f, _e261)))) + (_e266 * 0.14f));
    let _e269 = c;
    let _e271 = tint;
    let _e272 = film;
    let _e274 = mix(_e269.xyz, _e271, vec3(_e272));
    c[0u] = _e274.x;
    c[1u] = _e274.y;
    c[2u] = _e274.z;
    let _e281 = c;
    return _e281;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.swirl = params.swirl;
    uniforms.iridescence = params.iridescence;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
