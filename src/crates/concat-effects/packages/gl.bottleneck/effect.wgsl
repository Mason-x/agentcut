// Adapted from gl-transitions@3.7.0 (Bottleneck)
struct Params {
    depth: f32,
    neck: f32,
    background: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    depth: f32,
    neck: f32,
    background: vec4<f32>,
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

fn mirrorUv(uv_2: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e36 = (*uv_2);
    let _e37 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e36 - (floor((_e36 / _e37)) * _e37)))));
}

fn gl_transition(uv_3: ptr<function, vec2<f32>>) -> vec4<f32> {
    var t: f32;
    var nk: f32;
    var e: f32;
    var margin: f32;
    var dy: f32;
    var env: f32;
    var pinch: f32;
    var w: f32;
    var x: f32;
    var q: vec2<f32>;
    var param: vec2<f32>;
    var c: vec4<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var across: f32;
    var sx: f32;
    var inside: f32;
    var bg: vec4<f32>;

    let _e55 = uniforms.progress;
    t = _e55;
    let _e57 = uniforms.neck;
    nk = clamp(_e57, 0.05f, 0.5f);
    let _e59 = t;
    let _e60 = t;
    let _e61 = t;
    let _e63 = t;
    e = mix(_e59, ((_e60 * _e61) * (3f - (2f * _e63))), 0.6f);
    let _e68 = nk;
    margin = (0.6f * _e68);
    let _e71 = (*uv_3)[1u];
    let _e72 = margin;
    let _e74 = margin;
    let _e76 = e;
    let _e79 = nk;
    dy = ((_e71 - mix((1f + _e72), -(_e74), _e76)) / _e79);
    let _e81 = t;
    let _e83 = t;
    env = (smoothstep(0f, 0.25f, _e81) * (1f - smoothstep(0.75f, 1f, _e83)));
    let _e88 = uniforms.depth;
    let _e90 = env;
    let _e92 = dy;
    let _e94 = dy;
    pinch = ((clamp(_e88, 0.3f, 0.97f) * _e90) * exp((-(_e92) * _e94)));
    let _e98 = pinch;
    w = (1f - _e98);
    let _e101 = (*uv_3)[0u];
    let _e103 = w;
    x = ((_e101 - 0.5f) / _e103);
    let _e105 = x;
    let _e108 = (*uv_3)[1u];
    let _e109 = nk;
    let _e111 = dy;
    let _e113 = pinch;
    param = vec2<f32>((_e105 + 0.5f), (_e108 + (((0.25f * _e109) * _e111) * _e113)));
    let _e117 = mirrorUv((&param));
    q = _e117;
    let _e118 = q;
    param_1 = _e118;
    let _e119 = getFromColor((&param_1));
    let _e120 = q;
    param_2 = _e120;
    let _e121 = getToColor((&param_2));
    let _e122 = dy;
    c = mix(_e119, _e121, vec4(smoothstep(-0.15f, 0.15f, _e122)));
    let _e126 = x;
    let _e128 = x;
    across = sqrt(max((1f - ((4f * _e126) * _e128)), 0f));
    let _e133 = x;
    let _e135 = w;
    sx = ((_e133 + 0.17f) / max(0.07f, (0.004f / _e135)));
    let _e139 = c;
    let _e141 = across;
    let _e144 = pinch;
    let _e147 = pinch;
    let _e149 = sx;
    let _e151 = sx;
    let _e156 = ((_e139.xyz * mix(1f, (0.35f + (0.65f * _e141)), _e144)) + vec3(((0.3f * _e147) * exp((-(_e149) * _e151)))));
    c[0u] = _e156.x;
    c[1u] = _e156.y;
    c[2u] = _e156.z;
    let _e163 = w;
    let _e166 = x;
    inside = (1f - smoothstep(0.5f, (0.5f + (0.003f / _e163)), abs(_e166)));
    let _e171 = uniforms.background;
    bg = _e171;
    let _e173 = (*uv_3)[0u];
    let _e176 = w;
    let _e182 = bg;
    let _e184 = (_e182.xyz * mix(0.55f, 1f, clamp(((abs((_e173 - 0.5f)) - (0.5f * _e176)) / 0.06f), 0f, 1f)));
    bg[0u] = _e184.x;
    bg[1u] = _e184.y;
    bg[2u] = _e184.z;
    let _e191 = bg;
    let _e192 = c;
    let _e193 = inside;
    return mix(_e191, _e192, vec4(_e193));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.depth = params.depth;
    uniforms.neck = params.neck;
    uniforms.background = params.background;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
