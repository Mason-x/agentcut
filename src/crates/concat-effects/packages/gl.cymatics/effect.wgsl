// Adapted from gl-transitions@3.7.0 (Cymatics)
struct Params {
    mode_x: f32,
    mode_y: f32,
    line_width: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    modeX: f32,
    modeY: f32,
    lineWidth: f32,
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

fn mirror(v: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e53 = (*v);
    let _e54 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e53 - (floor((_e53 / _e54)) * _e54)))));
}

fn hash12(p: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e54 = (*p);
    p3_ = fract((_e54.xyx * 0.1031f));
    let _e58 = p3_;
    let _e59 = p3_;
    let _e64 = p3_;
    p3_ = (_e64 + vec3(dot(_e58, (_e59.yzx + vec3(33.33f)))));
    let _e68 = p3_[0u];
    let _e70 = p3_[1u];
    let _e73 = p3_[2u];
    return fract(((_e68 + _e70) * _e73));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var t: f32;
    var side: f32;
    var toPlate: vec2<f32>;
    var p_1: vec2<f32>;
    var n: f32;
    var m: f32;
    var c: f32;
    var cn: vec2<f32>;
    var cm: vec2<f32>;
    var sn: vec2<f32>;
    var sm: vec2<f32>;
    var f: f32;
    var g: vec2<f32>;
    var gl2_: f32;
    var x: f32;
    var gather: f32;
    var w: f32;
    var shake: f32;
    var gid: vec2<f32>;
    var r1_: f32;
    var param: vec2<f32>;
    var r2_: f32;
    var param_1: vec2<f32>;
    var r3_: f32;
    var param_2: vec2<f32>;
    var k: f32;
    var d: vec2<f32>;
    var jit: vec2<f32>;
    var sand: vec4<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<f32>;
    var gn: f32;
    var even: f32;
    var s: f32;
    var lit: f32;
    var relief: f32;
    var hop: f32;
    var thr: f32;
    var a: f32;
    var plate: vec4<f32>;
    var param_5: vec2<f32>;
    var sh: f32;

    let _e96 = uniforms.progress;
    t = _e96;
    let _e98 = uniforms.ratio;
    side = min(_e98, 1f);
    let _e101 = uniforms.ratio;
    let _e103 = side;
    toPlate = (vec2<f32>(_e101, 1f) / vec2(_e103));
    let _e106 = (*uv_2);
    let _e109 = toPlate;
    p_1 = (((_e106 - vec2(0.5f)) * _e109) + vec2(0.5f));
    let _e114 = uniforms.modeX;
    n = (_e114 * 3.1415927f);
    let _e117 = uniforms.modeY;
    m = (_e117 * 3.1415927f);
    let _e120 = uniforms.modeX;
    let _e122 = uniforms.modeY;
    c = (1f - (2f * smoothstep(0f, 1f, abs((_e120 - _e122)))));
    let _e128 = n;
    let _e129 = p_1;
    cn = cos((_e129 * _e128));
    let _e132 = m;
    let _e133 = p_1;
    cm = cos((_e133 * _e132));
    let _e136 = n;
    let _e137 = p_1;
    sn = sin((_e137 * _e136));
    let _e140 = m;
    let _e141 = p_1;
    sm = sin((_e141 * _e140));
    let _e145 = cn[0u];
    let _e147 = cm[1u];
    let _e149 = c;
    let _e151 = cm[0u];
    let _e154 = cn[1u];
    f = ((_e145 * _e147) + ((_e149 * _e151) * _e154));
    let _e157 = n;
    let _e159 = sn[0u];
    let _e162 = cm[1u];
    let _e164 = c;
    let _e165 = m;
    let _e168 = sm[0u];
    let _e171 = cn[1u];
    let _e174 = m;
    let _e176 = cn[0u];
    let _e179 = sm[1u];
    let _e181 = c;
    let _e182 = n;
    let _e185 = cm[0u];
    let _e188 = sn[1u];
    g = -(vec2<f32>((((_e157 * _e159) * _e162) + (((_e164 * _e165) * _e168) * _e171)), (((_e174 * _e176) * _e179) + (((_e181 * _e182) * _e185) * _e188))));
    let _e193 = g;
    let _e194 = g;
    gl2_ = max(dot(_e193, _e194), 0.001f);
    let _e197 = t;
    x = clamp((_e197 / 0.55f), 0f, 1f);
    let _e200 = x;
    let _e201 = x;
    gather = (_e200 * (1.6f - (0.6f * _e201)));
    let _e206 = uniforms.lineWidth;
    let _e207 = gather;
    let _e209 = t;
    w = (mix(3.2f, _e206, _e207) * (1f - smoothstep(0.5f, 0.97f, _e209)));
    let _e213 = t;
    let _e215 = t;
    shake = (smoothstep(0f, 0.08f, _e213) * (1f - (0.6f * smoothstep(0.4f, 0.75f, _e215))));
    let _e220 = (*uv_2);
    let _e222 = uniforms.ratio;
    gid = floor(((_e220 * vec2<f32>(_e222, 1f)) * 140f));
    let _e227 = gid;
    param = _e227;
    let _e228 = hash12((&param));
    r1_ = _e228;
    let _e229 = gid;
    param_1 = (_e229 + vec2(17.3f));
    let _e232 = hash12((&param_1));
    r2_ = _e232;
    let _e233 = gid;
    param_2 = (_e233 + vec2(41.7f));
    let _e236 = hash12((&param_2));
    r3_ = _e236;
    let _e237 = w;
    let _e239 = uniforms.lineWidth;
    k = (3.2f / max(_e237, _e239));
    let _e242 = g;
    let _e243 = gl2_;
    let _e246 = f;
    let _e247 = k;
    let _e250 = f;
    d = ((_e242 / vec2(_e243)) * (clamp((_e246 * _e247), -2f, 2f) - _e250));
    let _e253 = t;
    let _e255 = d;
    let _e260 = d;
    d = (_e260 * (smoothstep(0f, 0.1f, _e253) / (1f + (length(_e255) / 0.1f))));
    let _e262 = r1_;
    let _e263 = r2_;
    let _e268 = shake;
    let _e270 = t;
    let _e272 = r1_;
    jit = ((((vec2<f32>(_e262, _e263) - vec2(0.5f)) * 0.004f) * _e268) * sin(((_e270 * 48f) + (_e272 * 6.28f))));
    let _e277 = (*uv_2);
    let _e278 = d;
    let _e279 = jit;
    let _e281 = toPlate;
    param_3 = (_e277 + ((_e278 + _e279) / _e281));
    let _e284 = mirror((&param_3));
    param_4 = _e284;
    let _e285 = getFromColor((&param_4));
    sand = _e285;
    let _e286 = gl2_;
    gn = sqrt(_e286);
    let _e288 = gn;
    let _e290 = uniforms.modeX;
    let _e292 = uniforms.modeY;
    let _e298 = gather;
    even = mix(1f, clamp((_e288 / (2.06f * length(vec2<f32>(_e290, _e292)))), 0.45f, 1.6f), _e298);
    let _e300 = f;
    let _e302 = w;
    let _e303 = even;
    s = (abs(_e300) / max((_e302 * _e303), 0.0001f));
    let _e307 = s;
    let _e309 = f;
    let _e312 = g;
    let _e314 = gn;
    lit = (dot(((_e312 * (min(_e307, 1.2f) * sign(_e309))) / vec2(_e314)), vec2<f32>(-0.7071f, 0.7071f)) * 0.3f);
    let _e319 = t;
    relief = smoothstep(0.08f, 0.4f, _e319);
    let _e321 = shake;
    let _e322 = r1_;
    let _e327 = relief;
    let _e328 = lit;
    let _e331 = sand;
    let _e333 = (_e331.xyz * ((1f + ((_e321 * (_e322 - 0.5f)) * 0.14f)) + (_e327 * _e328)));
    sand[0u] = _e333.x;
    sand[1u] = _e333.y;
    sand[2u] = _e333.z;
    let _e340 = t;
    hop = smoothstep(0.6f, 0.97f, _e340);
    let _e342 = r2_;
    thr = (0.72f + (0.4f * _e342));
    let _e345 = thr;
    let _e347 = thr;
    let _e349 = s;
    let _e352 = hop;
    let _e353 = r3_;
    a = ((1f - smoothstep((_e345 - 0.06f), (_e347 + 0.06f), _e349)) * step(_e352, ((_e353 * 0.9f) + 0.05f)));
    let _e358 = (*uv_2);
    param_5 = _e358;
    let _e359 = getToColor((&param_5));
    plate = _e359;
    let _e360 = s;
    let _e364 = gather;
    let _e366 = hop;
    sh = ((((1f - smoothstep(1f, 1.7f, _e360)) * 0.3f) * _e364) * (1f - _e366));
    let _e369 = sh;
    let _e371 = plate;
    let _e373 = (_e371.xyz * (1f - _e369));
    plate[0u] = _e373.x;
    plate[1u] = _e373.y;
    plate[2u] = _e373.z;
    let _e380 = plate;
    let _e381 = sand;
    let _e382 = a;
    return mix(_e380, _e381, vec4(_e382));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.modeX = params.mode_x;
    uniforms.modeY = params.mode_y;
    uniforms.lineWidth = params.line_width;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
