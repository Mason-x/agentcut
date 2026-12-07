// Adapted from gl-transitions@3.7.0 (EmptySlot)
struct Params {
    groove: f32,
    tray: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    groove: f32,
    tray: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn frameUv(g: ptr<function, vec2<f32>>) -> vec2<f32> {
    var p: vec2<f32>;
    var local: vec2<f32>;

    let _e59 = (*g);
    p = (_e59 / vec2<f32>(4f, 3f));
    let _e62 = uniforms.ratio;
    if (_e62 < 1f) {
        let _e64 = p;
        local = _e64.yx;
    } else {
        let _e66 = p;
        local = _e66;
    }
    let _e67 = local;
    return _e67;
}

fn inside(q: ptr<function, vec2<f32>>) -> bool {
    var phi_332_: bool;

    let _e57 = (*q);
    let _e59 = all((_e57 >= vec2<f32>(0f, 0f)));
    phi_332_ = _e59;
    if _e59 {
        let _e60 = (*q);
        phi_332_ = all((_e60 <= vec2<f32>(1f, 1f)));
    }
    let _e64 = phi_332_;
    return _e64;
}

fn cellPos(id: ptr<function, f32>) -> vec2<f32> {
    let _e57 = (*id);
    let _e62 = (*id);
    return vec2<f32>((_e57 - (floor((_e57 / 4f)) * 4f)), floor((_e62 / 4f)));
}

fn pathCell(k: ptr<function, f32>) -> f32 {
    var v: vec4<f32>;
    var local_1: vec4<f32>;
    var i: f32;
    var local_2: f32;
    var local_3: f32;
    var local_4: f32;

    let _e63 = (*k);
    if (_e63 < 4f) {
        local_1 = vec4<f32>(5f, 1f, 0f, 4f);
    } else {
        let _e65 = (*k);
        local_1 = select(vec4<f32>(2f, 3f, 7f, 11f), vec4<f32>(8f, 9f, 10f, 6f), vec4((_e65 < 8f)));
    }
    let _e69 = local_1;
    v = _e69;
    let _e70 = (*k);
    i = (_e70 - (floor((_e70 / 4f)) * 4f));
    let _e75 = i;
    if (_e75 < 0.5f) {
        let _e78 = v[0u];
        local_2 = _e78;
    } else {
        let _e79 = i;
        if (_e79 < 1.5f) {
            let _e82 = v[1u];
            local_3 = _e82;
        } else {
            let _e83 = i;
            if (_e83 < 2.5f) {
                let _e86 = v[2u];
                local_4 = _e86;
            } else {
                let _e88 = v[3u];
                local_4 = _e88;
            }
            let _e89 = local_4;
            local_3 = _e89;
        }
        let _e90 = local_3;
        local_2 = _e90;
    }
    let _e91 = local_2;
    return _e91;
}

fn emptySlot(q_1: ptr<function, vec2<f32>>, cellSize: ptr<function, vec2<f32>>) -> vec4<f32> {
    var d: vec2<f32>;
    var shade: f32;

    let _e60 = (*q_1);
    let _e61 = (*q_1);
    let _e65 = (*cellSize);
    d = (min(_e60, (vec2(1f) - _e61)) * _e65);
    let _e68 = d[0u];
    let _e70 = d[1u];
    shade = smoothstep(0f, 0.05f, min(_e68, _e70));
    let _e74 = uniforms.tray;
    let _e76 = shade;
    let _e78 = (_e74.xyz * mix(0.42f, 1f, _e76));
    let _e81 = uniforms.tray[3u];
    return vec4<f32>(_e78.x, _e78.y, _e78.z, _e81);
}

fn getToColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn tile(c: ptr<function, vec4<f32>>, q_2: ptr<function, vec2<f32>>, cellSize_1: ptr<function, vec2<f32>>, g_1: ptr<function, f32>, lit: ptr<function, f32>) -> vec4<f32> {
    var d_1: vec2<f32>;
    var e: f32;
    var env: f32;
    var a: f32;

    let _e65 = (*q_2);
    let _e66 = (*q_2);
    let _e70 = (*cellSize_1);
    d_1 = (min(_e65, (vec2(1f) - _e66)) * _e70);
    let _e73 = d_1[0u];
    let _e75 = d_1[1u];
    e = min(_e73, _e75);
    let _e77 = (*g_1);
    env = clamp((_e77 / 0.012f), 0f, 1f);
    let _e80 = e;
    let _e81 = (*g_1);
    let _e87 = env;
    a = mix(1f, clamp((((_e80 - (_e81 * 0.5f)) / 0.003f) + 0.5f), 0f, 1f), _e87);
    let _e89 = (*lit);
    let _e90 = env;
    let _e92 = (*g_1);
    let _e94 = (*g_1);
    let _e97 = e;
    let _e103 = (*c);
    let _e105 = (_e103.xyz * (_e89 * (1f - ((0.25f * _e90) * (1f - smoothstep((_e92 * 0.5f), ((_e94 * 0.5f) + 0.012f), _e97))))));
    (*c)[0u] = _e105.x;
    (*c)[1u] = _e105.y;
    (*c)[2u] = _e105.z;
    let _e113 = uniforms.tray;
    let _e115 = (_e113.xyz * 0.42f);
    let _e118 = uniforms.tray[3u];
    let _e123 = (*c);
    let _e124 = a;
    return mix(vec4<f32>(_e115.x, _e115.y, _e115.z, _e118), _e123, vec4(_e124));
}

fn getFromColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn pathIndex(id_1: ptr<function, f32>) -> f32 {
    var r: f32;
    var k_1: i32;
    var param: f32;

    r = 0f;
    k_1 = 0i;
    loop {
        let _e60 = k_1;
        if (_e60 < 12i) {
            let _e62 = k_1;
            param = f32(_e62);
            let _e64 = pathCell((&param));
            let _e65 = (*id_1);
            if (abs((_e64 - _e65)) < 0.5f) {
                let _e69 = k_1;
                r = f32(_e69);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e71 = k_1;
            k_1 = (_e71 + 1i);
        }
    }
    let _e73 = r;
    return _e73;
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var st: vec2<f32>;
    var local_5: vec2<f32>;
    var cellSize_2: vec2<f32>;
    var g_2: f32;
    var T: f32;
    var s: f32;
    var f: f32;
    var cell: vec2<f32>;
    var q_3: vec2<f32>;
    var j: f32;
    var param_1: f32;
    var col: vec4<f32>;
    var param_2: vec2<f32>;
    var param_3: vec4<f32>;
    var param_4: vec2<f32>;
    var param_5: vec2<f32>;
    var param_6: f32;
    var param_7: f32;
    var param_8: vec2<f32>;
    var param_9: vec4<f32>;
    var param_10: vec2<f32>;
    var param_11: vec2<f32>;
    var param_12: f32;
    var param_13: f32;
    var param_14: vec2<f32>;
    var param_15: vec2<f32>;
    var c0_: vec2<f32>;
    var param_16: f32;
    var param_17: f32;
    var k_2: f32;
    var lq: vec2<f32>;
    var param_18: vec2<f32>;
    var param_19: vec2<f32>;
    var param_20: vec2<f32>;
    var param_21: vec4<f32>;
    var param_22: vec2<f32>;
    var param_23: vec2<f32>;
    var param_24: f32;
    var param_25: f32;
    var src: vec2<f32>;
    var param_26: f32;
    var param_27: f32;
    var dst: vec2<f32>;
    var param_28: f32;
    var param_29: f32;
    var x: f32;
    var lq_1: vec2<f32>;
    var param_30: vec2<f32>;
    var ax: vec2<f32>;
    var cs: f32;
    var along: f32;
    var u: f32;
    var tq: vec2<f32>;
    var local_6: f32;
    var c_1: vec4<f32>;
    var local_7: vec4<f32>;
    var param_31: vec2<f32>;
    var param_32: vec2<f32>;
    var param_33: vec2<f32>;
    var param_34: vec2<f32>;
    var param_35: vec4<f32>;
    var param_36: vec2<f32>;
    var param_37: vec2<f32>;
    var param_38: f32;
    var param_39: f32;
    var cl: vec2<f32>;
    var param_40: f32;
    var param_41: f32;
    var k_3: f32;
    var lq_2: vec2<f32>;
    var param_42: vec2<f32>;
    var param_43: vec2<f32>;
    var param_44: vec2<f32>;
    var param_45: vec4<f32>;
    var param_46: vec2<f32>;
    var param_47: vec2<f32>;
    var param_48: f32;
    var param_49: f32;

    let _e136 = uniforms.ratio;
    if (_e136 < 1f) {
        let _e138 = (*uv_2);
        local_5 = _e138.yx;
    } else {
        let _e140 = (*uv_2);
        local_5 = _e140;
    }
    let _e141 = local_5;
    st = _e141;
    let _e143 = uniforms.ratio;
    let _e145 = uniforms.ratio;
    cellSize_2 = (vec2<f32>(max(_e143, (1f / _e145)), 1f) / vec2<f32>(4f, 3f));
    let _e151 = uniforms.groove;
    let _e153 = uniforms.progress;
    let _e157 = uniforms.progress;
    g_2 = ((_e151 * smoothstep(0f, 0.04f, _e153)) * (1f - smoothstep(0.96f, 1f, _e157)));
    let _e162 = uniforms.progress;
    T = (_e162 * 13f);
    let _e164 = T;
    s = floor(_e164);
    let _e166 = T;
    let _e167 = s;
    f = smoothstep(0.08f, 0.92f, (_e166 - _e167));
    let _e170 = st;
    cell = min(floor((_e170 * vec2<f32>(4f, 3f))), vec2<f32>(3f, 2f));
    let _e174 = st;
    let _e176 = cell;
    q_3 = ((_e174 * vec2<f32>(4f, 3f)) - _e176);
    let _e179 = cell[1u];
    let _e182 = cell[0u];
    param_1 = ((_e179 * 4f) + _e182);
    let _e184 = pathIndex((&param_1));
    j = _e184;
    let _e185 = j;
    let _e186 = s;
    if (_e185 > _e186) {
        let _e188 = (*uv_2);
        param_2 = _e188;
        let _e189 = getFromColor((&param_2));
        param_3 = _e189;
        let _e190 = q_3;
        param_4 = _e190;
        let _e191 = cellSize_2;
        param_5 = _e191;
        let _e192 = g_2;
        param_6 = _e192;
        param_7 = 1f;
        let _e193 = tile((&param_3), (&param_4), (&param_5), (&param_6), (&param_7));
        col = _e193;
    } else {
        let _e194 = j;
        let _e196 = s;
        if ((_e194 + 1f) < _e196) {
            let _e198 = (*uv_2);
            param_8 = _e198;
            let _e199 = getToColor((&param_8));
            param_9 = _e199;
            let _e200 = q_3;
            param_10 = _e200;
            let _e201 = cellSize_2;
            param_11 = _e201;
            let _e202 = g_2;
            param_12 = _e202;
            param_13 = 1f;
            let _e203 = tile((&param_9), (&param_10), (&param_11), (&param_12), (&param_13));
            col = _e203;
        } else {
            let _e204 = q_3;
            param_14 = _e204;
            let _e205 = cellSize_2;
            param_15 = _e205;
            let _e206 = emptySlot((&param_14), (&param_15));
            col = _e206;
        }
    }
    let _e207 = s;
    if (_e207 < 0.5f) {
        param_16 = 0f;
        let _e209 = pathCell((&param_16));
        param_17 = _e209;
        let _e210 = cellPos((&param_17));
        c0_ = _e210;
        let _e211 = f;
        k_2 = (1f - _e211);
        let _e213 = st;
        let _e215 = c0_;
        let _e219 = k_2;
        lq = (((((_e213 * vec2<f32>(4f, 3f)) - _e215) - vec2(0.5f)) / vec2(max(_e219, 0.0001f))) + vec2(0.5f));
        let _e225 = lq;
        param_18 = _e225;
        let _e226 = inside((&param_18));
        if _e226 {
            let _e227 = c0_;
            let _e228 = lq;
            param_19 = (_e227 + _e228);
            let _e230 = frameUv((&param_19));
            param_20 = _e230;
            let _e231 = getFromColor((&param_20));
            let _e232 = cellSize_2;
            let _e233 = k_2;
            let _e235 = f;
            param_21 = _e231;
            let _e238 = lq;
            param_22 = _e238;
            param_23 = (_e232 * _e233);
            let _e239 = g_2;
            param_24 = _e239;
            param_25 = (1f + (0.3f * _e235));
            let _e240 = tile((&param_21), (&param_22), (&param_23), (&param_24), (&param_25));
            col = _e240;
        }
    } else {
        let _e241 = s;
        if (_e241 < 11.5f) {
            let _e243 = s;
            param_26 = _e243;
            let _e244 = pathCell((&param_26));
            param_27 = _e244;
            let _e245 = cellPos((&param_27));
            src = _e245;
            let _e246 = s;
            param_28 = (_e246 - 1f);
            let _e248 = pathCell((&param_28));
            param_29 = _e248;
            let _e249 = cellPos((&param_29));
            dst = _e249;
            let _e250 = T;
            let _e251 = s;
            x = (_e250 - _e251);
            let _e253 = st;
            let _e255 = src;
            let _e256 = dst;
            let _e257 = x;
            lq_1 = ((_e253 * vec2<f32>(4f, 3f)) - mix(_e255, _e256, vec2(smoothstep(0f, 0.6f, _e257))));
            let _e262 = lq_1;
            param_30 = _e262;
            let _e263 = inside((&param_30));
            if _e263 {
                let _e264 = dst;
                let _e265 = src;
                ax = abs((_e264 - _e265));
                let _e268 = x;
                cs = cos((3.1415927f * smoothstep(0.45f, 1f, _e268)));
                let _e272 = lq_1;
                let _e275 = ax;
                along = dot((_e272 - vec2(0.5f)), _e275);
                let _e277 = along;
                let _e278 = cs;
                u = (_e277 / max(abs(_e278), 0.0001f));
                let _e282 = u;
                if (abs(_e282) <= 0.5f) {
                    let _e285 = lq_1;
                    let _e286 = ax;
                    let _e287 = cs;
                    if (_e287 > 0f) {
                        let _e289 = u;
                        local_6 = _e289;
                    } else {
                        let _e290 = u;
                        local_6 = -(_e290);
                    }
                    let _e292 = local_6;
                    let _e293 = along;
                    tq = (_e285 + (_e286 * (_e292 - _e293)));
                    let _e297 = cs;
                    if (_e297 > 0f) {
                        let _e299 = src;
                        let _e300 = tq;
                        param_31 = (_e299 + _e300);
                        let _e302 = frameUv((&param_31));
                        param_32 = _e302;
                        let _e303 = getFromColor((&param_32));
                        local_7 = _e303;
                    } else {
                        let _e304 = dst;
                        let _e305 = tq;
                        param_33 = (_e304 + _e305);
                        let _e307 = frameUv((&param_33));
                        param_34 = _e307;
                        let _e308 = getToColor((&param_34));
                        local_7 = _e308;
                    }
                    let _e309 = local_7;
                    c_1 = _e309;
                    let _e310 = cs;
                    let _e314 = c_1;
                    param_35 = _e314;
                    let _e315 = tq;
                    param_36 = _e315;
                    let _e316 = cellSize_2;
                    param_37 = _e316;
                    let _e317 = g_2;
                    param_38 = _e317;
                    param_39 = (0.55f + (0.45f * abs(_e310)));
                    let _e318 = tile((&param_35), (&param_36), (&param_37), (&param_38), (&param_39));
                    col = _e318;
                }
            }
        } else {
            let _e319 = s;
            if (_e319 < 12.5f) {
                param_40 = 11f;
                let _e321 = pathCell((&param_40));
                param_41 = _e321;
                let _e322 = cellPos((&param_41));
                cl = _e322;
                let _e323 = f;
                k_3 = mix(1.25f, 1f, _e323);
                let _e325 = st;
                let _e327 = cl;
                let _e331 = k_3;
                lq_2 = (((((_e325 * vec2<f32>(4f, 3f)) - _e327) - vec2(0.5f)) / vec2(_e331)) + vec2(0.5f));
                let _e336 = lq_2;
                param_42 = _e336;
                let _e337 = inside((&param_42));
                if _e337 {
                    let _e338 = col;
                    let _e339 = cl;
                    let _e340 = lq_2;
                    param_43 = (_e339 + _e340);
                    let _e342 = frameUv((&param_43));
                    param_44 = _e342;
                    let _e343 = getToColor((&param_44));
                    let _e344 = cellSize_2;
                    let _e345 = k_3;
                    param_45 = _e343;
                    let _e347 = lq_2;
                    param_46 = _e347;
                    param_47 = (_e344 * _e345);
                    let _e348 = g_2;
                    param_48 = _e348;
                    param_49 = 1f;
                    let _e349 = tile((&param_45), (&param_46), (&param_47), (&param_48), (&param_49));
                    let _e350 = f;
                    col = mix(_e338, _e349, vec4(_e350));
                }
            }
        }
    }
    let _e353 = col;
    return _e353;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.groove = params.groove;
    uniforms.tray = params.tray;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
