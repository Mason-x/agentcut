// Adapted from gl-transitions@3.7.0 (HyperbolicMosaic)
struct Params {
    joints: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    joints: f32,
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

fn boost(v: ptr<function, vec3<f32>>, r: ptr<function, f32>) -> vec3<f32> {
    var e: f32;
    var ch: f32;
    var sh: f32;

    let _e49 = (*r);
    e = exp(_e49);
    let _e51 = e;
    let _e52 = e;
    ch = (0.5f * (_e51 + (1f / _e52)));
    let _e56 = e;
    let _e57 = e;
    sh = (0.5f * (_e56 - (1f / _e57)));
    let _e62 = (*v)[0u];
    let _e63 = ch;
    let _e66 = (*v)[2u];
    let _e67 = sh;
    let _e71 = (*v)[1u];
    let _e73 = (*v)[0u];
    let _e74 = sh;
    let _e77 = (*v)[2u];
    let _e78 = ch;
    return vec3<f32>(((_e62 * _e63) + (_e66 * _e67)), _e71, ((_e73 * _e74) + (_e77 * _e78)));
}

fn ease(x: ptr<function, f32>) -> f32 {
    let _e45 = (*x);
    (*x) = clamp(_e45, 0f, 1f);
    let _e47 = (*x);
    let _e48 = (*x);
    let _e50 = (*x);
    return ((_e47 * _e48) * (3f - (2f * _e50)));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var t: f32;
    var w: f32;
    var param: f32;
    var param_1: f32;
    var g: f32;
    var param_2: f32;
    var s: vec2<f32>;
    var p: vec2<f32>;
    var k0_: vec2<f32>;
    var pz: vec2<f32>;
    var past: bool;
    var v_1: vec3<f32>;
    var local: f32;
    var param_3: vec3<f32>;
    var param_4: f32;
    var P: mat3x3<f32>;
    var n: f32;
    var i: i32;
    var k: vec2<f32>;
    var wall: vec3<f32>;
    var jw: vec3<f32>;
    var pw: vec3<f32>;
    var k_1: vec2<f32>;
    var o: vec3<f32>;
    var param_5: vec3<f32>;
    var param_6: f32;
    var ox: vec3<f32>;
    var param_7: vec3<f32>;
    var param_8: f32;
    var oy: vec3<f32>;
    var param_9: vec3<f32>;
    var param_10: f32;
    var ex: vec2<f32>;
    var ey: vec2<f32>;
    var pk: vec2<f32>;
    var crop: vec2<f32>;
    var q: vec2<f32>;
    var c: vec4<f32>;
    var local_1: vec4<f32>;
    var param_11: vec2<f32>;
    var param_12: vec2<f32>;
    var e_1: vec2<f32>;
    var edge: f32;
    var j: f32;

    let _e90 = uniforms.progress;
    t = _e90;
    let _e91 = t;
    param = (_e91 / 0.4f);
    let _e93 = ease((&param));
    let _e94 = t;
    param_1 = ((1f - _e94) / 0.4f);
    let _e97 = ease((&param_1));
    w = (_e93 * _e97);
    let _e99 = t;
    param_2 = ((_e99 - 0.25f) / 0.5f);
    let _e102 = ease((&param_2));
    g = (1.31696f * _e102);
    let _e104 = (*uv_2);
    let _e108 = uniforms.ratio;
    s = ((_e104 - vec2(0.5f)) * vec2<f32>(_e108, 1f));
    let _e111 = s;
    let _e113 = uniforms.ratio;
    p = (_e111 / vec2((0.51f * length(vec2<f32>(_e113, 1f)))));
    let _e119 = (*uv_2);
    k0_ = (((_e119 - vec2(0.5f)) * 2f) * 0.57735f);
    let _e124 = k0_;
    let _e125 = k0_;
    let _e126 = k0_;
    let _e133 = p;
    let _e134 = w;
    pz = mix((_e124 / vec2((1f + sqrt((1f - dot(_e125, _e126)))))), _e133, vec2(_e134));
    let _e137 = g;
    past = (_e137 > 0.65848f);
    let _e139 = pz;
    let _e140 = (_e139 * 2f);
    let _e141 = pz;
    let _e142 = pz;
    let _e148 = past;
    if _e148 {
        let _e149 = g;
        local = (_e149 - 1.31696f);
    } else {
        let _e151 = g;
        local = _e151;
    }
    param_3 = vec3<f32>(_e140.x, _e140.y, (1f + dot(_e141, _e142)));
    let _e152 = local;
    param_4 = _e152;
    let _e153 = boost((&param_3), (&param_4));
    v_1 = _e153;
    let _e154 = past;
    if _e154 {
        let _e156 = v_1[0u];
        v_1[0u] = -(_e156);
    }
    P = mat3x3<f32>(vec3<f32>(1f, 0f, 0f), vec3<f32>(0f, 1f, 0f), vec3<f32>(0f, 0f, 1f));
    let _e159 = past;
    n = select(0f, 1f, _e159);
    i = 0i;
    loop {
        let _e161 = i;
        if (_e161 < 24i) {
            let _e163 = v_1;
            let _e166 = v_1[2u];
            k = (_e163.xy / vec2(_e166));
            let _e170 = k[0u];
            if (_e170 > 0.57735f) {
                wall = vec3<f32>(1f, 0f, 0.57735f);
            } else {
                let _e173 = k[0u];
                if (_e173 < -0.57735f) {
                    wall = vec3<f32>(1f, 0f, -0.57735f);
                } else {
                    let _e176 = k[1u];
                    if (_e176 > 0.57735f) {
                        wall = vec3<f32>(0f, 1f, 0.57735f);
                    } else {
                        let _e179 = k[1u];
                        if (_e179 < -0.57735f) {
                            wall = vec3<f32>(0f, 1f, -0.57735f);
                        } else {
                            break;
                        }
                    }
                }
            }
            let _e181 = wall;
            let _e182 = _e181.xy;
            let _e184 = wall[2u];
            jw = (vec3<f32>(_e182.x, _e182.y, -(_e184)) * 2.9999986f);
            let _e190 = v_1;
            let _e191 = jw;
            let _e193 = wall;
            let _e195 = v_1;
            v_1 = (_e195 - (_e193 * dot(_e190, _e191)));
            let _e197 = P;
            let _e198 = wall;
            pw = (_e197 * _e198);
            let _e200 = pw;
            let _e202 = jw[0u];
            let _e203 = (_e200 * _e202);
            let _e204 = pw;
            let _e206 = jw[1u];
            let _e207 = (_e204 * _e206);
            let _e208 = pw;
            let _e210 = jw[2u];
            let _e211 = (_e208 * _e210);
            let _e224 = mat3x3<f32>(vec3<f32>(_e203.x, _e203.y, _e203.z), vec3<f32>(_e207.x, _e207.y, _e207.z), vec3<f32>(_e211.x, _e211.y, _e211.z));
            let _e225 = P;
            P = mat3x3<f32>((_e225[0] - _e224[0]), (_e225[1] - _e224[1]), (_e225[2] - _e224[2]));
            let _e236 = n;
            n = (_e236 + 1f);
            continue;
        } else {
            break;
        }
        continuing {
            let _e238 = i;
            i = (_e238 + 1i);
        }
    }
    let _e240 = v_1;
    let _e243 = v_1[2u];
    k_1 = (_e240.xy / vec2(_e243));
    let _e246 = P;
    param_5 = (_e246 * vec3<f32>(0f, 0f, 1f));
    param_6 = -0.65848f;
    let _e248 = boost((&param_5), (&param_6));
    o = _e248;
    let _e249 = P;
    param_7 = (_e249 * vec3<f32>(0.1f, 0f, 1f));
    param_8 = -0.65848f;
    let _e251 = boost((&param_7), (&param_8));
    ox = _e251;
    let _e252 = P;
    param_9 = (_e252 * vec3<f32>(0f, 0.1f, 1f));
    param_10 = -0.65848f;
    let _e254 = boost((&param_9), (&param_10));
    oy = _e254;
    let _e255 = ox;
    let _e258 = ox[2u];
    let _e261 = o;
    let _e264 = o[2u];
    ex = ((_e255.xy / vec2(_e258)) - (_e261.xy / vec2(_e264)));
    let _e268 = oy;
    let _e271 = oy[2u];
    let _e274 = o;
    let _e277 = o[2u];
    ey = ((_e268.xy / vec2(_e271)) - (_e274.xy / vec2(_e277)));
    let _e281 = past;
    if _e281 {
        let _e283 = ex[0u];
        ex[0u] = -(_e283);
        let _e287 = ey[0u];
        ey[0u] = -(_e287);
    }
    let _e291 = ex[0u];
    let _e293 = ey[1u];
    let _e296 = ex[1u];
    let _e298 = ey[0u];
    if (((_e291 * _e293) - (_e296 * _e298)) < 0f) {
        let _e303 = k_1[0u];
        k_1[0u] = -(_e303);
        let _e306 = ex;
        ex = -(_e306);
    }
    let _e309 = ex[0u];
    let _e312 = ex[1u];
    if (abs(_e309) >= abs(_e312)) {
        let _e316 = ex[0u];
        if (_e316 < 0f) {
            let _e318 = k_1;
            k_1 = -(_e318);
        }
    } else {
        let _e321 = ex[1u];
        if (_e321 > 0f) {
            let _e324 = k_1[1u];
            let _e327 = k_1[0u];
            k_1 = vec2<f32>(-(_e324), _e327);
        } else {
            let _e330 = k_1[1u];
            let _e332 = k_1[0u];
            k_1 = vec2<f32>(_e330, -(_e332));
        }
    }
    let _e335 = k_1;
    let _e336 = k_1;
    let _e337 = k_1;
    pk = (_e335 / vec2((1f + sqrt(max((1f - dot(_e336, _e337)), 0f)))));
    let _e346 = uniforms.ratio;
    let _e350 = uniforms.ratio;
    crop = vec2<f32>(min((1f / _e346), 1f), min(_e350, 1f));
    let _e353 = k_1;
    let _e356 = pk;
    let _e359 = w;
    let _e363 = crop;
    let _e364 = w;
    q = clamp((vec2(0.5f) + ((mix((_e353 / vec2(0.57735f)), (_e356 / vec2(0.36603f)), vec2(_e359)) * 0.5f) * mix(vec2<f32>(1f, 1f), _e363, vec2(_e364)))), vec2(0f), vec2(1f));
    let _e373 = n;
    if ((_e373 - (floor((_e373 / 2f)) * 2f)) > 0.5f) {
        let _e379 = q;
        param_11 = _e379;
        let _e380 = getToColor((&param_11));
        local_1 = _e380;
    } else {
        let _e381 = q;
        param_12 = _e381;
        let _e382 = getFromColor((&param_12));
        local_1 = _e382;
    }
    let _e383 = local_1;
    c = _e383;
    let _e384 = k_1;
    e_1 = (vec2(1f) - (abs(_e384) / vec2(0.57735f)));
    let _e391 = e_1[0u];
    let _e393 = e_1[1u];
    edge = (0.5f * min(_e391, _e393));
    let _e397 = uniforms.joints;
    let _e398 = w;
    let _e400 = pz;
    let _e401 = pz;
    j = ((_e397 * _e398) * smoothstep(0.02f, 0.2f, (1f - dot(_e400, _e401))));
    let _e406 = j;
    let _e407 = edge;
    let _e412 = c;
    let _e414 = (_e412.xyz * (1f - (_e406 * (1f - smoothstep(0f, 0.03f, _e407)))));
    c[0u] = _e414.x;
    c[1u] = _e414.y;
    c[2u] = _e414.z;
    let _e421 = w;
    let _e422 = p;
    let _e427 = c;
    let _e429 = (_e427.xyz * (1f - (_e421 * smoothstep(0.8f, 1f, length(_e422)))));
    c[0u] = _e429.x;
    c[1u] = _e429.y;
    c[2u] = _e429.z;
    let _e436 = c;
    return _e436;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.joints = params.joints;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
