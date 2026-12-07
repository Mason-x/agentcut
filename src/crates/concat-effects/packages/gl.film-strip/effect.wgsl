// Adapted from gl-transitions@3.7.0 (FilmStrip)
struct Params {
    frames: f32,
    shrink: f32,
    blur: f32,
    weave: f32,
    film_color: vec4<f32>,
    hole_color: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    frames: i32,
    shrink: f32,
    blur: f32,
    weave: f32,
    filmColor: vec4<f32>,
    holeColor: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn dither(cell: ptr<function, vec2<f32>>) -> f32 {
    let _e61 = (*cell);
    return fract((52.982918f * fract(dot(_e61, vec2<f32>(0.06711056f, 0.00583715f)))));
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

fn film(x: ptr<function, f32>, y: ptr<function, f32>, base: ptr<function, f32>, n: ptr<function, f32>, aa: ptr<function, f32>, holeX: ptr<function, f32>, holeSize: ptr<function, vec2<f32>>, holes: ptr<function, f32>) -> vec4<f32> {
    var pitch: f32;
    var jy: f32;
    var j: f32;
    var fy: f32;
    var c: vec4<f32>;
    var q: vec2<f32>;
    var local: vec4<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var inside: f32;
    var hy: f32;
    var hx: f32;
    var dd: vec2<f32>;
    var sd: f32;

    pitch = 1.08f;
    let _e82 = (*y);
    let _e83 = pitch;
    jy = floor((_e82 / _e83));
    let _e86 = (*base);
    let _e87 = jy;
    j = (_e86 + _e87);
    let _e89 = (*y);
    let _e90 = jy;
    let _e91 = pitch;
    fy = (_e89 - (_e90 * _e91));
    let _e95 = uniforms.filmColor;
    c = _e95;
    let _e96 = (*x);
    let _e98 = (*x);
    let _e101 = fy;
    if (((_e96 >= 0f) && (_e98 <= 1f)) && (_e101 <= 1f)) {
        let _e104 = (*x);
        let _e105 = fy;
        q = vec2<f32>(_e104, _e105);
        let _e107 = j;
        let _e108 = (*n);
        if (_e107 < _e108) {
            let _e110 = q;
            param = _e110;
            let _e111 = getFromColor((&param));
            local = _e111;
        } else {
            let _e112 = q;
            param_1 = _e112;
            let _e113 = getToColor((&param_1));
            local = _e113;
        }
        let _e114 = local;
        c = _e114;
    }
    let _e115 = (*x);
    let _e116 = (*x);
    let _e120 = uniforms.ratio;
    let _e122 = fy;
    let _e123 = fy;
    inside = min((min(_e115, (1f - _e116)) * _e120), min(_e122, (1f - _e123)));
    let _e128 = uniforms.filmColor;
    let _e129 = c;
    let _e130 = inside;
    let _e131 = (*aa);
    c = mix(_e128, _e129, vec4(clamp(((_e130 / _e131) + 0.5f), 0f, 1f)));
    let _e137 = (*y);
    let _e138 = pitch;
    let _e139 = (_e138 / 4f);
    let _e144 = pitch;
    hy = ((_e137 - (floor((_e137 / _e139)) * _e139)) - ((0.5f * _e144) / 4f));
    let _e148 = (*x);
    let _e151 = (*holeX);
    let _e154 = uniforms.ratio;
    hx = ((abs((_e148 - 0.5f)) - _e151) * _e154);
    let _e156 = hx;
    let _e157 = hy;
    let _e160 = (*holeSize);
    let _e163 = (*holeSize)[0u];
    dd = ((abs(vec2<f32>(_e156, _e157)) - _e160) + vec2((0.3f * _e163)));
    let _e167 = dd;
    let _e172 = dd[0u];
    let _e174 = dd[1u];
    let _e179 = (*holeSize)[0u];
    sd = ((length(max(_e167, vec2(0f))) + min(max(_e172, _e174), 0f)) - (0.3f * _e179));
    let _e182 = c;
    let _e184 = uniforms.holeColor;
    let _e185 = sd;
    let _e186 = (*aa);
    let _e190 = (*holes);
    return mix(_e182, _e184, vec4((clamp((0.5f - (_e185 / _e186)), 0f, 1f) * _e190)));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var n_1: f32;
    var pitch_1: f32;
    var p: f32;
    var env: f32;
    var k: f32;
    var x0_: f32;
    var slip: f32;
    var speed: f32;
    var wob: f32;
    var dx: f32;
    var dy: f32;
    var frameSlip: f32;
    var base_1: f32;
    var x_1: f32;
    var y_1: f32;
    var aa_1: f32;
    var margin: f32;
    var holeX_1: f32;
    var holeSize_1: vec2<f32>;
    var holes_1: f32;
    var len: f32;
    var color: vec4<f32>;
    var param_2: f32;
    var param_3: f32;
    var param_4: f32;
    var param_5: f32;
    var param_6: f32;
    var param_7: f32;
    var param_8: vec2<f32>;
    var param_9: f32;
    var jitter: f32;
    var param_10: vec2<f32>;
    var i: i32;
    var t: f32;
    var c_1: vec4<f32>;
    var param_11: f32;
    var param_12: f32;
    var param_13: f32;
    var param_14: f32;
    var param_15: f32;
    var param_16: f32;
    var param_17: vec2<f32>;
    var param_18: f32;
    var local_1: vec3<f32>;

    let _e106 = uniforms.frames;
    n_1 = max(f32(_e106), 1f);
    pitch_1 = 1.08f;
    let _e110 = uniforms.progress;
    p = _e110;
    let _e111 = p;
    let _e113 = p;
    env = (smoothstep(0f, 0.3f, _e111) * (1f - smoothstep(0.7f, 1f, _e113)));
    let _e118 = uniforms.shrink;
    let _e119 = env;
    k = (1f - (_e118 * _e119));
    let _e122 = p;
    x0_ = clamp(((_e122 - 0.15f) / 0.7f), 0f, 1f);
    let _e126 = x0_;
    let _e127 = x0_;
    let _e129 = x0_;
    let _e131 = x0_;
    let _e132 = x0_;
    slip = (((_e126 * _e127) * _e129) * ((_e131 * ((_e132 * 6f) - 15f)) + 10f));
    let _e138 = x0_;
    let _e140 = x0_;
    let _e142 = x0_;
    let _e145 = x0_;
    speed = (((((30f * _e138) * _e140) * (1f - _e142)) * (1f - _e145)) / 0.7f);
    let _e150 = uniforms.weave;
    let _e151 = env;
    wob = (_e150 * _e151);
    let _e153 = wob;
    let _e155 = uniforms.shrink;
    let _e158 = p;
    let _e162 = p;
    dx = ((_e153 * smoothstep(0f, 0.1f, _e155)) * ((0.006f * sin((_e158 * 47f))) + (0.004f * sin(((_e162 * 113f) + 1.3f)))));
    let _e169 = wob;
    let _e171 = p;
    let _e176 = speed;
    dy = (((_e169 * 0.012f) * sin(((_e171 * 71f) + 0.4f))) * (1f - (_e176 / 2.7f)));
    let _e180 = slip;
    let _e181 = n_1;
    frameSlip = (_e180 * _e181);
    let _e183 = frameSlip;
    base_1 = floor(_e183);
    let _e186 = (*uv_2)[0u];
    let _e188 = k;
    let _e191 = dx;
    x_1 = ((((_e186 - 0.5f) / _e188) + 0.5f) + _e191);
    let _e194 = (*uv_2)[1u];
    let _e196 = k;
    let _e199 = dy;
    let _e201 = frameSlip;
    let _e202 = base_1;
    let _e204 = pitch_1;
    y_1 = (((((_e194 - 0.5f) / _e196) + 0.5f) + _e199) + ((_e201 - _e202) * _e204));
    let _e207 = env;
    let _e212 = uniforms.shrink;
    aa_1 = (((0.002f * min(1f, (10f * _e207))) * min(1f, (20f * _e212))) + 0.0001f);
    let _e218 = uniforms.shrink;
    let _e221 = uniforms.shrink;
    margin = ((0.5f * _e218) / max((1f - _e221), 0.01f));
    let _e225 = margin;
    holeX_1 = (0.5f + (0.5f * _e225));
    let _e228 = margin;
    let _e231 = uniforms.ratio;
    let _e233 = pitch_1;
    holeSize_1 = vec2<f32>(((0.28f * _e228) * _e231), ((0.11f * _e233) / 4f));
    let _e237 = margin;
    holes_1 = smoothstep(0f, 0.02f, _e237);
    let _e240 = uniforms.blur;
    let _e242 = speed;
    let _e244 = n_1;
    len = (((_e240 * 0.06f) * _e242) * _e244);
    color = vec4<f32>(0f, 0f, 0f, 0f);
    let _e246 = len;
    if (_e246 < 0.00001f) {
        let _e248 = x_1;
        param_2 = _e248;
        let _e249 = y_1;
        param_3 = _e249;
        let _e250 = base_1;
        param_4 = _e250;
        let _e251 = n_1;
        param_5 = _e251;
        let _e252 = aa_1;
        param_6 = _e252;
        let _e253 = holeX_1;
        param_7 = _e253;
        let _e254 = holeSize_1;
        param_8 = _e254;
        let _e255 = holes_1;
        param_9 = _e255;
        let _e256 = film((&param_2), (&param_3), (&param_4), (&param_5), (&param_6), (&param_7), (&param_8), (&param_9));
        color = _e256;
    } else {
        let _e257 = (*uv_2);
        let _e259 = uniforms.ratio;
        param_10 = floor(((_e257 * vec2<f32>(_e259, 1f)) * 540f));
        let _e264 = dither((&param_10));
        jitter = _e264;
        i = 0i;
        loop {
            let _e265 = i;
            if (_e265 < 16i) {
                let _e267 = i;
                let _e269 = jitter;
                t = (((f32(_e267) + _e269) / 16f) - 0.5f);
                let _e273 = y_1;
                let _e274 = t;
                let _e275 = len;
                let _e278 = x_1;
                param_11 = _e278;
                param_12 = (_e273 + (_e274 * _e275));
                let _e279 = base_1;
                param_13 = _e279;
                let _e280 = n_1;
                param_14 = _e280;
                let _e281 = aa_1;
                param_15 = _e281;
                let _e282 = holeX_1;
                param_16 = _e282;
                let _e283 = holeSize_1;
                param_17 = _e283;
                let _e284 = holes_1;
                param_18 = _e284;
                let _e285 = film((&param_11), (&param_12), (&param_13), (&param_14), (&param_15), (&param_16), (&param_17), (&param_18));
                c_1 = _e285;
                let _e286 = c_1;
                let _e289 = c_1[3u];
                let _e290 = (_e286.xyz * _e289);
                let _e292 = c_1[3u];
                let _e297 = color;
                color = (_e297 + vec4<f32>(_e290.x, _e290.y, _e290.z, _e292));
                continue;
            } else {
                break;
            }
            continuing {
                let _e299 = i;
                i = (_e299 + 1i);
            }
        }
        let _e301 = color;
        color = (_e301 / vec4(16f));
        let _e305 = color[3u];
        if (_e305 > 0f) {
            let _e307 = color;
            let _e310 = color[3u];
            local_1 = (_e307.xyz / vec3(_e310));
        } else {
            local_1 = vec3<f32>(0f, 0f, 0f);
        }
        let _e313 = local_1;
        color[0u] = _e313.x;
        color[1u] = _e313.y;
        color[2u] = _e313.z;
    }
    let _e320 = wob;
    let _e322 = p;
    let _e329 = color;
    let _e331 = (_e329.xyz * (1f - ((0.08f * _e320) * (0.5f + (0.5f * sin((_e322 * 157f)))))));
    color[0u] = _e331.x;
    color[1u] = _e331.y;
    color[2u] = _e331.z;
    let _e338 = color;
    return _e338;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.frames = i32(round(params.frames));
    uniforms.shrink = params.shrink;
    uniforms.blur = params.blur;
    uniforms.weave = params.weave;
    uniforms.filmColor = params.film_color;
    uniforms.holeColor = params.hole_color;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
