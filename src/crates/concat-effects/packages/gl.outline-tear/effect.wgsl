// Adapted from gl-transitions@3.7.0 (OutlineTear)
struct Params {
    rim: f32,
    roughness: f32,
    paper: vec4<f32>,
    shadow: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    rim: f32,
    roughness: f32,
    paper: vec4<f32>,
    shadow: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn torn(bg: ptr<function, vec4<f32>>, col: ptr<function, vec4<f32>>, e: ptr<function, f32>, limit: ptr<function, f32>, aa: ptr<function, f32>, fiber: ptr<function, f32>) -> vec4<f32> {
    var c: vec4<f32>;

    let _e62 = (*col);
    let _e65 = uniforms.paper;
    let _e67 = (*e);
    let _e68 = (*aa);
    let _e74 = uniforms.paper[3u];
    let _e76 = (*fiber);
    let _e79 = mix(_e62.xyz, _e65.xyz, vec3(((clamp((0.5f + (_e67 / _e68)), 0f, 1f) * _e74) * _e76)));
    let _e81 = (*col)[3u];
    c = vec4<f32>(_e79.x, _e79.y, _e79.z, _e81);
    let _e86 = (*bg);
    let _e87 = c;
    let _e88 = (*e);
    let _e89 = (*limit);
    let _e91 = (*aa);
    return mix(_e86, _e87, vec4(clamp((0.5f - ((_e88 - _e89) / _e91)), 0f, 1f)));
}

fn tri(x: ptr<function, f32>) -> f32 {
    let _e56 = (*x);
    return (abs((fract(_e56) - 0.5f)) - 0.25f);
}

fn fibers(x_1: ptr<function, f32>, seed: ptr<function, f32>) -> f32 {
    var param: f32;

    let _e59 = uniforms.rim;
    let _e60 = (*x_1);
    let _e62 = (*seed);
    let _e67 = (*x_1);
    let _e69 = (*seed);
    param = ((_e67 * 89f) + _e69);
    let _e71 = tri((&param));
    return (_e59 * ((0.7f + (0.3f * sin(((_e60 * 41f) + _e62)))) + (0.4f * _e71)));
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

fn jag(x_2: ptr<function, f32>) -> f32 {
    var param_1: f32;
    var param_2: f32;

    let _e59 = uniforms.roughness;
    let _e60 = (*x_2);
    let _e65 = (*x_2);
    let _e67 = (*x_2);
    param_1 = ((_e65 * 23f) + sin((_e67 * 7f)));
    let _e71 = tri((&param_1));
    let _e74 = (*x_2);
    let _e76 = (*x_2);
    param_2 = ((_e74 * 61f) + (0.6f * sin((_e76 * 17f))));
    let _e81 = tri((&param_2));
    return (_e59 * (((0.2f * sin(((_e60 * 13f) + 1.1f))) + (0.5f * _e71)) + (0.25f * _e81)));
}

fn gl_luma(p: ptr<function, vec2<f32>>) -> f32 {
    var param_3: vec2<f32>;

    let _e57 = (*p);
    param_3 = _e57;
    let _e58 = getFromColor((&param_3));
    return dot(_e58.xyz, vec3<f32>(0.299f, 0.587f, 0.114f));
}

fn knot(i: ptr<function, f32>) -> f32 {
    var x_3: f32;
    var prev: f32;
    var param_4: vec2<f32>;
    var sw: f32;
    var sy: f32;
    var j: i32;
    var y: f32;
    var cur: f32;
    var param_5: vec2<f32>;
    var m: f32;
    var d: f32;
    var w: f32;

    let _e68 = (*i);
    let _e71 = uniforms.ratio;
    x_3 = clamp(((_e68 * 0.2f) / _e71), 0f, 1f);
    let _e74 = x_3;
    param_4 = vec2<f32>(_e74, 0.15f);
    let _e76 = gl_luma((&param_4));
    prev = _e76;
    sw = 0.0001f;
    sy = 0.00005f;
    j = 1i;
    loop {
        let _e77 = j;
        if (_e77 < 9i) {
            let _e79 = j;
            y = mix(0.15f, 0.85f, (f32(_e79) / 8f));
            let _e83 = x_3;
            let _e84 = y;
            param_5 = vec2<f32>(_e83, _e84);
            let _e86 = gl_luma((&param_5));
            cur = _e86;
            let _e87 = y;
            m = (_e87 - 0.04375f);
            let _e89 = cur;
            let _e90 = prev;
            let _e94 = m;
            d = ((4f * abs((_e89 - _e90))) * (1f - (1.2f * abs((_e94 - 0.5f)))));
            let _e100 = d;
            let _e101 = d;
            let _e103 = d;
            let _e105 = d;
            w = (((_e100 * _e101) * _e103) * _e105);
            let _e107 = w;
            let _e108 = sw;
            sw = (_e108 + _e107);
            let _e110 = w;
            let _e111 = m;
            let _e113 = sy;
            sy = (_e113 + (_e110 * _e111));
            let _e115 = cur;
            prev = _e115;
            continue;
        } else {
            break;
        }
        continuing {
            let _e116 = j;
            j = (_e116 + 1i);
        }
    }
    let _e118 = sy;
    let _e119 = sw;
    return (_e118 / _e119);
}

fn outline(x_4: ptr<function, f32>) -> f32 {
    var u: f32;
    var i_1: f32;
    var f: f32;
    var a: f32;
    var param_6: f32;
    var b: f32;
    var param_7: f32;
    var c_1: f32;
    var param_8: f32;

    let _e65 = (*x_4);
    let _e67 = uniforms.ratio;
    u = ((_e65 * _e67) / 0.2f);
    let _e70 = u;
    i_1 = floor((_e70 + 0.5f));
    let _e73 = u;
    let _e74 = i_1;
    f = ((_e73 - _e74) + 0.5f);
    let _e77 = i_1;
    param_6 = (_e77 - 1f);
    let _e79 = knot((&param_6));
    a = _e79;
    let _e80 = i_1;
    param_7 = _e80;
    let _e81 = knot((&param_7));
    b = _e81;
    let _e82 = i_1;
    param_8 = (_e82 + 1f);
    let _e84 = knot((&param_8));
    c_1 = _e84;
    let _e85 = f;
    let _e88 = f;
    let _e91 = a;
    let _e93 = f;
    let _e95 = f;
    let _e96 = f;
    let _e99 = b;
    let _e102 = f;
    let _e104 = f;
    let _e106 = c_1;
    return (((((0.5f * (1f - _e85)) * (1f - _e88)) * _e91) + (((0.5f + _e93) - (_e95 * _e96)) * _e99)) + (((0.5f * _e102) * _e104) * _e106));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p_1: f32;
    var xr: f32;
    var y0_: f32;
    var param_9: f32;
    var edge: f32;
    var param_10: f32;
    var reach: f32;
    var move_: f32;
    var up: f32;
    var down: f32;
    var fiber_1: f32;
    var aa_1: f32;
    var ty: f32;
    var by: f32;
    var to: vec4<f32>;
    var param_11: vec2<f32>;
    var d_1: f32;
    var sh: f32;
    var c_2: vec4<f32>;
    var param_12: vec2<f32>;
    var param_13: f32;
    var param_14: f32;
    var param_15: vec4<f32>;
    var param_16: vec4<f32>;
    var param_17: f32;
    var param_18: f32;
    var param_19: f32;
    var param_20: f32;
    var param_21: vec2<f32>;
    var param_22: f32;
    var param_23: f32;
    var param_24: vec4<f32>;
    var param_25: vec4<f32>;
    var param_26: f32;
    var param_27: f32;
    var param_28: f32;
    var param_29: f32;

    let _e94 = uniforms.progress;
    p_1 = _e94;
    let _e96 = (*uv_2)[0u];
    let _e98 = uniforms.ratio;
    xr = (_e96 * _e98);
    let _e101 = (*uv_2)[0u];
    param_9 = _e101;
    let _e102 = outline((&param_9));
    y0_ = _e102;
    let _e103 = y0_;
    let _e104 = xr;
    param_10 = _e104;
    let _e105 = jag((&param_10));
    edge = (_e103 + _e105);
    let _e108 = uniforms.roughness;
    let _e112 = uniforms.rim;
    reach = (((0.85f + (0.5f * _e108)) + (2f * _e112)) + 0.02f);
    let _e116 = reach;
    let _e117 = p_1;
    let _e119 = p_1;
    let _e121 = p_1;
    move_ = (((_e116 * _e117) * _e119) * (0.2f + (0.8f * _e121)));
    let _e125 = move_;
    let _e127 = (*uv_2)[0u];
    let _e130 = p_1;
    up = (_e125 * (1f + ((0.12f * (1f - _e127)) * (1f - _e130))));
    let _e135 = move_;
    let _e137 = (*uv_2)[0u];
    let _e139 = p_1;
    down = (_e135 * (1f + ((0.12f * _e137) * (1f - _e139))));
    let _e144 = p_1;
    fiber_1 = smoothstep(0f, 0.15f, _e144);
    aa_1 = 0.0015f;
    let _e147 = (*uv_2)[1u];
    let _e148 = up;
    ty = (_e147 - _e148);
    let _e151 = (*uv_2)[1u];
    let _e152 = down;
    by = (_e151 + _e152);
    let _e154 = (*uv_2);
    param_11 = _e154;
    let _e155 = getToColor((&param_11));
    to = _e155;
    let _e156 = y0_;
    let _e157 = ty;
    let _e160 = by;
    let _e161 = y0_;
    d_1 = min((0.7f * (_e156 - _e157)), (1.5f * (_e160 - _e161)));
    let _e167 = uniforms.shadow[3u];
    let _e168 = fiber_1;
    let _e170 = p_1;
    let _e174 = d_1;
    sh = (((_e167 * _e168) * (1f - smoothstep(0.7f, 1f, _e170))) * (1f - smoothstep(-0.02f, 0.07f, _e174)));
    let _e178 = to;
    let _e181 = uniforms.shadow;
    let _e183 = sh;
    let _e185 = mix(_e178.xyz, _e181.xyz, vec3(_e183));
    let _e187 = to[3u];
    c_2 = vec4<f32>(_e185.x, _e185.y, _e185.z, _e187);
    let _e193 = (*uv_2)[0u];
    let _e194 = by;
    param_12 = vec2<f32>(_e193, min(_e194, 1f));
    let _e197 = getFromColor((&param_12));
    let _e198 = by;
    let _e199 = edge;
    let _e201 = xr;
    param_13 = _e201;
    param_14 = 2f;
    let _e202 = fibers((&param_13), (&param_14));
    let _e204 = fiber_1;
    let _e207 = c_2;
    param_15 = _e207;
    param_16 = _e197;
    param_17 = (_e198 - _e199);
    param_18 = (((_e202 * 1.4f) * _e204) + 0.003f);
    let _e208 = aa_1;
    param_19 = _e208;
    let _e209 = fiber_1;
    param_20 = _e209;
    let _e210 = torn((&param_15), (&param_16), (&param_17), (&param_18), (&param_19), (&param_20));
    c_2 = _e210;
    let _e212 = (*uv_2)[0u];
    let _e213 = ty;
    param_21 = vec2<f32>(_e212, max(_e213, 0f));
    let _e216 = getFromColor((&param_21));
    let _e217 = edge;
    let _e218 = ty;
    let _e220 = xr;
    param_22 = _e220;
    param_23 = 0f;
    let _e221 = fibers((&param_22), (&param_23));
    let _e222 = fiber_1;
    let _e224 = c_2;
    param_24 = _e224;
    param_25 = _e216;
    param_26 = (_e217 - _e218);
    param_27 = (_e221 * _e222);
    let _e225 = aa_1;
    param_28 = _e225;
    let _e226 = fiber_1;
    param_29 = _e226;
    let _e227 = torn((&param_24), (&param_25), (&param_26), (&param_27), (&param_28), (&param_29));
    c_2 = _e227;
    let _e228 = c_2;
    return _e228;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.rim = params.rim;
    uniforms.roughness = params.roughness;
    uniforms.paper = params.paper;
    uniforms.shadow = params.shadow;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
