// Adapted from gl-transitions@3.7.0 (Primitives)
struct Params {
    lag: f32,
    color1: vec4<f32>,
    color2: vec4<f32>,
    color3: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    lag: f32,
    color1_: vec4<f32>,
    color2_: vec4<f32>,
    color3_: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn shape(p: ptr<function, vec2<f32>>, kind: ptr<function, f32>, r: ptr<function, f32>, a: ptr<function, f32>) -> f32 {
    var c: f32;
    var s: f32;
    var d: vec2<f32>;

    let _e65 = (*a);
    c = cos(_e65);
    let _e67 = (*a);
    s = sin(_e67);
    let _e69 = c;
    let _e71 = (*p)[0u];
    let _e73 = s;
    let _e75 = (*p)[1u];
    let _e78 = c;
    let _e80 = (*p)[1u];
    let _e82 = s;
    let _e84 = (*p)[0u];
    (*p) = vec2<f32>(((_e69 * _e71) + (_e73 * _e75)), ((_e78 * _e80) - (_e82 * _e84)));
    let _e88 = (*kind);
    if (_e88 < 0.5f) {
        let _e90 = (*p);
        let _e92 = (*r);
        return (length(_e90) - _e92);
    }
    let _e94 = (*kind);
    if (_e94 < 1.5f) {
        let _e96 = (*p);
        let _e98 = (*r);
        d = (abs(_e96) - vec2((_e98 * 0.86f)));
        let _e102 = d;
        let _e107 = d[0u];
        let _e109 = d[1u];
        return (length(max(_e102, vec2(0f))) + min(max(_e107, _e109), 0f));
    }
    let _e113 = (*r);
    let _e116 = (*p)[1u];
    (*p)[1u] = (_e116 + (_e113 * 0.25f));
    let _e120 = (*p)[0u];
    (*p)[0u] = abs(_e120);
    let _e124 = (*p)[0u];
    let _e127 = (*p)[1u];
    let _e131 = (*p)[1u];
    let _e134 = (*r);
    return (max(((_e124 * 0.866f) + (_e127 * 0.5f)), -(_e131)) - (_e134 * 0.6f));
}

fn pop(t: ptr<function, f32>, last: ptr<function, bool>) -> f32 {
    var u: f32;
    var local: f32;

    let _e62 = (*t);
    (*t) = clamp(_e62, 0f, 1f);
    let _e64 = (*t);
    u = (_e64 - 1f);
    let _e66 = (*last);
    if _e66 {
        let _e67 = (*t);
        let _e68 = (*t);
        let _e70 = (*t);
        local = ((_e67 * _e68) * (3f - (2f * _e70)));
    } else {
        let _e74 = u;
        let _e75 = u;
        let _e77 = u;
        local = (1f + ((_e74 * _e75) * ((2.7f * _e77) + 1.7f)));
    }
    let _e82 = local;
    return _e82;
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

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var asp: vec2<f32>;
    var p_1: vec2<f32>;
    var c_1: vec4<f32>;
    var param: vec2<f32>;
    var b: vec4<f32>;
    var param_1: vec2<f32>;
    var big: f32;
    var shortSide: f32;
    var longSide: f32;
    var i: i32;
    var f: f32;
    var s_1: vec3<f32>;
    var local_1: vec3<f32>;
    var local_2: vec3<f32>;
    var local_3: vec3<f32>;
    var local_4: vec3<f32>;
    var local_5: vec3<f32>;
    var local_6: vec3<f32>;
    var o: vec2<f32>;
    var local_7: vec2<f32>;
    var size: f32;
    var local_8: f32;
    var kind_1: f32;
    var last_1: bool;
    var start: f32;
    var local_9: f32;
    var l: f32;
    var local_10: f32;
    var dur: f32;
    var local_11: f32;
    var spin: f32;
    var col: vec4<f32>;
    var local_12: vec4<f32>;
    var local_13: vec4<f32>;
    var e: f32;
    var param_2: f32;
    var param_3: bool;
    var d_1: f32;
    var param_4: vec2<f32>;
    var param_5: f32;
    var param_6: f32;
    var param_7: f32;
    var param_8: f32;
    var param_9: bool;
    var param_10: vec2<f32>;
    var param_11: f32;
    var param_12: f32;
    var param_13: f32;

    let _e108 = uniforms.ratio;
    asp = vec2<f32>(_e108, 1f);
    let _e110 = (*uv_2);
    let _e113 = asp;
    p_1 = ((_e110 - vec2(0.5f)) * _e113);
    let _e115 = (*uv_2);
    param = _e115;
    let _e116 = getFromColor((&param));
    c_1 = _e116;
    let _e117 = (*uv_2);
    param_1 = _e117;
    let _e118 = getToColor((&param_1));
    b = _e118;
    let _e119 = asp;
    big = ((0.5f * length(_e119)) + 0.06f);
    let _e124 = uniforms.ratio;
    shortSide = min(_e124, 1f);
    let _e127 = uniforms.ratio;
    let _e129 = uniforms.ratio;
    longSide = max(_e127, (1f / _e129));
    i = 0i;
    loop {
        let _e132 = i;
        if (_e132 < 7i) {
            let _e134 = i;
            f = f32(_e134);
            let _e136 = i;
            if (_e136 == 0i) {
                local_1 = vec3<f32>(-0.42f, 0.14f, 0.24f);
            } else {
                let _e138 = i;
                if (_e138 == 1i) {
                    local_2 = vec3<f32>(0.36f, -0.18f, 0.22f);
                } else {
                    let _e140 = i;
                    if (_e140 == 2i) {
                        local_3 = vec3<f32>(0.04f, 0.24f, 0.28f);
                    } else {
                        let _e142 = i;
                        if (_e142 == 3i) {
                            local_4 = vec3<f32>(0.62f, 0.28f, 0.2f);
                        } else {
                            let _e144 = i;
                            if (_e144 == 4i) {
                                local_5 = vec3<f32>(-0.56f, -0.3f, 0.24f);
                            } else {
                                let _e146 = i;
                                if (_e146 == 5i) {
                                    local_6 = vec3<f32>(0.16f, -0.3f, 0.3f);
                                } else {
                                    let _e148 = big;
                                    local_6 = vec3<f32>(0f, 0f, _e148);
                                }
                                let _e150 = local_6;
                                local_5 = _e150;
                            }
                            let _e151 = local_5;
                            local_4 = _e151;
                        }
                        let _e152 = local_4;
                        local_3 = _e152;
                    }
                    let _e153 = local_3;
                    local_2 = _e153;
                }
                let _e154 = local_2;
                local_1 = _e154;
            }
            let _e155 = local_1;
            s_1 = _e155;
            let _e156 = s_1;
            let _e158 = longSide;
            let _e162 = shortSide;
            o = ((_e156.xy * vec2<f32>((_e158 / 1.78f), 1f)) * _e162);
            let _e165 = uniforms.ratio;
            if (_e165 < 1f) {
                let _e167 = o;
                local_7 = _e167.yx;
            } else {
                let _e169 = o;
                local_7 = _e169;
            }
            let _e170 = local_7;
            o = _e170;
            let _e171 = i;
            if (_e171 == 6i) {
                let _e173 = big;
                local_8 = _e173;
            } else {
                let _e175 = s_1[2u];
                let _e176 = shortSide;
                local_8 = (_e175 * _e176);
            }
            let _e178 = local_8;
            size = _e178;
            let _e179 = f;
            kind_1 = (_e179 - (floor((_e179 / 3f)) * 3f));
            let _e184 = i;
            last_1 = (_e184 == 6i);
            let _e186 = last_1;
            if _e186 {
                local_9 = 0.6f;
            } else {
                let _e187 = f;
                local_9 = (0.1f * _e187);
            }
            let _e189 = local_9;
            start = _e189;
            let _e190 = last_1;
            if _e190 {
                let _e192 = uniforms.lag;
                local_10 = (0.5f * _e192);
            } else {
                let _e195 = uniforms.lag;
                local_10 = _e195;
            }
            let _e196 = local_10;
            l = _e196;
            let _e197 = last_1;
            if _e197 {
                let _e198 = l;
                local_11 = (0.4f - _e198);
            } else {
                local_11 = 0.26f;
            }
            let _e200 = local_11;
            dur = _e200;
            let _e201 = f;
            spin = ((((_e201 - (floor((_e201 / 2f)) * 2f)) * 2f) - 1f) * 1.2f);
            let _e209 = i;
            let _e211 = i;
            let _e214 = i;
            if (((_e209 == 0i) || (_e211 == 3i)) || (_e214 == 6i)) {
                let _e218 = uniforms.color1_;
                local_12 = _e218;
            } else {
                let _e219 = i;
                let _e221 = i;
                if ((_e219 == 1i) || (_e221 == 4i)) {
                    let _e225 = uniforms.color2_;
                    local_13 = _e225;
                } else {
                    let _e227 = uniforms.color3_;
                    local_13 = _e227;
                }
                let _e228 = local_13;
                local_12 = _e228;
            }
            let _e229 = local_12;
            col = _e229;
            let _e231 = uniforms.progress;
            let _e232 = start;
            let _e234 = dur;
            param_2 = ((_e231 - _e232) / _e234);
            let _e236 = last_1;
            param_3 = _e236;
            let _e237 = pop((&param_2), (&param_3));
            e = _e237;
            let _e238 = p_1;
            let _e239 = o;
            let _e241 = size;
            let _e242 = e;
            let _e244 = spin;
            let _e245 = e;
            param_4 = (_e238 - _e239);
            let _e248 = kind_1;
            param_5 = _e248;
            param_6 = mix(-0.006f, _e241, _e242);
            param_7 = (_e244 * (1f - _e245));
            let _e249 = shape((&param_4), (&param_5), (&param_6), (&param_7));
            d_1 = _e249;
            let _e250 = c_1;
            let _e251 = col;
            let _e252 = d_1;
            c_1 = mix(_e250, _e251, vec4((1f - smoothstep(-0.003f, 0.003f, _e252))));
            let _e258 = uniforms.progress;
            let _e259 = start;
            let _e261 = l;
            let _e263 = dur;
            param_8 = (((_e258 - _e259) - _e261) / _e263);
            let _e265 = last_1;
            param_9 = _e265;
            let _e266 = pop((&param_8), (&param_9));
            e = _e266;
            let _e267 = p_1;
            let _e268 = o;
            let _e270 = size;
            let _e271 = e;
            let _e273 = spin;
            let _e274 = e;
            param_10 = (_e267 - _e268);
            let _e277 = kind_1;
            param_11 = _e277;
            param_12 = mix(-0.006f, _e270, _e271);
            param_13 = (_e273 * (1f - _e274));
            let _e278 = shape((&param_10), (&param_11), (&param_12), (&param_13));
            d_1 = _e278;
            let _e279 = c_1;
            let _e280 = b;
            let _e281 = d_1;
            c_1 = mix(_e279, _e280, vec4((1f - smoothstep(-0.003f, 0.003f, _e281))));
            continue;
        } else {
            break;
        }
        continuing {
            let _e286 = i;
            i = (_e286 + 1i);
        }
    }
    let _e288 = c_1;
    return _e288;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.lag = params.lag;
    uniforms.color1_ = params.color1;
    uniforms.color2_ = params.color2;
    uniforms.color3_ = params.color3;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
