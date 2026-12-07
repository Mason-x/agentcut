// Adapted from gl-transitions@3.7.0 (AccretionDisk)
struct Params {
    tilt: f32,
    hole_size: f32,
    glow: f32,
    hole: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    tilt: f32,
    holeSize: f32,
    glow: f32,
    hole: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn gl_hash(p: ptr<function, vec2<f32>>) -> f32 {
    var q: vec3<f32>;

    let _e92 = (*p);
    q = fract((_e92.xyx * 0.1031f));
    let _e96 = q;
    let _e97 = q;
    let _e102 = q;
    q = (_e102 + vec3(dot(_e96, (_e97.yzx + vec3(33.33f)))));
    let _e106 = q[0u];
    let _e108 = q[1u];
    let _e111 = q[2u];
    return fract(((_e106 + _e108) * _e111));
}

fn noise(p_1: ptr<function, vec2<f32>>) -> f32 {
    var i: vec2<f32>;
    var f: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;

    let _e97 = (*p_1);
    i = floor(_e97);
    let _e99 = (*p_1);
    let _e100 = i;
    f = (_e99 - _e100);
    let _e102 = f;
    let _e103 = f;
    let _e105 = f;
    f = ((_e102 * _e103) * (vec2(3f) - (_e105 * 2f)));
    let _e110 = i;
    param = _e110;
    let _e111 = gl_hash((&param));
    let _e112 = i;
    param_1 = (_e112 + vec2<f32>(1f, 0f));
    let _e114 = gl_hash((&param_1));
    let _e116 = f[0u];
    let _e118 = i;
    param_2 = (_e118 + vec2<f32>(0f, 1f));
    let _e120 = gl_hash((&param_2));
    let _e121 = i;
    param_3 = (_e121 + vec2(1f));
    let _e124 = gl_hash((&param_3));
    let _e126 = f[0u];
    let _e129 = f[1u];
    return mix(mix(_e111, _e114, _e116), mix(_e120, _e124, _e126), _e129);
}

fn turn(v: ptr<function, vec2<f32>>, a: ptr<function, f32>) -> vec2<f32> {
    let _e93 = (*v)[0u];
    let _e94 = (*a);
    let _e98 = (*v)[1u];
    let _e99 = (*a);
    let _e104 = (*v)[0u];
    let _e105 = (*a);
    let _e109 = (*v)[1u];
    let _e110 = (*a);
    return vec2<f32>(((_e93 * cos(_e94)) - (_e98 * sin(_e99))), ((_e104 * sin(_e105)) + (_e109 * cos(_e110))));
}

fn pm(c: ptr<function, vec4<f32>>) -> vec4<f32> {
    let _e91 = (*c);
    let _e94 = (*c)[3u];
    let _e95 = (_e91.xyz * _e94);
    let _e97 = (*c)[3u];
    return vec4<f32>(_e95.x, _e95.y, _e95.z, _e97);
}

fn getFromColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn mirrored(u: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e91 = (*u);
    let _e92 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e91 - (floor((_e91 / _e92)) * _e92)))));
}

fn heating_u0028_() -> f32 {
    let _e91 = uniforms.progress;
    return smoothstep(0.06f, 0.4f, _e91);
}

fn material(d: ptr<function, vec2<f32>>, r: ptr<function, f32>, asp: ptr<function, vec2<f32>>) -> vec4<f32> {
    var hot: f32;
    var w: vec2<f32>;
    var param_4: vec2<f32>;
    var param_5: f32;
    var b: vec2<f32>;
    var param_6: vec2<f32>;
    var param_7: vec2<f32>;
    var param_8: vec4<f32>;

    let _e101 = heating_u0028_();
    hot = _e101;
    let _e102 = hot;
    let _e105 = uniforms.progress;
    let _e107 = (*r);
    let _e111 = (*d);
    param_4 = _e111;
    param_5 = (((-2.2f * _e102) * _e105) * pow(max(_e107, 0.06f), -1.1f));
    let _e112 = turn((&param_4), (&param_5));
    w = _e112;
    let _e113 = w;
    let _e115 = (*asp);
    b = ((_e113 * 2f) / _e115);
    let _e117 = b;
    let _e118 = b;
    b = (_e118 * _e117);
    let _e120 = hot;
    let _e121 = b;
    let _e122 = b;
    let _e127 = w;
    w = (_e127 / vec2(pow((1f + (_e120 * dot(_e121, _e122))), 0.25f)));
    let _e130 = w;
    let _e131 = (*asp);
    param_6 = ((_e130 / _e131) + vec2(0.5f));
    let _e135 = mirrored((&param_6));
    param_7 = _e135;
    let _e136 = getFromColor((&param_7));
    param_8 = _e136;
    let _e137 = pm((&param_8));
    return _e137;
}

fn disk(d_1: ptr<function, vec2<f32>>, rs: ptr<function, f32>, rOut: ptr<function, f32>, st: ptr<function, f32>, asp_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    var hot_1: f32;
    var r_1: f32;
    var inner: f32;
    var e: vec2<f32>;
    var c_1: vec4<f32>;
    var param_9: vec2<f32>;
    var param_10: f32;
    var param_11: vec2<f32>;
    var param_12: vec2<f32>;
    var param_13: f32;
    var param_14: vec2<f32>;
    var param_15: vec2<f32>;
    var param_16: f32;
    var param_17: vec2<f32>;
    var param_18: vec2<f32>;
    var param_19: f32;
    var param_20: vec2<f32>;
    var s: vec2<f32>;
    var param_21: vec2<f32>;
    var param_22: f32;
    var lanes: f32;
    var param_23: vec2<f32>;
    var param_24: vec2<f32>;
    var param_25: vec2<f32>;
    var beam: f32;
    var heat: f32;

    let _e121 = heating_u0028_();
    hot_1 = _e121;
    let _e122 = (*d_1);
    r_1 = length(_e122);
    let _e124 = (*rs);
    inner = (2.6f * _e124);
    let _e126 = hot_1;
    let _e128 = (*d_1);
    let _e130 = r_1;
    e = ((_e128 * (0.0035f * _e126)) / vec2(max(_e130, 0.0001f)));
    let _e134 = (*d_1);
    let _e135 = e;
    let _e138 = r_1;
    let _e139 = e;
    param_9 = (_e134 - (_e135 * 1.5f));
    param_10 = (_e138 - (1.5f * length(_e139)));
    let _e143 = (*asp_1);
    param_11 = _e143;
    let _e144 = material((&param_9), (&param_10), (&param_11));
    let _e145 = (*d_1);
    let _e146 = e;
    let _e149 = r_1;
    let _e150 = e;
    param_12 = (_e145 - (_e146 * 0.5f));
    param_13 = (_e149 - (0.5f * length(_e150)));
    let _e154 = (*asp_1);
    param_14 = _e154;
    let _e155 = material((&param_12), (&param_13), (&param_14));
    let _e157 = (*d_1);
    let _e158 = e;
    let _e161 = r_1;
    let _e162 = e;
    param_15 = (_e157 + (_e158 * 0.5f));
    param_16 = (_e161 + (0.5f * length(_e162)));
    let _e166 = (*asp_1);
    param_17 = _e166;
    let _e167 = material((&param_15), (&param_16), (&param_17));
    let _e169 = (*d_1);
    let _e170 = e;
    let _e173 = r_1;
    let _e174 = e;
    param_18 = (_e169 + (_e170 * 1.5f));
    param_19 = (_e173 + (1.5f * length(_e174)));
    let _e178 = (*asp_1);
    param_20 = _e178;
    let _e179 = material((&param_18), (&param_19), (&param_20));
    c_1 = ((((_e144 + _e155) + _e167) + _e179) * 0.25f);
    let _e182 = (*d_1);
    let _e183 = r_1;
    let _e188 = uniforms.progress;
    let _e190 = r_1;
    param_21 = (_e182 / vec2(max(_e183, 0.0001f)));
    param_22 = ((-2f * _e188) * pow(max(_e190, 0.06f), -1.1f));
    let _e194 = turn((&param_21), (&param_22));
    s = _e194;
    let _e195 = r_1;
    param_23 = vec2<f32>((_e195 * 46f), 7f);
    let _e198 = noise((&param_23));
    let _e200 = r_1;
    param_24 = vec2<f32>((_e200 * 95f), 3f);
    let _e203 = noise((&param_24));
    lanes = ((_e198 * 0.6f) + (0.4f * _e203));
    let _e206 = s;
    let _e210 = r_1;
    param_25 = (((_e206 * 4f) + vec2(8f)) + vec2((_e210 * 9f)));
    let _e214 = noise((&param_25));
    let _e217 = lanes;
    lanes = (_e217 * (0.75f + (0.5f * _e214)));
    let _e219 = lanes;
    let _e222 = hot_1;
    let _e225 = c_1;
    let _e227 = (_e225.xyz * mix(1f, (0.45f + (1.3f * _e219)), (_e222 * 0.6f)));
    c_1[0u] = _e227.x;
    c_1[1u] = _e227.y;
    c_1[2u] = _e227.z;
    let _e234 = (*st);
    let _e236 = hot_1;
    let _e239 = (*d_1)[0u];
    let _e241 = r_1;
    beam = (1f + ((((0.55f * _e234) * _e236) * _e239) / max(_e241, 0.05f)));
    let _e245 = hot_1;
    let _e247 = uniforms.glow;
    let _e249 = r_1;
    let _e250 = inner;
    heat = ((_e245 * _e247) * exp((-(max((_e249 - _e250), 0f)) * 5.5f)));
    let _e257 = c_1;
    let _e259 = beam;
    let _e261 = heat;
    let _e262 = c_1;
    let _e265 = c_1[3u];
    let _e271 = beam;
    let _e273 = lanes;
    let _e276 = ((_e257.xyz * _e259) + (((((_e262.xyz + vec3((0.25f * _e265))) * _e261) * vec3<f32>(1.9f, 1.1f, 0.5f)) * _e271) * (0.4f + _e273)));
    c_1[0u] = _e276.x;
    c_1[1u] = _e276.y;
    c_1[2u] = _e276.z;
    let _e283 = c_1;
    return _e283;
}

fn diskCover(r_2: ptr<function, f32>, rs_1: ptr<function, f32>, rOut_1: ptr<function, f32>) -> f32 {
    let _e93 = (*rs_1);
    let _e96 = (*rs_1);
    let _e99 = (*r_2);
    let _e100 = (*rs_1);
    let _e104 = (*rOut_1);
    let _e106 = (*rOut_1);
    let _e107 = (*r_2);
    let _e111 = (*rOut_1);
    return ((smoothstep(((2.4f * _e93) - 0.0001f), ((3.1f * _e96) + 0.0001f), (_e99 + step(_e100, 0f))) * (1f - smoothstep((0.82f * _e104), _e106, _e107))) * smoothstep(0.001f, 0.02f, _e111));
}

fn getToColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p_2: f32;
    var asp_2: vec2<f32>;
    var lean: f32;
    var rs_2: f32;
    var hot_2: f32;
    var rOut_2: f32;
    var ct: f32;
    var st_1: f32;
    var roll: f32;
    var s_1: vec2<f32>;
    var param_26: vec2<f32>;
    var param_27: f32;
    var ex: vec3<f32>;
    var ey: vec3<f32>;
    var ez: vec3<f32>;
    var sl: f32;
    var et: vec3<f32>;
    var u_1: f32;
    var v_1: f32;
    var invB2_: f32;
    var cr: vec2<f32>;
    var escaped: f32;
    var hitA: vec3<f32>;
    var hitB: vec3<f32>;
    var dir: vec3<f32>;
    var cH: f32;
    var sH: f32;
    var i_1: i32;
    var f_1: vec2<f32>;
    var un: f32;
    var vn: f32;
    var g: vec2<f32>;
    var uc: f32;
    var at: vec2<f32>;
    var hit: vec3<f32>;
    var e_1: vec2<f32>;
    var cd: vec3<f32>;
    var far: f32;
    var z1_: f32;
    var q_1: f32;
    var rho: f32;
    var local: f32;
    var sk: vec2<f32>;
    var param_28: vec2<f32>;
    var param_29: f32;
    var sky: vec4<f32>;
    var param_30: vec2<f32>;
    var param_31: vec2<f32>;
    var param_32: vec4<f32>;
    var shade: f32;
    var blur: vec4<f32>;
    var param_33: vec2<f32>;
    var param_34: vec2<f32>;
    var param_35: vec4<f32>;
    var b_1: f32;
    var bc: f32;
    var ring: f32;
    var clear: f32;
    var acc: vec4<f32>;
    var param_36: vec4<f32>;
    var kA: f32;
    var param_37: f32;
    var param_38: f32;
    var param_39: f32;
    var kB: f32;
    var param_40: f32;
    var param_41: f32;
    var param_42: f32;
    var param_43: vec2<f32>;
    var param_44: f32;
    var param_45: f32;
    var param_46: f32;
    var param_47: vec2<f32>;
    var param_48: vec2<f32>;
    var param_49: f32;
    var param_50: f32;
    var param_51: f32;
    var param_52: vec2<f32>;
    var local_1: vec4<f32>;
    var phi_783_: bool;

    let _e171 = uniforms.progress;
    p_2 = _e171;
    let _e173 = uniforms.ratio;
    asp_2 = vec2<f32>(_e173, 1f);
    let _e176 = uniforms.tilt;
    let _e177 = p_2;
    lean = (_e176 * smoothstep(0.04f, 0.55f, _e177));
    let _e181 = uniforms.holeSize;
    let _e183 = uniforms.ratio;
    let _e188 = p_2;
    let _e191 = p_2;
    rs_2 = (((_e181 * min(1f, (0.35f + (0.65f * _e183)))) * smoothstep(0.02f, 0.4f, _e188)) * (1f - smoothstep(0.62f, 1f, _e191)));
    let _e195 = heating_u0028_();
    hot_2 = _e195;
    let _e196 = p_2;
    let _e201 = p_2;
    let _e205 = p_2;
    rOut_2 = max(0.001f, (((2.3f * pow((1f - smoothstep(0.12f, 0.92f, _e196)), 1.1f)) - (0.12f * smoothstep(0.6f, 0.95f, _e201))) + (6f * (1f - smoothstep(0f, 0.16f, _e205)))));
    let _e211 = lean;
    ct = cos(_e211);
    let _e213 = lean;
    st_1 = sin(_e213);
    let _e215 = p_2;
    let _e218 = p_2;
    roll = ((0.22f * smoothstep(0.1f, 0.5f, _e215)) * (1f - smoothstep(0.65f, 1f, _e218)));
    let _e222 = (*uv_2);
    let _e225 = asp_2;
    param_26 = ((_e222 - vec2(0.5f)) * _e225);
    let _e227 = roll;
    param_27 = _e227;
    let _e228 = turn((&param_26), (&param_27));
    s_1 = _e228;
    ex = vec3<f32>(1f, 0f, 0f);
    let _e229 = ct;
    let _e230 = st_1;
    ey = vec3<f32>(0f, _e229, _e230);
    let _e232 = st_1;
    let _e234 = ct;
    ez = vec3<f32>(0f, -(_e232), _e234);
    let _e236 = s_1;
    sl = max(length(_e236), 0.0001f);
    let _e239 = ex;
    let _e241 = s_1[0u];
    let _e243 = ey;
    let _e245 = s_1[1u];
    let _e248 = sl;
    et = (((_e239 * _e241) + (_e243 * _e245)) / vec3(_e248));
    u_1 = 0.625f;
    let _e251 = u_1;
    let _e253 = sl;
    v_1 = ((_e251 * 1.6f) / _e253);
    let _e255 = u_1;
    let _e256 = u_1;
    let _e258 = rs_2;
    let _e259 = u_1;
    let _e263 = v_1;
    let _e264 = v_1;
    invB2_ = (((_e255 * _e256) * (1f - (_e258 * _e259))) + (_e263 * _e264));
    let _e268 = et[2u];
    let _e271 = ez[2u];
    cr = normalize(vec2<f32>(-(_e268), _e271));
    escaped = 0f;
    hitA = vec3<f32>(0f, 0f, 0f);
    hitB = vec3<f32>(0f, 0f, 0f);
    let _e274 = ez;
    dir = -(_e274);
    cH = 0.9855848f;
    sH = 0.16918235f;
    i_1 = 0i;
    loop {
        let _e276 = i_1;
        if (_e276 < 40i) {
            let _e278 = i_1;
            let _e282 = i_1;
            f_1 = vec2<f32>(cos((f32(_e278) * 0.17f)), sin((f32(_e282) * 0.17f)));
            let _e287 = rs_2;
            let _e289 = u_1;
            let _e291 = u_1;
            let _e293 = v_1;
            v_1 = (_e293 + (((0.1275f * _e287) * _e289) * _e291));
            let _e295 = u_1;
            let _e296 = cH;
            let _e298 = v_1;
            let _e299 = sH;
            un = ((_e295 * _e296) + (_e298 * _e299));
            let _e302 = v_1;
            let _e303 = cH;
            let _e305 = u_1;
            let _e306 = sH;
            vn = ((_e302 * _e303) - (_e305 * _e306));
            let _e310 = f_1[0u];
            let _e312 = cr[0u];
            let _e315 = f_1[1u];
            let _e317 = cr[1u];
            let _e321 = f_1[0u];
            let _e323 = cr[1u];
            let _e326 = f_1[1u];
            let _e328 = cr[0u];
            g = vec2<f32>(((_e310 * _e312) + (_e315 * _e317)), ((_e321 * _e323) - (_e326 * _e328)));
            let _e333 = g[0u];
            if (_e333 < 0f) {
                let _e335 = g;
                g = -(_e335);
            }
            let _e337 = u_1;
            let _e339 = g[0u];
            let _e341 = v_1;
            let _e343 = g[1u];
            uc = ((_e337 * _e339) + (_e341 * _e343));
            let _e347 = g[1u];
            let _e348 = (_e347 > 0f);
            phi_783_ = _e348;
            if _e348 {
                let _e350 = g[1u];
                let _e351 = sH;
                phi_783_ = (_e350 <= _e351);
            }
            let _e354 = phi_783_;
            let _e355 = uc;
            if (_e354 && (_e355 > 0f)) {
                let _e359 = f_1[0u];
                let _e361 = g[0u];
                let _e364 = f_1[1u];
                let _e366 = g[1u];
                let _e370 = f_1[1u];
                let _e372 = g[0u];
                let _e375 = f_1[0u];
                let _e377 = g[1u];
                let _e381 = uc;
                at = (vec2<f32>(((_e359 * _e361) - (_e364 * _e366)), ((_e370 * _e372) + (_e375 * _e377))) / vec2(_e381));
                let _e385 = ez[0u];
                let _e387 = at[0u];
                let _e390 = et[0u];
                let _e392 = at[1u];
                let _e396 = ez[1u];
                let _e398 = at[0u];
                let _e401 = et[1u];
                let _e403 = at[1u];
                hit = vec3<f32>(((_e385 * _e387) + (_e390 * _e392)), ((_e396 * _e398) + (_e401 * _e403)), 1f);
                let _e408 = hitA[2u];
                if (_e408 < 0.5f) {
                    let _e410 = hit;
                    hitA = _e410;
                } else {
                    let _e412 = hitB[2u];
                    if (_e412 < 0.5f) {
                        let _e414 = hit;
                        hitB = _e414;
                    }
                }
            }
            let _e415 = un;
            if (_e415 <= 0f) {
                let _e417 = v_1;
                let _e419 = u_1;
                e_1 = normalize(vec2<f32>(-(_e417), _e419));
                let _e422 = ez;
                let _e424 = f_1[0u];
                let _e426 = e_1[0u];
                let _e429 = f_1[1u];
                let _e431 = e_1[1u];
                let _e435 = et;
                let _e437 = f_1[1u];
                let _e439 = e_1[0u];
                let _e442 = f_1[0u];
                let _e444 = e_1[1u];
                dir = ((_e422 * ((_e424 * _e426) - (_e429 * _e431))) + (_e435 * ((_e437 * _e439) + (_e442 * _e444))));
                escaped = 1f;
                break;
            }
            let _e449 = un;
            u_1 = _e449;
            let _e450 = vn;
            let _e451 = rs_2;
            let _e453 = u_1;
            let _e455 = u_1;
            v_1 = (_e450 + (((0.1275f * _e451) * _e453) * _e455));
            let _e458 = u_1;
            let _e459 = rs_2;
            if ((_e458 * _e459) > 1f) {
                break;
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e462 = i_1;
            i_1 = (_e462 + 1i);
        }
    }
    let _e464 = dir;
    let _e465 = ex;
    let _e467 = dir;
    let _e468 = ey;
    let _e470 = dir;
    let _e471 = ez;
    cd = vec3<f32>(dot(_e464, _e465), dot(_e467, _e468), -(dot(_e470, _e471)));
    let _e475 = asp_2;
    far = ((0.55f * length(_e475)) / 1.6f);
    let _e479 = far;
    let _e480 = far;
    z1_ = (1f / sqrt((1f + (_e479 * _e480))));
    let _e486 = cd[2u];
    let _e487 = z1_;
    q_1 = max((1f - (_e486 / _e487)), 0f);
    let _e492 = cd[2u];
    let _e493 = z1_;
    if (_e492 > _e493) {
        let _e495 = cd;
        let _e499 = cd[2u];
        local = (length(_e495.xy) / _e499);
    } else {
        let _e501 = far;
        let _e502 = z1_;
        let _e503 = z1_;
        let _e508 = q_1;
        let _e510 = q_1;
        local = (_e501 + (((1f / sqrt((1f - (_e502 * _e503)))) * _e508) / (1f + (12f * _e510))));
    }
    let _e515 = local;
    rho = _e515;
    let _e516 = cd;
    let _e521 = rho;
    let _e524 = roll;
    param_28 = ((normalize((_e516.xy + vec2(0.000001f))) * _e521) * 1.6f);
    param_29 = -(_e524);
    let _e526 = turn((&param_28), (&param_29));
    sk = _e526;
    let _e527 = sk;
    let _e528 = asp_2;
    param_30 = ((_e527 / _e528) + vec2(0.5f));
    let _e532 = mirrored((&param_30));
    param_31 = _e532;
    let _e533 = getToColor((&param_31));
    param_32 = _e533;
    let _e534 = pm((&param_32));
    sky = _e534;
    let _e535 = p_2;
    let _e537 = p_2;
    shade = (smoothstep(0.1f, 0.4f, _e535) * (1f - smoothstep(0.6f, 0.95f, _e537)));
    let _e541 = shade;
    let _e544 = sky;
    let _e546 = (_e544.xyz * (1f - (0.28f * _e541)));
    sky[0u] = _e546.x;
    sky[1u] = _e546.y;
    sky[2u] = _e546.z;
    param_33 = vec2<f32>(0.3f, 0.6f);
    let _e553 = getToColor((&param_33));
    param_34 = vec2<f32>(0.7f, 0.4f);
    let _e554 = getToColor((&param_34));
    param_35 = ((_e553 + _e554) * 0.5f);
    let _e557 = pm((&param_35));
    blur = _e557;
    let _e558 = blur;
    let _e560 = (_e558.xyz * 0.35f);
    let _e562 = blur[3u];
    let _e567 = sky;
    let _e569 = cd[2u];
    sky = mix(vec4<f32>(_e560.x, _e560.y, _e560.z, _e562), _e567, vec4(smoothstep(-0.4f, 0.5f, _e569)));
    let _e573 = invB2_;
    b_1 = (1f / sqrt(max(_e573, 0.000001f)));
    let _e577 = rs_2;
    bc = (2.598f * _e577);
    let _e580 = uniforms.glow;
    let _e581 = hot_2;
    let _e583 = b_1;
    let _e584 = bc;
    let _e588 = rs_2;
    let _e594 = rs_2;
    ring = (((_e580 * _e581) * exp((-(max((_e583 - _e584), 0f)) / (0.004f + (0.25f * _e588))))) * smoothstep(0f, 0.02f, _e594));
    let _e597 = ring;
    let _e600 = sky[3u];
    let _e602 = sky;
    let _e604 = (_e602.xyz + ((vec3<f32>(0.75f, 0.5f, 0.28f) * _e597) * _e600));
    sky[0u] = _e604.x;
    sky[1u] = _e604.y;
    sky[2u] = _e604.z;
    let _e611 = escaped;
    let _e612 = bc;
    let _e614 = bc;
    let _e616 = b_1;
    let _e617 = rs_2;
    clear = (_e611 * smoothstep((_e612 - 0.0015f), (_e614 + 0.0015f), (_e616 + step(_e617, 0f))));
    let _e623 = uniforms.hole;
    param_36 = _e623;
    let _e624 = pm((&param_36));
    let _e625 = sky;
    let _e626 = clear;
    acc = mix(_e624, _e625, vec4(_e626));
    let _e630 = hitA[2u];
    let _e631 = hitA;
    param_37 = length(_e631.xy);
    let _e634 = rs_2;
    param_38 = _e634;
    let _e635 = rOut_2;
    param_39 = _e635;
    let _e636 = diskCover((&param_37), (&param_38), (&param_39));
    kA = (_e630 * _e636);
    let _e639 = hitB[2u];
    let _e640 = hitB;
    param_40 = length(_e640.xy);
    let _e643 = rs_2;
    param_41 = _e643;
    let _e644 = rOut_2;
    param_42 = _e644;
    let _e645 = diskCover((&param_40), (&param_41), (&param_42));
    kB = (_e639 * _e645);
    let _e647 = kB;
    if (_e647 > 0f) {
        let _e649 = acc;
        let _e650 = hitB;
        param_43 = _e650.xy;
        let _e652 = rs_2;
        param_44 = _e652;
        let _e653 = rOut_2;
        param_45 = _e653;
        let _e654 = st_1;
        param_46 = _e654;
        let _e655 = asp_2;
        param_47 = _e655;
        let _e656 = disk((&param_43), (&param_44), (&param_45), (&param_46), (&param_47));
        let _e657 = kB;
        acc = mix(_e649, _e656, vec4(_e657));
    }
    let _e660 = kA;
    if (_e660 > 0f) {
        let _e662 = acc;
        let _e663 = hitA;
        param_48 = _e663.xy;
        let _e665 = rs_2;
        param_49 = _e665;
        let _e666 = rOut_2;
        param_50 = _e666;
        let _e667 = st_1;
        param_51 = _e667;
        let _e668 = asp_2;
        param_52 = _e668;
        let _e669 = disk((&param_48), (&param_49), (&param_50), (&param_51), (&param_52));
        let _e670 = kA;
        acc = mix(_e662, _e669, vec4(_e670));
    }
    let _e674 = acc[3u];
    if (_e674 > 0f) {
        let _e676 = acc;
        let _e679 = acc[3u];
        let _e683 = min((_e676.xyz / vec3(_e679)), vec3(1f));
        let _e685 = acc[3u];
        local_1 = vec4<f32>(_e683.x, _e683.y, _e683.z, _e685);
    } else {
        local_1 = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e690 = local_1;
    return _e690;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.tilt = params.tilt;
    uniforms.holeSize = params.hole_size;
    uniforms.glow = params.glow;
    uniforms.hole = params.hole;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
