// Adapted from gl-transitions@3.7.0 (Undercover)
struct Params {
    size: f32,
    bounce: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    size: f32,
    bounce: f32,
}

var<private> uniforms: GlUniforms;


fn getToColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn inside(q: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e71 = (*q);
    let _e73 = uniforms.ratio;
    let _e77 = ((_e71 / vec2<f32>(_e73, 1f)) + vec2(0.5f));
    let _e78 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e77 - (floor((_e77 / _e78)) * _e78)))));
}

fn pm(c: ptr<function, vec4<f32>>) -> vec4<f32> {
    let _e71 = (*c);
    let _e74 = (*c)[3u];
    let _e75 = (_e71.xyz * _e74);
    let _e77 = (*c)[3u];
    return vec4<f32>(_e75.x, _e75.y, _e75.z, _e77);
}

fn getFromColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn hop(a: ptr<function, f32>, b: ptr<function, f32>) -> f32 {
    var t: f32;

    let _e74 = uniforms.progress;
    let _e75 = (*a);
    let _e77 = (*b);
    let _e78 = (*a);
    t = clamp(((_e74 - _e75) / (_e77 - _e78)), 0f, 1f);
    let _e82 = t;
    let _e83 = t;
    let _e85 = t;
    return ((_e82 * _e83) * (3f - (2f * _e85)));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var asp: vec2<f32>;
    var m: f32;
    var h1_: f32;
    var param: f32;
    var param_1: f32;
    var h2_: f32;
    var param_2: f32;
    var param_3: f32;
    var h3_: f32;
    var param_4: f32;
    var param_5: f32;
    var s: f32;
    var c_1: vec2<f32>;
    var down: f32;
    var param_6: f32;
    var param_7: f32;
    var param_8: f32;
    var param_9: f32;
    var param_10: f32;
    var param_11: f32;
    var param_12: f32;
    var param_13: f32;
    var param_14: f32;
    var param_15: f32;
    var param_16: f32;
    var param_17: f32;
    var grow: f32;
    var param_18: f32;
    var param_19: f32;
    var r: f32;
    var param_20: f32;
    var param_21: f32;
    var d: vec2<f32>;
    var a_1: vec4<f32>;
    var param_22: vec2<f32>;
    var w: vec2<f32>;
    var rho: f32;
    var param_23: vec4<f32>;
    var k: vec2<f32>;
    var F: vec4<f32>;
    var T: vec4<f32>;
    var total: f32;
    var sq: f32;
    var z: vec2<f32>;
    var i: i32;
    var g: vec2<f32>;
    var q_1: f32;
    var t_1: vec4<f32>;
    var param_24: vec2<f32>;
    var param_25: vec2<f32>;
    var param_26: vec4<f32>;
    var param_27: vec2<f32>;
    var param_28: vec2<f32>;
    var param_29: vec4<f32>;
    var b_1: vec4<f32>;
    var param_30: vec2<f32>;
    var param_31: vec2<f32>;
    var param_32: vec4<f32>;
    var spread: f32;
    var e: vec4<f32>;
    var subject: f32;
    var worn: f32;
    var param_33: f32;
    var param_34: f32;
    var param_35: f32;
    var param_36: f32;
    var col: vec4<f32>;
    var local: vec4<f32>;

    let _e140 = uniforms.ratio;
    asp = vec2<f32>(_e140, 1f);
    let _e143 = uniforms.ratio;
    m = min(_e143, 1f);
    param = 0.14f;
    param_1 = 0.23f;
    let _e145 = hop((&param), (&param_1));
    h1_ = _e145;
    param_2 = 0.31f;
    param_3 = 0.4f;
    let _e146 = hop((&param_2), (&param_3));
    h2_ = _e146;
    param_4 = 0.48f;
    param_5 = 0.64f;
    let _e147 = hop((&param_4), (&param_5));
    h3_ = _e147;
    let _e149 = uniforms.size;
    let _e151 = uniforms.size;
    let _e154 = h1_;
    let _e156 = h2_;
    let _e159 = h3_;
    s = (_e149 * exp2((-(log2(_e151)) * (((0.12f * _e154) + (0.24f * _e156)) + (0.64f * _e159)))));
    let _e165 = asp;
    c_1 = (vec2<f32>(0.25f, -0.08f) * _e165);
    let _e167 = c_1;
    let _e168 = asp;
    let _e170 = h1_;
    c_1 = mix(_e167, (vec2<f32>(-0.23f, -0.1f) * _e168), vec2(_e170));
    let _e173 = c_1;
    let _e174 = asp;
    let _e176 = h2_;
    let _e179 = h3_;
    c_1 = (mix(_e173, (vec2<f32>(0.12f, -0.04f) * _e174), vec2(_e176)) * (1f - _e179));
    param_6 = 0.1f;
    param_7 = 0.13f;
    let _e182 = hop((&param_6), (&param_7));
    param_8 = 0.13f;
    param_9 = 0.15f;
    let _e183 = hop((&param_8), (&param_9));
    param_10 = 0.26f;
    param_11 = 0.29f;
    let _e186 = hop((&param_10), (&param_11));
    param_12 = 0.29f;
    param_13 = 0.32f;
    let _e187 = hop((&param_12), (&param_13));
    param_14 = 0.42f;
    param_15 = 0.46f;
    let _e191 = hop((&param_14), (&param_15));
    param_16 = 0.46f;
    param_17 = 0.5f;
    let _e193 = hop((&param_16), (&param_17));
    down = (((_e182 * (1f - _e183)) + (_e186 * (1f - _e187))) + ((1.5f * _e191) * (1f - _e193)));
    let _e198 = uniforms.bounce;
    let _e199 = m;
    let _e201 = h1_;
    let _e203 = h1_;
    let _e206 = h2_;
    let _e208 = h2_;
    let _e212 = h3_;
    let _e214 = h3_;
    let _e218 = s;
    let _e220 = down;
    let _e225 = c_1[1u];
    c_1[1u] = (_e225 + ((_e198 * _e199) * (((((0.6f * _e201) * (1f - _e203)) + ((0.7f * _e206) * (1f - _e208))) + ((0.35f * _e212) * (1f - _e214))) - ((0.06f * _e218) * _e220))));
    param_18 = 0.52f;
    param_19 = 0.68f;
    let _e228 = hop((&param_18), (&param_19));
    grow = _e228;
    let _e229 = s;
    let _e230 = m;
    param_20 = 0f;
    param_21 = 0.09f;
    let _e232 = hop((&param_20), (&param_21));
    let _e234 = asp;
    let _e237 = m;
    let _e240 = grow;
    r = (_e229 * (((0.48f * _e230) * _e232) + (((0.53f * length(_e234)) - (0.48f * _e237)) * _e240)));
    let _e244 = (*uv_2);
    let _e247 = asp;
    let _e249 = c_1;
    d = (((_e244 - vec2(0.5f)) * _e247) - _e249);
    let _e251 = (*uv_2);
    param_22 = _e251;
    let _e252 = getFromColor((&param_22));
    a_1 = _e252;
    let _e253 = d;
    let _e254 = r;
    w = (_e253 / vec2(max(_e254, 0.0001f)));
    let _e258 = w;
    rho = length(_e258);
    let _e260 = rho;
    if (_e260 >= 1f) {
        let _e262 = a_1;
        return _e262;
    }
    let _e263 = a_1;
    param_23 = _e263;
    let _e264 = pm((&param_23));
    a_1 = _e264;
    let _e265 = down;
    let _e270 = s;
    k = (vec2<f32>(1f, (1f / (1f - (0.16f * _e265)))) / vec2(_e270));
    F = vec4<f32>(0f, 0f, 0f, 0f);
    T = vec4<f32>(0f, 0f, 0f, 0f);
    total = 0f;
    sq = 0f;
    z = vec2<f32>(1f, 0f);
    i = 0i;
    loop {
        let _e273 = i;
        if (_e273 < 14i) {
            let _e275 = z;
            let _e276 = w;
            g = (_e275 - _e276);
            let _e278 = g;
            let _e279 = g;
            q_1 = (1f / (dot(_e278, _e279) + 0.02f));
            let _e283 = r;
            let _e284 = z;
            let _e286 = k;
            param_24 = ((_e284 * _e283) * _e286);
            let _e288 = inside((&param_24));
            param_25 = _e288;
            let _e289 = getToColor((&param_25));
            param_26 = _e289;
            let _e290 = pm((&param_26));
            t_1 = _e290;
            let _e291 = q_1;
            let _e292 = c_1;
            let _e293 = r;
            let _e294 = z;
            param_27 = (_e292 + (_e294 * _e293));
            let _e297 = inside((&param_27));
            param_28 = _e297;
            let _e298 = getFromColor((&param_28));
            param_29 = _e298;
            let _e299 = pm((&param_29));
            let _e301 = F;
            F = (_e301 + (_e299 * _e291));
            let _e303 = q_1;
            let _e304 = t_1;
            let _e306 = T;
            T = (_e306 + (_e304 * _e303));
            let _e308 = q_1;
            let _e309 = t_1;
            let _e310 = t_1;
            let _e313 = sq;
            sq = (_e313 + (_e308 * dot(_e309, _e310)));
            let _e315 = q_1;
            let _e316 = total;
            total = (_e316 + _e315);
            let _e319 = z[0u];
            let _e322 = z[1u];
            let _e326 = z[0u];
            let _e329 = z[1u];
            z = vec2<f32>(((_e319 * 0.9009689f) - (_e322 * 0.4338837f)), ((_e326 * 0.4338837f) + (_e329 * 0.9009689f)));
            continue;
        } else {
            break;
        }
        continuing {
            let _e333 = i;
            i = (_e333 + 1i);
        }
    }
    let _e335 = total;
    let _e336 = F;
    F = (_e336 / vec4(_e335));
    let _e339 = total;
    let _e340 = T;
    T = (_e340 / vec4(_e339));
    let _e343 = d;
    let _e344 = k;
    param_30 = (_e343 * _e344);
    let _e346 = inside((&param_30));
    param_31 = _e346;
    let _e347 = getToColor((&param_31));
    param_32 = _e347;
    let _e348 = pm((&param_32));
    b_1 = _e348;
    let _e349 = sq;
    let _e350 = total;
    let _e352 = T;
    let _e353 = T;
    spread = max(((_e349 / _e350) - dot(_e352, _e353)), 0f);
    let _e357 = b_1;
    let _e358 = T;
    e = (_e357 - _e358);
    let _e360 = e;
    let _e361 = e;
    let _e363 = spread;
    subject = smoothstep(0.3f, 1.1f, (dot(_e360, _e361) / (0.012f + (0.7f * _e363))));
    let _e368 = subject;
    let _e369 = spread;
    subject = mix(_e368, 1f, smoothstep(0.04f, 0.11f, _e369));
    let _e372 = subject;
    let _e373 = grow;
    let _e376 = grow;
    let _e378 = rho;
    subject = (mix(_e372, 1f, smoothstep(0.15f, 0.9f, _e373)) * (1f - smoothstep(mix(0.8f, 0.95f, _e376), 1f, _e378)));
    let _e382 = rho;
    param_33 = 0.6f;
    param_34 = 1f;
    let _e384 = hop((&param_33), (&param_34));
    param_35 = 0.75f;
    param_36 = 1f;
    let _e388 = hop((&param_35), (&param_36));
    worn = (smoothstep(0f, 0.7f, ((_e382 + 0.7f) - (1.7f * _e384))) * (1f - _e388));
    let _e391 = a_1;
    let _e392 = b_1;
    let _e393 = F;
    let _e394 = T;
    let _e396 = worn;
    let _e399 = subject;
    col = clamp(mix(_e391, (_e392 + ((_e393 - _e394) * _e396)), vec4(_e399)), vec4(0f), vec4(1f));
    let _e406 = col[3u];
    if (_e406 > 0f) {
        let _e408 = col;
        let _e411 = col[3u];
        let _e415 = min((_e408.xyz / vec3(_e411)), vec3(1f));
        let _e417 = col[3u];
        local = vec4<f32>(_e415.x, _e415.y, _e415.z, _e417);
    } else {
        local = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e422 = local;
    return _e422;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.size = params.size;
    uniforms.bounce = params.bounce;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
