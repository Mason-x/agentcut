// Adapted from gl-transitions@3.7.0 (Shockwave)
struct Params {
    tile_size: f32,
    scatter: f32,
    diagonal: f32,
    prism: f32,
    glow: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    tileSize: f32,
    scatter: f32,
    diagonal: f32,
    prism: f32,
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

fn toseeHash(p: ptr<function, vec2<f32>>) -> f32 {
    let _e57 = (*p);
    return fract((sin(dot(_e57, vec2<f32>(127.1f, 311.7f))) * 43758.547f));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var size: f32;
    var grid: vec2<f32>;
    var cell: vec2<f32>;
    var cellUV: vec2<f32>;
    var centerUV: vec2<f32>;
    var sweep: f32;
    var noise: f32;
    var param: vec2<f32>;
    var start: f32;
    var t: f32;
    var movement: f32;
    var wobble: f32;
    var param_1: vec2<f32>;
    var drift: vec2<f32>;
    var movingCellUV: vec2<f32>;
    var inside: f32;
    var tileShape: f32;
    var oldVisibility: f32;
    var oldMask: f32;
    var oldUV: vec2<f32>;
    var oldColor: vec4<f32>;
    var param_2: vec2<f32>;
    var flare: f32;
    var shift: vec2<f32>;
    var offsetColor: vec4<f32>;
    var param_3: vec2<f32>;
    var result: vec4<f32>;
    var param_4: vec2<f32>;
    var edgeDistance: f32;
    var edge: f32;
    var cyan: vec3<f32>;
    var pink: vec3<f32>;
    var rimColor: vec3<f32>;
    var param_5: vec2<f32>;

    let _e92 = uniforms.tileSize;
    size = max(_e92, 0.008f);
    let _e95 = uniforms.ratio;
    let _e97 = size;
    grid = max(vec2<f32>(1f, 1f), floor((vec2<f32>(_e95, 1f) / vec2(_e97))));
    let _e102 = (*uv_2);
    let _e103 = grid;
    cell = floor((_e102 * _e103));
    let _e106 = (*uv_2);
    let _e107 = grid;
    cellUV = fract((_e106 * _e107));
    let _e110 = cell;
    let _e113 = grid;
    centerUV = ((_e110 + vec2(0.5f)) / _e113);
    let _e116 = centerUV[0u];
    let _e118 = centerUV[0u];
    let _e121 = centerUV[1u];
    let _e126 = uniforms.diagonal;
    sweep = mix(_e116, ((0.64f * _e118) + (0.36f * (1f - _e121))), clamp(_e126, 0f, 1f));
    let _e129 = cell;
    param = _e129;
    let _e130 = toseeHash((&param));
    noise = _e130;
    let _e131 = sweep;
    let _e133 = noise;
    start = ((0.62f * _e131) + (0.07f * _e133));
    let _e137 = uniforms.progress;
    let _e138 = start;
    t = clamp(((_e137 - _e138) / 0.29f), 0f, 1f);
    let _e142 = t;
    let _e144 = uniforms.scatter;
    movement = (_e142 * clamp(_e144, 0f, 1.5f));
    let _e147 = cell;
    param_1 = (_e147 + vec2<f32>(19.3f, 7.7f));
    let _e149 = toseeHash((&param_1));
    wobble = ((_e149 * 2f) - 1f);
    let _e152 = wobble;
    let _e155 = movement;
    drift = (vec2<f32>((0.65f * _e152), -0.95f) * _e155);
    let _e157 = cellUV;
    let _e158 = drift;
    movingCellUV = (_e157 - _e158);
    let _e161 = movingCellUV[0u];
    let _e164 = movingCellUV[0u];
    let _e168 = movingCellUV[1u];
    let _e172 = movingCellUV[1u];
    inside = (((step(0.012f, _e161) * step(_e164, 0.988f)) * step(0.012f, _e168)) * step(_e172, 0.988f));
    let _e175 = inside;
    let _e176 = t;
    tileShape = mix(1f, _e175, smoothstep(0f, 0.13f, _e176));
    let _e179 = t;
    oldVisibility = (1f - smoothstep(0.48f, 0.87f, _e179));
    let _e182 = tileShape;
    let _e183 = oldVisibility;
    oldMask = (_e182 * _e183);
    let _e185 = (*uv_2);
    let _e186 = drift;
    let _e187 = grid;
    oldUV = clamp((_e185 - (_e186 / _e187)), vec2(0f), vec2(1f));
    let _e193 = oldUV;
    param_2 = _e193;
    let _e194 = getFromColor((&param_2));
    oldColor = _e194;
    let _e195 = t;
    flare = sin((3.1415927f * _e195));
    let _e199 = uniforms.prism;
    let _e201 = flare;
    shift = ((vec2<f32>(0.006f, -0.002f) * _e199) * _e201);
    let _e203 = oldUV;
    let _e204 = shift;
    param_3 = clamp((_e203 + _e204), vec2(0f), vec2(1f));
    let _e209 = getFromColor((&param_3));
    offsetColor = _e209;
    let _e211 = offsetColor[0u];
    oldColor[0u] = _e211;
    let _e213 = (*uv_2);
    param_4 = _e213;
    let _e214 = getToColor((&param_4));
    let _e215 = oldColor;
    let _e216 = oldMask;
    result = mix(_e214, _e215, vec4(_e216));
    let _e220 = movingCellUV[0u];
    let _e222 = movingCellUV[0u];
    let _e226 = movingCellUV[1u];
    let _e228 = movingCellUV[1u];
    edgeDistance = min(min(_e220, (1f - _e222)), min(_e226, (1f - _e228)));
    let _e232 = edgeDistance;
    let _e235 = inside;
    edge = ((1f - smoothstep(0f, 0.1f, _e232)) * _e235);
    cyan = vec3<f32>(0.12f, 0.95f, 1f);
    pink = vec3<f32>(1f, 0.2f, 0.65f);
    let _e237 = cyan;
    let _e238 = pink;
    let _e239 = cell;
    param_5 = (_e239 + vec2<f32>(5.4f, 28.6f));
    let _e241 = toseeHash((&param_5));
    rimColor = mix(_e237, _e238, vec3(_e241));
    let _e244 = result;
    let _e246 = rimColor;
    let _e247 = edge;
    let _e249 = flare;
    let _e252 = uniforms.glow;
    let _e254 = oldMask;
    let _e260 = clamp((_e244.xyz + (((((_e246 * _e247) * _e249) * _e252) * _e254) * 0.6f)), vec3(0f), vec3(1f));
    result[0u] = _e260.x;
    result[1u] = _e260.y;
    result[2u] = _e260.z;
    let _e267 = result;
    return _e267;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.tileSize = params.tile_size;
    uniforms.scatter = params.scatter;
    uniforms.diagonal = params.diagonal;
    uniforms.prism = params.prism;
    uniforms.glow = params.glow;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
