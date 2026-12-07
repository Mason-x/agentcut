// Adapted from gl-transitions@3.7.0 (RibbonTwist)
struct Params {
    spread: f32,
    perspective: f32,
    shading: f32,
    vertical: f32,
    back_color: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    spread: f32,
    perspective: f32,
    shading: f32,
    vertical: i32,
    backColor: vec4<f32>,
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
    var q: vec2<f32>;
    var local: vec2<f32>;
    var halfSize: f32;
    var local_1: f32;
    var t: f32;
    var front: bool;
    var angle: f32;
    var local_2: f32;
    var c: f32;
    var s: f32;
    var w: f32;
    var den: f32;
    var v: f32;
    var edge: f32;
    var top: f32;
    var bottom: f32;
    var cover: f32;
    var p: vec2<f32>;
    var local_3: vec2<f32>;
    var img: vec4<f32>;
    var local_4: vec4<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var lambert: f32;
    var color: vec4<f32>;

    let _e52 = uniforms.vertical;
    if (_e52 != 0i) {
        let _e55 = (*uv_2)[1u];
        let _e58 = (*uv_2)[0u];
        local = vec2<f32>((1f - _e55), _e58);
    } else {
        let _e60 = (*uv_2);
        local = _e60;
    }
    let _e61 = local;
    q = _e61;
    let _e63 = uniforms.vertical;
    if (_e63 != 0i) {
        let _e66 = uniforms.ratio;
        local_1 = (0.5f * _e66);
    } else {
        local_1 = 0.5f;
    }
    let _e68 = local_1;
    halfSize = _e68;
    let _e70 = uniforms.progress;
    let _e72 = uniforms.spread;
    let _e76 = q[0u];
    let _e79 = uniforms.spread;
    t = smoothstep(0f, 1f, (((_e70 * (1f + _e72)) - _e76) / _e79));
    let _e82 = t;
    front = (_e82 < 0.5f);
    let _e84 = front;
    if _e84 {
        let _e85 = t;
        local_2 = _e85;
    } else {
        let _e86 = t;
        local_2 = (_e86 - 1f);
    }
    let _e88 = local_2;
    angle = (3.1415927f * _e88);
    let _e90 = angle;
    c = cos(_e90);
    let _e92 = angle;
    s = sin(_e92);
    let _e95 = q[1u];
    w = ((2f * _e95) - 1f);
    let _e98 = c;
    let _e100 = uniforms.perspective;
    let _e101 = w;
    let _e103 = s;
    den = (_e98 + ((_e100 * _e101) * _e103));
    let _e106 = den;
    if (_e106 <= 0f) {
        let _e109 = uniforms.backColor;
        return _e109;
    }
    let _e110 = w;
    let _e111 = den;
    v = (_e110 / _e111);
    let _e113 = v;
    if (abs(_e113) >= 1f) {
        let _e117 = uniforms.backColor;
        return _e117;
    }
    let _e118 = s;
    edge = max((0.002f * min(1f, (20f * abs(_e118)))), 0.0001f);
    let _e124 = c;
    let _e126 = uniforms.perspective;
    let _e127 = s;
    top = (_e124 / (1f - (_e126 * _e127)));
    let _e131 = c;
    let _e134 = uniforms.perspective;
    let _e135 = s;
    bottom = (-(_e131) / (1f + (_e134 * _e135)));
    let _e139 = top;
    let _e140 = w;
    let _e142 = w;
    let _e143 = bottom;
    let _e146 = halfSize;
    let _e148 = edge;
    cover = clamp(((min((_e139 - _e140), (_e142 - _e143)) * _e146) / _e148), 0f, 1f);
    let _e152 = q[0u];
    let _e153 = v;
    p = vec2<f32>(_e152, (0.5f + (0.5f * _e153)));
    let _e158 = uniforms.vertical;
    if (_e158 != 0i) {
        let _e161 = p[1u];
        let _e163 = p[0u];
        local_3 = vec2<f32>(_e161, (1f - _e163));
    } else {
        let _e166 = p;
        local_3 = _e166;
    }
    let _e167 = local_3;
    p = _e167;
    let _e168 = front;
    if _e168 {
        let _e169 = p;
        param = _e169;
        let _e170 = getFromColor((&param));
        local_4 = _e170;
    } else {
        let _e171 = p;
        param_1 = _e171;
        let _e172 = getToColor((&param_1));
        local_4 = _e172;
    }
    let _e173 = local_4;
    img = _e173;
    let _e174 = c;
    let _e175 = s;
    lambert = clamp((_e174 - (0.25f * _e175)), 0f, 1f);
    let _e179 = img;
    let _e182 = uniforms.shading;
    let _e184 = lambert;
    let _e186 = (_e179.xyz * mix((1f - _e182), 1f, _e184));
    let _e188 = img[3u];
    color = vec4<f32>(_e186.x, _e186.y, _e186.z, _e188);
    let _e194 = uniforms.backColor;
    let _e195 = color;
    let _e196 = cover;
    return mix(_e194, _e195, vec4(_e196));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.spread = params.spread;
    uniforms.perspective = params.perspective;
    uniforms.shading = params.shading;
    uniforms.vertical = select(0i, 1i, params.vertical >= 0.5);
    uniforms.backColor = params.back_color;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
