// Adapted from gl-transitions@3.7.0 (ColorFields)
struct Params {
    crispness: f32,
    travel: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    crispness: f32,
    travel: f32,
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

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var asp: vec2<f32>;
    var p: vec2<f32>;
    var k: f32;
    var sum: vec2<f32>;
    var total: f32;
    var late: f32;
    var i: i32;
    var f: f32;
    var h: vec2<f32>;
    var a: f32;
    var d: vec2<f32>;
    var w: f32;
    var q: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;

    let _e49 = uniforms.ratio;
    asp = vec2<f32>(_e49, 1f);
    let _e51 = (*uv_2);
    let _e54 = asp;
    p = ((_e51 - vec2(0.5f)) * _e54);
    let _e57 = uniforms.progress;
    let _e60 = uniforms.progress;
    k = (smoothstep(0f, 0.42f, _e57) * (1f - smoothstep(0.58f, 1f, _e60)));
    sum = vec2<f32>(0f, 0f);
    total = 0f;
    late = 0f;
    i = 0i;
    loop {
        let _e64 = i;
        if (_e64 < 14i) {
            let _e66 = i;
            f = f32(_e66);
            let _e68 = f;
            let _e75 = asp;
            h = (((fract(((vec2<f32>(0.754878f, 0.56984f) * _e68) + vec2(0.3f))) - vec2(0.5f)) * _e75) * 1.02f);
            let _e79 = uniforms.progress;
            let _e82 = f;
            let _e90 = f;
            a = (((6f * (_e79 - 0.5f)) * (((_e82 - (floor((_e82 / 2f)) * 2f)) * 2f) - 1f)) + (_e90 * 2f));
            let _e93 = p;
            let _e94 = h;
            let _e97 = uniforms.travel;
            let _e98 = a;
            let _e100 = a;
            d = abs(((_e93 - _e94) - (vec2<f32>(cos(_e98), sin(_e100)) * _e97)));
            let _e107 = uniforms.crispness;
            let _e109 = k;
            let _e112 = d[0u];
            let _e114 = d[1u];
            let _e117 = d;
            w = exp(((-(_e107) * _e109) * ((max(_e112, _e114) * 0.6f) + (0.4f * length(_e117)))));
            let _e123 = h;
            let _e124 = w;
            let _e126 = sum;
            sum = (_e126 + (_e123 * _e124));
            let _e128 = w;
            let _e130 = uniforms.progress;
            let _e132 = f;
            let _e139 = late;
            late = (_e139 + (_e128 * smoothstep(0f, 0.16f, ((_e130 - 0.32f) - (0.2f * fract((_e132 * 0.618f)))))));
            let _e141 = w;
            let _e142 = total;
            total = (_e142 + _e141);
            continue;
        } else {
            break;
        }
        continuing {
            let _e144 = i;
            i = (_e144 + 1i);
        }
    }
    let _e146 = p;
    let _e147 = sum;
    let _e148 = total;
    let _e151 = k;
    let _e154 = asp;
    q = ((mix(_e146, (_e147 / vec2(_e148)), vec2(_e151)) / _e154) + vec2(0.5f));
    let _e158 = q;
    let _e159 = vec2(2f);
    q = (vec2(1f) - abs((vec2(1f) - (_e158 - (floor((_e158 / _e159)) * _e159)))));
    let _e169 = q;
    param = _e169;
    let _e170 = getFromColor((&param));
    let _e171 = q;
    param_1 = _e171;
    let _e172 = getToColor((&param_1));
    let _e173 = late;
    let _e174 = total;
    return mix(_e170, _e172, vec4(smoothstep(0f, 1f, (_e173 / _e174))));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.crispness = params.crispness;
    uniforms.travel = params.travel;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
