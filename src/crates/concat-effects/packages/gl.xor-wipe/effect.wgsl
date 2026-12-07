// Adapted from gl-transitions@3.7.0 (XorWipe)
struct Params {
    rim: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    rim: f32,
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

fn ease(x: ptr<function, f32>) -> f32 {
    let _e41 = (*x);
    (*x) = clamp(_e41, 0f, 1f);
    let _e43 = (*x);
    let _e44 = (*x);
    let _e46 = (*x);
    return ((_e43 * _e44) * (3f - (2f * _e46)));
}

fn seed(i: ptr<function, i32>) -> vec2<f32> {
    var local: vec2<f32>;
    var local_1: vec2<f32>;
    var local_2: vec2<f32>;

    let _e44 = (*i);
    if (_e44 == 0i) {
        local = vec2<f32>(0.3f, 0.38f);
    } else {
        let _e46 = (*i);
        if (_e46 == 1i) {
            local_1 = vec2<f32>(0.74f, 0.62f);
        } else {
            let _e48 = (*i);
            if (_e48 == 2i) {
                local_2 = vec2<f32>(0.52f, 0.18f);
            } else {
                let _e50 = (*i);
                local_2 = select(vec2<f32>(0.86f, 0.22f), vec2<f32>(0.18f, 0.8f), vec2((_e50 == 3i)));
            }
            let _e54 = local_2;
            local_1 = _e54;
        }
        let _e55 = local_1;
        local = _e55;
    }
    let _e56 = local;
    return _e56;
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var a: vec2<f32>;
    var P: vec2<f32>;
    var par: f32;
    var shade: f32;
    var line: f32;
    var i_1: i32;
    var S: vec2<f32>;
    var param: i32;
    var r: f32;
    var param_1: f32;
    var d: f32;
    var born: f32;
    var c: f32;
    var k: f32;
    var col: vec4<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var env: f32;

    let _e60 = uniforms.ratio;
    a = vec2<f32>(_e60, 1f);
    let _e62 = (*uv_2);
    let _e63 = a;
    P = (_e62 * _e63);
    par = 1f;
    shade = 0f;
    line = 0f;
    i_1 = 0i;
    loop {
        let _e65 = i_1;
        if (_e65 < 5i) {
            let _e67 = i_1;
            param = _e67;
            let _e68 = seed((&param));
            let _e69 = a;
            S = (_e68 * _e69);
            let _e71 = S;
            let _e72 = a;
            let _e73 = S;
            let _e79 = uniforms.rim;
            let _e82 = uniforms.progress;
            let _e83 = i_1;
            param_1 = ((_e82 - (f32(_e83) * 0.12f)) / 0.52f);
            let _e88 = ease((&param_1));
            r = (((length(max(_e71, (_e72 - _e73))) + 0.01f) + _e79) * _e88);
            let _e90 = r;
            let _e91 = P;
            let _e92 = S;
            d = (_e90 - length((_e91 - _e92)));
            let _e96 = r;
            born = min((_e96 * 300f), 1f);
            let _e99 = d;
            let _e103 = born;
            c = (clamp(((_e99 * 300f) + 0.5f), 0f, 1f) * _e103);
            let _e105 = c;
            let _e108 = par;
            par = (_e108 * (1f - (2f * _e105)));
            let _e111 = uniforms.rim;
            let _e112 = r;
            let _e116 = d;
            k = (1f - smoothstep(0f, (min(_e111, (0.5f * _e112)) + 0.0001f), _e116));
            let _e119 = c;
            let _e120 = k;
            let _e122 = k;
            let _e124 = shade;
            shade = (_e124 + ((_e119 * _e120) * _e122));
            let _e126 = d;
            let _e132 = born;
            let _e134 = line;
            line = (_e134 + (max((1f - ((abs(_e126) * 300f) * 0.5f)), 0f) * _e132));
            continue;
        } else {
            break;
        }
        continuing {
            let _e136 = i_1;
            i_1 = (_e136 + 1i);
        }
    }
    let _e138 = (*uv_2);
    param_2 = _e138;
    let _e139 = getFromColor((&param_2));
    let _e140 = (*uv_2);
    param_3 = _e140;
    let _e141 = getToColor((&param_3));
    let _e142 = par;
    col = mix(_e139, _e141, vec4((0.5f - (0.5f * _e142))));
    let _e148 = uniforms.progress;
    let _e151 = uniforms.progress;
    env = ((4f * _e148) * (1f - _e151));
    let _e154 = shade;
    let _e157 = env;
    let _e160 = col;
    let _e162 = (_e160.xyz * (1f - ((0.35f * min(_e154, 1f)) * _e157)));
    col[0u] = _e162.x;
    col[1u] = _e162.y;
    col[2u] = _e162.z;
    let _e169 = col;
    let _e171 = line;
    let _e174 = env;
    let _e177 = mix(_e169.xyz, vec3<f32>(1f, 1f, 1f), vec3(((0.35f * min(_e171, 1f)) * _e174)));
    col[0u] = _e177.x;
    col[1u] = _e177.y;
    col[2u] = _e177.z;
    let _e184 = col;
    return _e184;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.rim = params.rim;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
