// Adapted from gl-transitions@3.7.0 (GreaseSpots)
struct Params {
    drops: f32,
    oil: vec4<f32>,
    seed: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    drops: f32,
    oil: vec4<f32>,
    seed: f32,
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

fn gl_hash(p: ptr<function, vec2<f32>>) -> f32 {
    var q: vec3<f32>;

    let _e67 = (*p);
    q = fract((_e67.xyx * 0.1031f));
    let _e71 = q;
    let _e72 = q;
    let _e77 = q;
    q = (_e77 + vec3(dot(_e71, (_e72.yzx + vec3(33.33f)))));
    let _e81 = q[0u];
    let _e83 = q[1u];
    let _e86 = q[2u];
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

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var R: vec2<f32>;
    var P: vec2<f32>;
    var fiber: f32;
    var param_4: vec2<f32>;
    var param_5: vec2<f32>;
    var param_6: vec2<f32>;
    var lobes: f32;
    var param_7: vec2<f32>;
    var param_8: vec2<f32>;
    var size: f32;
    var soak: f32;
    var depth: f32;
    var damp: f32;
    var i_1: i32;
    var fi: f32;
    var c: vec2<f32>;
    var param_9: vec2<f32>;
    var param_10: vec2<f32>;
    var t0_: f32;
    var param_11: vec2<f32>;
    var r: f32;
    var e: f32;
    var late: f32;
    var edge: f32;
    var wet: f32;
    var clear: f32;
    var rim: f32;
    var deep: f32;
    var a: vec4<f32>;
    var param_12: vec2<f32>;
    var b: vec4<f32>;
    var param_13: vec2<f32>;
    var p_2: f32;
    var k: f32;
    var tone: vec3<f32>;
    var paper: vec3<f32>;
    var lit: vec3<f32>;
    var ghost: f32;
    var soaked: vec3<f32>;

    let _e106 = uniforms.ratio;
    R = vec2<f32>(_e106, 1f);
    let _e108 = (*uv_2);
    let _e109 = R;
    P = (_e108 * _e109);
    let _e111 = P;
    param_4 = (_e111 * 28f);
    let _e113 = noise((&param_4));
    let _e114 = P;
    param_5 = (_e114 * 61f);
    let _e116 = noise((&param_5));
    let _e120 = P;
    param_6 = ((mat2x2<f32>(vec2<f32>(0.8f, 0.6f), vec2<f32>(-0.6f, 0.8f)) * _e120) * vec2<f32>(30f, 140f));
    let _e123 = noise((&param_6));
    fiber = ((0.6f * ((_e113 + _e116) - 1f)) + (0.5f * (_e123 - 0.5f)));
    let _e127 = P;
    param_7 = (_e127 * 5f);
    let _e129 = noise((&param_7));
    let _e130 = P;
    param_8 = (_e130 * 13f);
    let _e132 = noise((&param_8));
    lobes = ((_e129 + (0.5f * _e132)) - 0.75f);
    let _e137 = uniforms.ratio;
    size = (0.75f * sqrt(min(_e137, 1f)));
    soak = -1f;
    depth = 0f;
    damp = 0f;
    i_1 = 0i;
    loop {
        let _e141 = i_1;
        if (_e141 < 8i) {
            let _e143 = i_1;
            let _e146 = uniforms.drops;
            if (f32(_e143) >= _e146) {
                break;
            }
            let _e148 = i_1;
            let _e151 = uniforms.seed;
            fi = (f32(_e148) + (_e151 * 7.13f));
            let _e154 = fi;
            param_9 = vec2<f32>(_e154, 1.3f);
            let _e156 = gl_hash((&param_9));
            let _e159 = fi;
            param_10 = vec2<f32>(2.7f, _e159);
            let _e161 = gl_hash((&param_10));
            let _e165 = R;
            c = (vec2<f32>((0.1f + (0.8f * _e156)), (0.1f + (0.8f * _e161))) * _e165);
            let _e167 = i_1;
            let _e171 = uniforms.drops;
            let _e173 = fi;
            param_11 = vec2<f32>(_e173, 5.1f);
            let _e175 = gl_hash((&param_11));
            t0_ = (((0.55f * f32(_e167)) / _e171) + (0.04f * _e175));
            let _e178 = size;
            let _e180 = uniforms.progress;
            let _e181 = t0_;
            r = (_e178 * sqrt(max((_e180 - _e181), 0f)));
            let _e186 = r;
            let _e187 = P;
            let _e188 = c;
            let _e192 = r;
            let _e194 = lobes;
            e = ((_e186 - length((_e187 - _e188))) + ((0.25f * _e192) * _e194));
            let _e197 = soak;
            let _e198 = e;
            soak = max(_e197, _e198);
            let _e200 = depth;
            let _e201 = e;
            let _e202 = r;
            depth = max(_e200, (_e201 / ((0.5f * _e202) + 0.02f)));
            let _e207 = damp;
            let _e208 = r;
            let _e210 = e;
            let _e211 = fiber;
            damp = max(_e207, (smoothstep(0f, 0.08f, _e208) * smoothstep(-0.03f, 0f, (_e210 + (0.03f * _e211)))));
            continue;
        } else {
            break;
        }
        continuing {
            let _e217 = i_1;
            i_1 = (_e217 + 1i);
        }
    }
    let _e220 = uniforms.progress;
    late = smoothstep(0.6f, 1f, _e220);
    let _e222 = late;
    let _e224 = soak;
    soak = (_e224 + (_e222 * 2f));
    let _e226 = late;
    let _e228 = depth;
    depth = (_e228 + (_e226 * 4f));
    let _e230 = soak;
    let _e231 = damp;
    let _e233 = fiber;
    edge = (_e230 + ((0.004f * _e231) * _e233));
    let _e236 = edge;
    wet = smoothstep(0f, 0.004f, _e236);
    let _e238 = wet;
    let _e239 = damp;
    clear = max(_e238, (0.45f * _e239));
    let _e242 = wet;
    let _e243 = edge;
    rim = (_e242 * (1f - smoothstep(0f, 0.012f, _e243)));
    let _e247 = depth;
    deep = clamp(_e247, 0f, 1f);
    let _e249 = (*uv_2);
    param_12 = _e249;
    let _e250 = getFromColor((&param_12));
    a = _e250;
    let _e251 = (*uv_2);
    param_13 = _e251;
    let _e252 = getToColor((&param_13));
    b = _e252;
    let _e254 = uniforms.progress;
    p_2 = _e254;
    let _e257 = uniforms.oil[3u];
    let _e258 = p_2;
    k = (_e257 * (1f - smoothstep(0.45f, 0.95f, _e258)));
    let _e263 = uniforms.oil;
    let _e267 = uniforms.oil[0u];
    let _e270 = uniforms.oil[1u];
    let _e274 = uniforms.oil[2u];
    tone = (_e263.xyz / vec3(max(max(_e267, _e270), max(_e274, 0.01f))));
    let _e279 = a;
    let _e281 = k;
    let _e283 = p_2;
    let _e286 = fiber;
    paper = (_e279.xyz * (1f + (((0.035f * _e281) * smoothstep(0f, 0.15f, _e283)) * _e286)));
    let _e290 = b;
    let _e292 = b;
    let _e297 = tone;
    let _e299 = k;
    let _e303 = k;
    let _e305 = fiber;
    lit = (mix(_e290.xyz, (((_e292.xyz * 1.1f) + vec3(0.12f)) * _e297), vec3((0.45f * _e299))) * (1f + ((0.07f * _e303) * _e305)));
    let _e309 = deep;
    let _e312 = p_2;
    ghost = ((0.4f * (1f - _e309)) * (1f - _e312));
    let _e315 = lit;
    let _e316 = lit;
    let _e319 = a;
    let _e322 = ghost;
    soaked = (_e315 + (((vec3(1f) - _e316) * _e319.xyz) * _e322));
    let _e325 = tone;
    let _e327 = rim;
    let _e329 = k;
    let _e333 = soaked;
    soaked = (_e333 * mix(vec3<f32>(1f, 1f, 1f), (_e325 * 0.6f), vec3(((0.5f * _e327) * _e329))));
    let _e335 = paper;
    let _e336 = soaked;
    let _e337 = clear;
    let _e339 = mix(_e335, _e336, vec3(_e337));
    let _e341 = a[3u];
    let _e343 = b[3u];
    let _e344 = clear;
    return vec4<f32>(_e339.x, _e339.y, _e339.z, mix(_e341, _e343, _e344));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.drops = params.drops;
    uniforms.oil = params.oil;
    uniforms.seed = params.seed;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
