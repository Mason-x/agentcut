// Adapted from gl-transitions@3.7.0 (MicroBrickCascade)
struct Params {
    tile_size: f32,
    fall: f32,
    drift: f32,
    diagonal: f32,
    stagger: f32,
    softness: f32,
    glow: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    tileSize: f32,
    fall: f32,
    drift: f32,
    diagonal: f32,
    stagger: f32,
    softness: f32,
    glow: f32,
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
    let _e49 = (*p);
    return fract((sin(dot(_e49, vec2<f32>(127.1f, 311.7f))) * 43758.547f));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var s: f32;
    var gridCount: vec2<f32>;
    var tile: vec2<f32>;
    var tileUV: vec2<f32>;
    var tileCenter: vec2<f32>;
    var waveCoord: f32;
    var r1_: f32;
    var param: vec2<f32>;
    var r2_: f32;
    var param_1: vec2<f32>;
    var r3_: f32;
    var param_2: vec2<f32>;
    var start: f32;
    var t: f32;
    var sideways: f32;
    var downward: f32;
    var movedTileUV: vec2<f32>;
    var inside: f32;
    var fadeStart: f32;
    var fadeEnd: f32;
    var visibility: f32;
    var shiftedUV: vec2<f32>;
    var fromColor: vec4<f32>;
    var param_3: vec2<f32>;
    var toColor: vec4<f32>;
    var param_4: vec2<f32>;
    var color: vec4<f32>;
    var edgeDistance: f32;
    var edge: f32;
    var sparkle: f32;
    var edgeColor: vec3<f32>;

    let _e81 = uniforms.tileSize;
    s = max(_e81, 0.004f);
    let _e84 = uniforms.ratio;
    let _e86 = s;
    gridCount = max(vec2<f32>(1f, 1f), floor((vec2<f32>(_e84, 1f) / vec2(_e86))));
    let _e91 = (*uv_2);
    let _e92 = gridCount;
    tile = floor((_e91 * _e92));
    let _e95 = (*uv_2);
    let _e96 = gridCount;
    tileUV = fract((_e95 * _e96));
    let _e99 = tile;
    let _e102 = gridCount;
    tileCenter = ((_e99 + vec2(0.5f)) / _e102);
    let _e105 = tileCenter[0u];
    let _e107 = tileCenter[0u];
    let _e110 = tileCenter[1u];
    let _e115 = uniforms.diagonal;
    waveCoord = mix(_e105, ((0.65f * _e107) + (0.35f * (1f - _e110))), clamp(_e115, 0f, 1f));
    let _e118 = tile;
    param = _e118;
    let _e119 = hash12((&param));
    r1_ = _e119;
    let _e120 = tile;
    param_1 = (_e120 + vec2<f32>(19.1f, 7.3f));
    let _e122 = hash12((&param_1));
    r2_ = _e122;
    let _e123 = tile;
    param_2 = (_e123 + vec2<f32>(41.7f, 13.9f));
    let _e125 = hash12((&param_2));
    r3_ = _e125;
    let _e126 = waveCoord;
    let _e130 = uniforms.stagger;
    let _e132 = r1_;
    start = ((0.08f + (0.6f * _e126)) + ((_e130 * 0.12f) * (_e132 - 0.5f)));
    let _e137 = uniforms.progress;
    let _e138 = start;
    t = clamp(((_e137 - _e138) / 0.28f), 0f, 1f);
    let _e142 = r2_;
    let _e146 = uniforms.drift;
    let _e148 = t;
    sideways = ((((_e142 * 2f) - 1f) * _e146) * _e148);
    let _e151 = uniforms.fall;
    let _e152 = t;
    let _e154 = t;
    downward = ((_e151 * _e152) * _e154);
    let _e156 = tileUV;
    let _e157 = sideways;
    let _e158 = downward;
    movedTileUV = (_e156 - vec2<f32>(_e157, -(_e158)));
    let _e163 = movedTileUV[0u];
    let _e166 = movedTileUV[0u];
    let _e170 = movedTileUV[1u];
    let _e174 = movedTileUV[1u];
    inside = (((step(0f, _e163) * step(_e166, 1f)) * step(0f, _e170)) * step(_e174, 1f));
    let _e178 = uniforms.softness;
    fadeStart = mix(0.4f, 0.15f, _e178);
    let _e181 = uniforms.softness;
    fadeEnd = mix(0.95f, 0.65f, _e181);
    let _e183 = inside;
    let _e184 = fadeStart;
    let _e185 = fadeEnd;
    let _e186 = t;
    visibility = (_e183 * (1f - smoothstep(_e184, _e185, _e186)));
    let _e190 = (*uv_2);
    let _e191 = sideways;
    let _e192 = downward;
    let _e195 = gridCount;
    shiftedUV = (_e190 - (vec2<f32>(_e191, -(_e192)) / _e195));
    let _e198 = shiftedUV;
    param_3 = clamp(_e198, vec2(0f), vec2(1f));
    let _e202 = getFromColor((&param_3));
    fromColor = _e202;
    let _e203 = (*uv_2);
    param_4 = _e203;
    let _e204 = getToColor((&param_4));
    toColor = _e204;
    let _e205 = toColor;
    let _e206 = fromColor;
    let _e207 = visibility;
    color = mix(_e205, _e206, vec4(_e207));
    let _e211 = movedTileUV[0u];
    let _e213 = movedTileUV[0u];
    let _e217 = movedTileUV[1u];
    let _e219 = movedTileUV[1u];
    edgeDistance = min(min(_e211, (1f - _e213)), min(_e217, (1f - _e219)));
    let _e223 = edgeDistance;
    let _e226 = inside;
    edge = ((1f - smoothstep(0f, 0.08f, _e223)) * _e226);
    let _e228 = t;
    let _e232 = uniforms.glow;
    let _e234 = visibility;
    sparkle = ((sin((_e228 * 3.1415927f)) * _e232) * _e234);
    let _e236 = r3_;
    edgeColor = mix(vec3<f32>(0.12f, 0.9f, 1f), vec3<f32>(1f, 0.35f, 0.65f), vec3(_e236));
    let _e239 = edgeColor;
    let _e240 = edge;
    let _e242 = sparkle;
    let _e245 = color;
    let _e247 = (_e245.xyz + (((_e239 * _e240) * _e242) * 0.45f));
    color[0u] = _e247.x;
    color[1u] = _e247.y;
    color[2u] = _e247.z;
    let _e254 = color;
    let _e258 = clamp(_e254.xyz, vec3(0f), vec3(1f));
    color[0u] = _e258.x;
    color[1u] = _e258.y;
    color[2u] = _e258.z;
    let _e265 = color;
    return _e265;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.tileSize = params.tile_size;
    uniforms.fall = params.fall;
    uniforms.drift = params.drift;
    uniforms.diagonal = params.diagonal;
    uniforms.stagger = params.stagger;
    uniforms.softness = params.softness;
    uniforms.glow = params.glow;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
