// Adapted from gl-transitions@3.7.0 (BadBytes)
struct Params {
    rows: f32,
    tint: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    rows: f32,
    tint: f32,
}

var<private> uniforms: GlUniforms;


fn gl_luma(c: ptr<function, vec3<f32>>) -> f32 {
    let _e45 = (*c);
    return dot(_e45, vec3<f32>(0.299f, 0.587f, 0.114f));
}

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

fn gl_hash(n: ptr<function, f32>) -> f32 {
    var q: f32;

    let _e46 = (*n);
    q = fract(((_e46 * 0.1031f) + 0.37f));
    let _e50 = q;
    let _e52 = q;
    q = (_e52 * (_e50 + 33.33f));
    let _e54 = q;
    let _e55 = q;
    let _e56 = q;
    return fract((_e54 * (_e55 + _e56)));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p: f32;
    var n_1: vec2<f32>;
    var b: vec2<f32>;
    var d: f32;
    var shift: f32;
    var chroma: f32;
    var seg: f32;
    var dc: vec3<f32>;
    var i: i32;
    var f: f32;
    var h: f32;
    var param: f32;
    var on: f32;
    var param_1: f32;
    var off: f32;
    var param_2: f32;
    var restart: f32;
    var param_3: f32;
    var param_4: f32;
    var param_5: f32;
    var param_6: f32;
    var q_1: vec2<f32>;
    var r: vec2<f32>;
    var incoming: bool;
    var param_7: f32;
    var c_1: vec4<f32>;
    var local: vec4<f32>;
    var param_8: vec2<f32>;
    var param_9: vec2<f32>;
    var hue: vec3<f32>;
    var local_1: vec3<f32>;
    var param_10: vec2<f32>;
    var param_11: vec2<f32>;
    var col: vec3<f32>;
    var param_12: vec3<f32>;
    var param_13: vec3<f32>;
    var param_14: vec3<f32>;

    let _e83 = uniforms.progress;
    p = _e83;
    let _e85 = uniforms.rows;
    let _e87 = uniforms.ratio;
    let _e90 = uniforms.rows;
    n_1 = floor(vec2<f32>((_e85 * _e87), _e90));
    let _e93 = (*uv_2);
    let _e94 = n_1;
    let _e97 = n_1;
    b = min(floor((_e93 * _e94)), (_e97 - vec2(1f)));
    let _e102 = n_1[1u];
    let _e105 = b[1u];
    let _e108 = n_1[0u];
    let _e111 = b[0u];
    d = ((((_e102 - 1f) - _e105) * _e108) + _e111);
    shift = 0f;
    chroma = 0f;
    seg = 0f;
    dc = vec3<f32>(0f, 0f, 0f);
    i = 0i;
    loop {
        let _e113 = i;
        if (_e113 < 9i) {
            let _e115 = i;
            f = f32(_e115);
            let _e117 = f;
            param = (_e117 + 3f);
            let _e119 = gl_hash((&param));
            h = _e119;
            let _e120 = d;
            let _e122 = n_1[0u];
            let _e124 = n_1[1u];
            let _e126 = f;
            let _e127 = h;
            if (_e120 < floor((((_e122 * _e124) * (_e126 + (0.8f * _e127))) / 9f))) {
                break;
            }
            let _e134 = f;
            param_1 = (_e134 + 41f);
            let _e136 = gl_hash((&param_1));
            on = (0.03f + (0.4f * _e136));
            let _e139 = f;
            param_2 = (_e139 + 19f);
            let _e141 = gl_hash((&param_2));
            off = (0.6f + (0.36f * _e141));
            let _e144 = f;
            seg = (_e144 + 1f);
            let _e146 = p;
            let _e147 = on;
            let _e149 = p;
            let _e150 = off;
            if ((_e146 < _e147) || (_e149 > _e150)) {
                continue;
            }
            let _e153 = p;
            let _e154 = on;
            let _e157 = off;
            let _e158 = on;
            restart = (1f + floor(((3f * (_e153 - _e154)) / (_e157 - _e158))));
            let _e163 = h;
            let _e167 = n_1[0u];
            let _e170 = restart;
            let _e174 = shift;
            shift = (_e174 + (floor((((_e163 - 0.5f) * 0.5f) * _e167)) * (0.5f + (0.5f * _e170))));
            let _e176 = f;
            param_3 = (_e176 + 77f);
            let _e178 = gl_hash((&param_3));
            let _e182 = chroma;
            chroma = (_e182 + floor(((_e178 - 0.5f) * 8f)));
            let _e184 = f;
            let _e186 = restart;
            param_4 = ((_e184 + 5f) + _e186);
            let _e188 = gl_hash((&param_4));
            let _e189 = f;
            param_5 = (_e189 + 25f);
            let _e191 = gl_hash((&param_5));
            let _e192 = f;
            param_6 = (_e192 + 61f);
            let _e194 = gl_hash((&param_6));
            let _e199 = f;
            let _e207 = dc;
            dc = (_e207 + (((vec3<f32>(_e188, _e191, _e194) - vec3(0.5f)) * 1.6f) * (((_e199 - (floor((_e199 / 2f)) * 2f)) * 2f) - 1f)));
            continue;
        } else {
            break;
        }
        continuing {
            let _e209 = i;
            i = (_e209 + 1i);
        }
    }
    let _e211 = dc;
    let _e215 = dc;
    dc = (_e215 / vec3((1f + (0.9f * length(_e211)))));
    let _e219 = (*uv_2)[0u];
    let _e220 = shift;
    let _e223 = n_1[0u];
    let _e228 = (*uv_2)[1u];
    q_1 = vec2<f32>(fract((_e219 + (floor(_e220) / _e223))), _e228);
    let _e231 = (*uv_2)[0u];
    let _e232 = shift;
    let _e234 = chroma;
    let _e237 = n_1[0u];
    let _e242 = (*uv_2)[1u];
    r = vec2<f32>(fract((_e231 + ((floor(_e232) + _e234) / _e237))), _e242);
    let _e244 = p;
    let _e245 = seg;
    param_7 = (_e245 + 11f);
    let _e247 = gl_hash((&param_7));
    incoming = (_e244 > (0.3f + (0.4f * _e247)));
    let _e251 = incoming;
    if _e251 {
        let _e252 = q_1;
        param_8 = _e252;
        let _e253 = getToColor((&param_8));
        local = _e253;
    } else {
        let _e254 = q_1;
        param_9 = _e254;
        let _e255 = getFromColor((&param_9));
        local = _e255;
    }
    let _e256 = local;
    c_1 = _e256;
    let _e257 = incoming;
    if _e257 {
        let _e258 = r;
        param_10 = _e258;
        let _e259 = getToColor((&param_10));
        local_1 = _e259.xyz;
    } else {
        let _e261 = r;
        param_11 = _e261;
        let _e262 = getFromColor((&param_11));
        local_1 = _e262.xyz;
    }
    let _e264 = local_1;
    hue = _e264;
    let _e265 = c_1;
    param_12 = _e265.xyz;
    let _e267 = gl_luma((&param_12));
    let _e268 = hue;
    let _e269 = hue;
    param_13 = _e269;
    let _e270 = gl_luma((&param_13));
    let _e273 = dc;
    col = (vec3(_e267) + ((_e268 - vec3(_e270)) * (1f + (0.8f * min(length(_e273), 1f)))));
    let _e282 = uniforms.tint;
    let _e283 = dc;
    let _e284 = dc;
    param_14 = _e284;
    let _e285 = gl_luma((&param_14));
    let _e290 = col;
    col = (_e290 + ((_e283 - vec3((0.6f * _e285))) * _e282));
    let _e292 = col;
    let _e295 = clamp(_e292, vec3(0f), vec3(1f));
    let _e297 = c_1[3u];
    return vec4<f32>(_e295.x, _e295.y, _e295.z, _e297);
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.rows = params.rows;
    uniforms.tint = params.tint;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
