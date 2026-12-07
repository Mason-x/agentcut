// Adapted from gl-transitions@3.7.0 (Somersault)
struct Params {
    lines: f32,
    line_color: vec4<f32>,
    glow: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    lines: f32,
    lineColor: vec4<f32>,
    glow: f32,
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

fn fib(k: ptr<function, i32>) -> f32 {
    var local: f32;
    var local_1: f32;
    var local_2: f32;
    var local_3: f32;

    let _e66 = (*k);
    if (_e66 < 2i) {
        local = 1f;
    } else {
        let _e68 = (*k);
        if (_e68 == 2i) {
            local_1 = 2f;
        } else {
            let _e70 = (*k);
            if (_e70 == 3i) {
                local_2 = 3f;
            } else {
                let _e72 = (*k);
                if (_e72 == 4i) {
                    local_3 = 5f;
                } else {
                    let _e74 = (*k);
                    local_3 = select(13f, 8f, (_e74 == 5i));
                }
                let _e77 = local_3;
                local_2 = _e77;
            }
            let _e78 = local_2;
            local_1 = _e78;
        }
        let _e79 = local_1;
        local = _e79;
    }
    let _e80 = local;
    return _e80;
}

fn quadrant(k_1: ptr<function, i32>) -> vec2<f32> {
    var local_4: vec2<f32>;
    var local_5: vec2<f32>;
    var local_6: vec2<f32>;
    var local_7: vec2<f32>;

    let _e66 = (*k_1);
    if (_e66 == 1i) {
        local_4 = vec2<f32>(-1f, 1f);
    } else {
        let _e68 = (*k_1);
        if (_e68 == 2i) {
            local_5 = vec2<f32>(-1f, -1f);
        } else {
            let _e70 = (*k_1);
            if (_e70 == 3i) {
                local_6 = vec2<f32>(1f, -1f);
            } else {
                let _e72 = (*k_1);
                if (_e72 == 4i) {
                    local_7 = vec2<f32>(1f, 1f);
                } else {
                    let _e74 = (*k_1);
                    local_7 = select(vec2<f32>(-1f, -1f), vec2<f32>(-1f, 1f), vec2((_e74 == 5i)));
                }
                let _e78 = local_7;
                local_6 = _e78;
            }
            let _e79 = local_6;
            local_5 = _e79;
        }
        let _e80 = local_5;
        local_4 = _e80;
    }
    let _e81 = local_4;
    return _e81;
}

fn corner(k_2: ptr<function, i32>) -> vec2<f32> {
    var local_8: vec2<f32>;
    var local_9: vec2<f32>;
    var local_10: vec2<f32>;
    var local_11: vec2<f32>;

    let _e66 = (*k_2);
    if (_e66 == 1i) {
        local_8 = vec2<f32>(1f, 0f);
    } else {
        let _e68 = (*k_2);
        if (_e68 == 2i) {
            local_9 = vec2<f32>(2f, 1f);
        } else {
            let _e70 = (*k_2);
            if (_e70 == 3i) {
                local_10 = vec2<f32>(0f, 3f);
            } else {
                let _e72 = (*k_2);
                if (_e72 == 4i) {
                    local_11 = vec2<f32>(-3f, 0f);
                } else {
                    let _e74 = (*k_2);
                    local_11 = select(vec2<f32>(10f, 3f), vec2<f32>(2f, -5f), vec2((_e74 == 5i)));
                }
                let _e78 = local_11;
                local_10 = _e78;
            }
            let _e79 = local_10;
            local_9 = _e79;
        }
        let _e80 = local_9;
        local_8 = _e80;
    }
    let _e81 = local_8;
    return _e81;
}

fn tiled(k_3: ptr<function, i32>) -> vec4<f32> {
    var local_12: vec4<f32>;
    var local_13: vec4<f32>;
    var local_14: vec4<f32>;
    var local_15: vec4<f32>;

    let _e66 = (*k_3);
    if (_e66 == 1i) {
        local_12 = vec4<f32>(0f, 1f, 0f, 1f);
    } else {
        let _e68 = (*k_3);
        if (_e68 == 2i) {
            local_13 = vec4<f32>(0f, 2f, 0f, 1f);
        } else {
            let _e70 = (*k_3);
            if (_e70 == 3i) {
                local_14 = vec4<f32>(0f, 2f, 0f, 3f);
            } else {
                let _e72 = (*k_3);
                if (_e72 == 4i) {
                    local_15 = vec4<f32>(-3f, 2f, 0f, 3f);
                } else {
                    let _e74 = (*k_3);
                    local_15 = select(vec4<f32>(-3f, 10f, -5f, 3f), vec4<f32>(-3f, 2f, -5f, 3f), vec4((_e74 == 5i)));
                }
                let _e78 = local_15;
                local_14 = _e78;
            }
            let _e79 = local_14;
            local_13 = _e79;
        }
        let _e80 = local_13;
        local_12 = _e80;
    }
    let _e81 = local_12;
    return _e81;
}

fn box(p: ptr<function, vec2<f32>>, r: ptr<function, vec4<f32>>) -> f32 {
    var a: vec2<f32>;

    let _e64 = (*p);
    let _e65 = (*r);
    let _e68 = (*r);
    let _e70 = (*p);
    a = min((_e64 - _e65.xz), (_e68.yw - _e70));
    let _e74 = a[0u];
    let _e76 = a[1u];
    return min(_e74, _e76);
}

fn ease(t: ptr<function, f32>) -> f32 {
    let _e62 = (*t);
    (*t) = clamp(_e62, 0f, 1f);
    let _e64 = (*t);
    let _e65 = (*t);
    let _e67 = (*t);
    return ((_e64 * _e65) * (3f - (2f * _e67)));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var wide: bool;
    var aspect: f32;
    var local_16: f32;
    var f: vec2<f32>;
    var local_17: vec2<f32>;
    var span: f32;
    var L: vec2<f32>;
    var T: f32;
    var t0_: f32;
    var s0_: f32;
    var param: f32;
    var d0_: f32;
    var param_1: vec2<f32>;
    var param_2: vec4<f32>;
    var inside: f32;
    var edge: f32;
    var moving: f32;
    var start: f32;
    var k_4: i32;
    var dur: f32;
    var t_1: f32;
    var dl: f32;
    var param_3: i32;
    var param_4: vec2<f32>;
    var param_5: vec4<f32>;
    var e: f32;
    var param_6: f32;
    var a_1: f32;
    var d: vec2<f32>;
    var param_7: i32;
    var param_8: i32;
    var s: f32;
    var param_9: i32;
    var param_10: i32;
    var dm: f32;
    var param_11: vec2<f32>;
    var param_12: vec4<f32>;
    var a_2: vec4<f32>;
    var param_13: vec2<f32>;
    var b: vec4<f32>;
    var param_14: vec2<f32>;
    var c: vec4<f32>;
    var fade: f32;

    let _e106 = uniforms.ratio;
    wide = (_e106 >= 1f);
    let _e108 = wide;
    if _e108 {
        let _e110 = uniforms.ratio;
        local_16 = _e110;
    } else {
        let _e112 = uniforms.ratio;
        local_16 = (1f / _e112);
    }
    let _e114 = local_16;
    aspect = _e114;
    let _e115 = wide;
    if _e115 {
        let _e116 = (*uv_2);
        local_17 = _e116.yx;
    } else {
        let _e118 = (*uv_2);
        local_17 = _e118;
    }
    let _e119 = local_17;
    f = _e119;
    let _e120 = aspect;
    span = min(21f, (13f * _e120));
    let _e123 = f;
    let _e126 = span;
    let _e127 = aspect;
    let _e129 = span;
    L = (vec2<f32>(3.5f, 5.5f) + ((_e123 - vec2(0.5f)) * vec2<f32>((_e126 / _e127), _e129)));
    let _e134 = uniforms.progress;
    T = (_e134 * 5.84f);
    let _e136 = T;
    t0_ = clamp((_e136 / 0.4f), 0f, 1f);
    let _e139 = t0_;
    param = _e139;
    let _e140 = ease((&param));
    s0_ = ((_e140 * 0.52f) - 0.02f);
    let _e143 = s0_;
    let _e145 = s0_;
    let _e147 = s0_;
    let _e149 = s0_;
    let _e152 = L;
    param_1 = _e152;
    param_2 = vec4<f32>((0.5f - _e143), (0.5f + _e145), (0.5f - _e147), (0.5f + _e149));
    let _e153 = box((&param_1), (&param_2));
    d0_ = _e153;
    let _e154 = d0_;
    inside = smoothstep(-0.02f, 0.02f, _e154);
    let _e156 = s0_;
    let _e159 = d0_;
    edge = (clamp((_e156 * 4f), 0f, 1f) * (1f - smoothstep(0f, 0.03f, abs(_e159))));
    let _e164 = t0_;
    let _e166 = d0_;
    moving = ((1f - _e164) * step(0f, _e166));
    start = 0.4f;
    k_4 = 1i;
    loop {
        let _e169 = k_4;
        if (_e169 < 7i) {
            let _e171 = k_4;
            let _e172 = k_4;
            dur = (0.3f + (0.04f * f32((_e171 * _e172))));
            let _e177 = T;
            let _e178 = start;
            let _e180 = dur;
            t_1 = ((_e177 - _e178) / _e180);
            let _e182 = dur;
            let _e183 = start;
            start = (_e183 + _e182);
            let _e185 = t_1;
            if (_e185 > 0f) {
                let _e187 = k_4;
                param_3 = _e187;
                let _e188 = tiled((&param_3));
                let _e189 = L;
                param_4 = _e189;
                param_5 = _e188;
                let _e190 = box((&param_4), (&param_5));
                dl = _e190;
                let _e191 = inside;
                let _e192 = dl;
                inside = max(_e191, smoothstep(-0.04f, 0f, _e192));
                let _e195 = edge;
                let _e196 = dl;
                edge = max(_e195, (1f - smoothstep(0f, 0.03f, abs(_e196))));
                let _e201 = t_1;
                param_6 = _e201;
                let _e202 = ease((&param_6));
                e = _e202;
                let _e203 = e;
                a_1 = (-1.5707963f * _e203);
                let _e205 = L;
                let _e206 = k_4;
                param_7 = _e206;
                let _e207 = corner((&param_7));
                d = (_e205 - _e207);
                let _e209 = a_1;
                let _e212 = d[0u];
                let _e214 = a_1;
                let _e217 = d[1u];
                let _e220 = a_1;
                let _e224 = d[0u];
                let _e226 = a_1;
                let _e229 = d[1u];
                let _e233 = k_4;
                param_8 = _e233;
                let _e234 = quadrant((&param_8));
                d = (vec2<f32>(((cos(_e209) * _e212) + (sin(_e214) * _e217)), ((-(sin(_e220)) * _e224) + (cos(_e226) * _e229))) * _e234);
                let _e236 = k_4;
                param_9 = (_e236 - 1i);
                let _e238 = fib((&param_9));
                let _e239 = k_4;
                param_10 = _e239;
                let _e240 = fib((&param_10));
                let _e241 = e;
                s = mix(_e238, _e240, _e241);
                let _e243 = s;
                let _e244 = s;
                let _e246 = d;
                param_11 = _e246;
                param_12 = vec4<f32>(0f, _e243, 0f, _e244);
                let _e247 = box((&param_11), (&param_12));
                dm = _e247;
                let _e248 = inside;
                let _e249 = dm;
                inside = max(_e248, smoothstep(-0.04f, 0f, _e249));
                let _e252 = edge;
                let _e253 = dm;
                edge = max(_e252, (1f - smoothstep(0f, 0.03f, abs(_e253))));
                let _e258 = moving;
                let _e259 = t_1;
                let _e261 = t_1;
                let _e264 = dm;
                moving = max(_e258, (((4f * _e259) * (1f - _e261)) * step(0f, _e264)));
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e268 = k_4;
            k_4 = (_e268 + 1i);
        }
    }
    let _e270 = (*uv_2);
    param_13 = _e270;
    let _e271 = getFromColor((&param_13));
    a_2 = _e271;
    let _e272 = (*uv_2);
    param_14 = _e272;
    let _e273 = getToColor((&param_14));
    b = _e273;
    let _e274 = b;
    let _e277 = uniforms.glow;
    let _e278 = moving;
    let _e282 = mix(_e274.xyz, vec3<f32>(1f, 1f, 1f), vec3(((_e277 * _e278) * 0.6f)));
    b[0u] = _e282.x;
    b[1u] = _e282.y;
    b[2u] = _e282.z;
    let _e289 = a_2;
    let _e290 = b;
    let _e291 = inside;
    c = mix(_e289, _e290, vec4(_e291));
    let _e295 = uniforms.progress;
    fade = min(1f, ((1f - _e295) * 5f));
    let _e299 = c;
    let _e301 = uniforms.lineColor;
    let _e303 = uniforms.lines;
    let _e304 = edge;
    let _e306 = fade;
    return mix(_e299, _e301, vec4(((_e303 * _e304) * _e306)));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.lines = params.lines;
    uniforms.lineColor = params.line_color;
    uniforms.glow = params.glow;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
