// Adapted from gl-transitions@3.7.0 (Torsion)
struct Params {
    rings: f32,
    turn: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    rings: f32,
    turn: f32,
}

var<private> uniforms: GlUniforms;


fn getToColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn premultiply(c: ptr<function, vec4<f32>>) -> vec4<f32> {
    let _e36 = (*c);
    let _e39 = (*c)[3u];
    let _e40 = (_e36.xyz * _e39);
    let _e42 = (*c)[3u];
    return vec4<f32>(_e40.x, _e40.y, _e40.z, _e42);
}

fn getFromColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn fold(p: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e36 = (*p);
    let _e37 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e36 - (floor((_e36 / _e37)) * _e37)))));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var asp: vec2<f32>;
    var env: f32;
    var level: f32;
    var sum: vec4<f32>;
    var i: i32;
    var o: vec2<f32>;
    var x: vec2<f32>;
    var ph: f32;
    var a: f32;
    var c_1: f32;
    var s: f32;
    var q: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec4<f32>;
    var param_3: vec2<f32>;
    var param_4: vec4<f32>;

    let _e54 = uniforms.ratio;
    asp = vec2<f32>(_e54, 1f);
    let _e57 = uniforms.progress;
    let _e60 = uniforms.progress;
    env = (smoothstep(0f, 0.4f, _e57) * (1f - smoothstep(0.6f, 1f, _e60)));
    let _e65 = uniforms.progress;
    level = ((2.6f * smoothstep(0.1f, 0.9f, _e65)) - 1.3f);
    sum = vec4<f32>(0f, 0f, 0f, 0f);
    i = 0i;
    loop {
        let _e69 = i;
        if (_e69 < 8i) {
            let _e71 = i;
            o = (fract((vec2<f32>(0.754878f, 0.56984f) * (f32(_e71) + 0.5f))) - vec2(0.5f));
            let _e78 = (*uv_2);
            let _e81 = asp;
            let _e83 = o;
            let _e84 = env;
            x = (((_e78 - vec2(0.5f)) * _e81) + ((_e83 * _e84) / vec2(450f)));
            let _e90 = uniforms.rings;
            let _e91 = x;
            let _e95 = uniforms.progress;
            ph = (6.2831855f * ((_e90 * length(_e91)) - (2.5f * _e95)));
            let _e100 = uniforms.turn;
            let _e101 = env;
            let _e103 = ph;
            a = ((_e100 * _e101) * sin(_e103));
            let _e106 = a;
            c_1 = cos(_e106);
            let _e108 = a;
            s = sin(_e108);
            let _e110 = c_1;
            let _e112 = x[0u];
            let _e114 = s;
            let _e116 = x[1u];
            let _e119 = s;
            let _e121 = x[0u];
            let _e123 = c_1;
            let _e125 = x[1u];
            let _e129 = asp;
            param = ((vec2<f32>(((_e110 * _e112) - (_e114 * _e116)), ((_e119 * _e121) + (_e123 * _e125))) / _e129) + vec2(0.5f));
            let _e133 = fold((&param));
            q = _e133;
            let _e134 = q;
            param_1 = _e134;
            let _e135 = getFromColor((&param_1));
            param_2 = _e135;
            let _e136 = premultiply((&param_2));
            let _e137 = q;
            param_3 = _e137;
            let _e138 = getToColor((&param_3));
            param_4 = _e138;
            let _e139 = premultiply((&param_4));
            let _e140 = level;
            let _e141 = ph;
            let _e147 = sum;
            sum = (_e147 + mix(_e136, _e139, vec4(smoothstep(-0.06f, 0.06f, (_e140 + cos(_e141))))));
            continue;
        } else {
            break;
        }
        continuing {
            let _e149 = i;
            i = (_e149 + 1i);
        }
    }
    let _e151 = sum;
    let _e154 = sum[3u];
    let _e157 = (_e151.xyz / vec3(max(_e154, 0.00001f)));
    let _e159 = sum[3u];
    return vec4<f32>(_e157.x, _e157.y, _e157.z, (_e159 / 8f));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.rings = params.rings;
    uniforms.turn = params.turn;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
