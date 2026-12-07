// Adapted from gl-transitions@3.7.0 (Ladle)
struct Params {
    pours: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    pours: f32,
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

fn hash11(p: ptr<function, f32>) -> f32 {
    let _e41 = (*p);
    (*p) = fract((_e41 * 0.1031f));
    let _e44 = (*p);
    let _e46 = (*p);
    (*p) = (_e46 * (_e44 + 33.33f));
    let _e48 = (*p);
    let _e49 = (*p);
    let _e51 = (*p);
    (*p) = (_e51 * (_e48 + _e49));
    let _e53 = (*p);
    return fract(_e53);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p_1: vec2<f32>;
    var n: f32;
    var acc: vec4<f32>;
    var T: f32;
    var i: i32;
    var k: f32;
    var last: bool;
    var t0_: f32;
    var s: f32;
    var local: f32;
    var local_1: f32;
    var c: vec2<f32>;
    var param: f32;
    var far: vec2<f32>;
    var rmax: f32;
    var local_2: f32;
    var param_1: f32;
    var r: f32;
    var d: vec2<f32>;
    var l: f32;
    var a: f32;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;

    let _e65 = (*uv_2)[0u];
    let _e67 = uniforms.ratio;
    let _e70 = (*uv_2)[1u];
    p_1 = vec2<f32>((_e65 * _e67), _e70);
    let _e73 = uniforms.pours;
    n = clamp(floor(_e73), 1f, 9f);
    acc = vec4<f32>(0f, 0f, 0f, 0f);
    T = 1f;
    i = 0i;
    loop {
        let _e76 = i;
        if (_e76 < 9i) {
            let _e78 = i;
            k = f32((8i - _e78));
            let _e81 = k;
            let _e82 = n;
            if (_e81 < _e82) {
                let _e84 = k;
                let _e85 = n;
                last = (_e84 == (_e85 - 1f));
                let _e88 = k;
                let _e90 = n;
                t0_ = ((0.72f * _e88) / _e90);
                let _e93 = uniforms.progress;
                let _e94 = t0_;
                let _e96 = last;
                if _e96 {
                    let _e97 = t0_;
                    local = (1f - _e97);
                } else {
                    local = 0.3f;
                }
                let _e99 = local;
                s = clamp(((_e93 - _e94) / _e99), 0f, 1f);
                let _e102 = last;
                if _e102 {
                    let _e103 = s;
                    let _e104 = s;
                    let _e106 = s;
                    local_1 = ((_e103 * _e104) * (3f - (2f * _e106)));
                } else {
                    let _e110 = s;
                    let _e112 = s;
                    let _e115 = s;
                    local_1 = (1f - (((1f - _e110) * (1f - _e112)) * (1f - _e115)));
                }
                let _e119 = local_1;
                s = _e119;
                let _e120 = k;
                let _e127 = uniforms.ratio;
                let _e129 = k;
                let _e132 = k;
                param = (_e132 + 3f);
                let _e134 = hash11((&param));
                c = vec2<f32>(((0.15f + (0.7f * fract((0.31f + (_e120 * 0.618f))))) * _e127), (0.18f + (0.64f * fract(((0.77f + (_e129 * 0.4142f)) + (0.2f * _e134))))));
                let _e141 = c;
                let _e143 = uniforms.ratio;
                let _e145 = c;
                far = max(_e141, (vec2<f32>(_e143, 1f) - _e145));
                let _e148 = last;
                if _e148 {
                    let _e149 = far;
                    local_2 = (length(_e149) * 1.08f);
                } else {
                    let _e152 = k;
                    param_1 = ((_e152 * 5.7f) + 2f);
                    let _e155 = hash11((&param_1));
                    let _e158 = k;
                    let _e160 = n;
                    local_2 = ((0.13f + (0.1f * _e155)) + ((0.12f * _e158) / _e160));
                }
                let _e163 = local_2;
                rmax = _e163;
                let _e164 = rmax;
                let _e165 = s;
                r = (_e164 * _e165);
                let _e167 = p_1;
                let _e168 = c;
                d = (_e167 - _e168);
                let _e170 = d;
                l = length(_e170);
                let _e172 = r;
                let _e174 = r;
                let _e175 = l;
                let _e178 = r;
                a = ((1f - smoothstep((_e172 - 0.004f), _e174, _e175)) * step(0.0005f, _e178));
                let _e181 = T;
                let _e182 = a;
                let _e185 = p_1[0u];
                let _e187 = uniforms.ratio;
                let _e190 = p_1[1u];
                param_2 = vec2<f32>((_e185 / _e187), _e190);
                let _e192 = getToColor((&param_2));
                let _e194 = acc;
                acc = (_e194 + (_e192 * (_e181 * _e182)));
                let _e196 = a;
                let _e198 = T;
                T = (_e198 * (1f - _e196));
                let _e200 = c;
                let _e201 = d;
                let _e202 = r;
                let _e203 = r;
                let _e205 = l;
                let _e206 = l;
                p_1 = (_e200 + (_e201 * sqrt(max(0f, (1f - ((_e202 * _e203) / max((_e205 * _e206), 0.000001f)))))));
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e215 = i;
            i = (_e215 + 1i);
        }
    }
    let _e217 = acc;
    let _e218 = T;
    let _e220 = p_1[0u];
    let _e222 = uniforms.ratio;
    let _e225 = p_1[1u];
    param_3 = vec2<f32>((_e220 / _e222), _e225);
    let _e227 = getFromColor((&param_3));
    return (_e217 + (_e227 * _e218));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.pours = params.pours;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
