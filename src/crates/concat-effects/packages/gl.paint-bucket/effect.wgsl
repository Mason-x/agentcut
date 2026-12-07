// Adapted from gl-transitions@3.7.0 (PaintBucket)
struct Params {
    seed_a_x: f32,
    seed_a_y: f32,
    seed_b_x: f32,
    seed_b_y: f32,
    hold: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    seedA: vec2<f32>,
    seedB: vec2<f32>,
    hold: f32,
}

var<private> uniforms: GlUniforms;


fn reach(d: ptr<function, f32>, here: ptr<function, vec3<f32>>, paint: ptr<function, vec3<f32>>) -> f32 {
    var lh: f32;
    var lp: f32;
    var t: f32;
    var c: f32;
    var a: f32;

    let _e54 = (*here);
    lh = dot(_e54, vec3<f32>(1f, 1f, 1f));
    let _e56 = (*paint);
    lp = dot(_e56, vec3<f32>(1f, 1f, 1f));
    let _e58 = (*here);
    let _e59 = lh;
    let _e63 = (*paint);
    let _e64 = lp;
    let _e71 = lh;
    let _e72 = lp;
    t = ((2.5f * length(((_e58 / vec3((_e59 + 0.15f))) - (_e63 / vec3((_e64 + 0.15f)))))) + (0.2f * abs((_e71 - _e72))));
    let _e77 = t;
    t = max((_e77 - 0.05f), 0f);
    let _e80 = t;
    let _e82 = t;
    c = min(((1.3f * _e80) / (_e82 + 0.3f)), 1f);
    let _e86 = (*d);
    let _e89 = uniforms.hold;
    let _e90 = c;
    let _e91 = (*d);
    let _e98 = (*d);
    a = ((0.85f * ((0.4f * _e86) + (_e89 * max((_e90 - (0.4f * _e91)), 0f)))) + (0.15f * _e98));
    let _e101 = a;
    let _e103 = uniforms.hold;
    return (_e101 / (0.49f + (0.51f * _e103)));
}

fn dist(p: ptr<function, vec2<f32>>, seed: ptr<function, vec2<f32>>) -> f32 {
    let _e48 = (*p);
    let _e49 = (*seed);
    let _e52 = uniforms.ratio;
    return length(((_e48 - _e49) * vec2<f32>(_e52, 1f)));
}

fn gap(p_1: ptr<function, vec2<f32>>) -> f32 {
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;

    let _e51 = (*p_1);
    param = _e51;
    let _e53 = uniforms.seedA;
    param_1 = _e53;
    let _e54 = dist((&param), (&param_1));
    let _e55 = (*p_1);
    param_2 = _e55;
    let _e57 = uniforms.seedB;
    param_3 = _e57;
    let _e58 = dist((&param_2), (&param_3));
    return min(_e54, _e58);
}

fn getToColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn smoothTo(uv_1: ptr<function, vec2<f32>>) -> vec3<f32> {
    var px: vec2<f32>;
    var c_1: vec3<f32>;
    var param_4: vec2<f32>;
    var g: vec2<f32>;
    var turn: mat2x2<f32>;
    var i: i32;
    var param_5: vec2<f32>;

    let _e55 = uniforms.ratio;
    px = vec2<f32>((0.008f / _e55), 0.008f);
    let _e58 = (*uv_1);
    param_4 = clamp(_e58, vec2(0f), vec2(1f));
    let _e62 = getToColor((&param_4));
    c_1 = _e62.xyz;
    g = vec2<f32>(1f, 0f);
    turn = mat2x2<f32>(vec2<f32>(0.5f, 0.8660254f), vec2<f32>(-0.8660254f, 0.5f));
    i = 0i;
    loop {
        let _e64 = i;
        if (_e64 < 6i) {
            let _e66 = (*uv_1);
            let _e67 = g;
            let _e68 = px;
            param_5 = clamp((_e66 + (_e67 * _e68)), vec2(0f), vec2(1f));
            let _e74 = getToColor((&param_5));
            let _e76 = c_1;
            c_1 = (_e76 + _e74.xyz);
            let _e78 = turn;
            let _e79 = g;
            g = (_e78 * _e79);
            continue;
        } else {
            break;
        }
        continuing {
            let _e81 = i;
            i = (_e81 + 1i);
        }
    }
    let _e83 = c_1;
    return (_e83 / vec3(7f));
}

fn getFromColor(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_2);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn gl_transition(uv_3: ptr<function, vec2<f32>>) -> vec4<f32> {
    var a_1: vec4<f32>;
    var param_6: vec2<f32>;
    var b: vec4<f32>;
    var param_7: vec2<f32>;
    var here_1: vec3<f32>;
    var param_8: vec2<f32>;
    var far: f32;
    var param_9: vec2<f32>;
    var param_10: vec2<f32>;
    var param_11: vec2<f32>;
    var param_12: vec2<f32>;
    var dA: f32;
    var param_13: vec2<f32>;
    var param_14: vec2<f32>;
    var dB: f32;
    var param_15: vec2<f32>;
    var param_16: vec2<f32>;
    var arrive: f32;
    var param_17: vec2<f32>;
    var param_18: f32;
    var param_19: vec3<f32>;
    var param_20: vec3<f32>;
    var param_21: vec2<f32>;
    var param_22: f32;
    var param_23: vec3<f32>;
    var param_24: vec3<f32>;
    var d_1: f32;
    var front: f32;
    var m: f32;
    var rim: f32;

    let _e77 = (*uv_3);
    param_6 = _e77;
    let _e78 = getFromColor((&param_6));
    a_1 = _e78;
    let _e79 = (*uv_3);
    param_7 = _e79;
    let _e80 = getToColor((&param_7));
    b = _e80;
    let _e81 = (*uv_3);
    param_8 = _e81;
    let _e82 = smoothTo((&param_8));
    here_1 = _e82;
    param_9 = vec2<f32>(0f, 0f);
    let _e83 = gap((&param_9));
    param_10 = vec2<f32>(1f, 1f);
    let _e84 = gap((&param_10));
    param_11 = vec2<f32>(0f, 1f);
    let _e86 = gap((&param_11));
    param_12 = vec2<f32>(1f, 0f);
    let _e87 = gap((&param_12));
    far = max(max(_e83, _e84), max(_e86, _e87));
    let _e90 = (*uv_3);
    param_13 = _e90;
    let _e92 = uniforms.seedA;
    param_14 = _e92;
    let _e93 = dist((&param_13), (&param_14));
    let _e94 = far;
    dA = (_e93 / _e94);
    let _e96 = (*uv_3);
    param_15 = _e96;
    let _e98 = uniforms.seedB;
    param_16 = _e98;
    let _e99 = dist((&param_15), (&param_16));
    let _e100 = far;
    dB = (_e99 / _e100);
    let _e103 = uniforms.seedA;
    param_17 = _e103;
    let _e104 = smoothTo((&param_17));
    let _e105 = dA;
    param_18 = _e105;
    let _e106 = here_1;
    param_19 = _e106;
    param_20 = _e104;
    let _e107 = reach((&param_18), (&param_19), (&param_20));
    let _e109 = uniforms.seedB;
    param_21 = _e109;
    let _e110 = smoothTo((&param_21));
    let _e111 = dB;
    param_22 = _e111;
    let _e112 = here_1;
    param_23 = _e112;
    param_24 = _e110;
    let _e113 = reach((&param_22), (&param_23), (&param_24));
    arrive = min(_e107, _e113);
    let _e115 = dA;
    let _e116 = dB;
    d_1 = min(min(_e115, _e116), 1f);
    let _e119 = arrive;
    let _e120 = d_1;
    let _e121 = d_1;
    let _e125 = uniforms.hold;
    arrive = min(_e119, mix(_e120, (0.5f + (0.5f * _e121)), _e125));
    let _e129 = uniforms.progress;
    let _e131 = uniforms.progress;
    front = mix(-0.025f, 1.025f, (_e129 + (0.07f * sin((6.2831855f * _e131)))));
    let _e137 = front;
    let _e139 = front;
    let _e140 = arrive;
    m = (1f - smoothstep((_e137 - 0.025f), _e139, _e140));
    let _e143 = m;
    let _e144 = front;
    let _e145 = arrive;
    let _e151 = uniforms.progress;
    rim = ((_e143 * (1f - smoothstep(0f, 0.04f, (_e144 - _e145)))) * (1f - _e151));
    let _e154 = a_1;
    let _e155 = b;
    let _e157 = rim;
    let _e160 = mix(_e155.xyz, vec3<f32>(1f, 1f, 1f), vec3((0.4f * _e157)));
    let _e162 = b[3u];
    let _e167 = m;
    return mix(_e154, vec4<f32>(_e160.x, _e160.y, _e160.z, _e162), vec4(_e167));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.seedA = vec2<f32>(params.seed_a_x, params.seed_a_y);
    uniforms.seedB = vec2<f32>(params.seed_b_x, params.seed_b_y);
    uniforms.hold = params.hold;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
