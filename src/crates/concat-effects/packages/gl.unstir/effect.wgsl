// Adapted from gl-transitions@3.7.0 (Unstir)
struct Params {
    stir: f32,
    size: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    stir: f32,
    size: f32,
}

var<private> uniforms: GlUniforms;


fn dye(x: ptr<function, vec2<f32>>) -> f32 {
    let _e48 = (*x)[0u];
    let _e51 = (*x)[1u];
    let _e60 = (*x)[1u];
    let _e63 = (*x)[0u];
    return ((0.5f + (0.25f * sin(((9f * _e48) + (2f * sin((5f * _e51))))))) + (0.25f * sin(((8f * _e60) - (2f * sin((6f * _e63)))))));
}

fn getToColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn pm(c: ptr<function, vec4<f32>>) -> vec4<f32> {
    let _e47 = (*c);
    let _e50 = (*c)[3u];
    let _e51 = (_e47.xyz * _e50);
    let _e53 = (*c)[3u];
    return vec4<f32>(_e51.x, _e51.y, _e51.z, _e53);
}

fn getFromColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn mirrorUv(u: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e47 = (*u);
    let _e48 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e47 - (floor((_e47 / _e48)) * _e48)))));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var s: vec2<f32>;
    var r2_: f32;
    var th: f32;
    var env: f32;
    var i: i32;
    var fi: f32;
    var pos: array<vec2<f32>, 12>;
    var j: i32;
    var k: f32;
    var peak: f32;
    var t: f32;
    var g0_: f32;
    var a: f32;
    var c_1: vec2<f32>;
    var i_1: i32;
    var d: vec2<f32>;
    var g: f32;
    var cg: f32;
    var sg: f32;
    var sum: vec4<f32>;
    var i_2: i32;
    var u_1: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec4<f32>;
    var param_3: vec2<f32>;
    var param_4: vec4<f32>;
    var param_5: vec2<f32>;
    var local: vec4<f32>;

    let _e77 = uniforms.ratio;
    let _e80 = uniforms.ratio;
    s = (vec2<f32>(_e77, 1f) / vec2(min(_e80, 1f)));
    let _e85 = uniforms.size;
    let _e87 = uniforms.size;
    let _e90 = s[0u];
    let _e92 = s[1u];
    r2_ = ((_e85 * _e87) * max(_e90, _e92));
    let _e96 = uniforms.progress;
    th = (1.12f - (1.24f * smoothstep(0.32f, 0.68f, _e96)));
    let _e101 = uniforms.progress;
    let _e104 = uniforms.progress;
    env = (smoothstep(0f, 0.2f, _e101) * (1f - smoothstep(0.85f, 1f, _e104)));
    i = 0i;
    loop {
        let _e108 = i;
        if (_e108 < 12i) {
            let _e110 = i;
            fi = f32(_e110);
            let _e112 = i;
            let _e113 = (*uv_2);
            let _e116 = s;
            let _e118 = fi;
            let _e123 = fi;
            let _e129 = env;
            pos[_e112] = (((_e113 - vec2(0.5f)) * _e116) + ((vec2<f32>((fract(((_e118 * 0.618f) + 0.3f)) - 0.5f), (((_e123 + 0.5f) / 12f) - 0.5f)) * 0.0035f) * _e129));
            continue;
        } else {
            break;
        }
        continuing {
            let _e133 = i;
            i = (_e133 + 1i);
        }
    }
    j = 0i;
    loop {
        let _e135 = j;
        if (_e135 < 6i) {
            let _e137 = j;
            k = f32((5i - _e137));
            let _e140 = k;
            peak = (0.37f + (0.05f * _e140));
            let _e143 = k;
            let _e145 = peak;
            let _e147 = uniforms.progress;
            let _e149 = peak;
            let _e150 = k;
            let _e154 = uniforms.progress;
            t = (smoothstep((0.02f * _e143), _e145, _e147) * (1f - smoothstep(_e149, (0.9f + (0.02f * _e150)), _e154)));
            let _e159 = uniforms.stir;
            let _e160 = t;
            let _e162 = k;
            g0_ = ((_e159 * _e160) * (((_e162 - (floor((_e162 / 2f)) * 2f)) * 2f) - 1f));
            let _e170 = k;
            a = ((2.4f * _e170) + 0.6f);
            let _e173 = s;
            let _e175 = a;
            let _e177 = a;
            c_1 = ((_e173 * 0.34f) * vec2<f32>(cos(_e175), sin(_e177)));
            i_1 = 0i;
            loop {
                let _e181 = i_1;
                if (_e181 < 12i) {
                    let _e183 = i_1;
                    let _e185 = pos[_e183];
                    let _e186 = c_1;
                    d = (_e185 - _e186);
                    let _e188 = g0_;
                    let _e189 = d;
                    let _e190 = d;
                    let _e193 = r2_;
                    g = (_e188 * exp((-(dot(_e189, _e190)) / _e193)));
                    let _e197 = g;
                    cg = (cos(_e197) - 1f);
                    let _e200 = g;
                    sg = sin(_e200);
                    let _e202 = i_1;
                    let _e203 = cg;
                    let _e205 = d[0u];
                    let _e207 = sg;
                    let _e209 = d[1u];
                    let _e212 = sg;
                    let _e214 = d[0u];
                    let _e216 = cg;
                    let _e218 = d[1u];
                    let _e223 = pos[_e202];
                    pos[_e202] = (_e223 + vec2<f32>(((_e203 * _e205) - (_e207 * _e209)), ((_e212 * _e214) + (_e216 * _e218))));
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e226 = i_1;
                    i_1 = (_e226 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e228 = j;
            j = (_e228 + 1i);
        }
    }
    sum = vec4<f32>(0f, 0f, 0f, 0f);
    i_2 = 0i;
    loop {
        let _e230 = i_2;
        if (_e230 < 12i) {
            let _e232 = i_2;
            let _e234 = pos[_e232];
            let _e235 = s;
            param = ((_e234 / _e235) + vec2(0.5f));
            let _e239 = mirrorUv((&param));
            u_1 = _e239;
            let _e240 = u_1;
            param_1 = _e240;
            let _e241 = getFromColor((&param_1));
            param_2 = _e241;
            let _e242 = pm((&param_2));
            let _e243 = u_1;
            param_3 = _e243;
            let _e244 = getToColor((&param_3));
            param_4 = _e244;
            let _e245 = pm((&param_4));
            let _e246 = i_2;
            let _e248 = pos[_e246];
            param_5 = _e248;
            let _e249 = dye((&param_5));
            let _e250 = th;
            let _e255 = sum;
            sum = (_e255 + mix(_e242, _e245, vec4(smoothstep(-0.1f, 0.1f, (_e249 - _e250)))));
            continue;
        } else {
            break;
        }
        continuing {
            let _e257 = i_2;
            i_2 = (_e257 + 1i);
        }
    }
    let _e260 = sum[3u];
    if (_e260 > 0f) {
        let _e262 = sum;
        let _e265 = sum[3u];
        let _e267 = (_e262.xyz / vec3(_e265));
        let _e269 = sum[3u];
        local = vec4<f32>(_e267.x, _e267.y, _e267.z, (_e269 / 12f));
    } else {
        local = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e275 = local;
    return _e275;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.stir = params.stir;
    uniforms.size = params.size;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
