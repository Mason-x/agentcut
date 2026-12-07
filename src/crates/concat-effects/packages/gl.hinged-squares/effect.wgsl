// Adapted from gl-transitions@3.7.0 (HingedSquares)
struct Params {
    cells: f32,
    shading: f32,
    zoom: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    cells: i32,
    shading: f32,
    zoom: f32,
}

var<private> uniforms: GlUniforms;


fn rot(v: ptr<function, vec2<f32>>, cs: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e46 = (*cs)[0u];
    let _e48 = (*v)[0u];
    let _e51 = (*cs)[1u];
    let _e53 = (*v)[1u];
    let _e57 = (*cs)[1u];
    let _e60 = (*v)[0u];
    let _e63 = (*cs)[0u];
    let _e65 = (*v)[1u];
    return vec2<f32>(((_e46 * _e48) + (_e51 * _e53)), ((-(_e57) * _e60) + (_e63 * _e65)));
}

fn parity(n: ptr<function, vec2<f32>>) -> f32 {
    let _e45 = (*n)[0u];
    let _e47 = (*n)[1u];
    let _e48 = (_e45 + _e47);
    return select(-1f, 1f, ((_e48 - (floor((_e48 / 2f)) * 2f)) < 0.5f));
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

fn toUV(c: ptr<function, vec2<f32>>, n_1: ptr<function, f32>) -> vec2<f32> {
    var uv_2: vec2<f32>;

    let _e46 = (*c);
    let _e47 = (*n_1);
    let _e49 = uniforms.ratio;
    uv_2 = ((_e46 / (vec2<f32>(_e49, 1f) * _e47)) + vec2(0.5f));
    let _e55 = uv_2;
    let _e57 = (_e55 + vec2(1f));
    let _e58 = vec2(2f);
    return abs(((_e57 - (floor((_e57 / _e58)) * _e58)) - vec2(1f)));
}

fn node(i: ptr<function, f32>) -> vec2<f32> {
    let _e44 = (*i);
    let _e49 = (*i);
    return vec2<f32>((_e44 - (floor((_e44 / 2f)) * 2f)), floor((_e49 * 0.5f)));
}

fn gap(w: ptr<function, vec2<f32>>, g: ptr<function, vec2<f32>>, spacing: ptr<function, f32>, off: ptr<function, vec2<f32>>, cs_1: ptr<function, vec2<f32>>) -> vec3<f32> {
    var best: vec3<f32>;
    var r: f32;
    var i_1: i32;
    var n_2: vec2<f32>;
    var param: f32;
    var v_1: vec2<f32>;
    var h: vec2<f32>;
    var param_1: vec2<f32>;
    var local: vec2<f32>;
    var ri: f32;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<f32>;

    best = vec3<f32>(0f, 0f, 0f);
    r = 100000f;
    i_1 = 0i;
    loop {
        let _e61 = i_1;
        if (_e61 < 4i) {
            let _e63 = (*g);
            let _e64 = i_1;
            param = f32(_e64);
            let _e66 = node((&param));
            n_2 = (_e63 + _e66);
            let _e68 = (*w);
            let _e69 = n_2;
            let _e70 = (*off);
            let _e72 = (*spacing);
            v_1 = (_e68 - ((_e69 + _e70) * _e72));
            let _e75 = n_2;
            param_1 = _e75;
            let _e76 = parity((&param_1));
            if (_e76 > 0f) {
                let _e78 = (*cs_1);
                local = _e78.yx;
            } else {
                let _e80 = (*cs_1);
                local = _e80;
            }
            let _e81 = local;
            h = _e81;
            let _e83 = v_1[0u];
            let _e86 = h[1u];
            let _e89 = v_1[1u];
            let _e92 = h[0u];
            ri = ((abs(_e83) * _e86) + (abs(_e89) * _e92));
            let _e95 = ri;
            let _e96 = r;
            if (_e95 < _e96) {
                let _e98 = ri;
                r = _e98;
                let _e99 = n_2;
                param_2 = _e99;
                let _e100 = parity((&param_2));
                let _e103 = v_1;
                param_3 = _e103;
                param_4 = vec2<f32>(0.7071068f, (_e100 * 0.7071068f));
                let _e104 = rot((&param_3), (&param_4));
                let _e105 = i_1;
                best = vec3<f32>(_e104.x, _e104.y, f32(_e105));
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e110 = i_1;
            i_1 = (_e110 + 1i);
        }
    }
    let _e112 = best;
    return _e112;
}

fn nearest(w_1: ptr<function, vec2<f32>>, g_1: ptr<function, vec2<f32>>, spacing_1: ptr<function, f32>, off_1: ptr<function, vec2<f32>>, cs_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var best_1: vec4<f32>;
    var i_2: i32;
    var n_3: vec2<f32>;
    var param_5: f32;
    var l: vec2<f32>;
    var param_6: vec2<f32>;
    var param_7: vec2<f32>;
    var param_8: vec2<f32>;
    var q: vec2<f32>;
    var d: f32;

    best_1 = vec4<f32>(0f, 0f, 100000f, 0f);
    i_2 = 0i;
    loop {
        let _e58 = i_2;
        if (_e58 < 4i) {
            let _e60 = (*g_1);
            let _e61 = i_2;
            param_5 = f32(_e61);
            let _e63 = node((&param_5));
            n_3 = (_e60 + _e63);
            let _e65 = (*w_1);
            let _e66 = n_3;
            let _e67 = (*off_1);
            let _e69 = (*spacing_1);
            let _e73 = (*cs_2)[0u];
            let _e74 = n_3;
            param_6 = _e74;
            let _e75 = parity((&param_6));
            let _e77 = (*cs_2)[1u];
            param_7 = (_e65 - ((_e66 + _e67) * _e69));
            param_8 = vec2<f32>(_e73, (_e75 * _e77));
            let _e80 = rot((&param_7), (&param_8));
            l = _e80;
            let _e81 = l;
            q = (abs(_e81) - vec2(0.5f));
            let _e85 = q;
            let _e90 = q[0u];
            let _e92 = q[1u];
            d = (length(max(_e85, vec2(0f))) + min(max(_e90, _e92), 0f));
            let _e96 = d;
            let _e98 = best_1[2u];
            if (_e96 < _e98) {
                let _e100 = l;
                let _e101 = d;
                let _e102 = i_2;
                best_1 = vec4<f32>(_e100.x, _e100.y, _e101, f32(_e102));
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e107 = i_2;
            i_2 = (_e107 + 1i);
        }
    }
    let _e109 = best_1;
    return _e109;
}

fn gl_transition(uv_3: ptr<function, vec2<f32>>) -> vec4<f32> {
    var n_4: f32;
    var e: f32;
    var a: f32;
    var th: f32;
    var cs_3: vec2<f32>;
    var spacing_2: f32;
    var scale: f32;
    var w_2: vec2<f32>;
    var first: bool;
    var offF: vec2<f32>;
    var offB: vec2<f32>;
    var gF: vec2<f32>;
    var gB: vec2<f32>;
    var f: vec4<f32>;
    var param_9: vec2<f32>;
    var param_10: vec2<f32>;
    var param_11: f32;
    var param_12: vec2<f32>;
    var param_13: vec2<f32>;
    var b: vec3<f32>;
    var param_14: vec2<f32>;
    var param_15: vec2<f32>;
    var param_16: f32;
    var param_17: vec2<f32>;
    var param_18: vec2<f32>;
    var nf: vec2<f32>;
    var param_19: f32;
    var nb: vec2<f32>;
    var param_20: f32;
    var uvF: vec2<f32>;
    var param_21: vec2<f32>;
    var param_22: f32;
    var uvB: vec2<f32>;
    var param_23: vec2<f32>;
    var param_24: f32;
    var colF: vec4<f32>;
    var local_1: vec4<f32>;
    var param_25: vec2<f32>;
    var param_26: vec2<f32>;
    var colB: vec4<f32>;
    var local_2: vec4<f32>;
    var param_27: vec2<f32>;
    var param_28: vec2<f32>;
    var depth: f32;
    var ws: vec2<f32>;
    var sh: vec4<f32>;
    var param_29: vec2<f32>;
    var param_30: vec2<f32>;
    var param_31: f32;
    var param_32: vec2<f32>;
    var param_33: vec2<f32>;
    var side: vec2<f32>;
    var local_3: vec2<f32>;
    var facing: f32;
    var param_34: vec2<f32>;
    var param_35: vec2<f32>;
    var param_36: vec2<f32>;
    var rim: f32;
    var aa: f32;
    var seal: f32;
    var cover: f32;

    let _e106 = uniforms.cells;
    n_4 = max(f32(_e106), 1f);
    let _e110 = uniforms.progress;
    let _e112 = uniforms.progress;
    let _e115 = uniforms.progress;
    e = ((_e110 * _e112) * (3f - (2f * _e115)));
    let _e119 = e;
    a = (1.5707964f * _e119);
    let _e121 = a;
    let _e122 = a;
    th = min(_e121, (1.5707964f - _e122));
    let _e125 = th;
    let _e127 = th;
    cs_3 = vec2<f32>(cos(_e125), sin(_e127));
    let _e131 = cs_3[0u];
    let _e133 = cs_3[1u];
    spacing_2 = (_e131 + _e133);
    let _e135 = n_4;
    let _e136 = spacing_2;
    let _e138 = uniforms.zoom;
    scale = (_e135 * mix(1f, _e136, clamp(_e138, 0f, 1f)));
    let _e142 = (*uv_3);
    let _e146 = uniforms.ratio;
    let _e149 = scale;
    w_2 = (((_e142 - vec2(0.5f)) * vec2<f32>(_e146, 1f)) * _e149);
    let _e151 = a;
    first = (_e151 < 0.7853982f);
    let _e153 = first;
    offF = select(vec2<f32>(0.5f, 0.5f), vec2<f32>(0f, 0f), vec2(_e153));
    let _e156 = offF;
    offB = (vec2<f32>(0.5f, 0.5f) - _e156);
    let _e158 = w_2;
    let _e159 = spacing_2;
    let _e162 = offF;
    gF = floor(((_e158 / vec2(_e159)) - _e162));
    let _e165 = w_2;
    let _e166 = spacing_2;
    let _e169 = offB;
    gB = floor(((_e165 / vec2(_e166)) - _e169));
    let _e172 = w_2;
    param_9 = _e172;
    let _e173 = gF;
    param_10 = _e173;
    let _e174 = spacing_2;
    param_11 = _e174;
    let _e175 = offF;
    param_12 = _e175;
    let _e176 = cs_3;
    param_13 = _e176;
    let _e177 = nearest((&param_9), (&param_10), (&param_11), (&param_12), (&param_13));
    f = _e177;
    let _e178 = w_2;
    param_14 = _e178;
    let _e179 = gB;
    param_15 = _e179;
    let _e180 = spacing_2;
    param_16 = _e180;
    let _e181 = offB;
    param_17 = _e181;
    let _e182 = cs_3;
    param_18 = _e182;
    let _e183 = gap((&param_14), (&param_15), (&param_16), (&param_17), (&param_18));
    b = _e183;
    let _e184 = gF;
    let _e186 = f[3u];
    param_19 = _e186;
    let _e187 = node((&param_19));
    nf = (_e184 + _e187);
    let _e189 = gB;
    let _e191 = b[2u];
    param_20 = _e191;
    let _e192 = node((&param_20));
    nb = (_e189 + _e192);
    let _e194 = nf;
    let _e195 = offF;
    let _e197 = f;
    param_21 = ((_e194 + _e195) + _e197.xy);
    let _e200 = n_4;
    param_22 = _e200;
    let _e201 = toUV((&param_21), (&param_22));
    uvF = _e201;
    let _e202 = nb;
    let _e203 = offB;
    let _e205 = b;
    param_23 = ((_e202 + _e203) + _e205.xy);
    let _e208 = n_4;
    param_24 = _e208;
    let _e209 = toUV((&param_23), (&param_24));
    uvB = _e209;
    let _e210 = first;
    if _e210 {
        let _e211 = uvF;
        param_25 = _e211;
        let _e212 = getFromColor((&param_25));
        local_1 = _e212;
    } else {
        let _e213 = uvF;
        param_26 = _e213;
        let _e214 = getToColor((&param_26));
        local_1 = _e214;
    }
    let _e215 = local_1;
    colF = _e215;
    let _e216 = first;
    if _e216 {
        let _e217 = uvB;
        param_27 = _e217;
        let _e218 = getToColor((&param_27));
        local_2 = _e218;
    } else {
        let _e219 = uvB;
        param_28 = _e219;
        let _e220 = getFromColor((&param_28));
        local_2 = _e220;
    }
    let _e221 = local_2;
    colB = _e221;
    let _e223 = uniforms.shading;
    let _e225 = th;
    depth = (clamp(_e223, 0f, 1f) * sin((4f * _e225)));
    let _e229 = depth;
    if (_e229 > 0f) {
        let _e231 = w_2;
        let _e232 = depth;
        ws = (_e231 - (vec2<f32>(0.12f, -0.12f) * _e232));
        let _e235 = ws;
        let _e236 = spacing_2;
        let _e239 = offF;
        let _e242 = ws;
        param_29 = _e242;
        param_30 = floor(((_e235 / vec2(_e236)) - _e239));
        let _e243 = spacing_2;
        param_31 = _e243;
        let _e244 = offF;
        param_32 = _e244;
        let _e245 = cs_3;
        param_33 = _e245;
        let _e246 = nearest((&param_29), (&param_30), (&param_31), (&param_32), (&param_33));
        sh = _e246;
        let _e247 = depth;
        let _e250 = sh[2u];
        let _e255 = colB;
        let _e257 = (_e255.xyz * (1f - ((0.75f * _e247) * (1f - smoothstep(-0.12f, 0.25f, _e250)))));
        colB[0u] = _e257.x;
        colB[1u] = _e257.y;
        colB[2u] = _e257.z;
    }
    let _e265 = f[0u];
    let _e268 = f[1u];
    if (abs(_e265) > abs(_e268)) {
        let _e272 = f[0u];
        local_3 = vec2<f32>(sign(_e272), 0f);
    } else {
        let _e276 = f[1u];
        local_3 = vec2<f32>(0f, sign(_e276));
    }
    let _e279 = local_3;
    side = _e279;
    let _e281 = cs_3[0u];
    let _e282 = nf;
    param_34 = _e282;
    let _e283 = parity((&param_34));
    let _e286 = cs_3[1u];
    let _e289 = side;
    param_35 = _e289;
    param_36 = vec2<f32>(_e281, (-(_e283) * _e286));
    let _e290 = rot((&param_35), (&param_36));
    facing = dot(_e290, vec2<f32>(-0.7071f, 0.7071f));
    let _e293 = f[2u];
    rim = smoothstep(-0.07f, -0.01f, _e293);
    let _e295 = depth;
    let _e297 = rim;
    let _e299 = facing;
    let _e302 = colF;
    let _e304 = (_e302.xyz * (1f + (((0.35f * _e295) * _e297) * _e299)));
    colF[0u] = _e304.x;
    colF[1u] = _e304.y;
    colF[2u] = _e304.z;
    let _e311 = scale;
    aa = (0.0012f * _e311);
    let _e313 = aa;
    let _e314 = aa;
    let _e317 = cs_3[1u];
    seal = (_e313 * (1f - smoothstep(0f, (3f * _e314), _e317)));
    let _e321 = aa;
    let _e323 = aa;
    let _e325 = f[2u];
    let _e326 = seal;
    cover = (1f - smoothstep(-(_e321), _e323, (_e325 - _e326)));
    let _e330 = colB;
    let _e331 = colF;
    let _e332 = cover;
    return mix(_e330, _e331, vec4(_e332));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.cells = i32(round(params.cells));
    uniforms.shading = params.shading;
    uniforms.zoom = params.zoom;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
