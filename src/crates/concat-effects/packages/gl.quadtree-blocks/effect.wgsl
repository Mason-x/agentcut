// Adapted from gl-transitions@3.7.0 (QuadtreeBlocks)
struct Params {
    tolerance: f32,
    seams: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    tolerance: f32,
    seams: f32,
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

fn seamLine(P: ptr<function, vec2<f32>>, s: ptr<function, vec2<f32>>) -> f32 {
    var frame: vec2<f32>;
    var lo: vec2<f32>;
    var hi: vec2<f32>;
    var q: vec2<f32>;

    let _e54 = uniforms.ratio;
    frame = vec2<f32>(_e54, 1f);
    let _e56 = (*P);
    let _e57 = (*s);
    let _e60 = (*s);
    lo = (floor((_e56 / _e57)) * _e60);
    let _e62 = lo;
    let _e63 = (*s);
    hi = (_e62 + _e63);
    q = vec2<f32>(1f, 1f);
    let _e66 = lo[0u];
    if (_e66 > 0.0015f) {
        let _e69 = (*P)[0u];
        let _e71 = lo[0u];
        q[0u] = (_e69 - _e71);
    }
    let _e75 = hi[0u];
    let _e77 = frame[0u];
    if (_e75 < (_e77 - 0.0015f)) {
        let _e81 = q[0u];
        let _e83 = hi[0u];
        let _e85 = (*P)[0u];
        q[0u] = min(_e81, (_e83 - _e85));
    }
    let _e90 = lo[1u];
    if (_e90 > 0.0015f) {
        let _e93 = (*P)[1u];
        let _e95 = lo[1u];
        q[1u] = (_e93 - _e95);
    }
    let _e99 = hi[1u];
    let _e101 = frame[1u];
    if (_e99 < (_e101 - 0.0015f)) {
        let _e105 = q[1u];
        let _e107 = hi[1u];
        let _e109 = (*P)[1u];
        q[1u] = min(_e105, (_e107 - _e109));
    }
    let _e114 = q[0u];
    let _e116 = q[1u];
    return (1f - smoothstep(0.001f, 0.004f, min(_e114, _e116)));
}

fn img(P_1: ptr<function, vec2<f32>>, incoming: ptr<function, bool>) -> vec4<f32> {
    var uv_2: vec2<f32>;
    var local: vec4<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;

    let _e54 = (*P_1)[0u];
    let _e56 = uniforms.ratio;
    let _e59 = (*P_1)[1u];
    uv_2 = vec2<f32>((_e54 / _e56), _e59);
    let _e61 = (*incoming);
    if _e61 {
        let _e62 = uv_2;
        param = _e62;
        let _e63 = getToColor((&param));
        local = _e63;
    } else {
        let _e64 = uv_2;
        param_1 = _e64;
        let _e65 = getFromColor((&param_1));
        local = _e65;
    }
    let _e66 = local;
    return _e66;
}

fn tree(P_2: ptr<function, vec2<f32>>, s0_: ptr<function, vec2<f32>>, incoming_1: ptr<function, bool>, thr: ptr<function, f32>, dmax: ptr<function, f32>, seamFade: ptr<function, f32>) -> vec4<f32> {
    var s_1: vec2<f32>;
    var col: vec4<f32>;
    var acc: f32;
    var seam: f32;
    var l: i32;
    var c: vec2<f32>;
    var h: vec2<f32>;
    var a: vec4<f32>;
    var param_2: vec2<f32>;
    var param_3: bool;
    var b: vec4<f32>;
    var param_4: vec2<f32>;
    var param_5: bool;
    var d: vec4<f32>;
    var param_6: vec2<f32>;
    var param_7: bool;
    var e: vec4<f32>;
    var param_8: vec2<f32>;
    var param_9: bool;
    var mean: vec4<f32>;
    var v: vec4<f32>;
    var spread: f32;
    var param_10: vec2<f32>;
    var param_11: vec2<f32>;
    var split: f32;

    let _e78 = (*s0_);
    s_1 = _e78;
    col = vec4<f32>(0f, 0f, 0f, 0f);
    acc = 1f;
    seam = 0f;
    l = 0i;
    loop {
        let _e79 = l;
        if (_e79 < 7i) {
            let _e81 = (*P_2);
            let _e82 = s_1;
            let _e87 = s_1;
            c = ((floor((_e81 / _e82)) + vec2(0.5f)) * _e87);
            let _e89 = s_1;
            h = (_e89 * 0.25f);
            let _e91 = c;
            let _e92 = h;
            param_2 = (_e91 - _e92);
            let _e94 = (*incoming_1);
            param_3 = _e94;
            let _e95 = img((&param_2), (&param_3));
            a = _e95;
            let _e96 = c;
            let _e98 = h[0u];
            let _e100 = h[1u];
            param_4 = (_e96 + vec2<f32>(_e98, -(_e100)));
            let _e104 = (*incoming_1);
            param_5 = _e104;
            let _e105 = img((&param_4), (&param_5));
            b = _e105;
            let _e106 = c;
            let _e108 = h[0u];
            let _e111 = h[1u];
            param_6 = (_e106 + vec2<f32>(-(_e108), _e111));
            let _e114 = (*incoming_1);
            param_7 = _e114;
            let _e115 = img((&param_6), (&param_7));
            d = _e115;
            let _e116 = c;
            let _e117 = h;
            param_8 = (_e116 + _e117);
            let _e119 = (*incoming_1);
            param_9 = _e119;
            let _e120 = img((&param_8), (&param_9));
            e = _e120;
            let _e121 = a;
            let _e122 = b;
            let _e124 = d;
            let _e126 = e;
            mean = ((((_e121 + _e122) + _e124) + _e126) * 0.25f);
            let _e129 = a;
            let _e130 = mean;
            let _e133 = b;
            let _e134 = mean;
            let _e138 = d;
            let _e139 = mean;
            let _e143 = e;
            let _e144 = mean;
            v = (((abs((_e129 - _e130)) + abs((_e133 - _e134))) + abs((_e138 - _e139))) + abs((_e143 - _e144)));
            let _e148 = v;
            spread = dot(_e148, vec4<f32>(0.0625f, 0.0625f, 0.0625f, 0.0625f));
            let _e150 = seam;
            let _e151 = acc;
            let _e153 = s_1[1u];
            let _e156 = (*P_2);
            param_10 = _e156;
            let _e157 = s_1;
            param_11 = _e157;
            let _e158 = seamLine((&param_10), (&param_11));
            seam = max(_e150, ((_e151 * smoothstep(0.008f, 0.04f, _e153)) * _e158));
            let _e161 = (*thr);
            let _e162 = (*thr);
            let _e165 = spread;
            let _e167 = (*dmax);
            let _e168 = l;
            split = (smoothstep(_e161, ((1.35f * _e162) + 0.003f), _e165) * smoothstep(0.2f, 0.8f, (_e167 - f32(_e168))));
            let _e173 = l;
            if (_e173 == 6i) {
                split = 0f;
            }
            let _e175 = acc;
            let _e176 = split;
            let _e179 = mean;
            let _e181 = col;
            col = (_e181 + (_e179 * (_e175 * (1f - _e176))));
            let _e183 = split;
            let _e184 = acc;
            acc = (_e184 * _e183);
            let _e186 = acc;
            if (_e186 <= 0f) {
                break;
            }
            let _e188 = s_1;
            s_1 = (_e188 * 0.5f);
            continue;
        } else {
            break;
        }
        continuing {
            let _e190 = l;
            l = (_e190 + 1i);
        }
    }
    let _e193 = uniforms.seams;
    let _e194 = (*seamFade);
    let _e196 = seam;
    let _e199 = col;
    let _e201 = (_e199.xyz * (1f - ((_e193 * _e194) * _e196)));
    col[0u] = _e201.x;
    col[1u] = _e201.y;
    col[2u] = _e201.z;
    let _e208 = col;
    return _e208;
}

fn gl_transition(uv_3: ptr<function, vec2<f32>>) -> vec4<f32> {
    var P_3: vec2<f32>;
    var u: f32;
    var coarse: f32;
    var thr_1: f32;
    var dmax_1: f32;
    var seamFade_1: f32;
    var s0_1: vec2<f32>;
    var local_1: vec2<f32>;
    var t: f32;
    var cell: vec2<f32>;
    var h_1: f32;
    var flip: f32;
    var col_1: vec4<f32>;
    var param_12: vec2<f32>;
    var param_13: vec2<f32>;
    var param_14: bool;
    var param_15: f32;
    var param_16: f32;
    var param_17: f32;
    var param_18: vec2<f32>;
    var param_19: vec2<f32>;
    var param_20: bool;
    var param_21: f32;
    var param_22: f32;
    var param_23: f32;
    var param_24: vec2<f32>;
    var param_25: vec2<f32>;
    var param_26: bool;
    var param_27: f32;
    var param_28: f32;
    var param_29: f32;
    var param_30: vec2<f32>;
    var param_31: vec2<f32>;
    var param_32: bool;
    var param_33: f32;
    var param_34: f32;
    var param_35: f32;
    var real: vec4<f32>;
    var local_2: vec4<f32>;
    var param_36: vec2<f32>;
    var param_37: vec2<f32>;

    let _e90 = (*uv_3)[0u];
    let _e92 = uniforms.ratio;
    let _e95 = (*uv_3)[1u];
    let _e98 = uniforms.ratio;
    P_3 = clamp(vec2<f32>((_e90 * _e92), _e95), vec2<f32>(0f, 0f), (vec2<f32>(_e98, 1f) - vec2(0.0001f)));
    let _e104 = uniforms.progress;
    u = (1f - abs(((2f * _e104) - 1f)));
    let _e109 = u;
    let _e110 = u;
    let _e111 = u;
    let _e113 = u;
    coarse = mix(_e109, ((_e110 * _e111) * (3f - (2f * _e113))), 0.5f);
    let _e119 = uniforms.tolerance;
    let _e120 = coarse;
    let _e122 = coarse;
    thr_1 = (_e119 * (0.08f + ((4f * _e120) * _e122)));
    let _e126 = coarse;
    dmax_1 = ((7f * (1f - _e126)) + 0.2f);
    let _e130 = u;
    seamFade_1 = smoothstep(0f, 0.25f, _e130);
    let _e133 = uniforms.ratio;
    if (_e133 >= 1f) {
        let _e136 = uniforms.ratio;
        let _e138 = uniforms.ratio;
        local_1 = vec2<f32>((_e136 / floor(((2f * _e138) + 0.5f))), 0.5f);
    } else {
        let _e145 = uniforms.ratio;
        let _e148 = uniforms.ratio;
        local_1 = vec2<f32>((0.5f * _e145), (1f / floor(((2f / _e148) + 0.5f))));
    }
    let _e154 = local_1;
    s0_1 = _e154;
    let _e156 = uniforms.progress;
    t = ((_e156 - 0.4f) / 0.2f);
    let _e159 = P_3;
    let _e160 = s0_1;
    cell = floor((_e159 / _e160));
    let _e164 = cell[1u];
    let _e166 = uniforms.ratio;
    let _e168 = s0_1[0u];
    let _e174 = cell[0u];
    h_1 = fract(((((_e164 * floor(((_e166 / _e168) + 0.5f))) + _e174) * 0.618034f) + 0.31f));
    let _e179 = h_1;
    let _e181 = h_1;
    let _e184 = t;
    flip = smoothstep((0.75f * _e179), ((0.75f * _e181) + 0.25f), _e184);
    let _e186 = flip;
    if (_e186 <= 0f) {
        let _e188 = P_3;
        param_12 = _e188;
        let _e189 = s0_1;
        param_13 = _e189;
        param_14 = false;
        let _e190 = thr_1;
        param_15 = _e190;
        let _e191 = dmax_1;
        param_16 = _e191;
        let _e192 = seamFade_1;
        param_17 = _e192;
        let _e193 = tree((&param_12), (&param_13), (&param_14), (&param_15), (&param_16), (&param_17));
        col_1 = _e193;
    } else {
        let _e194 = flip;
        if (_e194 >= 1f) {
            let _e196 = P_3;
            param_18 = _e196;
            let _e197 = s0_1;
            param_19 = _e197;
            param_20 = true;
            let _e198 = thr_1;
            param_21 = _e198;
            let _e199 = dmax_1;
            param_22 = _e199;
            let _e200 = seamFade_1;
            param_23 = _e200;
            let _e201 = tree((&param_18), (&param_19), (&param_20), (&param_21), (&param_22), (&param_23));
            col_1 = _e201;
        } else {
            let _e202 = P_3;
            param_24 = _e202;
            let _e203 = s0_1;
            param_25 = _e203;
            param_26 = false;
            let _e204 = thr_1;
            param_27 = _e204;
            let _e205 = dmax_1;
            param_28 = _e205;
            let _e206 = seamFade_1;
            param_29 = _e206;
            let _e207 = tree((&param_24), (&param_25), (&param_26), (&param_27), (&param_28), (&param_29));
            let _e208 = P_3;
            param_30 = _e208;
            let _e209 = s0_1;
            param_31 = _e209;
            param_32 = true;
            let _e210 = thr_1;
            param_33 = _e210;
            let _e211 = dmax_1;
            param_34 = _e211;
            let _e212 = seamFade_1;
            param_35 = _e212;
            let _e213 = tree((&param_30), (&param_31), (&param_32), (&param_33), (&param_34), (&param_35));
            let _e214 = flip;
            col_1 = mix(_e207, _e213, vec4(_e214));
        }
    }
    let _e218 = uniforms.progress;
    if (_e218 < 0.5f) {
        let _e220 = (*uv_3);
        param_36 = _e220;
        let _e221 = getFromColor((&param_36));
        local_2 = _e221;
    } else {
        let _e222 = (*uv_3);
        param_37 = _e222;
        let _e223 = getToColor((&param_37));
        local_2 = _e223;
    }
    let _e224 = local_2;
    real = _e224;
    let _e225 = real;
    let _e226 = col_1;
    let _e227 = u;
    return mix(_e225, _e226, vec4(smoothstep(0f, 0.18f, _e227)));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.tolerance = params.tolerance;
    uniforms.seams = params.seams;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
