// Adapted from gl-transitions@3.7.0 (LensPush)
struct Params {
    direction_x: f32,
    direction_y: f32,
    strength: f32,
    fringe: f32,
    blur: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    direction: vec2<f32>,
    strength: f32,
    fringe: f32,
    blur: f32,
}

var<private> uniforms: GlUniforms;


fn getToColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn mirror(v: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e46 = (*v);
    let _e47 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e46 - (floor((_e46 / _e47)) * _e47)))));
}

fn getFromColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn strip(q: ptr<function, vec2<f32>>, d: ptr<function, vec2<f32>>) -> vec4<f32> {
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var phi_124_: bool;
    var phi_130_: bool;
    var phi_136_: bool;

    let _e51 = (*q)[0u];
    let _e52 = (_e51 >= 0f);
    phi_124_ = _e52;
    if _e52 {
        let _e54 = (*q)[0u];
        phi_124_ = (_e54 <= 1f);
    }
    let _e57 = phi_124_;
    phi_130_ = _e57;
    if _e57 {
        let _e59 = (*q)[1u];
        phi_130_ = (_e59 >= 0f);
    }
    let _e62 = phi_130_;
    phi_136_ = _e62;
    if _e62 {
        let _e64 = (*q)[1u];
        phi_136_ = (_e64 <= 1f);
    }
    let _e67 = phi_136_;
    if _e67 {
        let _e68 = (*q);
        param = _e68;
        let _e69 = getFromColor((&param));
        return _e69;
    }
    let _e70 = (*q);
    let _e71 = (*d);
    param_1 = (_e70 + _e71);
    let _e73 = mirror((&param_1));
    param_2 = _e73;
    let _e74 = getToColor((&param_2));
    return _e74;
}

fn gl_hash(p: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e47 = (*p);
    p3_ = fract((_e47.xyx * vec3<f32>(0.1031f, 0.103f, 0.0973f)));
    let _e51 = p3_;
    let _e52 = p3_;
    let _e57 = p3_;
    p3_ = (_e57 + vec3(dot(_e51, (_e52.yzx + vec3(33.33f)))));
    let _e61 = p3_[0u];
    let _e63 = p3_[1u];
    let _e66 = p3_[2u];
    return fract(((_e61 + _e63) * _e66));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var ad: vec2<f32>;
    var d_1: vec2<f32>;
    var p_1: f32;
    var pos: f32;
    var speed: f32;
    var len: f32;
    var h: f32;
    var hs: f32;
    var k: f32;
    var ca: f32;
    var aspect: vec2<f32>;
    var r: f32;
    var r2_: f32;
    var jitter: f32;
    var param_3: vec2<f32>;
    var col: vec3<f32>;
    var wsum: vec3<f32>;
    var alpha: f32;
    var i: i32;
    var t: f32;
    var w: vec3<f32>;
    var q_1: vec2<f32>;
    var b: f32;
    var c: vec4<f32>;
    var param_4: vec2<f32>;
    var param_5: vec2<f32>;

    let _e73 = uniforms.direction;
    ad = abs(_e73);
    let _e76 = uniforms.direction;
    let _e79 = ad[0u];
    let _e81 = ad[1u];
    let _e84 = ad;
    d_1 = (sign(_e76) * step(vec2((0.4142f * max(_e79, _e81))), _e84));
    let _e88 = d_1;
    let _e89 = d_1;
    if (dot(_e88, _e89) == 0f) {
        d_1 = vec2<f32>(-1f, 0f);
    }
    let _e93 = uniforms.progress;
    p_1 = _e93;
    let _e94 = p_1;
    let _e95 = p_1;
    let _e97 = p_1;
    let _e99 = p_1;
    let _e100 = p_1;
    pos = (((_e94 * _e95) * _e97) * ((_e99 * ((_e100 * 6f) - 15f)) + 10f));
    let _e106 = p_1;
    let _e108 = p_1;
    let _e110 = p_1;
    let _e113 = p_1;
    speed = (((((30f * _e106) * _e108) * (1f - _e110)) * (1f - _e113)) / 1.875f);
    let _e118 = uniforms.blur;
    let _e121 = speed;
    len = ((clamp(_e118, 0f, 1f) * 0.25f) * _e121);
    let _e123 = p_1;
    h = (1f - abs(((2f * _e123) - 1f)));
    let _e128 = h;
    let _e129 = h;
    let _e131 = h;
    hs = ((_e128 * _e129) * (3f - (2f * _e131)));
    let _e136 = uniforms.strength;
    let _e139 = hs;
    k = ((clamp(_e136, 0f, 1f) * 0.75f) * _e139);
    let _e142 = uniforms.fringe;
    let _e145 = hs;
    ca = ((clamp(_e142, 0f, 1f) * 0.06f) * _e145);
    let _e148 = uniforms.ratio;
    aspect = vec2<f32>(_e148, 1f);
    let _e150 = (*uv_2);
    let _e153 = aspect;
    let _e156 = aspect;
    r = (length(((_e150 - vec2(0.5f)) * _e153)) / length((_e156 * 0.5f)));
    let _e160 = r;
    let _e161 = r;
    r2_ = (_e160 * _e161);
    let _e163 = (*uv_2);
    let _e164 = aspect;
    param_3 = ((_e163 * _e164) * 731f);
    let _e167 = gl_hash((&param_3));
    jitter = _e167;
    col = vec3<f32>(0f, 0f, 0f);
    wsum = vec3<f32>(0f, 0f, 0f);
    alpha = 0f;
    i = 0i;
    loop {
        let _e168 = i;
        if (_e168 < 24i) {
            let _e170 = i;
            t = ((f32(_e170) + 0.5f) / 24f);
            let _e174 = t;
            let _e175 = t;
            let _e180 = t;
            w = vec3<f32>(_e174, (1f - abs(((2f * _e175) - 1f))), (1f - _e180));
            let _e183 = (*uv_2);
            let _e186 = k;
            let _e188 = k;
            let _e189 = r2_;
            let _e193 = ca;
            let _e194 = t;
            let _e197 = r2_;
            q_1 = (vec2(0.5f) + (((_e183 - vec2(0.5f)) * ((1f - _e186) + (_e188 * _e189))) * (1f - ((_e193 * (1f - _e194)) * _e197))));
            let _e203 = i;
            let _e206 = jitter;
            b = (fract((((f32(_e203) * 7f) + _e206) / 24f)) - 0.5f);
            let _e211 = q_1;
            let _e212 = d_1;
            let _e213 = pos;
            let _e214 = len;
            let _e215 = b;
            param_4 = (_e211 - (_e212 * clamp((_e213 + (_e214 * _e215)), 0f, 1f)));
            let _e221 = d_1;
            param_5 = _e221;
            let _e222 = strip((&param_4), (&param_5));
            c = _e222;
            let _e223 = w;
            let _e224 = c;
            let _e228 = c[3u];
            let _e230 = col;
            col = (_e230 + ((_e223 * _e224.xyz) * _e228));
            let _e232 = w;
            let _e234 = c[3u];
            let _e236 = wsum;
            wsum = (_e236 + (_e232 * _e234));
            let _e239 = c[3u];
            let _e240 = alpha;
            alpha = (_e240 + _e239);
            continue;
        } else {
            break;
        }
        continuing {
            let _e242 = i;
            i = (_e242 + 1i);
        }
    }
    let _e244 = wsum;
    let _e246 = col;
    col = (_e246 / max(_e244, vec3<f32>(0.00001f, 0.00001f, 0.00001f)));
    let _e248 = k;
    let _e250 = r2_;
    let _e253 = col;
    col = (_e253 * (1f - ((0.45f * _e248) * _e250)));
    let _e255 = col;
    let _e256 = alpha;
    return vec4<f32>(_e255.x, _e255.y, _e255.z, (_e256 / 24f));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.direction = vec2<f32>(params.direction_x, params.direction_y);
    uniforms.strength = params.strength;
    uniforms.fringe = params.fringe;
    uniforms.blur = params.blur;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
