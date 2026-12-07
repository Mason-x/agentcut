// Adapted from gl-transitions@3.7.0 (SandThrough)
struct Params {
    pad: f32,
    seed: f32,
    primer: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    pad: f32,
    seed: f32,
    primer: vec4<f32>,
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

fn noise(p: ptr<function, vec2<f32>>) -> f32 {
    var i: vec2<f32>;
    var f: vec2<f32>;
    var h: vec4<f32>;

    let _e68 = (*p);
    i = floor(_e68);
    let _e70 = (*p);
    f = fract(_e70);
    let _e72 = f;
    let _e73 = f;
    let _e75 = f;
    f = ((_e72 * _e73) * (vec2(3f) - (_e75 * 2f)));
    let _e81 = i[0u];
    let _e83 = i[1u];
    let _e87 = i[0u];
    let _e90 = i[1u];
    let _e94 = i[0u];
    let _e96 = i[1u];
    let _e101 = i[0u];
    let _e104 = i[1u];
    let _e111 = uniforms.seed;
    h = fract(((vec4<f32>((_e81 + (_e83 * 57f)), ((_e87 + 1f) + (_e90 * 57f)), (_e94 + ((_e96 + 1f) * 57f)), ((_e101 + 1f) + ((_e104 + 1f) * 57f))) * 0.1031f) + vec4((_e111 * 0.37f))));
    let _e116 = h;
    let _e117 = h;
    h = fract(((_e116 * (_e117 + vec4(33.33f))) * 4.17f));
    let _e124 = h[0u];
    let _e126 = h[1u];
    let _e128 = f[0u];
    let _e131 = h[2u];
    let _e133 = h[3u];
    let _e135 = f[0u];
    let _e138 = f[1u];
    return mix(mix(_e124, _e126, _e128), mix(_e131, _e133, _e135), _e138);
}

fn path(s: ptr<function, f32>) -> vec2<f32> {
    let _e65 = (*s);
    let _e68 = uniforms.seed;
    let _e77 = uniforms.ratio;
    let _e79 = (*s);
    let _e82 = uniforms.seed;
    return vec2<f32>(((0.5f + (0.42f * sin(((6.2832f * ((1.25f * _e65) + (0.07f * _e68))) - 1.2f)))) * _e77), (0.5f + (0.38f * sin(((6.2832f * ((2.1f * _e79) + (0.11f * _e82))) + 0.4f)))));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var t: f32;
    var p_1: vec2<f32>;
    var wear: f32;
    var dust: f32;
    var i_1: i32;
    var s_1: f32;
    var c: vec2<f32>;
    var param: f32;
    var w: f32;
    var d2_: f32;
    var paint: f32;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var aa: f32;
    var primed: f32;
    var bare: f32;
    var a: vec4<f32>;
    var param_3: vec2<f32>;
    var scuff: f32;
    var scratch: f32;
    var param_4: vec2<f32>;
    var c_1: vec4<f32>;
    var param_5: vec2<f32>;
    var param_6: vec2<f32>;

    let _e90 = uniforms.progress;
    t = _e90;
    let _e92 = (*uv_2)[0u];
    let _e94 = uniforms.ratio;
    let _e97 = (*uv_2)[1u];
    p_1 = vec2<f32>((_e92 * _e94), _e97);
    wear = 0f;
    dust = 0f;
    i_1 = 0i;
    loop {
        let _e99 = i_1;
        if (_e99 < 14i) {
            let _e101 = i_1;
            s_1 = (f32(_e101) / 13f);
            let _e104 = s_1;
            param = _e104;
            let _e105 = path((&param));
            c = _e105;
            let _e106 = t;
            let _e108 = s_1;
            w = clamp((((_e106 * 1.15f) - (_e108 * 0.8f)) / 0.24f), 0f, 1f);
            let _e113 = p_1;
            let _e114 = c;
            let _e116 = p_1;
            let _e117 = c;
            let _e121 = uniforms.pad;
            let _e123 = uniforms.pad;
            d2_ = (dot((_e113 - _e114), (_e116 - _e117)) / (_e121 * _e123));
            let _e126 = w;
            let _e128 = w;
            let _e130 = d2_;
            let _e134 = wear;
            wear = (_e134 + (((1.6f * _e126) * _e128) * exp(-(_e130))));
            let _e136 = w;
            let _e137 = w;
            let _e141 = d2_;
            let _e146 = dust;
            dust = (_e146 + (((_e136 * (1f - _e137)) * 4f) * exp((-(_e141) * 0.5f))));
            continue;
        } else {
            break;
        }
        continuing {
            let _e148 = i_1;
            i_1 = (_e148 + 1i);
        }
    }
    let _e150 = p_1;
    param_1 = (_e150 * 9f);
    let _e152 = noise((&param_1));
    let _e155 = p_1;
    param_2 = (_e155 * 31f);
    let _e157 = noise((&param_2));
    paint = ((0.85f + (0.3f * _e152)) + (0.1f * _e157));
    let _e160 = t;
    let _e163 = wear;
    wear = (_e163 + (1.6f * smoothstep(0.6f, 1f, _e160)));
    aa = 0.04f;
    let _e165 = paint;
    let _e166 = aa;
    let _e168 = paint;
    let _e169 = aa;
    let _e171 = wear;
    primed = smoothstep((_e165 - _e166), (_e168 + _e169), _e171);
    let _e173 = paint;
    let _e175 = paint;
    let _e177 = aa;
    let _e180 = wear;
    bare = smoothstep((_e173 + 0.22f), ((_e175 + 0.22f) + (_e177 * 1.5f)), _e180);
    let _e182 = (*uv_2);
    param_3 = _e182;
    let _e183 = getFromColor((&param_3));
    a = _e183;
    let _e184 = paint;
    let _e185 = wear;
    let _e187 = primed;
    scuff = (smoothstep(0f, _e184, _e185) * (1f - _e187));
    let _e190 = p_1;
    let _e193 = p_1;
    param_4 = (_e193 * 40f);
    let _e195 = noise((&param_4));
    scratch = (0.5f + (0.5f * sin(((dot(_e190, vec2<f32>(0.8f, 0.6f)) * 900f) + (_e195 * 20f)))));
    let _e201 = a;
    let _e203 = a;
    let _e210 = scuff;
    let _e213 = mix(_e201.xyz, ((vec3(dot(_e203.xyz, vec3<f32>(0.3f, 0.59f, 0.11f))) * 0.85f) + vec3(0.25f)), vec3((0.45f * _e210)));
    a[0u] = _e213.x;
    a[1u] = _e213.y;
    a[2u] = _e213.z;
    let _e220 = scuff;
    let _e222 = scratch;
    let _e224 = a;
    let _e227 = (_e224.xyz + vec3(((0.06f * _e220) * _e222)));
    a[0u] = _e227.x;
    a[1u] = _e227.y;
    a[2u] = _e227.z;
    let _e234 = a;
    let _e236 = uniforms.primer;
    let _e238 = p_1;
    param_5 = (_e238 * 60f);
    let _e240 = noise((&param_5));
    let _e243 = (_e236.xyz * (0.92f + (0.08f * _e240)));
    let _e246 = uniforms.primer[3u];
    let _e251 = primed;
    c_1 = mix(_e234, vec4<f32>(_e243.x, _e243.y, _e243.z, _e246), vec4(_e251));
    let _e254 = c_1;
    let _e255 = (*uv_2);
    param_6 = _e255;
    let _e256 = getToColor((&param_6));
    let _e257 = bare;
    c_1 = mix(_e254, _e256, vec4(_e257));
    let _e260 = c_1;
    let _e263 = uniforms.primer;
    let _e265 = dust;
    let _e268 = t;
    let _e273 = mix(_e260.xyz, _e263.xyz, vec3(((0.35f * clamp(_e265, 0f, 1f)) * (1f - smoothstep(0.75f, 1f, _e268)))));
    c_1[0u] = _e273.x;
    c_1[1u] = _e273.y;
    c_1[2u] = _e273.z;
    let _e280 = c_1;
    return _e280;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.pad = params.pad;
    uniforms.seed = params.seed;
    uniforms.primer = params.primer;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
