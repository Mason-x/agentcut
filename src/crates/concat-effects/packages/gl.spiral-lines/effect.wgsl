// Adapted from gl-transitions@3.7.0 (SpiralLines)
struct Params {
    strokes: f32,
    winding: f32,
    ink: vec4<f32>,
    paper: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    strokes: f32,
    winding: f32,
    ink: vec4<f32>,
    paper: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn weighted(c: ptr<function, vec4<f32>>) -> vec4<f32> {
    let _e42 = (*c);
    let _e45 = (*c)[3u];
    let _e46 = (_e42.xyz * _e45);
    let _e48 = (*c)[3u];
    return vec4<f32>(_e46.x, _e46.y, _e46.z, _e48);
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

fn shade(c_1: ptr<function, vec4<f32>>) -> f32 {
    let _e42 = (*c_1);
    let _e50 = (*c_1)[3u];
    return (clamp(((1.1f * (1f - dot(_e42.xyz, vec3<f32>(0.299f, 0.587f, 0.114f)))) - 0.04f), 0f, 1f) * _e50);
}

fn strokeWidth(dir: ptr<function, vec2<f32>>, rc: ptr<function, f32>, n: ptr<function, f32>, style: ptr<function, f32>, aa: ptr<function, f32>) -> f32 {
    var asp: vec2<f32>;
    var t: f32;
    var dark: f32;
    var i: i32;
    var a: f32;
    var o: vec2<f32>;
    var local: vec2<f32>;
    var cuv: vec2<f32>;
    var local_1: f32;
    var param: vec2<f32>;
    var param_1: vec4<f32>;
    var param_2: vec2<f32>;
    var param_3: vec4<f32>;
    var k: f32;

    let _e61 = uniforms.ratio;
    asp = vec2<f32>(_e61, 1f);
    let _e64 = uniforms.progress;
    let _e65 = (*rc);
    let _e66 = asp;
    t = (_e64 - (0.1f * ((_e65 / (0.5f * length(_e66))) - 0.5f)));
    dark = 0f;
    i = 0i;
    loop {
        let _e73 = i;
        if (_e73 < 5i) {
            let _e75 = i;
            a = (f32(_e75) - 2f);
            let _e78 = a;
            if (abs(_e78) > 1.5f) {
                let _e81 = (*dir);
                let _e82 = a;
                local = ((_e81 * _e82) * 0.1f);
            } else {
                let _e86 = (*dir)[1u];
                let _e89 = (*dir)[0u];
                let _e91 = a;
                local = ((vec2<f32>(-(_e86), _e89) * _e91) * 0.3f);
            }
            let _e94 = local;
            o = _e94;
            let _e95 = (*dir);
            let _e96 = (*rc);
            let _e99 = o;
            let _e100 = (*n);
            let _e104 = asp;
            cuv = clamp(((((_e95 * max(_e96, 0f)) + (_e99 / vec2(_e100))) / _e104) + vec2(0.5f)), vec2(0f), vec2(1f));
            let _e111 = t;
            if (_e111 < 0.5f) {
                let _e113 = cuv;
                param = _e113;
                let _e114 = getFromColor((&param));
                param_1 = _e114;
                let _e115 = shade((&param_1));
                local_1 = _e115;
            } else {
                let _e116 = cuv;
                param_2 = _e116;
                let _e117 = getToColor((&param_2));
                param_3 = _e117;
                let _e118 = shade((&param_3));
                local_1 = _e118;
            }
            let _e119 = local_1;
            let _e121 = dark;
            dark = (_e121 + (0.2f * _e119));
            continue;
        } else {
            break;
        }
        continuing {
            let _e123 = i;
            i = (_e123 + 1i);
        }
    }
    let _e125 = t;
    k = smoothstep(0.02f, 0.21f, abs((_e125 - 0.5f)));
    let _e129 = (*aa);
    let _e131 = dark;
    let _e134 = k;
    let _e136 = (*style);
    return mix((1f + _e129), mix(0.13f, (0.1f + (0.8f * _e131)), _e134), _e136);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var q: vec2<f32>;
    var n_1: f32;
    var r: f32;
    var th: f32;
    var local_2: f32;
    var f: f32;
    var d: f32;
    var style_1: f32;
    var aa_1: f32;
    var rc_1: f32;
    var w: f32;
    var param_4: vec2<f32>;
    var param_5: f32;
    var param_6: f32;
    var param_7: f32;
    var param_8: f32;
    var w2_: f32;
    var param_9: vec2<f32>;
    var param_10: f32;
    var param_11: f32;
    var param_12: f32;
    var param_13: f32;
    var line: f32;
    var photo: vec4<f32>;
    var local_3: vec4<f32>;
    var param_14: vec2<f32>;
    var param_15: vec2<f32>;
    var param_16: vec4<f32>;
    var stroke: vec4<f32>;
    var param_17: vec4<f32>;
    var o_1: vec4<f32>;
    var param_18: vec4<f32>;
    var local_4: vec4<f32>;

    let _e75 = (*uv_2);
    let _e79 = uniforms.ratio;
    q = ((_e75 - vec2(0.5f)) * vec2<f32>(_e79, 1f));
    let _e83 = uniforms.strokes;
    n_1 = max(_e83, 1f);
    let _e85 = q;
    r = max(length(_e85), 0.0001f);
    let _e89 = q[0u];
    let _e92 = q[1u];
    if ((abs(_e89) + abs(_e92)) < 0.00001f) {
        local_2 = 0f;
    } else {
        let _e97 = q[1u];
        let _e99 = q[0u];
        local_2 = atan2(_e97, _e99);
    }
    let _e101 = local_2;
    th = _e101;
    let _e102 = r;
    let _e103 = n_1;
    let _e105 = th;
    let _e109 = uniforms.winding;
    let _e111 = uniforms.progress;
    f = (fract((((_e102 * _e103) - (_e105 / 6.2831855f)) + (_e109 * smoothstep(0f, 1f, _e111)))) - 0.5f);
    let _e117 = f;
    d = (2f * abs(_e117));
    let _e121 = uniforms.progress;
    let _e123 = uniforms.progress;
    style_1 = min(1f, (min(_e121, (1f - _e123)) / 0.24f));
    let _e128 = style_1;
    let _e130 = style_1;
    style_1 = (_e130 * (2f - _e128));
    let _e132 = n_1;
    aa_1 = (_e132 / 420f);
    let _e134 = r;
    let _e135 = f;
    let _e136 = n_1;
    rc_1 = (_e134 - (_e135 / _e136));
    let _e139 = q;
    let _e140 = r;
    param_4 = (_e139 / vec2(_e140));
    let _e143 = rc_1;
    param_5 = _e143;
    let _e144 = n_1;
    param_6 = _e144;
    let _e145 = style_1;
    param_7 = _e145;
    let _e146 = aa_1;
    param_8 = _e146;
    let _e147 = strokeWidth((&param_4), (&param_5), (&param_6), (&param_7), (&param_8));
    w = _e147;
    let _e148 = q;
    let _e149 = r;
    let _e152 = rc_1;
    let _e153 = f;
    let _e156 = n_1;
    param_9 = (_e148 / vec2(_e149));
    param_10 = (_e152 + (select(1f, -1f, (_e153 < 0f)) / _e156));
    let _e159 = n_1;
    param_11 = _e159;
    let _e160 = style_1;
    param_12 = _e160;
    let _e161 = aa_1;
    param_13 = _e161;
    let _e162 = strokeWidth((&param_9), (&param_10), (&param_11), (&param_12), (&param_13));
    w2_ = _e162;
    let _e163 = w;
    let _e164 = aa_1;
    let _e166 = w;
    let _e167 = aa_1;
    let _e169 = d;
    let _e171 = w2_;
    let _e172 = aa_1;
    let _e174 = w2_;
    let _e175 = aa_1;
    let _e177 = d;
    line = (1f - min(smoothstep((_e163 - _e164), (_e166 + _e167), _e169), smoothstep((_e171 - _e172), (_e174 + _e175), (2f - _e177))));
    let _e183 = uniforms.progress;
    if (_e183 < 0.5f) {
        let _e185 = (*uv_2);
        param_14 = _e185;
        let _e186 = getFromColor((&param_14));
        local_3 = _e186;
    } else {
        let _e187 = (*uv_2);
        param_15 = _e187;
        let _e188 = getToColor((&param_15));
        local_3 = _e188;
    }
    let _e189 = local_3;
    param_16 = _e189;
    let _e190 = weighted((&param_16));
    photo = _e190;
    let _e191 = photo;
    let _e193 = uniforms.ink;
    param_17 = _e193;
    let _e194 = weighted((&param_17));
    let _e195 = style_1;
    stroke = mix(_e191, _e194, vec4(smoothstep(0.1f, 0.9f, _e195)));
    let _e200 = uniforms.paper;
    param_18 = _e200;
    let _e201 = weighted((&param_18));
    let _e202 = stroke;
    let _e203 = line;
    o_1 = mix(_e201, _e202, vec4(_e203));
    let _e207 = o_1[3u];
    if (_e207 > 0f) {
        let _e209 = o_1;
        let _e212 = o_1[3u];
        let _e214 = (_e209.xyz / vec3(_e212));
        let _e216 = o_1[3u];
        local_4 = vec4<f32>(_e214.x, _e214.y, _e214.z, _e216);
    } else {
        local_4 = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e221 = local_4;
    return _e221;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.strokes = params.strokes;
    uniforms.winding = params.winding;
    uniforms.ink = params.ink;
    uniforms.paper = params.paper;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
