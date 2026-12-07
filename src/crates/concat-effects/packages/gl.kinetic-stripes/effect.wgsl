// Adapted from gl-transitions@3.7.0 (KineticStripes)
struct Params {
    stripes: f32,
    angle: f32,
    twist: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    stripes: f32,
    angle: f32,
    twist: f32,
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
    var env: f32;
    var p: vec2<f32>;
    var theta: f32;
    var dir: vec2<f32>;
    var perp: vec2<f32>;
    var across: f32;
    var along: f32;
    var scaled: f32;
    var bandId: f32;
    var bandPos: f32;
    var alt: f32;
    var aa: f32;
    var ripple: f32;
    var halfWidth: f32;
    var dist: f32;
    var mask: f32;
    var driftDir: vec2<f32>;
    var fromUV: vec2<f32>;
    var toUV: vec2<f32>;
    var fromCol: vec4<f32>;
    var param: vec2<f32>;
    var toCol: vec4<f32>;
    var param_1: vec2<f32>;
    var result: vec4<f32>;
    var edge: f32;

    let _e57 = uniforms.progress;
    env = sin((_e57 * 3.1415927f));
    let _e60 = (*uv_2);
    let _e64 = uniforms.ratio;
    p = ((_e60 - vec2(0.5f)) * vec2<f32>(_e64, 1f));
    let _e68 = uniforms.angle;
    let _e70 = uniforms.twist;
    let _e71 = p;
    let _e75 = uniforms.progress;
    theta = (_e68 + ((_e70 * length(_e71)) * _e75));
    let _e78 = theta;
    let _e80 = theta;
    dir = vec2<f32>(cos(_e78), sin(_e80));
    let _e84 = dir[1u];
    let _e87 = dir[0u];
    perp = vec2<f32>(-(_e84), _e87);
    let _e89 = p;
    let _e90 = dir;
    across = dot(_e89, _e90);
    let _e92 = p;
    let _e93 = perp;
    along = dot(_e92, _e93);
    let _e95 = across;
    let _e97 = uniforms.stripes;
    scaled = (_e95 * _e97);
    let _e99 = scaled;
    bandId = floor(_e99);
    let _e101 = scaled;
    bandPos = fract(_e101);
    let _e103 = bandId;
    alt = (((_e103 - (floor((_e103 / 2f)) * 2f)) * 2f) - 1f);
    aa = 0.015f;
    let _e110 = along;
    let _e112 = alt;
    let _e115 = uniforms.progress;
    let _e117 = alt;
    let _e122 = env;
    ripple = ((0.04f * sin((((_e110 * 5f) * _e112) + ((_e115 * 6.2831855f) * _e117)))) * _e122);
    let _e125 = uniforms.progress;
    let _e127 = ripple;
    halfWidth = (mix(-0.02f, 0.52f, _e125) + _e127);
    let _e129 = bandPos;
    dist = abs((_e129 - 0.5f));
    let _e132 = halfWidth;
    let _e133 = aa;
    let _e135 = halfWidth;
    let _e136 = aa;
    let _e138 = dist;
    mask = smoothstep((_e132 + _e133), (_e135 - _e136), _e138);
    let _e140 = perp;
    let _e141 = alt;
    driftDir = ((_e140 * _e141) * 0.045f);
    let _e144 = (*uv_2);
    let _e145 = driftDir;
    let _e147 = uniforms.progress;
    fromUV = clamp((_e144 - (_e145 * _e147)), vec2(0f), vec2(1f));
    let _e153 = (*uv_2);
    let _e154 = driftDir;
    let _e156 = uniforms.progress;
    toUV = clamp((_e153 + (_e154 * (1f - _e156))), vec2(0f), vec2(1f));
    let _e163 = fromUV;
    param = _e163;
    let _e164 = getFromColor((&param));
    fromCol = _e164;
    let _e165 = toUV;
    param_1 = _e165;
    let _e166 = getToColor((&param_1));
    toCol = _e166;
    let _e167 = fromCol;
    let _e168 = toCol;
    let _e169 = mask;
    result = mix(_e167, _e168, vec4(_e169));
    let _e172 = aa;
    let _e174 = dist;
    let _e175 = halfWidth;
    let _e179 = env;
    edge = (smoothstep((_e172 * 2.8f), 0f, abs((_e174 - _e175))) * _e179);
    let _e181 = edge;
    let _e184 = result[3u];
    let _e186 = result;
    let _e188 = (_e186.xyz + ((vec3<f32>(0.14f, 0.14f, 0.14f) * _e181) * _e184));
    result[0u] = _e188.x;
    result[1u] = _e188.y;
    result[2u] = _e188.z;
    let _e195 = result;
    return _e195;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.stripes = params.stripes;
    uniforms.angle = params.angle;
    uniforms.twist = params.twist;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
