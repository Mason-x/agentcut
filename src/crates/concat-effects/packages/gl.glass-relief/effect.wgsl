// Adapted from gl-transitions@3.7.0 (GlassRelief)
struct Params {
    refraction: f32,
    shine: f32,
    light_x: f32,
    light_y: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    refraction: f32,
    shine: f32,
    light: vec2<f32>,
}

var<private> uniforms: GlUniforms;


fn getFromColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn gl_luma(c: ptr<function, vec4<f32>>) -> f32 {
    let _e49 = (*c);
    let _e53 = (*c)[3u];
    let _e56 = (*c)[3u];
    return ((dot(_e49.xyz, vec3<f32>(0.299f, 0.587f, 0.114f)) * _e53) + (0.3f * (1f - _e56)));
}

fn getToColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn mirror(v: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e49 = (*v);
    let _e50 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e49 - (floor((_e49 / _e50)) * _e50)))));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var rise: f32;
    var melt: f32;
    var relief: f32;
    var turn: mat2x2<f32>;
    var dir: vec2<f32>;
    var sw: f32;
    var sl: f32;
    var sdd: f32;
    var sd: vec2<f32>;
    var sld: vec2<f32>;
    var i: i32;
    var f: f32;
    var d: vec2<f32>;
    var w: f32;
    var l: f32;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec4<f32>;
    var h: f32;
    var g: vec2<f32>;
    var off: vec2<f32>;
    var behind: vec4<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<f32>;
    var fringe: f32;
    var cr: vec4<f32>;
    var param_5: vec2<f32>;
    var param_6: vec2<f32>;
    var cb: vec4<f32>;
    var param_7: vec2<f32>;
    var param_8: vec2<f32>;
    var n: vec3<f32>;
    var a: f32;
    var ld: vec2<f32>;
    var lt: vec3<f32>;
    var diff: f32;
    var spec: f32;
    var rim: f32;
    var glass: vec3<f32>;
    var to: vec4<f32>;
    var param_9: vec2<f32>;
    var lag: f32;
    var param_10: vec4<f32>;
    var fill: f32;

    let _e94 = uniforms.progress;
    rise = smoothstep(0f, 0.4f, _e94);
    let _e97 = uniforms.progress;
    melt = smoothstep(0.35f, 1f, _e97);
    let _e99 = rise;
    let _e100 = melt;
    relief = (_e99 * (1f - _e100));
    turn = mat2x2<f32>(vec2<f32>(-0.73736f, 0.67549f), vec2<f32>(-0.67549f, -0.73736f));
    dir = vec2<f32>(1f, 0f);
    sw = 0f;
    sl = 0f;
    sdd = 0f;
    sd = vec2<f32>(0f, 0f);
    sld = vec2<f32>(0f, 0f);
    i = 0i;
    loop {
        let _e103 = i;
        if (_e103 < 24i) {
            let _e105 = i;
            f = ((f32(_e105) + 0.5f) / 24f);
            let _e109 = f;
            let _e112 = dir;
            d = (_e112 * (0.05f * sqrt(_e109)));
            let _e114 = f;
            w = exp((-4f * _e114));
            let _e117 = (*uv_2);
            let _e119 = d[0u];
            let _e121 = uniforms.ratio;
            let _e124 = d[1u];
            param = (_e117 + vec2<f32>((_e119 / _e121), _e124));
            let _e127 = mirror((&param));
            param_1 = _e127;
            let _e128 = getToColor((&param_1));
            param_2 = _e128;
            let _e129 = gl_luma((&param_2));
            l = _e129;
            let _e130 = w;
            let _e131 = sw;
            sw = (_e131 + _e130);
            let _e133 = w;
            let _e134 = l;
            let _e136 = sl;
            sl = (_e136 + (_e133 * _e134));
            let _e138 = w;
            let _e139 = d;
            let _e141 = sd;
            sd = (_e141 + (_e139 * _e138));
            let _e143 = w;
            let _e144 = l;
            let _e146 = d;
            let _e148 = sld;
            sld = (_e148 + (_e146 * (_e143 * _e144)));
            let _e150 = w;
            let _e151 = d;
            let _e152 = d;
            let _e155 = sdd;
            sdd = (_e155 + (_e150 * dot(_e151, _e152)));
            let _e157 = turn;
            let _e158 = dir;
            dir = (_e157 * _e158);
            continue;
        } else {
            break;
        }
        continuing {
            let _e160 = i;
            i = (_e160 + 1i);
        }
    }
    let _e162 = sl;
    let _e163 = sw;
    h = (_e162 / _e163);
    let _e165 = sld;
    let _e166 = h;
    let _e167 = sd;
    let _e171 = sdd;
    let _e172 = sd;
    let _e173 = sd;
    let _e175 = sw;
    g = (((_e165 - (_e167 * _e166)) * 0.08f) / vec2((_e171 - (dot(_e172, _e173) / _e175))));
    let _e180 = g;
    let _e184 = g;
    g = (_e184 / vec2((1f + (1.5f * length(_e180)))));
    let _e187 = g;
    let _e191 = uniforms.refraction;
    let _e193 = relief;
    let _e196 = uniforms.ratio;
    off = ((((-(_e187) * 0.2f) * _e191) * _e193) / vec2<f32>(_e196, 1f));
    let _e199 = (*uv_2);
    let _e200 = off;
    param_3 = (_e199 + _e200);
    let _e202 = mirror((&param_3));
    param_4 = _e202;
    let _e203 = getFromColor((&param_4));
    behind = _e203;
    let _e205 = uniforms.refraction;
    let _e207 = relief;
    fringe = ((0.08f * _e205) * _e207);
    let _e209 = (*uv_2);
    let _e210 = off;
    let _e211 = fringe;
    param_5 = (_e209 + (_e210 * (1f + _e211)));
    let _e215 = mirror((&param_5));
    param_6 = _e215;
    let _e216 = getFromColor((&param_6));
    cr = _e216;
    let _e217 = (*uv_2);
    let _e218 = off;
    let _e219 = fringe;
    param_7 = (_e217 + (_e218 * (1f - _e219)));
    let _e223 = mirror((&param_7));
    param_8 = _e223;
    let _e224 = getFromColor((&param_8));
    cb = _e224;
    let _e226 = behind[0u];
    let _e228 = cr[0u];
    let _e230 = cr[3u];
    behind[0u] = mix(_e226, _e228, _e230);
    let _e234 = behind[2u];
    let _e236 = cb[2u];
    let _e238 = cb[3u];
    behind[2u] = mix(_e234, _e236, _e238);
    let _e241 = g;
    let _e244 = relief;
    let _e245 = ((-(_e241) * 4f) * _e244);
    n = normalize(vec3<f32>(_e245.x, _e245.y, 1f));
    let _e251 = uniforms.progress;
    a = (2f * (_e251 - 0.4f));
    let _e254 = a;
    let _e256 = a;
    let _e258 = a;
    let _e261 = a;
    let _e267 = uniforms.light;
    ld = (mat2x2<f32>(vec2<f32>(cos(_e254), sin(_e256)), vec2<f32>(-(sin(_e258)), cos(_e261))) * _e267);
    let _e269 = ld;
    lt = normalize(vec3<f32>(_e269.x, _e269.y, 0.9f));
    let _e274 = n;
    let _e275 = lt;
    let _e278 = lt[2u];
    diff = (dot(_e274, _e275) - _e278);
    let _e280 = lt;
    let _e282 = n;
    spec = pow(max(dot(reflect(-(_e280), _e282), vec3<f32>(0f, 0f, 1f)), 0f), 40f);
    let _e288 = n[2u];
    rim = (1f - _e288);
    let _e290 = behind;
    let _e293 = uniforms.shine;
    let _e295 = diff;
    let _e300 = uniforms.shine;
    let _e301 = spec;
    let _e303 = relief;
    let _e305 = g;
    let _e310 = diff;
    let _e314 = rim;
    glass = ((_e290.xyz * (1f + ((0.6f * _e293) * _e295))) + vec3((_e300 * (((((0.9f * _e301) * _e303) * min((length(_e305) * 6f), 1f)) + (0.4f * max(_e310, 0f))) + (0.4f * _e314)))));
    let _e320 = (*uv_2);
    param_9 = _e320;
    let _e321 = getToColor((&param_9));
    to = _e321;
    let _e322 = h;
    let _e323 = to;
    param_10 = _e323;
    let _e324 = gl_luma((&param_10));
    lag = (0.7f * (1f - clamp(mix(_e322, _e324, 0.3f), 0f, 1f)));
    let _e329 = lag;
    let _e330 = lag;
    let _e332 = melt;
    fill = smoothstep(_e329, (_e330 + 0.3f), _e332);
    let _e334 = glass;
    let _e335 = to;
    let _e337 = fill;
    let _e342 = clamp(mix(_e334, _e335.xyz, vec3(_e337)), vec3(0f), vec3(1f));
    let _e344 = behind[3u];
    let _e346 = to[3u];
    let _e347 = fill;
    return vec4<f32>(_e342.x, _e342.y, _e342.z, mix(_e344, _e346, _e347));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.refraction = params.refraction;
    uniforms.shine = params.shine;
    uniforms.light = vec2<f32>(params.light_x, params.light_y);
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
