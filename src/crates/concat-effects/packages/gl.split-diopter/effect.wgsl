// Adapted from gl-transitions@3.7.0 (SplitDiopter)
struct Params {
    blur_strength: f32,
    seam_width: f32,
    angle: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    blurStrength: f32,
    seamWidth: f32,
    angle: f32,
}

var<private> uniforms: GlUniforms;


fn getToColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn bokehTo(uv_1: ptr<function, vec2<f32>>, radius: ptr<function, f32>) -> vec4<f32> {
    var acc: vec4<f32>;
    var param: vec2<f32>;
    var aspect: vec2<f32>;
    var i: i32;
    var a: f32;
    var r: f32;
    var offset: vec2<f32>;
    var param_1: vec2<f32>;

    let _e52 = (*uv_1);
    param = _e52;
    let _e53 = getToColor((&param));
    acc = _e53;
    let _e55 = uniforms.ratio;
    aspect = vec2<f32>((1f / _e55), 1f);
    i = 0i;
    loop {
        let _e58 = i;
        if (_e58 < 8i) {
            let _e60 = i;
            a = (f32(_e60) * 2.3999631f);
            let _e63 = i;
            let _e68 = (*radius);
            r = (sqrt(((f32(_e63) + 1f) / 8f)) * _e68);
            let _e70 = a;
            let _e72 = a;
            let _e75 = r;
            let _e77 = aspect;
            offset = ((vec2<f32>(cos(_e70), sin(_e72)) * _e75) * _e77);
            let _e79 = (*uv_1);
            let _e80 = offset;
            param_1 = clamp((_e79 + _e80), vec2(0f), vec2(1f));
            let _e85 = getToColor((&param_1));
            let _e86 = acc;
            acc = (_e86 + _e85);
            continue;
        } else {
            break;
        }
        continuing {
            let _e88 = i;
            i = (_e88 + 1i);
        }
    }
    let _e90 = acc;
    return (_e90 / vec4(9f));
}

fn getFromColor(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_2);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn bokehFrom(uv_3: ptr<function, vec2<f32>>, radius_1: ptr<function, f32>) -> vec4<f32> {
    var acc_1: vec4<f32>;
    var param_2: vec2<f32>;
    var aspect_1: vec2<f32>;
    var i_1: i32;
    var a_1: f32;
    var r_1: f32;
    var offset_1: vec2<f32>;
    var param_3: vec2<f32>;

    let _e52 = (*uv_3);
    param_2 = _e52;
    let _e53 = getFromColor((&param_2));
    acc_1 = _e53;
    let _e55 = uniforms.ratio;
    aspect_1 = vec2<f32>((1f / _e55), 1f);
    i_1 = 0i;
    loop {
        let _e58 = i_1;
        if (_e58 < 8i) {
            let _e60 = i_1;
            a_1 = (f32(_e60) * 2.3999631f);
            let _e63 = i_1;
            let _e68 = (*radius_1);
            r_1 = (sqrt(((f32(_e63) + 1f) / 8f)) * _e68);
            let _e70 = a_1;
            let _e72 = a_1;
            let _e75 = r_1;
            let _e77 = aspect_1;
            offset_1 = ((vec2<f32>(cos(_e70), sin(_e72)) * _e75) * _e77);
            let _e79 = (*uv_3);
            let _e80 = offset_1;
            param_3 = clamp((_e79 + _e80), vec2(0f), vec2(1f));
            let _e85 = getFromColor((&param_3));
            let _e86 = acc_1;
            acc_1 = (_e86 + _e85);
            continue;
        } else {
            break;
        }
        continuing {
            let _e88 = i_1;
            i_1 = (_e88 + 1i);
        }
    }
    let _e90 = acc_1;
    return (_e90 / vec4(9f));
}

fn gl_transition(uv_4: ptr<function, vec2<f32>>) -> vec4<f32> {
    var env: f32;
    var dir: vec2<f32>;
    var proj: f32;
    var margin: f32;
    var seamPos: f32;
    var d: f32;
    var sNorm: f32;
    var seamBand: f32;
    var refractShift: vec2<f32>;
    var refractedUV: vec2<f32>;
    var fromBlur: f32;
    var toBlur: f32;
    var fromCol: vec4<f32>;
    var param_4: vec2<f32>;
    var param_5: f32;
    var toCol: vec4<f32>;
    var param_6: vec2<f32>;
    var param_7: f32;
    var chromaOffset: vec2<f32>;
    var toR: f32;
    var param_8: vec2<f32>;
    var toB: f32;
    var param_9: vec2<f32>;
    var sideMix: f32;
    var result: vec4<f32>;
    var hNorm: f32;
    var shNorm: f32;
    var glassHighlight: f32;
    var glassShadow: f32;

    let _e73 = uniforms.progress;
    env = sin((_e73 * 3.1415927f));
    let _e77 = uniforms.angle;
    let _e80 = uniforms.angle;
    dir = vec2<f32>(cos(_e77), sin(_e80));
    let _e83 = (*uv_4);
    let _e86 = dir;
    proj = (dot((_e83 - vec2(0.5f)), _e86) + 0.5f);
    let _e90 = uniforms.seamWidth;
    margin = (0.25f + _e90);
    let _e92 = margin;
    let _e94 = margin;
    let _e97 = uniforms.progress;
    seamPos = mix(-(_e92), (1f + _e94), _e97);
    let _e99 = proj;
    let _e100 = seamPos;
    d = (_e99 - _e100);
    let _e102 = d;
    let _e104 = uniforms.seamWidth;
    sNorm = (_e102 / max((_e104 * 0.75f), 0.005f));
    let _e108 = sNorm;
    let _e110 = sNorm;
    seamBand = exp((-(_e108) * _e110));
    let _e113 = dir;
    let _e114 = d;
    let _e116 = uniforms.seamWidth;
    let _e120 = seamBand;
    let _e123 = env;
    refractShift = ((((_e113 * (_e114 / max(_e116, 0.01f))) * _e120) * 0.018f) * _e123);
    let _e125 = (*uv_4);
    let _e126 = refractShift;
    refractedUV = clamp((_e125 + _e126), vec2(0f), vec2(1f));
    let _e132 = uniforms.blurStrength;
    let _e134 = uniforms.progress;
    let _e138 = uniforms.seamWidth;
    let _e141 = uniforms.seamWidth;
    let _e143 = d;
    fromBlur = ((_e132 * smoothstep(0f, 0.28f, _e134)) * (0.45f + (0.55f * smoothstep(-(_e138), (_e141 * 2.5f), _e143))));
    let _e149 = uniforms.blurStrength;
    let _e151 = env;
    let _e153 = seamBand;
    toBlur = (((_e149 * 0.65f) * _e151) * _e153);
    let _e155 = refractedUV;
    param_4 = _e155;
    let _e156 = fromBlur;
    param_5 = _e156;
    let _e157 = bokehFrom((&param_4), (&param_5));
    fromCol = _e157;
    let _e158 = refractedUV;
    param_6 = _e158;
    let _e159 = toBlur;
    param_7 = _e159;
    let _e160 = bokehTo((&param_6), (&param_7));
    toCol = _e160;
    let _e161 = dir;
    let _e162 = seamBand;
    let _e165 = env;
    chromaOffset = (((_e161 * _e162) * 0.005f) * _e165);
    let _e167 = refractedUV;
    let _e168 = chromaOffset;
    param_8 = clamp((_e167 + _e168), vec2(0f), vec2(1f));
    let _e173 = getToColor((&param_8));
    toR = _e173.x;
    let _e175 = refractedUV;
    let _e176 = chromaOffset;
    param_9 = clamp((_e175 - _e176), vec2(0f), vec2(1f));
    let _e181 = getToColor((&param_9));
    toB = _e181.z;
    let _e184 = toCol[0u];
    let _e185 = toR;
    let _e186 = seamBand;
    let _e188 = env;
    toCol[0u] = mix(_e184, _e185, ((_e186 * 0.55f) * _e188));
    let _e193 = toCol[2u];
    let _e194 = toB;
    let _e195 = seamBand;
    let _e197 = env;
    toCol[2u] = mix(_e193, _e194, ((_e195 * 0.55f) * _e197));
    let _e202 = uniforms.seamWidth;
    let _e204 = uniforms.seamWidth;
    let _e206 = d;
    sideMix = smoothstep(_e202, -(_e204), _e206);
    let _e208 = fromCol;
    let _e209 = toCol;
    let _e210 = sideMix;
    result = mix(_e208, _e209, vec4(_e210));
    let _e213 = d;
    let _e215 = uniforms.seamWidth;
    let _e219 = uniforms.seamWidth;
    hNorm = ((_e213 - (_e215 * 0.12f)) / max((_e219 * 0.28f), 0.004f));
    let _e223 = d;
    let _e225 = uniforms.seamWidth;
    let _e229 = uniforms.seamWidth;
    shNorm = ((_e223 + (_e225 * 0.18f)) / max((_e229 * 0.35f), 0.004f));
    let _e233 = hNorm;
    let _e235 = hNorm;
    let _e239 = env;
    glassHighlight = ((exp((-(_e233) * _e235)) * 0.16f) * _e239);
    let _e241 = shNorm;
    let _e243 = shNorm;
    let _e247 = env;
    glassShadow = ((exp((-(_e241) * _e243)) * 0.1f) * _e247);
    let _e249 = result;
    let _e251 = glassShadow;
    let _e254 = glassHighlight;
    let _e257 = result[3u];
    let _e259 = ((_e249.xyz * (1f - _e251)) + ((vec3<f32>(0.96f, 0.98f, 1f) * _e254) * _e257));
    result[0u] = _e259.x;
    result[1u] = _e259.y;
    result[2u] = _e259.z;
    let _e266 = result;
    return _e266;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.blurStrength = params.blur_strength;
    uniforms.seamWidth = params.seam_width;
    uniforms.angle = params.angle;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
