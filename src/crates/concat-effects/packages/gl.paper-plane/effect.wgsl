// Adapted from gl-transitions@3.7.0 (PaperPlane)
struct Params {
    shading: f32,
    paper: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    shading: f32,
    paper: vec4<f32>,
}

var<private> uniforms: GlUniforms;


var<private> hu: vec2<f32>;
var<private> af: f32;
var<private> ah: f32;
var<private> aw: f32;
var<private> W: f32;
var<private> roll: f32;
var<private> yaw: f32;
var<private> shift: vec3<f32>;
var<private> portrait: bool;
fn getFromColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn shadeFace(s: ptr<function, vec2<f32>>, n: ptr<function, vec3<f32>>, front: ptr<function, bool>) -> vec4<f32> {
    var lit: f32;
    var t: vec2<f32>;
    var c: vec4<f32>;
    var local: vec4<f32>;
    var local_1: vec2<f32>;
    var param: vec2<f32>;
    var local_2: f32;

    let _e85 = (*n);
    lit = clamp(dot(_e85, vec3<f32>(-0.36f, 0.48f, 0.8f)), 0f, 1f);
    let _e89 = (*s)[0u];
    let _e90 = W;
    let _e93 = (*s)[1u];
    t = vec2<f32>((_e89 / _e90), (_e93 + 0.5f));
    let _e96 = (*front);
    if _e96 {
        let _e97 = portrait;
        if _e97 {
            let _e99 = t[1u];
            let _e101 = t[0u];
            local_1 = vec2<f32>(_e99, (1f - _e101));
        } else {
            let _e104 = t;
            local_1 = _e104;
        }
        let _e105 = local_1;
        param = _e105;
        let _e106 = getFromColor((&param));
        local = _e106;
    } else {
        let _e108 = uniforms.paper;
        local = _e108;
    }
    let _e109 = local;
    c = _e109;
    let _e110 = lit;
    if (_e110 < 0.8f) {
        let _e113 = uniforms.shading;
        let _e114 = lit;
        local_2 = (1f - ((_e113 * (0.8f - _e114)) / 0.8f));
    } else {
        let _e120 = uniforms.shading;
        let _e122 = lit;
        local_2 = (1f + (((0.3f * _e120) * (_e122 - 0.8f)) / 0.2f));
    }
    let _e127 = local_2;
    let _e128 = c;
    let _e130 = (_e128.xyz * _e127);
    c[0u] = _e130.x;
    c[1u] = _e130.y;
    c[2u] = _e130.z;
    let _e137 = c;
    return _e137;
}

fn getToColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn inside(s_1: ptr<function, vec2<f32>>, top: ptr<function, bool>, flap: ptr<function, bool>, wing: ptr<function, bool>) -> vec2<f32> {
    var d: f32;
    var m: vec2<f32>;
    var local_3: f32;
    var hinge: f32;
    var f: vec2<f32>;
    var local_4: vec2<f32>;
    var n_1: f32;
    var crease: f32;
    var c_1: f32;
    var local_5: f32;
    var local_6: f32;

    let _e91 = (*s_1)[0u];
    let _e92 = W;
    let _e94 = (*s_1)[0u];
    let _e98 = (*s_1)[1u];
    let _e101 = (*s_1)[1u];
    d = min(min(_e91, (_e92 - _e94)), min((_e98 + 0.5f), (0.5f - _e101)));
    let _e106 = (*s_1)[0u];
    let _e107 = (*top);
    if _e107 {
        let _e109 = (*s_1)[1u];
        local_3 = _e109;
    } else {
        let _e111 = (*s_1)[1u];
        local_3 = -(_e111);
    }
    let _e113 = local_3;
    m = vec2<f32>(_e106, _e113);
    let _e116 = m[0u];
    let _e118 = hu[1u];
    let _e121 = m[1u];
    let _e123 = hu[0u];
    hinge = ((_e116 * _e118) - (_e121 * _e123));
    let _e126 = (*flap);
    if _e126 {
        let _e127 = m;
        let _e128 = hu;
        let _e131 = hu;
        let _e133 = m;
        local_4 = ((_e131 * (2f * dot(_e127, _e128))) - _e133);
    } else {
        let _e135 = m;
        local_4 = _e135;
    }
    let _e136 = local_4;
    f = _e136;
    n_1 = 0.9950372f;
    let _e138 = f[0u];
    let _e141 = f[1u];
    let _e143 = n_1;
    crease = (((0.1f * _e138) - _e141) * _e143);
    let _e146 = m[1u];
    let _e147 = (*flap);
    if _e147 {
        let _e148 = hinge;
        local_5 = -(_e148);
    } else {
        let _e150 = hinge;
        local_5 = _e150;
    }
    let _e151 = local_5;
    let _e153 = (*wing);
    if _e153 {
        let _e154 = crease;
        local_6 = -(_e154);
    } else {
        let _e156 = crease;
        local_6 = _e156;
    }
    let _e157 = local_6;
    c_1 = min(min(_e146, _e151), _e157);
    let _e159 = (*flap);
    let _e160 = af;
    if (_e159 && (_e160 > 1.8849556f)) {
        let _e163 = c_1;
        let _e165 = f[1u];
        c_1 = min(_e163, _e165);
    }
    let _e167 = d;
    let _e168 = c_1;
    return vec2<f32>(_e167, _e168);
}

fn rot(p: ptr<function, vec3<f32>>, a: ptr<function, vec3<f32>>, d_1: ptr<function, vec3<f32>>, ang: ptr<function, f32>) -> vec3<f32> {
    var c_2: f32;
    var s_2: f32;

    let _e81 = (*a);
    let _e82 = (*p);
    (*p) = (_e82 - _e81);
    let _e84 = (*ang);
    c_2 = cos(_e84);
    let _e86 = (*ang);
    s_2 = sin(_e86);
    let _e88 = (*a);
    let _e89 = (*p);
    let _e90 = c_2;
    let _e93 = (*d_1);
    let _e94 = (*p);
    let _e96 = s_2;
    let _e99 = (*d_1);
    let _e100 = (*d_1);
    let _e101 = (*p);
    let _e104 = c_2;
    return (((_e88 + (_e89 * _e90)) + (cross(_e93, _e94) * _e96)) + ((_e99 * dot(_e100, _e101)) * (1f - _e104)));
}

fn place(p_1: ptr<function, vec3<f32>>, top_1: ptr<function, bool>, flap_1: ptr<function, bool>, wing_1: ptr<function, bool>) -> vec3<f32> {
    var local_7: f32;
    var local_8: f32;
    var param_1: vec3<f32>;
    var param_2: vec3<f32>;
    var param_3: vec3<f32>;
    var param_4: f32;
    var param_5: vec3<f32>;
    var param_6: vec3<f32>;
    var param_7: vec3<f32>;
    var param_8: f32;
    var local_9: f32;
    var param_9: vec3<f32>;
    var param_10: vec3<f32>;
    var param_11: vec3<f32>;
    var param_12: f32;
    var pivot: vec3<f32>;
    var param_13: vec3<f32>;
    var param_14: vec3<f32>;
    var param_15: vec3<f32>;
    var param_16: f32;
    var param_17: vec3<f32>;
    var param_18: vec3<f32>;
    var param_19: vec3<f32>;
    var param_20: f32;

    let _e103 = (*flap_1);
    if _e103 {
        let _e105 = hu[0u];
        let _e106 = (*top_1);
        if _e106 {
            let _e108 = hu[1u];
            local_7 = _e108;
        } else {
            let _e110 = hu[1u];
            local_7 = -(_e110);
        }
        let _e112 = local_7;
        let _e114 = (*top_1);
        if _e114 {
            let _e115 = af;
            local_8 = -(_e115);
        } else {
            let _e117 = af;
            local_8 = _e117;
        }
        let _e118 = (*p_1);
        param_1 = _e118;
        param_2 = vec3<f32>(0f, 0f, 0f);
        param_3 = vec3<f32>(_e105, _e112, 0f);
        let _e119 = local_8;
        param_4 = _e119;
        let _e120 = rot((&param_1), (&param_2), (&param_3), (&param_4));
        (*p_1) = _e120;
    }
    let _e121 = (*top_1);
    if !(_e121) {
        let _e123 = (*p_1);
        param_5 = _e123;
        param_6 = vec3<f32>(0f, 0f, 0f);
        param_7 = vec3<f32>(1f, 0f, 0f);
        let _e124 = ah;
        param_8 = _e124;
        let _e125 = rot((&param_5), (&param_6), (&param_7), (&param_8));
        (*p_1) = _e125;
    }
    let _e126 = (*wing_1);
    if _e126 {
        let _e127 = (*top_1);
        if _e127 {
            let _e128 = aw;
            local_9 = _e128;
        } else {
            let _e129 = aw;
            local_9 = -(_e129);
        }
        let _e131 = (*p_1);
        param_9 = _e131;
        param_10 = vec3<f32>(0f, 0f, 0f);
        param_11 = vec3<f32>(0.9950372f, 0.09950372f, 0f);
        let _e132 = local_9;
        param_12 = _e132;
        let _e133 = rot((&param_9), (&param_10), (&param_11), (&param_12));
        (*p_1) = _e133;
    }
    let _e134 = W;
    pivot = vec3<f32>((0.5f * _e134), 0.1f, 0f);
    let _e137 = (*p_1);
    param_13 = _e137;
    let _e138 = pivot;
    param_14 = _e138;
    param_15 = vec3<f32>(1f, 0f, 0f);
    let _e139 = roll;
    param_16 = _e139;
    let _e140 = rot((&param_13), (&param_14), (&param_15), (&param_16));
    (*p_1) = _e140;
    let _e141 = (*p_1);
    param_17 = _e141;
    let _e142 = pivot;
    param_18 = _e142;
    param_19 = vec3<f32>(0f, 0f, 1f);
    let _e143 = yaw;
    param_20 = _e143;
    let _e144 = rot((&param_17), (&param_18), (&param_19), (&param_20));
    (*p_1) = _e144;
    let _e145 = (*p_1);
    let _e146 = W;
    let _e150 = shift;
    return ((_e145 - vec3<f32>((0.5f * _e146), 0f, 0f)) + _e150);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var local_10: f32;
    var st: vec2<f32>;
    var local_11: vec2<f32>;
    var p_2: f32;
    var e1_: f32;
    var e2_: f32;
    var e3_: f32;
    var e4_: f32;
    var f_1: f32;
    var i: i32;
    var top_2: bool;
    var flap_2: bool;
    var wing_2: bool;
    var O: array<vec3<f32>, 8>;
    var param_21: vec3<f32>;
    var param_22: bool;
    var param_23: bool;
    var param_24: bool;
    var EX: array<vec3<f32>, 8>;
    var param_25: vec3<f32>;
    var param_26: bool;
    var param_27: bool;
    var param_28: bool;
    var EY: array<vec3<f32>, 8>;
    var param_29: vec3<f32>;
    var param_30: bool;
    var param_31: bool;
    var param_32: bool;
    var ro: vec3<f32>;
    var rd: vec3<f32>;
    var px: f32;
    var t1_: f32;
    var t2_: f32;
    var k1_: f32;
    var k2_: f32;
    var s1_: vec2<f32>;
    var s2_: vec2<f32>;
    var n1_: vec3<f32>;
    var n2_: vec3<f32>;
    var a1_: f32;
    var a2_: f32;
    var f1_: bool;
    var f2_: bool;
    var i_1: i32;
    var top_3: bool;
    var flap_3: bool;
    var wing_3: bool;
    var n_2: vec3<f32>;
    var den: f32;
    var t_1: f32;
    var q: vec3<f32>;
    var s_3: vec2<f32>;
    var dd: vec2<f32>;
    var param_33: vec2<f32>;
    var param_34: bool;
    var param_35: bool;
    var param_36: bool;
    var d_2: f32;
    var a_1: f32;
    var nf: vec3<f32>;
    var local_12: vec3<f32>;
    var take: bool;
    var local_13: bool;
    var local_14: bool;
    var take_1: bool;
    var local_15: bool;
    var local_16: bool;
    var bg: vec4<f32>;
    var param_37: vec2<f32>;
    var g: vec3<f32>;
    var sh: f32;
    var i_2: i32;
    var top_4: bool;
    var flap_4: bool;
    var wing_4: bool;
    var n_3: vec3<f32>;
    var den_1: f32;
    var t_2: f32;
    var q_1: vec3<f32>;
    var dd_1: vec2<f32>;
    var param_38: vec2<f32>;
    var param_39: bool;
    var param_40: bool;
    var param_41: bool;
    var w: f32;
    var col: vec4<f32>;
    var param_42: vec2<f32>;
    var param_43: vec3<f32>;
    var param_44: bool;
    var param_45: vec2<f32>;
    var param_46: vec3<f32>;
    var param_47: bool;
    var phi_739_: bool;
    var phi_802_: bool;
    var phi_812_: bool;
    var phi_886_: bool;
    var phi_896_: bool;

    let _e169 = uniforms.ratio;
    portrait = (_e169 < 1f);
    let _e171 = portrait;
    if _e171 {
        let _e173 = uniforms.ratio;
        local_10 = (1f / _e173);
    } else {
        let _e176 = uniforms.ratio;
        local_10 = _e176;
    }
    let _e177 = local_10;
    W = _e177;
    let _e178 = portrait;
    if _e178 {
        let _e180 = (*uv_2)[1u];
        let _e183 = (*uv_2)[0u];
        local_11 = vec2<f32>((1f - _e180), _e183);
    } else {
        let _e185 = (*uv_2);
        local_11 = _e185;
    }
    let _e186 = local_11;
    st = _e186;
    let _e187 = W;
    hu = normalize(vec2<f32>((0.75f * _e187), 0.5f));
    let _e192 = uniforms.progress;
    p_2 = _e192;
    let _e193 = p_2;
    e1_ = smoothstep(0f, 0.24f, _e193);
    let _e195 = p_2;
    e2_ = smoothstep(0.2f, 0.42f, _e195);
    let _e197 = p_2;
    e3_ = smoothstep(0.4f, 0.62f, _e197);
    let _e199 = p_2;
    e4_ = smoothstep(0.55f, 1f, _e199);
    let _e201 = e1_;
    af = ((3.1415927f * _e201) * 0.999f);
    let _e204 = e2_;
    ah = ((3.1415927f * _e204) * 0.999f);
    let _e207 = e3_;
    aw = (1.2566371f * _e207);
    let _e209 = e3_;
    let _e211 = e4_;
    roll = ((-0.9f * _e209) + (0.35f * sin((3.1415927f * _e211))));
    let _e216 = e3_;
    let _e218 = e4_;
    yaw = ((-0.25f * _e216) - (0.2f * _e218));
    let _e221 = e4_;
    let _e222 = e4_;
    f_1 = (_e221 * _e222);
    let _e224 = e3_;
    let _e226 = f_1;
    let _e229 = e3_;
    let _e231 = f_1;
    let _e234 = e3_;
    let _e236 = f_1;
    shift = vec3<f32>(((0.35f * _e224) - (3.3f * _e226)), ((0.15f * _e229) + (2.2f * _e231)), ((-1.2f * _e234) - (5.5f * _e236)));
    i = 0i;
    loop {
        let _e240 = i;
        if (_e240 < 8i) {
            let _e242 = i;
            top_2 = (_e242 < 4i);
            let _e244 = i;
            let _e245 = f32(_e244);
            flap_2 = ((_e245 - (floor((_e245 / 4f)) * 4f)) > 1.5f);
            let _e251 = i;
            let _e252 = f32(_e251);
            wing_2 = ((_e252 - (floor((_e252 / 2f)) * 2f)) > 0.5f);
            let _e258 = i;
            param_21 = vec3<f32>(0f, 0f, 0f);
            let _e259 = top_2;
            param_22 = _e259;
            let _e260 = flap_2;
            param_23 = _e260;
            let _e261 = wing_2;
            param_24 = _e261;
            let _e262 = place((&param_21), (&param_22), (&param_23), (&param_24));
            O[_e258] = _e262;
            let _e264 = i;
            param_25 = vec3<f32>(1f, 0f, 0f);
            let _e265 = top_2;
            param_26 = _e265;
            let _e266 = flap_2;
            param_27 = _e266;
            let _e267 = wing_2;
            param_28 = _e267;
            let _e268 = place((&param_25), (&param_26), (&param_27), (&param_28));
            let _e269 = i;
            let _e271 = O[_e269];
            EX[_e264] = (_e268 - _e271);
            let _e274 = i;
            param_29 = vec3<f32>(0f, 1f, 0f);
            let _e275 = top_2;
            param_30 = _e275;
            let _e276 = flap_2;
            param_31 = _e276;
            let _e277 = wing_2;
            param_32 = _e277;
            let _e278 = place((&param_29), (&param_30), (&param_31), (&param_32));
            let _e279 = i;
            let _e281 = O[_e279];
            EY[_e274] = (_e278 - _e281);
            continue;
        } else {
            break;
        }
        continuing {
            let _e284 = i;
            i = (_e284 + 1i);
        }
    }
    ro = vec3<f32>(0f, 0f, 2.6f);
    let _e286 = st;
    let _e289 = W;
    let _e291 = ((_e286 - vec2(0.5f)) * vec2<f32>(_e289, 1f));
    let _e295 = ro;
    rd = normalize((vec3<f32>(_e291.x, _e291.y, 0f) - _e295));
    px = 0.003f;
    t1_ = 10000f;
    t2_ = 10000f;
    k1_ = -1f;
    k2_ = -1f;
    s1_ = vec2<f32>(0f, 0f);
    s2_ = vec2<f32>(0f, 0f);
    n1_ = vec3<f32>(0f, 0f, 0f);
    n2_ = vec3<f32>(0f, 0f, 0f);
    a1_ = 0f;
    a2_ = 0f;
    f1_ = true;
    f2_ = true;
    i_1 = 0i;
    loop {
        let _e298 = i_1;
        if (_e298 < 8i) {
            let _e300 = i_1;
            top_3 = (_e300 < 4i);
            let _e302 = i_1;
            let _e303 = f32(_e302);
            flap_3 = ((_e303 - (floor((_e303 / 4f)) * 4f)) > 1.5f);
            let _e309 = i_1;
            let _e310 = f32(_e309);
            wing_3 = ((_e310 - (floor((_e310 / 2f)) * 2f)) > 0.5f);
            let _e316 = i_1;
            let _e318 = EX[_e316];
            let _e319 = i_1;
            let _e321 = EY[_e319];
            n_2 = cross(_e318, _e321);
            let _e323 = rd;
            let _e324 = n_2;
            den = dot(_e323, _e324);
            let _e326 = den;
            if (abs(_e326) < 0.0001f) {
                continue;
            }
            let _e329 = i_1;
            let _e331 = O[_e329];
            let _e332 = ro;
            let _e334 = n_2;
            let _e336 = den;
            t_1 = (dot((_e331 - _e332), _e334) / _e336);
            let _e338 = ro;
            let _e339 = t_1;
            let _e340 = rd;
            let _e343 = i_1;
            let _e345 = O[_e343];
            q = ((_e338 + (_e340 * _e339)) - _e345);
            let _e347 = q;
            let _e348 = i_1;
            let _e350 = EX[_e348];
            let _e352 = q;
            let _e353 = i_1;
            let _e355 = EY[_e353];
            s_3 = vec2<f32>(dot(_e347, _e350), dot(_e352, _e355));
            let _e358 = s_3;
            param_33 = _e358;
            let _e359 = top_3;
            param_34 = _e359;
            let _e360 = flap_3;
            param_35 = _e360;
            let _e361 = wing_3;
            param_36 = _e361;
            let _e362 = inside((&param_33), (&param_34), (&param_35), (&param_36));
            dd = _e362;
            let _e364 = dd[0u];
            let _e366 = dd[1u];
            let _e368 = px;
            d_2 = (min(_e364, _e366) + _e368);
            let _e370 = t_1;
            let _e371 = (_e370 <= 0f);
            phi_739_ = _e371;
            if !(_e371) {
                let _e373 = d_2;
                let _e374 = px;
                phi_739_ = (_e373 <= -(_e374));
            }
            let _e378 = phi_739_;
            if _e378 {
                continue;
            }
            let _e379 = px;
            let _e381 = px;
            let _e382 = d_2;
            let _e384 = den;
            a_1 = (smoothstep(-(_e379), _e381, _e382) * smoothstep(0f, 0.1f, abs(_e384)));
            let _e388 = den;
            if (_e388 < 0f) {
                let _e390 = n_2;
                local_12 = _e390;
            } else {
                let _e391 = n_2;
                local_12 = -(_e391);
            }
            let _e393 = local_12;
            nf = _e393;
            let _e394 = t_1;
            let _e395 = t1_;
            if (abs((_e394 - _e395)) < 0.01f) {
                let _e399 = t_1;
                let _e400 = t1_;
                if (abs((_e399 - _e400)) < 0.0001f) {
                    let _e405 = dd[1u];
                    let _e406 = k1_;
                    local_13 = (_e405 > _e406);
                } else {
                    let _e408 = t_1;
                    let _e409 = t1_;
                    if (_e408 < _e409) {
                        let _e412 = dd[1u];
                        let _e413 = (_e412 > 0f);
                        phi_802_ = _e413;
                        if !(_e413) {
                            let _e416 = dd[1u];
                            let _e417 = k1_;
                            phi_802_ = (_e416 > _e417);
                        }
                        let _e420 = phi_802_;
                        local_14 = _e420;
                    } else {
                        let _e421 = k1_;
                        let _e422 = (_e421 < 0f);
                        phi_812_ = _e422;
                        if _e422 {
                            let _e424 = dd[1u];
                            let _e425 = k1_;
                            phi_812_ = (_e424 > _e425);
                        }
                        let _e428 = phi_812_;
                        local_14 = _e428;
                    }
                    let _e429 = local_14;
                    local_13 = _e429;
                }
                let _e430 = local_13;
                take = _e430;
                let _e431 = take;
                if _e431 {
                    let _e432 = t_1;
                    t1_ = _e432;
                    let _e433 = s_3;
                    s1_ = _e433;
                    let _e434 = nf;
                    n1_ = _e434;
                    let _e436 = dd[1u];
                    k1_ = _e436;
                    let _e437 = den;
                    f1_ = (_e437 < 0f);
                }
                let _e439 = a1_;
                let _e440 = a_1;
                a1_ = max(_e439, _e440);
            } else {
                let _e442 = t_1;
                let _e443 = t1_;
                if (_e442 < _e443) {
                    let _e445 = t1_;
                    t2_ = _e445;
                    let _e446 = s1_;
                    s2_ = _e446;
                    let _e447 = n1_;
                    n2_ = _e447;
                    let _e448 = a1_;
                    a2_ = _e448;
                    let _e449 = f1_;
                    f2_ = _e449;
                    let _e450 = k1_;
                    k2_ = _e450;
                    let _e451 = t_1;
                    t1_ = _e451;
                    let _e452 = s_3;
                    s1_ = _e452;
                    let _e453 = nf;
                    n1_ = _e453;
                    let _e454 = a_1;
                    a1_ = _e454;
                    let _e456 = dd[1u];
                    k1_ = _e456;
                    let _e457 = den;
                    f1_ = (_e457 < 0f);
                } else {
                    let _e459 = t_1;
                    let _e460 = t2_;
                    if (abs((_e459 - _e460)) < 0.01f) {
                        let _e464 = t_1;
                        let _e465 = t2_;
                        if (abs((_e464 - _e465)) < 0.0001f) {
                            let _e470 = dd[1u];
                            let _e471 = k2_;
                            local_15 = (_e470 > _e471);
                        } else {
                            let _e473 = t_1;
                            let _e474 = t2_;
                            if (_e473 < _e474) {
                                let _e477 = dd[1u];
                                let _e478 = (_e477 > 0f);
                                phi_886_ = _e478;
                                if !(_e478) {
                                    let _e481 = dd[1u];
                                    let _e482 = k2_;
                                    phi_886_ = (_e481 > _e482);
                                }
                                let _e485 = phi_886_;
                                local_16 = _e485;
                            } else {
                                let _e486 = k2_;
                                let _e487 = (_e486 < 0f);
                                phi_896_ = _e487;
                                if _e487 {
                                    let _e489 = dd[1u];
                                    let _e490 = k2_;
                                    phi_896_ = (_e489 > _e490);
                                }
                                let _e493 = phi_896_;
                                local_16 = _e493;
                            }
                            let _e494 = local_16;
                            local_15 = _e494;
                        }
                        let _e495 = local_15;
                        take_1 = _e495;
                        let _e496 = take_1;
                        if _e496 {
                            let _e497 = t_1;
                            t2_ = _e497;
                            let _e498 = s_3;
                            s2_ = _e498;
                            let _e499 = nf;
                            n2_ = _e499;
                            let _e501 = dd[1u];
                            k2_ = _e501;
                            let _e502 = den;
                            f2_ = (_e502 < 0f);
                        }
                        let _e504 = a2_;
                        let _e505 = a_1;
                        a2_ = max(_e504, _e505);
                    } else {
                        let _e507 = t_1;
                        let _e508 = t2_;
                        if (_e507 < _e508) {
                            let _e510 = t_1;
                            t2_ = _e510;
                            let _e511 = s_3;
                            s2_ = _e511;
                            let _e512 = nf;
                            n2_ = _e512;
                            let _e513 = a_1;
                            a2_ = _e513;
                            let _e514 = den;
                            f2_ = (_e514 < 0f);
                            let _e517 = dd[1u];
                            k2_ = _e517;
                        }
                    }
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e518 = i_1;
            i_1 = (_e518 + 1i);
        }
    }
    let _e520 = (*uv_2);
    param_37 = _e520;
    let _e521 = getToColor((&param_37));
    bg = _e521;
    let _e522 = ro;
    let _e523 = rd;
    let _e525 = shift[2u];
    let _e530 = rd[2u];
    g = (_e522 + ((_e523 * ((2.6f - _e525) + 0.6f)) / vec3(-(_e530))));
    sh = 0f;
    i_2 = 0i;
    loop {
        let _e535 = i_2;
        if (_e535 < 8i) {
            let _e537 = a1_;
            if (_e537 >= 1f) {
                break;
            }
            let _e539 = i_2;
            top_4 = (_e539 < 4i);
            let _e541 = i_2;
            let _e542 = f32(_e541);
            flap_4 = ((_e542 - (floor((_e542 / 4f)) * 4f)) > 1.5f);
            let _e548 = i_2;
            let _e549 = f32(_e548);
            wing_4 = ((_e549 - (floor((_e549 / 2f)) * 2f)) > 0.5f);
            let _e555 = i_2;
            let _e557 = EX[_e555];
            let _e558 = i_2;
            let _e560 = EY[_e558];
            n_3 = cross(_e557, _e560);
            let _e562 = n_3;
            den_1 = dot(vec3<f32>(-0.36f, 0.48f, 0.8f), _e562);
            let _e564 = den_1;
            if (abs(_e564) < 0.0001f) {
                continue;
            }
            let _e567 = i_2;
            let _e569 = O[_e567];
            let _e570 = g;
            let _e572 = n_3;
            let _e574 = den_1;
            t_2 = (dot((_e569 - _e570), _e572) / _e574);
            let _e576 = g;
            let _e577 = t_2;
            let _e580 = i_2;
            let _e582 = O[_e580];
            q_1 = ((_e576 + (vec3<f32>(-0.36f, 0.48f, 0.8f) * _e577)) - _e582);
            let _e584 = q_1;
            let _e585 = i_2;
            let _e587 = EX[_e585];
            let _e589 = q_1;
            let _e590 = i_2;
            let _e592 = EY[_e590];
            param_38 = vec2<f32>(dot(_e584, _e587), dot(_e589, _e592));
            let _e595 = top_4;
            param_39 = _e595;
            let _e596 = flap_4;
            param_40 = _e596;
            let _e597 = wing_4;
            param_41 = _e597;
            let _e598 = inside((&param_38), (&param_39), (&param_40), (&param_41));
            dd_1 = _e598;
            let _e599 = t_2;
            w = (0.005f + (0.03f * _e599));
            let _e602 = t_2;
            if (_e602 > 0f) {
                let _e604 = sh;
                let _e605 = w;
                let _e607 = w;
                let _e609 = dd_1[0u];
                let _e611 = dd_1[1u];
                let _e612 = w;
                let _e617 = t_2;
                sh = max(_e604, (smoothstep(-(_e605), _e607, min(_e609, (_e611 + (2f * _e612)))) / (1f + _e617)));
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e621 = i_2;
            i_2 = (_e621 + 1i);
        }
    }
    let _e624 = uniforms.shading;
    let _e626 = sh;
    let _e628 = e4_;
    let _e632 = bg;
    let _e634 = (_e632.xyz * (1f - (((0.6f * _e624) * _e626) * (1f - _e628))));
    bg[0u] = _e634.x;
    bg[1u] = _e634.y;
    bg[2u] = _e634.z;
    let _e641 = bg;
    col = _e641;
    let _e642 = a2_;
    if (_e642 > 0f) {
        let _e644 = col;
        let _e645 = s2_;
        param_42 = _e645;
        let _e646 = n2_;
        param_43 = _e646;
        let _e647 = f2_;
        param_44 = _e647;
        let _e648 = shadeFace((&param_42), (&param_43), (&param_44));
        let _e649 = a2_;
        col = mix(_e644, _e648, vec4(_e649));
    }
    let _e652 = a1_;
    if (_e652 > 0f) {
        let _e654 = col;
        let _e655 = s1_;
        param_45 = _e655;
        let _e656 = n1_;
        param_46 = _e656;
        let _e657 = f1_;
        param_47 = _e657;
        let _e658 = shadeFace((&param_45), (&param_46), (&param_47));
        let _e659 = a1_;
        col = mix(_e654, _e658, vec4(_e659));
    }
    let _e662 = col;
    return _e662;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.shading = params.shading;
    uniforms.paper = params.paper;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
