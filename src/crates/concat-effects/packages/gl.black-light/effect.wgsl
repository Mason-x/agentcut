// Adapted from gl-transitions@3.7.0 (BlackLight)
struct Params {
    glow: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    glow: f32,
}

var<private> uniforms: GlUniforms;


fn fluorescence(c: ptr<function, vec3<f32>>) -> vec3<f32> {
    var mx: f32;
    var mn: f32;
    var s: f32;
    var hue: vec3<f32>;
    var neon: vec3<f32>;
    var white: vec3<f32>;

    let _e53 = (*c)[0u];
    let _e55 = (*c)[1u];
    let _e57 = (*c)[2u];
    mx = max(_e53, max(_e55, _e57));
    let _e61 = (*c)[0u];
    let _e63 = (*c)[1u];
    let _e65 = (*c)[2u];
    mn = min(_e61, min(_e63, _e65));
    let _e68 = mx;
    let _e69 = mn;
    s = (_e68 - _e69);
    let _e71 = (*c);
    let _e72 = mn;
    let _e75 = s;
    hue = ((_e71 - vec3(_e72)) / vec3((_e75 + 0.001f)));
    let _e79 = hue;
    let _e80 = hue;
    let _e82 = s;
    let _e84 = s;
    let _e87 = mx;
    neon = (((((_e79 * _e80) * _e82) * smoothstep(0.1f, 0.7f, _e84)) * _e87) * 1.6f);
    let _e90 = mn;
    white = (vec3<f32>(0.62f, 0.5f, 1f) * smoothstep(0.55f, 0.95f, _e90));
    let _e93 = mx;
    let _e96 = neon;
    let _e98 = white;
    return (((vec3<f32>(0.07f, 0.02f, 0.14f) * (0.3f + _e93)) + _e96) + _e98);
}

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

fn halo(uv_2: ptr<function, vec2<f32>>, incoming: ptr<function, bool>, asp: ptr<function, vec2<f32>>) -> vec3<f32> {
    var s_1: vec3<f32>;
    var i: i32;
    var an: f32;
    var o: vec2<f32>;
    var c_1: vec4<f32>;
    var local: vec4<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec3<f32>;

    s_1 = vec3<f32>(0f, 0f, 0f);
    i = 0i;
    loop {
        let _e57 = i;
        if (_e57 < 6i) {
            let _e59 = i;
            an = ((1.047f * f32(_e59)) + 0.5f);
            let _e63 = an;
            let _e65 = an;
            let _e69 = (*asp);
            o = ((vec2<f32>(cos(_e63), sin(_e65)) * 0.022f) * _e69);
            let _e71 = (*incoming);
            if _e71 {
                let _e72 = (*uv_2);
                let _e73 = o;
                param = (_e72 + _e73);
                let _e75 = getToColor((&param));
                local = _e75;
            } else {
                let _e76 = (*uv_2);
                let _e77 = o;
                param_1 = (_e76 + _e77);
                let _e79 = getFromColor((&param_1));
                local = _e79;
            }
            let _e80 = local;
            c_1 = _e80;
            let _e81 = c_1;
            param_2 = _e81.xyz;
            let _e83 = fluorescence((&param_2));
            let _e84 = s_1;
            s_1 = (_e84 + _e83);
            continue;
        } else {
            break;
        }
        continuing {
            let _e86 = i;
            i = (_e86 + 1i);
        }
    }
    let _e88 = s_1;
    return (_e88 / vec3(6f));
}

fn gl_transition(uv_3: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p: f32;
    var asp_1: vec2<f32>;
    var a: vec4<f32>;
    var param_3: vec2<f32>;
    var b: vec4<f32>;
    var param_4: vec2<f32>;
    var k: f32;
    var ua: vec3<f32>;
    var param_5: vec3<f32>;
    var ub: vec3<f32>;
    var param_6: vec3<f32>;
    var gb: f32;
    var s_2: f32;
    var h: vec3<f32>;
    var param_7: vec2<f32>;
    var param_8: bool;
    var param_9: vec2<f32>;
    var param_10: vec2<f32>;
    var param_11: bool;
    var param_12: vec2<f32>;
    var dark: vec3<f32>;
    var day: vec3<f32>;

    let _e69 = uniforms.progress;
    p = _e69;
    let _e71 = uniforms.ratio;
    asp_1 = vec2<f32>((1f / _e71), 1f);
    let _e74 = (*uv_3);
    param_3 = _e74;
    let _e75 = getFromColor((&param_3));
    a = _e75;
    let _e76 = (*uv_3);
    param_4 = _e76;
    let _e77 = getToColor((&param_4));
    b = _e77;
    let _e78 = p;
    let _e80 = p;
    k = (smoothstep(0.05f, 0.3f, _e78) * (1f - smoothstep(0.7f, 0.95f, _e80)));
    let _e84 = a;
    param_5 = _e84.xyz;
    let _e86 = fluorescence((&param_5));
    ua = _e86;
    let _e87 = b;
    param_6 = _e87.xyz;
    let _e89 = fluorescence((&param_6));
    ub = _e89;
    let _e90 = ub;
    gb = dot(_e90, vec3<f32>(0.33f, 0.33f, 0.33f));
    let _e92 = p;
    let _e95 = gb;
    s_2 = clamp((((_e92 - 0.32f) * 4f) + ((_e95 - 0.3f) * 1.5f)), 0f, 1f);
    let _e100 = s_2;
    let _e101 = p;
    let _e103 = k;
    s_2 = mix(_e100, smoothstep(0.35f, 0.65f, _e101), (1f - _e103));
    let _e106 = (*uv_3);
    param_7 = _e106;
    param_8 = false;
    let _e107 = asp_1;
    param_9 = _e107;
    let _e108 = halo((&param_7), (&param_8), (&param_9));
    let _e109 = (*uv_3);
    param_10 = _e109;
    param_11 = true;
    let _e110 = asp_1;
    param_12 = _e110;
    let _e111 = halo((&param_10), (&param_11), (&param_12));
    let _e112 = s_2;
    h = mix(_e108, _e111, vec3(_e112));
    let _e115 = ua;
    let _e116 = ub;
    let _e117 = s_2;
    let _e121 = uniforms.glow;
    let _e123 = h;
    dark = (mix(_e115, _e116, vec3(_e117)) + (_e123 * (_e121 * 0.5f)));
    let _e126 = a;
    let _e128 = b;
    let _e130 = s_2;
    day = mix(_e126.xyz, _e128.xyz, vec3(_e130));
    let _e133 = day;
    let _e134 = dark;
    let _e135 = k;
    let _e138 = min(mix(_e133, _e134, vec3(_e135)), vec3<f32>(1f, 1f, 1f));
    let _e140 = a[3u];
    let _e142 = b[3u];
    let _e143 = s_2;
    return vec4<f32>(_e138.x, _e138.y, _e138.z, mix(_e140, _e142, _e143));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.glow = params.glow;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
