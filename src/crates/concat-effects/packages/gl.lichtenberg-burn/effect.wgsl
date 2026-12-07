// Adapted from gl-transitions@3.7.0 (LichtenbergBurn)
struct Params {
    origin_x: f32,
    origin_y: f32,
    branches: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    origin: vec2<f32>,
    branches: i32,
}

var<private> unnamed: GlUniforms;


fn h21_u0028_vf2_u003b(p: ptr<function, vec2<f32>>) -> f32 {
    var q: vec3<f32>;

    let _e78 = (*p);
    q = fract((_e78.xyx * 0.1031f));
    let _e82 = q;
    let _e83 = q;
    let _e88 = q;
    q = (_e88 + vec3(dot(_e82, (_e83.yzx + vec3(33.33f)))));
    let _e92 = q[0u];
    let _e94 = q[1u];
    let _e97 = q[2u];
    return fract(((_e92 + _e94) * _e97));
}

fn vn_u0028_vf2_u003b(p_1: ptr<function, vec2<f32>>) -> f32 {
    var i: vec2<f32>;
    var f: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;

    let _e83 = (*p_1);
    i = floor(_e83);
    let _e85 = (*p_1);
    let _e86 = i;
    f = (_e85 - _e86);
    let _e88 = f;
    let _e89 = f;
    let _e94 = f;
    f = (_e94 * (_e88 * (vec2(3f) - (_e89 * 2f))));
    let _e96 = i;
    param = _e96;
    let _e97 = h21_u0028_vf2_u003b((&param));
    let _e98 = i;
    param_1 = (_e98 + vec2<f32>(1f, 0f));
    let _e100 = h21_u0028_vf2_u003b((&param_1));
    let _e102 = f[0u];
    let _e104 = i;
    param_2 = (_e104 + vec2<f32>(0f, 1f));
    let _e106 = h21_u0028_vf2_u003b((&param_2));
    let _e107 = i;
    param_3 = (_e107 + vec2(1f));
    let _e110 = h21_u0028_vf2_u003b((&param_3));
    let _e112 = f[0u];
    let _e115 = f[1u];
    return mix(mix(_e97, _e100, _e102), mix(_e106, _e110, _e112), _e115);
}

fn h11_u0028_f1_u003b(n: ptr<function, f32>) -> f32 {
    let _e77 = (*n);
    (*n) = fract(((_e77 - (floor((_e77 / 251f)) * 251f)) * 0.1031f));
    let _e84 = (*n);
    let _e86 = (*n);
    (*n) = (_e86 * (_e84 + 33.33f));
    let _e88 = (*n);
    let _e89 = (*n);
    let _e91 = (*n);
    (*n) = (_e91 * (_e88 + _e89));
    let _e93 = (*n);
    return fract(_e93);
}

fn zz_u0028_f1_u003b(x: ptr<function, f32>) -> f32 {
    var i_1: f32;
    var param_4: f32;
    var param_5: f32;

    let _e80 = (*x);
    i_1 = floor(_e80);
    let _e82 = i_1;
    param_4 = _e82;
    let _e83 = h11_u0028_f1_u003b((&param_4));
    let _e84 = i_1;
    param_5 = (_e84 + 1f);
    let _e86 = h11_u0028_f1_u003b((&param_5));
    let _e87 = (*x);
    let _e88 = i_1;
    return (mix(_e83, _e86, (_e87 - _e88)) - 0.5f);
}

fn wobble_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b(r: ptr<function, f32>, sc: ptr<function, f32>, j: ptr<function, f32>, k: ptr<function, f32>) -> f32 {
    var x_1: f32;
    var param_6: f32;
    var param_7: f32;

    let _e83 = (*r);
    let _e84 = (*sc);
    let _e86 = (*k);
    let _e90 = (*j);
    let _e93 = (*k);
    x_1 = ((((_e83 / _e84) * (14f + (8f * _e86))) + (_e90 * 13f)) + (_e93 * 50f));
    let _e96 = (*sc);
    let _e97 = (*k);
    let _e101 = x_1;
    param_6 = _e101;
    let _e102 = zz_u0028_f1_u003b((&param_6));
    let _e103 = x_1;
    param_7 = (_e103 * 3.1f);
    let _e105 = zz_u0028_f1_u003b((&param_7));
    return ((_e96 * (0.03f - (0.004f * _e97))) * (_e102 + (0.4f * _e105)));
}

fn target_u0028_f1_u003b_f1_u003b_f1_u003b(n_1: ptr<function, f32>, j_1: ptr<function, f32>, k_1: ptr<function, f32>) -> f32 {
    var param_8: f32;

    let _e80 = (*j_1);
    let _e82 = (*j_1);
    let _e84 = (*k_1);
    param_8 = (((_e82 * 7f) + (_e84 * 31f)) + 3f);
    let _e88 = h11_u0028_f1_u003b((&param_8));
    let _e92 = (*n_1);
    return ((((_e80 + 0.5f) + (0.7f * (_e88 - 0.5f))) / _e92) * 6.2831855f);
}

fn tree_u0028_f1_u003b_f1_u003b_f1_u003b(a: ptr<function, f32>, r_1: ptr<function, f32>, sc_1: ptr<function, f32>) -> f32 {
    var best: f32;
    var n_2: f32;
    var rk: f32;
    var k_2: i32;
    var fk: f32;
    var ci: f32;
    var o: i32;
    var j_2: f32;
    var tA: f32;
    var param_9: f32;
    var param_10: f32;
    var param_11: f32;
    var pA: f32;
    var local: f32;
    var param_12: f32;
    var param_13: f32;
    var param_14: f32;
    var fork: f32;
    var local_1: f32;
    var sa: f32;
    var da: f32;
    var lat: f32;
    var param_15: f32;
    var param_16: f32;
    var param_17: f32;
    var param_18: f32;
    var param_19: f32;
    var param_20: f32;
    var param_21: f32;
    var param_22: f32;

    best = 9f;
    let _e110 = unnamed.branches;
    n_2 = f32(_e110);
    rk = 0f;
    k_2 = 0i;
    loop {
        let _e112 = k_2;
        if (_e112 < 5i) {
            let _e114 = k_2;
            fk = f32(_e114);
            let _e116 = (*r_1);
            let _e117 = rk;
            if (_e116 > _e117) {
                let _e119 = (*a);
                let _e121 = n_2;
                ci = floor(((_e119 / 6.2831855f) * _e121));
                o = -1i;
                loop {
                    let _e124 = o;
                    if (_e124 <= 1i) {
                        let _e126 = ci;
                        let _e127 = o;
                        let _e129 = (_e126 + f32(_e127));
                        let _e130 = n_2;
                        j_2 = (_e129 - (floor((_e129 / _e130)) * _e130));
                        let _e135 = n_2;
                        param_9 = _e135;
                        let _e136 = j_2;
                        param_10 = _e136;
                        let _e137 = fk;
                        param_11 = _e137;
                        let _e138 = target_u0028_f1_u003b_f1_u003b_f1_u003b((&param_9), (&param_10), (&param_11));
                        tA = _e138;
                        let _e139 = k_2;
                        if (_e139 == 0i) {
                            let _e141 = tA;
                            local = _e141;
                        } else {
                            let _e142 = n_2;
                            let _e144 = j_2;
                            let _e147 = fk;
                            param_12 = (_e142 * 0.5f);
                            param_13 = floor((_e144 * 0.5f));
                            param_14 = (_e147 - 1f);
                            let _e149 = target_u0028_f1_u003b_f1_u003b_f1_u003b((&param_12), (&param_13), (&param_14));
                            local = _e149;
                        }
                        let _e150 = local;
                        pA = _e150;
                        let _e151 = pA;
                        let _e152 = tA;
                        let _e153 = pA;
                        let _e155 = ((_e152 - _e153) + 3.1415927f);
                        tA = ((_e151 + (_e155 - (floor((_e155 / 6.2831855f)) * 6.2831855f))) - 3.1415927f);
                        let _e162 = k_2;
                        if (_e162 == 0i) {
                            local_1 = 1f;
                        } else {
                            let _e164 = rk;
                            let _e165 = rk;
                            let _e166 = (*sc_1);
                            let _e169 = (*r_1);
                            local_1 = smoothstep(_e164, (_e165 + (0.08f * _e166)), _e169);
                        }
                        let _e171 = local_1;
                        fork = _e171;
                        let _e172 = pA;
                        let _e173 = tA;
                        let _e174 = fork;
                        sa = mix(_e172, _e173, _e174);
                        let _e176 = (*a);
                        let _e177 = sa;
                        let _e179 = ((_e176 - _e177) + 3.1415927f);
                        da = ((_e179 - (floor((_e179 / 6.2831855f)) * 6.2831855f)) - 3.1415927f);
                        let _e185 = (*r_1);
                        param_15 = _e185;
                        let _e186 = (*sc_1);
                        param_16 = _e186;
                        let _e187 = j_2;
                        param_17 = _e187;
                        let _e188 = fk;
                        param_18 = _e188;
                        let _e189 = wobble_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_15), (&param_16), (&param_17), (&param_18));
                        lat = _e189;
                        let _e190 = k_2;
                        if (_e190 > 0i) {
                            let _e192 = j_2;
                            let _e195 = fk;
                            let _e197 = (*r_1);
                            param_19 = _e197;
                            let _e198 = (*sc_1);
                            param_20 = _e198;
                            param_21 = floor((_e192 * 0.5f));
                            param_22 = (_e195 - 1f);
                            let _e199 = wobble_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_19), (&param_20), (&param_21), (&param_22));
                            let _e200 = lat;
                            let _e201 = fork;
                            lat = mix(_e199, _e200, _e201);
                        }
                        let _e203 = best;
                        let _e204 = da;
                        let _e205 = (*r_1);
                        let _e207 = lat;
                        let _e210 = fk;
                        best = min(_e203, (abs(((_e204 * _e205) - _e207)) * (1f + (0.5f * _e210))));
                        continue;
                    } else {
                        break;
                    }
                    continuing {
                        let _e215 = o;
                        o = (_e215 + 1i);
                    }
                }
            }
            let _e217 = n_2;
            n_2 = (_e217 * 2f);
            let _e219 = (*sc_1);
            let _e220 = fk;
            let _e224 = rk;
            rk = (_e224 + (_e219 * (0.08f + (0.05f * _e220))));
            continue;
        } else {
            break;
        }
        continuing {
            let _e226 = k_2;
            k_2 = (_e226 + 1i);
        }
    }
    let _e228 = best;
    return _e228;
}

fn getToColor_u0028_vf2_u003b(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn getFromColor_u0028_vf2_u003b(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn transition_u0028_vf2_u003b(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p_2: f32;
    var R: f32;
    var c: vec2<f32>;
    var P: vec2<f32>;
    var r_2: f32;
    var a_1: f32;
    var reach: f32;
    var A: vec4<f32>;
    var param_23: vec2<f32>;
    var B: vec4<f32>;
    var param_24: vec2<f32>;
    var d: f32;
    var param_25: f32;
    var param_26: f32;
    var param_27: f32;
    var luma: f32;
    var T: f32;
    var param_28: vec2<f32>;
    var e: f32;
    var on: f32;
    var lag: f32;
    var hole: f32;
    var singe: f32;
    var charred: f32;
    var col: vec3<f32>;
    var front: f32;
    var tip: f32;
    var edge: f32;
    var param_29: vec2<f32>;
    var b: vec3<f32>;

    let _e108 = unnamed.progress;
    p_2 = _e108;
    let _e110 = unnamed.ratio;
    R = _e110;
    let _e113 = unnamed.origin[0u];
    let _e114 = R;
    let _e118 = unnamed.origin[1u];
    c = vec2<f32>((_e113 * _e114), _e118);
    let _e121 = (*uv_2)[0u];
    let _e122 = R;
    let _e125 = (*uv_2)[1u];
    let _e127 = c;
    P = (vec2<f32>((_e121 * _e122), _e125) - _e127);
    let _e129 = P;
    r_2 = length(_e129);
    let _e132 = P[1u];
    let _e134 = P[0u];
    a_1 = (atan2(_e132, (_e134 + 0.000001f)) + 3.1415927f);
    let _e138 = c;
    let _e139 = R;
    let _e141 = c;
    reach = length(max(_e138, (vec2<f32>(_e139, 1f) - _e141)));
    let _e145 = (*uv_2);
    param_23 = _e145;
    let _e146 = getFromColor_u0028_vf2_u003b((&param_23));
    A = _e146;
    let _e147 = (*uv_2);
    param_24 = _e147;
    let _e148 = getToColor_u0028_vf2_u003b((&param_24));
    B = _e148;
    let _e149 = a_1;
    param_25 = _e149;
    let _e150 = r_2;
    param_26 = _e150;
    let _e151 = reach;
    param_27 = _e151;
    let _e152 = tree_u0028_f1_u003b_f1_u003b_f1_u003b((&param_25), (&param_26), (&param_27));
    d = _e152;
    let _e153 = A;
    luma = dot(_e153.xyz, vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e156 = r_2;
    let _e158 = reach;
    let _e160 = d;
    let _e161 = reach;
    let _e170 = luma;
    let _e173 = P;
    param_28 = (_e173 * 30f);
    let _e175 = vn_u0028_vf2_u003b((&param_28));
    T = (((((0.5f * _e156) / _e158) + (0.6f * (sqrt((clamp((_e160 / (0.12f * _e161)), 0f, 0.36f) + 0.03f)) - 0.1732f))) + (0.05f * _e170)) + (0.03f * _e175));
    let _e178 = T;
    let _e179 = p_2;
    let _e182 = p_2;
    e = (_e178 - (((_e179 * 1.04f) - 0.02f) + (0.05f * sin((3.1415927f * _e182)))));
    let _e188 = p_2;
    let _e190 = p_2;
    on = (smoothstep(0f, 0.05f, _e188) * (1f - smoothstep(0.85f, 1f, _e190)));
    lag = 0.13f;
    let _e194 = lag;
    let _e197 = lag;
    let _e200 = e;
    hole = (1f - smoothstep((-(_e194) - 0.004f), (-(_e197) + 0.004f), _e200));
    let _e203 = e;
    let _e206 = on;
    singe = ((1f - smoothstep(0f, 0.07f, _e203)) * _e206);
    let _e208 = e;
    charred = (1f - smoothstep(-0.01f, 0.004f, _e208));
    let _e211 = A;
    let _e213 = A;
    let _e216 = singe;
    col = mix(_e211.xyz, (_e213.xyz * vec3<f32>(0.7f, 0.5f, 0.32f)), vec3((_e216 * 0.6f)));
    let _e220 = col;
    let _e221 = A;
    let _e225 = charred;
    col = mix(_e220, ((_e221.xyz * 0.12f) + vec3<f32>(0.06f, 0.03f, 0.015f)), vec3((_e225 * 0.92f)));
    let _e229 = e;
    let _e234 = on;
    front = (exp((-(abs(_e229)) * 90f)) * _e234);
    let _e236 = d;
    let _e238 = reach;
    tip = exp(((-(_e236) / _e238) * 45f));
    let _e242 = e;
    let _e243 = lag;
    let _e249 = on;
    edge = (exp((-(abs((_e242 + _e243))) * 90f)) * _e249);
    let _e251 = front;
    let _e253 = tip;
    let _e257 = col;
    col = (_e257 + (mix(vec3<f32>(1f, 0.4f, 0.06f), vec3<f32>(1f, 0.85f, 0.55f), vec3(_e253)) * (1.4f * _e251)));
    let _e259 = edge;
    let _e261 = P;
    let _e263 = p_2;
    param_29 = ((_e261 * 90f) + vec2((_e263 * 20f)));
    let _e267 = vn_u0028_vf2_u003b((&param_29));
    let _e271 = col;
    col = (_e271 + ((vec3<f32>(0.9f, 0.3f, 0.04f) * _e259) * (0.6f + (0.4f * _e267))));
    let _e273 = B;
    let _e275 = e;
    let _e276 = lag;
    let _e281 = on;
    let _e285 = edge;
    b = ((_e273.xyz * (1f - ((0.5f * exp(((_e275 + _e276) * 60f))) * _e281))) + (vec3<f32>(0.9f, 0.3f, 0.04f) * (0.5f * _e285)));
    let _e289 = col;
    let _e290 = b;
    let _e291 = hole;
    let _e296 = clamp(mix(_e289, _e290, vec3(_e291)), vec3(0f), vec3(1f));
    let _e298 = A[3u];
    let _e300 = B[3u];
    let _e301 = hole;
    return vec4<f32>(_e296.x, _e296.y, _e296.z, mix(_e298, _e300, _e301));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    unnamed.progress = clamp(progress, 0.0, 1.0);
    unnamed.ratio = frame.size.x / max(frame.size.y, 1.0);
    unnamed.origin = vec2<f32>(params.origin_x, params.origin_y);
    unnamed.branches = i32(round(params.branches));
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = transition_u0028_vf2_u003b(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
