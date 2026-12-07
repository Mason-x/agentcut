// Adapted from gl-transitions@3.7.0 (Filament)
struct GlUniforms {
    progress: f32,
    ratio: f32,
}

var<private> uniforms: GlUniforms;


fn glow(c: ptr<function, vec3<f32>>, l: ptr<function, f32>, th: ptr<function, f32>) -> vec3<f32> {
    var t: f32;
    var bb: vec3<f32>;

    let _e35 = (*l);
    let _e36 = (*th);
    let _e38 = (*th);
    t = clamp(((_e35 - _e36) / (1f - min(_e38, 0.8f))), 0f, 1f);
    let _e43 = t;
    let _e45 = t;
    let _e47 = t;
    let _e50 = t;
    let _e52 = t;
    bb = (vec3<f32>(smoothstep(0f, 0.35f, _e43), smoothstep(0.2f, 0.75f, _e45), smoothstep(0.5f, 1f, _e47)) * (0.5f + ((0.9f * _e50) * _e52)));
    let _e56 = bb;
    let _e57 = (*c);
    let _e59 = (*l);
    return (_e56 * mix(vec3<f32>(1f, 1f, 1f), (vec3(0.4f) + ((_e57 * 0.6f) / vec3(max(_e59, 0.05f)))), vec3(0.4f)));
}

fn gl_luma(c_1: ptr<function, vec3<f32>>) -> f32 {
    let _e31 = (*c_1);
    return dot(_e31, vec3<f32>(0.299f, 0.587f, 0.114f));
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
    var la: f32;
    var param_2: vec3<f32>;
    var lb: f32;
    var param_3: vec3<f32>;
    var ca: f32;
    var cb: f32;
    var c_2: vec3<f32>;
    var param_4: vec3<f32>;
    var param_5: f32;
    var param_6: f32;
    var param_7: vec3<f32>;
    var param_8: f32;
    var param_9: f32;
    var s: f32;

    let _e51 = uniforms.progress;
    p = _e51;
    let _e52 = (*uv_2);
    param = _e52;
    let _e53 = getFromColor((&param));
    a = _e53;
    let _e54 = (*uv_2);
    param_1 = _e54;
    let _e55 = getToColor((&param_1));
    b = _e55;
    let _e56 = a;
    param_2 = _e56.xyz;
    let _e58 = gl_luma((&param_2));
    la = _e58;
    let _e59 = b;
    param_3 = _e59.xyz;
    let _e61 = gl_luma((&param_3));
    lb = _e61;
    let _e62 = p;
    ca = (1.15f * clamp((_e62 / 0.75f), 0f, 1f));
    let _e66 = p;
    cb = (1.15f * clamp(((0.9f - _e66) / 0.7f), 0f, 1f));
    let _e71 = a;
    let _e73 = a;
    param_4 = _e73.xyz;
    let _e75 = la;
    param_5 = _e75;
    let _e76 = ca;
    param_6 = _e76;
    let _e77 = glow((&param_4), (&param_5), (&param_6));
    let _e78 = p;
    let _e82 = b;
    param_7 = _e82.xyz;
    let _e84 = lb;
    param_8 = _e84;
    let _e85 = cb;
    param_9 = _e85;
    let _e86 = glow((&param_7), (&param_8), (&param_9));
    c_2 = (mix(_e71.xyz, _e77, vec3(smoothstep(0f, 0.18f, _e78))) + _e86);
    let _e88 = p;
    s = smoothstep(0.76f, 1f, _e88);
    let _e90 = c_2;
    let _e93 = b;
    let _e95 = s;
    let _e97 = mix(min(_e90, vec3(1f)), _e93.xyz, vec3(_e95));
    let _e99 = a[3u];
    let _e101 = b[3u];
    let _e102 = p;
    return vec4<f32>(_e97.x, _e97.y, _e97.z, mix(_e99, _e101, smoothstep(0f, 1f, _e102)));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
