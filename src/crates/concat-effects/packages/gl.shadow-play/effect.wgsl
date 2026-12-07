// Adapted from gl-transitions@3.7.0 (ShadowPlay)
struct Params {
    softness: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    softness: f32,
}

var<private> uniforms: GlUniforms;


fn gl_luma(c: ptr<function, vec3<f32>>) -> f32 {
    let _e43 = (*c);
    return dot(_e43, vec3<f32>(0.299f, 0.587f, 0.114f));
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

fn occlusion(q: ptr<function, vec2<f32>>) -> f32 {
    var inside: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec3<f32>;

    let _e46 = (*q);
    let _e48 = (*q);
    inside = (step(vec2<f32>(0f, 0f), _e46) * step(_e48, vec2<f32>(1f, 1f)));
    let _e51 = (*q);
    param = _e51;
    let _e52 = getToColor((&param));
    param_1 = _e52.xyz;
    let _e54 = gl_luma((&param_1));
    let _e58 = inside[0u];
    let _e61 = inside[1u];
    return ((smoothstep(0.2f, 0.85f, (1f - _e54)) * _e58) * _e61);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p: f32;
    var d: f32;
    var m: f32;
    var r: f32;
    var asp: vec2<f32>;
    var sh: vec3<f32>;
    var k: i32;
    var a: f32;
    var o: vec2<f32>;
    var q_1: vec2<f32>;
    var s: f32;
    var i: i32;
    var b: f32;
    var param_2: vec2<f32>;
    var lamp: vec3<f32>;
    var strength: f32;
    var a_1: vec4<f32>;
    var param_3: vec2<f32>;
    var b_1: vec4<f32>;
    var param_4: vec2<f32>;
    var screen: vec3<f32>;
    var f: f32;
    var w: f32;
    var param_5: vec3<f32>;

    let _e68 = uniforms.progress;
    p = _e68;
    let _e69 = p;
    d = (1f - smoothstep(0f, 0.62f, _e69));
    let _e72 = d;
    let _e74 = d;
    m = (1f + ((0.9f * _e72) * _e74));
    let _e77 = d;
    let _e80 = uniforms.softness;
    r = ((0.04f * _e77) * _e80);
    let _e83 = uniforms.ratio;
    asp = vec2<f32>((1f / _e83), 1f);
    sh = vec3<f32>(0f, 0f, 0f);
    k = 0i;
    loop {
        let _e86 = k;
        if (_e86 < 3i) {
            let _e88 = k;
            let _e92 = d;
            a = (((6.2832f * f32(_e88)) / 3f) + (1.2f * _e92));
            let _e95 = a;
            let _e97 = a;
            let _e101 = d;
            let _e103 = asp;
            o = (((vec2<f32>(cos(_e95), sin(_e97)) * 0.09f) * _e101) * _e103);
            let _e105 = (*uv_2);
            let _e108 = o;
            let _e110 = m;
            q_1 = ((((_e105 - vec2(0.5f)) - _e108) / vec2(_e110)) + vec2(0.5f));
            s = 0f;
            i = 0i;
            loop {
                let _e115 = i;
                if (_e115 < 5i) {
                    let _e117 = i;
                    let _e120 = k;
                    b = ((2.4f * f32(_e117)) + f32(_e120));
                    let _e123 = q_1;
                    let _e124 = b;
                    let _e126 = b;
                    let _e129 = r;
                    let _e131 = i;
                    let _e136 = asp;
                    param_2 = (_e123 + (((vec2<f32>(cos(_e124), sin(_e126)) * _e129) * sqrt((f32(_e131) / 4f))) * _e136));
                    let _e139 = occlusion((&param_2));
                    let _e140 = s;
                    s = (_e140 + _e139);
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e142 = i;
                    i = (_e142 + 1i);
                }
            }
            let _e144 = k;
            let _e147 = k;
            let _e150 = k;
            lamp = vec3<f32>(select(0f, 1f, (_e144 == 0i)), select(0f, 1f, (_e147 == 1i)), select(0f, 1f, (_e150 == 2i)));
            let _e154 = lamp;
            let _e155 = s;
            let _e159 = sh;
            sh = (_e159 + ((_e154 * _e155) / vec3(5f)));
            continue;
        } else {
            break;
        }
        continuing {
            let _e161 = k;
            k = (_e161 + 1i);
        }
    }
    let _e163 = p;
    let _e165 = d;
    strength = (smoothstep(0f, 0.3f, _e163) * (0.85f - (0.25f * _e165)));
    let _e169 = (*uv_2);
    param_3 = _e169;
    let _e170 = getFromColor((&param_3));
    a_1 = _e170;
    let _e171 = (*uv_2);
    param_4 = _e171;
    let _e172 = getToColor((&param_4));
    b_1 = _e172;
    let _e173 = a_1;
    let _e175 = strength;
    let _e176 = sh;
    screen = (_e173.xyz * (vec3(1f) - (_e176 * _e175)));
    let _e181 = p;
    f = smoothstep(0.55f, 0.95f, _e181);
    let _e183 = f;
    let _e185 = b_1;
    param_5 = _e185.xyz;
    let _e187 = gl_luma((&param_5));
    let _e190 = f;
    w = clamp(((_e183 * 1.6f) - (((1f - _e187) * 0.6f) * (1f - _e190))), 0f, 1f);
    let _e195 = screen;
    let _e196 = b_1;
    let _e198 = w;
    let _e200 = mix(_e195, _e196.xyz, vec3(_e198));
    let _e202 = a_1[3u];
    let _e204 = b_1[3u];
    let _e205 = w;
    return vec4<f32>(_e200.x, _e200.y, _e200.z, mix(_e202, _e204, _e205));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.softness = params.softness;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
