// Adapted from gl-transitions@3.7.0 (Denoise)
struct Params {
    steps: f32,
    grain: f32,
    strength: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    steps: f32,
    grain: f32,
    strength: f32,
}

var<private> uniforms: GlUniforms;


fn mirror(v: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e40 = (*v);
    let _e41 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e40 - (floor((_e40 / _e41)) * _e41)))));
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

fn hash3(p: ptr<function, vec3<f32>>) -> vec3<f32> {
    let _e40 = (*p);
    (*p) = fract((_e40 * vec3<f32>(0.1031f, 0.103f, 0.0973f)));
    let _e43 = (*p);
    let _e44 = (*p);
    let _e49 = (*p);
    (*p) = (_e49 + vec3(dot(_e43, (_e44.yxz + vec3(33.33f)))));
    let _e52 = (*p);
    let _e54 = (*p);
    let _e57 = (*p);
    return fract(((_e52.xxy + _e54.yxx) * _e57.zyx));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var sigma: f32;
    var signal: f32;
    var m: f32;
    var r: f32;
    var cell: vec2<f32>;
    var spin: f32;
    var param: vec3<f32>;
    var a0_: vec4<f32>;
    var param_1: vec2<f32>;
    var b0_: vec4<f32>;
    var param_2: vec2<f32>;
    var a: vec4<f32>;
    var b: vec4<f32>;
    var i: i32;
    var fi: f32;
    var t: f32;
    var s: vec2<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<f32>;
    var param_5: vec2<f32>;
    var x0_: vec4<f32>;
    var k: f32;
    var n: vec3<f32>;
    var param_6: vec3<f32>;
    var param_7: vec3<f32>;
    var param_8: vec3<f32>;
    var x: vec3<f32>;

    let _e68 = uniforms.strength;
    let _e70 = uniforms.progress;
    sigma = (_e68 * sin((3.1415927f * _e70)));
    let _e74 = sigma;
    let _e75 = sigma;
    signal = sqrt(max((1f - (_e74 * _e75)), 0f));
    let _e81 = uniforms.progress;
    m = smoothstep(0.18f, 0.74f, _e81);
    let _e83 = sigma;
    let _e85 = sigma;
    r = ((0.12f * _e83) * _e85);
    let _e87 = (*uv_2);
    let _e89 = uniforms.ratio;
    let _e93 = uniforms.grain;
    cell = floor(((_e87 * vec2<f32>(_e89, 1f)) * _e93));
    let _e96 = cell;
    param = vec3<f32>(_e96.x, _e96.y, -5f);
    let _e100 = hash3((&param));
    spin = (6.2831855f * _e100.x);
    let _e103 = (*uv_2);
    param_1 = _e103;
    let _e104 = getFromColor((&param_1));
    a0_ = _e104;
    let _e105 = (*uv_2);
    param_2 = _e105;
    let _e106 = getToColor((&param_2));
    b0_ = _e106;
    let _e107 = a0_;
    a = _e107;
    let _e108 = b0_;
    b = _e108;
    i = 1i;
    loop {
        let _e109 = i;
        if (_e109 < 13i) {
            let _e111 = i;
            fi = f32(_e111);
            let _e113 = fi;
            let _e115 = spin;
            t = ((_e113 * 2.39996f) + _e115);
            let _e117 = (*uv_2);
            let _e118 = r;
            let _e119 = fi;
            let _e123 = t;
            let _e126 = uniforms.ratio;
            let _e128 = t;
            param_3 = (_e117 + (vec2<f32>((cos(_e123) / _e126), sin(_e128)) * (_e118 * sqrt((_e119 / 12f)))));
            let _e133 = mirror((&param_3));
            s = _e133;
            let _e134 = s;
            param_4 = _e134;
            let _e135 = getFromColor((&param_4));
            let _e136 = a;
            a = (_e136 + _e135);
            let _e138 = s;
            param_5 = _e138;
            let _e139 = getToColor((&param_5));
            let _e140 = b;
            b = (_e140 + _e139);
            continue;
        } else {
            break;
        }
        continuing {
            let _e142 = i;
            i = (_e142 + 1i);
        }
    }
    let _e144 = a;
    let _e145 = b;
    let _e146 = m;
    x0_ = (mix(_e144, _e145, vec4(_e146)) / vec4(13f));
    let _e152 = uniforms.progress;
    let _e154 = uniforms.steps;
    k = floor((_e152 * _e154));
    let _e157 = cell;
    let _e158 = k;
    param_6 = vec3<f32>(_e157.x, _e157.y, _e158);
    let _e162 = hash3((&param_6));
    let _e163 = cell;
    let _e165 = (_e163 + vec2(17f));
    let _e166 = k;
    param_7 = vec3<f32>(_e165.x, _e165.y, (_e166 + 3.1f));
    let _e171 = hash3((&param_7));
    let _e173 = cell;
    let _e175 = (_e173 - vec2(9f));
    let _e176 = k;
    param_8 = vec3<f32>(_e175.x, _e175.y, (_e176 + 7.7f));
    let _e181 = hash3((&param_8));
    n = (((_e162 + _e171) + _e181) - vec3(1.5f));
    let _e185 = signal;
    let _e186 = x0_;
    let _e192 = sigma;
    let _e194 = n;
    x = ((((_e186.xyz * 2f) - vec3(1f)) * _e185) + (_e194 * (_e192 * 1.1f)));
    let _e197 = x;
    let _e203 = clamp(((_e197 * 0.5f) + vec3(0.5f)), vec3(0f), vec3(1f));
    let _e205 = x0_[3u];
    return vec4<f32>(_e203.x, _e203.y, _e203.z, _e205);
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.steps = params.steps;
    uniforms.grain = params.grain;
    uniforms.strength = params.strength;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
