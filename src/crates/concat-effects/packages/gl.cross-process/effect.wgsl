// Adapted from gl-transitions@3.7.0 (CrossProcess)
struct Params {
    strength: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    strength: f32,
}

var<private> uniforms: GlUniforms;


fn curves(c: ptr<function, vec3<f32>>, k: ptr<function, f32>) -> vec3<f32> {
    var s: vec3<f32>;
    var x: vec3<f32>;

    let _e35 = (*c);
    let _e36 = (*c);
    let _e38 = (*c);
    s = ((_e35 * _e36) * (vec3(3f) - (_e38 * 2f)));
    let _e44 = (*c)[0u];
    let _e46 = s[0u];
    let _e48 = (*k);
    let _e51 = (*c)[1u];
    let _e53 = s[1u];
    let _e56 = (*k);
    let _e59 = (*c)[2u];
    let _e61 = (*c)[2u];
    let _e64 = (*k);
    x = vec3<f32>(mix(_e44, (_e46 * 1.08f), _e48), mix(_e51, ((_e53 * 1.05f) + 0.02f), _e56), mix(_e59, (0.22f + (0.55f * _e61)), _e64));
    let _e67 = x;
    return clamp(_e67, vec3(0f), vec3(1f));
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
    var p: f32;
    var a: vec4<f32>;
    var param: vec2<f32>;
    var b: vec4<f32>;
    var param_1: vec2<f32>;
    var look: f32;
    var tone: vec3<f32>;
    var order: vec3<f32>;
    var t: vec3<f32>;
    var w: vec3<f32>;
    var c_1: vec3<f32>;
    var param_2: vec3<f32>;
    var param_3: f32;

    let _e46 = uniforms.progress;
    p = _e46;
    let _e47 = (*uv_2);
    param = _e47;
    let _e48 = getFromColor((&param));
    a = _e48;
    let _e49 = (*uv_2);
    param_1 = _e49;
    let _e50 = getToColor((&param_1));
    b = _e50;
    let _e52 = uniforms.strength;
    let _e53 = p;
    let _e56 = p;
    look = ((_e52 * smoothstep(0f, 0.22f, _e53)) * (1f - smoothstep(0.78f, 1f, _e56)));
    let _e60 = a;
    let _e62 = b;
    tone = ((_e60.xyz + _e62.xyz) * 0.5f);
    let _e67 = tone[0u];
    let _e70 = tone[1u];
    let _e76 = tone[2u];
    order = clamp((((vec3<f32>((1f - _e67), (0.5f + (0.5f * abs((_e70 - 0.5f)))), _e76) - vec3(0.5f)) * 1.8f) + vec3(0.5f)), vec3(0f), vec3(1f));
    let _e86 = p;
    let _e91 = order;
    t = (((vec3(_e86) * 2.6f) - vec3(0.25f)) - (_e91 * 1.4f));
    let _e94 = t;
    w = smoothstep(vec3(0f), vec3(0.3f), (_e94 + vec3<f32>(-0.075f, 0f, 0.075f)));
    let _e99 = a;
    let _e101 = b;
    let _e103 = w;
    c_1 = mix(_e99.xyz, _e101.xyz, _e103);
    let _e105 = c_1;
    param_2 = _e105;
    let _e106 = look;
    param_3 = _e106;
    let _e107 = curves((&param_2), (&param_3));
    let _e109 = a[3u];
    let _e111 = b[3u];
    let _e113 = w[1u];
    return vec4<f32>(_e107.x, _e107.y, _e107.z, mix(_e109, _e111, _e113));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.strength = params.strength;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
