// Adapted from gl-transitions@3.7.0 (OutlineFill)
struct Params {
    reach: f32,
    threshold: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    reach: f32,
    threshold: f32,
}

var<private> uniforms: GlUniforms;


fn getFromColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn fold(v: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e52 = (*v);
    let _e53 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e52 - (floor((_e52 / _e53)) * _e53)))));
}

fn gl_hash(v_1: ptr<function, vec2<f32>>) -> f32 {
    var v3_: vec3<f32>;

    let _e53 = (*v_1);
    v3_ = fract((_e53.xyx * 0.1031f));
    let _e57 = v3_;
    let _e58 = v3_;
    let _e63 = v3_;
    v3_ = (_e63 + vec3(dot(_e57, (_e58.yzx + vec3(33.33f)))));
    let _e67 = v3_[0u];
    let _e69 = v3_[1u];
    let _e72 = v3_[2u];
    return fract(((_e67 + _e69) * _e72));
}

fn vnoise(v_2: ptr<function, vec2<f32>>) -> f32 {
    var i: vec2<f32>;
    var f: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;

    let _e58 = (*v_2);
    i = floor(_e58);
    let _e60 = (*v_2);
    f = fract(_e60);
    let _e62 = f;
    let _e63 = f;
    let _e65 = f;
    f = ((_e62 * _e63) * (vec2(3f) - (_e65 * 2f)));
    let _e70 = i;
    param = _e70;
    let _e71 = gl_hash((&param));
    let _e72 = i;
    param_1 = (_e72 + vec2<f32>(1f, 0f));
    let _e74 = gl_hash((&param_1));
    let _e76 = f[0u];
    let _e78 = i;
    param_2 = (_e78 + vec2<f32>(0f, 1f));
    let _e80 = gl_hash((&param_2));
    let _e81 = i;
    param_3 = (_e81 + vec2<f32>(1f, 1f));
    let _e83 = gl_hash((&param_3));
    let _e85 = f[0u];
    let _e88 = f[1u];
    return mix(mix(_e71, _e74, _e76), mix(_e80, _e83, _e85), _e88);
}

fn gl_luma(c: ptr<function, vec4<f32>>) -> f32 {
    let _e52 = (*c);
    let _e56 = (*c)[3u];
    let _e59 = (*c)[3u];
    return ((dot(_e52.xyz, vec3<f32>(0.299f, 0.587f, 0.114f)) * _e56) + (0.3f * (1f - _e59)));
}

fn getToColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var b: vec4<f32>;
    var param_4: vec2<f32>;
    var l0_: f32;
    var param_5: vec4<f32>;
    var th: f32;
    var e: f32;
    var front: f32;
    var m: f32;
    var wet: f32;
    var diff: f32;
    var spin: f32;
    var param_6: vec2<f32>;
    var dir: vec2<f32>;
    var turn: mat2x2<f32>;
    var i_1: i32;
    var f_1: f32;
    var r: f32;
    var l: f32;
    var param_7: vec2<f32>;
    var param_8: vec2<f32>;
    var param_9: vec4<f32>;
    var hit: f32;
    var rim: f32;
    var param_10: vec2<f32>;

    let _e76 = (*uv_2);
    param_4 = _e76;
    let _e77 = getToColor((&param_4));
    b = _e77;
    let _e78 = b;
    param_5 = _e78;
    let _e79 = gl_luma((&param_5));
    l0_ = _e79;
    let _e81 = uniforms.threshold;
    th = mix(0.02f, 0.24f, clamp(_e81, 0f, 1f));
    let _e85 = uniforms.progress;
    let _e87 = uniforms.progress;
    let _e89 = uniforms.progress;
    let _e92 = uniforms.progress;
    e = mix(_e85, ((_e87 * _e89) * (3f - (2f * _e92))), 0.5f);
    let _e97 = e;
    front = mix(-0.1f, 1.12f, _e97);
    let _e99 = front;
    m = smoothstep(0.88f, 1.12f, _e99);
    let _e101 = front;
    wet = smoothstep(0.88f, 1.12f, (_e101 - 0.12f));
    diff = 0f;
    let _e104 = (*uv_2);
    let _e106 = uniforms.ratio;
    param_6 = ((_e104 * vec2<f32>(_e106, 1f)) * 6f);
    let _e110 = vnoise((&param_6));
    spin = (3.1416f * _e110);
    let _e112 = spin;
    let _e114 = spin;
    dir = vec2<f32>(cos(_e112), sin(_e114));
    turn = mat2x2<f32>(vec2<f32>(-0.73736f, 0.67549f), vec2<f32>(-0.67549f, -0.73736f));
    i_1 = 0i;
    loop {
        let _e117 = i_1;
        if (_e117 < 30i) {
            let _e119 = i_1;
            f_1 = ((f32(_e119) + 0.5f) / 30f);
            let _e123 = f_1;
            let _e125 = f_1;
            r = (0.01f + ((0.99f * _e123) * sqrt(_e125)));
            let _e129 = (*uv_2);
            let _e131 = uniforms.reach;
            let _e132 = r;
            let _e135 = dir[0u];
            let _e137 = uniforms.ratio;
            let _e140 = dir[1u];
            param_7 = (_e129 + (vec2<f32>((_e135 / _e137), _e140) * (_e131 * _e132)));
            let _e144 = fold((&param_7));
            param_8 = _e144;
            let _e145 = getToColor((&param_8));
            param_9 = _e145;
            let _e146 = gl_luma((&param_9));
            l = _e146;
            let _e147 = turn;
            let _e148 = dir;
            dir = (_e147 * _e148);
            let _e150 = diff;
            let _e151 = l;
            let _e152 = l0_;
            diff = mix(_e150, abs((_e151 - _e152)), 0.2f);
            let _e156 = th;
            let _e158 = th;
            let _e159 = diff;
            hit = smoothstep((_e156 * 0.3f), _e158, _e159);
            let _e161 = m;
            let _e162 = hit;
            let _e163 = r;
            let _e165 = r;
            let _e167 = front;
            m = max(_e161, (_e162 * smoothstep((_e163 - 0.1f), (_e165 + 0.1f), _e167)));
            let _e171 = wet;
            let _e172 = hit;
            let _e173 = r;
            let _e175 = r;
            let _e177 = front;
            wet = max(_e171, (_e172 * smoothstep((_e173 - 0.1f), (_e175 + 0.1f), (_e177 - 0.12f))));
            continue;
        } else {
            break;
        }
        continuing {
            let _e182 = i_1;
            i_1 = (_e182 + 1i);
        }
    }
    let _e184 = m;
    let _e185 = wet;
    let _e189 = uniforms.progress;
    rim = (max((_e184 - _e185), 0f) * (1f - smoothstep(0.8f, 1f, _e189)));
    let _e193 = rim;
    let _e196 = b;
    let _e198 = (_e196.xyz * (1f - (0.25f * _e193)));
    b[0u] = _e198.x;
    b[1u] = _e198.y;
    b[2u] = _e198.z;
    let _e205 = (*uv_2);
    param_10 = _e205;
    let _e206 = getFromColor((&param_10));
    let _e207 = b;
    let _e208 = m;
    return mix(_e206, _e207, vec4(_e208));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.reach = params.reach;
    uniforms.threshold = params.threshold;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
