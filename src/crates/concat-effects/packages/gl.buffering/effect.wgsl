// Adapted from gl-transitions@3.7.0 (Buffering)
struct Params {
    gooeyness: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    gooeyness: f32,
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

fn smin(a: ptr<function, f32>, b: ptr<function, f32>, k: ptr<function, f32>) -> f32 {
    var h: f32;

    let _e44 = (*k);
    let _e45 = (*a);
    let _e46 = (*b);
    let _e51 = (*k);
    h = (max((_e44 - abs((_e45 - _e46))), 0f) / _e51);
    let _e53 = (*a);
    let _e54 = (*b);
    let _e56 = h;
    let _e57 = h;
    let _e59 = (*k);
    return (min(_e53, _e54) - (((_e56 * _e57) * _e59) * 0.25f));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var sc: f32;
    var p: vec2<f32>;
    var t: f32;
    var gather: f32;
    var swell: f32;
    var gap: f32;
    var amp: f32;
    var r0_: f32;
    var reach: f32;
    var r: f32;
    var goo: f32;
    var d: f32;
    var i: i32;
    var f: f32;
    var ph: f32;
    var s: f32;
    var hop: f32;
    var st: f32;
    var c: vec2<f32>;
    var q: vec2<f32>;
    var param: f32;
    var param_1: f32;
    var param_2: f32;
    var m: f32;
    var zu: vec2<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<f32>;

    let _e69 = uniforms.ratio;
    sc = min((_e69 / 1.4f), 1f);
    let _e72 = (*uv_2);
    let _e76 = uniforms.ratio;
    let _e79 = sc;
    p = (((_e72 - vec2(0.5f)) * vec2<f32>(_e76, 1f)) / vec2(_e79));
    let _e83 = uniforms.progress;
    t = _e83;
    let _e84 = t;
    gather = smoothstep(0.25f, 0.75f, _e84);
    let _e86 = t;
    swell = smoothstep(0.5f, 1f, _e86);
    let _e88 = gather;
    gap = mix(0.25f, 0.15f, _e88);
    let _e90 = t;
    amp = (0.2f * (1f - smoothstep(0.45f, 0.8f, _e90)));
    let _e94 = t;
    let _e97 = gather;
    r0_ = (mix(-0.03f, 0.075f, smoothstep(0f, 0.12f, _e94)) + (0.02f * _e97));
    let _e101 = uniforms.ratio;
    let _e103 = sc;
    let _e106 = sc;
    reach = (length(vec2<f32>((((0.5f * _e101) / _e103) - 0.3f), (0.5f / _e106))) - 0.085f);
    let _e111 = r0_;
    let _e112 = swell;
    let _e113 = swell;
    let _e115 = reach;
    r = (_e111 + ((_e112 * _e113) * _e115));
    let _e119 = uniforms.gooeyness;
    goo = max(_e119, 0.0001f);
    d = 1000f;
    i = 0i;
    loop {
        let _e121 = i;
        if (_e121 < 5i) {
            let _e123 = i;
            f = (f32(_e123) - 2f);
            let _e126 = t;
            let _e128 = f;
            ph = ((2.6f * _e126) - (0.11f * (_e128 + 2f)));
            let _e132 = ph;
            s = sin((6.2831855f * _e132));
            let _e135 = s;
            hop = max(_e135, 0f);
            let _e137 = amp;
            let _e139 = ph;
            let _e144 = hop;
            let _e148 = s;
            st = (1f + ((_e137 / 0.2f) * (((0.3f * abs(cos((6.2831855f * _e139)))) * min((_e144 * 4f), 1f)) - (0.25f * max(-(_e148), 0f)))));
            let _e155 = f;
            let _e156 = gap;
            let _e158 = amp;
            let _e159 = hop;
            c = vec2<f32>((_e155 * _e156), (_e158 * (_e159 - 0.4f)));
            let _e163 = p;
            let _e164 = c;
            let _e166 = st;
            let _e167 = st;
            q = ((_e163 - _e164) * vec2<f32>(_e166, (1f / _e167)));
            let _e171 = q;
            let _e173 = r;
            let _e175 = d;
            param = _e175;
            param_1 = (length(_e171) - _e173);
            let _e176 = goo;
            param_2 = _e176;
            let _e177 = smin((&param), (&param_1), (&param_2));
            d = _e177;
            continue;
        } else {
            break;
        }
        continuing {
            let _e178 = i;
            i = (_e178 + 1i);
        }
    }
    let _e180 = d;
    m = (1f - smoothstep(-0.003f, 0.003f, _e180));
    let _e183 = (*uv_2);
    let _e186 = swell;
    zu = (vec2(0.5f) + ((_e183 - vec2(0.5f)) / vec2(mix(1.12f, 1f, _e186))));
    let _e192 = (*uv_2);
    param_3 = _e192;
    let _e193 = getFromColor((&param_3));
    let _e194 = zu;
    param_4 = _e194;
    let _e195 = getToColor((&param_4));
    let _e196 = m;
    return mix(_e193, _e195, vec4(_e196));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.gooeyness = params.gooeyness;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
