// Adapted from gl-transitions@3.7.0 (RadarSweep)
struct Params {
    phosphor_color: vec4<f32>,
    rings: f32,
    trail_length: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    phosphorColor: vec4<f32>,
    rings: f32,
    trailLength: f32,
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

fn hash21(p: ptr<function, vec2<f32>>) -> f32 {
    let _e58 = (*p);
    (*p) = fract((_e58 * vec2<f32>(123.34f, 456.21f)));
    let _e61 = (*p);
    let _e62 = (*p);
    let _e66 = (*p);
    (*p) = (_e66 + vec2(dot(_e61, (_e62 + vec2(45.32f)))));
    let _e70 = (*p)[0u];
    let _e72 = (*p)[1u];
    return fract((_e70 * _e72));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var env: f32;
    var p_1: vec2<f32>;
    var r: f32;
    var dir: vec2<f32>;
    var normAngle: f32;
    var sweep: f32;
    var angleDist: f32;
    var revealed: f32;
    var trail: f32;
    var beamArm: f32;
    var maxR: f32;
    var ringPhase: f32;
    var ringLine: f32;
    var crossLine: f32;
    var reticle: f32;
    var polarCell: vec2<f32>;
    var polarLocal: vec2<f32>;
    var rnd: f32;
    var param: vec2<f32>;
    var blipPos: vec2<f32>;
    var blipDot: f32;
    var blipGlow: f32;
    var fromCol: vec4<f32>;
    var param_1: vec2<f32>;
    var toCol: vec4<f32>;
    var param_2: vec2<f32>;
    var base: vec4<f32>;
    var toLuma: f32;
    var phosphorImage: vec3<f32>;
    var rgb: vec3<f32>;
    var overlay: vec3<f32>;

    let _e90 = uniforms.progress;
    let _e93 = uniforms.progress;
    env = (smoothstep(0f, 0.12f, _e90) * smoothstep(1f, 0.88f, _e93));
    let _e96 = (*uv_2);
    let _e100 = uniforms.ratio;
    p_1 = ((_e96 - vec2(0.5f)) * vec2<f32>(_e100, 1f));
    let _e103 = p_1;
    r = length(_e103);
    let _e105 = r;
    let _e107 = p_1;
    dir = select(vec2<f32>(0f, 1f), _e107, vec2((_e105 > 0.0001f)));
    let _e111 = dir[0u];
    let _e113 = dir[1u];
    let _e116 = ((atan2(_e111, _e113) / 6.2831855f) + 1f);
    normAngle = (_e116 - (floor((_e116 / 1f)) * 1f));
    let _e122 = uniforms.progress;
    sweep = mix(-0.04f, 1.04f, _e122);
    let _e124 = sweep;
    let _e125 = normAngle;
    angleDist = (_e124 - _e125);
    let _e127 = angleDist;
    revealed = smoothstep(-0.015f, 0.015f, _e127);
    let _e129 = angleDist;
    let _e133 = uniforms.trailLength;
    let _e137 = angleDist;
    trail = (exp((-(max(_e129, 0f)) / (_e133 * 0.35f))) * smoothstep(-0.008f, 0.004f, _e137));
    let _e140 = angleDist;
    beamArm = exp((-(abs(_e140)) * 140f));
    let _e146 = uniforms.ratio;
    maxR = length(vec2<f32>((0.5f * _e146), 0.5f));
    let _e150 = r;
    let _e151 = maxR;
    let _e153 = uniforms.rings;
    ringPhase = fract((_e150 / (_e151 / _e153)));
    let _e157 = ringPhase;
    let _e158 = ringPhase;
    ringLine = smoothstep(0.032f, 0f, min(_e157, (1f - _e158)));
    let _e163 = p_1[0u];
    let _e167 = p_1[1u];
    crossLine = (smoothstep(0.0045f, 0f, abs(_e163)) + smoothstep(0.0045f, 0f, abs(_e167)));
    let _e171 = ringLine;
    let _e173 = crossLine;
    reticle = clamp(((_e171 * 0.55f) + (_e173 * 0.35f)), 0f, 1f);
    let _e177 = r;
    let _e179 = normAngle;
    polarCell = floor(vec2<f32>((_e177 * 7.5f), (_e179 * 18f)));
    let _e183 = r;
    let _e185 = normAngle;
    polarLocal = fract(vec2<f32>((_e183 * 7.5f), (_e185 * 18f)));
    let _e189 = polarCell;
    param = _e189;
    let _e190 = hash21((&param));
    rnd = _e190;
    let _e191 = rnd;
    let _e196 = rnd;
    blipPos = vec2<f32>((0.3f + (0.4f * fract((_e191 * 13.7f)))), (0.3f + (0.4f * fract((_e196 * 29.3f)))));
    let _e202 = polarLocal;
    let _e203 = blipPos;
    let _e207 = rnd;
    blipDot = (smoothstep(0.22f, 0.04f, length((_e202 - _e203))) * step(0.76f, _e207));
    let _e210 = blipDot;
    let _e211 = trail;
    blipGlow = ((_e210 * _e211) * 1.4f);
    let _e214 = (*uv_2);
    param_1 = _e214;
    let _e215 = getFromColor((&param_1));
    fromCol = _e215;
    let _e216 = (*uv_2);
    param_2 = _e216;
    let _e217 = getToColor((&param_2));
    toCol = _e217;
    let _e218 = fromCol;
    let _e219 = toCol;
    let _e220 = revealed;
    base = mix(_e218, _e219, vec4(_e220));
    let _e223 = toCol;
    toLuma = dot(_e223.xyz, vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e227 = uniforms.phosphorColor;
    let _e229 = toLuma;
    phosphorImage = (_e227.xyz * (0.28f + (_e229 * 1.15f)));
    let _e233 = base;
    let _e235 = phosphorImage;
    let _e236 = trail;
    let _e238 = env;
    rgb = mix(_e233.xyz, _e235, vec3(((_e236 * 0.52f) * _e238)));
    let _e243 = uniforms.phosphorColor;
    let _e245 = trail;
    let _e247 = beamArm;
    let _e250 = reticle;
    let _e253 = blipGlow;
    overlay = (_e243.xyz * ((((_e245 * 0.42f) + (_e247 * 1.1f)) + (_e250 * 0.24f)) + _e253));
    let _e256 = overlay;
    let _e257 = env;
    let _e260 = base[3u];
    let _e262 = rgb;
    rgb = (_e262 + ((_e256 * _e257) * _e260));
    let _e264 = rgb;
    let _e266 = base[3u];
    return vec4<f32>(_e264.x, _e264.y, _e264.z, _e266);
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.phosphorColor = params.phosphor_color;
    uniforms.rings = params.rings;
    uniforms.trailLength = params.trail_length;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
