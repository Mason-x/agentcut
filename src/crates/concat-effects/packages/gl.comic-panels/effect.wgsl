// Adapted from gl-transitions@3.7.0 (ComicPanels)
struct Params {
    gutter: f32,
    gutter_color: vec4<f32>,
    border_color: vec4<f32>,
    seed: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    gutter: f32,
    gutterColor: vec4<f32>,
    borderColor: vec4<f32>,
    seed: f32,
}

var<private> uniforms: GlUniforms;


fn lift(t: ptr<function, f32>) -> f32 {
    var u: f32;

    let _e64 = (*t);
    let _e66 = (*t);
    u = (1f - ((1f - _e64) * (1f - _e66)));
    let _e70 = u;
    return sin((3.1415927f * _e70));
}

fn drawPanel(color: ptr<function, vec4<f32>>, img: ptr<function, vec4<f32>>, d: ptr<function, f32>, g: ptr<function, f32>, ink: ptr<function, f32>, fade: ptr<function, f32>) -> vec4<f32> {
    var c: vec4<f32>;

    let _e70 = uniforms.borderColor;
    let _e71 = (*img);
    let _e72 = (*g);
    let _e73 = (*ink);
    let _e76 = (*g);
    let _e77 = (*ink);
    let _e80 = (*d);
    let _e82 = (*fade);
    c = mix(_e70, _e71, vec4(mix(1f, smoothstep(((_e72 + _e73) - 0.0012f), ((_e76 + _e77) + 0.0012f), _e80), _e82)));
    let _e86 = (*color);
    let _e87 = c;
    let _e88 = (*g);
    let _e90 = (*g);
    let _e92 = (*d);
    let _e94 = (*fade);
    return mix(_e86, _e87, vec4(mix(1f, smoothstep((_e88 - 0.0012f), (_e90 + 0.0012f), _e92), _e94)));
}

fn gl_hash(v: ptr<function, vec2<f32>>) -> f32 {
    var v3_: vec3<f32>;

    let _e64 = (*v);
    v3_ = fract((_e64.xyx * 0.1031f));
    let _e68 = v3_;
    let _e69 = v3_;
    let _e74 = v3_;
    v3_ = (_e74 + vec3(dot(_e68, (_e69.yzx + vec3(33.33f)))));
    let _e78 = v3_[0u];
    let _e80 = v3_[1u];
    let _e83 = v3_[2u];
    return fract(((_e78 + _e80) * _e83));
}

fn colDist(r: ptr<function, f32>, j: ptr<function, f32>, n: ptr<function, f32>, p: ptr<function, vec2<f32>>) -> f32 {
    var x: f32;
    var param: vec2<f32>;
    var s: f32;
    var param_1: vec2<f32>;

    let _e70 = (*j);
    if (_e70 < 0.5f) {
        let _e73 = (*p)[0u];
        return _e73;
    }
    let _e74 = (*j);
    let _e75 = (*n);
    if (_e74 > (_e75 - 0.5f)) {
        let _e79 = (*p)[0u];
        let _e81 = uniforms.ratio;
        return (_e79 - _e81);
    }
    let _e83 = (*j);
    let _e84 = (*r);
    let _e86 = (*j);
    let _e90 = uniforms.seed;
    param = vec2<f32>(((_e84 * 3f) + (_e86 * 13f)), ((_e90 * 1.37f) + 2f));
    let _e94 = gl_hash((&param));
    let _e98 = (*n);
    x = ((_e83 + ((_e94 - 0.5f) * 0.45f)) / _e98);
    let _e100 = (*r);
    let _e102 = (*j);
    let _e106 = uniforms.seed;
    param_1 = vec2<f32>(((_e100 * 11f) + (_e102 * 5f)), ((_e106 * 1.37f) + 7f));
    let _e110 = gl_hash((&param_1));
    s = ((_e110 - 0.5f) * 0.5f);
    let _e114 = (*p)[0u];
    let _e116 = uniforms.ratio;
    let _e117 = x;
    let _e118 = s;
    let _e120 = (*p)[1u];
    let _e127 = uniforms.ratio;
    let _e129 = uniforms.ratio;
    let _e131 = s;
    let _e133 = s;
    return ((_e114 - (_e116 * (_e117 + (_e118 * (_e120 - 0.5f))))) / sqrt((1f + (((_e127 * _e129) * _e131) * _e133))));
}

fn rowDist(k: ptr<function, f32>, p_1: ptr<function, vec2<f32>>) -> f32 {
    var y: f32;
    var param_2: vec2<f32>;
    var s_1: f32;
    var param_3: vec2<f32>;

    let _e68 = (*k);
    if (_e68 < 0.5f) {
        let _e71 = (*p_1)[1u];
        return _e71;
    }
    let _e72 = (*k);
    if (_e72 > 2.5f) {
        let _e75 = (*p_1)[1u];
        return (_e75 - 1f);
    }
    let _e77 = (*k);
    let _e78 = (*k);
    let _e82 = uniforms.seed;
    param_2 = vec2<f32>(((_e78 * 5f) + 1f), (_e82 * 1.37f));
    let _e85 = gl_hash((&param_2));
    y = ((_e77 + ((_e85 - 0.5f) * 0.35f)) / 3f);
    let _e90 = (*k);
    let _e94 = uniforms.seed;
    param_3 = vec2<f32>(((_e90 * 9f) + 4f), ((_e94 * 1.37f) + 5f));
    let _e98 = gl_hash((&param_3));
    s_1 = ((_e98 - 0.5f) * 0.24f);
    let _e102 = (*p_1)[1u];
    let _e103 = y;
    let _e105 = s_1;
    let _e107 = (*p_1)[0u];
    let _e109 = uniforms.ratio;
    let _e114 = s_1;
    let _e115 = s_1;
    let _e118 = uniforms.ratio;
    let _e120 = uniforms.ratio;
    return (((_e102 - _e103) - (_e105 * ((_e107 / _e109) - 0.5f))) / sqrt((1f + ((_e114 * _e115) / (_e118 * _e120)))));
}

fn panelDist(r_1: ptr<function, f32>, c_1: ptr<function, f32>, n_1: ptr<function, f32>, p_2: ptr<function, vec2<f32>>) -> f32 {
    var param_4: f32;
    var param_5: vec2<f32>;
    var param_6: f32;
    var param_7: vec2<f32>;
    var param_8: f32;
    var param_9: f32;
    var param_10: f32;
    var param_11: vec2<f32>;
    var param_12: f32;
    var param_13: f32;
    var param_14: f32;
    var param_15: vec2<f32>;

    let _e78 = (*r_1);
    param_4 = _e78;
    let _e79 = (*p_2);
    param_5 = _e79;
    let _e80 = rowDist((&param_4), (&param_5));
    let _e81 = (*r_1);
    param_6 = (_e81 + 1f);
    let _e83 = (*p_2);
    param_7 = _e83;
    let _e84 = rowDist((&param_6), (&param_7));
    let _e87 = (*r_1);
    param_8 = _e87;
    let _e88 = (*c_1);
    param_9 = _e88;
    let _e89 = (*n_1);
    param_10 = _e89;
    let _e90 = (*p_2);
    param_11 = _e90;
    let _e91 = colDist((&param_8), (&param_9), (&param_10), (&param_11));
    let _e92 = (*c_1);
    let _e94 = (*r_1);
    param_12 = _e94;
    param_13 = (_e92 + 1f);
    let _e95 = (*n_1);
    param_14 = _e95;
    let _e96 = (*p_2);
    param_15 = _e96;
    let _e97 = colDist((&param_12), (&param_13), (&param_14), (&param_15));
    return min(min(_e80, -(_e84)), min(_e91, -(_e97)));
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

fn panelImage(p_3: ptr<function, vec2<f32>>, center: ptr<function, vec2<f32>>, t_1: ptr<function, f32>) -> vec4<f32> {
    var k_1: f32;
    var param_16: f32;
    var q: vec2<f32>;
    var uv_2: vec2<f32>;
    var param_17: vec2<f32>;
    var param_18: vec2<f32>;
    var v_1: vec2<f32>;
    var a: f32;
    var i: f32;
    var spike: f32;
    var param_19: vec2<f32>;
    var burst: f32;
    var d_1: f32;
    var w: f32;
    var c_2: vec4<f32>;
    var param_20: vec2<f32>;
    var param_21: vec2<f32>;

    let _e82 = (*t_1);
    param_16 = _e82;
    let _e83 = lift((&param_16));
    k_1 = _e83;
    let _e84 = (*center);
    let _e85 = (*p_3);
    let _e86 = (*center);
    let _e88 = k_1;
    q = (_e84 + ((_e85 - _e86) / vec2((1f + (0.1f * _e88)))));
    let _e95 = q[0u];
    let _e97 = uniforms.ratio;
    let _e100 = q[1u];
    uv_2 = vec2<f32>((_e95 / _e97), (1f - _e100));
    let _e103 = (*t_1);
    if (_e103 <= 0f) {
        let _e105 = uv_2;
        param_17 = _e105;
        let _e106 = getFromColor((&param_17));
        return _e106;
    }
    let _e107 = (*t_1);
    if (_e107 >= 1f) {
        let _e109 = uv_2;
        param_18 = _e109;
        let _e110 = getToColor((&param_18));
        return _e110;
    }
    let _e111 = (*p_3);
    let _e112 = (*center);
    v_1 = (_e111 - _e112);
    let _e115 = v_1[1u];
    let _e117 = v_1[0u];
    let _e124 = (*center)[0u];
    a = ((((atan2(_e115, (_e117 + 0.000001f)) + 3.1415927f) / 6.2831855f) * 11f) + (_e124 * 7f));
    let _e127 = a;
    i = floor(_e127);
    let _e129 = a;
    let _e130 = i;
    let _e136 = i;
    let _e142 = (*center)[1u];
    let _e145 = uniforms.seed;
    param_19 = vec2<f32>((_e136 - (floor((_e136 / 11f)) * 11f)), ((_e142 * 13f) + _e145));
    let _e148 = gl_hash((&param_19));
    spike = ((1f - abs(((2f * (_e129 - _e130)) - 1f))) * (0.5f + (0.5f * _e148)));
    let _e153 = uniforms.ratio;
    let _e157 = (*t_1);
    burst = ((1.5f * max(1f, (_e153 / 1.8f))) * smoothstep(0.06f, 0.42f, _e157));
    let _e160 = v_1;
    let _e162 = burst;
    let _e163 = spike;
    d_1 = (length(_e160) - (_e162 * (0.62f + (0.38f * _e163))));
    w = 0.007f;
    let _e168 = uv_2;
    param_20 = _e168;
    let _e169 = getToColor((&param_20));
    let _e171 = uniforms.borderColor;
    let _e172 = w;
    let _e175 = w;
    let _e178 = d_1;
    c_2 = mix(_e169, _e171, vec4(smoothstep((-(_e172) - 0.0012f), (-(_e175) + 0.0012f), _e178)));
    let _e182 = c_2;
    let _e183 = uv_2;
    param_21 = _e183;
    let _e184 = getFromColor((&param_21));
    let _e185 = d_1;
    return mix(_e182, _e184, vec4(smoothstep(-0.0012f, 0.0012f, _e185)));
}

fn panelCenter(r_2: ptr<function, f32>, c_3: ptr<function, f32>, n_2: ptr<function, f32>) -> vec2<f32> {
    var y0_: f32;
    var param_22: f32;
    var param_23: vec2<f32>;
    var param_24: f32;
    var param_25: vec2<f32>;
    var y1_: f32;
    var param_26: f32;
    var param_27: vec2<f32>;
    var param_28: f32;
    var param_29: vec2<f32>;
    var y_1: f32;
    var x0_: f32;
    var param_30: f32;
    var param_31: f32;
    var param_32: f32;
    var param_33: vec2<f32>;
    var param_34: f32;
    var param_35: f32;
    var param_36: f32;
    var param_37: vec2<f32>;
    var x1_: f32;
    var param_38: f32;
    var param_39: f32;
    var param_40: f32;
    var param_41: vec2<f32>;
    var param_42: f32;
    var param_43: f32;
    var param_44: f32;
    var param_45: vec2<f32>;

    let _e95 = uniforms.ratio;
    let _e98 = (*r_2);
    param_22 = _e98;
    param_23 = vec2<f32>((0.5f * _e95), 0f);
    let _e99 = rowDist((&param_22), (&param_23));
    let _e100 = (*r_2);
    let _e103 = uniforms.ratio;
    param_24 = (_e100 + 1f);
    param_25 = vec2<f32>((0.5f * _e103), 0f);
    let _e106 = rowDist((&param_24), (&param_25));
    y0_ = (_e99 + _e106);
    let _e109 = uniforms.ratio;
    let _e112 = (*r_2);
    param_26 = _e112;
    param_27 = vec2<f32>((0.5f * _e109), 1f);
    let _e113 = rowDist((&param_26), (&param_27));
    let _e114 = (*r_2);
    let _e117 = uniforms.ratio;
    param_28 = (_e114 + 1f);
    param_29 = vec2<f32>((0.5f * _e117), 1f);
    let _e120 = rowDist((&param_28), (&param_29));
    y1_ = (_e113 + _e120);
    let _e122 = y0_;
    let _e123 = y0_;
    let _e124 = y1_;
    y_1 = (_e122 / (_e123 - _e124));
    let _e127 = y_1;
    let _e129 = (*r_2);
    param_30 = _e129;
    let _e130 = (*c_3);
    param_31 = _e130;
    let _e131 = (*n_2);
    param_32 = _e131;
    param_33 = vec2<f32>(0f, _e127);
    let _e132 = colDist((&param_30), (&param_31), (&param_32), (&param_33));
    let _e133 = (*c_3);
    let _e135 = y_1;
    let _e137 = (*r_2);
    param_34 = _e137;
    param_35 = (_e133 + 1f);
    let _e138 = (*n_2);
    param_36 = _e138;
    param_37 = vec2<f32>(0f, _e135);
    let _e139 = colDist((&param_34), (&param_35), (&param_36), (&param_37));
    x0_ = (_e132 + _e139);
    let _e141 = y_1;
    let _e143 = (*r_2);
    param_38 = _e143;
    let _e144 = (*c_3);
    param_39 = _e144;
    let _e145 = (*n_2);
    param_40 = _e145;
    param_41 = vec2<f32>(1f, _e141);
    let _e146 = colDist((&param_38), (&param_39), (&param_40), (&param_41));
    let _e147 = (*c_3);
    let _e149 = y_1;
    let _e151 = (*r_2);
    param_42 = _e151;
    param_43 = (_e147 + 1f);
    let _e152 = (*n_2);
    param_44 = _e152;
    param_45 = vec2<f32>(1f, _e149);
    let _e153 = colDist((&param_42), (&param_43), (&param_44), (&param_45));
    x1_ = (_e146 + _e153);
    let _e155 = x0_;
    let _e156 = x0_;
    let _e157 = x1_;
    let _e160 = y_1;
    return vec2<f32>((_e155 / (_e156 - _e157)), _e160);
}

fn panelTime(k_2: ptr<function, f32>, total: ptr<function, f32>) -> f32 {
    var t0_: f32;

    let _e65 = (*k_2);
    let _e67 = (*total);
    t0_ = (0.05f + ((0.62f * _e65) / max((_e67 - 1f), 1f)));
    let _e73 = uniforms.progress;
    let _e74 = t0_;
    return clamp(((_e73 - _e74) / 0.3f), 0f, 1f);
}

fn cols(r_3: ptr<function, f32>) -> f32 {
    var h: f32;
    var param_46: vec2<f32>;
    var n_3: f32;
    var local: f32;

    let _e67 = (*r_3);
    let _e71 = uniforms.seed;
    param_46 = vec2<f32>(((_e67 * 7f) + 3f), ((_e71 * 1.37f) + 11f));
    let _e75 = gl_hash((&param_46));
    h = _e75;
    let _e76 = h;
    if (_e76 < 0.15f) {
        local = 1f;
    } else {
        let _e78 = h;
        local = select(3f, 2f, (_e78 < 0.6f));
    }
    let _e81 = local;
    n_3 = _e81;
    let _e82 = (*r_3);
    if (_e82 == 1f) {
        let _e84 = n_3;
        n_3 = max(_e84, 2f);
    }
    let _e87 = uniforms.ratio;
    if (_e87 < 0.8f) {
        let _e89 = n_3;
        n_3 = min(_e89, 2f);
    }
    let _e91 = n_3;
    return _e91;
}

fn gl_transition(uv_3: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p_4: vec2<f32>;
    var open: f32;
    var g_1: f32;
    var ink_1: f32;
    var fade_1: f32;
    var n0_: f32;
    var param_47: f32;
    var n1_: f32;
    var param_48: f32;
    var n2_: f32;
    var param_49: f32;
    var total_1: f32;
    var r_4: f32;
    var param_50: f32;
    var param_51: vec2<f32>;
    var local_1: f32;
    var param_52: f32;
    var param_53: vec2<f32>;
    var n_4: f32;
    var local_2: f32;
    var c_4: f32;
    var param_54: f32;
    var param_55: f32;
    var param_56: f32;
    var param_57: vec2<f32>;
    var local_3: f32;
    var param_58: f32;
    var param_59: f32;
    var param_60: f32;
    var param_61: vec2<f32>;
    var first: f32;
    var local_4: f32;
    var local_5: f32;
    var t_2: f32;
    var param_62: f32;
    var param_63: f32;
    var color_1: vec4<f32>;
    var param_64: f32;
    var param_65: f32;
    var param_66: f32;
    var param_67: vec2<f32>;
    var param_68: vec2<f32>;
    var param_69: f32;
    var param_70: f32;
    var param_71: f32;
    var param_72: f32;
    var param_73: vec2<f32>;
    var param_74: vec4<f32>;
    var param_75: vec4<f32>;
    var param_76: f32;
    var param_77: f32;
    var param_78: f32;
    var param_79: f32;
    var spacing: f32;
    var kFirst: f32;
    var i_1: i32;
    var pk: f32;
    var pt: f32;
    var param_80: f32;
    var param_81: f32;
    var pr: f32;
    var local_6: f32;
    var pn: f32;
    var local_7: f32;
    var pc: f32;
    var local_8: f32;
    var local_9: f32;
    var k_3: f32;
    var param_82: f32;
    var center_1: vec2<f32>;
    var param_83: f32;
    var param_84: f32;
    var param_85: f32;
    var s_2: f32;
    var sq: vec2<f32>;
    var sd: f32;
    var param_86: f32;
    var param_87: f32;
    var param_88: f32;
    var param_89: vec2<f32>;
    var q_1: vec2<f32>;
    var param_90: vec2<f32>;
    var param_91: vec2<f32>;
    var param_92: f32;
    var param_93: f32;
    var param_94: f32;
    var param_95: f32;
    var param_96: vec2<f32>;
    var param_97: vec4<f32>;
    var param_98: vec4<f32>;
    var param_99: f32;
    var param_100: f32;
    var param_101: f32;
    var param_102: f32;
    var phi_924_: bool;

    let _e158 = (*uv_3)[0u];
    let _e160 = uniforms.ratio;
    let _e163 = (*uv_3)[1u];
    p_4 = vec2<f32>((_e158 * _e160), (1f - _e163));
    let _e167 = uniforms.progress;
    let _e170 = uniforms.progress;
    open = (smoothstep(0f, 0.14f, _e167) * (1f - smoothstep(0.8f, 1f, _e170)));
    let _e175 = uniforms.gutter;
    let _e177 = open;
    g_1 = ((0.5f * _e175) * _e177);
    let _e179 = open;
    ink_1 = (0.005f * _e179);
    let _e181 = open;
    fade_1 = clamp((_e181 * 6f), 0f, 1f);
    param_47 = 0f;
    let _e184 = cols((&param_47));
    n0_ = _e184;
    param_48 = 1f;
    let _e185 = cols((&param_48));
    n1_ = _e185;
    param_49 = 2f;
    let _e186 = cols((&param_49));
    n2_ = _e186;
    let _e187 = n0_;
    let _e188 = n1_;
    let _e190 = n2_;
    total_1 = ((_e187 + _e188) + _e190);
    param_50 = 1f;
    let _e192 = p_4;
    param_51 = _e192;
    let _e193 = rowDist((&param_50), (&param_51));
    if (_e193 < 0f) {
        local_1 = 0f;
    } else {
        param_52 = 2f;
        let _e195 = p_4;
        param_53 = _e195;
        let _e196 = rowDist((&param_52), (&param_53));
        local_1 = select(2f, 1f, (_e196 < 0f));
    }
    let _e199 = local_1;
    r_4 = _e199;
    let _e200 = r_4;
    if (_e200 == 0f) {
        let _e202 = n0_;
        local_2 = _e202;
    } else {
        let _e203 = r_4;
        let _e205 = n1_;
        let _e206 = n2_;
        local_2 = select(_e206, _e205, (_e203 == 1f));
    }
    let _e208 = local_2;
    n_4 = _e208;
    let _e209 = r_4;
    param_54 = _e209;
    param_55 = 1f;
    let _e210 = n_4;
    param_56 = _e210;
    let _e211 = p_4;
    param_57 = _e211;
    let _e212 = colDist((&param_54), (&param_55), (&param_56), (&param_57));
    if (_e212 < 0f) {
        local_3 = 0f;
    } else {
        let _e214 = r_4;
        param_58 = _e214;
        param_59 = 2f;
        let _e215 = n_4;
        param_60 = _e215;
        let _e216 = p_4;
        param_61 = _e216;
        let _e217 = colDist((&param_58), (&param_59), (&param_60), (&param_61));
        let _e219 = n_4;
        local_3 = select(2f, 1f, ((_e217 < 0f) || (_e219 < 2.5f)));
    }
    let _e223 = local_3;
    c_4 = _e223;
    let _e224 = c_4;
    let _e225 = n_4;
    c_4 = min(_e224, (_e225 - 1f));
    let _e228 = r_4;
    if (_e228 == 0f) {
        local_4 = 0f;
    } else {
        let _e230 = r_4;
        if (_e230 == 1f) {
            let _e232 = n0_;
            local_5 = _e232;
        } else {
            let _e233 = n0_;
            let _e234 = n1_;
            local_5 = (_e233 + _e234);
        }
        let _e236 = local_5;
        local_4 = _e236;
    }
    let _e237 = local_4;
    first = _e237;
    let _e238 = first;
    let _e239 = c_4;
    param_62 = (_e238 + _e239);
    let _e241 = total_1;
    param_63 = _e241;
    let _e242 = panelTime((&param_62), (&param_63));
    t_2 = _e242;
    let _e244 = uniforms.gutterColor;
    color_1 = _e244;
    let _e245 = t_2;
    let _e247 = t_2;
    if ((_e245 <= 0f) || (_e247 >= 1f)) {
        let _e250 = r_4;
        param_64 = _e250;
        let _e251 = c_4;
        param_65 = _e251;
        let _e252 = n_4;
        param_66 = _e252;
        let _e253 = panelCenter((&param_64), (&param_65), (&param_66));
        let _e254 = p_4;
        param_67 = _e254;
        param_68 = _e253;
        let _e255 = t_2;
        param_69 = _e255;
        let _e256 = panelImage((&param_67), (&param_68), (&param_69));
        let _e257 = r_4;
        param_70 = _e257;
        let _e258 = c_4;
        param_71 = _e258;
        let _e259 = n_4;
        param_72 = _e259;
        let _e260 = p_4;
        param_73 = _e260;
        let _e261 = panelDist((&param_70), (&param_71), (&param_72), (&param_73));
        let _e262 = color_1;
        param_74 = _e262;
        param_75 = _e256;
        param_76 = _e261;
        let _e263 = g_1;
        param_77 = _e263;
        let _e264 = ink_1;
        param_78 = _e264;
        let _e265 = fade_1;
        param_79 = _e265;
        let _e266 = drawPanel((&param_74), (&param_75), (&param_76), (&param_77), (&param_78), (&param_79));
        color_1 = _e266;
    }
    let _e267 = total_1;
    spacing = (0.62f / max((_e267 - 1f), 1f));
    let _e272 = uniforms.progress;
    let _e275 = spacing;
    kFirst = (floor(((((_e272 - 0.05f) - 0.3f) / _e275) - 0.01f)) + 1f);
    i_1 = 0i;
    loop {
        let _e280 = i_1;
        if (_e280 < 4i) {
            let _e282 = kFirst;
            let _e283 = i_1;
            pk = (_e282 + f32(_e283));
            let _e286 = pk;
            let _e287 = (_e286 < 0f);
            phi_924_ = _e287;
            if !(_e287) {
                let _e289 = pk;
                let _e290 = total_1;
                phi_924_ = (_e289 > (_e290 - 0.5f));
            }
            let _e294 = phi_924_;
            if _e294 {
                continue;
            }
            let _e295 = pk;
            param_80 = _e295;
            let _e296 = total_1;
            param_81 = _e296;
            let _e297 = panelTime((&param_80), (&param_81));
            pt = _e297;
            let _e298 = pt;
            let _e300 = pt;
            if ((_e298 <= 0f) || (_e300 >= 1f)) {
                continue;
            }
            let _e303 = pk;
            let _e304 = n0_;
            if (_e303 < _e304) {
                local_6 = 0f;
            } else {
                let _e306 = pk;
                let _e307 = n0_;
                let _e308 = n1_;
                local_6 = select(2f, 1f, (_e306 < (_e307 + _e308)));
            }
            let _e312 = local_6;
            pr = _e312;
            let _e313 = pr;
            if (_e313 == 0f) {
                let _e315 = n0_;
                local_7 = _e315;
            } else {
                let _e316 = pr;
                let _e318 = n1_;
                let _e319 = n2_;
                local_7 = select(_e319, _e318, (_e316 == 1f));
            }
            let _e321 = local_7;
            pn = _e321;
            let _e322 = pk;
            let _e323 = pr;
            if (_e323 == 0f) {
                local_8 = 0f;
            } else {
                let _e325 = pr;
                if (_e325 == 1f) {
                    let _e327 = n0_;
                    local_9 = _e327;
                } else {
                    let _e328 = n0_;
                    let _e329 = n1_;
                    local_9 = (_e328 + _e329);
                }
                let _e331 = local_9;
                local_8 = _e331;
            }
            let _e332 = local_8;
            pc = (_e322 - _e332);
            let _e334 = pt;
            param_82 = _e334;
            let _e335 = lift((&param_82));
            k_3 = _e335;
            let _e336 = pr;
            param_83 = _e336;
            let _e337 = pc;
            param_84 = _e337;
            let _e338 = pn;
            param_85 = _e338;
            let _e339 = panelCenter((&param_83), (&param_84), (&param_85));
            center_1 = _e339;
            let _e340 = k_3;
            s_2 = (1f + (0.08f * _e340));
            let _e343 = center_1;
            let _e344 = p_4;
            let _e345 = k_3;
            let _e348 = center_1;
            let _e350 = s_2;
            sq = (_e343 + (((_e344 - (vec2<f32>(0.012f, 0.018f) * _e345)) - _e348) / vec2(_e350)));
            let _e354 = pr;
            param_86 = _e354;
            let _e355 = pc;
            param_87 = _e355;
            let _e356 = pn;
            param_88 = _e356;
            let _e357 = sq;
            param_89 = _e357;
            let _e358 = panelDist((&param_86), (&param_87), (&param_88), (&param_89));
            let _e359 = g_1;
            sd = (_e358 - _e359);
            let _e361 = k_3;
            let _e363 = fade_1;
            let _e365 = sd;
            let _e369 = color_1;
            let _e371 = (_e369.xyz * (1f - (((0.4f * _e361) * _e363) * smoothstep(-0.02f, 0.01f, _e365))));
            color_1[0u] = _e371.x;
            color_1[1u] = _e371.y;
            color_1[2u] = _e371.z;
            let _e378 = center_1;
            let _e379 = p_4;
            let _e380 = center_1;
            let _e382 = s_2;
            q_1 = (_e378 + ((_e379 - _e380) / vec2(_e382)));
            let _e386 = q_1;
            param_90 = _e386;
            let _e387 = center_1;
            param_91 = _e387;
            let _e388 = pt;
            param_92 = _e388;
            let _e389 = panelImage((&param_90), (&param_91), (&param_92));
            let _e390 = pr;
            param_93 = _e390;
            let _e391 = pc;
            param_94 = _e391;
            let _e392 = pn;
            param_95 = _e392;
            let _e393 = q_1;
            param_96 = _e393;
            let _e394 = panelDist((&param_93), (&param_94), (&param_95), (&param_96));
            let _e395 = color_1;
            param_97 = _e395;
            param_98 = _e389;
            param_99 = _e394;
            let _e396 = g_1;
            param_100 = _e396;
            let _e397 = ink_1;
            param_101 = _e397;
            param_102 = 1f;
            let _e398 = drawPanel((&param_97), (&param_98), (&param_99), (&param_100), (&param_101), (&param_102));
            color_1 = _e398;
            continue;
        } else {
            break;
        }
        continuing {
            let _e399 = i_1;
            i_1 = (_e399 + 1i);
        }
    }
    let _e401 = color_1;
    return _e401;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.gutter = params.gutter;
    uniforms.gutterColor = params.gutter_color;
    uniforms.borderColor = params.border_color;
    uniforms.seed = params.seed;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
