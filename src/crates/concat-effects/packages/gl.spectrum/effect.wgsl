// Adapted from gl-transitions@3.7.0 (Spectrum)
struct Params {
    saturation: f32,
    slit: f32,
    bow: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    saturation: f32,
    slit: f32,
    bow: f32,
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

fn wavelength(l: ptr<function, f32>) -> vec3<f32> {
    var a: vec3<f32>;
    var c: vec3<f32>;
    var v: f32;

    let _e66 = (*l);
    a = ((vec3(_e66) - vec3<f32>(0.16f, 0.47f, 0.78f)) / vec3<f32>(0.25f, 0.22f, 0.21f));
    let _e70 = a;
    let _e72 = a;
    c = exp((-(_e70) * _e72));
    let _e75 = (*l);
    v = ((_e75 - 1f) / 0.12f);
    let _e78 = v;
    let _e80 = v;
    let _e85 = c[0u];
    c[0u] = (_e85 + (0.4f * exp((-(_e78) * _e80))));
    let _e88 = c;
    return (_e88 + vec3(0.004f));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p: f32;
    var e: f32;
    var d: f32;
    var w: f32;
    var dy: f32;
    var x: f32;
    var reach: f32;
    var D: f32;
    var lo: f32;
    var hi: f32;
    var m: f32;
    var cell: vec2<f32>;
    var jit: f32;
    var acc: vec4<f32>;
    var sum: vec3<f32>;
    var i: i32;
    var l_1: f32;
    var at: vec2<f32>;
    var s: vec3<f32>;
    var param: f32;
    var c_1: vec4<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var n: f32;
    var alpha: f32;
    var white: vec3<f32>;
    var ray: vec3<f32>;
    var tint: vec3<f32>;
    var col: vec3<f32>;
    var rgb: vec3<f32>;
    var local: vec4<f32>;

    let _e95 = uniforms.progress;
    p = _e95;
    let _e96 = p;
    e = (1f - abs(((2f * _e96) - 1f)));
    let _e101 = e;
    let _e102 = e;
    let _e106 = e;
    e = (_e106 * (_e101 * (3f - (2f * _e102))));
    let _e108 = e;
    let _e111 = uniforms.slit;
    d = (pow(_e108, 2.4f) * (1f - clamp(_e111, 0.005f, 0.9f)));
    let _e115 = d;
    w = (1f - _e115);
    let _e118 = (*uv_2)[1u];
    dy = (_e118 - 0.5f);
    let _e121 = (*uv_2)[0u];
    let _e124 = uniforms.bow;
    let _e125 = d;
    let _e127 = w;
    let _e129 = dy;
    let _e131 = dy;
    let _e132 = p;
    x = ((_e121 - 0.5f) + ((((_e124 * _e125) * _e127) * _e129) * (_e131 + (0.8f * (1f - (2f * _e132))))));
    let _e139 = w;
    let _e141 = d;
    let _e143 = d;
    reach = ((0.5f * _e139) + ((0.6f * _e141) * (1f - smoothstep(0.1f, 0.5f, _e143))));
    let _e148 = d;
    D = max(_e148, 0.0001f);
    let _e150 = x;
    let _e151 = reach;
    let _e153 = D;
    lo = clamp((((_e150 - _e151) / _e153) + 0.5f), 0f, 0.97f);
    let _e157 = x;
    let _e158 = reach;
    let _e160 = D;
    hi = clamp((((_e157 + _e158) / _e160) + 0.5f), 0.03f, 1f);
    let _e164 = p;
    m = ((smoothstep(0.43f, 0.57f, _e164) * 1.02f) - 0.01f);
    let _e168 = (*uv_2);
    let _e170 = uniforms.ratio;
    cell = floor(((_e168 * vec2<f32>(_e170, 1f)) * 720f));
    let _e175 = cell;
    let _e181 = d;
    jit = ((fract((52.982918f * fract(dot(_e175, vec2<f32>(0.06711056f, 0.00583715f))))) - 0.5f) * smoothstep(0f, 0.2f, _e181));
    acc = vec4<f32>(0f, 0f, 0f, 0f);
    sum = vec3<f32>(0f, 0f, 0f);
    i = 0i;
    loop {
        let _e184 = i;
        if (_e184 < 30i) {
            let _e186 = lo;
            let _e187 = hi;
            let _e188 = i;
            let _e191 = jit;
            l_1 = mix(_e186, _e187, (((f32(_e188) + 0.5f) + _e191) / 30f));
            let _e195 = x;
            let _e196 = d;
            let _e197 = l_1;
            let _e201 = w;
            let _e205 = (*uv_2)[1u];
            at = vec2<f32>((((_e195 - (_e196 * (_e197 - 0.5f))) / _e201) + 0.5f), _e205);
            let _e208 = at[0u];
            at[0u] = (1f - abs((1f - (_e208 - (floor((_e208 / 2f)) * 2f)))));
            let _e217 = l_1;
            param = _e217;
            let _e218 = wavelength((&param));
            s = _e218;
            let _e219 = i;
            let _e224 = m;
            if (fract(((f32(_e219) * 0.618034f) + 0.31f)) < _e224) {
                let _e226 = at;
                param_1 = _e226;
                let _e227 = getToColor((&param_1));
                c_1 = _e227;
            } else {
                let _e228 = at;
                param_2 = _e228;
                let _e229 = getFromColor((&param_2));
                c_1 = _e229;
            }
            let _e230 = c_1;
            let _e233 = c_1[3u];
            let _e235 = s;
            let _e236 = ((_e230.xyz * _e233) * _e235);
            let _e238 = c_1[3u];
            let _e243 = acc;
            acc = (_e243 + vec4<f32>(_e236.x, _e236.y, _e236.z, _e238));
            let _e245 = s;
            let _e246 = sum;
            sum = (_e246 + _e245);
            continue;
        } else {
            break;
        }
        continuing {
            let _e248 = i;
            i = (_e248 + 1i);
        }
    }
    n = 30f;
    let _e251 = acc[3u];
    let _e252 = n;
    alpha = (_e251 / _e252);
    let _e254 = acc;
    let _e256 = sum;
    white = (_e254.xyz / _e256);
    let _e258 = white;
    let _e259 = white;
    let _e262 = d;
    let _e264 = d;
    ray = mix(_e258, vec3(dot(_e259, vec3<f32>(0.333f, 0.333f, 0.333f))), vec3(((0.7f * _e262) * _e264)));
    let _e268 = sum;
    let _e269 = n;
    tint = (_e268 / vec3(_e269));
    let _e272 = tint;
    let _e273 = tint;
    let _e276 = tint[0u];
    let _e278 = tint[1u];
    let _e281 = tint[2u];
    col = (_e272 / vec3(mix(dot(_e273, vec3<f32>(0.333f, 0.333f, 0.333f)), max(max(_e276, _e278), _e281), 0.6f)));
    let _e286 = col;
    let _e287 = hi;
    let _e288 = lo;
    col = mix(_e286, vec3<f32>(1f, 1f, 1f), vec3(smoothstep(0.5f, 1f, (_e287 - _e288))));
    let _e293 = white;
    let _e294 = ray;
    let _e295 = col;
    let _e300 = col;
    let _e302 = d;
    let _e304 = alpha;
    let _e308 = uniforms.saturation;
    let _e309 = d;
    rgb = mix(_e293, ((_e294 * (vec3(0.2f) + (_e295 * 1.2f))) + (((_e300 * 0.1f) * _e302) * _e304)), vec3((_e308 * smoothstep(0f, 0.45f, _e309))));
    let _e314 = alpha;
    if (_e314 > 0f) {
        let _e316 = rgb;
        let _e317 = alpha;
        let _e321 = min((_e316 / vec3(_e317)), vec3(1f));
        let _e322 = alpha;
        local = vec4<f32>(_e321.x, _e321.y, _e321.z, _e322);
    } else {
        local = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e327 = local;
    return _e327;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.saturation = params.saturation;
    uniforms.slit = params.slit;
    uniforms.bow = params.bow;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
