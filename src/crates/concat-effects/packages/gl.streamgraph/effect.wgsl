// Adapted from gl-transitions@3.7.0 (Streamgraph)
struct Params {
    swell: f32,
    line: f32,
    line_color: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    swell: f32,
    line: f32,
    lineColor: vec4<f32>,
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

fn data(i: ptr<function, f32>, x: ptr<function, f32>, t: ptr<function, f32>, env: ptr<function, f32>) -> f32 {
    var w: f32;

    let _e47 = (*x);
    let _e49 = (*i);
    let _e52 = (*t);
    let _e56 = (*x);
    let _e58 = (*i);
    let _e61 = (*t);
    w = (sin((((1.9f * _e47) + (2.4f * _e49)) - (4f * _e52))) + (0.6f * sin((((3.7f * _e56) - (1.3f * _e58)) - (6f * _e61)))));
    let _e68 = uniforms.swell;
    let _e69 = (*env);
    let _e72 = w;
    return exp((((_e68 * _e69) * 0.6f) * _e72));
}

fn ease(t_1: ptr<function, f32>) -> f32 {
    let _e43 = (*t_1);
    (*t_1) = clamp(_e43, 0f, 1f);
    let _e45 = (*t_1);
    let _e46 = (*t_1);
    let _e48 = (*t_1);
    return ((_e45 * _e46) * (3f - (2f * _e48)));
}

fn grow(i_1: ptr<function, f32>, x_1: ptr<function, f32>, t_2: ptr<function, f32>) -> f32 {
    var lag: f32;
    var param: f32;

    let _e47 = (*x_1);
    let _e49 = (*i_1);
    let _e55 = (*x_1);
    let _e57 = (*i_1);
    lag = ((0.1f + (0.07f * sin(((2.3f * _e47) + (1.7f * _e49))))) + (0.03f * sin(((5.1f * _e55) - (2.9f * _e57)))));
    let _e63 = (*t_2);
    let _e64 = (*i_1);
    let _e65 = (3f * _e64);
    let _e72 = lag;
    param = (((_e63 - (0.09f * (_e65 - (floor((_e65 / 5f)) * 5f)))) - _e72) / 0.34f);
    let _e75 = ease((&param));
    return _e75;
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var t_3: f32;
    var x_2: f32;
    var env_1: f32;
    var total: f32;
    var k: i32;
    var i_2: f32;
    var s: f32;
    var param_1: f32;
    var param_2: f32;
    var param_3: f32;
    var param_4: f32;
    var param_5: f32;
    var param_6: f32;
    var param_7: f32;
    var param_8: f32;
    var param_9: f32;
    var param_10: f32;
    var param_11: f32;
    var y: f32;
    var acc: f32;
    var edge: f32;
    var c: vec4<f32>;
    var k_1: i32;
    var i_3: f32;
    var s_1: f32;
    var param_12: f32;
    var param_13: f32;
    var param_14: f32;
    var hf: f32;
    var param_15: f32;
    var param_16: f32;
    var param_17: f32;
    var param_18: f32;
    var ht: f32;
    var param_19: f32;
    var param_20: f32;
    var param_21: f32;
    var param_22: f32;
    var y0_: f32;
    var y1_: f32;
    var y2_: f32;
    var local: vec4<f32>;
    var param_23: vec2<f32>;
    var param_24: vec2<f32>;
    var param_25: vec2<f32>;
    var g: f32;
    var m: f32;

    let _e91 = uniforms.progress;
    t_3 = _e91;
    let _e93 = (*uv_2)[0u];
    let _e95 = uniforms.ratio;
    x_2 = (_e93 * _e95);
    let _e97 = t_3;
    env_1 = sin((3.14159f * _e97));
    total = 0f;
    k = 0i;
    loop {
        let _e100 = k;
        if (_e100 < 5i) {
            let _e102 = k;
            i_2 = f32(_e102);
            let _e104 = i_2;
            param_1 = _e104;
            let _e105 = x_2;
            param_2 = _e105;
            let _e106 = t_3;
            param_3 = _e106;
            let _e107 = grow((&param_1), (&param_2), (&param_3));
            s = _e107;
            let _e108 = i_2;
            param_4 = _e108;
            let _e109 = x_2;
            param_5 = _e109;
            let _e110 = t_3;
            param_6 = _e110;
            let _e111 = env_1;
            param_7 = _e111;
            let _e112 = data((&param_4), (&param_5), (&param_6), (&param_7));
            let _e113 = s;
            let _e116 = i_2;
            param_8 = (_e116 + 7f);
            let _e118 = x_2;
            param_9 = _e118;
            let _e119 = t_3;
            param_10 = _e119;
            let _e120 = env_1;
            param_11 = _e120;
            let _e121 = data((&param_8), (&param_9), (&param_10), (&param_11));
            let _e122 = s;
            let _e125 = total;
            total = (_e125 + ((_e112 * (1f - _e113)) + (_e121 * _e122)));
            continue;
        } else {
            break;
        }
        continuing {
            let _e127 = k;
            k = (_e127 + 1i);
        }
    }
    let _e130 = (*uv_2)[1u];
    let _e131 = total;
    y = (_e130 * _e131);
    acc = 0f;
    edge = 1000f;
    c = vec4<f32>(0f, 0f, 0f, 0f);
    k_1 = 0i;
    loop {
        let _e133 = k_1;
        if (_e133 < 5i) {
            let _e135 = k_1;
            i_3 = f32(_e135);
            let _e137 = i_3;
            param_12 = _e137;
            let _e138 = x_2;
            param_13 = _e138;
            let _e139 = t_3;
            param_14 = _e139;
            let _e140 = grow((&param_12), (&param_13), (&param_14));
            s_1 = _e140;
            let _e141 = i_3;
            param_15 = _e141;
            let _e142 = x_2;
            param_16 = _e142;
            let _e143 = t_3;
            param_17 = _e143;
            let _e144 = env_1;
            param_18 = _e144;
            let _e145 = data((&param_15), (&param_16), (&param_17), (&param_18));
            let _e146 = s_1;
            hf = (_e145 * (1f - _e146));
            let _e149 = i_3;
            param_19 = (_e149 + 7f);
            let _e151 = x_2;
            param_20 = _e151;
            let _e152 = t_3;
            param_21 = _e152;
            let _e153 = env_1;
            param_22 = _e153;
            let _e154 = data((&param_19), (&param_20), (&param_21), (&param_22));
            let _e155 = s_1;
            ht = (_e154 * _e155);
            let _e157 = acc;
            y0_ = _e157;
            let _e158 = acc;
            let _e159 = hf;
            y1_ = (_e158 + _e159);
            let _e161 = y1_;
            let _e162 = ht;
            y2_ = (_e161 + _e162);
            let _e164 = y;
            let _e165 = y0_;
            let _e167 = y;
            let _e168 = y2_;
            if ((_e164 >= _e165) && (_e167 < _e168)) {
                let _e171 = y;
                let _e172 = y1_;
                if (_e171 < _e172) {
                    let _e175 = (*uv_2)[0u];
                    let _e176 = i_3;
                    let _e177 = y;
                    let _e178 = y0_;
                    let _e180 = hf;
                    param_23 = vec2<f32>(_e175, ((_e176 + ((_e177 - _e178) / max(_e180, 0.00001f))) / 5f));
                    let _e186 = getFromColor((&param_23));
                    local = _e186;
                } else {
                    let _e188 = (*uv_2)[0u];
                    let _e189 = i_3;
                    let _e190 = y;
                    let _e191 = y1_;
                    let _e193 = ht;
                    param_24 = vec2<f32>(_e188, ((_e189 + ((_e190 - _e191) / max(_e193, 0.00001f))) / 5f));
                    let _e199 = getToColor((&param_24));
                    local = _e199;
                }
                let _e200 = local;
                c = _e200;
            }
            let _e201 = k_1;
            if (_e201 > 0i) {
                let _e203 = edge;
                let _e204 = y;
                let _e205 = y0_;
                edge = min(_e203, abs((_e204 - _e205)));
            }
            let _e209 = edge;
            let _e210 = y;
            let _e211 = y1_;
            edge = min(_e209, abs((_e210 - _e211)));
            let _e215 = y2_;
            acc = _e215;
            continue;
        } else {
            break;
        }
        continuing {
            let _e216 = k_1;
            k_1 = (_e216 + 1i);
        }
    }
    let _e218 = y;
    let _e219 = acc;
    if (_e218 >= _e219) {
        let _e222 = (*uv_2)[0u];
        param_25 = vec2<f32>(_e222, 1f);
        let _e224 = getToColor((&param_25));
        c = _e224;
    }
    let _e225 = total;
    let _e226 = edge;
    edge = (_e226 / _e225);
    let _e229 = uniforms.line;
    let _e231 = env_1;
    g = ((0.5f * _e229) * _e231);
    let _e233 = g;
    let _e235 = g;
    let _e237 = edge;
    let _e240 = g;
    m = ((smoothstep((_e233 - 0.003f), (_e235 + 0.003f), _e237) + 1f) - smoothstep(0f, 0.003f, _e240));
    let _e244 = uniforms.lineColor;
    let _e245 = c;
    let _e246 = m;
    return mix(_e244, _e245, vec4(clamp(_e246, 0f, 1f)));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.swell = params.swell;
    uniforms.line = params.line;
    uniforms.lineColor = params.line_color;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
