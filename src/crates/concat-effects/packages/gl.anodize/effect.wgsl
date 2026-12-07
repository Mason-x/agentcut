// Adapted from gl-transitions@3.7.0 (Anodize)
struct Params {
    voltage: f32,
    relief: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    voltage: f32,
    relief: f32,
}

var<private> uniforms: GlUniforms;


fn anFilm(d: ptr<function, f32>) -> vec3<f32> {
    var c: vec3<f32>;

    let _e41 = (*d);
    c = (vec3(0.5f) + (cos(((vec3((12.5664f * _e41)) / vec3<f32>(0.62f, 0.54f, 0.46f)) + vec3(3.1416f))) * 0.5f));
    let _e51 = c;
    let _e52 = (*d);
    return mix(vec3<f32>(0.62f, 0.6f, 0.57f), _e51, vec3(smoothstep(0f, 0.12f, _e52)));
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
    var p: f32;
    var lw: vec3<f32>;
    var la: f32;
    var lb: f32;
    var sw: f32;
    var l: f32;
    var env: f32;
    var d_1: f32;
    var metal: vec3<f32>;
    var param_2: f32;
    var base: vec3<f32>;
    var col: vec3<f32>;

    let _e56 = (*uv_2);
    param = _e56;
    let _e57 = getFromColor((&param));
    a = _e57;
    let _e58 = (*uv_2);
    param_1 = _e58;
    let _e59 = getToColor((&param_1));
    b = _e59;
    let _e61 = uniforms.progress;
    p = _e61;
    lw = vec3<f32>(0.299f, 0.587f, 0.114f);
    let _e62 = a;
    let _e64 = lw;
    la = dot(_e62.xyz, _e64);
    let _e66 = b;
    let _e68 = lw;
    lb = dot(_e66.xyz, _e68);
    let _e70 = p;
    sw = smoothstep(0.35f, 0.65f, _e70);
    let _e72 = la;
    let _e73 = lb;
    let _e74 = sw;
    l = mix(_e72, _e73, _e74);
    let _e76 = p;
    env = sin((3.14159f * _e76));
    let _e79 = env;
    env = smoothstep(0f, 1f, min((_e79 * 1.6f), 1f));
    let _e84 = uniforms.voltage;
    let _e86 = p;
    let _e89 = uniforms.relief;
    let _e91 = l;
    let _e93 = env;
    d_1 = (((_e84 * 0.45f) * _e86) + (((_e89 * 0.32f) * _e91) * _e93));
    let _e96 = d_1;
    param_2 = _e96;
    let _e97 = anFilm((&param_2));
    let _e100 = l;
    let _e104 = l;
    let _e106 = l;
    metal = ((mix(_e97, vec3<f32>(1f, 1f, 1f), vec3(0.15f)) * (0.55f + (0.6f * _e100))) + vec3(((0.1f * _e104) * _e106)));
    let _e110 = a;
    let _e112 = b;
    let _e114 = sw;
    base = mix(_e110.xyz, _e112.xyz, vec3(_e114));
    let _e117 = base;
    let _e118 = metal;
    let _e119 = env;
    col = mix(_e117, _e118, vec3(_e119));
    let _e122 = col;
    let _e125 = clamp(_e122, vec3(0f), vec3(1f));
    let _e127 = a[3u];
    let _e129 = b[3u];
    let _e130 = sw;
    return vec4<f32>(_e125.x, _e125.y, _e125.z, mix(_e127, _e129, _e130));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.voltage = params.voltage;
    uniforms.relief = params.relief;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
