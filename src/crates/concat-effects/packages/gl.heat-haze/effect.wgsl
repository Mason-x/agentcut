// Adapted from gl-transitions@3.7.0 (HeatHaze)
struct Params {
    strength: f32,
    scale: f32,
    speed: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    strength: f32,
    scale: f32,
    speed: f32,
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

fn mirror(v: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e45 = (*v);
    let _e46 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e45 - (floor((_e45 / _e46)) * _e46)))));
}

fn hash12(v_1: ptr<function, vec2<f32>>) -> f32 {
    var v3_: vec3<f32>;

    let _e46 = (*v_1);
    v3_ = fract((_e46.xyx * 0.1031f));
    let _e50 = v3_;
    let _e51 = v3_;
    let _e56 = v3_;
    v3_ = (_e56 + vec3(dot(_e50, (_e51.yzx + vec3(33.33f)))));
    let _e60 = v3_[0u];
    let _e62 = v3_[1u];
    let _e65 = v3_[2u];
    return fract(((_e60 + _e62) * _e65));
}

fn vnoise(v_2: ptr<function, vec2<f32>>) -> f32 {
    var i: vec2<f32>;
    var f: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;

    let _e51 = (*v_2);
    i = floor(_e51);
    let _e53 = (*v_2);
    f = fract(_e53);
    let _e55 = f;
    let _e56 = f;
    let _e58 = f;
    f = ((_e55 * _e56) * (vec2(3f) - (_e58 * 2f)));
    let _e63 = i;
    param = _e63;
    let _e64 = hash12((&param));
    let _e65 = i;
    param_1 = (_e65 + vec2<f32>(1f, 0f));
    let _e67 = hash12((&param_1));
    let _e69 = f[0u];
    let _e71 = i;
    param_2 = (_e71 + vec2<f32>(0f, 1f));
    let _e73 = hash12((&param_2));
    let _e74 = i;
    param_3 = (_e74 + vec2<f32>(1f, 1f));
    let _e76 = hash12((&param_3));
    let _e78 = f[0u];
    let _e81 = f[1u];
    return mix(mix(_e64, _e67, _e69), mix(_e73, _e76, _e78), _e81);
}

fn fbm(v_3: ptr<function, vec2<f32>>) -> f32 {
    var sum: f32;
    var amp: f32;
    var i_1: i32;
    var param_4: vec2<f32>;

    sum = 0f;
    amp = 0.5f;
    i_1 = 0i;
    loop {
        let _e49 = i_1;
        if (_e49 < 4i) {
            let _e51 = amp;
            let _e52 = (*v_3);
            param_4 = _e52;
            let _e53 = vnoise((&param_4));
            let _e55 = sum;
            sum = (_e55 + (_e51 * _e53));
            let _e57 = (*v_3);
            (*v_3) = ((mat2x2<f32>(vec2<f32>(1.6f, 1.2f), vec2<f32>(-1.2f, 1.6f)) * _e57) + vec2(5.3f));
            let _e61 = amp;
            amp = (_e61 * 0.5f);
            continue;
        } else {
            break;
        }
        continuing {
            let _e63 = i_1;
            i_1 = (_e63 + 1i);
        }
    }
    let _e65 = sum;
    return (((_e65 / 0.9375f) - 0.5f) * 3f);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p: f32;
    var amount: f32;
    var t: f32;
    var q: vec2<f32>;
    var w: vec2<f32>;
    var param_5: vec2<f32>;
    var param_6: vec2<f32>;
    var offset: vec2<f32>;
    var param_7: vec2<f32>;
    var param_8: vec2<f32>;
    var ground: f32;
    var d: vec2<f32>;
    var param_9: vec2<f32>;
    var m: f32;
    var param_10: vec2<f32>;
    var param_11: vec2<f32>;
    var a: vec4<f32>;
    var param_12: vec2<f32>;
    var b: vec4<f32>;
    var param_13: vec2<f32>;
    var c: vec4<f32>;
    var local: vec4<f32>;

    let _e68 = uniforms.progress;
    p = _e68;
    let _e69 = p;
    amount = sin((3.1415927f * _e69));
    let _e72 = p;
    let _e74 = uniforms.speed;
    t = (_e72 * _e74);
    let _e77 = (*uv_2)[0u];
    let _e79 = uniforms.ratio;
    let _e82 = (*uv_2)[1u];
    let _e86 = uniforms.scale;
    q = (vec2<f32>((_e77 * _e79), (_e82 * 2.5f)) * _e86);
    let _e88 = t;
    let _e90 = uniforms.scale;
    let _e93 = q[1u];
    q[1u] = (_e93 - (_e88 * _e90));
    let _e96 = q;
    let _e98 = t;
    param_5 = ((_e96 * 0.35f) + vec2<f32>(0f, _e98));
    let _e101 = fbm((&param_5));
    let _e102 = q;
    let _e104 = t;
    param_6 = ((_e102 * 0.35f) + vec2<f32>(7.1f, -(_e104)));
    let _e108 = fbm((&param_6));
    w = vec2<f32>(_e101, _e108);
    let _e110 = w;
    let _e112 = q;
    q = (_e112 + (_e110 * 1.5f));
    let _e114 = q;
    param_7 = _e114;
    let _e115 = fbm((&param_7));
    let _e116 = q;
    param_8 = (_e116 + vec2<f32>(3.7f, 1.9f));
    let _e118 = fbm((&param_8));
    offset = vec2<f32>(_e115, (0.5f * _e118));
    let _e122 = (*uv_2)[1u];
    ground = mix(1f, 0.3f, _e122);
    let _e125 = uniforms.strength;
    let _e126 = amount;
    let _e128 = ground;
    let _e131 = uniforms.ratio;
    let _e135 = offset;
    offset = (_e135 * (vec2<f32>((1f / _e131), 1f) * ((_e125 * _e126) * _e128)));
    let _e137 = (*uv_2);
    let _e138 = offset;
    param_9 = (_e137 + _e138);
    let _e140 = mirror((&param_9));
    d = _e140;
    let _e141 = p;
    m = smoothstep(0.3f, 0.7f, _e141);
    let _e143 = m;
    if (_e143 <= 0f) {
        let _e145 = d;
        param_10 = _e145;
        let _e146 = getFromColor((&param_10));
        return _e146;
    }
    let _e147 = m;
    if (_e147 >= 1f) {
        let _e149 = d;
        param_11 = _e149;
        let _e150 = getToColor((&param_11));
        return _e150;
    }
    let _e151 = d;
    param_12 = _e151;
    let _e152 = getFromColor((&param_12));
    a = _e152;
    let _e153 = d;
    param_13 = _e153;
    let _e154 = getToColor((&param_13));
    b = _e154;
    let _e155 = a;
    let _e158 = a[3u];
    let _e159 = (_e155.xyz * _e158);
    let _e161 = a[3u];
    let _e166 = b;
    let _e169 = b[3u];
    let _e170 = (_e166.xyz * _e169);
    let _e172 = b[3u];
    let _e177 = m;
    c = mix(vec4<f32>(_e159.x, _e159.y, _e159.z, _e161), vec4<f32>(_e170.x, _e170.y, _e170.z, _e172), vec4(_e177));
    let _e181 = c[3u];
    if (_e181 > 0f) {
        let _e183 = c;
        let _e186 = c[3u];
        let _e188 = (_e183.xyz / vec3(_e186));
        let _e190 = c[3u];
        local = vec4<f32>(_e188.x, _e188.y, _e188.z, _e190);
    } else {
        local = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e195 = local;
    return _e195;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.strength = params.strength;
    uniforms.scale = params.scale;
    uniforms.speed = params.speed;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
