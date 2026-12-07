// Adapted from gl-transitions@3.7.0 (ColorPowder)
struct Params {
    density: f32,
    cloud_size: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    density: f32,
    cloudSize: f32,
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

fn pigment(i: ptr<function, f32>) -> vec3<f32> {
    var c: vec3<f32>;

    c = vec3<f32>(1f, 0.1f, 0.55f);
    let _e77 = (*i);
    if (_e77 > 0.5f) {
        c = vec3<f32>(1f, 0.82f, 0.05f);
    }
    let _e79 = (*i);
    if (_e79 > 1.5f) {
        c = vec3<f32>(0.1f, 0.75f, 0.3f);
    }
    let _e81 = (*i);
    if (_e81 > 2.5f) {
        c = vec3<f32>(0.15f, 0.45f, 1f);
    }
    let _e83 = (*i);
    if (_e83 > 3.5f) {
        c = vec3<f32>(1f, 0.45f, 0.05f);
    }
    let _e85 = (*i);
    if (_e85 > 4.5f) {
        c = vec3<f32>(0.6f, 0.2f, 0.95f);
    }
    let _e87 = c;
    return _e87;
}

fn hash12(p: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e77 = (*p);
    p3_ = fract((_e77.xyx * 0.1031f));
    let _e81 = p3_;
    let _e82 = p3_;
    let _e87 = p3_;
    p3_ = (_e87 + vec3(dot(_e81, (_e82.yzx + vec3(33.33f)))));
    let _e91 = p3_[0u];
    let _e93 = p3_[1u];
    let _e96 = p3_[2u];
    return fract(((_e91 + _e93) * _e96));
}

fn vnoise(p_1: ptr<function, vec2<f32>>) -> f32 {
    var i_1: vec2<f32>;
    var f: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;

    let _e82 = (*p_1);
    i_1 = floor(_e82);
    let _e84 = (*p_1);
    f = fract(_e84);
    let _e86 = f;
    let _e87 = f;
    let _e89 = f;
    f = ((_e86 * _e87) * (vec2(3f) - (_e89 * 2f)));
    let _e94 = i_1;
    param = _e94;
    let _e95 = hash12((&param));
    let _e96 = i_1;
    param_1 = (_e96 + vec2<f32>(1f, 0f));
    let _e98 = hash12((&param_1));
    let _e100 = f[0u];
    let _e102 = i_1;
    param_2 = (_e102 + vec2<f32>(0f, 1f));
    let _e104 = hash12((&param_2));
    let _e105 = i_1;
    param_3 = (_e105 + vec2<f32>(1f, 1f));
    let _e107 = hash12((&param_3));
    let _e109 = f[0u];
    let _e112 = f[1u];
    return mix(mix(_e95, _e98, _e100), mix(_e104, _e107, _e109), _e112);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var q: vec2<f32>;
    var n: f32;
    var param_4: vec2<f32>;
    var param_5: vec2<f32>;
    var cover: f32;
    var dust: f32;
    var dustCol: vec3<f32>;
    var k: i32;
    var i_2: f32;
    var tau: f32;
    var cell: vec2<f32>;
    var c_1: vec2<f32>;
    var param_6: vec2<f32>;
    var dir: vec2<f32>;
    var param_7: vec2<f32>;
    var grow: f32;
    var r: f32;
    var param_8: vec2<f32>;
    var d: f32;
    var body: f32;
    var puff: f32;
    var param_9: f32;
    var base: vec4<f32>;
    var param_10: vec2<f32>;
    var param_11: vec2<f32>;
    var lum: f32;
    var powder: vec3<f32>;
    var grain: f32;
    var param_12: vec2<f32>;
    var a: f32;

    let _e107 = (*uv_2)[0u];
    let _e109 = uniforms.ratio;
    let _e112 = (*uv_2)[1u];
    q = vec2<f32>((_e107 * _e109), _e112);
    let _e114 = q;
    let _e117 = uniforms.progress;
    param_4 = ((_e114 * 5f) + (vec2<f32>(1.5f, 2.5f) * _e117));
    let _e120 = vnoise((&param_4));
    let _e122 = q;
    let _e125 = uniforms.progress;
    param_5 = ((_e122 * 11f) - vec2((_e125 * 3f)));
    let _e129 = vnoise((&param_5));
    n = ((_e120 * 0.65f) + (_e129 * 0.35f));
    cover = 0f;
    dust = 0f;
    dustCol = vec3<f32>(0f, 0f, 0f);
    k = 0i;
    loop {
        let _e132 = k;
        if (_e132 < 6i) {
            let _e134 = k;
            i_2 = f32(_e134);
            let _e137 = uniforms.progress;
            let _e139 = i_2;
            tau = (((_e137 - 0.02f) - (_e139 * 0.105f)) / 0.4f);
            let _e143 = i_2;
            let _e144 = (_e143 * 2f);
            let _e149 = i_2;
            cell = vec2<f32>((_e144 - (floor((_e144 / 3f)) * 3f)), (_e149 - (floor((_e149 / 2f)) * 2f)));
            let _e156 = cell[0u];
            let _e159 = i_2;
            param_6 = vec2<f32>(_e159, 3f);
            let _e161 = hash12((&param_6));
            let _e166 = uniforms.ratio;
            let _e169 = cell[1u];
            c_1 = vec2<f32>((((0.18f + (0.32f * _e156)) + (0.08f * (_e161 - 0.5f))) * _e166), (0.28f + (0.44f * _e169)));
            let _e173 = i_2;
            param_7 = vec2<f32>(_e173, 7f);
            let _e175 = hash12((&param_7));
            dir = normalize(vec2<f32>((_e175 - 0.5f), 0.35f));
            let _e179 = tau;
            grow = (1f - exp((-5f * max(_e179, 0f))));
            let _e185 = uniforms.cloudSize;
            let _e186 = i_2;
            param_8 = vec2<f32>(_e186, 9f);
            let _e188 = hash12((&param_8));
            let _e193 = uniforms.ratio;
            let _e196 = grow;
            r = max((((_e185 * (0.32f + (0.1f * _e188))) * max(_e193, 1f)) * _e196), 0.0001f);
            let _e199 = q;
            let _e200 = c_1;
            let _e202 = dir;
            let _e204 = grow;
            let _e208 = n;
            let _e211 = r;
            d = (length(((_e199 - _e200) - ((_e202 * 0.12f) * _e204))) + (((_e208 - 0.5f) * 0.5f) * _e211));
            let _e214 = r;
            let _e216 = r;
            let _e217 = d;
            let _e220 = tau;
            body = ((1f - smoothstep((_e214 * 0.35f), _e216, _e217)) * step(0f, _e220));
            let _e223 = body;
            let _e224 = tau;
            let _e227 = tau;
            puff = ((_e223 * smoothstep(0f, 0.08f, _e224)) * (1f - smoothstep(0.35f, 1f, _e227)));
            let _e231 = dustCol;
            let _e232 = i_2;
            param_9 = _e232;
            let _e233 = pigment((&param_9));
            let _e234 = puff;
            let _e235 = dust;
            let _e236 = puff;
            dustCol = mix(_e231, _e233, vec3((_e234 / max((_e235 + _e236), 0.001f))));
            let _e242 = dust;
            let _e243 = puff;
            dust = max(_e242, _e243);
            let _e245 = cover;
            let _e246 = body;
            let _e247 = tau;
            cover = max(_e245, (_e246 * smoothstep(0.3f, 0.6f, _e247)));
            continue;
        } else {
            break;
        }
        continuing {
            let _e251 = k;
            k = (_e251 + 1i);
        }
    }
    let _e253 = cover;
    let _e255 = uniforms.progress;
    cover = max(_e253, smoothstep(0.85f, 1f, _e255));
    let _e258 = (*uv_2);
    param_10 = _e258;
    let _e259 = getFromColor((&param_10));
    let _e260 = (*uv_2);
    param_11 = _e260;
    let _e261 = getToColor((&param_11));
    let _e262 = cover;
    base = mix(_e259, _e261, vec4(_e262));
    let _e265 = base;
    lum = dot(_e265.xyz, vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e268 = dustCol;
    let _e269 = lum;
    let _e273 = n;
    powder = ((_e268 * (0.65f + (0.55f * _e269))) + vec3((0.12f * (_e273 - 0.5f))));
    let _e278 = (*uv_2);
    let _e280 = uniforms.ratio;
    let _e286 = uniforms.progress;
    param_12 = (floor(((_e278 * vec2<f32>(_e280, 1f)) * 420f)) + vec2(floor((_e286 * 40f))));
    let _e291 = hash12((&param_12));
    grain = _e291;
    let _e292 = dust;
    let _e294 = uniforms.density;
    let _e296 = n;
    let _e300 = grain;
    a = clamp((((_e292 * _e294) * (0.7f + (0.5f * _e296))) * (0.8f + (0.4f * _e300))), 0f, 1f);
    let _e305 = base;
    let _e307 = powder;
    let _e308 = a;
    let _e310 = mix(_e305.xyz, _e307, vec3(_e308));
    let _e312 = base[3u];
    return vec4<f32>(_e310.x, _e310.y, _e310.z, _e312);
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.density = params.density;
    uniforms.cloudSize = params.cloud_size;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
