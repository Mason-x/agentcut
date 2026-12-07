// Adapted from gl-transitions@3.7.0 (JacquardWeave)
struct Params {
    threads: f32,
    sheen: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    threads: f32,
    sheen: f32,
}

var<private> uniforms: GlUniforms;


fn getToColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn pm(c: ptr<function, vec4<f32>>) -> vec4<f32> {
    let _e63 = (*c);
    let _e66 = (*c)[3u];
    let _e67 = (_e63.xyz * _e66);
    let _e69 = (*c)[3u];
    return vec4<f32>(_e67.x, _e67.y, _e67.z, _e69);
}

fn getFromColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn gl_hash(p: ptr<function, vec2<f32>>) -> f32 {
    var q: vec3<f32>;

    let _e64 = (*p);
    q = fract((_e64.xyx * 0.1031f));
    let _e68 = q;
    let _e69 = q;
    let _e74 = q;
    q = (_e74 + vec3(dot(_e68, (_e69.yzx + vec3(33.33f)))));
    let _e78 = q[0u];
    let _e80 = q[1u];
    let _e83 = q[2u];
    return fract(((_e78 + _e80) * _e83));
}

fn noise(p_1: ptr<function, vec2<f32>>) -> f32 {
    var i: vec2<f32>;
    var f: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;

    let _e69 = (*p_1);
    i = floor(_e69);
    let _e71 = (*p_1);
    let _e72 = i;
    f = (_e71 - _e72);
    let _e74 = f;
    let _e75 = f;
    let _e77 = f;
    f = ((_e74 * _e75) * (vec2(3f) - (_e77 * 2f)));
    let _e82 = i;
    param = _e82;
    let _e83 = gl_hash((&param));
    let _e84 = i;
    param_1 = (_e84 + vec2<f32>(1f, 0f));
    let _e86 = gl_hash((&param_1));
    let _e88 = f[0u];
    let _e90 = i;
    param_2 = (_e90 + vec2<f32>(0f, 1f));
    let _e92 = gl_hash((&param_2));
    let _e93 = i;
    param_3 = (_e93 + vec2(1f));
    let _e96 = gl_hash((&param_3));
    let _e98 = f[0u];
    let _e101 = f[1u];
    return mix(mix(_e83, _e86, _e88), mix(_e92, _e96, _e98), _e101);
}

fn over(c_1: ptr<function, vec2<f32>>, flip: ptr<function, f32>) -> f32 {
    var satin: f32;
    var when: f32;
    var param_4: vec2<f32>;

    let _e68 = (*c_1)[0u];
    let _e71 = (*c_1)[1u];
    let _e72 = ((_e68 * 2f) + _e71);
    satin = ((_e72 - (floor((_e72 / 5f)) * 5f)) / 4f);
    let _e78 = satin;
    let _e80 = (*c_1);
    param_4 = ((_e80 / vec2(9f)) + vec2(50f));
    let _e85 = noise((&param_4));
    when = ((0.6f * _e78) + (0.4f * _e85));
    let _e88 = when;
    let _e90 = when;
    let _e92 = (*flip);
    return (1f - (2f * smoothstep((_e88 - 0.09f), (_e90 + 0.09f), _e92)));
}

fn cloth(v: ptr<function, vec2<f32>>, grid: ptr<function, vec2<f32>>, flip_1: ptr<function, f32>, relief: ptr<function, f32>) -> vec4<f32> {
    var g: vec2<f32>;
    var c_2: vec2<f32>;
    var l: vec2<f32>;
    var s: vec2<f32>;
    var o: f32;
    var param_5: vec2<f32>;
    var param_6: f32;
    var oy: f32;
    var param_7: vec2<f32>;
    var param_8: f32;
    var ox: f32;
    var param_9: vec2<f32>;
    var param_10: f32;
    var ky: f32;
    var kx: f32;
    var ra: f32;
    var rb: f32;
    var za: f32;
    var zb: f32;
    var top: f32;
    var na: vec3<f32>;
    var nb: vec3<f32>;
    var n: vec3<f32>;
    var mid: vec2<f32>;
    var a: vec4<f32>;
    var param_11: vec2<f32>;
    var param_12: vec4<f32>;
    var b: vec4<f32>;
    var param_13: vec2<f32>;
    var param_14: vec4<f32>;
    var twist: f32;
    var col: vec4<f32>;
    var lamp: vec3<f32>;
    var lit: f32;
    var spec: f32;
    var shaded: vec3<f32>;
    var plain: vec4<f32>;
    var tex: f32;

    let _e104 = (*v);
    let _e107 = (*grid);
    g = ((_e104 - vec2(0.5f)) * _e107);
    let _e109 = g;
    c_2 = floor(_e109);
    let _e111 = g;
    let _e112 = c_2;
    l = ((_e111 - _e112) - vec2(0.5f));
    let _e117 = l[0u];
    let _e121 = l[1u];
    s = vec2<f32>(select(1f, -1f, (_e117 < 0f)), select(1f, -1f, (_e121 < 0f)));
    let _e125 = c_2;
    param_5 = _e125;
    let _e126 = (*flip_1);
    param_6 = _e126;
    let _e127 = over((&param_5), (&param_6));
    o = _e127;
    let _e128 = c_2;
    let _e130 = s[1u];
    param_7 = (_e128 + vec2<f32>(0f, _e130));
    let _e133 = (*flip_1);
    param_8 = _e133;
    let _e134 = over((&param_7), (&param_8));
    oy = _e134;
    let _e135 = c_2;
    let _e137 = s[0u];
    param_9 = (_e135 + vec2<f32>(_e137, 0f));
    let _e140 = (*flip_1);
    param_10 = _e140;
    let _e141 = over((&param_9), (&param_10));
    ox = _e141;
    let _e143 = l[1u];
    ky = smoothstep(0.1f, 0.9f, abs(_e143));
    let _e147 = l[0u];
    kx = smoothstep(0.1f, 0.9f, abs(_e147));
    let _e151 = l[0u];
    let _e153 = l[0u];
    ra = sqrt(max((1f - ((_e151 * _e153) * 4.2f)), 0f));
    let _e160 = l[1u];
    let _e162 = l[1u];
    rb = sqrt(max((1f - ((_e160 * _e162) * 4.2f)), 0f));
    let _e168 = o;
    let _e169 = oy;
    let _e170 = ky;
    let _e172 = ra;
    za = (mix(_e168, _e169, _e170) + (_e172 * 0.9f));
    let _e175 = o;
    let _e176 = ox;
    let _e177 = kx;
    let _e180 = rb;
    zb = (-(mix(_e175, _e176, _e177)) + (_e180 * 0.9f));
    let _e183 = za;
    let _e184 = zb;
    top = smoothstep(-0.15f, 0.15f, (_e183 - _e184));
    let _e188 = l[0u];
    let _e190 = oy;
    let _e191 = o;
    let _e195 = s[1u];
    let _e198 = ra;
    na = normalize(vec3<f32>((_e188 * 2f), ((-((_e190 - _e191)) * _e195) * 0.5f), (0.35f + _e198)));
    let _e202 = ox;
    let _e203 = o;
    let _e206 = s[0u];
    let _e210 = l[1u];
    let _e212 = rb;
    nb = normalize(vec3<f32>((((_e202 - _e203) * _e206) * 0.5f), (_e210 * 2f), (0.35f + _e212)));
    let _e216 = nb;
    let _e217 = na;
    let _e218 = top;
    n = normalize(mix(_e216, _e217, vec3(_e218)));
    let _e222 = c_2;
    let _e225 = (*grid);
    mid = (((_e222 + vec2(0.5f)) / _e225) + vec2(0.5f));
    let _e230 = (*v)[0u];
    let _e232 = mid[0u];
    let _e233 = (*relief);
    let _e237 = (*v)[1u];
    param_11 = vec2<f32>(mix(_e230, _e232, (0.85f * _e233)), _e237);
    let _e239 = getFromColor((&param_11));
    param_12 = _e239;
    let _e240 = pm((&param_12));
    a = _e240;
    let _e242 = (*v)[0u];
    let _e244 = (*v)[1u];
    let _e246 = mid[1u];
    let _e247 = (*relief);
    param_13 = vec2<f32>(_e242, mix(_e244, _e246, (0.85f * _e247)));
    let _e251 = getToColor((&param_13));
    param_14 = _e251;
    let _e252 = pm((&param_14));
    b = _e252;
    let _e254 = l[0u];
    let _e256 = c_2[0u];
    let _e259 = l[1u];
    let _e265 = l[1u];
    let _e267 = c_2[1u];
    let _e270 = l[0u];
    let _e275 = top;
    twist = mix(sin((((_e254 + _e256) + (_e259 * 1.6f)) * 12.566f)), sin((((_e265 + _e267) + (_e270 * 1.6f)) * 12.566f)), _e275);
    let _e277 = b;
    let _e278 = a;
    let _e279 = top;
    col = mix(_e277, _e278, vec4(_e279));
    lamp = vec3<f32>(-0.37139067f, 0.557086f, 0.74278134f);
    let _e282 = n;
    let _e283 = lamp;
    lit = (0.55f + (0.6f * max(dot(_e282, _e283), 0f)));
    let _e288 = za;
    let _e289 = zb;
    let _e294 = lit;
    lit = (_e294 * clamp(((max(_e288, _e289) * 0.5f) + 0.6f), 0.5f, 1.05f));
    let _e296 = za;
    let _e297 = zb;
    let _e304 = lit;
    lit = (_e304 * (1f - (0.28f * (1f - smoothstep(0f, 0.6f, abs((_e296 - _e297)))))));
    let _e306 = n;
    let _e308 = lamp;
    spec = pow(max(dot(reflect(vec3<f32>(0f, 0f, -1f), _e306), _e308), 0f), 8f);
    let _e312 = col;
    let _e314 = lit;
    let _e316 = twist;
    let _e322 = uniforms.sheen;
    let _e324 = spec;
    let _e327 = col[3u];
    let _e329 = col;
    shaded = ((((_e312.xyz * _e314) * (1f + (0.07f * _e316))) * 1.12f) + ((vec3((0.3f * _e327)) + _e329.xyz) * ((_e322 * 0.35f) * _e324)));
    let _e335 = b;
    let _e336 = a;
    let _e337 = o;
    plain = mix(_e335, _e336, vec4((0.5f + (0.5f * _e337))));
    let _e342 = (*relief);
    tex = smoothstep(0f, 1f, _e342);
    let _e344 = plain;
    let _e346 = shaded;
    let _e347 = tex;
    let _e349 = mix(_e344.xyz, _e346, vec3(_e347));
    let _e351 = plain[3u];
    let _e353 = col[3u];
    let _e354 = tex;
    return vec4<f32>(_e349.x, _e349.y, _e349.z, mix(_e351, _e353, _e354));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p_2: f32;
    var relief_1: f32;
    var e: f32;
    var flip_2: f32;
    var asp: vec2<f32>;
    var grid_1: vec2<f32>;
    var sum: vec4<f32>;
    var i_1: i32;
    var j: vec2<f32>;
    var param_15: vec2<f32>;
    var param_16: vec2<f32>;
    var param_17: f32;
    var param_18: f32;
    var local: vec4<f32>;

    let _e78 = uniforms.progress;
    p_2 = _e78;
    let _e79 = p_2;
    let _e81 = p_2;
    relief_1 = (smoothstep(0f, 0.26f, _e79) * (1f - smoothstep(0.74f, 1f, _e81)));
    let _e85 = p_2;
    e = clamp(((_e85 - 0.1f) / 0.8f), 0f, 1f);
    let _e89 = e;
    let _e90 = e;
    let _e91 = e;
    let _e93 = e;
    flip_2 = mix(-0.1f, 1.1f, mix(_e89, ((_e90 * _e91) * (3f - (2f * _e93))), 0.5f));
    let _e100 = uniforms.ratio;
    asp = vec2<f32>(_e100, 1f);
    let _e103 = uniforms.threads;
    let _e104 = asp;
    let _e106 = asp;
    grid_1 = max(floor(((_e104 * _e103) / vec2(length(_e106)))), vec2(2f));
    sum = vec4<f32>(0f, 0f, 0f, 0f);
    i_1 = 0i;
    loop {
        let _e113 = i_1;
        if (_e113 < 4i) {
            let _e115 = i_1;
            let _e116 = f32(_e115);
            let _e121 = i_1;
            j = (vec2<f32>((_e116 - (floor((_e116 / 2f)) * 2f)), floor(((f32(_e121) * 0.5f) + 0.01f))) - vec2(0.5f));
            let _e130 = j[0u];
            let _e133 = j[1u];
            let _e137 = j[0u];
            let _e140 = j[1u];
            let _e145 = relief_1;
            let _e147 = asp;
            j = (((vec2<f32>(((_e130 * 0.8f) - (_e133 * 0.4f)), ((_e137 * 0.4f) + (_e140 * 0.8f))) * 0.0016f) * _e145) / _e147);
            let _e149 = (*uv_2);
            let _e150 = j;
            param_15 = (_e149 + _e150);
            let _e152 = grid_1;
            param_16 = _e152;
            let _e153 = flip_2;
            param_17 = _e153;
            let _e154 = relief_1;
            param_18 = _e154;
            let _e155 = cloth((&param_15), (&param_16), (&param_17), (&param_18));
            let _e157 = sum;
            sum = (_e157 + (_e155 * 0.25f));
            continue;
        } else {
            break;
        }
        continuing {
            let _e159 = i_1;
            i_1 = (_e159 + 1i);
        }
    }
    let _e162 = sum[3u];
    if (_e162 > 0f) {
        let _e164 = sum;
        let _e167 = sum[3u];
        let _e171 = min((_e164.xyz / vec3(_e167)), vec3(1f));
        let _e173 = sum[3u];
        local = vec4<f32>(_e171.x, _e171.y, _e171.z, _e173);
    } else {
        local = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e178 = local;
    return _e178;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.threads = params.threads;
    uniforms.sheen = params.sheen;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
