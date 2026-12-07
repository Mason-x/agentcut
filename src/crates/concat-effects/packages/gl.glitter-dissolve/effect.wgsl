// Adapted from gl-transitions@3.7.0 (GlitterDissolve)
struct Params {
    tiles: f32,
    hexagons: f32,
    sparkle: f32,
    glint: vec4<f32>,
    seed: f32,
    back_color: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    tiles: f32,
    hexagons: i32,
    sparkle: f32,
    glint: vec3<f32>,
    seed: f32,
    backColor: vec4<f32>,
}

var<private> uniforms: GlUniforms;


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

fn mirrored(v: ptr<function, vec2<f32>>) -> vec2<f32> {
    var m: vec2<f32>;

    let _e70 = (*v);
    let _e71 = vec2(2f);
    m = (_e70 - (floor((_e70 / _e71)) * _e71));
    let _e76 = m;
    let _e77 = m;
    let _e80 = m;
    return mix(_e76, (vec2(2f) - _e77), step(vec2(1f), _e80));
}

fn unproject(s: ptr<function, vec2<f32>>, n: ptr<function, vec2<f32>>, f: ptr<function, f32>) -> vec2<f32> {
    var c: f32;
    var along: f32;

    let _e73 = (*f);
    c = abs(cos((3.1415927f * _e73)));
    let _e77 = (*s);
    let _e78 = (*n);
    along = dot(_e77, _e78);
    let _e80 = (*s);
    let _e81 = (*n);
    let _e82 = along;
    let _e83 = c;
    let _e86 = along;
    let _e90 = (*f);
    return ((_e80 + (_e81 * ((_e82 / max(_e83, 0.0001f)) - _e86))) / vec2((1f + (0.3f * sin((3.1415927f * _e90))))));
}

fn hash12(p: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e70 = (*p);
    p3_ = fract((_e70.xyx * 0.1031f));
    let _e74 = p3_;
    let _e75 = p3_;
    let _e80 = p3_;
    p3_ = (_e80 + vec3(dot(_e74, (_e75.yzx + vec3(33.33f)))));
    let _e84 = p3_[0u];
    let _e86 = p3_[1u];
    let _e89 = p3_[2u];
    return fract(((_e84 + _e86) * _e89));
}

fn axisOf(id: ptr<function, vec2<f32>>) -> vec2<f32> {
    var a: f32;
    var param: vec2<f32>;

    let _e71 = (*id);
    param = (_e71 + vec2(41.7f));
    let _e74 = hash12((&param));
    a = (6.2831855f * _e74);
    let _e76 = a;
    let _e78 = a;
    return vec2<f32>(cos(_e76), sin(_e78));
}

fn flipOf(id_1: ptr<function, vec2<f32>>) -> f32 {
    var t: f32;
    var param_1: vec2<f32>;

    let _e72 = uniforms.progress;
    let _e73 = (*id_1);
    param_1 = _e73;
    let _e74 = hash12((&param_1));
    t = clamp(((_e72 - (_e74 * 0.72f)) / 0.28f), 0f, 1f);
    let _e79 = t;
    let _e80 = t;
    let _e82 = t;
    return ((_e79 * _e80) * (3f - (2f * _e82)));
}

fn idOf(center: ptr<function, vec2<f32>>) -> vec2<f32> {
    var grid: vec2<f32>;

    let _e71 = uniforms.hexagons;
    grid = select(vec2<f32>(2f, 2f), vec2<f32>(1.1547005f, 2f), vec2((_e71 != 0i)));
    let _e75 = (*center);
    let _e76 = grid;
    let _e82 = uniforms.seed;
    return ((floor(((_e75 * _e76) + vec2(0.5f))) + (vec2<f32>(13f, 7f) * floor(_e82))) + vec2(3f));
}

fn tileColor(p_1: ptr<function, vec2<f32>>, center_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    var id_2: vec2<f32>;
    var param_2: vec2<f32>;
    var f_1: f32;
    var param_3: vec2<f32>;
    var n_1: vec2<f32>;
    var param_4: vec2<f32>;
    var c_1: f32;
    var z: f32;
    var s0_: vec2<f32>;
    var param_5: vec2<f32>;
    var param_6: vec2<f32>;
    var param_7: f32;
    var suv: vec2<f32>;
    var param_8: vec2<f32>;
    var col: vec4<f32>;
    var local: vec4<f32>;
    var param_9: vec2<f32>;
    var param_10: vec2<f32>;
    var nrm: vec3<f32>;
    var L: vec3<f32>;
    var shade: f32;
    var H: vec3<f32>;
    var spec: f32;
    var light: vec3<f32>;
    var base: vec3<f32>;

    let _e95 = (*center_1);
    param_2 = _e95;
    let _e96 = idOf((&param_2));
    id_2 = _e96;
    let _e97 = id_2;
    param_3 = _e97;
    let _e98 = flipOf((&param_3));
    f_1 = _e98;
    let _e99 = id_2;
    param_4 = _e99;
    let _e100 = axisOf((&param_4));
    n_1 = _e100;
    let _e101 = f_1;
    c_1 = cos((3.1415927f * _e101));
    let _e104 = f_1;
    z = sin((3.1415927f * _e104));
    let _e107 = (*p_1);
    let _e108 = (*center_1);
    param_5 = (_e107 - _e108);
    let _e110 = n_1;
    param_6 = _e110;
    let _e111 = f_1;
    param_7 = _e111;
    let _e112 = unproject((&param_5), (&param_6), (&param_7));
    s0_ = _e112;
    let _e113 = (*center_1);
    let _e114 = s0_;
    let _e118 = uniforms.tiles;
    let _e122 = uniforms.ratio;
    param_8 = (((((_e113 + _e114) - vec2<f32>(0.37f, 0.21f)) / vec2(_e118)) / vec2<f32>(_e122, 1f)) + vec2(0.5f));
    let _e127 = mirrored((&param_8));
    suv = _e127;
    let _e128 = c_1;
    if (_e128 > 0f) {
        let _e130 = suv;
        param_9 = _e130;
        let _e131 = getFromColor((&param_9));
        local = _e131;
    } else {
        let _e132 = suv;
        param_10 = _e132;
        let _e133 = getToColor((&param_10));
        local = _e133;
    }
    let _e134 = local;
    col = _e134;
    let _e135 = n_1;
    let _e136 = z;
    let _e138 = c_1;
    let _e142 = s0_;
    let _e144 = (((_e135 * _e136) * select(1f, -1f, (_e138 < 0f))) + (_e142 * 0.5f));
    let _e145 = c_1;
    nrm = normalize(vec3<f32>(_e144.x, _e144.y, abs(_e145)));
    L = vec3<f32>(-0.26832816f, 0.3577709f, 0.8944272f);
    let _e151 = nrm;
    let _e152 = L;
    let _e155 = L[2u];
    shade = (0.45f + (0.55f * clamp((dot(_e151, _e152) / _e155), 0f, 1.6f)));
    H = vec3<f32>(-0.36681262f, 0.44832653f, 0.8151392f);
    let _e160 = nrm;
    let _e161 = H;
    let _e165 = c_1;
    spec = ((smoothstep(0.94f, 0.995f, dot(_e160, _e161)) * 2f) + (pow((1f - abs(_e165)), 6f) * 0.6f));
    let _e172 = uniforms.glint;
    let _e174 = uniforms.sparkle;
    let _e176 = spec;
    let _e178 = z;
    light = clamp((((_e172 * _e174) * _e176) * _e178), vec3(0f), vec3(1f));
    let _e183 = col;
    let _e185 = shade;
    let _e186 = z;
    base = clamp((_e183.xyz * mix(1f, _e185, _e186)), vec3(0f), vec3(1f));
    let _e192 = base;
    let _e193 = light;
    let _e195 = base;
    let _e196 = light;
    let _e198 = ((_e192 + _e193) - (_e195 * _e196));
    let _e200 = col[3u];
    return vec4<f32>(_e198.x, _e198.y, _e198.z, _e200);
}

fn shape(v_1: ptr<function, vec2<f32>>) -> f32 {
    var local_1: f32;

    let _e70 = (*v_1);
    (*v_1) = abs(_e70);
    let _e73 = uniforms.hexagons;
    if (_e73 != 0i) {
        let _e76 = (*v_1)[1u];
        let _e77 = (*v_1);
        local_1 = max(_e76, dot(_e77, vec2<f32>(0.8660254f, 0.5f)));
    } else {
        let _e81 = (*v_1)[0u];
        let _e83 = (*v_1)[1u];
        local_1 = (_e81 + _e83);
    }
    let _e85 = local_1;
    return _e85;
}

fn coverOf(p_2: ptr<function, vec2<f32>>, center_2: ptr<function, vec2<f32>>) -> f32 {
    var id_3: vec2<f32>;
    var param_11: vec2<f32>;
    var f_2: f32;
    var param_12: vec2<f32>;
    var z_1: f32;
    var onScreen: f32;
    var edge: f32;
    var param_13: vec2<f32>;
    var param_14: vec2<f32>;
    var param_15: vec2<f32>;
    var param_16: f32;
    var param_17: vec2<f32>;

    let _e82 = (*center_2);
    param_11 = _e82;
    let _e83 = idOf((&param_11));
    id_3 = _e83;
    let _e84 = id_3;
    param_12 = _e84;
    let _e85 = flipOf((&param_12));
    f_2 = _e85;
    let _e86 = f_2;
    let _e88 = f_2;
    if ((_e86 <= 0f) || (_e88 >= 1f)) {
        return 0f;
    }
    let _e91 = f_2;
    z_1 = sin((3.1415927f * _e91));
    let _e94 = z_1;
    let _e97 = f_2;
    onScreen = ((1f + (0.3f * _e94)) * max(abs(cos((3.1415927f * _e97))), 0.15f));
    let _e103 = z_1;
    edge = ((0.04f * min(1f, (4f * _e103))) + 0.0001f);
    let _e108 = (*p_2);
    let _e109 = (*center_2);
    let _e111 = id_3;
    param_13 = _e111;
    let _e112 = axisOf((&param_13));
    param_14 = (_e108 - _e109);
    param_15 = _e112;
    let _e113 = f_2;
    param_16 = _e113;
    let _e114 = unproject((&param_14), (&param_15), (&param_16));
    param_17 = _e114;
    let _e115 = shape((&param_17));
    let _e117 = onScreen;
    let _e119 = edge;
    return clamp((((0.5f - _e115) * _e117) / _e119), 0f, 1f);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p_3: vec2<f32>;
    var s_1: vec2<f32>;
    var a_1: vec2<f32>;
    var b: vec2<f32>;
    var home: vec2<f32>;
    var local_2: vec2<f32>;
    var q: vec2<f32>;
    var fHome: f32;
    var param_18: vec2<f32>;
    var param_19: vec2<f32>;
    var under: vec4<f32>;
    var local_3: vec4<f32>;
    var param_20: vec2<f32>;
    var local_4: vec4<f32>;
    var param_21: vec2<f32>;
    var z1_: f32;
    var z2_: f32;
    var cover1_: f32;
    var cover2_: f32;
    var center1_: vec2<f32>;
    var center2_: vec2<f32>;
    var k: i32;
    var fk: f32;
    var off: vec2<f32>;
    var local_5: vec2<f32>;
    var local_6: vec2<f32>;
    var o: vec2<f32>;
    var center_3: vec2<f32>;
    var cover: f32;
    var param_22: vec2<f32>;
    var param_23: vec2<f32>;
    var z_2: f32;
    var param_24: vec2<f32>;
    var param_25: vec2<f32>;
    var c_2: vec4<f32>;
    var param_26: vec2<f32>;
    var param_27: vec2<f32>;
    var param_28: vec2<f32>;
    var param_29: vec2<f32>;

    let _e108 = (*uv_2);
    let _e112 = uniforms.ratio;
    let _e116 = uniforms.tiles;
    p_3 = ((((_e108 - vec2(0.5f)) * vec2<f32>(_e112, 1f)) * _e116) + vec2<f32>(0.37f, 0.21f));
    let _e120 = uniforms.hexagons;
    if (_e120 != 0i) {
        s_1 = vec2<f32>(1.7320508f, 1f);
        let _e122 = p_3;
        let _e123 = s_1;
        let _e128 = s_1;
        a_1 = ((_e122 - (floor((_e122 / _e123)) * _e123)) - (_e128 * 0.5f));
        let _e131 = p_3;
        let _e132 = s_1;
        let _e134 = (_e131 - (_e132 * 0.5f));
        let _e135 = s_1;
        let _e140 = s_1;
        b = ((_e134 - (floor((_e134 / _e135)) * _e135)) - (_e140 * 0.5f));
        let _e143 = a_1;
        let _e144 = a_1;
        let _e146 = b;
        let _e147 = b;
        if (dot(_e143, _e144) < dot(_e146, _e147)) {
            let _e150 = p_3;
            let _e151 = a_1;
            local_2 = (_e150 - _e151);
        } else {
            let _e153 = p_3;
            let _e154 = b;
            local_2 = (_e153 - _e154);
        }
        let _e156 = local_2;
        home = _e156;
    } else {
        let _e158 = p_3[0u];
        let _e160 = p_3[1u];
        let _e163 = p_3[1u];
        let _e165 = p_3[0u];
        q = (floor(vec2<f32>((_e158 + _e160), (_e163 - _e165))) + vec2(0.5f));
        let _e172 = q[0u];
        let _e174 = q[1u];
        let _e177 = q[0u];
        let _e179 = q[1u];
        home = (vec2<f32>((_e172 - _e174), (_e177 + _e179)) * 0.5f);
    }
    let _e183 = home;
    param_18 = _e183;
    let _e184 = idOf((&param_18));
    param_19 = _e184;
    let _e185 = flipOf((&param_19));
    fHome = _e185;
    let _e186 = fHome;
    if (_e186 <= 0f) {
        let _e188 = (*uv_2);
        param_20 = _e188;
        let _e189 = getFromColor((&param_20));
        local_3 = _e189;
    } else {
        let _e190 = fHome;
        if (_e190 >= 1f) {
            let _e192 = (*uv_2);
            param_21 = _e192;
            let _e193 = getToColor((&param_21));
            local_4 = _e193;
        } else {
            let _e195 = uniforms.backColor;
            local_4 = _e195;
        }
        let _e196 = local_4;
        local_3 = _e196;
    }
    let _e197 = local_3;
    under = _e197;
    z1_ = -1f;
    z2_ = -1f;
    cover1_ = 0f;
    cover2_ = 0f;
    let _e198 = home;
    center1_ = _e198;
    let _e199 = home;
    center2_ = _e199;
    k = 0i;
    loop {
        let _e200 = k;
        if (_e200 < 9i) {
            let _e202 = k;
            fk = f32(_e202);
            let _e205 = uniforms.hexagons;
            if (_e205 != 0i) {
                let _e207 = k;
                if (_e207 > 6i) {
                    break;
                }
                let _e209 = k;
                if (_e209 == 0i) {
                    local_5 = vec2<f32>(0f, 0f);
                } else {
                    let _e211 = k;
                    if (_e211 < 3i) {
                        let _e213 = fk;
                        local_6 = vec2<f32>(0f, ((_e213 * 2f) - 3f));
                    } else {
                        let _e217 = fk;
                        let _e224 = fk;
                        local_6 = vec2<f32>((((_e217 - (floor((_e217 / 2f)) * 2f)) * 1.7320508f) - 0.8660254f), select(0.5f, -0.5f, (_e224 < 5f)));
                    }
                    let _e228 = local_6;
                    local_5 = _e228;
                }
                let _e229 = local_5;
                off = _e229;
            } else {
                let _e230 = fk;
                let _e236 = fk;
                o = vec2<f32>(((_e230 - (floor((_e230 / 3f)) * 3f)) - 1f), (floor((_e236 / 3f)) - 1f));
                let _e242 = o[0u];
                let _e244 = o[1u];
                let _e247 = o[0u];
                let _e249 = o[1u];
                off = (vec2<f32>((_e242 - _e244), (_e247 + _e249)) * 0.5f);
            }
            let _e253 = home;
            let _e254 = off;
            center_3 = (_e253 + _e254);
            let _e256 = p_3;
            param_22 = _e256;
            let _e257 = center_3;
            param_23 = _e257;
            let _e258 = coverOf((&param_22), (&param_23));
            cover = _e258;
            let _e259 = cover;
            if (_e259 <= 0f) {
                continue;
            }
            let _e261 = center_3;
            param_24 = _e261;
            let _e262 = idOf((&param_24));
            param_25 = _e262;
            let _e263 = flipOf((&param_25));
            z_2 = sin((3.1415927f * _e263));
            let _e266 = z_2;
            let _e267 = z1_;
            if (_e266 > _e267) {
                let _e269 = z1_;
                z2_ = _e269;
                let _e270 = cover1_;
                cover2_ = _e270;
                let _e271 = center1_;
                center2_ = _e271;
                let _e272 = z_2;
                z1_ = _e272;
                let _e273 = cover;
                cover1_ = _e273;
                let _e274 = center_3;
                center1_ = _e274;
            } else {
                let _e275 = z_2;
                let _e276 = z2_;
                if (_e275 > _e276) {
                    let _e278 = z_2;
                    z2_ = _e278;
                    let _e279 = cover;
                    cover2_ = _e279;
                    let _e280 = center_3;
                    center2_ = _e280;
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e281 = k;
            k = (_e281 + 1i);
        }
    }
    let _e283 = z1_;
    if (_e283 < 0f) {
        let _e285 = under;
        return _e285;
    }
    let _e286 = under;
    c_2 = _e286;
    let _e287 = z2_;
    let _e289 = cover1_;
    if ((_e287 >= 0f) && (_e289 < 1f)) {
        let _e292 = c_2;
        let _e293 = p_3;
        param_26 = _e293;
        let _e294 = center2_;
        param_27 = _e294;
        let _e295 = tileColor((&param_26), (&param_27));
        let _e296 = cover2_;
        c_2 = mix(_e292, _e295, vec4(_e296));
    }
    let _e299 = c_2;
    let _e300 = p_3;
    param_28 = _e300;
    let _e301 = center1_;
    param_29 = _e301;
    let _e302 = tileColor((&param_28), (&param_29));
    let _e303 = cover1_;
    return mix(_e299, _e302, vec4(_e303));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.tiles = params.tiles;
    uniforms.hexagons = select(0i, 1i, params.hexagons >= 0.5);
    uniforms.sparkle = params.sparkle;
    uniforms.glint = params.glint.rgb;
    uniforms.seed = params.seed;
    uniforms.backColor = params.back_color;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
