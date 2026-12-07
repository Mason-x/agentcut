// Adapted from gl-transitions@3.7.0 (Nightfall)
struct Params {
    direction_x: f32,
    direction_y: f32,
    night: f32,
    darkness: f32,
    bow: f32,
    dusk: vec4<f32>,
    dawn: vec4<f32>,
    moon: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    direction: vec2<f32>,
    night: f32,
    darkness: f32,
    bow: f32,
    dusk: vec3<f32>,
    dawn: vec3<f32>,
    moon: vec3<f32>,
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

fn bent(q: ptr<function, vec2<f32>>, dir: ptr<function, vec2<f32>>) -> f32 {
    var y: f32;

    let _e47 = (*q);
    let _e49 = (*dir)[1u];
    let _e52 = (*dir)[0u];
    y = dot(_e47, vec2<f32>(-(_e49), _e52));
    let _e55 = (*q);
    let _e56 = (*dir);
    let _e59 = uniforms.bow;
    let _e60 = y;
    let _e62 = y;
    return (dot(_e55, _e56) - ((_e59 * _e60) * _e62));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var dir_1: vec2<f32>;
    var local: vec2<f32>;
    var a: vec2<f32>;
    var b: vec2<f32>;
    var x: f32;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var e: f32;
    var n: f32;
    var lo: f32;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<f32>;
    var param_5: vec2<f32>;
    var param_6: vec2<f32>;
    var param_7: vec2<f32>;
    var param_8: vec2<f32>;
    var param_9: vec2<f32>;
    var hi: f32;
    var param_10: vec2<f32>;
    var param_11: vec2<f32>;
    var param_12: vec2<f32>;
    var param_13: vec2<f32>;
    var param_14: vec2<f32>;
    var param_15: vec2<f32>;
    var param_16: vec2<f32>;
    var param_17: vec2<f32>;
    var t: f32;
    var d: f32;
    var mid: f32;
    var ahead: f32;
    var c: vec4<f32>;
    var param_18: vec2<f32>;
    var param_19: vec2<f32>;
    var l: f32;
    var into: f32;
    var dark: f32;
    var gi: f32;
    var rim: f32;
    var env: f32;
    var wide: f32;
    var sun: vec3<f32>;
    var lit: vec3<f32>;
    var col: vec3<f32>;

    let _e90 = uniforms.direction;
    if (length(_e90) > 0f) {
        let _e94 = uniforms.direction;
        local = normalize(_e94);
    } else {
        local = vec2<f32>(1f, 0f);
    }
    let _e96 = local;
    dir_1 = _e96;
    let _e98 = uniforms.ratio;
    a = vec2<f32>((0.5f * _e98), 0.5f);
    let _e102 = a[0u];
    let _e104 = a[1u];
    b = vec2<f32>(_e102, -(_e104));
    let _e107 = (*uv_2);
    let _e111 = uniforms.ratio;
    param = ((_e107 - vec2(0.5f)) * vec2<f32>(_e111, 1f));
    let _e114 = dir_1;
    param_1 = _e114;
    let _e115 = bent((&param), (&param_1));
    x = _e115;
    let _e117 = a[0u];
    let _e119 = dir_1[0u];
    let _e123 = a[1u];
    let _e125 = dir_1[1u];
    e = ((_e117 * abs(_e119)) + (_e123 * abs(_e125)));
    let _e130 = uniforms.night;
    n = max(_e130, 0.05f);
    let _e132 = e;
    let _e134 = a;
    param_2 = _e134;
    let _e135 = dir_1;
    param_3 = _e135;
    let _e136 = bent((&param_2), (&param_3));
    let _e137 = a;
    param_4 = -(_e137);
    let _e139 = dir_1;
    param_5 = _e139;
    let _e140 = bent((&param_4), (&param_5));
    let _e142 = b;
    param_6 = _e142;
    let _e143 = dir_1;
    param_7 = _e143;
    let _e144 = bent((&param_6), (&param_7));
    let _e145 = b;
    param_8 = -(_e145);
    let _e147 = dir_1;
    param_9 = _e147;
    let _e148 = bent((&param_8), (&param_9));
    lo = (min(-(_e132), min(min(_e136, _e140), min(_e144, _e148))) - 0.09f);
    let _e153 = e;
    let _e154 = a;
    param_10 = _e154;
    let _e155 = dir_1;
    param_11 = _e155;
    let _e156 = bent((&param_10), (&param_11));
    let _e157 = a;
    param_12 = -(_e157);
    let _e159 = dir_1;
    param_13 = _e159;
    let _e160 = bent((&param_12), (&param_13));
    let _e162 = b;
    param_14 = _e162;
    let _e163 = dir_1;
    param_15 = _e163;
    let _e164 = bent((&param_14), (&param_15));
    let _e165 = b;
    param_16 = -(_e165);
    let _e167 = dir_1;
    param_17 = _e167;
    let _e168 = bent((&param_16), (&param_17));
    hi = (max(_e153, max(max(_e156, _e160), max(_e164, _e168))) + 0.09f);
    let _e174 = uniforms.progress;
    let _e176 = uniforms.progress;
    t = mix(_e174, smoothstep(0f, 1f, _e176), 0.25f);
    let _e179 = lo;
    let _e180 = hi;
    let _e181 = n;
    let _e183 = t;
    d = mix(_e179, (_e180 + _e181), _e183);
    let _e185 = d;
    let _e186 = n;
    mid = (_e185 - (0.5f * _e186));
    let _e189 = mid;
    let _e190 = n;
    let _e193 = mid;
    let _e194 = n;
    let _e197 = x;
    ahead = smoothstep((_e189 - (0.12f * _e190)), (_e193 + (0.12f * _e194)), _e197);
    let _e199 = (*uv_2);
    param_18 = _e199;
    let _e200 = getToColor((&param_18));
    let _e201 = (*uv_2);
    param_19 = _e201;
    let _e202 = getFromColor((&param_19));
    let _e203 = ahead;
    c = mix(_e200, _e202, vec4(_e203));
    let _e206 = c;
    l = dot(_e206.xyz, vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e209 = d;
    let _e210 = x;
    let _e212 = x;
    let _e213 = d;
    let _e215 = n;
    let _e218 = l;
    into = (min((_e209 - _e210), ((_e212 - _e213) + _e215)) - (0.06f * _e218));
    let _e221 = into;
    let _e223 = n;
    let _e225 = into;
    dark = (smoothstep(-0.04f, 0.16f, _e221) * mix(0.75f, 1f, smoothstep(0f, (0.5f * _e223), _e225)));
    let _e229 = into;
    gi = ((_e229 - 0.016f) / 0.096f);
    let _e232 = gi;
    let _e233 = gi;
    rim = max((1f - (_e232 * _e233)), 0f);
    let _e238 = uniforms.progress;
    let _e241 = uniforms.progress;
    env = (smoothstep(0f, 0.2f, _e238) * (1f - smoothstep(0.8f, 1f, _e241)));
    let _e245 = env;
    let _e246 = into;
    let _e253 = dark;
    wide = ((_e245 * exp((-(max(-(_e246), 0f)) / 0.3f))) * (1f - _e253));
    let _e257 = uniforms.dawn;
    let _e259 = uniforms.dusk;
    let _e260 = ahead;
    sun = mix(_e257, _e259, vec3(_e260));
    let _e263 = c;
    let _e265 = l;
    let _e270 = uniforms.moon;
    let _e273 = l;
    let _e275 = l;
    lit = (((mix(_e263.xyz, vec3(_e265), vec3(0.7f)) * _e270) * 1.2f) * (0.12f + ((0.6f * _e273) * _e275)));
    let _e279 = c;
    let _e281 = lit;
    let _e282 = dark;
    let _e284 = uniforms.darkness;
    col = mix(_e279.xyz, _e281, vec3((_e282 * _e284)));
    let _e288 = col;
    let _e289 = col;
    let _e290 = sun;
    let _e293 = rim;
    let _e295 = rim;
    let _e297 = wide;
    col = mix(_e288, ((_e289 * _e290) * 1.25f), vec3(clamp((((0.6f * _e293) * _e295) + (0.35f * _e297)), 0f, 1f)));
    let _e303 = col;
    let _e305 = c[3u];
    return vec4<f32>(_e303.x, _e303.y, _e303.z, _e305);
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.direction = vec2<f32>(params.direction_x, params.direction_y);
    uniforms.night = params.night;
    uniforms.darkness = params.darkness;
    uniforms.bow = params.bow;
    uniforms.dusk = params.dusk.rgb;
    uniforms.dawn = params.dawn.rgb;
    uniforms.moon = params.moon.rgb;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
