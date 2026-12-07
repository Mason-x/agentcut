// Adapted from gl-transitions@3.7.0 (WaterWindow)
struct Params {
    waves: f32,
    dispersion: f32,
    tint: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    waves: f32,
    dispersion: f32,
    tint: f32,
}

var<private> uniforms: GlUniforms;


fn getToColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn through(d: ptr<function, vec3<f32>>, n: ptr<function, vec3<f32>>, sc: ptr<function, f32>, fov: ptr<function, f32>) -> vec2<f32> {
    var c: f32;
    var t: vec3<f32>;
    var k: f32;

    let _e73 = (*d);
    let _e74 = (*n);
    c = dot(_e73, _e74);
    let _e76 = (*d);
    let _e77 = (*n);
    let _e78 = c;
    let _e81 = (*sc);
    t = ((_e76 - (_e77 * _e78)) / vec3(max(_e81, 0.02f)));
    let _e85 = t;
    let _e86 = t;
    k = sqrt(max((1f - dot(_e85, _e86)), 0f));
    let _e91 = (*n);
    let _e92 = k;
    let _e94 = t;
    t = (_e94 + (_e91 * _e92));
    let _e96 = t;
    let _e99 = t[2u];
    let _e103 = (*fov);
    return ((_e96.xy / vec2(max(_e99, 0.35f))) / vec2(_e103));
}

fn pm(c_1: ptr<function, vec4<f32>>) -> vec4<f32> {
    let _e67 = (*c_1);
    let _e70 = (*c_1)[3u];
    let _e71 = (_e67.xyz * _e70);
    let _e73 = (*c_1)[3u];
    return vec4<f32>(_e71.x, _e71.y, _e71.z, _e73);
}

fn getFromColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn mirror(v: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e67 = (*v);
    let _e68 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e67 - (floor((_e67 / _e68)) * _e68)))));
}

fn slope(q: ptr<function, vec2<f32>>, t_1: ptr<function, f32>) -> vec2<f32> {
    var g: vec2<f32>;
    var i: i32;
    var fi: f32;
    var a: f32;
    var k_1: f32;
    var n_1: vec2<f32>;

    g = vec2<f32>(0f, 0f);
    let _e75 = (*q)[1u];
    let _e77 = (*t_1);
    let _e82 = (*q)[0u];
    let _e84 = (*t_1);
    let _e90 = (*q);
    (*q) = (_e90 + (vec2<f32>(sin(((7f * _e75) + (_e77 * 3f))), sin(((6f * _e82) - (_e84 * 4f)))) * 0.06f));
    i = 0i;
    loop {
        let _e92 = i;
        if (_e92 < 6i) {
            let _e94 = i;
            fi = f32(_e94);
            let _e96 = fi;
            a = ((2.39996f * _e96) + 1f);
            let _e99 = fi;
            k_1 = (6f + (4.2f * _e99));
            let _e102 = a;
            let _e104 = a;
            n_1 = vec2<f32>(cos(_e102), sin(_e104));
            let _e107 = n_1;
            let _e108 = k_1;
            let _e109 = n_1;
            let _e110 = (*q);
            let _e113 = (*t_1);
            let _e114 = fi;
            let _e119 = fi;
            let _e124 = fi;
            let _e129 = g;
            g = (_e129 + ((_e107 * cos((((_e108 * dot(_e109, _e110)) + (_e113 * (9f + (2.5f * _e114)))) + (1.9f * _e119)))) / vec2((1f + (0.35f * _e124)))));
            continue;
        } else {
            break;
        }
        continuing {
            let _e131 = i;
            i = (_e131 + 1i);
        }
    }
    let _e133 = g;
    return _e133;
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p: f32;
    var asp: vec2<f32>;
    var q_1: vec2<f32>;
    var env: f32;
    var fov_1: f32;
    var amp: f32;
    var g_1: vec2<f32>;
    var param: vec2<f32>;
    var param_1: f32;
    var d_1: vec3<f32>;
    var n_2: vec3<f32>;
    var c_2: f32;
    var si: f32;
    var lim: f32;
    var R: vec3<f32>;
    var qa: vec2<f32>;
    var A: vec4<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var param_4: vec4<f32>;
    var rc: f32;
    var B: vec4<f32>;
    var m: vec3<f32>;
    var i_1: i32;
    var f: f32;
    var l: f32;
    var qb: vec2<f32>;
    var param_5: vec3<f32>;
    var param_6: vec3<f32>;
    var param_7: f32;
    var param_8: f32;
    var box: vec2<f32>;
    var b: vec4<f32>;
    var param_9: vec2<f32>;
    var param_10: vec2<f32>;
    var param_11: vec4<f32>;
    var w: f32;
    var rgb: vec3<f32>;
    var al: f32;
    var rim: f32;
    var facet: f32;
    var local: vec4<f32>;

    let _e110 = uniforms.progress;
    p = _e110;
    let _e112 = uniforms.ratio;
    asp = vec2<f32>(_e112, 1f);
    let _e114 = (*uv_2);
    let _e117 = asp;
    q_1 = ((_e114 - vec2(0.5f)) * _e117);
    let _e119 = p;
    env = pow(max(sin((3.1415927f * _e119)), 0f), 1.5f);
    let _e124 = asp;
    fov_1 = (2.1f / length(_e124));
    let _e128 = uniforms.waves;
    let _e130 = env;
    let _e132 = p;
    amp = (((0.075f * _e128) * _e130) * (1f - (0.5f * _e132)));
    let _e136 = q_1;
    param = _e136;
    let _e137 = p;
    param_1 = _e137;
    let _e138 = slope((&param), (&param_1));
    g_1 = _e138;
    let _e139 = q_1;
    let _e140 = fov_1;
    let _e141 = (_e139 * _e140);
    d_1 = normalize(vec3<f32>(_e141.x, _e141.y, 1f));
    let _e146 = g_1;
    let _e148 = amp;
    let _e149 = (-(_e146) * _e148);
    n_2 = normalize(vec3<f32>(_e149.x, _e149.y, 1f));
    let _e154 = d_1;
    let _e155 = n_2;
    c_2 = dot(_e154, _e155);
    let _e157 = c_2;
    let _e158 = c_2;
    si = sqrt(max((1f - (_e157 * _e158)), 0f));
    let _e163 = p;
    let _e164 = p;
    lim = (_e163 * (1.45f - (0.45f * _e164)));
    let _e168 = d_1;
    let _e169 = n_2;
    R = reflect(_e168, _e169);
    let _e171 = R;
    let _e174 = R[2u];
    let _e179 = fov_1;
    qa = ((_e171.xy / vec2(max(-(_e174), 0.3f))) / vec2(_e179));
    let _e182 = qa;
    let _e183 = asp;
    param_2 = ((_e182 / _e183) + vec2(0.5f));
    let _e187 = mirror((&param_2));
    param_3 = _e187;
    let _e188 = getFromColor((&param_3));
    param_4 = _e188;
    let _e189 = pm((&param_4));
    A = _e189;
    let _e190 = p;
    rc = (2f * (1f - pow(_e190, 5f)));
    B = vec4<f32>(0f, 0f, 0f, 0f);
    m = vec3<f32>(0f, 0f, 0f);
    i_1 = 0i;
    loop {
        let _e194 = i_1;
        if (_e194 < 3i) {
            let _e196 = i_1;
            let _e200 = uniforms.dispersion;
            let _e202 = env;
            let _e204 = p;
            f = ((((f32(_e196) - 1f) * _e200) * _e202) * (1f - (0.6f * _e204)));
            let _e208 = lim;
            let _e209 = f;
            l = max((_e208 * (1f - _e209)), 0.001f);
            let _e213 = d_1;
            param_5 = _e213;
            let _e214 = n_2;
            param_6 = _e214;
            let _e215 = l;
            param_7 = _e215;
            let _e216 = fov_1;
            param_8 = _e216;
            let _e217 = through((&param_5), (&param_6), (&param_7), (&param_8));
            qb = _e217;
            let _e218 = qb;
            let _e219 = asp;
            let _e221 = rc;
            box = ((_e218 / _e219) * _e221);
            let _e223 = box;
            let _e224 = box;
            box = (_e224 * _e223);
            let _e226 = box;
            let _e227 = box;
            let _e231 = qb;
            qb = (_e231 / vec2(pow((1f + dot(_e226, _e227)), 0.25f)));
            let _e234 = qb;
            let _e235 = asp;
            param_9 = ((_e234 / _e235) + vec2(0.5f));
            let _e239 = mirror((&param_9));
            param_10 = _e239;
            let _e240 = getToColor((&param_10));
            param_11 = _e240;
            let _e241 = pm((&param_11));
            b = _e241;
            let _e242 = l;
            let _e243 = si;
            let _e245 = p;
            w = smoothstep(-0.012f, 0.012f, ((_e242 - _e243) - (0.0135f * (1f - _e245))));
            let _e250 = i_1;
            if (_e250 == 0i) {
                let _e253 = b[0u];
                B[0u] = _e253;
                let _e255 = w;
                m[0u] = _e255;
            }
            let _e257 = i_1;
            if (_e257 == 1i) {
                let _e260 = b[1u];
                B[1u] = _e260;
                let _e263 = b[3u];
                B[3u] = _e263;
                let _e265 = w;
                m[1u] = _e265;
            }
            let _e267 = i_1;
            if (_e267 == 2i) {
                let _e270 = b[2u];
                B[2u] = _e270;
                let _e272 = w;
                m[2u] = _e272;
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e274 = i_1;
            i_1 = (_e274 + 1i);
        }
    }
    let _e276 = A;
    let _e278 = B;
    let _e280 = m;
    rgb = mix(_e276.xyz, _e278.xyz, _e280);
    let _e283 = A[3u];
    let _e285 = B[3u];
    let _e287 = m[1u];
    al = mix(_e283, _e285, _e287);
    let _e289 = lim;
    let _e290 = si;
    rim = (1f - smoothstep(0f, 0.07f, abs((_e289 - _e290))));
    let _e295 = env;
    let _e297 = rim;
    let _e300 = m[1u];
    let _e302 = al;
    let _e305 = rgb;
    rgb = (_e305 + (vec3<f32>(0.9f, 1f, 1f) * ((((0.3f * _e295) * _e297) * _e300) * _e302)));
    let _e308 = uniforms.waves;
    let _e309 = env;
    let _e312 = m[1u];
    facet = ((_e308 * _e309) * (1f - _e312));
    let _e315 = facet;
    let _e316 = g_1;
    let _e322 = rgb;
    rgb = (_e322 * (1f + (_e315 * clamp((0.16f * dot(_e316, vec2<f32>(-0.5f, 0.8f))), -0.3f, 0.45f))));
    let _e324 = facet;
    let _e326 = al;
    let _e328 = g_1;
    let _e333 = rgb;
    rgb = (_e333 + (vec3<f32>(0.8f, 1f, 1f) * (((0.35f * _e324) * _e326) * smoothstep(1.4f, 2.6f, dot(_e328, vec2<f32>(-0.5f, 0.8f))))));
    let _e335 = rgb;
    let _e336 = rgb;
    let _e338 = al;
    let _e342 = uniforms.tint;
    let _e343 = env;
    let _e346 = m[1u];
    rgb = mix(_e335, ((_e336 * vec3<f32>(0.42f, 0.86f, 1f)) + (vec3<f32>(0f, 0.03f, 0.05f) * _e338)), vec3(((_e342 * _e343) * (1f - _e346))));
    let _e351 = al;
    if (_e351 > 0f) {
        let _e353 = rgb;
        let _e354 = al;
        let _e358 = min((_e353 / vec3(_e354)), vec3(1f));
        let _e359 = al;
        local = vec4<f32>(_e358.x, _e358.y, _e358.z, _e359);
    } else {
        local = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e364 = local;
    return _e364;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.waves = params.waves;
    uniforms.dispersion = params.dispersion;
    uniforms.tint = params.tint;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
