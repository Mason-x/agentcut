// Adapted from gl-transitions@3.7.0 (LensWipe)
struct Params {
    center_x: f32,
    center_y: f32,
    strength: f32,
    shading: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    center: vec2<f32>,
    strength: f32,
    shading: f32,
}

var<private> uniforms: GlUniforms;


fn getToColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn mirror(v: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e50 = (*v);
    let _e51 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e50 - (floor((_e50 / _e51)) * _e51)))));
}

fn getFromColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p: f32;
    var aspect: vec2<f32>;
    var sh: f32;
    var far: vec2<f32>;
    var full: f32;
    var t: f32;
    var radius: f32;
    var k: f32;
    var d: vec2<f32>;
    var r: f32;
    var a: vec4<f32>;
    var param: vec2<f32>;
    var sd: f32;
    var shadow: f32;
    var s: f32;
    var f: f32;
    var n: vec2<f32>;
    var local: vec2<f32>;
    var ca: vec2<f32>;
    var q: vec2<f32>;
    var cr: vec4<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var cg: vec4<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<f32>;
    var cb: vec4<f32>;
    var param_5: vec2<f32>;
    var param_6: vec2<f32>;
    var alpha: f32;
    var b: vec4<f32>;
    var bevel: f32;
    var facing: f32;
    var lit: f32;
    var shade: vec3<f32>;
    var spec: f32;
    var g: vec2<f32>;
    var glint: f32;
    var cov: f32;

    let _e90 = uniforms.progress;
    p = _e90;
    let _e92 = uniforms.ratio;
    aspect = vec2<f32>(_e92, 1f);
    let _e95 = uniforms.shading;
    sh = clamp(_e95, 0f, 1f);
    let _e98 = uniforms.center;
    let _e100 = uniforms.center;
    let _e104 = aspect;
    far = (max(_e98, (vec2(1f) - _e100)) * _e104);
    let _e106 = far;
    full = ((length(_e106) / 0.93f) + 0.003f);
    let _e110 = p;
    t = clamp((_e110 / 0.8f), 0f, 1f);
    let _e113 = full;
    let _e114 = t;
    let _e116 = t;
    let _e117 = t;
    radius = ((_e113 * _e114) * (0.5f + (_e116 * (2f - (1.5f * _e117)))));
    let _e124 = uniforms.strength;
    let _e126 = p;
    k = (clamp(_e124, 0f, 0.8f) * (1f - smoothstep(0.35f, 1f, _e126)));
    let _e130 = (*uv_2);
    let _e132 = uniforms.center;
    let _e134 = aspect;
    d = ((_e130 - _e132) * _e134);
    let _e136 = d;
    r = length(_e136);
    a = vec4<f32>(0f, 0f, 0f, 0f);
    let _e138 = r;
    let _e139 = radius;
    if (_e138 > (_e139 - 0.003f)) {
        let _e142 = (*uv_2);
        param = _e142;
        let _e143 = getFromColor((&param));
        a = _e143;
        let _e144 = d;
        let _e145 = radius;
        let _e149 = radius;
        sd = (length((_e144 + (vec2<f32>(-0.06f, 0.08f) * _e145))) / max(_e149, 0.00001f));
        let _e152 = sh;
        let _e154 = sd;
        let _e158 = radius;
        shadow = (((0.55f * _e152) * (1f - smoothstep(0.85f, 1.35f, _e154))) * smoothstep(0f, 0.05f, _e158));
        let _e161 = shadow;
        let _e163 = a;
        let _e165 = (_e163.xyz * (1f - _e161));
        a[0u] = _e165.x;
        a[1u] = _e165.y;
        a[2u] = _e165.z;
        let _e172 = r;
        let _e173 = radius;
        if (_e172 >= _e173) {
            let _e175 = a;
            return _e175;
        }
    }
    let _e176 = r;
    let _e177 = radius;
    s = (_e176 / _e177);
    let _e179 = k;
    let _e180 = s;
    let _e181 = s;
    f = (1f - (_e179 * (1f - (_e180 * _e181))));
    let _e186 = r;
    if (_e186 > 0f) {
        let _e188 = d;
        let _e189 = r;
        local = (_e188 / vec2(_e189));
    } else {
        local = vec2<f32>(0f, 0f);
    }
    let _e192 = local;
    n = _e192;
    let _e193 = n;
    let _e194 = k;
    let _e196 = s;
    let _e198 = s;
    let _e201 = aspect;
    ca = ((_e193 * (((0.014f * _e194) * _e196) * _e198)) / _e201);
    let _e204 = uniforms.center;
    let _e205 = d;
    let _e206 = f;
    let _e208 = aspect;
    q = (_e204 + ((_e205 * _e206) / _e208));
    let _e211 = q;
    let _e212 = ca;
    param_1 = (_e211 + _e212);
    let _e214 = mirror((&param_1));
    param_2 = _e214;
    let _e215 = getToColor((&param_2));
    cr = _e215;
    let _e216 = q;
    param_3 = _e216;
    let _e217 = mirror((&param_3));
    param_4 = _e217;
    let _e218 = getToColor((&param_4));
    cg = _e218;
    let _e219 = q;
    let _e220 = ca;
    param_5 = (_e219 - _e220);
    let _e222 = mirror((&param_5));
    param_6 = _e222;
    let _e223 = getToColor((&param_6));
    cb = _e223;
    let _e225 = cr[3u];
    let _e227 = cg[3u];
    let _e230 = cb[3u];
    alpha = (((_e225 + _e227) + _e230) / 3f);
    let _e234 = cr[0u];
    let _e236 = cr[3u];
    let _e239 = cg[1u];
    let _e241 = cg[3u];
    let _e244 = cb[2u];
    let _e246 = cb[3u];
    let _e249 = alpha;
    let _e252 = (vec3<f32>((_e234 * _e236), (_e239 * _e241), (_e244 * _e246)) / vec3(max(_e249, 0.00001f)));
    let _e253 = alpha;
    b = vec4<f32>(_e252.x, _e252.y, _e252.z, _e253);
    let _e258 = s;
    bevel = smoothstep(0.93f, 1f, _e258);
    let _e260 = n;
    facing = dot(_e260, vec2<f32>(-0.6f, 0.8f));
    let _e262 = bevel;
    let _e263 = bevel;
    lit = (_e262 * _e263);
    let _e265 = sh;
    let _e267 = lit;
    let _e269 = facing;
    let _e274 = sh;
    let _e276 = bevel;
    shade = vec3(((1f - (((0.35f * _e265) * _e267) * max(-(_e269), 0f))) - ((0.12f * _e274) * _e276)));
    let _e280 = sh;
    let _e281 = lit;
    let _e283 = facing;
    spec = ((_e280 * _e281) * ((0.55f * max(_e283, 0f)) + 0.12f));
    let _e288 = d;
    let _e289 = radius;
    g = (((_e288 / vec2(_e289)) - vec2<f32>(-0.252f, 0.336f)) / vec2<f32>(0.32f, 0.2f));
    let _e294 = sh;
    let _e296 = g;
    let _e297 = g;
    let _e302 = p;
    glint = (((0.12f * _e294) * exp(-(dot(_e296, _e297)))) * (1f - smoothstep(0.6f, 1f, _e302)));
    let _e306 = b;
    let _e308 = shade;
    let _e310 = spec;
    let _e311 = glint;
    let _e314 = b[3u];
    let _e318 = min(((_e306.xyz * _e308) + vec3(((_e310 + _e311) * _e314))), vec3<f32>(1f, 1f, 1f));
    b[0u] = _e318.x;
    b[1u] = _e318.y;
    b[2u] = _e318.z;
    let _e325 = radius;
    let _e326 = r;
    cov = clamp(((_e325 - _e326) / 0.003f), 0f, 1f);
    let _e330 = a;
    let _e331 = b;
    let _e332 = cov;
    return mix(_e330, _e331, vec4(_e332));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.center = vec2<f32>(params.center_x, params.center_y);
    uniforms.strength = params.strength;
    uniforms.shading = params.shading;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
