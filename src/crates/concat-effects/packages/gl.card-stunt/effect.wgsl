// Adapted from gl-transitions@3.7.0 (CardStunt)
struct Params {
    columns: f32,
    sloppiness: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    columns: f32,
    sloppiness: f32,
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
    var p3_: vec3<f32>;

    let _e43 = (*p);
    p3_ = fract((_e43.xyx * 0.1031f));
    let _e47 = p3_;
    let _e48 = p3_;
    let _e53 = p3_;
    p3_ = (_e53 + vec3(dot(_e47, (_e48.yzx + vec3(33.33f)))));
    let _e57 = p3_[0u];
    let _e59 = p3_[1u];
    let _e62 = p3_[2u];
    return fract(((_e57 + _e59) * _e62));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var grid: vec2<f32>;
    var cell: vec2<f32>;
    var f: vec2<f32>;
    var center: vec2<f32>;
    var h: f32;
    var param: vec2<f32>;
    var h2_: f32;
    var param_1: vec2<f32>;
    var mosaic: f32;
    var along: f32;
    var tFlip: f32;
    var angle: f32;
    var wv: f32;
    var crest: f32;
    var tilt: f32;
    var lift: f32;
    var g: vec2<f32>;
    var c: f32;
    var edge: f32;
    var sy: f32;
    var local: vec2<f32>;
    var px: f32;
    var card: f32;
    var back: bool;
    var faceFrom: vec4<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var faceTo: vec4<f32>;
    var param_4: vec2<f32>;
    var param_5: vec2<f32>;
    var face: vec4<f32>;
    var shade: f32;
    var stands: vec4<f32>;
    var param_6: vec2<f32>;
    var param_7: vec2<f32>;

    let _e78 = uniforms.columns;
    let _e80 = uniforms.columns;
    let _e82 = uniforms.ratio;
    grid = vec2<f32>(_e78, floor(((_e80 / _e82) + 0.5f)));
    let _e87 = (*uv_2);
    let _e88 = grid;
    cell = floor((_e87 * _e88));
    let _e91 = (*uv_2);
    let _e92 = grid;
    f = (fract((_e91 * _e92)) - vec2(0.5f));
    let _e97 = cell;
    let _e100 = grid;
    center = ((_e97 + vec2(0.5f)) / _e100);
    let _e102 = cell;
    param = (_e102 + vec2(7f));
    let _e105 = hash12((&param));
    h = _e105;
    let _e106 = cell;
    param_1 = (_e106 + vec2<f32>(41f, 17f));
    let _e108 = hash12((&param_1));
    h2_ = _e108;
    let _e110 = uniforms.progress;
    let _e113 = uniforms.progress;
    mosaic = (smoothstep(0f, 0.2f, _e110) * (1f - smoothstep(0.8f, 1f, _e113)));
    let _e118 = cell[0u];
    let _e120 = cell[1u];
    let _e124 = grid[0u];
    let _e126 = grid[1u];
    along = ((_e118 + (0.35f * _e120)) / (_e124 + (0.35f * _e126)));
    let _e131 = uniforms.progress;
    let _e133 = along;
    let _e136 = h;
    let _e140 = uniforms.sloppiness;
    tFlip = clamp(((((_e131 - 0.16f) - (_e133 * 0.55f)) - (((_e136 - 0.5f) * 0.12f) * _e140)) / 0.11f), 0f, 1f);
    let _e145 = tFlip;
    let _e147 = tFlip;
    let _e149 = tFlip;
    angle = (((3.1415927f * _e145) * _e147) * (3f - (2f * _e149)));
    let _e154 = uniforms.progress;
    let _e156 = along;
    wv = (((_e154 - 0.21f) - (_e156 * 0.55f)) / 0.07f);
    let _e160 = wv;
    let _e162 = wv;
    crest = exp((-(_e160) * _e162));
    let _e165 = h2_;
    let _e169 = uniforms.sloppiness;
    let _e171 = mosaic;
    tilt = ((((_e165 - 0.5f) * 0.25f) * _e169) * _e171);
    let _e173 = crest;
    let _e175 = mosaic;
    lift = ((_e173 * 0.16f) * _e175);
    let _e177 = f;
    let _e178 = lift;
    g = (_e177 - vec2<f32>(0f, _e178));
    let _e181 = tilt;
    let _e183 = tilt;
    let _e185 = tilt;
    let _e188 = tilt;
    let _e193 = g;
    g = (mat2x2<f32>(vec2<f32>(cos(_e181), sin(_e183)), vec2<f32>(-(sin(_e185)), cos(_e188))) * _e193);
    let _e195 = angle;
    c = cos(_e195);
    let _e197 = mosaic;
    edge = mix(0.5f, 0.41f, _e197);
    let _e199 = c;
    sy = max(abs(_e199), 0.001f);
    let _e203 = g[0u];
    let _e205 = g[1u];
    let _e206 = sy;
    local = vec2<f32>(_e203, (_e205 / _e206));
    let _e210 = grid[0u];
    px = (((_e210 * 0.6f) / 300f) + 0.004f);
    let _e214 = edge;
    let _e215 = px;
    let _e217 = edge;
    let _e218 = px;
    let _e221 = local[0u];
    let _e225 = edge;
    let _e226 = px;
    let _e227 = sy;
    let _e230 = edge;
    let _e231 = px;
    let _e232 = sy;
    let _e236 = local[1u];
    card = ((1f - smoothstep((_e214 - _e215), (_e217 + _e218), abs(_e221))) * (1f - smoothstep((_e225 - (_e226 / _e227)), (_e230 + (_e231 / _e232)), abs(_e236))));
    let _e241 = c;
    back = (_e241 < 0f);
    let _e243 = (*uv_2);
    param_2 = _e243;
    let _e244 = getFromColor((&param_2));
    let _e245 = center;
    param_3 = _e245;
    let _e246 = getFromColor((&param_3));
    let _e247 = mosaic;
    faceFrom = mix(_e244, _e246, vec4(_e247));
    let _e250 = (*uv_2);
    param_4 = _e250;
    let _e251 = getToColor((&param_4));
    let _e252 = center;
    param_5 = _e252;
    let _e253 = getToColor((&param_5));
    let _e254 = mosaic;
    faceTo = mix(_e251, _e253, vec4(_e254));
    let _e257 = back;
    let _e258 = faceTo;
    let _e259 = faceFrom;
    face = select(_e259, _e258, vec4(_e257));
    let _e262 = c;
    let _e266 = h;
    let _e270 = mosaic;
    shade = mix(1f, ((0.55f + (0.45f * abs(_e262))) + (0.12f * (_e266 - 0.5f))), _e270);
    let _e272 = shade;
    let _e273 = crest;
    let _e275 = mosaic;
    let _e279 = face;
    let _e281 = (_e279.xyz * (_e272 * (1f + ((_e273 * 0.25f) * _e275))));
    face[0u] = _e281.x;
    face[1u] = _e281.y;
    face[2u] = _e281.z;
    let _e288 = (*uv_2);
    param_6 = _e288;
    let _e289 = getFromColor((&param_6));
    let _e290 = (*uv_2);
    param_7 = _e290;
    let _e291 = getToColor((&param_7));
    let _e292 = tFlip;
    stands = mix(_e289, _e291, vec4(step(0.5f, _e292)));
    let _e296 = mosaic;
    let _e299 = stands;
    let _e301 = (_e299.xyz * (1f - (0.8f * _e296)));
    stands[0u] = _e301.x;
    stands[1u] = _e301.y;
    stands[2u] = _e301.z;
    let _e308 = stands;
    let _e309 = face;
    let _e310 = card;
    return mix(_e308, _e309, vec4(_e310));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.columns = params.columns;
    uniforms.sloppiness = params.sloppiness;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
