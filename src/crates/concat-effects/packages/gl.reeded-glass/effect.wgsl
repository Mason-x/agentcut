// Adapted from gl-transitions@3.7.0 (ReededGlass)
struct Params {
    pane_width: f32,
    ribs: f32,
    strength: f32,
    shine: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    paneWidth: f32,
    ribs: f32,
    strength: f32,
    shine: f32,
}

var<private> uniforms: GlUniforms;


fn getFromColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn getToColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn mirror(v: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e40 = (*v);
    let _e41 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e40 - (floor((_e40 / _e41)) * _e41)))));
}

fn behind(x: ptr<function, f32>, y: ptr<function, f32>, cut: ptr<function, f32>, soft: ptr<function, f32>) -> vec4<f32> {
    var p: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;

    let _e47 = (*x);
    let _e48 = (*y);
    param = vec2<f32>(_e47, _e48);
    let _e50 = mirror((&param));
    p = _e50;
    let _e51 = p;
    param_1 = _e51;
    let _e52 = getToColor((&param_1));
    let _e53 = p;
    param_2 = _e53;
    let _e54 = getFromColor((&param_2));
    let _e55 = (*cut);
    let _e56 = (*soft);
    let _e58 = (*cut);
    let _e59 = (*soft);
    let _e61 = (*x);
    return mix(_e52, _e54, vec4(smoothstep((_e55 - _e56), (_e58 + _e59), _e61)));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var pw: f32;
    var t: f32;
    var margin: f32;
    var left: f32;
    var right: f32;
    var cut_1: f32;
    var x_1: f32;
    var rw: f32;
    var r: f32;
    var u: f32;
    var bend: f32;
    var soft_1: f32;
    var disp: f32;
    var g: vec4<f32>;
    var param_3: f32;
    var param_4: f32;
    var param_5: f32;
    var param_6: f32;
    var c: vec4<f32>;
    var param_7: f32;
    var param_8: f32;
    var param_9: f32;
    var param_10: f32;
    var param_11: f32;
    var param_12: f32;
    var param_13: f32;
    var param_14: f32;
    var seam: f32;
    var hl: f32;
    var rim: f32;
    var lit: vec3<f32>;
    var inside: f32;
    var clear: vec4<f32>;
    var local: vec4<f32>;
    var param_15: vec2<f32>;
    var param_16: vec2<f32>;
    var shadow: f32;

    let _e78 = uniforms.paneWidth;
    pw = clamp(_e78, 0.05f, 1f);
    let _e81 = uniforms.progress;
    let _e83 = uniforms.progress;
    let _e85 = uniforms.progress;
    let _e88 = uniforms.progress;
    t = mix(_e81, ((_e83 * _e85) * (3f - (2f * _e88))), 0.6f);
    let _e94 = uniforms.ratio;
    margin = ((0.03f / _e94) + 0.005f);
    let _e97 = pw;
    let _e99 = margin;
    let _e101 = margin;
    let _e103 = t;
    left = mix((-(_e97) - _e99), (1f + _e101), _e103);
    let _e105 = left;
    let _e106 = pw;
    right = (_e105 + _e106);
    let _e108 = left;
    let _e109 = pw;
    cut_1 = (_e108 + (0.5f * _e109));
    let _e113 = (*uv_2)[0u];
    x_1 = _e113;
    let _e114 = pw;
    let _e115 = pw;
    let _e117 = uniforms.ribs;
    rw = (_e114 / max(floor(((_e115 * _e117) + 0.5f)), 1f));
    let _e123 = x_1;
    let _e124 = left;
    let _e126 = rw;
    r = ((_e123 - _e124) / _e126);
    let _e128 = r;
    u = ((2f * fract(_e128)) - 1f);
    let _e132 = rw;
    let _e134 = uniforms.strength;
    let _e136 = u;
    let _e138 = u;
    let _e140 = u;
    let _e142 = u;
    bend = ((_e132 * _e134) * ((0.5f * _e136) + ((1.6f * _e138) * sqrt((1f - ((0.6f * _e140) * _e142))))));
    let _e149 = rw;
    soft_1 = (0.5f * _e149);
    let _e152 = uniforms.strength;
    disp = (0.05f * _e152);
    let _e154 = x_1;
    let _e155 = bend;
    param_3 = (_e154 - _e155);
    let _e158 = (*uv_2)[1u];
    param_4 = _e158;
    let _e159 = cut_1;
    param_5 = _e159;
    let _e160 = soft_1;
    param_6 = _e160;
    let _e161 = behind((&param_3), (&param_4), (&param_5), (&param_6));
    g = _e161;
    let _e162 = x_1;
    let _e163 = bend;
    let _e164 = disp;
    param_7 = (_e162 - (_e163 * (1f + _e164)));
    let _e169 = (*uv_2)[1u];
    param_8 = _e169;
    let _e170 = cut_1;
    param_9 = _e170;
    let _e171 = soft_1;
    param_10 = _e171;
    let _e172 = behind((&param_7), (&param_8), (&param_9), (&param_10));
    let _e175 = g[1u];
    let _e176 = x_1;
    let _e177 = bend;
    let _e178 = disp;
    param_11 = (_e176 - (_e177 * (1f - _e178)));
    let _e183 = (*uv_2)[1u];
    param_12 = _e183;
    let _e184 = cut_1;
    param_13 = _e184;
    let _e185 = soft_1;
    param_14 = _e185;
    let _e186 = behind((&param_11), (&param_12), (&param_13), (&param_14));
    let _e189 = g[3u];
    c = vec4<f32>(_e172.x, _e175, _e186.z, _e189);
    let _e191 = u;
    seam = smoothstep(0.82f, 1f, abs(_e191));
    let _e194 = u;
    hl = ((_e194 + 0.45f) / 0.16f);
    let _e197 = x_1;
    let _e198 = left;
    let _e200 = right;
    let _e201 = x_1;
    let _e205 = uniforms.ratio;
    rim = (1f - smoothstep(0f, 0.006f, (min((_e197 - _e198), (_e200 - _e201)) * _e205)));
    let _e209 = c;
    let _e212 = uniforms.shine;
    let _e213 = u;
    let _e215 = seam;
    let _e218 = rim;
    lit = (_e209.xyz * (1f - (_e212 * (((0.08f * _e213) + (0.45f * _e215)) + (0.4f * _e218)))));
    let _e225 = uniforms.shine;
    let _e226 = hl;
    let _e228 = hl;
    let _e235 = c[3u];
    let _e237 = lit;
    lit = (_e237 + vec3(((_e225 * ((0.22f * exp((-(_e226) * _e228))) + 0.05f)) * _e235)));
    let _e240 = lit;
    let _e242 = c[3u];
    let _e245 = uniforms.shine;
    let _e248 = mix(_e240, (vec3<f32>(0.93f, 0.96f, 0.97f) * _e242), vec3((0.05f * _e245)));
    c[0u] = _e248.x;
    c[1u] = _e248.y;
    c[2u] = _e248.z;
    let _e255 = left;
    let _e257 = left;
    let _e259 = x_1;
    let _e261 = right;
    let _e263 = right;
    let _e265 = x_1;
    inside = (smoothstep((_e255 - 0.002f), (_e257 + 0.002f), _e259) * (1f - smoothstep((_e261 - 0.002f), (_e263 + 0.002f), _e265)));
    let _e269 = x_1;
    let _e270 = cut_1;
    if (_e269 < _e270) {
        let _e272 = (*uv_2);
        param_15 = _e272;
        let _e273 = getToColor((&param_15));
        local = _e273;
    } else {
        let _e274 = (*uv_2);
        param_16 = _e274;
        let _e275 = getFromColor((&param_16));
        local = _e275;
    }
    let _e276 = local;
    clear = _e276;
    let _e278 = uniforms.shine;
    let _e280 = right;
    let _e282 = right;
    let _e284 = x_1;
    let _e287 = x_1;
    let _e288 = right;
    let _e291 = uniforms.ratio;
    shadow = (((0.2f * _e278) * smoothstep((_e280 - 0.002f), (_e282 + 0.002f), _e284)) * (1f - smoothstep(0f, 0.03f, ((_e287 - _e288) * _e291))));
    let _e296 = shadow;
    let _e298 = clear;
    let _e300 = (_e298.xyz * (1f - _e296));
    clear[0u] = _e300.x;
    clear[1u] = _e300.y;
    clear[2u] = _e300.z;
    let _e307 = clear;
    let _e308 = c;
    let _e309 = inside;
    return mix(_e307, _e308, vec4(_e309));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.paneWidth = params.pane_width;
    uniforms.ribs = params.ribs;
    uniforms.strength = params.strength;
    uniforms.shine = params.shine;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
