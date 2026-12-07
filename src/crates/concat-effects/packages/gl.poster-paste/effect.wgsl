// Adapted from gl-transitions@3.7.0 (PosterPaste)
struct Params {
    sheets: f32,
    wrinkles: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    sheets: f32,
    wrinkles: f32,
}

var<private> uniforms: GlUniforms;


fn getToColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn ppFold(p: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e94 = (*p);
    let _e95 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e94 - (floor((_e94 / _e95)) * _e95)))));
}

fn getFromColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn ppLoose(p_1: ptr<function, vec2<f32>>, st: ptr<function, vec4<f32>>, x0_: ptr<function, f32>, x1_: ptr<function, f32>, xl: ptr<function, f32>, xr: ptr<function, f32>, w: ptr<function, f32>, topShift: ptr<function, f32>) -> vec4<f32> {
    var th: f32;
    var c: f32;
    var sinT: f32;
    var cosT: f32;
    var d1_: f32;
    var x: f32;
    var h: f32;
    var d: f32;
    var s: f32;
    var z: f32;
    var y: f32;
    var i: i32;
    var e: f32;
    var wx: f32;
    var cov: f32;

    let _e117 = (*st)[2u];
    th = _e117;
    let _e118 = th;
    c = (_e118 / 0.18f);
    let _e120 = th;
    sinT = sin(_e120);
    let _e122 = th;
    cosT = cos(_e122);
    let _e124 = sinT;
    let _e125 = c;
    d1_ = (_e124 / _e125);
    let _e128 = (*p_1)[0u];
    x = _e128;
    h = 0f;
    d = 0f;
    s = 0f;
    z = 0f;
    let _e130 = (*p_1)[1u];
    y = _e130;
    i = 0i;
    loop {
        let _e131 = i;
        if (_e131 < 3i) {
            let _e133 = x;
            let _e134 = (*x0_);
            let _e136 = (*x1_);
            let _e137 = (*x0_);
            e = clamp(((((_e133 - _e134) / (_e136 - _e137)) * 2f) - 1f), -1f, 1f);
            let _e144 = (*st)[0u];
            let _e146 = (*st)[1u];
            let _e147 = e;
            let _e149 = e;
            h = (_e144 + ((_e146 * _e147) * _e149));
            let _e152 = h;
            let _e153 = y;
            d = (_e152 - _e153);
            let _e155 = th;
            let _e156 = sinT;
            let _e157 = c;
            let _e158 = d;
            let _e159 = d1_;
            let _e166 = c;
            let _e168 = d;
            let _e169 = d1_;
            let _e173 = d;
            s = ((((_e155 - asin(clamp((_e156 - (_e157 * clamp(_e158, 0f, _e159))), -1f, 1f))) / _e166) + max((_e168 - _e169), 0f)) + min(_e173, 0f));
            let _e176 = th;
            let _e177 = c;
            let _e178 = s;
            let _e183 = cosT;
            let _e185 = c;
            z = ((cos((_e176 - (_e177 * clamp(_e178, 0f, 0.18f)))) - _e183) / _e185);
            let _e188 = (*p_1)[0u];
            let _e190 = z;
            x = (0.5f + ((_e188 - 0.5f) * (1f - (1.2f * _e190))));
            let _e196 = (*p_1)[1u];
            let _e198 = z;
            y = (0.5f + ((_e196 - 0.5f) * (1f - (1.2f * _e198))));
            continue;
        } else {
            break;
        }
        continuing {
            let _e203 = i;
            i = (_e203 + 1i);
        }
    }
    let _e205 = h;
    let _e207 = s;
    y = (min(_e205, 1f) - _e207);
    let _e209 = (*w);
    let _e211 = uniforms.ratio;
    wx = (_e209 / _e211);
    let _e213 = d;
    let _e214 = (*topShift);
    let _e217 = (*w);
    let _e219 = (*w);
    let _e220 = y;
    let _e223 = (*w);
    let _e225 = (*w);
    let _e227 = (*st)[3u];
    let _e228 = s;
    let _e232 = wx;
    let _e234 = wx;
    let _e235 = x;
    let _e236 = (*xl);
    let _e240 = wx;
    let _e242 = wx;
    let _e243 = (*xr);
    let _e244 = x;
    cov = ((((smoothstep(-0.0015f, 0.0015f, (_e213 + _e214)) * smoothstep(-(_e217), _e219, _e220)) * smoothstep(-(_e223), _e225, (_e227 - _e228))) * smoothstep(-(_e232), _e234, (_e235 - _e236))) * smoothstep(-(_e240), _e242, (_e243 - _e244)));
    let _e248 = cov;
    let _e249 = x;
    let _e250 = y;
    let _e251 = z;
    return vec4<f32>(_e248, _e249, _e250, _e251);
}

fn ppHash(p_2: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e95 = (*p_2);
    p3_ = fract((_e95.xyx * 0.1031f));
    let _e99 = p3_;
    let _e100 = p3_;
    let _e105 = p3_;
    p3_ = (_e105 + vec3(dot(_e99, (_e100.yzx + vec3(33.33f)))));
    let _e109 = p3_[0u];
    let _e111 = p3_[1u];
    let _e114 = p3_[2u];
    return fract(((_e109 + _e111) * _e114));
}

fn ppNoise(p_3: ptr<function, vec2<f32>>) -> f32 {
    var i_1: vec2<f32>;
    var f: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;

    let _e100 = (*p_3);
    i_1 = floor(_e100);
    let _e102 = (*p_3);
    f = fract(_e102);
    let _e104 = f;
    let _e105 = f;
    let _e107 = f;
    f = ((_e104 * _e105) * (vec2(3f) - (_e107 * 2f)));
    let _e112 = i_1;
    param = _e112;
    let _e113 = ppHash((&param));
    let _e114 = i_1;
    param_1 = (_e114 + vec2<f32>(1f, 0f));
    let _e116 = ppHash((&param_1));
    let _e118 = f[0u];
    let _e120 = i_1;
    param_2 = (_e120 + vec2<f32>(0f, 1f));
    let _e122 = ppHash((&param_2));
    let _e123 = i_1;
    param_3 = (_e123 + vec2<f32>(1f, 1f));
    let _e125 = ppHash((&param_3));
    let _e127 = f[0u];
    let _e130 = f[1u];
    return mix(mix(_e113, _e116, _e118), mix(_e122, _e125, _e127), _e130);
}

fn ppWrinkle(q: ptr<function, vec2<f32>>, k: ptr<function, f32>) -> f32 {
    var a: f32;
    var param_4: vec2<f32>;
    var b: f32;
    var param_5: vec2<f32>;

    let _e99 = (*q);
    let _e101 = (*k);
    let _e103 = (*k);
    param_4 = ((_e99 * vec2<f32>(12f, 2.5f)) + vec2<f32>((_e101 * 13.1f), (_e103 * 5.7f)));
    let _e107 = ppNoise((&param_4));
    a = (1f - abs(((2f * _e107) - 1f)));
    let _e112 = (*q);
    let _e114 = (*k);
    param_5 = ((_e112 * vec2<f32>(22f, 6f)) + vec2<f32>(((_e114 * 7.3f) + 4f), 2f));
    let _e119 = ppNoise((&param_5));
    b = _e119;
    let _e120 = a;
    let _e122 = a;
    let _e124 = b;
    return (((0.004f * _e120) * _e122) + (0.0015f * _e124));
}

fn ppRelief(q_1: ptr<function, vec2<f32>>, k_1: ptr<function, f32>, fresh: ptr<function, f32>, st_1: ptr<function, vec4<f32>>, x0_1: ptr<function, f32>, x1_1: ptr<function, f32>) -> vec2<f32> {
    var h0_: f32;
    var param_6: vec2<f32>;
    var param_7: f32;
    var g: vec2<f32>;
    var param_8: vec2<f32>;
    var param_9: f32;
    var param_10: vec2<f32>;
    var param_11: f32;
    var j: i32;
    var fj: f32;
    var h_1: vec4<f32>;
    var param_12: vec2<f32>;
    var param_13: vec2<f32>;
    var param_14: vec2<f32>;
    var param_15: vec2<f32>;
    var c_1: vec2<f32>;
    var e_1: f32;
    var past: f32;
    var swell: f32;
    var r: f32;
    var v: vec2<f32>;
    var u: f32;

    let _e121 = (*q_1);
    param_6 = _e121;
    let _e122 = (*k_1);
    param_7 = _e122;
    let _e123 = ppWrinkle((&param_6), (&param_7));
    h0_ = _e123;
    let _e124 = (*q_1);
    param_8 = (_e124 + vec2<f32>(0.002f, 0f));
    let _e126 = (*k_1);
    param_9 = _e126;
    let _e127 = ppWrinkle((&param_8), (&param_9));
    let _e128 = h0_;
    let _e130 = (*q_1);
    param_10 = (_e130 + vec2<f32>(0f, 0.002f));
    let _e132 = (*k_1);
    param_11 = _e132;
    let _e133 = ppWrinkle((&param_10), (&param_11));
    let _e134 = h0_;
    let _e137 = (*fresh);
    g = (vec2<f32>((_e127 - _e128), (_e133 - _e134)) * (_e137 / 0.002f));
    j = 0i;
    loop {
        let _e140 = j;
        if (_e140 < 3i) {
            let _e142 = j;
            fj = f32(_e142);
            let _e144 = (*k_1);
            let _e145 = fj;
            param_12 = vec2<f32>(_e144, _e145);
            let _e147 = ppHash((&param_12));
            let _e148 = fj;
            let _e149 = (*k_1);
            param_13 = vec2<f32>(_e148, (_e149 + 11f));
            let _e152 = ppHash((&param_13));
            let _e153 = (*k_1);
            let _e155 = fj;
            param_14 = vec2<f32>((_e153 + 5f), (_e155 + 3f));
            let _e158 = ppHash((&param_14));
            let _e159 = fj;
            let _e161 = (*k_1);
            param_15 = vec2<f32>((_e159 + 7f), (_e161 + 2f));
            let _e164 = ppHash((&param_15));
            h_1 = vec4<f32>(_e147, _e152, _e158, _e164);
            let _e166 = (*x0_1);
            let _e167 = (*x1_1);
            let _e169 = h_1[2u];
            let _e174 = uniforms.ratio;
            let _e177 = h_1[3u];
            c_1 = vec2<f32>((mix(_e166, _e167, (0.2f + (0.6f * _e169))) * _e174), (0.12f + (0.76f * _e177)));
            let _e182 = h_1[2u];
            e_1 = (0.6f * ((2f * _e182) - 1f));
            let _e187 = c_1[1u];
            let _e189 = (*st_1)[0u];
            let _e192 = (*st_1)[1u];
            let _e193 = e_1;
            let _e195 = e_1;
            past = ((_e187 - _e189) - ((_e192 * _e193) * _e195));
            let _e198 = past;
            let _e200 = past;
            swell = (smoothstep(0f, 0.08f, _e198) * (1f - smoothstep(0.1f, 0.55f, _e200)));
            let _e205 = h_1[0u];
            let _e208 = swell;
            r = ((0.03f + (0.03f * _e205)) * (0.55f + (0.45f * _e208)));
            let _e212 = (*q_1);
            let _e213 = c_1;
            v = (_e212 - _e213);
            let _e215 = v;
            let _e216 = v;
            let _e218 = r;
            let _e219 = r;
            u = max((1f - (dot(_e215, _e216) / (_e218 * _e219))), 0f);
            let _e224 = v;
            let _e225 = r;
            let _e228 = u;
            let _e230 = swell;
            let _e233 = h_1[1u];
            let _e234 = fj;
            let _e239 = g;
            g = (_e239 - ((((_e224 * (0.48f / _e225)) * _e228) * _e230) * step(0.5f, (_e233 + (0.25f * _e234)))));
            continue;
        } else {
            break;
        }
        continuing {
            let _e241 = j;
            j = (_e241 + 1i);
        }
    }
    let _e243 = g;
    return _e243;
}

fn ppSheet(k_2: ptr<function, f32>, n: ptr<function, f32>) -> vec4<f32> {
    var dur: f32;
    var t: f32;
    var a_1: f32;
    var b_1: f32;
    var f_1: f32;
    var local: f32;
    var front: f32;
    var theta: f32;

    let _e103 = (*n);
    dur = (0.86f / (1f + ((_e103 - 1f) * 0.45f)));
    let _e109 = uniforms.progress;
    let _e110 = (*k_2);
    let _e112 = dur;
    let _e115 = dur;
    t = ((_e109 - ((_e110 * 0.45f) * _e112)) / _e115);
    let _e117 = t;
    a_1 = clamp((_e117 / 0.22f), 0f, 1f);
    let _e120 = a_1;
    let _e121 = a_1;
    let _e123 = a_1;
    a_1 = ((_e120 * _e121) * (3f - (2f * _e123)));
    let _e127 = t;
    b_1 = max(((_e127 - 0.22f) / 0.78f), 0f);
    let _e131 = b_1;
    if (_e131 < 0.2f) {
        let _e133 = b_1;
        let _e134 = b_1;
        local = ((_e133 * _e134) * 2.5f);
    } else {
        let _e137 = b_1;
        local = (_e137 - 0.1f);
    }
    let _e139 = local;
    f_1 = _e139;
    let _e140 = f_1;
    front = (1.003f - ((_e140 * 1.12f) / 0.9f));
    let _e144 = a_1;
    let _e146 = b_1;
    let _e150 = b_1;
    let _e154 = b_1;
    theta = ((mix(1.35f, 0.6f, _e144) - (0.15f * smoothstep(0f, 0.4f, _e146))) + ((0.1f * sin((_e150 * 10f))) * (1f - smoothstep(0f, 0.6f, _e154))));
    let _e159 = front;
    let _e160 = a_1;
    let _e162 = theta;
    let _e163 = a_1;
    return vec4<f32>(_e159, (0.035f * _e160), _e162, (0.34f * _e163));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var n_1: f32;
    var creases: f32;
    var wet: f32;
    var relief: f32;
    var aax: f32;
    var cover: f32;
    var lit: f32;
    var wall: f32;
    var tuv: vec2<f32>;
    var i_2: i32;
    var k_3: f32;
    var x0_2: f32;
    var x1_2: f32;
    var xl_1: f32;
    var local_1: f32;
    var xr_1: f32;
    var st_2: vec4<f32>;
    var param_16: f32;
    var param_17: f32;
    var e_2: f32;
    var past_1: f32;
    var inY: f32;
    var cov_1: f32;
    var edge: f32;
    var seam: f32;
    var fresh_1: f32;
    var g_1: vec2<f32>;
    var local_2: vec2<f32>;
    var param_18: vec2<f32>;
    var param_19: f32;
    var param_20: f32;
    var param_21: vec4<f32>;
    var param_22: f32;
    var param_23: f32;
    var shade: f32;
    var overlap: f32;
    var rim: f32;
    var i_3: i32;
    var k_4: f32;
    var st_3: vec4<f32>;
    var param_24: f32;
    var param_25: f32;
    var x0_3: f32;
    var x1_3: f32;
    var xl_2: f32;
    var local_3: f32;
    var xr_2: f32;
    var topShift_1: f32;
    var zMax: f32;
    var sh: vec4<f32>;
    var param_26: vec2<f32>;
    var param_27: vec4<f32>;
    var param_28: f32;
    var param_29: f32;
    var param_30: f32;
    var param_31: f32;
    var param_32: f32;
    var param_33: f32;
    var shadow: f32;
    var l: vec4<f32>;
    var param_34: vec2<f32>;
    var param_35: vec4<f32>;
    var param_36: f32;
    var param_37: f32;
    var param_38: f32;
    var param_39: f32;
    var param_40: f32;
    var param_41: f32;
    var th_1: f32;
    var g_2: vec2<f32>;
    var local_4: vec2<f32>;
    var param_42: vec2<f32>;
    var param_43: f32;
    var param_44: f32;
    var param_45: vec4<f32>;
    var param_46: f32;
    var param_47: f32;
    var e_3: f32;
    var s_1: f32;
    var fold: f32;
    var curl: f32;
    var shade_1: f32;
    var a_2: vec4<f32>;
    var param_48: vec2<f32>;
    var b_2: vec4<f32>;
    var param_49: vec2<f32>;
    var param_50: vec2<f32>;
    var phi_982_: bool;

    let _e182 = uniforms.sheets;
    n_1 = floor((clamp(_e182, 2f, 8f) + 0.5f));
    let _e187 = uniforms.wrinkles;
    creases = clamp(_e187, 0f, 1f);
    let _e190 = uniforms.progress;
    wet = (1f - smoothstep(0.86f, 1f, _e190));
    let _e193 = creases;
    let _e194 = wet;
    relief = (_e193 * _e194);
    let _e197 = uniforms.ratio;
    aax = (0.0015f / _e197);
    cover = 0f;
    lit = 0f;
    wall = 1f;
    let _e199 = (*uv_2);
    tuv = _e199;
    i_2 = 0i;
    loop {
        let _e200 = i_2;
        if (_e200 < 8i) {
            let _e202 = i_2;
            k_3 = f32(_e202);
            let _e204 = k_3;
            let _e205 = n_1;
            if (_e204 >= _e205) {
                break;
            }
            let _e207 = k_3;
            let _e208 = n_1;
            x0_2 = (_e207 / _e208);
            let _e210 = k_3;
            let _e212 = n_1;
            x1_2 = ((_e210 + 1f) / _e212);
            let _e214 = k_3;
            if (_e214 < 0.5f) {
                local_1 = -1f;
            } else {
                let _e216 = x0_2;
                local_1 = (_e216 - 0.006f);
            }
            let _e218 = local_1;
            xl_1 = _e218;
            let _e219 = k_3;
            let _e220 = n_1;
            let _e223 = x1_2;
            xr_1 = select(_e223, 2f, (_e219 > (_e220 - 1.5f)));
            let _e225 = k_3;
            param_16 = _e225;
            let _e226 = n_1;
            param_17 = _e226;
            let _e227 = ppSheet((&param_16), (&param_17));
            st_2 = _e227;
            let _e229 = (*uv_2)[0u];
            let _e230 = x0_2;
            let _e232 = x1_2;
            let _e233 = x0_2;
            e_2 = clamp(((((_e229 - _e230) / (_e232 - _e233)) * 2f) - 1f), -1f, 1f);
            let _e240 = (*uv_2)[1u];
            let _e242 = st_2[0u];
            let _e245 = st_2[1u];
            let _e246 = e_2;
            let _e248 = e_2;
            past_1 = ((_e240 - _e242) - ((_e245 * _e246) * _e248));
            let _e251 = past_1;
            inY = smoothstep(-0.0015f, 0.0015f, _e251);
            let _e253 = inY;
            let _e254 = aax;
            let _e256 = aax;
            let _e258 = (*uv_2)[0u];
            let _e259 = xl_1;
            let _e263 = aax;
            let _e265 = aax;
            let _e266 = xr_1;
            let _e268 = (*uv_2)[0u];
            cov_1 = ((_e253 * smoothstep(-(_e254), _e256, (_e258 - _e259))) * smoothstep(-(_e263), _e265, (_e266 - _e268)));
            let _e273 = (*uv_2)[0u];
            let _e274 = xl_1;
            let _e277 = uniforms.ratio;
            edge = ((_e273 - _e274) * _e277);
            let _e279 = wet;
            let _e281 = k_3;
            let _e284 = inY;
            let _e286 = edge;
            let _e291 = edge;
            seam = (((((0.3f * _e279) * step(0.5f, _e281)) * _e284) * (1f - smoothstep(0f, 0.005f, -(_e286)))) * step(_e291, 0f));
            let _e294 = seam;
            let _e296 = lit;
            lit = (_e296 * (1f - _e294));
            let _e298 = seam;
            let _e300 = wall;
            wall = (_e300 * (1f - _e298));
            let _e302 = cov_1;
            if (_e302 <= 0f) {
                continue;
            }
            let _e304 = past_1;
            fresh_1 = (1f - smoothstep(0f, 0.6f, _e304));
            let _e307 = relief;
            if (_e307 > 0f) {
                let _e310 = (*uv_2)[0u];
                let _e312 = uniforms.ratio;
                let _e315 = (*uv_2)[1u];
                param_18 = vec2<f32>((_e310 * _e312), _e315);
                let _e317 = k_3;
                param_19 = _e317;
                let _e318 = fresh_1;
                param_20 = _e318;
                let _e319 = st_2;
                param_21 = _e319;
                let _e320 = x0_2;
                param_22 = _e320;
                let _e321 = x1_2;
                param_23 = _e321;
                let _e322 = ppRelief((&param_18), (&param_19), (&param_20), (&param_21), (&param_22), (&param_23));
                let _e323 = relief;
                local_2 = (_e322 * _e323);
            } else {
                local_2 = vec2<f32>(0f, 0f);
            }
            let _e325 = local_2;
            g_1 = _e325;
            let _e326 = g_1;
            shade = (1f - ((2.5f * dot(_e326, vec2<f32>(-0.25f, 0.5f))) / 0.83f));
            let _e331 = fresh_1;
            let _e333 = wet;
            let _e336 = past_1;
            let _e340 = wet;
            let _e344 = shade;
            shade = (_e344 * ((1f - ((0.08f * _e331) * _e333)) * (1f + ((0.06f * (1f - smoothstep(0f, 0.2f, _e336))) * _e340))));
            let _e347 = uniforms.ratio;
            let _e350 = uniforms.ratio;
            let _e353 = edge;
            overlap = (0.07f * (1f - smoothstep((0.006f * _e347), ((0.006f * _e350) + 0.002f), _e353)));
            let _e357 = edge;
            rim = (0.12f * (1f - smoothstep(0f, 0.0025f, _e357)));
            let _e361 = overlap;
            let _e362 = rim;
            let _e364 = wet;
            let _e366 = k_3;
            let _e370 = shade;
            shade = (_e370 * (1f - (((_e361 - _e362) * _e364) * step(0.5f, _e366))));
            let _e372 = tuv;
            let _e373 = (*uv_2);
            let _e374 = g_1;
            let _e377 = cov_1;
            tuv = mix(_e372, (_e373 - (_e374 * 0.004f)), vec2(_e377));
            let _e380 = lit;
            let _e381 = cov_1;
            let _e384 = shade;
            let _e385 = cov_1;
            lit = ((_e380 * (1f - _e381)) + (_e384 * _e385));
            let _e388 = cover;
            let _e389 = cov_1;
            let _e392 = cov_1;
            cover = ((_e388 * (1f - _e389)) + _e392);
            continue;
        } else {
            break;
        }
        continuing {
            let _e394 = i_2;
            i_2 = (_e394 + 1i);
        }
    }
    i_3 = 0i;
    loop {
        let _e396 = i_3;
        if (_e396 < 8i) {
            let _e398 = i_3;
            k_4 = f32(_e398);
            let _e400 = k_4;
            let _e401 = n_1;
            if (_e400 >= _e401) {
                break;
            }
            let _e403 = k_4;
            param_24 = _e403;
            let _e404 = n_1;
            param_25 = _e404;
            let _e405 = ppSheet((&param_24), (&param_25));
            st_3 = _e405;
            let _e407 = st_3[3u];
            let _e408 = (_e407 <= 0f);
            phi_982_ = _e408;
            if !(_e408) {
                let _e411 = st_3[0u];
                let _e413 = st_3[1u];
                phi_982_ = ((_e411 + _e413) < -0.01f);
            }
            let _e417 = phi_982_;
            if _e417 {
                continue;
            }
            let _e418 = k_4;
            let _e419 = n_1;
            x0_3 = (_e418 / _e419);
            let _e421 = k_4;
            let _e423 = n_1;
            x1_3 = ((_e421 + 1f) / _e423);
            let _e425 = k_4;
            if (_e425 < 0.5f) {
                local_3 = -1f;
            } else {
                let _e427 = x0_3;
                local_3 = (_e427 - 0.006f);
            }
            let _e429 = local_3;
            xl_2 = _e429;
            let _e430 = k_4;
            let _e431 = n_1;
            let _e434 = x1_3;
            xr_2 = select(_e434, 2f, (_e430 > (_e431 - 1.5f)));
            topShift_1 = 0.003f;
            let _e437 = st_3[2u];
            let _e442 = st_3[2u];
            let _e445 = st_3[3u];
            zMax = (((0.18f * (1f - cos(_e437))) / _e442) * smoothstep(0f, 0.18f, _e445));
            let _e448 = (*uv_2);
            let _e449 = zMax;
            let _e452 = uniforms.ratio;
            let _e457 = zMax;
            param_26 = (_e448 + ((vec2<f32>(-0.30120483f, 0.60240966f) * _e449) * vec2<f32>((1f / _e452), 1f)));
            let _e460 = st_3;
            param_27 = _e460;
            let _e461 = x0_3;
            param_28 = _e461;
            let _e462 = x1_3;
            param_29 = _e462;
            let _e463 = xl_2;
            param_30 = _e463;
            let _e464 = xr_2;
            param_31 = _e464;
            param_32 = (0.0015f + (0.5f * _e457));
            let _e465 = topShift_1;
            param_33 = _e465;
            let _e466 = ppLoose((&param_26), (&param_27), (&param_28), (&param_29), (&param_30), (&param_31), (&param_32), (&param_33));
            sh = _e466;
            let _e468 = sh[0u];
            let _e471 = sh[3u];
            shadow = ((0.5f * _e468) * smoothstep(0f, 0.04f, _e471));
            let _e474 = shadow;
            let _e476 = lit;
            lit = (_e476 * (1f - _e474));
            let _e478 = shadow;
            let _e480 = wall;
            wall = (_e480 * (1f - _e478));
            let _e482 = (*uv_2);
            param_34 = _e482;
            let _e483 = st_3;
            param_35 = _e483;
            let _e484 = x0_3;
            param_36 = _e484;
            let _e485 = x1_3;
            param_37 = _e485;
            let _e486 = xl_2;
            param_38 = _e486;
            let _e487 = xr_2;
            param_39 = _e487;
            param_40 = 0.0015f;
            let _e488 = topShift_1;
            param_41 = _e488;
            let _e489 = ppLoose((&param_34), (&param_35), (&param_36), (&param_37), (&param_38), (&param_39), (&param_40), (&param_41));
            l = _e489;
            let _e491 = l[0u];
            if (_e491 <= 0f) {
                continue;
            }
            let _e494 = st_3[2u];
            let _e497 = l[3u];
            let _e499 = st_3[2u];
            th_1 = acos(clamp((cos(_e494) + ((_e497 * _e499) / 0.18f)), -1f, 1f));
            let _e505 = relief;
            if (_e505 > 0f) {
                let _e508 = l[1u];
                let _e510 = uniforms.ratio;
                let _e513 = l[2u];
                param_42 = vec2<f32>((_e508 * _e510), _e513);
                let _e515 = k_4;
                param_43 = _e515;
                param_44 = 1f;
                let _e516 = st_3;
                param_45 = _e516;
                let _e517 = x0_3;
                param_46 = _e517;
                let _e518 = x1_3;
                param_47 = _e518;
                let _e519 = ppRelief((&param_42), (&param_43), (&param_44), (&param_45), (&param_46), (&param_47));
                let _e520 = relief;
                local_4 = (_e519 * _e520);
            } else {
                local_4 = vec2<f32>(0f, 0f);
            }
            let _e522 = local_4;
            g_2 = _e522;
            let _e524 = l[1u];
            let _e525 = x0_3;
            let _e527 = x1_3;
            let _e528 = x0_3;
            e_3 = clamp(((((_e524 - _e525) / (_e527 - _e528)) * 2f) - 1f), -1f, 1f);
            let _e535 = st_3[0u];
            let _e537 = st_3[1u];
            let _e538 = e_3;
            let _e540 = e_3;
            let _e545 = l[2u];
            s_1 = (min((_e535 + ((_e537 * _e538) * _e540)), 1f) - _e545);
            let _e547 = creases;
            let _e549 = s_1;
            let _e553 = l[1u];
            let _e554 = n_1;
            let _e557 = k_4;
            let _e561 = st_3[2u];
            let _e567 = g_2[0u];
            g_2[0u] = (_e567 + (((0.8f * _e547) * smoothstep(0f, 0.3f, _e549)) * cos(((((_e553 * _e554) * 12.57f) + (_e557 * 2.1f)) + (_e561 * 4f)))));
            let _e571 = st_3[3u];
            let _e572 = s_1;
            fold = (1f - smoothstep(0f, 0.035f, (_e571 - _e572)));
            let _e577 = l[2u];
            curl = (1f - smoothstep(0f, 0.04f, _e577));
            let _e580 = th_1;
            let _e583 = th_1;
            shade_1 = (((0.5f * sin(_e580)) + (0.83f * cos(_e583))) / 0.83f);
            let _e588 = g_2;
            let _e594 = l[3u];
            let _e598 = wet;
            let _e602 = fold;
            let _e604 = fold;
            let _e608 = curl;
            let _e612 = shade_1;
            shade_1 = (_e612 * (((((1f - ((2.5f * dot(_e588, vec2<f32>(-0.25f, 0.5f))) / 0.83f)) * (1f - (0.8f * _e594))) * (1f - (0.08f * _e598))) * (1f - ((0.35f * _e602) * _e604))) * (1f + (0.15f * _e608))));
            let _e614 = tuv;
            let _e616 = l[1u];
            let _e618 = l[2u];
            let _e620 = g_2;
            let _e624 = l[0u];
            tuv = mix(_e614, (vec2<f32>(_e616, _e618) - (_e620 * 0.004f)), vec2(_e624));
            let _e627 = lit;
            let _e629 = l[0u];
            let _e632 = shade_1;
            let _e634 = l[0u];
            lit = ((_e627 * (1f - _e629)) + (_e632 * _e634));
            let _e637 = cover;
            let _e639 = l[0u];
            let _e643 = l[0u];
            cover = ((_e637 * (1f - _e639)) + _e643);
            continue;
        } else {
            break;
        }
        continuing {
            let _e645 = i_3;
            i_3 = (_e645 + 1i);
        }
    }
    let _e647 = (*uv_2);
    param_48 = _e647;
    let _e648 = getFromColor((&param_48));
    a_2 = _e648;
    let _e649 = tuv;
    param_49 = _e649;
    let _e650 = ppFold((&param_49));
    param_50 = _e650;
    let _e651 = getToColor((&param_50));
    b_2 = _e651;
    let _e652 = a_2;
    let _e654 = wall;
    let _e656 = cover;
    let _e659 = b_2;
    let _e661 = lit;
    let _e663 = (((_e652.xyz * _e654) * (1f - _e656)) + (_e659.xyz * _e661));
    let _e665 = a_2[3u];
    let _e667 = b_2[3u];
    let _e668 = cover;
    return vec4<f32>(_e663.x, _e663.y, _e663.z, mix(_e665, _e667, _e668));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.sheets = params.sheets;
    uniforms.wrinkles = params.wrinkles;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
