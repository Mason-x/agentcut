// Adapted from gl-transitions@3.7.0 (PlasmaDissolve)
struct Params {
    scale: f32,
    smoothness: f32,
    flow: f32,
    edge_color: vec4<f32>,
    edge_strength: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    scale: f32,
    smoothness: f32,
    flow: f32,
    edgeColor: vec3<f32>,
    edgeStrength: f32,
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
    var a: vec4<f32>;
    var param: vec2<f32>;
    var b: vec4<f32>;
    var param_1: vec2<f32>;
    var p: vec2<f32>;
    var t: f32;
    var v: f32;
    var s: f32;
    var threshold: f32;
    var m: f32;
    var col: vec4<f32>;
    var glow: f32;

    let _e46 = (*uv_2);
    param = _e46;
    let _e47 = getFromColor((&param));
    a = _e47;
    let _e48 = (*uv_2);
    param_1 = _e48;
    let _e49 = getToColor((&param_1));
    b = _e49;
    let _e50 = (*uv_2);
    let _e54 = uniforms.ratio;
    let _e58 = uniforms.scale;
    p = (((((_e50 - vec2(0.5f)) * vec2<f32>(_e54, 1f)) * max(_e58, 0f)) * 2f) * 3.1415927f);
    let _e64 = uniforms.flow;
    let _e67 = uniforms.progress;
    t = ((clamp(_e64, 0f, 1f) * _e67) * 0.5f);
    let _e71 = p[0u];
    let _e73 = t;
    let _e77 = p[1u];
    let _e79 = t;
    let _e85 = p[0u];
    let _e88 = p[1u];
    let _e92 = t;
    let _e97 = p;
    let _e99 = uniforms.scale;
    let _e107 = t;
    v = (((sin(((_e71 * 0.6f) + _e73)) + sin(((_e77 * 0.8f) - (_e79 * 0.8f)))) + sin(((((_e85 * 0.5f) + (_e88 * 0.7f)) * 0.7f) + (_e92 * 0.6f)))) + sin(((length((_e97 - (((vec2<f32>(0.15f, -0.1f) * max(_e99, 0f)) * 2f) * 3.1415927f))) * 0.9f) - (_e107 * 1.2f))));
    let _e112 = v;
    v = abs(((fract(((_e112 * 0.25f) + 0.5f)) * 2f) - 1f));
    let _e120 = uniforms.smoothness;
    s = max(_e120, 0.001f);
    let _e122 = s;
    let _e124 = s;
    let _e127 = uniforms.progress;
    threshold = mix(-(_e122), (1f + _e124), _e127);
    let _e129 = threshold;
    let _e130 = s;
    let _e132 = threshold;
    let _e133 = s;
    let _e135 = v;
    m = (1f - smoothstep((_e129 - _e130), (_e132 + _e133), _e135));
    let _e138 = a;
    let _e141 = a[3u];
    let _e142 = (_e138.xyz * _e141);
    let _e144 = a[3u];
    let _e149 = b;
    let _e152 = b[3u];
    let _e153 = (_e149.xyz * _e152);
    let _e155 = b[3u];
    let _e160 = m;
    col = mix(vec4<f32>(_e142.x, _e142.y, _e142.z, _e144), vec4<f32>(_e153.x, _e153.y, _e153.z, _e155), vec4(_e160));
    let _e164 = col[3u];
    if (_e164 <= 0f) {
        return vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e166 = m;
    let _e168 = m;
    let _e172 = uniforms.edgeStrength;
    glow = (((4f * _e166) * (1f - _e168)) * max(_e172, 0f));
    let _e175 = col;
    let _e178 = col[3u];
    let _e182 = uniforms.edgeColor;
    let _e183 = glow;
    let _e185 = ((_e175.xyz / vec3(_e178)) + (_e182 * _e183));
    let _e187 = col[3u];
    return vec4<f32>(_e185.x, _e185.y, _e185.z, _e187);
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.scale = params.scale;
    uniforms.smoothness = params.smoothness;
    uniforms.flow = params.flow;
    uniforms.edgeColor = params.edge_color.rgb;
    uniforms.edgeStrength = params.edge_strength;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
