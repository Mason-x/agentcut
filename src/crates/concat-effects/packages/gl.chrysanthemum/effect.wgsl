// Adapted from gl-transitions@3.7.0 (Chrysanthemum)
struct Params {
    burst_size: f32,
    droop: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    burstSize: f32,
    droop: f32,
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

fn tauOf(r: ptr<function, f32>, R: ptr<function, f32>) -> f32 {
    var x: f32;
    var local: f32;

    let _e75 = (*r);
    let _e77 = (*R);
    x = (1f - ((0.982f * _e75) / _e77));
    let _e80 = x;
    if (_e80 > 0.018f) {
        let _e82 = x;
        local = (-(log(_e82)) / 4f);
    } else {
        local = 99f;
    }
    let _e86 = local;
    return _e86;
}

fn hash11(n: ptr<function, f32>) -> f32 {
    var p: vec2<f32>;

    let _e73 = (*n);
    p = fract((vec2(_e73) * vec2<f32>(0.1031f, 0.1103f)));
    let _e77 = p;
    let _e78 = p;
    let _e83 = p;
    p = (_e83 + vec2(dot(_e77, (_e78.yx + vec2(33.33f)))));
    let _e87 = p[0u];
    let _e89 = p[1u];
    let _e92 = p[1u];
    return fract(((_e87 + _e89) * _e92));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var q: vec2<f32>;
    var cover: f32;
    var tint: vec3<f32>;
    var i: i32;
    var fi: f32;
    var start: f32;
    var t: f32;
    var last: bool;
    var c: vec2<f32>;
    var local_1: vec2<f32>;
    var param: f32;
    var param_1: f32;
    var R_1: f32;
    var param_2: f32;
    var d: vec2<f32>;
    var offset: f32;
    var param_3: f32;
    var tau: f32;
    var dd: vec2<f32>;
    var spoke: f32;
    var k: i32;
    var param_4: f32;
    var param_5: f32;
    var param_6: f32;
    var age: f32;
    var th: f32;
    var side: f32;
    var da: f32;
    var width: f32;
    var aa: f32;
    var streak: f32;
    var hue: vec3<f32>;
    var param_7: f32;
    var hot: f32;
    var head: f32;
    var flash: f32;
    var night: f32;
    var from_: vec4<f32>;
    var param_8: vec2<f32>;
    var col: vec4<f32>;
    var param_9: vec2<f32>;
    var phi_249_: bool;

    let _e114 = (*uv_2)[0u];
    let _e116 = uniforms.ratio;
    let _e119 = (*uv_2)[1u];
    q = vec2<f32>((_e114 * _e116), _e119);
    cover = 0f;
    tint = vec3<f32>(0f, 0f, 0f);
    i = 0i;
    loop {
        let _e121 = i;
        if (_e121 < 6i) {
            let _e123 = i;
            fi = f32(_e123);
            let _e125 = fi;
            start = (0.02f + (_e125 * 0.125f));
            let _e129 = uniforms.progress;
            let _e130 = start;
            t = ((_e129 - _e130) / 0.36f);
            let _e133 = i;
            last = (_e133 == 5i);
            let _e135 = last;
            if _e135 {
                let _e137 = uniforms.ratio;
                local_1 = vec2<f32>((0.5f * _e137), 0.62f);
            } else {
                let _e140 = fi;
                param = ((_e140 * 7.1f) + 1f);
                let _e143 = hash11((&param));
                let _e147 = uniforms.ratio;
                let _e149 = fi;
                param_1 = ((_e149 * 3.7f) + 9f);
                let _e152 = hash11((&param_1));
                local_1 = vec2<f32>(((0.12f + (0.76f * _e143)) * _e147), (0.42f + (0.4f * _e152)));
            }
            let _e156 = local_1;
            c = _e156;
            let _e158 = uniforms.burstSize;
            let _e159 = fi;
            param_2 = ((_e159 * 5.3f) + 4f);
            let _e162 = hash11((&param_2));
            let _e167 = uniforms.ratio;
            let _e170 = last;
            R_1 = (((_e158 * (0.42f + (0.2f * _e162))) * max(_e167, 1f)) * select(1f, 1.6f, _e170));
            let _e173 = t;
            let _e174 = (_e173 > 0f);
            phi_249_ = _e174;
            if _e174 {
                let _e175 = q;
                let _e176 = c;
                let _e179 = R_1;
                let _e182 = uniforms.droop;
                phi_249_ = (length((_e175 - _e176)) < ((_e179 * 1.25f) + (_e182 * 0.5f)));
            }
            let _e187 = phi_249_;
            if _e187 {
                let _e188 = q;
                let _e189 = c;
                d = (_e188 - _e189);
                let _e191 = fi;
                param_3 = _e191;
                let _e192 = hash11((&param_3));
                offset = ((_e192 * 10f) + 0.5f);
                tau = 0f;
                let _e195 = d;
                dd = _e195;
                spoke = 0f;
                k = 0i;
                loop {
                    let _e196 = k;
                    if (_e196 < 2i) {
                        let _e198 = d;
                        let _e200 = uniforms.droop;
                        let _e202 = tau;
                        let _e205 = tau;
                        dd = (_e198 + vec2<f32>(0f, (((_e200 * 0.45f) * min(_e202, 2f)) * _e205)));
                        let _e210 = dd[1u];
                        let _e212 = dd[0u];
                        let _e216 = offset;
                        spoke = floor(((((atan2(_e210, _e212) / 6.2831855f) * 34f) + _e216) + 0.5f));
                        let _e220 = dd;
                        let _e222 = R_1;
                        let _e223 = spoke;
                        let _e229 = fi;
                        param_4 = (((_e223 - (floor((_e223 / 34f)) * 34f)) * 1.7f) + (_e229 * 13f));
                        let _e232 = hash11((&param_4));
                        param_5 = length(_e220);
                        param_6 = (_e222 * (0.8f + (0.2f * _e232)));
                        let _e236 = tauOf((&param_5), (&param_6));
                        tau = _e236;
                        continue;
                    } else {
                        break;
                    }
                    continuing {
                        let _e237 = k;
                        k = (_e237 + 1i);
                    }
                }
                let _e239 = t;
                let _e240 = tau;
                age = (_e239 - _e240);
                let _e242 = spoke;
                let _e243 = offset;
                th = ((((_e242 - _e243) * 2f) * 3.1415927f) / 34f);
                let _e248 = th;
                let _e251 = dd[1u];
                let _e253 = th;
                let _e256 = dd[0u];
                let _e260 = dd;
                side = (abs(((cos(_e248) * _e251) - (sin(_e253) * _e256))) / max(length(_e260), 0.0001f));
                let _e264 = side;
                da = (1f - ((_e264 * 34f) / 3.1415927f));
                let _e268 = age;
                width = mix(0.12f, 1.08f, smoothstep(0.1f, 1f, _e268));
                let _e271 = dd;
                aa = ((0.136f / (6.2831855f * max(length(_e271), 0.01f))) + 0.04f);
                let _e277 = width;
                let _e278 = aa;
                let _e280 = width;
                let _e281 = aa;
                let _e283 = da;
                let _e287 = age;
                streak = ((1f - smoothstep((_e277 - _e278), (_e280 + _e281), (1f - _e283))) * step(0f, _e287));
                let _e290 = cover;
                let _e291 = streak;
                cover = max(_e290, _e291);
                let _e293 = fi;
                param_7 = (_e293 * 2.9f);
                let _e295 = hash11((&param_7));
                hue = (vec3(0.6f) + (cos(((vec3(_e295) + vec3<f32>(0f, 0.33f, 0.67f)) * 6.283f)) * 0.4f));
                let _e303 = streak;
                let _e304 = age;
                let _e310 = t;
                hot = ((_e303 * exp((-(max(_e304, 0f)) * 7f))) * (1f - smoothstep(0.6f, 1.2f, _e310)));
                let _e314 = age;
                let _e316 = age;
                let _e320 = da;
                let _e323 = age;
                head = ((exp(((-(_e314) * _e316) * 900f)) * smoothstep(0f, 0.35f, _e320)) * step(0f, _e323));
                let _e326 = d;
                let _e331 = uniforms.burstSize;
                let _e334 = t;
                let _e340 = cover;
                flash = (((exp(((-(length(_e326)) * 9f) / _e331)) * exp((-(_e334) * 18f))) * 2.5f) * (1f - _e340));
                let _e343 = hot;
                let _e344 = head;
                let _e347 = flash;
                let _e350 = uniforms.progress;
                let _e353 = hue;
                let _e355 = tint;
                tint = (_e355 + (_e353 * (((_e343 + (_e344 * 1.5f)) + _e347) * (1f - _e350))));
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e357 = i;
            i = (_e357 + 1i);
        }
    }
    let _e359 = cover;
    let _e361 = uniforms.progress;
    cover = max(_e359, smoothstep(0.86f, 1f, _e361));
    let _e365 = uniforms.progress;
    night = (1f - (0.35f * sin((3.1415927f * _e365))));
    let _e370 = (*uv_2);
    param_8 = _e370;
    let _e371 = getFromColor((&param_8));
    from_ = _e371;
    let _e372 = from_;
    let _e374 = night;
    let _e375 = (_e372.xyz * _e374);
    let _e377 = from_[3u];
    let _e382 = (*uv_2);
    param_9 = _e382;
    let _e383 = getToColor((&param_9));
    let _e384 = cover;
    col = mix(vec4<f32>(_e375.x, _e375.y, _e375.z, _e377), _e383, vec4(_e384));
    let _e387 = col;
    let _e389 = tint;
    let _e393 = min((_e387.xyz + (_e389 * 0.8f)), vec3(1f));
    let _e395 = col[3u];
    return vec4<f32>(_e393.x, _e393.y, _e393.z, _e395);
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.burstSize = params.burst_size;
    uniforms.droop = params.droop;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
