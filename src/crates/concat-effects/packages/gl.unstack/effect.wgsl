// Adapted from gl-transitions@3.7.0 (Unstack)
struct Params {
    bands: f32,
    bounce: f32,
    slot: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    bands: i32,
    bounce: f32,
    slot: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn hump(s: ptr<function, f32>) -> f32 {
    let _e56 = (*s);
    let _e58 = (*s);
    return ((4f * _e56) * (1f - _e58));
}

fn dropOf(t0_: ptr<function, f32>) -> f32 {
    var t: f32;
    var s_1: f32;
    var h: f32;
    var local: f32;
    var param: f32;
    var param_1: f32;

    let _e63 = uniforms.progress;
    let _e64 = (*t0_);
    t = clamp((((_e63 - _e64) - 0.0935f) / 0.1f), 0f, 1f);
    let _e69 = t;
    if (_e69 < 0.62f) {
        let _e71 = t;
        let _e73 = t;
        return ((_e71 / 0.62f) * (_e73 / 0.62f));
    }
    let _e76 = t;
    s_1 = ((_e76 - 0.62f) / 0.38f);
    let _e79 = s_1;
    if (_e79 < 0.6f) {
        let _e81 = s_1;
        param = (_e81 / 0.6f);
        let _e83 = hump((&param));
        local = _e83;
    } else {
        let _e84 = s_1;
        param_1 = ((_e84 - 0.6f) / 0.4f);
        let _e87 = hump((&param_1));
        local = (0.3f * _e87);
    }
    let _e89 = local;
    h = _e89;
    let _e91 = uniforms.bounce;
    let _e94 = h;
    return (1f - ((0.2f * clamp(_e91, 0f, 1f)) * _e94));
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

fn box(v: ptr<function, f32>, a: ptr<function, f32>, b: ptr<function, f32>, soft: ptr<function, f32>) -> f32 {
    let _e59 = (*a);
    let _e60 = (*soft);
    let _e62 = (*a);
    let _e63 = (*soft);
    let _e65 = (*v);
    let _e67 = (*b);
    let _e68 = (*soft);
    let _e70 = (*b);
    let _e71 = (*soft);
    let _e73 = (*v);
    return (smoothstep((_e59 - _e60), (_e62 + _e63), _e65) * (1f - smoothstep((_e67 - _e68), (_e70 + _e71), _e73)));
}

fn pullOffset(u: ptr<function, f32>, r: ptr<function, f32>) -> f32 {
    let _e57 = (*r);
    let _e65 = (*u);
    let _e67 = (*u);
    return (((select(-1f, 1f, ((_e57 - (floor((_e57 / 2f)) * 2f)) < 0.5f)) * 1.3f) * _e65) * _e67);
}

fn pullPhase(t0_1: ptr<function, f32>) -> f32 {
    let _e57 = uniforms.progress;
    let _e58 = (*t0_1);
    return clamp(((_e57 - _e58) / 0.11f), 0f, 1f);
}

fn startTime(r_1: ptr<function, f32>, n: ptr<function, f32>) -> f32 {
    let _e57 = (*r_1);
    let _e59 = (*n);
    return (0.02f + ((_e57 * 0.7665f) / (_e59 - 1f)));
}

fn gl_hash(n_1: ptr<function, f32>) -> f32 {
    var p: vec2<f32>;

    let _e57 = (*n_1);
    p = fract((vec2(_e57) * vec2<f32>(0.1031f, 0.103f)));
    let _e61 = p;
    let _e62 = p;
    let _e67 = p;
    p = (_e67 + vec2(dot(_e61, (_e62.yx + vec2(33.33f)))));
    let _e71 = p[0u];
    let _e73 = p[1u];
    let _e76 = p[0u];
    return fract(((_e71 + _e73) * _e76));
}

fn rank(i: ptr<function, f32>, n_2: ptr<function, f32>) -> f32 {
    var r_2: f32;
    var hi: f32;
    var param_2: f32;
    var j: i32;
    var h_1: f32;
    var param_3: f32;
    var phi_184_: bool;
    var phi_185_: bool;

    r_2 = 0f;
    let _e63 = (*i);
    param_2 = (_e63 + 7f);
    let _e65 = gl_hash((&param_2));
    hi = _e65;
    j = 0i;
    loop {
        let _e66 = j;
        if (_e66 < 12i) {
            let _e68 = j;
            let _e70 = (*n_2);
            if (f32(_e68) >= _e70) {
                break;
            }
            let _e72 = j;
            param_3 = (f32(_e72) + 7f);
            let _e75 = gl_hash((&param_3));
            h_1 = _e75;
            let _e76 = h_1;
            let _e77 = hi;
            let _e78 = (_e76 < _e77);
            phi_185_ = _e78;
            if !(_e78) {
                let _e80 = h_1;
                let _e81 = hi;
                let _e82 = (_e80 == _e81);
                phi_184_ = _e82;
                if _e82 {
                    let _e83 = j;
                    let _e85 = (*i);
                    phi_184_ = (f32(_e83) < _e85);
                }
                let _e88 = phi_184_;
                phi_185_ = _e88;
            }
            let _e90 = phi_185_;
            if _e90 {
                let _e91 = r_2;
                r_2 = (_e91 + 1f);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e93 = j;
            j = (_e93 + 1i);
        }
    }
    let _e95 = r_2;
    return _e95;
}

fn count_u0028_() -> f32 {
    let _e56 = uniforms.bands;
    return clamp(f32(_e56), 2f, 12f);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var n_3: f32;
    var H: f32;
    var c: vec4<f32>;
    var covered: f32;
    var above: f32;
    var below: f32;
    var front: vec4<f32>;
    var frontA: f32;
    var shadow: f32;
    var D: f32;
    var floorY: f32;
    var k: i32;
    var j_1: f32;
    var b_1: f32;
    var y: f32;
    var u_1: f32;
    var r_3: f32;
    var t0_2: f32;
    var param_4: f32;
    var param_5: f32;
    var param_6: f32;
    var param_7: f32;
    var param_8: f32;
    var x: f32;
    var param_9: f32;
    var param_10: f32;
    var lift: f32;
    var off: f32;
    var grow: f32;
    var param_11: f32;
    var param_12: f32;
    var param_13: f32;
    var param_14: f32;
    var param_15: f32;
    var param_16: f32;
    var param_17: f32;
    var param_18: f32;
    var ly: f32;
    var ya: f32;
    var v_1: f32;
    var s0_: f32;
    var lo: f32;
    var hi_1: f32;
    var a_1: f32;
    var sum: vec4<f32>;
    var m: i32;
    var t_1: vec4<f32>;
    var param_19: vec2<f32>;
    var band: vec4<f32>;
    var e: f32;
    var m_1: f32;
    var img: vec4<f32>;
    var local_1: vec4<f32>;
    var param_20: vec2<f32>;
    var param_21: vec2<f32>;
    var param_22: f32;
    var gap: vec4<f32>;

    let _e113 = count_u0028_();
    n_3 = _e113;
    let _e114 = n_3;
    H = (1f / _e114);
    c = vec4<f32>(0f, 0f, 0f, 0f);
    covered = 0f;
    above = 1f;
    below = 1f;
    front = vec4<f32>(0f, 0f, 0f, 0f);
    frontA = 0f;
    shadow = 1f;
    D = 0f;
    floorY = 0f;
    k = 0i;
    loop {
        let _e116 = k;
        if (_e116 < 24i) {
            let _e118 = k;
            j_1 = f32(_e118);
            let _e120 = j_1;
            let _e121 = n_3;
            if (_e120 >= (2f * _e121)) {
                break;
            }
            let _e124 = j_1;
            let _e125 = D;
            let _e127 = H;
            b_1 = ((_e124 - _e125) * _e127);
            let _e130 = (*uv_2)[1u];
            let _e131 = b_1;
            y = (_e130 - _e131);
            u_1 = 0f;
            r_3 = 0f;
            t0_2 = 0f;
            let _e133 = j_1;
            let _e134 = n_3;
            if (_e133 < _e134) {
                let _e136 = j_1;
                param_4 = _e136;
                let _e137 = n_3;
                param_5 = _e137;
                let _e138 = rank((&param_4), (&param_5));
                r_3 = _e138;
                let _e139 = r_3;
                param_6 = _e139;
                let _e140 = n_3;
                param_7 = _e140;
                let _e141 = startTime((&param_6), (&param_7));
                t0_2 = _e141;
                let _e142 = t0_2;
                param_8 = _e142;
                let _e143 = pullPhase((&param_8));
                u_1 = _e143;
            }
            let _e144 = u_1;
            if (_e144 > 0f) {
                let _e146 = u_1;
                param_9 = _e146;
                let _e147 = r_3;
                param_10 = _e147;
                let _e148 = pullOffset((&param_9), (&param_10));
                x = _e148;
                let _e149 = u_1;
                lift = smoothstep(0f, 0.35f, _e149);
                let _e151 = H;
                let _e153 = lift;
                off = ((0.22f * _e151) * _e153);
                let _e155 = lift;
                grow = (1f + (0.08f * _e155));
                let _e158 = lift;
                let _e161 = (*uv_2)[0u];
                let _e162 = x;
                let _e164 = x;
                let _e166 = off;
                param_11 = ((_e161 - _e162) - ((sign(_e164) * _e166) * 0.4f));
                param_12 = 0f;
                param_13 = 1f;
                let _e170 = off;
                param_14 = _e170;
                let _e171 = box((&param_11), (&param_12), (&param_13), (&param_14));
                let _e174 = (*uv_2)[1u];
                let _e175 = off;
                let _e177 = b_1;
                let _e179 = H;
                let _e182 = H;
                let _e184 = grow;
                let _e186 = H;
                let _e188 = grow;
                param_15 = (((_e174 + _e175) - _e177) - (0.5f * _e179));
                param_16 = ((-0.5f * _e182) * _e184);
                param_17 = ((0.5f * _e186) * _e188);
                let _e190 = off;
                param_18 = _e190;
                let _e191 = box((&param_15), (&param_16), (&param_17), (&param_18));
                let _e194 = shadow;
                shadow = (_e194 * (1f - (((0.55f * _e158) * _e171) * _e191)));
                let _e196 = y;
                let _e197 = H;
                let _e200 = grow;
                let _e202 = H;
                ly = (((_e196 - (0.5f * _e197)) / _e200) + (0.5f * _e202));
                let _e205 = ly;
                let _e206 = H;
                let _e207 = ly;
                let _e210 = lift;
                ya = clamp(((min(_e205, (_e206 - _e207)) / ((0.0015f * _e210) + 0.00001f)) + 0.5f), 0f, 1f);
                let _e216 = x;
                let _e218 = u_1;
                v_1 = (sign(_e216) * max(min(((0.0312f * _e218) / 0.11f), 0.1f), 0.0015f));
                let _e225 = (*uv_2)[0u];
                let _e226 = x;
                s0_ = (_e225 - _e226);
                let _e228 = s0_;
                let _e229 = s0_;
                let _e230 = v_1;
                lo = min(_e228, (_e229 + _e230));
                let _e233 = s0_;
                let _e234 = s0_;
                let _e235 = v_1;
                hi_1 = max(_e233, (_e234 + _e235));
                let _e238 = ya;
                let _e239 = hi_1;
                let _e241 = lo;
                let _e246 = v_1;
                a_1 = ((_e238 * max((min(_e239, 1f) - max(_e241, 0f)), 0f)) / abs(_e246));
                let _e249 = a_1;
                if (_e249 > 0f) {
                    let _e251 = ly;
                    let _e252 = H;
                    ly = clamp(_e251, 0f, _e252);
                    sum = vec4<f32>(0f, 0f, 0f, 0f);
                    m = 0i;
                    loop {
                        let _e254 = m;
                        if (_e254 < 16i) {
                            let _e256 = lo;
                            let _e258 = hi_1;
                            let _e260 = m;
                            let _e265 = j_1;
                            let _e266 = H;
                            let _e268 = ly;
                            param_19 = vec2<f32>(mix(max(_e256, 0f), min(_e258, 1f), ((f32(_e260) + 0.5f) / 16f)), ((_e265 * _e266) + _e268));
                            let _e271 = getFromColor((&param_19));
                            t_1 = _e271;
                            let _e272 = t_1;
                            let _e275 = t_1[3u];
                            let _e276 = (_e272.xyz * _e275);
                            let _e278 = t_1[3u];
                            let _e283 = sum;
                            sum = (_e283 + vec4<f32>(_e276.x, _e276.y, _e276.z, _e278));
                            continue;
                        } else {
                            break;
                        }
                        continuing {
                            let _e285 = m;
                            m = (_e285 + 1i);
                        }
                    }
                    let _e287 = sum;
                    let _e290 = sum[3u];
                    let _e293 = (_e287.xyz / vec3(max(_e290, 0.000001f)));
                    let _e295 = sum[3u];
                    band = vec4<f32>(_e293.x, _e293.y, _e293.z, (_e295 / 16f));
                    let _e301 = lift;
                    let _e303 = H;
                    let _e305 = ly;
                    let _e306 = H;
                    let _e307 = ly;
                    let _e314 = band;
                    let _e316 = (_e314.xyz * (1f - ((0.3f * _e301) * (1f - smoothstep(0f, (0.2f * _e303), min(_e305, (_e306 - _e307)))))));
                    band[0u] = _e316.x;
                    band[1u] = _e316.y;
                    band[2u] = _e316.z;
                    let _e323 = front;
                    let _e324 = band;
                    let _e325 = frontA;
                    let _e327 = a_1;
                    front = mix(_e323, _e324, vec4(select(1f, _e327, (_e325 > 0f))));
                    let _e331 = a_1;
                    let _e332 = frontA;
                    let _e333 = a_1;
                    frontA = (_e331 + (_e332 * (1f - _e333)));
                }
            } else {
                let _e337 = b_1;
                let _e338 = floorY;
                e = (max(min(0.0015f, (0.5f * (_e337 - _e338))), 0f) + 0.000001f);
                let _e344 = y;
                let _e345 = e;
                let _e349 = y;
                let _e350 = H;
                m_1 = (clamp(((_e344 / _e345) + 1f), 0f, 1f) * step(_e349, _e350));
                let _e353 = m_1;
                if (_e353 > 0f) {
                    let _e355 = j_1;
                    let _e356 = n_3;
                    if (_e355 < _e356) {
                        let _e359 = (*uv_2)[0u];
                        let _e360 = j_1;
                        let _e361 = H;
                        let _e363 = y;
                        param_20 = vec2<f32>(_e359, ((_e360 * _e361) + max(_e363, 0f)));
                        let _e367 = getFromColor((&param_20));
                        local_1 = _e367;
                    } else {
                        let _e369 = (*uv_2)[0u];
                        let _e370 = j_1;
                        let _e371 = n_3;
                        let _e373 = H;
                        let _e375 = y;
                        param_21 = vec2<f32>(_e369, (((_e370 - _e371) * _e373) + max(_e375, 0f)));
                        let _e379 = getToColor((&param_21));
                        local_1 = _e379;
                    }
                    let _e380 = local_1;
                    img = _e380;
                    let _e381 = c;
                    let _e382 = img;
                    let _e383 = covered;
                    let _e385 = m_1;
                    c = mix(_e381, _e382, vec4(select(1f, _e385, (_e383 > 0f))));
                    let _e389 = covered;
                    let _e390 = m_1;
                    covered = max(_e389, _e390);
                }
                let _e392 = y;
                if (_e392 < 0f) {
                    let _e394 = above;
                    let _e395 = y;
                    above = min(_e394, -(_e395));
                }
                let _e398 = y;
                let _e399 = H;
                if (_e398 > _e399) {
                    let _e401 = below;
                    let _e402 = y;
                    let _e403 = H;
                    below = min(_e401, (_e402 - _e403));
                }
                let _e406 = b_1;
                let _e407 = H;
                floorY = (_e406 + _e407);
            }
            let _e409 = j_1;
            let _e410 = n_3;
            if (_e409 < _e410) {
                let _e412 = t0_2;
                param_22 = _e412;
                let _e413 = dropOf((&param_22));
                let _e414 = D;
                D = (_e414 + _e413);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e416 = k;
            k = (_e416 + 1i);
        }
    }
    let _e419 = uniforms.slot;
    gap = _e419;
    let _e420 = above;
    let _e422 = H;
    let _e428 = below;
    let _e430 = H;
    let _e437 = gap;
    let _e439 = (_e437.xyz * ((1f - (0.65f * exp((-(_e420) / (0.2f * _e422))))) * (1f - (0.35f * exp((-(_e428) / (0.1f * _e430)))))));
    gap[0u] = _e439.x;
    gap[1u] = _e439.y;
    gap[2u] = _e439.z;
    let _e446 = gap;
    let _e447 = c;
    let _e448 = covered;
    c = mix(_e446, _e447, vec4(_e448));
    let _e451 = shadow;
    let _e452 = c;
    let _e454 = (_e452.xyz * _e451);
    c[0u] = _e454.x;
    c[1u] = _e454.y;
    c[2u] = _e454.z;
    let _e461 = c;
    let _e462 = front;
    let _e463 = frontA;
    return mix(_e461, _e462, vec4(_e463));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.bands = i32(round(params.bands));
    uniforms.bounce = params.bounce;
    uniforms.slot = params.slot;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
