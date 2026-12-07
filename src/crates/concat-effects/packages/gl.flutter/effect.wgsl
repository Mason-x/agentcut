// Adapted from gl-transitions@3.7.0 (Flutter)
struct Params {
    swings: f32,
    sway: f32,
    shading: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    swings: f32,
    sway: f32,
    shading: f32,
}

var<private> uniforms: GlUniforms;


fn curl(x: ptr<function, f32>, env: ptr<function, f32>) -> vec2<f32> {
    var w: f32;
    var u: f32;
    var a: f32;

    let _e55 = uniforms.ratio;
    w = (0.5f * _e55);
    let _e57 = (*x);
    let _e58 = w;
    u = clamp((_e57 / _e58), -1f, 1f);
    let _e61 = (*env);
    let _e64 = uniforms.ratio;
    a = ((0.07f * _e61) * min(_e64, 1f));
    let _e67 = a;
    let _e68 = u;
    let _e69 = u;
    let _e73 = a;
    let _e75 = u;
    let _e77 = w;
    return vec2<f32>((_e67 * ((_e68 * _e69) - 0.33333334f)), (((2f * _e73) * _e75) / _e77));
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

fn sheetColor(q: ptr<function, vec3<f32>>) -> vec4<f32> {
    var param: vec2<f32>;

    let _e52 = (*q)[0u];
    let _e54 = uniforms.ratio;
    let _e57 = (*q)[1u];
    param = clamp((vec2<f32>((_e52 / _e54), _e57) + vec2(0.5f)), vec2(0f), vec2(1f));
    let _e64 = getFromColor((&param));
    return _e64;
}

fn sheetMask(q_1: ptr<function, vec3<f32>>, aa: ptr<function, vec2<f32>>) -> f32 {
    var e: vec2<f32>;

    let _e52 = (*q_1);
    let _e56 = uniforms.ratio;
    e = (abs(_e52.xy) - vec2<f32>((0.5f * _e56), 0.5f));
    let _e61 = (*aa)[0u];
    let _e64 = (*aa)[0u];
    let _e66 = e[0u];
    let _e70 = (*aa)[1u];
    let _e73 = (*aa)[1u];
    let _e75 = e[1u];
    let _e80 = (*q_1)[2u];
    return (((1f - smoothstep(-(_e61), _e64, _e66)) * (1f - smoothstep(-(_e70), _e73, _e75))) * step(0f, _e80));
}

fn onSheet(o: ptr<function, vec3<f32>>, d: ptr<function, vec3<f32>>, C: ptr<function, vec3<f32>>, R: ptr<function, mat3x3<f32>>, env_1: ptr<function, f32>) -> vec3<f32> {
    var n: vec3<f32>;
    var dn: f32;
    var q_2: vec3<f32>;
    var i: i32;
    var k: f32;
    var param_1: f32;
    var param_2: f32;
    var h: vec3<f32>;

    let _e63 = (*R)[2];
    n = _e63;
    let _e64 = (*d);
    let _e65 = n;
    dn = dot(_e64, _e65);
    let _e67 = dn;
    let _e70 = dn;
    dn = select(_e70, 0.0001f, (abs(_e67) < 0.0001f));
    q_2 = vec3<f32>(0f, 0f, 0f);
    i = 0i;
    loop {
        let _e72 = i;
        if (_e72 < 3i) {
            let _e74 = (*C);
            let _e75 = n;
            let _e77 = q_2[0u];
            param_1 = _e77;
            let _e78 = (*env_1);
            param_2 = _e78;
            let _e79 = curl((&param_1), (&param_2));
            let _e83 = (*o);
            let _e85 = n;
            let _e87 = dn;
            k = (dot(((_e74 - (_e75 * _e79.x)) - _e83), _e85) / _e87);
            let _e89 = (*o);
            let _e90 = k;
            let _e91 = (*d);
            let _e94 = (*C);
            h = ((_e89 + (_e91 * _e90)) - _e94);
            let _e96 = h;
            let _e98 = (*R)[0];
            let _e100 = h;
            let _e102 = (*R)[1];
            let _e104 = k;
            q_2 = vec3<f32>(dot(_e96, _e98), dot(_e100, _e102), _e104);
            continue;
        } else {
            break;
        }
        continuing {
            let _e106 = i;
            i = (_e106 + 1i);
        }
    }
    let _e108 = q_2;
    return _e108;
}

fn rotX(a_1: ptr<function, f32>) -> mat3x3<f32> {
    var c: f32;
    var s: f32;

    let _e52 = (*a_1);
    c = cos(_e52);
    let _e54 = (*a_1);
    s = sin(_e54);
    let _e56 = c;
    let _e57 = s;
    let _e58 = s;
    let _e60 = c;
    return mat3x3<f32>(vec3<f32>(1f, 0f, 0f), vec3<f32>(0f, _e56, _e57), vec3<f32>(0f, -(_e58), _e60));
}

fn rotY(a_2: ptr<function, f32>) -> mat3x3<f32> {
    var c_1: f32;
    var s_1: f32;

    let _e52 = (*a_2);
    c_1 = cos(_e52);
    let _e54 = (*a_2);
    s_1 = sin(_e54);
    let _e56 = c_1;
    let _e57 = s_1;
    let _e59 = s_1;
    let _e60 = c_1;
    return mat3x3<f32>(vec3<f32>(_e56, 0f, -(_e57)), vec3<f32>(0f, 1f, 0f), vec3<f32>(_e59, 0f, _e60));
}

fn pose(env_2: ptr<function, f32>, side: ptr<function, f32>, vel: ptr<function, f32>) -> mat3x3<f32> {
    var param_3: f32;
    var param_4: f32;
    var param_5: f32;

    let _e55 = (*vel);
    param_3 = (0.45f * _e55);
    let _e57 = rotY((&param_3));
    let _e58 = (*env_2);
    param_4 = (1.05f * _e58);
    let _e60 = rotX((&param_4));
    let _e62 = (*side);
    param_5 = (0.35f * _e62);
    let _e64 = rotY((&param_5));
    return ((_e57 * _e60) * _e64);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var t: f32;
    var env_3: f32;
    var ph: f32;
    var side_1: f32;
    var vel_1: f32;
    var lift: f32;
    var focal: f32;
    var R1_: mat3x3<f32>;
    var param_6: f32;
    var param_7: f32;
    var param_8: f32;
    var drop: f32;
    var i_1: i32;
    var c_2: vec2<f32>;
    var local: f32;
    var o_1: vec3<f32>;
    var C_1: vec3<f32>;
    var R_1: mat3x3<f32>;
    var param_9: f32;
    var param_10: f32;
    var param_11: f32;
    var p: vec2<f32>;
    var d_1: vec3<f32>;
    var q_3: vec3<f32>;
    var param_12: vec3<f32>;
    var param_13: vec3<f32>;
    var param_14: vec3<f32>;
    var param_15: mat3x3<f32>;
    var param_16: f32;
    var aa_1: vec2<f32>;
    var m: f32;
    var param_17: vec3<f32>;
    var param_18: vec2<f32>;
    var gap: f32;
    var qs: vec3<f32>;
    var param_19: vec3<f32>;
    var param_20: vec3<f32>;
    var param_21: vec3<f32>;
    var param_22: mat3x3<f32>;
    var param_23: f32;
    var sh: f32;
    var param_24: vec3<f32>;
    var param_25: vec2<f32>;
    var param_26: vec3<f32>;
    var bg: vec4<f32>;
    var param_27: vec2<f32>;
    var img: vec4<f32>;
    var param_28: vec3<f32>;
    var N: vec3<f32>;
    var param_29: f32;
    var param_30: f32;
    var K: vec3<f32>;
    var lit: f32;
    var spec: f32;

    let _e105 = uniforms.progress;
    t = _e105;
    let _e106 = t;
    env_3 = smoothstep(0f, 0.4f, _e106);
    let _e109 = uniforms.swings;
    let _e111 = t;
    ph = ((6.2831855f * _e109) * _e111);
    let _e113 = ph;
    let _e115 = env_3;
    side_1 = (sin(_e113) * _e115);
    let _e117 = ph;
    let _e119 = env_3;
    vel_1 = (cos(_e117) * _e119);
    let _e122 = uniforms.sway;
    lift = (0.35f * _e122);
    focal = 2f;
    let _e125 = uniforms.swings;
    let _e129 = uniforms.swings;
    param_6 = 1f;
    param_7 = sin((6.2831855f * _e125));
    param_8 = cos((6.2831855f * _e129));
    let _e132 = pose((&param_6), (&param_7), (&param_8));
    R1_ = _e132;
    drop = 0f;
    i_1 = 0i;
    loop {
        let _e133 = i_1;
        if (_e133 < 4i) {
            let _e135 = i_1;
            if (_e135 < 2i) {
                let _e138 = uniforms.ratio;
                local = (-0.5f * _e138);
            } else {
                let _e141 = uniforms.ratio;
                local = (0.5f * _e141);
            }
            let _e143 = local;
            let _e144 = i_1;
            let _e145 = f32(_e144);
            c_2 = vec2<f32>(_e143, ((_e145 - (floor((_e145 / 2f)) * 2f)) - 0.5f));
            let _e152 = R1_;
            let _e153 = c_2;
            let _e159 = R1_[2];
            let _e162 = uniforms.ratio;
            o_1 = ((_e152 * vec3<f32>(_e153.x, _e153.y, 0f)) - ((_e159 * 0.07f) * min(_e162, 1f)));
            let _e166 = drop;
            let _e167 = focal;
            let _e170 = o_1[2u];
            let _e173 = focal;
            let _e176 = o_1[1u];
            drop = max(_e166, (((0.51f * ((_e167 + 0.65f) + _e170)) / _e173) + _e176));
            continue;
        } else {
            break;
        }
        continuing {
            let _e179 = i_1;
            i_1 = (_e179 + 1i);
        }
    }
    let _e181 = lift;
    let _e182 = drop;
    drop = (_e182 + _e181);
    let _e185 = uniforms.sway;
    let _e186 = side_1;
    let _e188 = drop;
    let _e190 = t;
    let _e192 = t;
    let _e194 = t;
    let _e198 = lift;
    let _e199 = side_1;
    let _e201 = side_1;
    let _e204 = env_3;
    let _e206 = t;
    let _e208 = t;
    C_1 = vec3<f32>((_e185 * _e186), ((((-(_e188) * _e190) * _e192) * (0.3f + (0.7f * _e194))) + ((_e198 * _e199) * _e201)), (0.65f * ((0.45f * _e204) + ((0.55f * _e206) * _e208))));
    let _e213 = env_3;
    param_9 = _e213;
    let _e214 = side_1;
    param_10 = _e214;
    let _e215 = vel_1;
    param_11 = _e215;
    let _e216 = pose((&param_9), (&param_10), (&param_11));
    R_1 = _e216;
    let _e218 = (*uv_2)[0u];
    let _e221 = uniforms.ratio;
    let _e224 = (*uv_2)[1u];
    p = vec2<f32>(((_e218 - 0.5f) * _e221), (_e224 - 0.5f));
    let _e227 = p;
    let _e228 = focal;
    d_1 = vec3<f32>(_e227.x, _e227.y, _e228);
    param_12 = vec3<f32>(0f, 0f, -2f);
    let _e232 = d_1;
    param_13 = _e232;
    let _e233 = C_1;
    param_14 = _e233;
    let _e234 = R_1;
    param_15 = _e234;
    let _e235 = env_3;
    param_16 = _e235;
    let _e236 = onSheet((&param_12), (&param_13), (&param_14), (&param_15), (&param_16));
    q_3 = _e236;
    let _e237 = env_3;
    let _e240 = C_1[2u];
    let _e241 = focal;
    let _e246 = env_3;
    aa_1 = (vec2<f32>(1f, (1f / cos((1.05f * _e246)))) * (0.0001f + ((0.0025f * _e237) * (1f + (_e240 / _e241)))));
    let _e252 = q_3;
    param_17 = _e252;
    let _e253 = aa_1;
    param_18 = _e253;
    let _e254 = sheetMask((&param_17), (&param_18));
    m = _e254;
    let _e255 = t;
    gap = (1f - (0.7f * _e255));
    let _e258 = p;
    let _e259 = gap;
    let _e261 = env_3;
    let _e263 = (_e258 - ((vec2<f32>(0.07f, -0.14f) * _e259) * _e261));
    let _e264 = focal;
    param_19 = vec3<f32>(0f, 0f, -2f);
    param_20 = vec3<f32>(_e263.x, _e263.y, _e264);
    let _e268 = C_1;
    param_21 = _e268;
    let _e269 = R_1;
    param_22 = _e269;
    let _e270 = env_3;
    param_23 = _e270;
    let _e271 = onSheet((&param_19), (&param_20), (&param_21), (&param_22), (&param_23));
    qs = _e271;
    let _e272 = gap;
    let _e276 = qs;
    param_24 = _e276;
    param_25 = vec2((0.01f + (0.1f * _e272)));
    let _e277 = sheetMask((&param_24), (&param_25));
    let _e278 = qs;
    param_26 = _e278;
    let _e279 = sheetColor((&param_26));
    let _e282 = env_3;
    sh = ((_e277 * _e279.w) * _e282);
    let _e284 = (*uv_2);
    param_27 = _e284;
    let _e285 = getToColor((&param_27));
    bg = _e285;
    let _e287 = uniforms.shading;
    let _e289 = sh;
    let _e292 = bg;
    let _e294 = (_e292.xyz * (1f - ((0.75f * _e287) * _e289)));
    bg[0u] = _e294.x;
    bg[1u] = _e294.y;
    bg[2u] = _e294.z;
    let _e301 = q_3;
    param_28 = _e301;
    let _e302 = sheetColor((&param_28));
    img = _e302;
    let _e303 = R_1;
    let _e305 = q_3[0u];
    param_29 = _e305;
    let _e306 = env_3;
    param_30 = _e306;
    let _e307 = curl((&param_29), (&param_30));
    N = normalize((_e303 * vec3<f32>(-(_e307.y), 0f, -1f)));
    K = vec3<f32>(-0.3577709f, 0.26832816f, -0.8944272f);
    let _e313 = N;
    let _e314 = K;
    let _e318 = K[2u];
    lit = min((max(dot(_e313, _e314), 0f) / -(_e318)), 1f);
    let _e322 = N;
    let _e323 = K;
    let _e324 = d_1;
    spec = pow(max(dot(_e322, normalize((_e323 + normalize(-(_e324))))), 0f), 30f);
    let _e332 = img;
    let _e334 = lit;
    let _e336 = uniforms.shading;
    let _e337 = env_3;
    let _e342 = uniforms.shading;
    let _e344 = env_3;
    let _e346 = spec;
    let _e351 = min(((_e332.xyz * mix(1f, _e334, (_e336 * _e337))) + vec3((((0.3f * _e342) * _e344) * _e346))), vec3(1f));
    img[0u] = _e351.x;
    img[1u] = _e351.y;
    img[2u] = _e351.z;
    let _e358 = bg;
    let _e359 = img;
    let _e360 = m;
    return mix(_e358, _e359, vec4(_e360));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.swings = params.swings;
    uniforms.sway = params.sway;
    uniforms.shading = params.shading;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
