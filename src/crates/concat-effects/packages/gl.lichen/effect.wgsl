// Adapted from gl-transitions@3.7.0 (Lichen)
struct Params {
    colonies: f32,
    lichen_color: vec4<f32>,
    accent_color: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    colonies: f32,
    lichenColor: vec4<f32>,
    accentColor: vec4<f32>,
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
    var p3_: vec3<f32>;

    let _e85 = (*p);
    p3_ = fract((_e85.xyx * 0.1031f));
    let _e89 = p3_;
    let _e90 = p3_;
    let _e95 = p3_;
    p3_ = (_e95 + vec3(dot(_e89, (_e90.yzx + vec3(33.33f)))));
    let _e99 = p3_[0u];
    let _e101 = p3_[1u];
    let _e104 = p3_[2u];
    return fract(((_e99 + _e101) * _e104));
}

fn noise(p_1: ptr<function, vec2<f32>>) -> f32 {
    var i: vec2<f32>;
    var f: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;

    let _e90 = (*p_1);
    i = floor(_e90);
    let _e92 = (*p_1);
    let _e93 = i;
    f = (_e92 - _e93);
    let _e95 = f;
    let _e96 = f;
    let _e98 = f;
    f = ((_e95 * _e96) * (vec2(3f) - (_e98 * 2f)));
    let _e103 = i;
    param = _e103;
    let _e104 = gl_hash((&param));
    let _e105 = i;
    param_1 = (_e105 + vec2<f32>(1f, 0f));
    let _e107 = gl_hash((&param_1));
    let _e109 = f[0u];
    let _e111 = i;
    param_2 = (_e111 + vec2<f32>(0f, 1f));
    let _e113 = gl_hash((&param_2));
    let _e114 = i;
    param_3 = (_e114 + vec2<f32>(1f, 1f));
    let _e116 = gl_hash((&param_3));
    let _e118 = f[0u];
    let _e121 = f[1u];
    return mix(mix(_e104, _e107, _e109), mix(_e113, _e116, _e118), _e121);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var g: vec2<f32>;
    var c: vec2<f32>;
    var A: f32;
    var R: f32;
    var cid: f32;
    var dirw: vec2<f32>;
    var j: i32;
    var i_1: i32;
    var id: vec2<f32>;
    var d: vec2<f32>;
    var param_4: vec2<f32>;
    var param_5: vec2<f32>;
    var r: f32;
    var dir: vec2<f32>;
    var lobes: f32;
    var param_6: vec2<f32>;
    var param_7: vec2<f32>;
    var rr: f32;
    var a: f32;
    var param_8: vec2<f32>;
    var param_9: vec2<f32>;
    var late: f32;
    var crust: f32;
    var param_10: vec2<f32>;
    var age: f32;
    var from_: vec4<f32>;
    var param_11: vec2<f32>;
    var to: vec4<f32>;
    var param_12: vec2<f32>;
    var lag: f32;
    var k: f32;
    var orange: f32;
    var base: vec4<f32>;
    var streak: f32;
    var param_13: vec2<f32>;
    var crevice: f32;
    var tex: f32;
    var thallus: vec3<f32>;
    var margin: f32;
    var ac: vec2<f32>;
    var ai: vec2<f32>;
    var cd: f32;
    var param_14: vec2<f32>;
    var param_15: vec2<f32>;
    var cupR: f32;
    var param_16: vec2<f32>;
    var cup: f32;
    var param_17: vec2<f32>;
    var f_1: f32;
    var param_18: vec2<f32>;
    var flake: f32;
    var under: vec3<f32>;
    var col: vec3<f32>;
    var lichen: f32;
    var shadow: f32;

    let _e139 = (*uv_2);
    let _e141 = uniforms.ratio;
    let _e145 = uniforms.colonies;
    g = ((_e139 * vec2<f32>(_e141, 1f)) * _e145);
    let _e147 = g;
    c = floor(_e147);
    A = 9f;
    R = 0f;
    cid = 0f;
    dirw = vec2<f32>(1f, 0f);
    j = -1i;
    loop {
        let _e149 = j;
        if (_e149 <= 1i) {
            i_1 = -1i;
            loop {
                let _e151 = i_1;
                if (_e151 <= 1i) {
                    let _e153 = c;
                    let _e154 = i_1;
                    let _e156 = j;
                    id = (_e153 + vec2<f32>(f32(_e154), f32(_e156)));
                    let _e160 = g;
                    let _e161 = id;
                    let _e165 = id;
                    param_4 = _e165;
                    let _e166 = gl_hash((&param_4));
                    let _e167 = id;
                    param_5 = (_e167 + vec2(17.3f));
                    let _e170 = gl_hash((&param_5));
                    d = (((_e160 - _e161) - vec2(0.2f)) - (vec2<f32>(_e166, _e170) * 0.6f));
                    let _e174 = d;
                    r = length(_e174);
                    let _e176 = d;
                    let _e177 = r;
                    dir = (_e176 / vec2(max(_e177, 0.0001f)));
                    let _e181 = dir;
                    let _e183 = id;
                    param_6 = ((_e181 * 2.5f) + (_e183 * 3.1f));
                    let _e186 = noise((&param_6));
                    let _e188 = dir;
                    let _e190 = id;
                    param_7 = ((_e188 * 6f) + (_e190 * 5.7f));
                    let _e193 = noise((&param_7));
                    lobes = ((0.65f * _e186) + (0.35f * _e193));
                    let _e196 = r;
                    let _e197 = lobes;
                    rr = (_e196 / (0.7f + (0.6f * _e197)));
                    let _e201 = id;
                    param_8 = (_e201 + vec2(5.1f));
                    let _e204 = gl_hash((&param_8));
                    let _e206 = rr;
                    a = ((0.3f * _e204) + _e206);
                    let _e208 = a;
                    let _e209 = A;
                    if (_e208 < _e209) {
                        let _e211 = a;
                        A = _e211;
                        let _e212 = rr;
                        R = _e212;
                        let _e213 = id;
                        param_9 = ((_e213.yx * 1.37f) + vec2(9.7f));
                        let _e218 = gl_hash((&param_9));
                        cid = _e218;
                        let _e219 = dir;
                        dirw = _e219;
                    }
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e220 = i_1;
                    i_1 = (_e220 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e222 = j;
            j = (_e222 + 1i);
        }
    }
    let _e224 = A;
    let _e225 = A;
    A = (_e225 * _e224);
    let _e227 = A;
    late = max((_e227 - 0.45f), 0f);
    let _e230 = A;
    let _e232 = late;
    let _e233 = late;
    A = (min(_e230, 0.45f) + (_e232 / (1f + (8f * _e233))));
    let _e238 = g;
    param_10 = (_e238 * 22f);
    let _e240 = noise((&param_10));
    crust = _e240;
    let _e241 = A;
    let _e243 = crust;
    A = min(((0.03f + _e241) + (0.03f * (_e243 - 0.5f))), 0.61f);
    let _e249 = uniforms.progress;
    let _e251 = uniforms.progress;
    let _e257 = A;
    age = ((0.685f * (_e249 + (0.035f * sin((6.2831855f * _e251))))) - _e257);
    let _e259 = (*uv_2);
    param_11 = _e259;
    let _e260 = getFromColor((&param_11));
    from_ = _e260;
    let _e261 = (*uv_2);
    param_12 = _e261;
    let _e262 = getToColor((&param_12));
    to = _e262;
    let _e263 = A;
    lag = (0.26f * (1f - ((0.75f * _e263) / 0.61f)));
    let _e268 = age;
    let _e269 = lag;
    k = (_e268 / _e269);
    let _e271 = cid;
    orange = step(0.68f, _e271);
    let _e274 = uniforms.lichenColor;
    let _e276 = uniforms.accentColor;
    let _e277 = orange;
    base = mix(_e274, _e276, vec4(_e277));
    let _e280 = dirw;
    let _e282 = R;
    let _e284 = cid;
    param_13 = ((_e280 * 16f) + vec2<f32>((_e282 * 2.5f), (_e284 * 40f)));
    let _e288 = noise((&param_13));
    streak = _e288;
    let _e289 = streak;
    crevice = (1f - smoothstep(0.03f, 0.12f, abs((_e289 - 0.5f))));
    let _e294 = streak;
    let _e297 = crust;
    let _e300 = crevice;
    tex = (((0.8f + (0.28f * _e294)) + (0.12f * _e297)) * (1f - (0.18f * _e300)));
    let _e304 = base;
    let _e306 = from_;
    let _e312 = tex;
    thallus = ((_e304.xyz * (0.62f + (0.45f * dot(_e306.xyz, vec3<f32>(0.3f, 0.55f, 0.15f))))) * _e312);
    let _e314 = age;
    margin = (1f - smoothstep(0.01f, 0.045f, _e314));
    let _e317 = thallus;
    let _e318 = base;
    let _e323 = crust;
    let _e327 = margin;
    thallus = mix(_e317, (min((_e318.xyz * 1.3f), vec3(1f)) * (0.85f + (0.2f * _e323))), vec3((0.6f * _e327)));
    let _e331 = g;
    ac = (_e331 * 9f);
    let _e333 = ac;
    ai = floor(_e333);
    let _e335 = ac;
    let _e336 = ai;
    let _e340 = ai;
    param_14 = (_e340 + vec2(3.3f));
    let _e343 = gl_hash((&param_14));
    let _e344 = ai;
    param_15 = (_e344 + vec2(8.1f));
    let _e347 = gl_hash((&param_15));
    cd = length((((_e335 - _e336) - vec2(0.25f)) - (vec2<f32>(_e343, _e347) * 0.5f)));
    let _e352 = ai;
    param_16 = (_e352 + vec2(1.7f));
    let _e355 = gl_hash((&param_16));
    cupR = (0.1f + (0.1f * _e355));
    let _e358 = cupR;
    let _e360 = cupR;
    let _e361 = cd;
    let _e364 = ai;
    param_17 = _e364;
    let _e365 = gl_hash((&param_17));
    let _e368 = age;
    cup = (((1f - smoothstep((_e358 - 0.04f), _e360, _e361)) * step(_e365, 0.3f)) * smoothstep(0.03f, 0.06f, _e368));
    let _e371 = thallus;
    let _e373 = uniforms.accentColor;
    let _e376 = uniforms.accentColor;
    let _e379 = uniforms.accentColor;
    let _e382 = orange;
    let _e385 = cupR;
    let _e387 = cupR;
    let _e389 = cd;
    let _e393 = cup;
    thallus = mix(_e371, (mix(_e373.xyz, (_e376.xyz * _e379.xyz), vec3(_e382)) * mix(0.65f, 1.1f, smoothstep((_e385 - 0.08f), (_e387 - 0.03f), _e389))), vec3(_e393));
    let _e396 = k;
    let _e399 = g;
    param_18 = ((_e399 * 10f) + vec2(7f));
    let _e403 = noise((&param_18));
    f_1 = (((1.4f * _e396) - 0.25f) - _e403);
    let _e405 = f_1;
    flake = (1f - smoothstep(-0.08f, 0.08f, _e405));
    let _e408 = to;
    let _e410 = f_1;
    let _e414 = k;
    under = (_e408.xyz * (1f - ((0.22f * (1f - smoothstep(0.08f, 0.3f, _e410))) * (1f - smoothstep(0.7f, 1f, _e414)))));
    let _e420 = under;
    let _e421 = thallus;
    let _e422 = flake;
    col = mix(_e420, _e421, vec3(_e422));
    let _e425 = age;
    lichen = smoothstep(0f, 0.012f, _e425);
    let _e427 = age;
    let _e429 = lichen;
    shadow = (smoothstep(-0.012f, 0f, _e427) * (1f - _e429));
    let _e432 = from_;
    let _e434 = shadow;
    let _e437 = (_e432.xyz * (1f - (0.3f * _e434)));
    let _e439 = from_[3u];
    let _e444 = col;
    let _e446 = to[3u];
    let _e448 = base[3u];
    let _e450 = from_[3u];
    let _e452 = to[3u];
    let _e455 = flake;
    let _e461 = lichen;
    return mix(vec4<f32>(_e437.x, _e437.y, _e437.z, _e439), vec4<f32>(_e444.x, _e444.y, _e444.z, mix(_e446, (_e448 * max(_e450, _e452)), _e455)), vec4(_e461));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.colonies = params.colonies;
    uniforms.lichenColor = params.lichen_color;
    uniforms.accentColor = params.accent_color;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
