// Adapted from gl-transitions@3.7.0 (Unbox)
struct Params {
    depth: f32,
    perspective: f32,
    shading: f32,
    paper: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    depth: f32,
    perspective: f32,
    shading: f32,
    paper: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn getFromColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn quadCut(i: ptr<function, i32>) -> vec4<f32> {
    let _e79 = (*i);
    if (_e79 == 0i) {
        return vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e81 = (*i);
    let _e83 = (*i);
    if ((_e81 == 1i) || (_e83 == 2i)) {
        return vec4<f32>(0f, 0f, 0f, 1f);
    }
    let _e86 = (*i);
    let _e88 = (*i);
    if ((_e86 == 3i) || (_e88 == 4i)) {
        return vec4<f32>(1f, 1f, 0f, 1f);
    }
    return vec4<f32>(0f, 1f, 1f, 1f);
}

fn getToColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn sideSign(i_1: ptr<function, i32>) -> vec2<f32> {
    let _e79 = (*i_1);
    if (_e79 == 0i) {
        return vec2<f32>(-1f, -1f);
    }
    let _e81 = (*i_1);
    if (_e81 == 1i) {
        return vec2<f32>(0f, -1f);
    }
    let _e83 = (*i_1);
    if (_e83 == 2i) {
        return vec2<f32>(0f, 1f);
    }
    let _e85 = (*i_1);
    if (_e85 == 3i) {
        return vec2<f32>(-1f, 0f);
    }
    let _e87 = (*i_1);
    if (_e87 == 4i) {
        return vec2<f32>(1f, 0f);
    }
    let _e89 = (*i_1);
    let _e91 = (*i_1);
    let _e95 = (*i_1);
    return vec2<f32>(select(1f, -1f, ((_e89 == 5i) || (_e91 == 7i))), select(1f, -1f, (_e95 < 7i)));
}

fn quadOrigin(i_2: ptr<function, i32>, W: ptr<function, f32>, c: ptr<function, f32>) -> vec2<f32> {
    var sg: vec2<f32>;
    var param: i32;
    var local: f32;
    var local_1: f32;

    let _e85 = (*i_2);
    param = _e85;
    let _e86 = sideSign((&param));
    sg = _e86;
    let _e88 = sg[0u];
    if (_e88 > 0f) {
        let _e90 = (*W);
        let _e91 = (*c);
        local = (_e90 - _e91);
    } else {
        let _e93 = (*c);
        local = _e93;
    }
    let _e94 = local;
    let _e96 = sg[1u];
    if (_e96 > 0f) {
        let _e98 = (*c);
        local_1 = (1f - _e98);
    } else {
        let _e100 = (*c);
        local_1 = _e100;
    }
    let _e101 = local_1;
    return vec2<f32>(_e94, _e101);
}

fn rotate(v: ptr<function, vec3<f32>>, rot: ptr<function, vec2<f32>>) -> vec3<f32> {
    let _e81 = (*v)[0u];
    let _e83 = (*rot)[0u];
    let _e86 = (*v)[1u];
    let _e88 = (*rot)[1u];
    let _e92 = (*v)[0u];
    let _e94 = (*rot)[1u];
    let _e97 = (*v)[1u];
    let _e99 = (*rot)[0u];
    let _e103 = (*v)[2u];
    return vec3<f32>(((_e81 * _e83) - (_e86 * _e88)), ((_e92 * _e94) + (_e97 * _e99)), _e103);
}

fn quadSize(i_3: ptr<function, i32>, W_1: ptr<function, f32>, c_1: ptr<function, f32>) -> vec2<f32> {
    let _e81 = (*i_3);
    if (_e81 == 0i) {
        let _e83 = (*W_1);
        let _e84 = (*c_1);
        let _e87 = (*c_1);
        return vec2<f32>((_e83 - (2f * _e84)), (1f - (2f * _e87)));
    }
    let _e91 = (*i_3);
    let _e93 = (*i_3);
    if ((_e91 == 1i) || (_e93 == 2i)) {
        let _e96 = (*W_1);
        let _e97 = (*c_1);
        let _e100 = (*c_1);
        return vec2<f32>((_e96 - (2f * _e97)), _e100);
    }
    let _e102 = (*i_3);
    let _e104 = (*i_3);
    if ((_e102 == 3i) || (_e104 == 4i)) {
        let _e107 = (*c_1);
        let _e110 = (*c_1);
        return vec2<f32>((1f - (2f * _e107)), _e110);
    }
    let _e112 = (*c_1);
    return vec2(_e112);
}

fn quadAxes(i_4: ptr<function, i32>) -> vec4<f32> {
    var sg_1: vec2<f32>;
    var param_1: i32;
    var local_2: f32;

    let _e82 = (*i_4);
    param_1 = _e82;
    let _e83 = sideSign((&param_1));
    sg_1 = _e83;
    let _e84 = (*i_4);
    let _e86 = (*i_4);
    let _e89 = (*i_4);
    if (((_e84 == 0i) || (_e86 == 1i)) || (_e89 == 2i)) {
        let _e92 = (*i_4);
        if (_e92 == 0i) {
            local_2 = 1f;
        } else {
            let _e95 = sg_1[1u];
            local_2 = _e95;
        }
        let _e96 = local_2;
        return vec4<f32>(1f, 0f, 0f, _e96);
    }
    let _e98 = (*i_4);
    let _e100 = (*i_4);
    if ((_e98 == 3i) || (_e100 == 4i)) {
        let _e104 = sg_1[0u];
        return vec4<f32>(0f, 1f, _e104, 0f);
    }
    let _e107 = sg_1[0u];
    let _e109 = sg_1[1u];
    return vec4<f32>(_e107, 0f, 0f, _e109);
}

fn quadFrame(i_5: ptr<function, i32>, W_2: ptr<function, f32>, c_2: ptr<function, f32>, wt: ptr<function, vec4<f32>>, tt: ptr<function, vec2<f32>>) -> mat3x3<f32> {
    var sg_2: vec2<f32>;
    var param_2: i32;
    var O: vec3<f32>;
    var param_3: i32;
    var param_4: f32;
    var param_5: f32;
    var U: vec3<f32>;
    var V: vec3<f32>;

    let _e91 = (*i_5);
    param_2 = _e91;
    let _e92 = sideSign((&param_2));
    sg_2 = _e92;
    let _e93 = (*i_5);
    param_3 = _e93;
    let _e94 = (*W_2);
    param_4 = _e94;
    let _e95 = (*c_2);
    param_5 = _e95;
    let _e96 = quadOrigin((&param_3), (&param_4), (&param_5));
    O = vec3<f32>(_e96.x, _e96.y, 0f);
    U = vec3<f32>(1f, 0f, 0f);
    V = vec3<f32>(0f, 1f, 0f);
    let _e100 = (*i_5);
    let _e102 = (*i_5);
    if ((_e100 == 1i) || (_e102 == 2i)) {
        let _e106 = sg_2[1u];
        let _e108 = (*wt)[0u];
        let _e111 = (*wt)[1u];
        V = vec3<f32>(0f, (_e106 * _e108), _e111);
    } else {
        let _e113 = (*i_5);
        let _e115 = (*i_5);
        if ((_e113 == 3i) || (_e115 == 4i)) {
            U = vec3<f32>(0f, 1f, 0f);
            let _e119 = sg_2[0u];
            let _e121 = (*wt)[2u];
            let _e124 = (*wt)[3u];
            V = vec3<f32>((_e119 * _e121), 0f, _e124);
        } else {
            let _e126 = (*i_5);
            if (_e126 >= 5i) {
                let _e129 = sg_2[1u];
                let _e131 = (*wt)[0u];
                let _e134 = (*wt)[1u];
                V = vec3<f32>(0f, (_e129 * _e131), _e134);
                let _e137 = sg_2[0u];
                let _e139 = (*tt)[0u];
                let _e143 = (*tt)[1u];
                let _e145 = sg_2[1u];
                let _e148 = (*wt)[1u];
                let _e151 = (*wt)[0u];
                U = (vec3<f32>((_e137 * _e139), 0f, 0f) + (vec3<f32>(0f, (-(_e145) * _e148), _e151) * _e143));
            }
        }
    }
    let _e155 = U;
    let _e156 = V;
    let _e157 = O;
    return mat3x3<f32>(vec3<f32>(_e155.x, _e155.y, _e155.z), vec3<f32>(_e156.x, _e156.y, _e156.z), vec3<f32>(_e157.x, _e157.y, _e157.z));
}

fn shadeFace(i_6: ptr<function, i32>, hit: ptr<function, vec4<f32>>, W_3: ptr<function, f32>, c_3: ptr<function, f32>, wt_1: ptr<function, vec4<f32>>, tt_1: ptr<function, vec2<f32>>, rot_1: ptr<function, vec2<f32>>, amount: ptr<function, f32>) -> vec4<f32> {
    var F: mat3x3<f32>;
    var param_6: i32;
    var param_7: f32;
    var param_8: f32;
    var param_9: vec4<f32>;
    var param_10: vec2<f32>;
    var ax: vec4<f32>;
    var param_11: i32;
    var len: vec2<f32>;
    var param_12: i32;
    var param_13: f32;
    var param_14: f32;
    var st: vec2<f32>;
    var front: bool;
    var n: vec3<f32>;
    var param_15: vec3<f32>;
    var param_16: vec2<f32>;
    var col: vec4<f32>;
    var param_17: i32;
    var param_18: f32;
    var param_19: f32;
    var param_20: vec2<f32>;
    var lit: f32;
    var up: f32;
    var local_3: f32;
    var ao: vec4<f32>;
    var rim: f32;
    var param_21: i32;

    let _e114 = (*i_6);
    if (_e114 < 0i) {
        return vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e116 = (*i_6);
    param_6 = _e116;
    let _e117 = (*W_3);
    param_7 = _e117;
    let _e118 = (*c_3);
    param_8 = _e118;
    let _e119 = (*wt_1);
    param_9 = _e119;
    let _e120 = (*tt_1);
    param_10 = _e120;
    let _e121 = quadFrame((&param_6), (&param_7), (&param_8), (&param_9), (&param_10));
    F = _e121;
    let _e122 = (*i_6);
    param_11 = _e122;
    let _e123 = quadAxes((&param_11));
    ax = _e123;
    let _e124 = (*i_6);
    param_12 = _e124;
    let _e125 = (*W_3);
    param_13 = _e125;
    let _e126 = (*c_3);
    param_14 = _e126;
    let _e127 = quadSize((&param_12), (&param_13), (&param_14));
    len = _e127;
    let _e128 = (*hit);
    st = _e128.xy;
    let _e131 = (*hit)[3u];
    let _e133 = ax[0u];
    let _e135 = ax[3u];
    let _e138 = ax[1u];
    let _e140 = ax[2u];
    front = ((_e131 * ((_e133 * _e135) - (_e138 * _e140))) < 0f);
    let _e146 = F[0];
    let _e148 = F[1];
    param_15 = cross(_e146, _e148);
    let _e150 = (*rot_1);
    param_16 = _e150;
    let _e151 = rotate((&param_15), (&param_16));
    let _e152 = front;
    let _e156 = ax[0u];
    let _e158 = ax[3u];
    let _e161 = ax[1u];
    let _e163 = ax[2u];
    n = ((_e151 * select(-1f, 1f, _e152)) * ((_e156 * _e158) - (_e161 * _e163)));
    let _e167 = (*i_6);
    param_17 = _e167;
    let _e168 = (*W_3);
    param_18 = _e168;
    let _e169 = (*c_3);
    param_19 = _e169;
    let _e170 = quadOrigin((&param_17), (&param_18), (&param_19));
    let _e172 = st[0u];
    let _e173 = ax;
    let _e178 = st[1u];
    let _e179 = ax;
    let _e183 = (*W_3);
    param_20 = clamp((((_e170 + (_e173.xy * _e172)) + (_e179.zw * _e178)) / vec2<f32>(_e183, 1f)), vec2(0f), vec2(1f));
    let _e189 = getToColor((&param_20));
    col = _e189;
    let _e190 = n;
    lit = min(((0.45f + (0.55f * max(dot(_e190, vec3<f32>(-0.35045f, 0.45058f, 0.82107f)), 0f))) / 0.9015885f), 1f);
    let _e197 = (*i_6);
    if (_e197 == 0i) {
        local_3 = 0f;
    } else {
        let _e201 = F[1][2u];
        local_3 = clamp(_e201, 0f, 1f);
    }
    let _e203 = local_3;
    up = _e203;
    let _e204 = front;
    if _e204 {
        let _e205 = up;
        let _e207 = st[1u];
        let _e209 = len[1u];
        let _e216 = lit;
        lit = (_e216 * (1f - (_e205 * (0.35f + (0.4f * (1f - (_e207 / _e209)))))));
        let _e218 = (*i_6);
        if (_e218 == 0i) {
            let _e221 = st[0u];
            let _e223 = len[0u];
            let _e225 = st[0u];
            let _e228 = st[1u];
            let _e230 = len[1u];
            let _e232 = st[1u];
            let _e236 = (*c_3);
            let _e241 = (*wt_1);
            ao = (exp((-(vec4<f32>(_e221, (_e223 - _e225), _e228, (_e230 - _e232))) / vec4((0.25f * _e236)))) * _e241.wwyy);
            let _e245 = ao[0u];
            let _e247 = ao[1u];
            let _e250 = ao[2u];
            let _e252 = ao[3u];
            let _e257 = lit;
            lit = (_e257 * (1f - (0.45f * max(max(_e245, _e247), max(_e250, _e252)))));
        }
        let _e259 = col;
        let _e262 = uniforms.paper;
        let _e265 = up;
        let _e268 = mix(_e259.xyz, (_e262.xyz * 0.8f), vec3((0.25f * _e265)));
        col[0u] = _e268.x;
        col[1u] = _e268.y;
        col[2u] = _e268.z;
    } else {
        let _e276 = uniforms.paper;
        let _e277 = _e276.xyz;
        let _e280 = uniforms.paper[3u];
        let _e282 = col[3u];
        col = vec4<f32>(_e277.x, _e277.y, _e277.z, (_e280 * _e282));
    }
    let _e288 = up;
    let _e289 = (*i_6);
    param_21 = _e289;
    let _e290 = quadCut((&param_21));
    let _e294 = len[1u];
    let _e296 = st[1u];
    rim = ((_e288 * _e290.w) * (1f - smoothstep(0.006f, 0.014f, (_e294 - _e296))));
    let _e301 = col;
    let _e303 = lit;
    let _e305 = uniforms.shading;
    let _e306 = (*amount);
    let _e311 = uniforms.paper;
    let _e314 = rim;
    let _e315 = (*amount);
    let _e318 = mix((_e301.xyz * mix(1f, _e303, (_e305 * _e306))), (_e311.xyz * 1.05f), vec3((_e314 * _e315)));
    col[0u] = _e318.x;
    col[1u] = _e318.y;
    col[2u] = _e318.z;
    let _e325 = col;
    return _e325;
}

fn wallAngle(u: ptr<function, f32>) -> f32 {
    var k: f32;
    var local_4: f32;

    let _e81 = (*u);
    k = (_e81 / 0.72f);
    let _e83 = (*u);
    if (_e83 < 0.72f) {
        let _e85 = k;
        let _e86 = k;
        local_4 = (1.5707964f * (1f - (_e85 * _e86)));
    } else {
        let _e90 = (*u);
        local_4 = (0.12f * sin(((3.1415927f * (_e90 - 0.72f)) / 0.28f)));
    }
    let _e96 = local_4;
    return _e96;
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var W_4: f32;
    var c_4: f32;
    var D: f32;
    var f: f32;
    var fe: f32;
    var h: f32;
    var y0_: f32;
    var off: vec3<f32>;
    var yaw: f32;
    var rot_2: vec2<f32>;
    var tb: f32;
    var param_22: f32;
    var ts: f32;
    var param_23: f32;
    var wt_2: vec4<f32>;
    var tt_2: vec2<f32>;
    var amount_1: f32;
    var aa: f32;
    var C: vec3<f32>;
    var E: vec3<f32>;
    var dir: vec3<f32>;
    var t1_: f32;
    var t2_: f32;
    var h1_: vec4<f32>;
    var h2_: vec4<f32>;
    var i1_: i32;
    var i2_: i32;
    var i_7: i32;
    var F_1: mat3x3<f32>;
    var param_24: i32;
    var param_25: f32;
    var param_26: f32;
    var param_27: vec4<f32>;
    var param_28: vec2<f32>;
    var U_1: vec3<f32>;
    var param_29: vec3<f32>;
    var param_30: vec2<f32>;
    var V_1: vec3<f32>;
    var param_31: vec3<f32>;
    var param_32: vec2<f32>;
    var n_1: vec3<f32>;
    var den: f32;
    var O_1: vec3<f32>;
    var param_33: vec3<f32>;
    var param_34: vec2<f32>;
    var t: f32;
    var q: vec3<f32>;
    var st_1: vec2<f32>;
    var len_1: vec2<f32>;
    var param_35: i32;
    var param_36: f32;
    var param_37: f32;
    var d: vec4<f32>;
    var fr: vec4<f32>;
    var param_38: i32;
    var e: vec4<f32>;
    var hit_1: vec4<f32>;
    var c1_: vec4<f32>;
    var param_39: i32;
    var param_40: vec4<f32>;
    var param_41: f32;
    var param_42: f32;
    var param_43: vec4<f32>;
    var param_44: vec2<f32>;
    var param_45: vec2<f32>;
    var param_46: f32;
    var c2_: vec4<f32>;
    var param_47: i32;
    var param_48: vec4<f32>;
    var param_49: f32;
    var param_50: f32;
    var param_51: vec4<f32>;
    var param_52: vec2<f32>;
    var param_53: vec2<f32>;
    var param_54: f32;
    var P1_: vec3<f32>;
    var P2_: vec3<f32>;
    var ground: vec4<f32>;
    var param_55: vec2<f32>;
    var G: vec3<f32>;
    var shG: f32;
    var sh1_: f32;
    var sh2_: f32;
    var i_8: i32;
    var F_2: mat3x3<f32>;
    var param_56: i32;
    var param_57: f32;
    var param_58: f32;
    var param_59: vec4<f32>;
    var param_60: vec2<f32>;
    var U_2: vec3<f32>;
    var param_61: vec3<f32>;
    var param_62: vec2<f32>;
    var V_2: vec3<f32>;
    var param_63: vec3<f32>;
    var param_64: vec2<f32>;
    var O_2: vec3<f32>;
    var param_65: vec3<f32>;
    var param_66: vec2<f32>;
    var len_2: vec2<f32>;
    var param_67: i32;
    var param_68: f32;
    var param_69: f32;
    var n_2: vec3<f32>;
    var den_1: f32;
    var k_1: i32;
    var P: vec3<f32>;
    var local_5: vec3<f32>;
    var s: f32;
    var q_1: vec3<f32>;
    var st_2: vec2<f32>;
    var soft: f32;
    var inside: f32;
    var a: f32;
    var sk: f32;
    var phi_1241_: bool;

    let _e195 = uniforms.ratio;
    W_4 = _e195;
    let _e197 = uniforms.depth;
    let _e199 = W_4;
    c_4 = (clamp(_e197, 0.1f, 0.35f) * min(_e199, 1f));
    let _e203 = uniforms.perspective;
    D = (1f / (0.25f + (0.75f * clamp(_e203, 0f, 1f))));
    let _e209 = uniforms.progress;
    f = clamp((_e209 / 0.36f), 0f, 1f);
    let _e212 = f;
    let _e214 = f;
    fe = (1f - ((1f - _e212) * (1f - _e214)));
    let _e218 = f;
    let _e219 = f;
    let _e224 = uniforms.progress;
    h = ((0.22f * (1f - (_e218 * _e219))) + (0.03f * sin((3.1415927f * clamp(((_e224 - 0.36f) / 0.09f), 0f, 1f)))));
    let _e232 = W_4;
    y0_ = ((0.52f + ((0.5f * _e232) * 0.43496552f)) + 0.45022357f);
    let _e237 = y0_;
    let _e238 = fe;
    let _e241 = h;
    off = vec3<f32>(0f, (_e237 * (1f - _e238)), _e241);
    let _e243 = fe;
    let _e246 = fe;
    yaw = ((0.45f * (1f - _e243)) * (1f - _e246));
    let _e249 = yaw;
    let _e251 = yaw;
    rot_2 = vec2<f32>(cos(_e249), sin(_e251));
    let _e255 = uniforms.progress;
    param_22 = clamp(((_e255 - 0.42f) / 0.34f), 0f, 1f);
    let _e259 = wallAngle((&param_22));
    tb = _e259;
    let _e261 = uniforms.progress;
    param_23 = clamp(((_e261 - 0.6f) / 0.4f), 0f, 1f);
    let _e265 = wallAngle((&param_23));
    ts = _e265;
    let _e266 = tb;
    let _e268 = tb;
    let _e270 = ts;
    let _e272 = ts;
    wt_2 = vec4<f32>(cos(_e266), sin(_e268), cos(_e270), sin(_e272));
    let _e275 = tb;
    let _e278 = tb;
    tt_2 = vec2<f32>(cos((0.97f * _e275)), sin((0.97f * _e278)));
    let _e282 = tb;
    let _e283 = ts;
    let _e285 = h;
    amount_1 = clamp((10f * ((_e282 + _e283) + _e285)), 0f, 1f);
    let _e289 = amount_1;
    aa = ((0.0016f * _e289) + 0.0001f);
    let _e292 = W_4;
    C = vec3<f32>((0.5f * _e292), 0.5f, 0f);
    let _e295 = W_4;
    let _e297 = D;
    E = vec3<f32>((0.5f * _e295), 0.5f, _e297);
    let _e300 = (*uv_2)[0u];
    let _e301 = W_4;
    let _e304 = (*uv_2)[1u];
    let _e306 = E;
    dir = (vec3<f32>((_e300 * _e301), _e304, 0f) - _e306);
    t1_ = 10000f;
    t2_ = 10000f;
    h1_ = vec4<f32>(0f, 0f, 0f, 0f);
    h2_ = vec4<f32>(0f, 0f, 0f, 0f);
    i1_ = -1i;
    i2_ = -1i;
    i_7 = 0i;
    loop {
        let _e308 = i_7;
        if (_e308 < 9i) {
            let _e310 = i_7;
            param_24 = _e310;
            let _e311 = W_4;
            param_25 = _e311;
            let _e312 = c_4;
            param_26 = _e312;
            let _e313 = wt_2;
            param_27 = _e313;
            let _e314 = tt_2;
            param_28 = _e314;
            let _e315 = quadFrame((&param_24), (&param_25), (&param_26), (&param_27), (&param_28));
            F_1 = _e315;
            let _e317 = F_1[0];
            param_29 = _e317;
            let _e318 = rot_2;
            param_30 = _e318;
            let _e319 = rotate((&param_29), (&param_30));
            U_1 = _e319;
            let _e321 = F_1[1];
            param_31 = _e321;
            let _e322 = rot_2;
            param_32 = _e322;
            let _e323 = rotate((&param_31), (&param_32));
            V_1 = _e323;
            let _e324 = U_1;
            let _e325 = V_1;
            n_1 = cross(_e324, _e325);
            let _e327 = dir;
            let _e328 = n_1;
            den = dot(_e327, _e328);
            let _e330 = den;
            if (abs(_e330) < 0.000001f) {
                continue;
            }
            let _e333 = C;
            let _e335 = F_1[2];
            let _e336 = C;
            param_33 = (_e335 - _e336);
            let _e338 = rot_2;
            param_34 = _e338;
            let _e339 = rotate((&param_33), (&param_34));
            let _e341 = off;
            O_1 = ((_e333 + _e339) + _e341);
            let _e343 = O_1;
            let _e344 = E;
            let _e346 = n_1;
            let _e348 = den;
            t = (dot((_e343 - _e344), _e346) / _e348);
            let _e350 = t;
            let _e352 = t;
            let _e353 = t2_;
            if ((_e350 <= 0f) || (_e352 >= _e353)) {
                continue;
            }
            let _e356 = E;
            let _e357 = t;
            let _e358 = dir;
            let _e361 = O_1;
            q = ((_e356 + (_e358 * _e357)) - _e361);
            let _e363 = q;
            let _e364 = U_1;
            let _e366 = q;
            let _e367 = V_1;
            st_1 = vec2<f32>(dot(_e363, _e364), dot(_e366, _e367));
            let _e370 = i_7;
            param_35 = _e370;
            let _e371 = W_4;
            param_36 = _e371;
            let _e372 = c_4;
            param_37 = _e372;
            let _e373 = quadSize((&param_35), (&param_36), (&param_37));
            len_1 = _e373;
            let _e375 = st_1[0u];
            let _e377 = len_1[0u];
            let _e379 = st_1[0u];
            let _e382 = st_1[1u];
            let _e384 = len_1[1u];
            let _e386 = st_1[1u];
            d = vec4<f32>(_e375, (_e377 - _e379), _e382, (_e384 - _e386));
            let _e389 = i_7;
            param_38 = _e389;
            let _e390 = quadCut((&param_38));
            fr = _e390;
            let _e391 = d;
            let _e394 = d;
            let _e395 = fr;
            d = mix((_e391 + vec4(0.0001f)), _e394, _e395);
            let _e398 = d[0u];
            let _e400 = d[1u];
            let _e403 = d[2u];
            let _e405 = d[3u];
            let _e408 = aa;
            if (min(min(_e398, _e400), min(_e403, _e405)) <= -(_e408)) {
                continue;
            }
            let _e411 = d;
            let _e412 = aa;
            let _e420 = fr;
            e = mix(vec4<f32>(1f, 1f, 1f, 1f), clamp(((_e411 / vec4(_e412)) + vec4(1f)), vec4(0f), vec4(1f)), _e420);
            let _e422 = st_1;
            let _e424 = e[0u];
            let _e426 = e[1u];
            let _e429 = e[2u];
            let _e432 = e[3u];
            let _e434 = den;
            hit_1 = vec4<f32>(_e422.x, _e422.y, (((_e424 * _e426) * _e429) * _e432), _e434);
            let _e438 = t;
            let _e439 = t1_;
            if (_e438 < _e439) {
                let _e441 = t1_;
                t2_ = _e441;
                let _e442 = h1_;
                h2_ = _e442;
                let _e443 = i1_;
                i2_ = _e443;
                let _e444 = t;
                t1_ = _e444;
                let _e445 = hit_1;
                h1_ = _e445;
                let _e446 = i_7;
                i1_ = _e446;
            } else {
                let _e447 = t;
                t2_ = _e447;
                let _e448 = hit_1;
                h2_ = _e448;
                let _e449 = i_7;
                i2_ = _e449;
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e450 = i_7;
            i_7 = (_e450 + 1i);
        }
    }
    let _e452 = i1_;
    param_39 = _e452;
    let _e453 = h1_;
    param_40 = _e453;
    let _e454 = W_4;
    param_41 = _e454;
    let _e455 = c_4;
    param_42 = _e455;
    let _e456 = wt_2;
    param_43 = _e456;
    let _e457 = tt_2;
    param_44 = _e457;
    let _e458 = rot_2;
    param_45 = _e458;
    let _e459 = amount_1;
    param_46 = _e459;
    let _e460 = shadeFace((&param_39), (&param_40), (&param_41), (&param_42), (&param_43), (&param_44), (&param_45), (&param_46));
    c1_ = _e460;
    let _e461 = i2_;
    param_47 = _e461;
    let _e462 = h2_;
    param_48 = _e462;
    let _e463 = W_4;
    param_49 = _e463;
    let _e464 = c_4;
    param_50 = _e464;
    let _e465 = wt_2;
    param_51 = _e465;
    let _e466 = tt_2;
    param_52 = _e466;
    let _e467 = rot_2;
    param_53 = _e467;
    let _e468 = amount_1;
    param_54 = _e468;
    let _e469 = shadeFace((&param_47), (&param_48), (&param_49), (&param_50), (&param_51), (&param_52), (&param_53), (&param_54));
    c2_ = _e469;
    let _e470 = E;
    let _e471 = t1_;
    let _e472 = dir;
    P1_ = (_e470 + (_e472 * _e471));
    let _e475 = E;
    let _e476 = t2_;
    let _e477 = dir;
    P2_ = (_e475 + (_e477 * _e476));
    let _e480 = (*uv_2);
    param_55 = _e480;
    let _e481 = getFromColor((&param_55));
    ground = _e481;
    let _e482 = E;
    let _e483 = dir;
    G = (_e482 + _e483);
    shG = 0f;
    sh1_ = 0f;
    sh2_ = 0f;
    i_8 = 0i;
    loop {
        let _e485 = i_8;
        if (_e485 < 9i) {
            let _e487 = i_8;
            param_56 = _e487;
            let _e488 = W_4;
            param_57 = _e488;
            let _e489 = c_4;
            param_58 = _e489;
            let _e490 = wt_2;
            param_59 = _e490;
            let _e491 = tt_2;
            param_60 = _e491;
            let _e492 = quadFrame((&param_56), (&param_57), (&param_58), (&param_59), (&param_60));
            F_2 = _e492;
            let _e494 = F_2[0];
            param_61 = _e494;
            let _e495 = rot_2;
            param_62 = _e495;
            let _e496 = rotate((&param_61), (&param_62));
            U_2 = _e496;
            let _e498 = F_2[1];
            param_63 = _e498;
            let _e499 = rot_2;
            param_64 = _e499;
            let _e500 = rotate((&param_63), (&param_64));
            V_2 = _e500;
            let _e501 = C;
            let _e503 = F_2[2];
            let _e504 = C;
            param_65 = (_e503 - _e504);
            let _e506 = rot_2;
            param_66 = _e506;
            let _e507 = rotate((&param_65), (&param_66));
            let _e509 = off;
            O_2 = ((_e501 + _e507) + _e509);
            let _e511 = i_8;
            param_67 = _e511;
            let _e512 = W_4;
            param_68 = _e512;
            let _e513 = c_4;
            param_69 = _e513;
            let _e514 = quadSize((&param_67), (&param_68), (&param_69));
            len_2 = _e514;
            let _e515 = U_2;
            let _e516 = V_2;
            n_2 = cross(_e515, _e516);
            let _e518 = n_2;
            den_1 = dot(vec3<f32>(-0.35045f, 0.45058f, 0.82107f), _e518);
            let _e520 = den_1;
            if (abs(_e520) < 0.000001f) {
                continue;
            }
            k_1 = 0i;
            loop {
                let _e523 = k_1;
                if (_e523 < 3i) {
                    let _e525 = k_1;
                    let _e527 = i1_;
                    let _e529 = ((_e525 == 1i) && (_e527 < 0i));
                    phi_1241_ = _e529;
                    if !(_e529) {
                        let _e531 = k_1;
                        let _e533 = i2_;
                        phi_1241_ = ((_e531 == 2i) && (_e533 < 0i));
                    }
                    let _e537 = phi_1241_;
                    if _e537 {
                        continue;
                    }
                    let _e538 = k_1;
                    if (_e538 == 0i) {
                        let _e540 = G;
                        local_5 = _e540;
                    } else {
                        let _e541 = k_1;
                        let _e543 = P1_;
                        let _e544 = P2_;
                        local_5 = select(_e544, _e543, vec3((_e541 == 1i)));
                    }
                    let _e547 = local_5;
                    P = _e547;
                    let _e548 = O_2;
                    let _e549 = P;
                    let _e551 = n_2;
                    let _e553 = den_1;
                    s = (dot((_e548 - _e549), _e551) / _e553);
                    let _e555 = s;
                    if (_e555 < 0.002f) {
                        continue;
                    }
                    let _e557 = P;
                    let _e558 = s;
                    let _e561 = O_2;
                    q_1 = ((_e557 + (vec3<f32>(-0.35045f, 0.45058f, 0.82107f) * _e558)) - _e561);
                    let _e563 = q_1;
                    let _e564 = U_2;
                    let _e566 = q_1;
                    let _e567 = V_2;
                    st_2 = vec2<f32>(dot(_e563, _e564), dot(_e566, _e567));
                    let _e570 = s;
                    soft = (0.004f + (0.12f * _e570));
                    let _e574 = st_2[0u];
                    let _e576 = len_2[0u];
                    let _e578 = st_2[0u];
                    let _e582 = st_2[1u];
                    let _e584 = len_2[1u];
                    let _e586 = st_2[1u];
                    inside = min(min(_e574, (_e576 - _e578)), min(_e582, (_e584 - _e586)));
                    let _e590 = soft;
                    let _e592 = soft;
                    let _e593 = inside;
                    let _e595 = s;
                    a = (smoothstep(-(_e590), _e592, _e593) / (1f + (1.5f * _e595)));
                    let _e599 = k_1;
                    if (_e599 == 0i) {
                        let _e601 = shG;
                        let _e602 = a;
                        shG = max(_e601, _e602);
                    } else {
                        let _e604 = k_1;
                        if (_e604 == 1i) {
                            let _e606 = sh1_;
                            let _e607 = a;
                            sh1_ = max(_e606, _e607);
                        } else {
                            let _e609 = sh2_;
                            let _e610 = a;
                            sh2_ = max(_e609, _e610);
                        }
                    }
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e612 = k_1;
                    k_1 = (_e612 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e614 = i_8;
            i_8 = (_e614 + 1i);
        }
    }
    let _e617 = uniforms.shading;
    let _e619 = amount_1;
    let _e622 = uniforms.progress;
    sk = (((0.9f * _e617) * _e619) * min((8f * _e622), 1f));
    let _e626 = sk;
    let _e627 = shG;
    let _e630 = ground;
    let _e632 = (_e630.xyz * (1f - (_e626 * _e627)));
    ground[0u] = _e632.x;
    ground[1u] = _e632.y;
    ground[2u] = _e632.z;
    let _e639 = sk;
    let _e640 = sh1_;
    let _e643 = c1_;
    let _e645 = (_e643.xyz * (1f - (_e639 * _e640)));
    c1_[0u] = _e645.x;
    c1_[1u] = _e645.y;
    c1_[2u] = _e645.z;
    let _e652 = sk;
    let _e653 = sh2_;
    let _e656 = c2_;
    let _e658 = (_e656.xyz * (1f - (_e652 * _e653)));
    c2_[0u] = _e658.x;
    c2_[1u] = _e658.y;
    c2_[2u] = _e658.z;
    let _e665 = ground;
    let _e666 = c2_;
    let _e668 = h2_[2u];
    let _e671 = c1_;
    let _e673 = h1_[2u];
    return mix(mix(_e665, _e666, vec4(_e668)), _e671, vec4(_e673));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.depth = params.depth;
    uniforms.perspective = params.perspective;
    uniforms.shading = params.shading;
    uniforms.paper = params.paper;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
