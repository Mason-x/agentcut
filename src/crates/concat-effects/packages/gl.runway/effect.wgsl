// Adapted from gl-transitions@3.7.0 (Runway)
struct Params {
    lift: f32,
    reflection: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    lift: f32,
    reflection: f32,
}

var<private> uniforms: GlUniforms;


fn getFromColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn cover(q: ptr<function, vec2<f32>>, t: ptr<function, f32>, aa: ptr<function, f32>) -> f32 {
    var e: vec2<f32>;
    var local: f32;

    let _e52 = (*q);
    let _e53 = (*q);
    let _e58 = uniforms.ratio;
    e = (min(_e52, (vec2(1f) - _e53)) * vec2<f32>(_e58, 1f));
    let _e61 = (*t);
    if (_e61 > 0f) {
        let _e64 = e[0u];
        let _e66 = e[1u];
        let _e69 = (*t);
        let _e70 = (*aa);
        local = clamp((0.5f + ((min(_e64, _e66) * 1.5f) / (_e69 * _e70))), 0f, 1f);
    } else {
        local = 0f;
    }
    let _e75 = local;
    return _e75;
}

fn getToColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn hitTo(o: ptr<function, vec3<f32>>, d: ptr<function, vec3<f32>>) -> vec3<f32> {
    var t_1: f32;
    var h: vec3<f32>;

    let _e52 = (*o)[2u];
    let _e55 = (*d)[2u];
    t_1 = ((1f - _e52) / _e55);
    let _e57 = (*o);
    let _e58 = (*d);
    let _e59 = t_1;
    h = (_e57 + (_e58 * _e59));
    let _e63 = h[0u];
    let _e65 = uniforms.ratio;
    let _e69 = h[1u];
    let _e71 = (*d)[2u];
    let _e73 = t_1;
    return vec3<f32>(((_e63 / _e65) + 0.5f), _e69, select(-1f, _e73, (_e71 > 0f)));
}

fn mirrored(o_1: ptr<function, vec3<f32>>, r: ptr<function, vec3<f32>>) -> vec3<f32> {
    var h_1: vec3<f32>;
    var param: vec3<f32>;
    var param_1: vec3<f32>;
    var c: vec4<f32>;
    var param_2: vec2<f32>;
    var phi_279_: bool;
    var phi_286_: bool;
    var phi_293_: bool;
    var phi_300_: bool;

    let _e54 = (*o_1);
    param = _e54;
    let _e55 = (*r);
    param_1 = _e55;
    let _e56 = hitTo((&param), (&param_1));
    h_1 = _e56;
    let _e58 = h_1[2u];
    let _e59 = (_e58 <= 0f);
    phi_279_ = _e59;
    if !(_e59) {
        let _e62 = h_1[0u];
        phi_279_ = (_e62 < 0f);
    }
    let _e65 = phi_279_;
    phi_286_ = _e65;
    if !(_e65) {
        let _e68 = h_1[0u];
        phi_286_ = (_e68 > 1f);
    }
    let _e71 = phi_286_;
    phi_293_ = _e71;
    if !(_e71) {
        let _e74 = h_1[1u];
        phi_293_ = (_e74 < 0f);
    }
    let _e77 = phi_293_;
    phi_300_ = _e77;
    if !(_e77) {
        let _e80 = h_1[1u];
        phi_300_ = (_e80 > 1f);
    }
    let _e83 = phi_300_;
    if _e83 {
        return vec3<f32>(0f, 0f, 0f);
    }
    let _e84 = h_1;
    param_2 = _e84.xy;
    let _e86 = getToColor((&param_2));
    c = _e86;
    let _e87 = c;
    let _e90 = c[3u];
    let _e93 = h_1[1u];
    return ((_e87.xyz * _e90) * (1f - _e93));
}

fn haze(d_1: ptr<function, vec3<f32>>, w: ptr<function, f32>) -> vec4<f32> {
    var ca: vec4<f32>;
    var cb: vec4<f32>;
    var i: i32;
    var k: f32;
    var q_1: vec2<f32>;
    var fa: vec4<f32>;
    var param_3: vec2<f32>;
    var fb: vec4<f32>;
    var param_4: vec2<f32>;
    var c_1: vec4<f32>;
    var e_1: f32;

    ca = vec4<f32>(0f, 0f, 0f, 0f);
    cb = vec4<f32>(0f, 0f, 0f, 0f);
    i = 0i;
    loop {
        let _e60 = i;
        if (_e60 < 4i) {
            let _e62 = i;
            k = f32(_e62);
            let _e64 = k;
            let _e67 = k;
            let _e70 = k;
            q_1 = (vec2(0.5f) + (vec2<f32>(cos((_e67 * 2.4f)), sin((_e70 * 2.4f))) * (0.15f + (0.07f * _e64))));
            let _e77 = q_1;
            param_3 = _e77;
            let _e78 = getFromColor((&param_3));
            fa = _e78;
            let _e79 = q_1;
            param_4 = _e79;
            let _e80 = getToColor((&param_4));
            fb = _e80;
            let _e81 = fa;
            let _e84 = fa[3u];
            let _e85 = (_e81.xyz * _e84);
            let _e87 = fa[3u];
            let _e92 = ca;
            ca = (_e92 + vec4<f32>(_e85.x, _e85.y, _e85.z, _e87));
            let _e94 = fb;
            let _e97 = fb[3u];
            let _e98 = (_e94.xyz * _e97);
            let _e100 = fb[3u];
            let _e105 = cb;
            cb = (_e105 + vec4<f32>(_e98.x, _e98.y, _e98.z, _e100));
            continue;
        } else {
            break;
        }
        continuing {
            let _e107 = i;
            i = (_e107 + 1i);
        }
    }
    let _e109 = ca;
    let _e110 = cb;
    let _e111 = (*w);
    c_1 = mix(_e109, _e110, vec4(_e111));
    let _e115 = (*d_1)[1u];
    let _e116 = (*d_1);
    e_1 = (_e115 / length(_e116));
    let _e119 = c_1;
    let _e122 = c_1[3u];
    let _e126 = e_1;
    let _e128 = e_1;
    let _e133 = ((_e119.xyz / vec3(max(_e122, 0.0001f))) * (0.36f + (0.42f * exp(((-8f * _e126) * _e128)))));
    let _e135 = c_1[3u];
    return vec4<f32>(_e133.x, _e133.y, _e133.z, (_e135 / 4f));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p: f32;
    var s: f32;
    var b: f32;
    var a: f32;
    var x: f32;
    var env: f32;
    var m: f32;
    var pitch: f32;
    var o_2: vec3<f32>;
    var fw: vec3<f32>;
    var up: vec3<f32>;
    var d_2: vec3<f32>;
    var aa_1: f32;
    var w_1: f32;
    var c_2: vec4<f32>;
    var param_5: vec3<f32>;
    var param_6: f32;
    var hg: vec3<f32>;
    var param_7: vec3<f32>;
    var param_8: vec3<f32>;
    var ht: vec3<f32>;
    var param_9: vec3<f32>;
    var param_10: vec3<f32>;
    var param_11: vec2<f32>;
    var param_12: vec2<f32>;
    var param_13: f32;
    var param_14: f32;
    var along: vec3<f32>;
    var n: vec3<f32>;
    var dn: f32;
    var tf: f32;
    var local_1: f32;
    var hf: vec3<f32>;
    var qf: vec2<f32>;
    var f: vec4<f32>;
    var param_15: vec2<f32>;
    var lie: f32;
    var param_16: vec3<f32>;
    var param_17: vec3<f32>;
    var param_18: vec2<f32>;
    var param_19: f32;
    var param_20: f32;

    let _e91 = uniforms.progress;
    p = _e91;
    let _e92 = p;
    s = clamp((_e92 / 0.4f), 0f, 1f);
    let _e95 = p;
    b = clamp(((_e95 - 0.4f) / 0.14f), 0f, 1f);
    let _e99 = s;
    let _e101 = s;
    let _e103 = b;
    let _e105 = b;
    a = (((1.5707964f * _e99) * _e101) - ((0.24f * _e103) * (1f - _e105)));
    let _e109 = p;
    let _e111 = p;
    x = (1f - ((1f - _e109) * sqrt((1f - _e111))));
    let _e116 = x;
    env = sin((3.1415927f * _e116));
    let _e119 = env;
    let _e120 = env;
    env = (_e120 * _e119);
    let _e122 = p;
    m = smoothstep(0.05f, 1f, _e122);
    let _e125 = uniforms.lift;
    let _e127 = env;
    pitch = ((0.75f * _e125) * _e127);
    let _e130 = uniforms.lift;
    let _e132 = env;
    let _e135 = m;
    o_2 = vec3<f32>(0f, (0.5f + ((1.1f * _e130) * _e132)), (-1.5f + _e135));
    let _e138 = pitch;
    let _e141 = pitch;
    fw = vec3<f32>(0f, -(sin(_e138)), cos(_e141));
    let _e144 = pitch;
    let _e146 = pitch;
    up = vec3<f32>(0f, cos(_e144), sin(_e146));
    let _e150 = (*uv_2)[0u];
    let _e153 = uniforms.ratio;
    let _e156 = up;
    let _e158 = (*uv_2)[1u];
    let _e162 = fw;
    d_2 = ((vec3<f32>(((_e150 - 0.5f) * _e153), 0f, 0f) + (_e156 * (_e158 - 0.5f))) + (_e162 * 1.5f));
    let _e165 = p;
    let _e167 = p;
    aa_1 = max((0.0025f * min(1f, ((120f * _e165) * (1f - _e167)))), 0.0001f);
    let _e173 = p;
    w_1 = smoothstep(0.2f, 0.8f, _e173);
    let _e175 = d_2;
    param_5 = _e175;
    let _e176 = w_1;
    param_6 = _e176;
    let _e177 = haze((&param_5), (&param_6));
    c_2 = _e177;
    let _e179 = d_2[1u];
    if (_e179 < 0f) {
        let _e181 = o_2;
        let _e182 = d_2;
        let _e184 = o_2[1u];
        let _e186 = d_2[1u];
        hg = (_e181 - (_e182 * (_e184 / _e186)));
        let _e190 = c_2;
        let _e194 = uniforms.reflection;
        let _e196 = a;
        let _e200 = d_2[0u];
        let _e202 = d_2[1u];
        let _e205 = d_2[2u];
        let _e207 = hg;
        param_7 = _e207;
        param_8 = vec3<f32>(_e200, -(_e202), _e205);
        let _e208 = mirrored((&param_7), (&param_8));
        let _e210 = ((_e190.xyz * 0.55f) + (_e208 * ((0.5f * _e194) * sin(_e196))));
        c_2[0u] = _e210.x;
        c_2[1u] = _e210.y;
        c_2[2u] = _e210.z;
    }
    let _e217 = o_2;
    param_9 = _e217;
    let _e218 = d_2;
    param_10 = _e218;
    let _e219 = hitTo((&param_9), (&param_10));
    ht = _e219;
    let _e220 = c_2;
    let _e221 = ht;
    param_11 = _e221.xy;
    let _e223 = getToColor((&param_11));
    let _e224 = ht;
    param_12 = _e224.xy;
    let _e227 = ht[2u];
    param_13 = _e227;
    let _e228 = aa_1;
    param_14 = _e228;
    let _e229 = cover((&param_12), (&param_13), (&param_14));
    c_2 = mix(_e220, _e223, vec4(_e229));
    let _e232 = a;
    let _e234 = a;
    along = vec3<f32>(0f, cos(_e232), sin(_e234));
    let _e237 = a;
    let _e240 = a;
    n = vec3<f32>(0f, -(sin(_e237)), cos(_e240));
    let _e243 = d_2;
    let _e244 = n;
    dn = dot(_e243, _e244);
    let _e246 = o_2;
    let _e247 = n;
    let _e250 = dn;
    if (abs(_e250) < 0.0001f) {
        let _e253 = dn;
        local_1 = select(0.0001f, -0.0001f, (_e253 < 0f));
    } else {
        let _e256 = dn;
        local_1 = _e256;
    }
    let _e257 = local_1;
    tf = (-(dot(_e246, _e247)) / _e257);
    let _e259 = o_2;
    let _e260 = d_2;
    let _e261 = tf;
    hf = (_e259 + (_e260 * _e261));
    let _e265 = hf[0u];
    let _e267 = uniforms.ratio;
    let _e270 = hf;
    let _e271 = along;
    qf = vec2<f32>(((_e265 / _e267) + 0.5f), dot(_e270, _e271));
    let _e274 = qf;
    param_15 = _e274;
    let _e275 = getFromColor((&param_15));
    f = _e275;
    let _e276 = a;
    lie = sin(_e276);
    let _e278 = lie;
    let _e281 = lie;
    let _e284 = qf[1u];
    let _e292 = f;
    let _e294 = (_e292.xyz * ((1f - (0.2f * _e278)) * (1f - ((0.5f * _e281) * exp((-10f * abs((1f - _e284))))))));
    f[0u] = _e294.x;
    f[1u] = _e294.y;
    f[2u] = _e294.z;
    let _e302 = uniforms.reflection;
    let _e303 = lie;
    let _e306 = d_2;
    let _e307 = n;
    let _e309 = hf;
    param_16 = _e309;
    param_17 = reflect(_e306, _e307);
    let _e310 = mirrored((&param_16), (&param_17));
    let _e312 = f;
    let _e314 = (_e312.xyz + (_e310 * ((_e302 * _e303) * 0.6f)));
    f[0u] = _e314.x;
    f[1u] = _e314.y;
    f[2u] = _e314.z;
    let _e321 = c_2;
    let _e322 = f;
    let _e323 = qf;
    param_18 = _e323;
    let _e324 = tf;
    param_19 = _e324;
    let _e325 = aa_1;
    param_20 = _e325;
    let _e326 = cover((&param_18), (&param_19), (&param_20));
    return mix(_e321, _e322, vec4(_e326));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.lift = params.lift;
    uniforms.reflection = params.reflection;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
