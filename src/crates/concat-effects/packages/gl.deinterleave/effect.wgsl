// Adapted from gl-transitions@3.7.0 (Deinterleave)
struct Params {
    stages: f32,
    gap: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    stages: i32,
    gap: vec4<f32>,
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

fn unweave(z: ptr<function, f32>, B: ptr<function, f32>, a: ptr<function, f32>, lit: ptr<function, f32>) -> f32 {
    var bo: f32;
    var lz: f32;
    var c: f32;
    var off: f32;
    var io: f32;
    var ko: f32;
    var f: f32;
    var ie: f32;
    var ke: f32;

    let _e47 = (*z);
    let _e48 = (*B);
    let _e51 = (*B);
    bo = (floor((_e47 / _e48)) * _e51);
    let _e53 = (*z);
    let _e54 = bo;
    lz = (_e53 - _e54);
    let _e56 = (*a);
    c = (1f - (0.5f * _e56));
    let _e59 = (*a);
    let _e60 = (*B);
    off = ((_e59 * (_e60 - 1f)) * 0.5f);
    let _e64 = lz;
    let _e65 = off;
    let _e67 = c;
    io = floor(((_e64 - _e65) / _e67));
    let _e70 = io;
    let _e71 = io;
    let _e72 = (_e71 + 1f);
    ko = (_e70 - (_e72 - (floor((_e72 / 2f)) * 2f)));
    let _e78 = lz;
    let _e79 = ko;
    let _e80 = c;
    let _e83 = off;
    f = ((_e78 - (_e79 * _e80)) - _e83);
    let _e85 = ko;
    let _e87 = ko;
    let _e88 = (*B);
    let _e91 = f;
    if (((_e85 >= 1f) && (_e87 < _e88)) && (_e91 < 1f)) {
        let _e94 = bo;
        let _e95 = ko;
        let _e97 = f;
        return ((_e94 + _e95) + _e97);
    }
    let _e99 = lz;
    let _e100 = c;
    ie = floor((_e99 / _e100));
    let _e103 = ie;
    let _e104 = ie;
    ke = (_e103 - (_e104 - (floor((_e104 / 2f)) * 2f)));
    let _e110 = lz;
    let _e111 = ke;
    let _e112 = c;
    f = (_e110 - (_e111 * _e112));
    let _e115 = ke;
    let _e117 = ke;
    let _e118 = (*B);
    let _e121 = f;
    if (((_e115 >= 0f) && (_e117 < _e118)) && (_e121 < 1f)) {
        let _e124 = (*a);
        let _e129 = (*lit);
        (*lit) = (_e129 * (1f - (0.25f * sin((3.1415927f * _e124)))));
        let _e131 = bo;
        let _e132 = ke;
        let _e134 = f;
        return ((_e131 + _e132) + _e134);
    }
    (*lit) = -1f;
    let _e136 = (*z);
    return _e136;
}

fn ease3(x: ptr<function, f32>) -> f32 {
    var y: f32;
    var local: f32;

    let _e37 = (*x);
    (*x) = clamp(_e37, 0f, 1f);
    let _e39 = (*x);
    y = (2f - (2f * _e39));
    let _e42 = (*x);
    if (_e42 < 0.5f) {
        let _e44 = (*x);
        let _e46 = (*x);
        let _e48 = (*x);
        local = (((4f * _e44) * _e46) * _e48);
    } else {
        let _e50 = y;
        let _e52 = y;
        let _e54 = y;
        local = (1f - (((0.5f * _e50) * _e52) * _e54));
    }
    let _e57 = local;
    return _e57;
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var S: f32;
    var copies: f32;
    var i: i32;
    var rows: f32;
    var M: f32;
    var z_1: f32;
    var band: f32;
    var th: f32;
    var param: f32;
    var ca: f32;
    var inc: bool;
    var kp: f32;
    var ys: f32;
    var v: f32;
    var x_1: f32;
    var q: f32;
    var local_1: f32;
    var w: f32;
    var lit_1: f32;
    var B_1: f32;
    var i_1: i32;
    var param_1: f32;
    var param_2: f32;
    var param_3: f32;
    var param_4: f32;
    var param_5: f32;
    var p: vec2<f32>;
    var c_1: vec4<f32>;
    var local_2: vec4<f32>;
    var param_6: vec2<f32>;
    var param_7: vec2<f32>;
    var aa: f32;
    var edge: f32;

    let _e69 = uniforms.stages;
    S = clamp(f32(_e69), 1f, 4f);
    copies = 1f;
    i = 0i;
    loop {
        let _e72 = i;
        if (_e72 < 4i) {
            let _e74 = i;
            let _e76 = S;
            if (f32(_e74) < _e76) {
                let _e78 = copies;
                copies = (_e78 * 2f);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e80 = i;
            i = (_e80 + 1i);
        }
    }
    let _e82 = copies;
    rows = max(6f, (48f / _e82));
    let _e85 = rows;
    let _e86 = copies;
    M = (_e85 * _e86);
    let _e89 = (*uv_2)[1u];
    let _e91 = M;
    z_1 = ((1f - _e89) * _e91);
    let _e93 = z_1;
    let _e94 = rows;
    band = floor((_e93 / _e94));
    let _e98 = uniforms.progress;
    let _e100 = band;
    let _e102 = copies;
    param = (((_e98 - 0.43f) - ((0.07f * _e100) / (_e102 - 1f))) / 0.07f);
    let _e107 = ease3((&param));
    th = (3.1415927f * _e107);
    let _e109 = th;
    ca = cos(_e109);
    let _e111 = ca;
    inc = (_e111 < 0f);
    let _e113 = th;
    let _e115 = ca;
    let _e118 = copies;
    kp = ((sin(_e113) * sign(_e115)) / (2.5f * _e118));
    let _e121 = z_1;
    let _e122 = rows;
    ys = (fract((_e121 / _e122)) - 0.5f);
    let _e126 = ys;
    let _e127 = ca;
    let _e129 = ys;
    let _e130 = kp;
    v = (_e126 / max((abs(_e127) - (_e129 * _e130)), 0.0001f));
    let _e136 = (*uv_2)[0u];
    let _e138 = v;
    let _e139 = kp;
    x_1 = (0.5f + ((_e136 - 0.5f) * (1f + (_e138 * _e139))));
    let _e144 = band;
    let _e146 = v;
    let _e149 = rows;
    z_1 = (((_e144 + 0.5f) + clamp(_e146, -0.5f, 0.4999f)) * _e149);
    let _e151 = inc;
    if _e151 {
        let _e153 = uniforms.progress;
        local_1 = (1f - _e153);
    } else {
        let _e156 = uniforms.progress;
        local_1 = _e156;
    }
    let _e157 = local_1;
    q = clamp((_e157 / 0.43f), 0f, 1f);
    let _e160 = S;
    w = (1f / ((0.6f * (_e160 - 1f)) + 1f));
    lit_1 = 1f;
    let _e165 = rows;
    B_1 = (2f * _e165);
    i_1 = 4i;
    loop {
        let _e167 = i_1;
        if (_e167 >= 1i) {
            let _e169 = i_1;
            let _e171 = S;
            if (f32(_e169) > _e171) {
                continue;
            }
            let _e173 = q;
            let _e174 = w;
            let _e176 = i_1;
            let _e181 = w;
            param_1 = ((_e173 - ((0.6f * _e174) * f32((_e176 - 1i)))) / _e181);
            let _e183 = ease3((&param_1));
            let _e184 = z_1;
            param_2 = _e184;
            let _e185 = B_1;
            param_3 = _e185;
            param_4 = _e183;
            let _e186 = lit_1;
            param_5 = _e186;
            let _e187 = unweave((&param_2), (&param_3), (&param_4), (&param_5));
            let _e188 = param_5;
            lit_1 = _e188;
            z_1 = _e187;
            let _e189 = lit_1;
            if (_e189 < 0f) {
                break;
            }
            let _e191 = B_1;
            B_1 = (_e191 * 2f);
            continue;
        } else {
            break;
        }
        continuing {
            let _e193 = i_1;
            i_1 = (_e193 - 1i);
        }
    }
    let _e195 = x_1;
    let _e196 = z_1;
    let _e197 = M;
    p = vec2<f32>(_e195, (1f - (_e196 / _e197)));
    let _e201 = inc;
    if _e201 {
        let _e202 = p;
        param_6 = _e202;
        let _e203 = getToColor((&param_6));
        local_2 = _e203;
    } else {
        let _e204 = p;
        param_7 = _e204;
        let _e205 = getFromColor((&param_7));
        local_2 = _e205;
    }
    let _e206 = local_2;
    c_1 = _e206;
    let _e207 = lit_1;
    let _e209 = ca;
    let _e214 = c_1;
    let _e216 = (_e214.xyz * (max(_e207, 0f) * (0.55f + (0.45f * abs(_e209)))));
    c_1[0u] = _e216.x;
    c_1[1u] = _e216.y;
    c_1[2u] = _e216.z;
    let _e223 = copies;
    aa = (400f / _e223);
    let _e225 = v;
    let _e228 = aa;
    let _e232 = x_1;
    let _e238 = uniforms.ratio;
    edge = (clamp((((0.5f - abs(_e225)) * _e228) + 1f), 0f, 1f) * clamp(((((0.5f - abs((_e232 - 0.5f))) * 400f) * _e238) + 1f), 0f, 1f));
    let _e244 = uniforms.gap;
    let _e245 = c_1;
    let _e246 = lit_1;
    let _e248 = edge;
    return mix(_e244, _e245, vec4((step(0f, _e246) * _e248)));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.stages = i32(round(params.stages));
    uniforms.gap = params.gap;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
