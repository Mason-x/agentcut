// Adapted from gl-transitions@3.7.0 (CloudDive)
struct Params {
    density: f32,
    shade: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    density: f32,
    shade: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn gl_hash(p: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e67 = (*p);
    p3_ = fract((_e67.xyx * vec3<f32>(0.1031f, 0.103f, 0.0973f)));
    let _e71 = p3_;
    let _e72 = p3_;
    let _e77 = p3_;
    p3_ = (_e77 + vec3(dot(_e71, (_e72.yxz + vec3(33.33f)))));
    let _e81 = p3_[0u];
    let _e83 = p3_[1u];
    let _e86 = p3_[2u];
    return fract(((_e81 + _e83) * _e86));
}

fn noise(p_1: ptr<function, vec2<f32>>) -> f32 {
    var i: vec2<f32>;
    var f: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;

    let _e72 = (*p_1);
    i = floor(_e72);
    let _e74 = (*p_1);
    f = fract(_e74);
    let _e76 = f;
    let _e77 = f;
    let _e79 = f;
    f = ((_e76 * _e77) * (vec2(3f) - (_e79 * 2f)));
    let _e84 = i;
    param = _e84;
    let _e85 = gl_hash((&param));
    let _e86 = i;
    param_1 = (_e86 + vec2<f32>(1f, 0f));
    let _e88 = gl_hash((&param_1));
    let _e90 = f[0u];
    let _e92 = i;
    param_2 = (_e92 + vec2<f32>(0f, 1f));
    let _e94 = gl_hash((&param_2));
    let _e95 = i;
    param_3 = (_e95 + vec2(1f));
    let _e98 = gl_hash((&param_3));
    let _e100 = f[0u];
    let _e103 = f[1u];
    return mix(mix(_e85, _e88, _e90), mix(_e94, _e98, _e100), _e103);
}

fn fbm(p_2: ptr<function, vec2<f32>>) -> f32 {
    var s: f32;
    var a: f32;
    var r: mat2x2<f32>;
    var i_1: i32;
    var param_4: vec2<f32>;

    s = 0f;
    a = 0.5f;
    r = mat2x2<f32>(vec2<f32>(1.6f, 1.2f), vec2<f32>(-1.2f, 1.6f));
    i_1 = 0i;
    loop {
        let _e71 = i_1;
        if (_e71 < 5i) {
            let _e73 = a;
            let _e74 = (*p_2);
            param_4 = _e74;
            let _e75 = noise((&param_4));
            let _e77 = s;
            s = (_e77 + (_e73 * _e75));
            let _e79 = r;
            let _e80 = (*p_2);
            (*p_2) = (_e79 * _e80);
            let _e82 = a;
            a = (_e82 * 0.48f);
            continue;
        } else {
            break;
        }
        continuing {
            let _e84 = i_1;
            i_1 = (_e84 + 1i);
        }
    }
    let _e86 = s;
    return _e86;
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
    var p_3: f32;
    var c: vec2<f32>;
    var m: f32;
    var sa: vec2<f32>;
    var sb: vec2<f32>;
    var a_1: vec4<f32>;
    var param_5: vec2<f32>;
    var b: vec4<f32>;
    var param_6: vec2<f32>;
    var col: vec4<f32>;
    var local: vec3<f32>;
    var sun: vec2<f32>;
    var up: f32;
    var sky: f32;
    var k: i32;
    var fi: f32;
    var t: f32;
    var z: f32;
    var life: f32;
    var q: vec2<f32>;
    var cov: f32;
    var d: f32;
    var param_7: vec2<f32>;
    var body: f32;
    var ds: f32;
    var param_8: vec2<f32>;
    var lit: f32;
    var rim: f32;
    var cl: vec3<f32>;
    var white: f32;

    let _e97 = uniforms.progress;
    p_3 = _e97;
    let _e98 = (*uv_2);
    let _e102 = uniforms.ratio;
    c = ((_e98 - vec2(0.5f)) * vec2<f32>(_e102, 1f));
    let _e105 = p_3;
    m = smoothstep(0.46f, 0.54f, _e105);
    let _e107 = c;
    let _e108 = p_3;
    let _e110 = p_3;
    let _e116 = uniforms.ratio;
    sa = (((_e107 / vec2((1f + ((0.5f * _e108) * _e110)))) / vec2<f32>(_e116, 1f)) + vec2(0.5f));
    let _e121 = c;
    let _e122 = p_3;
    let _e125 = p_3;
    let _e132 = uniforms.ratio;
    sb = (((_e121 / vec2((1f + ((0.3f * (1f - _e122)) * (1f - _e125))))) / vec2<f32>(_e132, 1f)) + vec2(0.5f));
    let _e137 = sa;
    param_5 = _e137;
    let _e138 = getFromColor((&param_5));
    a_1 = _e138;
    let _e139 = sb;
    param_6 = _e139;
    let _e140 = getToColor((&param_6));
    b = _e140;
    let _e141 = a_1;
    let _e144 = a_1[3u];
    let _e145 = (_e141.xyz * _e144);
    let _e147 = a_1[3u];
    let _e152 = b;
    let _e155 = b[3u];
    let _e156 = (_e152.xyz * _e155);
    let _e158 = b[3u];
    let _e163 = m;
    col = mix(vec4<f32>(_e145.x, _e145.y, _e145.z, _e147), vec4<f32>(_e156.x, _e156.y, _e156.z, _e158), vec4(_e163));
    let _e167 = col[3u];
    if (_e167 > 0f) {
        let _e169 = col;
        let _e172 = col[3u];
        local = (_e169.xyz / vec3(_e172));
    } else {
        local = vec3<f32>(0f, 0f, 0f);
    }
    let _e175 = local;
    col[0u] = _e175.x;
    col[1u] = _e175.y;
    col[2u] = _e175.z;
    sun = vec2<f32>(-0.52999896f, 0.8479983f);
    let _e183 = c[1u];
    up = smoothstep(-0.5f, 0.5f, _e183);
    let _e185 = up;
    sky = (0.88f + (0.12f * _e185));
    k = 0i;
    loop {
        let _e188 = k;
        if (_e188 < 6i) {
            let _e190 = k;
            fi = f32((5i - _e190));
            let _e193 = p_3;
            let _e195 = fi;
            t = ((1.6f * _e193) - (0.12f * _e195));
            let _e198 = t;
            z = (2.2f - (2f * clamp(_e198, 0f, 1f)));
            let _e202 = t;
            let _e204 = t;
            life = (smoothstep(0f, 0.15f, _e202) * (1f - smoothstep(0.75f, 1f, _e204)));
            let _e208 = c;
            let _e209 = z;
            let _e213 = fi;
            let _e215 = fi;
            q = (((_e208 / vec2(_e209)) * 1.8f) + vec2<f32>((_e213 * 1.7f), (_e215 * 0.9f)));
            let _e220 = uniforms.density;
            let _e221 = life;
            cov = (1f - (_e220 * (0.34f + (0.34f * _e221))));
            let _e226 = q;
            param_7 = _e226;
            let _e227 = fbm((&param_7));
            d = _e227;
            let _e228 = cov;
            let _e229 = cov;
            let _e231 = d;
            body = smoothstep(_e228, (_e229 + 0.1f), _e231);
            let _e233 = q;
            let _e234 = sun;
            param_8 = (_e233 + (_e234 * 0.12f));
            let _e237 = fbm((&param_8));
            ds = _e237;
            let _e238 = ds;
            let _e239 = cov;
            lit = exp((-6f * max((_e238 - _e239), 0f)));
            let _e244 = d;
            let _e245 = cov;
            rim = ((1f - smoothstep(0f, 0.1f, (_e244 - _e245))) * 0.35f);
            let _e251 = uniforms.shade;
            let _e253 = lit;
            let _e254 = rim;
            cl = mix(_e251.xyz, vec3<f32>(1f, 0.98f, 0.94f), vec3(clamp((_e253 + _e254), 0f, 1f)));
            let _e259 = col;
            let _e261 = cl;
            let _e262 = sky;
            let _e264 = body;
            let _e265 = life;
            let _e268 = mix(_e259.xyz, (_e261 * _e262), vec3((_e264 * _e265)));
            col[0u] = _e268.x;
            col[1u] = _e268.y;
            col[2u] = _e268.z;
            continue;
        } else {
            break;
        }
        continuing {
            let _e275 = k;
            k = (_e275 + 1i);
        }
    }
    let _e277 = p_3;
    let _e279 = p_3;
    white = (smoothstep(0.38f, 0.5f, _e277) * (1f - smoothstep(0.5f, 0.62f, _e279)));
    let _e283 = col;
    let _e285 = up;
    let _e289 = white;
    let _e291 = mix(_e283.xyz, (vec3<f32>(0.96f, 0.97f, 1f) * (0.92f + (0.08f * _e285))), vec3(_e289));
    col[0u] = _e291.x;
    col[1u] = _e291.y;
    col[2u] = _e291.z;
    let _e298 = col;
    return _e298;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.density = params.density;
    uniforms.shade = params.shade;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
