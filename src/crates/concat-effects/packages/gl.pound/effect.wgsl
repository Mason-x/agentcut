// Adapted from gl-transitions@3.7.0 (Pound)
struct Params {
    blows: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    blows: f32,
}

var<private> uniforms: GlUniforms;


fn hash21(p: ptr<function, vec2<f32>>) -> f32 {
    var q: vec3<f32>;

    let _e49 = (*p);
    q = fract((_e49.xyx * 0.1031f));
    let _e53 = q;
    let _e54 = q;
    let _e59 = q;
    q = (_e59 + vec3(dot(_e53, (_e54.yzx + vec3(33.33f)))));
    let _e63 = q[0u];
    let _e65 = q[1u];
    let _e68 = q[2u];
    return fract(((_e63 + _e65) * _e68));
}

fn noise(p_1: ptr<function, vec2<f32>>) -> f32 {
    var i: vec2<f32>;
    var f: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;

    let _e54 = (*p_1);
    i = floor(_e54);
    let _e56 = (*p_1);
    f = fract(_e56);
    let _e58 = f;
    let _e59 = f;
    let _e61 = f;
    f = ((_e58 * _e59) * (vec2(3f) - (_e61 * 2f)));
    let _e66 = i;
    param = _e66;
    let _e67 = hash21((&param));
    let _e68 = i;
    param_1 = (_e68 + vec2<f32>(1f, 0f));
    let _e70 = hash21((&param_1));
    let _e72 = f[0u];
    let _e74 = i;
    param_2 = (_e74 + vec2<f32>(0f, 1f));
    let _e76 = hash21((&param_2));
    let _e77 = i;
    param_3 = (_e77 + vec2(1f));
    let _e80 = hash21((&param_3));
    let _e82 = f[0u];
    let _e85 = f[1u];
    return mix(mix(_e67, _e70, _e72), mix(_e76, _e80, _e82), _e85);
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

fn hash11(p_2: ptr<function, f32>) -> f32 {
    let _e48 = (*p_2);
    (*p_2) = fract((_e48 * 0.1031f));
    let _e51 = (*p_2);
    let _e53 = (*p_2);
    (*p_2) = (_e53 * (_e51 + 33.33f));
    let _e55 = (*p_2);
    let _e56 = (*p_2);
    let _e58 = (*p_2);
    (*p_2) = (_e58 * (_e55 + _e56));
    let _e60 = (*p_2);
    return fract(_e60);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var t: f32;
    var n: f32;
    var p_3: vec2<f32>;
    var area: f32;
    var jolt: f32;
    var i_1: i32;
    var k: f32;
    var t0_: f32;
    var s: f32;
    var hit: f32;
    var c: vec2<f32>;
    var R: f32;
    var param_4: f32;
    var d: vec2<f32>;
    var sc: f32;
    var a: vec4<f32>;
    var param_5: vec2<f32>;
    var b: vec4<f32>;
    var param_6: vec2<f32>;
    var pores: f32;
    var param_7: vec2<f32>;
    var param_8: vec2<f32>;
    var thin: f32;

    let _e72 = uniforms.progress;
    t = _e72;
    let _e74 = uniforms.blows;
    n = clamp(floor(_e74), 1f, 8f);
    let _e78 = (*uv_2)[0u];
    let _e80 = uniforms.ratio;
    let _e83 = (*uv_2)[1u];
    p_3 = vec2<f32>((_e78 * _e80), _e83);
    area = 1f;
    jolt = 0f;
    i_1 = 0i;
    loop {
        let _e85 = i_1;
        if (_e85 < 8i) {
            let _e87 = i_1;
            k = f32((7i - _e87));
            let _e90 = k;
            let _e91 = n;
            if (_e90 < _e91) {
                let _e93 = k;
                let _e95 = n;
                t0_ = (0.06f + ((0.7f * _e93) / _e95));
                let _e98 = t;
                let _e99 = t0_;
                s = clamp(((_e98 - _e99) / 0.05f), 0f, 1f);
                let _e103 = s;
                let _e104 = s;
                hit = (_e103 * (1f + (0.5f * sin((3.14159f * _e104)))));
                let _e110 = s;
                let _e111 = s;
                let _e114 = jolt;
                jolt = (_e114 + (_e110 * (1f - _e111)));
                let _e116 = k;
                let _e123 = uniforms.ratio;
                let _e125 = k;
                c = vec2<f32>(((0.2f + (0.6f * fract((0.31f + (_e116 * 0.618f))))) * _e123), (0.22f + (0.56f * fract((0.77f + (_e125 * 0.4142f))))));
                let _e132 = k;
                param_4 = ((_e132 * 5.7f) + 2f);
                let _e135 = hash11((&param_4));
                let _e138 = k;
                let _e140 = n;
                R = ((0.2f + (0.1f * _e135)) + ((0.3f * _e138) / _e140));
                let _e143 = p_3;
                let _e144 = c;
                d = (_e143 - _e144);
                let _e146 = hit;
                let _e148 = d;
                let _e149 = d;
                let _e152 = R;
                let _e153 = R;
                sc = (1f - ((0.5f * _e146) * exp((-(dot(_e148, _e149)) / (_e152 * _e153)))));
                let _e159 = sc;
                let _e160 = sc;
                let _e162 = area;
                area = (_e162 * (_e159 * _e160));
                let _e164 = c;
                let _e165 = d;
                let _e166 = sc;
                p_3 = (_e164 + (_e165 * _e166));
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e169 = i_1;
            i_1 = (_e169 + 1i);
        }
    }
    let _e171 = jolt;
    let _e174 = p_3[1u];
    p_3[1u] = (_e174 + (0.02f * _e171));
    let _e178 = p_3[0u];
    let _e180 = uniforms.ratio;
    let _e183 = p_3[1u];
    param_5 = vec2<f32>((_e178 / _e180), (1f - abs((1f - _e183))));
    let _e188 = getFromColor((&param_5));
    a = _e188;
    let _e189 = (*uv_2);
    param_6 = _e189;
    let _e190 = getToColor((&param_6));
    b = _e190;
    let _e191 = p_3;
    param_7 = (_e191 * 22f);
    let _e193 = noise((&param_7));
    let _e195 = p_3;
    param_8 = ((_e195 * 47f) + vec2(3f));
    let _e199 = noise((&param_8));
    pores = ((0.6f * _e193) + (0.4f * _e199));
    let _e202 = area;
    let _e206 = t;
    thin = (clamp(((0.8f - _e202) * 1.6f), 0f, 1f) + (smoothstep(0.7f, 1f, _e206) * 1.2f));
    let _e210 = a;
    let _e211 = b;
    let _e212 = pores;
    let _e214 = pores;
    let _e216 = thin;
    return mix(_e210, _e211, vec4(smoothstep((_e212 - 0.04f), (_e214 + 0.04f), (_e216 - 0.05f))));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.blows = params.blows;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
