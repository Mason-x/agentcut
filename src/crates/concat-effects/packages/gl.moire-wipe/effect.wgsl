// Adapted from gl-transitions@3.7.0 (MoireWipe)
struct Params {
    density: f32,
    bands: f32,
    drift: f32,
    lines: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    density: f32,
    bands: f32,
    drift: f32,
    lines: f32,
}

var<private> uniforms: GlUniforms;


fn ringLines(r: ptr<function, f32>, f: ptr<function, f32>) -> f32 {
    var q: f32;
    var aa: f32;
    var c: f32;

    let _e41 = (*r);
    let _e42 = (*f);
    q = abs((fract(((_e41 * _e42) + 0.5f)) - 0.5f));
    let _e48 = (*f);
    aa = (0.0012f * _e48);
    let _e50 = q;
    let _e52 = aa;
    c = clamp((((0.1f - _e50) / (2f * _e52)) + 0.5f), 0f, 1f);
    let _e57 = c;
    let _e58 = aa;
    return mix(_e57, 0.2f, clamp(((10f * _e58) - 0.5f), 0f, 1f));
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
    var a: vec4<f32>;
    var param: vec2<f32>;
    var b: vec4<f32>;
    var param_1: vec2<f32>;
    var t: f32;
    var f_1: f32;
    var p: vec2<f32>;
    var ang: f32;
    var k: f32;
    var axis: vec2<f32>;
    var r1_: f32;
    var r2_: f32;
    var f2_: f32;
    var beat: f32;
    var grad: vec2<f32>;
    var s: f32;
    var w: f32;
    var m: f32;
    var c_1: vec4<f32>;
    var o: f32;
    var l: f32;
    var param_2: f32;
    var param_3: f32;
    var param_4: f32;
    var param_5: f32;
    var local: vec4<f32>;

    let _e63 = (*uv_2);
    param = _e63;
    let _e64 = getFromColor((&param));
    a = _e64;
    let _e65 = (*uv_2);
    param_1 = _e65;
    let _e66 = getToColor((&param_1));
    b = _e66;
    let _e68 = uniforms.progress;
    let _e70 = uniforms.progress;
    let _e73 = uniforms.progress;
    t = ((_e68 * _e70) * (3f - (2f * _e73)));
    let _e78 = uniforms.density;
    f_1 = max(_e78, 1f);
    let _e80 = (*uv_2);
    let _e84 = uniforms.ratio;
    p = ((_e80 - vec2(0.5f)) * vec2<f32>(_e84, 1f));
    let _e88 = uniforms.drift;
    let _e90 = t;
    ang = (((6.2831855f * _e88) * _e90) + 0.35f);
    let _e94 = uniforms.bands;
    let _e96 = t;
    k = (max(_e94, 1f) * (1f - (0.75f * _e96)));
    let _e100 = ang;
    let _e102 = ang;
    let _e106 = k;
    let _e108 = f_1;
    axis = (((vec2<f32>(cos(_e100), sin(_e102)) * 0.5f) * _e106) / vec2(_e108));
    let _e111 = p;
    let _e112 = axis;
    r1_ = length((_e111 - _e112));
    let _e115 = p;
    let _e116 = axis;
    r2_ = length((_e115 + _e116));
    let _e119 = f_1;
    let _e120 = k;
    f2_ = (_e119 + (1.2f * _e120));
    let _e123 = f2_;
    let _e124 = r2_;
    let _e126 = f_1;
    let _e127 = r1_;
    beat = abs((fract((((_e123 * _e124) - (_e126 * _e127)) + 0.5f)) - 0.5f));
    let _e134 = f2_;
    let _e135 = p;
    let _e136 = axis;
    let _e139 = r2_;
    let _e143 = f_1;
    let _e144 = p;
    let _e145 = axis;
    let _e148 = r1_;
    grad = ((((_e135 + _e136) * _e134) / vec2(max(_e139, 0.0012f))) - (((_e144 - _e145) * _e143) / vec2(max(_e148, 0.0012f))));
    let _e153 = grad;
    s = min(((0.0012f * length(_e153)) + 0.004f), 0.05f);
    let _e158 = t;
    w = mix(-0.05f, 0.55f, _e158);
    let _e160 = w;
    let _e161 = s;
    let _e163 = w;
    let _e164 = s;
    let _e166 = beat;
    m = (1f - smoothstep((_e160 - _e161), (_e163 + _e164), _e166));
    let _e169 = a;
    let _e172 = a[3u];
    let _e173 = (_e169.xyz * _e172);
    let _e175 = a[3u];
    let _e180 = b;
    let _e183 = b[3u];
    let _e184 = (_e180.xyz * _e183);
    let _e186 = b[3u];
    let _e191 = m;
    c_1 = mix(vec4<f32>(_e173.x, _e173.y, _e173.z, _e175), vec4<f32>(_e184.x, _e184.y, _e184.z, _e186), vec4(_e191));
    let _e195 = uniforms.lines;
    let _e198 = t;
    o = ((0.7f * clamp(_e195, 0f, 1f)) * sin((3.1415927f * _e198)));
    let _e202 = o;
    let _e203 = r1_;
    param_2 = _e203;
    let _e204 = f_1;
    param_3 = _e204;
    let _e205 = ringLines((&param_2), (&param_3));
    let _e208 = o;
    let _e209 = r2_;
    param_4 = _e209;
    let _e210 = f2_;
    param_5 = _e210;
    let _e211 = ringLines((&param_4), (&param_5));
    l = (1f - ((1f - (_e202 * _e205)) * (1f - (_e208 * _e211))));
    let _e216 = c_1;
    let _e219 = c_1[3u];
    let _e220 = m;
    let _e223 = l;
    let _e225 = mix(_e216.xyz, vec3((_e219 * _e220)), vec3(_e223));
    c_1[0u] = _e225.x;
    c_1[1u] = _e225.y;
    c_1[2u] = _e225.z;
    let _e233 = c_1[3u];
    if (_e233 > 0f) {
        let _e235 = c_1;
        let _e238 = c_1[3u];
        let _e240 = (_e235.xyz / vec3(_e238));
        let _e242 = c_1[3u];
        local = vec4<f32>(_e240.x, _e240.y, _e240.z, _e242);
    } else {
        local = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e247 = local;
    return _e247;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.density = params.density;
    uniforms.bands = params.bands;
    uniforms.drift = params.drift;
    uniforms.lines = params.lines;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
