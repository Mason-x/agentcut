// Adapted from gl-transitions@3.7.0 (TvRoll)
struct Params {
    rolls: f32,
    bar_height: f32,
    bar_color: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    rolls: i32,
    barHeight: f32,
    barColor: vec4<f32>,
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

fn picture(uv_2: ptr<function, vec2<f32>>, y: ptr<function, f32>, m: ptr<function, f32>) -> vec4<f32> {
    var period: f32;
    var q: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;

    let _e40 = uniforms.barHeight;
    period = (1f + _e40);
    let _e42 = (*y);
    let _e43 = period;
    (*y) = (_e42 - (floor((_e42 / _e43)) * _e43));
    let _e48 = (*y);
    if (_e48 > 1f) {
        let _e51 = uniforms.barColor;
        return _e51;
    }
    let _e53 = (*uv_2)[0u];
    let _e54 = (*y);
    q = vec2<f32>(_e53, _e54);
    let _e56 = q;
    param = _e56;
    let _e57 = getFromColor((&param));
    let _e58 = q;
    param_1 = _e58;
    let _e59 = getToColor((&param_1));
    let _e60 = (*m);
    return mix(_e57, _e59, vec4(_e60));
}

fn gl_transition(uv_3: ptr<function, vec2<f32>>) -> vec4<f32> {
    var period_1: f32;
    var s: f32;
    var offset: f32;
    var speed: f32;
    var m_1: f32;
    var p: vec2<f32>;
    var c: vec4<f32>;
    var i: i32;
    var param_2: vec2<f32>;
    var param_3: f32;
    var param_4: f32;
    var scan: f32;
    var flicker: f32;

    let _e47 = uniforms.barHeight;
    period_1 = (1f + _e47);
    let _e50 = uniforms.progress;
    let _e52 = uniforms.progress;
    let _e55 = uniforms.progress;
    s = ((_e50 * _e52) * (3f - (2f * _e55)));
    let _e59 = period_1;
    let _e61 = uniforms.rolls;
    let _e63 = s;
    offset = (_e59 * fract((f32(_e61) * _e63)));
    let _e68 = uniforms.progress;
    let _e71 = uniforms.progress;
    speed = ((4f * _e68) * (1f - _e71));
    let _e75 = uniforms.progress;
    m_1 = smoothstep(0.42f, 0.58f, _e75);
    let _e77 = (*uv_3);
    let _e78 = speed;
    let _e81 = (*uv_3)[1u];
    let _e84 = uniforms.progress;
    p = (_e77 + vec2<f32>(((0.004f * _e78) * sin(((_e81 * 9f) + (_e84 * 30f)))), 0f));
    c = vec4<f32>(0f, 0f, 0f, 0f);
    i = 0i;
    loop {
        let _e91 = i;
        if (_e91 < 5i) {
            let _e94 = p[1u];
            let _e95 = offset;
            let _e98 = uniforms.rolls;
            let _e101 = speed;
            let _e103 = i;
            let _e107 = p;
            param_2 = _e107;
            param_3 = ((_e94 + _e95) - (((0.0015f * f32(_e98)) * _e101) * f32(_e103)));
            let _e108 = m_1;
            param_4 = _e108;
            let _e109 = picture((&param_2), (&param_3), (&param_4));
            let _e110 = c;
            c = (_e110 + _e109);
            continue;
        } else {
            break;
        }
        continuing {
            let _e112 = i;
            i = (_e112 + 1i);
        }
    }
    let _e114 = c;
    c = (_e114 / vec4(5f));
    let _e118 = (*uv_3)[1u];
    scan = (0.5f + (0.5f * sin((_e118 * 400f))));
    let _e124 = uniforms.progress;
    flicker = (0.08f * (0.5f + (0.5f * sin((_e124 * 97f)))));
    let _e130 = speed;
    let _e131 = scan;
    let _e133 = flicker;
    let _e137 = c;
    let _e139 = (_e137.xyz * (1f - (_e130 * ((0.08f * _e131) + _e133))));
    c[0u] = _e139.x;
    c[1u] = _e139.y;
    c[2u] = _e139.z;
    let _e146 = c;
    return _e146;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.rolls = i32(round(params.rolls));
    uniforms.barHeight = params.bar_height;
    uniforms.barColor = params.bar_color;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
