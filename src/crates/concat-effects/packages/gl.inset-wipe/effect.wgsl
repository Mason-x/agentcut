// Adapted from gl-transitions@3.7.0 (InsetWipe)
struct Params {
    anchor_x: f32,
    anchor_y: f32,
    smoothness: f32,
    border_width: f32,
    border_color: vec4<f32>,
    reverse: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    anchor: vec2<f32>,
    smoothness: f32,
    borderWidth: f32,
    borderColor: vec4<f32>,
    reverse: i32,
}

var<private> uniforms: GlUniforms;


fn premultiplied(c: ptr<function, vec4<f32>>) -> vec4<f32> {
    let _e24 = (*c);
    let _e27 = (*c)[3u];
    let _e28 = (_e24.xyz * _e27);
    let _e30 = (*c)[3u];
    return vec4<f32>(_e28.x, _e28.y, _e28.z, _e30);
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

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var a: vec4<f32>;
    var param: vec2<f32>;
    var b: vec4<f32>;
    var param_1: vec2<f32>;
    var an: vec2<f32>;
    var sq: vec2<f32>;
    var ext: vec2<f32>;
    var d: vec2<f32>;
    var s: f32;
    var bw: f32;
    var t: f32;
    var local: f32;
    var p: f32;
    var size: vec2<f32>;
    var e: f32;
    var inside: vec4<f32>;
    var c_1: vec4<f32>;
    var param_2: vec4<f32>;
    var m: f32;
    var param_3: vec4<f32>;
    var param_4: vec4<f32>;
    var local_1: vec4<f32>;

    let _e46 = (*uv_2);
    param = _e46;
    let _e47 = getFromColor((&param));
    a = _e47;
    let _e48 = (*uv_2);
    param_1 = _e48;
    let _e49 = getToColor((&param_1));
    b = _e49;
    let _e51 = uniforms.anchor;
    an = clamp(_e51, vec2(0f), vec2(1f));
    let _e56 = uniforms.ratio;
    sq = vec2<f32>(_e56, 1f);
    let _e58 = an;
    let _e59 = an;
    let _e63 = sq;
    ext = (max(_e58, (vec2(1f) - _e59)) * _e63);
    let _e65 = (*uv_2);
    let _e66 = an;
    let _e69 = sq;
    d = (abs((_e65 - _e66)) * _e69);
    let _e72 = uniforms.smoothness;
    s = max(_e72, 0.001f);
    let _e75 = uniforms.borderWidth;
    bw = max(_e75, 0f);
    let _e78 = uniforms.reverse;
    if (_e78 != 0i) {
        let _e81 = uniforms.progress;
        local = (1f - _e81);
    } else {
        let _e84 = uniforms.progress;
        local = _e84;
    }
    let _e85 = local;
    t = _e85;
    let _e86 = t;
    let _e87 = t;
    let _e88 = t;
    let _e90 = t;
    p = mix(_e86, ((_e87 * _e88) * (3f - (2f * _e90))), 0.3f);
    let _e95 = p;
    let _e96 = ext;
    let _e98 = bw;
    let _e99 = s;
    let _e102 = s;
    let _e103 = p;
    size = ((_e96 * _e95) + vec2(mix(-((_e98 + _e99)), _e102, _e103)));
    let _e108 = d[0u];
    let _e110 = size[0u];
    let _e113 = d[1u];
    let _e115 = size[1u];
    e = max((_e108 - _e110), (_e113 - _e115));
    let _e119 = uniforms.reverse;
    let _e121 = a;
    let _e122 = b;
    inside = select(_e122, _e121, vec4((_e119 != 0i)));
    let _e126 = uniforms.reverse;
    let _e128 = b;
    let _e129 = a;
    param_2 = select(_e129, _e128, vec4((_e126 != 0i)));
    let _e132 = premultiplied((&param_2));
    c_1 = _e132;
    let _e133 = bw;
    if (_e133 > 0f) {
        let _e135 = bw;
        let _e136 = s;
        let _e138 = bw;
        let _e139 = s;
        let _e141 = e;
        m = (1f - smoothstep((_e135 - _e136), (_e138 + _e139), _e141));
        let _e145 = uniforms.borderColor;
        param_3 = _e145;
        let _e146 = premultiplied((&param_3));
        let _e147 = m;
        let _e149 = c_1;
        let _e152 = uniforms.borderColor[3u];
        let _e153 = m;
        c_1 = ((_e146 * _e147) + (_e149 * (1f - (_e152 * _e153))));
    }
    let _e158 = c_1;
    let _e159 = inside;
    param_4 = _e159;
    let _e160 = premultiplied((&param_4));
    let _e161 = s;
    let _e163 = s;
    let _e164 = e;
    c_1 = mix(_e158, _e160, vec4((1f - smoothstep(-(_e161), _e163, _e164))));
    let _e170 = c_1[3u];
    if (_e170 > 0f) {
        let _e172 = c_1;
        let _e175 = c_1[3u];
        let _e177 = (_e172.xyz / vec3(_e175));
        let _e179 = c_1[3u];
        local_1 = vec4<f32>(_e177.x, _e177.y, _e177.z, _e179);
    } else {
        local_1 = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e184 = local_1;
    return _e184;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.anchor = vec2<f32>(params.anchor_x, params.anchor_y);
    uniforms.smoothness = params.smoothness;
    uniforms.borderWidth = params.border_width;
    uniforms.borderColor = params.border_color;
    uniforms.reverse = select(0i, 1i, params.reverse >= 0.5);
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
