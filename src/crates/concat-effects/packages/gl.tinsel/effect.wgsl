// Adapted from gl-transitions@3.7.0 (Tinsel)
struct Params {
    strands: f32,
    sway: f32,
    glint_color: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    strands: f32,
    sway: f32,
    glintColor: vec4<f32>,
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

fn hash12(p: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e42 = (*p);
    p3_ = fract((_e42.xyx * 0.1031f));
    let _e46 = p3_;
    let _e47 = p3_;
    let _e52 = p3_;
    p3_ = (_e52 + vec3(dot(_e46, (_e47.yzx + vec3(33.33f)))));
    let _e56 = p3_[0u];
    let _e58 = p3_[1u];
    let _e61 = p3_[2u];
    return fract(((_e56 + _e58) * _e61));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var env: f32;
    var drop: f32;
    var swing: f32;
    var x: f32;
    var n: f32;
    var i: f32;
    var u: f32;
    var h: f32;
    var param: vec2<f32>;
    var t: f32;
    var c: f32;
    var w: f32;
    var px: f32;
    var face: f32;
    var suv: vec2<f32>;
    var col: vec4<f32>;
    var local: vec4<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var s2_: f32;
    var crinkle: f32;
    var param_3: vec2<f32>;
    var shade: f32;
    var glint: f32;
    var behind: vec4<f32>;
    var param_4: vec2<f32>;
    var param_5: vec2<f32>;

    let _e69 = uniforms.progress;
    env = sin((3.1415927f * _e69));
    let _e73 = (*uv_2)[1u];
    drop = (1f - _e73);
    let _e76 = uniforms.sway;
    let _e78 = env;
    let _e80 = drop;
    let _e82 = drop;
    let _e85 = (*uv_2)[0u];
    let _e88 = uniforms.progress;
    let _e92 = (*uv_2)[1u];
    swing = (((((_e76 * 0.04f) * _e78) * _e80) * _e82) * sin((((_e85 * 9f) - (_e88 * 14f)) + (_e92 * 2f))));
    let _e98 = (*uv_2)[0u];
    let _e99 = swing;
    let _e101 = uniforms.ratio;
    x = (_e98 + (_e99 / _e101));
    let _e105 = uniforms.strands;
    n = _e105;
    let _e106 = x;
    let _e107 = n;
    i = floor((_e106 * _e107));
    let _e110 = x;
    let _e111 = n;
    u = (fract((_e110 * _e111)) - 0.5f);
    let _e115 = i;
    param = vec2<f32>(_e115, 3f);
    let _e117 = hash12((&param));
    h = _e117;
    let _e119 = uniforms.progress;
    let _e120 = h;
    let _e124 = (*uv_2)[1u];
    t = clamp((((_e119 - (0.3f * _e120)) - (0.3f * _e124)) / 0.38f), 0f, 1f);
    let _e129 = t;
    c = (1f - (2f * _e129));
    let _e132 = c;
    w = max(abs(_e132), 0.02f);
    let _e135 = n;
    let _e138 = uniforms.ratio;
    px = ((1.2f * _e135) / (_e138 * 900f));
    let _e141 = w;
    let _e143 = u;
    let _e146 = px;
    face = clamp(((((0.5f * _e141) - abs(_e143)) / _e146) + 1f), 0f, 1f);
    let _e150 = i;
    let _e152 = u;
    let _e153 = w;
    let _e156 = n;
    let _e158 = swing;
    let _e160 = uniforms.ratio;
    let _e164 = (*uv_2)[1u];
    suv = vec2<f32>(((((_e150 + 0.5f) + (_e152 / _e153)) / _e156) - (_e158 / _e160)), _e164);
    let _e167 = suv[0u];
    suv[0u] = (1f - abs((1f - (_e167 - (floor((_e167 / 2f)) * 2f)))));
    let _e176 = c;
    if (_e176 > 0f) {
        let _e178 = suv;
        param_1 = _e178;
        let _e179 = getFromColor((&param_1));
        local = _e179;
    } else {
        let _e180 = suv;
        param_2 = _e180;
        let _e181 = getToColor((&param_2));
        local = _e181;
    }
    let _e182 = local;
    col = _e182;
    let _e183 = c;
    let _e184 = c;
    s2_ = (1f - (_e183 * _e184));
    let _e187 = i;
    let _e189 = (*uv_2)[1u];
    let _e191 = h;
    param_3 = vec2<f32>(_e187, floor(((_e189 * 90f) + (_e191 * 40f))));
    let _e196 = hash12((&param_3));
    crinkle = _e196;
    let _e197 = s2_;
    let _e199 = c;
    let _e204 = s2_;
    let _e206 = crinkle;
    shade = ((1f - ((0.45f * _e197) * (1f - abs(_e199)))) + ((0.25f * _e204) * (_e206 - 0.5f)));
    let _e210 = s2_;
    let _e211 = crinkle;
    let _e215 = u;
    let _e217 = w;
    glint = (((_e210 * pow(_e211, 12f)) * 2.5f) * (1f - smoothstep(0f, 0.3f, ((abs(_e215) / _e217) - 0.2f))));
    let _e223 = col;
    let _e225 = shade;
    let _e227 = glint;
    let _e229 = uniforms.glintColor;
    let _e234 = uniforms.glintColor[3u];
    let _e236 = ((_e223.xyz * _e225) + ((_e229.xyz * _e227) * _e234));
    col[0u] = _e236.x;
    col[1u] = _e236.y;
    col[2u] = _e236.z;
    let _e243 = (*uv_2);
    param_4 = _e243;
    let _e244 = getFromColor((&param_4));
    let _e245 = (*uv_2);
    param_5 = _e245;
    let _e246 = getToColor((&param_5));
    let _e248 = uniforms.progress;
    behind = mix(_e244, _e246, vec4(smoothstep(0.35f, 0.65f, _e248)));
    let _e252 = behind;
    let _e254 = (_e252.xyz * 0.3f);
    behind[0u] = _e254.x;
    behind[1u] = _e254.y;
    behind[2u] = _e254.z;
    let _e261 = behind;
    let _e262 = col;
    let _e263 = face;
    return mix(_e261, _e262, vec4(_e263));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.strands = params.strands;
    uniforms.sway = params.sway;
    uniforms.glintColor = params.glint_color;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
