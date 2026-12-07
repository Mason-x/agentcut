// Adapted from gl-transitions@3.7.0 (MotionDrift)
struct Params {
    rows: f32,
    drift: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    rows: f32,
    drift: f32,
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

fn gl_hash(p: ptr<function, vec2<f32>>) -> f32 {
    var q: vec3<f32>;

    let _e48 = (*p);
    q = fract((_e48.xyx * 0.1031f));
    let _e52 = q;
    let _e53 = q;
    let _e58 = q;
    q = (_e58 + vec3(dot(_e52, (_e53.yzx + vec3(33.33f)))));
    let _e62 = q[0u];
    let _e64 = q[1u];
    let _e67 = q[2u];
    return fract(((_e62 + _e64) * _e67));
}

fn light(q_1: ptr<function, vec2<f32>>) -> f32 {
    var param: vec2<f32>;

    let _e48 = (*q_1);
    param = clamp(_e48, vec2(0f), vec2(1f));
    let _e52 = getToColor((&param));
    return dot(_e52.xyz, vec3<f32>(0.299f, 0.587f, 0.114f));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var a: vec2<f32>;
    var n: vec2<f32>;
    var e: f32;
    var q_2: vec2<f32>;
    var hx: vec2<f32>;
    var hy: vec2<f32>;
    var b: vec2<f32>;
    var l: f32;
    var param_1: vec2<f32>;
    var busy: f32;
    var left: f32;
    var at: vec2<f32>;
    var g: vec2<f32>;
    var i: i32;
    var k: vec2<f32>;
    var c: vec2<f32>;
    var m: vec4<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<f32>;
    var param_5: vec2<f32>;
    var w: vec2<f32>;
    var pan: vec2<f32>;
    var t: f32;
    var param_6: vec2<f32>;
    var param_7: vec2<f32>;
    var param_8: vec2<f32>;

    let _e75 = uniforms.ratio;
    a = vec2<f32>(_e75, 1f);
    let _e78 = uniforms.rows;
    let _e80 = uniforms.ratio;
    let _e83 = uniforms.rows;
    n = floor(vec2<f32>((_e78 * _e80), _e83));
    let _e87 = uniforms.progress;
    let _e89 = uniforms.progress;
    let _e92 = uniforms.progress;
    e = ((_e87 * _e89) * (3f - (2f * _e92)));
    let _e96 = (*uv_2);
    q_2 = _e96;
    let _e98 = uniforms.ratio;
    hx = vec2<f32>((0.03f / _e98), 0f);
    hy = vec2<f32>(0f, 0.03f);
    let _e101 = (*uv_2);
    let _e102 = n;
    b = floor((_e101 * _e102));
    let _e105 = b;
    let _e108 = n;
    param_1 = ((_e105 + vec2(0.5f)) / _e108);
    let _e110 = light((&param_1));
    l = _e110;
    busy = 0f;
    left = 7f;
    at = vec2<f32>(-1f, -1f);
    g = vec2<f32>(0f, 0f);
    i = 0i;
    loop {
        let _e111 = i;
        if (_e111 < 12i) {
            let _e113 = q_2;
            let _e114 = n;
            k = floor((_e113 * _e114));
            let _e117 = k;
            let _e120 = n;
            c = ((_e117 + vec2(0.5f)) / _e120);
            let _e122 = left;
            let _e124 = k;
            let _e125 = at;
            if ((_e122 > 0.5f) && any((_e124 != _e125))) {
                let _e129 = c;
                let _e130 = hx;
                param_2 = (_e129 + _e130);
                let _e132 = light((&param_2));
                let _e133 = c;
                let _e134 = hx;
                param_3 = (_e133 - _e134);
                let _e136 = light((&param_3));
                let _e137 = c;
                let _e138 = hy;
                param_4 = (_e137 + _e138);
                let _e140 = light((&param_4));
                let _e141 = c;
                let _e142 = hy;
                param_5 = (_e141 - _e142);
                let _e144 = light((&param_5));
                m = vec4<f32>(_e132, _e136, _e140, _e144);
                let _e146 = i;
                if (_e146 == 0i) {
                    let _e148 = m;
                    let _e149 = l;
                    busy = dot(abs((_e148 - vec4(_e149))), vec4<f32>(1f, 1f, 1f, 1f));
                }
                let _e154 = m;
                let _e156 = m;
                g = (_e154.xz - _e156.yw);
                let _e159 = k;
                at = _e159;
                let _e160 = left;
                left = (_e160 - 1f);
            }
            let _e162 = c;
            let _e163 = a;
            w = (_e162 * _e163);
            let _e166 = w[1u];
            let _e171 = w[0u];
            let _e177 = w[0u];
            let _e183 = w[1u];
            pan = vec2<f32>((sin(((3.1f * _e166) + 1f)) + (0.6f * sin((5f * _e171)))), ((0.8f * cos(((3.7f * _e177) + 0.4f))) + (0.5f * sin((6f * _e183)))));
            let _e189 = q_2;
            let _e190 = pan;
            let _e193 = g[1u];
            let _e196 = g[0u];
            let _e200 = g;
            let _e203 = a;
            let _e206 = uniforms.drift;
            let _e208 = e;
            q_2 = clamp((_e189 - (((((((_e190 * 0.6f) + (vec2<f32>(-(_e193), _e196) * 1.8f)) - (_e200 * 1.2f)) / _e203) * _e206) * _e208) / vec2(12f))), vec2(0f), vec2(1f));
            continue;
        } else {
            break;
        }
        continuing {
            let _e216 = i;
            i = (_e216 + 1i);
        }
    }
    let _e218 = busy;
    let _e221 = b;
    param_6 = _e221;
    let _e222 = gl_hash((&param_6));
    t = (mix(0.66f, 0.36f, smoothstep(0.02f, 0.5f, _e218)) + (0.16f * _e222));
    let _e225 = q_2;
    param_7 = _e225;
    let _e226 = getFromColor((&param_7));
    let _e227 = (*uv_2);
    param_8 = _e227;
    let _e228 = getToColor((&param_8));
    let _e230 = uniforms.progress;
    let _e231 = t;
    return mix(_e226, _e228, vec4(smoothstep(0f, 0.16f, (_e230 - _e231))));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.rows = params.rows;
    uniforms.drift = params.drift;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
