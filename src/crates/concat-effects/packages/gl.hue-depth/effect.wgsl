// Adapted from gl-transitions@3.7.0 (HueDepth)
struct Params {
    span: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    span: f32,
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

fn hueDepth(c: ptr<function, vec3<f32>>) -> f32 {
    var mx: f32;
    var mn: f32;
    var d: f32;
    var h: f32;
    var z: f32;
    var local: f32;
    var luma: f32;

    let _e61 = (*c)[0u];
    let _e63 = (*c)[1u];
    let _e65 = (*c)[2u];
    mx = max(_e61, max(_e63, _e65));
    let _e69 = (*c)[0u];
    let _e71 = (*c)[1u];
    let _e73 = (*c)[2u];
    mn = min(_e69, min(_e71, _e73));
    let _e76 = mx;
    let _e77 = mn;
    d = (_e76 - _e77);
    let _e79 = mx;
    let _e81 = (*c)[0u];
    if (_e79 == _e81) {
        let _e84 = (*c)[1u];
        let _e86 = (*c)[2u];
        let _e88 = d;
        h = ((_e84 - _e86) / (_e88 + 0.0001f));
    } else {
        let _e91 = mx;
        let _e93 = (*c)[1u];
        if (_e91 == _e93) {
            let _e96 = (*c)[2u];
            let _e98 = (*c)[0u];
            let _e100 = d;
            h = (((_e96 - _e98) / (_e100 + 0.0001f)) + 2f);
        } else {
            let _e105 = (*c)[0u];
            let _e107 = (*c)[1u];
            let _e109 = d;
            h = (((_e105 - _e107) / (_e109 + 0.0001f)) + 4f);
        }
    }
    let _e113 = h;
    h = fract(((_e113 / 6f) + 0.06f));
    let _e117 = h;
    if (_e117 < 0.72f) {
        let _e119 = h;
        local = (_e119 / 0.72f);
    } else {
        let _e121 = h;
        local = ((1f - _e121) / 0.28f);
    }
    let _e124 = local;
    z = _e124;
    let _e125 = (*c);
    luma = dot(_e125, vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e127 = z;
    let _e128 = d;
    let _e129 = mx;
    let _e134 = luma;
    return (mix(0.5f, _e127, smoothstep(0.06f, 0.3f, (_e128 / (_e129 + 0.1f)))) + (0.2f * (0.5f - _e134)));
}

fn rawDepth(p: ptr<function, vec2<f32>>) -> f32 {
    var param: vec2<f32>;
    var param_1: vec3<f32>;

    let _e55 = (*p);
    param = clamp(_e55, vec2(0f), vec2(1f));
    let _e59 = getFromColor((&param));
    param_1 = _e59.xyz;
    let _e61 = hueDepth((&param_1));
    return _e61;
}

fn latticeDepth(p_1: ptr<function, vec2<f32>>) -> f32 {
    var R: vec2<f32>;
    var x: vec2<f32>;
    var i: vec2<f32>;
    var f: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<f32>;
    var param_5: vec2<f32>;

    let _e62 = uniforms.ratio;
    R = (vec2<f32>(_e62, 1f) * 14f);
    let _e65 = (*p_1);
    let _e66 = R;
    x = ((_e65 * _e66) - vec2(0.5f));
    let _e70 = x;
    i = floor(_e70);
    let _e72 = x;
    let _e73 = i;
    f = (_e72 - _e73);
    let _e75 = f;
    let _e76 = f;
    let _e78 = f;
    f = ((_e75 * _e76) * (vec2(3f) - (_e78 * 2f)));
    let _e83 = i;
    let _e86 = R;
    param_2 = ((_e83 + vec2(0.5f)) / _e86);
    let _e88 = rawDepth((&param_2));
    let _e89 = i;
    let _e91 = R;
    param_3 = ((_e89 + vec2<f32>(1.5f, 0.5f)) / _e91);
    let _e93 = rawDepth((&param_3));
    let _e95 = f[0u];
    let _e97 = i;
    let _e99 = R;
    param_4 = ((_e97 + vec2<f32>(0.5f, 1.5f)) / _e99);
    let _e101 = rawDepth((&param_4));
    let _e102 = i;
    let _e105 = R;
    param_5 = ((_e102 + vec2(1.5f)) / _e105);
    let _e107 = rawDepth((&param_5));
    let _e109 = f[0u];
    let _e112 = f[1u];
    return mix(mix(_e88, _e93, _e95), mix(_e101, _e107, _e109), _e112);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var lo: f32;
    var hi: f32;
    var mean: f32;
    var k: i32;
    var z_1: f32;
    var param_6: vec2<f32>;
    var rng: f32;
    var tmax: f32;
    var t: f32;
    var q: vec2<f32>;
    var lag: f32;
    var cam: f32;
    var pace: f32;
    var t0_: f32;
    var u0_: f32;
    var u1_: f32;
    var col: vec3<f32>;
    var a: f32;
    var acc: f32;
    var uPrev: f32;
    var fPrev: f32;
    var i_1: i32;
    var u: f32;
    var p_2: vec2<f32>;
    var z_2: f32;
    var param_7: vec2<f32>;
    var f_1: f32;
    var uh: f32;
    var leave: f32;
    var w: f32;
    var c_1: vec4<f32>;
    var param_8: vec2<f32>;
    var m: vec2<f32>;
    var b: vec4<f32>;
    var param_9: vec2<f32>;

    lo = 10f;
    hi = -10f;
    mean = 0f;
    k = 0i;
    loop {
        let _e88 = k;
        if (_e88 < 9i) {
            let _e90 = k;
            let _e91 = f32(_e90);
            let _e96 = k;
            param_6 = ((vec2<f32>((_e91 - (floor((_e91 / 3f)) * 3f)), floor((f32(_e96) / 3f))) + vec2(0.5f)) / vec2(3f));
            let _e105 = rawDepth((&param_6));
            z_1 = _e105;
            let _e106 = lo;
            let _e107 = z_1;
            lo = min(_e106, _e107);
            let _e109 = hi;
            let _e110 = z_1;
            hi = max(_e109, _e110);
            let _e112 = z_1;
            let _e114 = mean;
            mean = (_e114 + (_e112 / 9f));
            continue;
        } else {
            break;
        }
        continuing {
            let _e116 = k;
            k = (_e116 + 1i);
        }
    }
    let _e118 = mean;
    let _e119 = lo;
    lo = mix(_e118, _e119, 0.9f);
    let _e121 = mean;
    let _e122 = hi;
    hi = mix(_e121, _e122, 0.9f);
    let _e124 = hi;
    let _e125 = lo;
    rng = max((_e124 - _e125), 0.15f);
    let _e128 = lo;
    let _e129 = hi;
    let _e131 = rng;
    lo = (0.5f * ((_e128 + _e129) - _e131));
    let _e135 = uniforms.span;
    tmax = (1.05f + _e135);
    let _e138 = uniforms.progress;
    t = _e138;
    let _e139 = (*uv_2);
    q = (_e139 - vec2(0.5f));
    let _e142 = q;
    let _e144 = uniforms.ratio;
    let _e150 = uniforms.ratio;
    lag = ((0.25f * length((_e142 * vec2<f32>(_e144, 1f)))) / length(vec2<f32>((0.5f * _e150), 0.5f)));
    let _e155 = tmax;
    let _e157 = t;
    let _e159 = t;
    cam = (((_e155 * 0.54545456f) * _e157) * (0.65f + (0.35f * _e159)));
    pace = 0.57f;
    let _e164 = uniforms.span;
    let _e165 = t;
    let _e168 = lag;
    let _e170 = pace;
    let _e175 = tmax;
    t0_ = min((1f + (_e164 * clamp(((((_e165 - 0.08f) - 0.1f) - _e168) / _e170), 0f, 1f))), _e175);
    let _e177 = t0_;
    u0_ = (1f / _e177);
    let _e179 = tmax;
    u1_ = (1f / _e179);
    col = vec3<f32>(0f, 0f, 0f);
    a = 0f;
    acc = 0f;
    let _e181 = u0_;
    uPrev = _e181;
    fPrev = 0f;
    i_1 = 0i;
    loop {
        let _e182 = i_1;
        if (_e182 <= 4i) {
            let _e184 = u0_;
            let _e185 = u1_;
            let _e186 = i_1;
            u = mix(_e184, _e185, (f32(_e186) / 4f));
            let _e190 = q;
            let _e191 = cam;
            let _e192 = u;
            p_2 = (vec2(0.5f) + (_e190 * (1f - (_e191 * _e192))));
            let _e198 = p_2;
            param_7 = _e198;
            let _e199 = latticeDepth((&param_7));
            let _e200 = lo;
            let _e202 = rng;
            z_2 = clamp(((_e199 - _e200) / _e202), 0f, 1f);
            let _e205 = u;
            let _e207 = z_2;
            let _e209 = uniforms.span;
            f_1 = ((1f / _e205) - (1f + (_e207 * _e209)));
            let _e213 = i_1;
            let _e215 = fPrev;
            let _e218 = f_1;
            if (((_e213 > 0i) && (_e215 <= 0f)) && (_e218 > 0f)) {
                let _e221 = uPrev;
                let _e222 = u;
                let _e223 = fPrev;
                let _e224 = fPrev;
                let _e225 = f_1;
                uh = mix(_e221, _e222, (_e223 / (_e224 - _e225)));
                let _e229 = pace;
                let _e230 = uh;
                let _e234 = uniforms.span;
                let _e239 = lag;
                leave = ((0.08f + (_e229 * clamp((((1f / _e230) - 1f) / _e234), 0f, 1f))) + _e239);
                let _e241 = leave;
                let _e242 = leave;
                let _e244 = t;
                let _e247 = acc;
                w = ((1f - smoothstep(_e241, (_e242 + 0.1f), _e244)) * (1f - _e247));
                let _e250 = q;
                let _e251 = cam;
                let _e252 = uh;
                param_8 = (vec2(0.5f) + (_e250 * (1f - (_e251 * _e252))));
                let _e258 = getFromColor((&param_8));
                c_1 = _e258;
                let _e259 = w;
                let _e260 = c_1;
                let _e263 = col;
                col = (_e263 + (_e260.xyz * _e259));
                let _e265 = w;
                let _e267 = c_1[3u];
                let _e269 = a;
                a = (_e269 + (_e265 * _e267));
                let _e271 = w;
                let _e272 = acc;
                acc = (_e272 + _e271);
            }
            let _e274 = u;
            uPrev = _e274;
            let _e275 = f_1;
            fPrev = _e275;
            continue;
        } else {
            break;
        }
        continuing {
            let _e276 = i_1;
            i_1 = (_e276 + 1i);
        }
    }
    let _e278 = q;
    let _e279 = t;
    let _e281 = t;
    m = (vec2(0.5f) + (_e278 * mix(1.2f, 1f, (1f - ((1f - _e279) * (1f - _e281))))));
    let _e289 = m;
    let _e290 = vec2(2f);
    param_9 = (vec2(1f) - abs((vec2(1f) - (_e289 - (floor((_e289 / _e290)) * _e290)))));
    let _e300 = getToColor((&param_9));
    b = _e300;
    let _e301 = col;
    let _e302 = acc;
    let _e304 = b;
    let _e307 = (_e301 + (_e304.xyz * (1f - _e302)));
    let _e308 = a;
    let _e309 = acc;
    let _e312 = b[3u];
    return vec4<f32>(_e307.x, _e307.y, _e307.z, (_e308 + ((1f - _e309) * _e312)));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.span = params.span;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
