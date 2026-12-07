// Adapted from gl-transitions@3.7.0 (Steamroll)
struct Params {
    radius: f32,
    press: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    radius: f32,
    press: f32,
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

fn mirrored(v: ptr<function, vec2<f32>>) -> vec2<f32> {
    var m: vec2<f32>;

    let _e36 = (*v);
    let _e37 = vec2(2f);
    m = (_e36 - (floor((_e36 / _e37)) * _e37));
    let _e42 = m;
    let _e43 = m;
    let _e46 = m;
    return mix(_e42, (vec2(2f) - _e43), step(vec2(1f), _e46));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var t: f32;
    var r: f32;
    var X: f32;
    var xc: f32;
    var A: f32;
    var L: f32;
    var u: f32;
    var a: vec4<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var b: vec4<f32>;
    var param_2: vec2<f32>;
    var col: vec4<f32>;
    var ph: f32;
    var row: f32;
    var zoom: f32;
    var c: vec4<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<f32>;

    let _e55 = uniforms.progress;
    let _e57 = uniforms.progress;
    let _e60 = uniforms.progress;
    t = ((_e55 * _e57) * (3f - (2f * _e60)));
    let _e65 = uniforms.radius;
    let _e67 = uniforms.ratio;
    r = (_e65 * min(_e67, 1f));
    let _e71 = (*uv_2)[0u];
    let _e73 = uniforms.ratio;
    X = (_e71 * _e73);
    let _e75 = r;
    let _e79 = uniforms.ratio;
    let _e80 = r;
    let _e83 = t;
    xc = mix((-(_e75) - 0.02f), ((_e79 + _e80) + 0.02f), _e83);
    let _e86 = uniforms.press;
    let _e87 = r;
    let _e88 = xc;
    let _e89 = r;
    let _e94 = uniforms.progress;
    A = ((_e86 * smoothstep(0f, _e87, (_e88 + _e89))) * (1f - smoothstep(0.94f, 1f, _e94)));
    let _e98 = r;
    L = (0.7f * _e98);
    let _e100 = X;
    let _e101 = xc;
    let _e103 = r;
    let _e106 = L;
    u = (max(((_e100 - _e101) - _e103), 0f) / _e106);
    let _e109 = (*uv_2)[0u];
    let _e110 = L;
    let _e112 = A;
    let _e114 = u;
    let _e119 = uniforms.ratio;
    let _e123 = (*uv_2)[1u];
    param = vec2<f32>((_e109 - ((((1.6f * _e110) * _e112) * exp(-(_e114))) / _e119)), _e123);
    let _e125 = mirrored((&param));
    param_1 = _e125;
    let _e126 = getFromColor((&param_1));
    a = _e126;
    let _e127 = A;
    let _e128 = u;
    let _e133 = u;
    let _e141 = a;
    let _e143 = (_e141.xyz * (1f - (_e127 * ((0.45f * exp((-(_e128) / 0.35f))) + (0.35f * exp((-(_e133) / 1.2f)))))));
    a[0u] = _e143.x;
    a[1u] = _e143.y;
    a[2u] = _e143.z;
    let _e150 = (*uv_2);
    param_2 = _e150;
    let _e151 = getToColor((&param_2));
    b = _e151;
    let _e152 = A;
    let _e154 = r;
    let _e156 = xc;
    let _e157 = r;
    let _e159 = X;
    let _e165 = b;
    let _e167 = (_e165.xyz * (1f - ((0.4f * _e152) * (1f - smoothstep(0f, (0.4f * _e154), ((_e156 - _e157) - _e159))))));
    b[0u] = _e167.x;
    b[1u] = _e167.y;
    b[2u] = _e167.z;
    let _e174 = X;
    let _e175 = xc;
    let _e177 = b;
    let _e178 = a;
    col = select(_e178, _e177, vec4((_e174 < _e175)));
    let _e181 = X;
    let _e182 = xc;
    let _e184 = r;
    ph = asin(clamp(((_e181 - _e182) / _e184), -1f, 1f));
    let _e188 = xc;
    let _e189 = r;
    let _e190 = ph;
    row = (_e188 + (_e189 * (3.1415927f - _e190)));
    let _e194 = r;
    let _e196 = ph;
    zoom = (1f + ((0.3f * _e194) * (1f + cos(_e196))));
    let _e201 = row;
    let _e203 = uniforms.ratio;
    let _e206 = (*uv_2)[1u];
    let _e208 = zoom;
    param_3 = vec2<f32>((_e201 / _e203), (0.5f + ((_e206 - 0.5f) / _e208)));
    let _e212 = mirrored((&param_3));
    param_4 = _e212;
    let _e213 = getToColor((&param_4));
    c = _e213;
    let _e214 = c;
    let _e216 = ph;
    let _e224 = c[3u];
    let _e226 = ph;
    let _e233 = ((_e214.xyz * (0.4f + (0.65f * max(cos((_e216 + 0.5f)), 0f)))) + vec3(((0.3f * _e224) * pow(max(cos((_e226 + 0.6f)), 0f), 40f))));
    c[0u] = _e233.x;
    c[1u] = _e233.y;
    c[2u] = _e233.z;
    let _e240 = col;
    let _e241 = c;
    let _e242 = r;
    let _e243 = X;
    let _e244 = xc;
    return mix(_e240, _e241, vec4(smoothstep(0f, 0.004f, (_e242 - abs((_e243 - _e244))))));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.radius = params.radius;
    uniforms.press = params.press;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
