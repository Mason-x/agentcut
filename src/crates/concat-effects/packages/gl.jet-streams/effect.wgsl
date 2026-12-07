// Adapted from gl-transitions@3.7.0 (JetStreams)
struct Params {
    bands: f32,
    wind: f32,
    storm: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    bands: f32,
    wind: f32,
    storm: f32,
}

var<private> uniforms: GlUniforms;


fn gl_hash(p: ptr<function, vec2<f32>>) -> f32 {
    var q: vec3<f32>;

    let _e66 = (*p);
    q = fract((_e66.xyx * 0.1031f));
    let _e70 = q;
    let _e71 = q;
    let _e76 = q;
    q = (_e76 + vec3(dot(_e70, (_e71.yzx + vec3(33.33f)))));
    let _e80 = q[0u];
    let _e82 = q[1u];
    let _e85 = q[2u];
    return fract(((_e80 + _e82) * _e85));
}

fn noise(p_1: ptr<function, vec2<f32>>) -> f32 {
    var i: vec2<f32>;
    var f: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;

    let _e71 = (*p_1);
    i = floor(_e71);
    let _e73 = (*p_1);
    let _e74 = i;
    f = (_e73 - _e74);
    let _e76 = f;
    let _e77 = f;
    let _e79 = f;
    f = ((_e76 * _e77) * (vec2(3f) - (_e79 * 2f)));
    let _e84 = i;
    param = _e84;
    let _e85 = gl_hash((&param));
    let _e86 = i;
    param_1 = (_e86 + vec2<f32>(1f, 0f));
    let _e88 = gl_hash((&param_1));
    let _e90 = f[0u];
    let _e92 = i;
    param_2 = (_e92 + vec2<f32>(0f, 1f));
    let _e94 = gl_hash((&param_2));
    let _e95 = i;
    param_3 = (_e95 + vec2(1f));
    let _e98 = gl_hash((&param_3));
    let _e100 = f[0u];
    let _e103 = f[1u];
    return mix(mix(_e85, _e88, _e90), mix(_e94, _e98, _e100), _e103);
}

fn getToColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn pm(c: ptr<function, vec4<f32>>) -> vec4<f32> {
    let _e65 = (*c);
    let _e68 = (*c)[3u];
    let _e69 = (_e65.xyz * _e68);
    let _e71 = (*c)[3u];
    return vec4<f32>(_e69.x, _e69.y, _e69.z, _e71);
}

fn getFromColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn mirrored(u: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e65 = (*u);
    let _e66 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e65 - (floor((_e65 / _e66)) * _e66)))));
}

fn flow(q_1: ptr<function, vec2<f32>>) -> vec2<f32> {
    var k: f32;
    var sk: f32;
    var ck: f32;
    var h: f32;
    var ph: f32;
    var sp: f32;
    var cp: f32;
    var f_1: f32;
    var g: vec2<f32>;
    var m: vec2<f32>;
    var s: vec2<f32>;
    var u_1: f32;
    var w: f32;

    let _e79 = uniforms.bands;
    k = (3.1415927f * _e79);
    let _e81 = k;
    let _e83 = (*q_1)[1u];
    sk = sin((_e81 * _e83));
    let _e86 = k;
    let _e88 = (*q_1)[1u];
    ck = cos((_e86 * _e88));
    let _e92 = uniforms.bands;
    let _e95 = (*q_1)[1u];
    h = ((2f * _e92) * _e95);
    let _e98 = (*q_1)[0u];
    let _e100 = h;
    ph = ((13f * _e98) + (1.3f * sin(_e100)));
    let _e104 = ph;
    sp = (0.009f * sin(_e104));
    let _e107 = ph;
    cp = (0.009f * cos(_e107));
    let _e110 = k;
    let _e112 = sp;
    let _e114 = ck;
    f_1 = (((0.62f / _e110) + _e112) * _e114);
    let _e116 = cp;
    let _e118 = ck;
    let _e121 = uniforms.bands;
    let _e123 = h;
    let _e126 = cp;
    let _e128 = ck;
    let _e130 = k;
    let _e131 = sp;
    let _e134 = sk;
    g = vec2<f32>(((13f * _e116) * _e118), (((((2.6f * _e121) * cos(_e123)) * _e126) * _e128) - ((0.62f + (_e130 * _e131)) * _e134)));
    let _e139 = (*q_1)[0u];
    let _e142 = (*q_1)[1u];
    let _e146 = (*q_1)[0u];
    let _e149 = (*q_1)[1u];
    m = (sin((vec2<f32>(((26f * _e139) - (29f * _e142)), ((20f * _e146) + (33f * _e149))) + vec2(0.7f))) * 0.00175f);
    let _e158 = m[1u];
    let _e161 = m[0u];
    let _e165 = m[0u];
    let _e168 = m[1u];
    let _e172 = g;
    g = (_e172 + vec2<f32>(((20f * _e158) - (26f * _e161)), ((29f * _e165) + (33f * _e168))));
    let _e174 = (*q_1);
    s = ((_e174 - vec2<f32>(0.14f, -0.13f)) / vec2<f32>(0.2f, 0.105f));
    let _e177 = s;
    let _e178 = s;
    u_1 = exp((-0.35f * dot(_e177, _e178)));
    let _e182 = u_1;
    let _e183 = u_1;
    let _e186 = uniforms.storm;
    w = ((_e182 * _e183) * min(_e186, 1f));
    let _e189 = g;
    let _e190 = w;
    let _e193 = f_1;
    let _e195 = w;
    let _e198 = uniforms.storm;
    let _e200 = u_1;
    let _e202 = u_1;
    let _e204 = u_1;
    let _e208 = s;
    g = ((_e189 * (1f - _e190)) + ((_e208 * ((((_e193 * 0.7f) * _e195) - ((((0.1f * _e198) * _e200) * _e202) * _e204)) * 2f)) / vec2<f32>(0.2f, 0.105f)));
    let _e213 = g[1u];
    let _e215 = g[0u];
    return vec2<f32>(_e213, -(_e215));
}

fn carry(q_2: ptr<function, vec2<f32>>, t: ptr<function, f32>) -> vec2<f32> {
    var dt: f32;
    var v: vec2<f32>;
    var param_4: vec2<f32>;
    var i_1: i32;
    var param_5: vec2<f32>;

    let _e71 = (*t);
    dt = (_e71 / 13f);
    let _e73 = (*q_2);
    param_4 = _e73;
    let _e74 = flow((&param_4));
    v = _e74;
    i_1 = 0i;
    loop {
        let _e75 = i_1;
        if (_e75 < 13i) {
            let _e77 = (*q_2);
            let _e78 = dt;
            let _e80 = v;
            param_5 = (_e77 + (_e80 * (0.5f * _e78)));
            let _e83 = flow((&param_5));
            v = _e83;
            let _e84 = dt;
            let _e85 = v;
            let _e87 = (*q_2);
            (*q_2) = (_e87 + (_e85 * _e84));
            continue;
        } else {
            break;
        }
        continuing {
            let _e89 = i_1;
            i_1 = (_e89 + 1i);
        }
    }
    let _e91 = (*q_2);
    return _e91;
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var t_1: f32;
    var span: f32;
    var asp: vec2<f32>;
    var x: vec2<f32>;
    var qa: vec2<f32>;
    var param_6: vec2<f32>;
    var param_7: f32;
    var qb: vec2<f32>;
    var param_8: vec2<f32>;
    var param_9: f32;
    var calm: f32;
    var smear: f32;
    var a: vec4<f32>;
    var b: vec4<f32>;
    var j: i32;
    var o: vec2<f32>;
    var param_10: vec2<f32>;
    var param_11: vec2<f32>;
    var param_12: vec4<f32>;
    var param_13: vec2<f32>;
    var param_14: vec2<f32>;
    var param_15: vec4<f32>;
    var n: f32;
    var param_16: vec2<f32>;
    var param_17: vec2<f32>;
    var e: f32;
    var col: vec4<f32>;
    var local: vec4<f32>;

    let _e94 = uniforms.progress;
    let _e96 = uniforms.progress;
    t_1 = mix(_e94, smoothstep(0f, 1f, _e96), 0.8f);
    let _e100 = uniforms.wind;
    span = (2.6f * _e100);
    let _e103 = uniforms.ratio;
    asp = vec2<f32>(_e103, 1f);
    let _e105 = (*uv_2);
    let _e108 = asp;
    x = ((_e105 - vec2(0.5f)) * _e108);
    let _e110 = span;
    let _e112 = t_1;
    let _e114 = x;
    param_6 = _e114;
    param_7 = (-(_e110) * _e112);
    let _e115 = carry((&param_6), (&param_7));
    qa = _e115;
    let _e116 = span;
    let _e117 = t_1;
    let _e120 = x;
    param_8 = _e120;
    param_9 = (_e116 * (1f - _e117));
    let _e121 = carry((&param_8), (&param_9));
    qb = _e121;
    let _e123 = uniforms.progress;
    let _e126 = uniforms.progress;
    calm = ((4f * _e123) * (1f - _e126));
    let _e129 = calm;
    let _e131 = calm;
    smear = ((0.045f * _e129) * _e131);
    a = vec4<f32>(0f, 0f, 0f, 0f);
    b = vec4<f32>(0f, 0f, 0f, 0f);
    j = -4i;
    loop {
        let _e133 = j;
        if (_e133 <= 4i) {
            let _e135 = j;
            let _e137 = smear;
            o = vec2<f32>(((f32(_e135) * _e137) * 0.25f), 0f);
            let _e141 = qa;
            let _e142 = o;
            let _e144 = asp;
            param_10 = (((_e141 + _e142) / _e144) + vec2(0.5f));
            let _e148 = mirrored((&param_10));
            param_11 = _e148;
            let _e149 = getFromColor((&param_11));
            param_12 = _e149;
            let _e150 = pm((&param_12));
            let _e151 = a;
            a = (_e151 + _e150);
            let _e153 = qb;
            let _e154 = o;
            let _e156 = asp;
            param_13 = (((_e153 + _e154) / _e156) + vec2(0.5f));
            let _e160 = mirrored((&param_13));
            param_14 = _e160;
            let _e161 = getToColor((&param_14));
            param_15 = _e161;
            let _e162 = pm((&param_15));
            let _e163 = b;
            b = (_e163 + _e162);
            continue;
        } else {
            break;
        }
        continuing {
            let _e165 = j;
            j = (_e165 + 1i);
        }
    }
    let _e167 = qa;
    param_16 = (_e167 * vec2<f32>(2.2f, 17f));
    let _e169 = noise((&param_16));
    let _e171 = qb;
    param_17 = ((_e171 * vec2<f32>(3f, 31f)) + vec2(9f));
    let _e175 = noise((&param_17));
    n = ((0.65f * _e169) + (0.35f * _e175));
    let _e179 = uniforms.progress;
    e = mix(-0.25f, 1.25f, smoothstep(0.15f, 0.85f, _e179));
    let _e182 = a;
    let _e183 = b;
    let _e184 = n;
    let _e186 = n;
    let _e188 = e;
    col = (mix(_e182, _e183, vec4(smoothstep((_e184 - 0.22f), (_e186 + 0.22f), _e188))) / vec4(9f));
    let _e195 = col[3u];
    if (_e195 > 0f) {
        let _e197 = col;
        let _e200 = col[3u];
        let _e202 = (_e197.xyz / vec3(_e200));
        let _e204 = col[3u];
        local = vec4<f32>(_e202.x, _e202.y, _e202.z, _e204);
    } else {
        local = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e209 = local;
    return _e209;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.bands = params.bands;
    uniforms.wind = params.wind;
    uniforms.storm = params.storm;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
