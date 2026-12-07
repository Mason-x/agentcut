// Adapted from gl-transitions@3.7.0 (PinchLift)
struct Params {
    center_x: f32,
    center_y: f32,
    pleats: f32,
    depth: f32,
    swing: f32,
    shadow: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    center: vec2<f32>,
    pleats: f32,
    depth: f32,
    swing: f32,
    shadow: f32,
}

var<private> uniforms: GlUniforms;


fn getToColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn pleatPhase(th: ptr<function, f32>) -> f32 {
    let _e66 = uniforms.pleats;
    let _e69 = (*th);
    let _e71 = (*th);
    let _e77 = (*th);
    return (((floor((_e66 + 0.5f)) * _e69) + (0.8f * sin(((3f * _e71) + 1f)))) + (0.5f * sin(((5f * _e77) + 2f))));
}

fn hangAngle(d: ptr<function, vec2<f32>>, sway: ptr<function, f32>) -> f32 {
    var th_1: f32;
    var local: f32;

    let _e69 = (*d)[0u];
    let _e72 = (*d)[1u];
    if ((abs(_e69) + abs(_e72)) > 0f) {
        let _e77 = (*d)[0u];
        let _e79 = (*d)[1u];
        local = atan2(_e77, -(_e79));
    } else {
        local = 0f;
    }
    let _e82 = local;
    th_1 = _e82;
    let _e83 = th_1;
    let _e84 = (*sway);
    let _e86 = ((_e83 - _e84) + 3.1415927f);
    return ((_e86 - (floor((_e86 / 6.2831855f)) * 6.2831855f)) - 3.1415927f);
}

fn getFromColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn fanWidth(t: ptr<function, f32>, r: ptr<function, f32>) -> f32 {
    var a: f32;
    var s: f32;
    var m: f32;

    let _e69 = (*t);
    let _e71 = (*r);
    a = clamp((((_e69 - 0.03f) - (0.1f * _e71)) / 0.45f), 0f, 1f);
    let _e76 = a;
    let _e77 = a;
    let _e79 = a;
    let _e83 = a;
    let _e87 = a;
    let _e89 = a;
    s = (((_e76 * _e77) * (3f - (2f * _e79))) + (((0.15f * sin((3.1415927f * _e83))) * _e87) * _e89));
    let _e92 = (*t);
    m = smoothstep(0.5f, 1f, _e92);
    let _e94 = s;
    let _e96 = m;
    let _e98 = (*r);
    return (mix(1f, 0.3f, _e94) + ((0.12f * _e96) * min(_e98, 1f)));
}

fn cloth(d_1: ptr<function, vec2<f32>>, t_1: ptr<function, f32>, P: ptr<function, vec2<f32>>, sway_1: ptr<function, f32>) -> vec4<f32> {
    var r_1: f32;
    var th_2: f32;
    var param: vec2<f32>;
    var param_1: f32;
    var w: f32;
    var param_2: f32;
    var param_3: f32;
    var th0_: f32;
    var A: f32;
    var k: f32;
    var param_4: f32;
    var th1_: f32;
    var r0_: f32;
    var o: vec2<f32>;

    let _e82 = (*d_1);
    r_1 = length(_e82);
    let _e84 = (*d_1);
    param = _e84;
    let _e85 = (*sway_1);
    param_1 = _e85;
    let _e86 = hangAngle((&param), (&param_1));
    th_2 = _e86;
    let _e87 = (*t_1);
    param_2 = _e87;
    let _e88 = r_1;
    param_3 = _e88;
    let _e89 = fanWidth((&param_2), (&param_3));
    w = _e89;
    let _e90 = th_2;
    let _e91 = w;
    th0_ = (_e90 / _e91);
    let _e93 = w;
    A = clamp(((1f - _e93) / 0.7f), 0f, 1f);
    let _e97 = th0_;
    param_4 = _e97;
    let _e98 = pleatPhase((&param_4));
    k = _e98;
    let _e99 = th0_;
    let _e100 = A;
    let _e102 = k;
    let _e105 = th0_;
    let _e111 = uniforms.pleats;
    th1_ = (_e99 + ((((0.9f * _e100) * sin(_e102)) * smoothstep(0f, 0.3f, (3.1415927f - abs(_e105)))) / floor((_e111 + 0.5f))));
    let _e116 = r_1;
    let _e117 = A;
    let _e119 = k;
    r0_ = (_e116 * (1f + ((0.12f * _e117) * (0.5f - (0.5f * cos(_e119))))));
    let _e126 = (*P);
    let _e127 = r0_;
    let _e128 = th1_;
    let _e130 = th1_;
    o = (_e126 + (vec2<f32>(sin(_e128), -(cos(_e130))) * _e127));
    let _e136 = o;
    let _e137 = A;
    let _e138 = w;
    let _e140 = th_2;
    let _e143 = r_1;
    return vec4<f32>(_e136.x, _e136.y, _e137, (((3.1415927f * _e138) - abs(_e140)) * _e143));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var t_2: f32;
    var asp: vec2<f32>;
    var P_1: vec2<f32>;
    var m_1: f32;
    var C: vec2<f32>;
    var a_1: f32;
    var sway_2: f32;
    var d_2: vec2<f32>;
    var r_2: f32;
    var c: vec4<f32>;
    var param_5: vec2<f32>;
    var param_6: f32;
    var param_7: vec2<f32>;
    var param_8: f32;
    var src: vec2<f32>;
    var bd: vec2<f32>;
    var e: f32;
    var cov: f32;
    var w_1: f32;
    var param_9: f32;
    var param_10: f32;
    var h: f32;
    var x: f32;
    var img: vec4<f32>;
    var param_11: vec2<f32>;
    var th_3: f32;
    var param_12: vec2<f32>;
    var param_13: f32;
    var N: f32;
    var k_1: f32;
    var param_14: f32;
    var amp: f32;
    var A_1: f32;
    var aw: f32;
    var face: f32;
    var valley: f32;
    var shade: f32;
    var bg: vec4<f32>;
    var param_15: vec2<f32>;
    var lift: f32;
    var cs: vec4<f32>;
    var param_16: vec2<f32>;
    var param_17: f32;
    var param_18: vec2<f32>;
    var param_19: f32;
    var ss: vec2<f32>;
    var sb: vec2<f32>;
    var sh: f32;
    var edge: f32;
    var param_20: vec2<f32>;
    var param_21: f32;
    var es: vec2<f32>;
    var param_22: vec2<f32>;
    var param_23: f32;
    var param_24: vec2<f32>;
    var param_25: f32;
    var eb: vec2<f32>;
    var gap: f32;

    let _e124 = uniforms.progress;
    t_2 = _e124;
    let _e126 = uniforms.ratio;
    asp = vec2<f32>(_e126, 1f);
    let _e129 = uniforms.center;
    let _e130 = asp;
    P_1 = (_e129 * _e130);
    let _e132 = t_2;
    m_1 = clamp(((_e132 - 0.52f) / 0.48f), 0f, 1f);
    let _e136 = P_1;
    let _e137 = m_1;
    let _e138 = m_1;
    let _e141 = P_1[1u];
    C = (_e136 - vec2<f32>(0f, ((_e137 * _e138) * (_e141 + 0.25f))));
    let _e146 = t_2;
    a_1 = clamp(((_e146 - 0.1f) / 0.45f), 0f, 1f);
    let _e151 = uniforms.swing;
    let _e152 = a_1;
    let _e156 = a_1;
    let _e159 = a_1;
    let _e162 = m_1;
    sway_2 = (_e151 * (((((0.22f * sin((8.168141f * _e152))) * (1f - _e156)) * _e159) * 3f) - (0.08f * _e162)));
    let _e166 = (*uv_2);
    let _e167 = asp;
    let _e169 = C;
    d_2 = ((_e166 * _e167) - _e169);
    let _e171 = d_2;
    r_2 = length(_e171);
    let _e173 = d_2;
    param_5 = _e173;
    let _e174 = t_2;
    param_6 = _e174;
    let _e175 = P_1;
    param_7 = _e175;
    let _e176 = sway_2;
    param_8 = _e176;
    let _e177 = cloth((&param_5), (&param_6), (&param_7), (&param_8));
    c = _e177;
    let _e178 = c;
    let _e180 = asp;
    src = (_e178.xy / _e180);
    let _e182 = src;
    let _e183 = src;
    let _e187 = asp;
    bd = (min(_e182, (vec2(1f) - _e183)) * _e187);
    let _e190 = c[2u];
    let _e194 = t_2;
    e = (((0.002f * (1f + (2f * _e190))) * min(1f, (30f * _e194))) + 0.00001f);
    let _e200 = bd[0u];
    let _e202 = bd[1u];
    let _e204 = e;
    cov = clamp(((min(_e200, _e202) / _e204) + 0.5f), 0f, 1f);
    let _e208 = t_2;
    param_9 = _e208;
    let _e209 = r_2;
    param_10 = _e209;
    let _e210 = fanWidth((&param_9), (&param_10));
    w_1 = _e210;
    let _e211 = w_1;
    let _e214 = r_2;
    h = ((3.1415927f * (1f - _e211)) * _e214);
    let _e217 = c[3u];
    let _e218 = h;
    x = (_e217 + _e218);
    let _e220 = x;
    let _e221 = e;
    let _e224 = h;
    let _e226 = x;
    let _e227 = e;
    let _e230 = h;
    let _e234 = e;
    let _e238 = cov;
    cov = (_e238 * (1f - clamp(((min((_e220 + (0.5f * _e221)), _e224) - max((_e226 - (0.5f * _e227)), -(_e230))) / _e234), 0f, 1f)));
    img = vec4<f32>(0f, 0f, 0f, 0f);
    let _e240 = cov;
    if (_e240 > 0f) {
        let _e242 = src;
        param_11 = clamp(_e242, vec2(0f), vec2(1f));
        let _e246 = getFromColor((&param_11));
        img = _e246;
        let _e247 = d_2;
        param_12 = _e247;
        let _e248 = sway_2;
        param_13 = _e248;
        let _e249 = hangAngle((&param_12), (&param_13));
        let _e250 = w_1;
        th_3 = (_e249 / _e250);
        let _e253 = uniforms.pleats;
        N = floor((_e253 + 0.5f));
        let _e256 = th_3;
        param_14 = _e256;
        let _e257 = pleatPhase((&param_14));
        k_1 = _e257;
        let _e258 = th_3;
        let _e263 = th_3;
        amp = (0.6f + ((0.4f * sin(((2f * _e258) + 2.5f))) * sin(((3f * _e263) + 0.7f))));
        let _e270 = c[2u];
        let _e273 = uniforms.depth;
        let _e275 = amp;
        let _e277 = r_2;
        A_1 = (((sqrt(_e270) * _e273) * _e275) * smoothstep(0f, 0.25f, _e277));
        let _e280 = N;
        let _e282 = r_2;
        let _e283 = w_1;
        aw = (((0.003f * _e280) / max((_e282 * _e283), 0.001f)) + 0.05f);
        let _e288 = k_1;
        let _e290 = aw;
        face = clamp((sin(_e288) / _e290), -1f, 1f);
        let _e293 = k_1;
        valley = pow((0.5f - (0.5f * cos(_e293))), 3f);
        let _e298 = A_1;
        let _e299 = face;
        let _e301 = k_1;
        let _e307 = valley;
        shade = (1f + (_e298 * (((0.45f * _e299) * (0.4f + (0.6f * abs(sin(_e301))))) - (0.55f * _e307))));
        let _e313 = uniforms.depth;
        let _e316 = c[2u];
        let _e318 = r_2;
        let _e322 = shade;
        shade = (_e322 + (((0.2f * _e313) * _e316) * (1f - smoothstep(0f, 0.06f, _e318))));
        let _e325 = uniforms.depth;
        let _e328 = c[2u];
        let _e330 = r_2;
        let _e333 = shade;
        shade = (_e333 - (((0.15f * _e325) * _e328) * smoothstep(0.2f, 1f, _e330)));
        let _e336 = uniforms.depth;
        let _e339 = c[2u];
        let _e343 = c[3u];
        let _e348 = shade;
        shade = (_e348 - (((0.35f * _e336) * sqrt(_e339)) * exp((-(_e343) / 0.025f))));
        let _e350 = shade;
        let _e352 = img;
        let _e354 = (_e352.xyz * max(_e350, 0f));
        img[0u] = _e354.x;
        img[1u] = _e354.y;
        img[2u] = _e354.z;
        let _e361 = cov;
        if (_e361 >= 1f) {
            let _e363 = img;
            return _e363;
        }
    }
    let _e364 = (*uv_2);
    param_15 = _e364;
    let _e365 = getToColor((&param_15));
    bg = _e365;
    let _e366 = t_2;
    lift = sin((3.1415927f * _e366));
    let _e369 = lift;
    if (_e369 > 0f) {
        let _e371 = d_2;
        param_16 = (_e371 - vec2<f32>(0.03f, -0.035f));
        let _e373 = t_2;
        param_17 = _e373;
        let _e374 = P_1;
        param_18 = _e374;
        let _e375 = sway_2;
        param_19 = _e375;
        let _e376 = cloth((&param_16), (&param_17), (&param_18), (&param_19));
        cs = _e376;
        let _e377 = cs;
        let _e379 = asp;
        ss = (_e377.xy / _e379);
        let _e381 = ss;
        let _e382 = ss;
        let _e386 = asp;
        sb = (min(_e381, (vec2(1f) - _e382)) * _e386);
        let _e389 = sb[0u];
        let _e391 = sb[1u];
        let _e394 = cs[3u];
        sh = smoothstep(-0.05f, 0.04f, min(min(_e389, _e391), _e394));
        let _e397 = d_2;
        param_20 = _e397;
        let _e398 = sway_2;
        param_21 = _e398;
        let _e399 = hangAngle((&param_20), (&param_21));
        let _e402 = w_1;
        let _e405 = sway_2;
        edge = (((select(3.1415927f, -3.1415927f, (_e399 < 0f)) * _e402) * 0.999f) + _e405);
        let _e407 = r_2;
        let _e408 = edge;
        let _e410 = edge;
        param_22 = (vec2<f32>(sin(_e408), -(cos(_e410))) * _e407);
        let _e415 = t_2;
        param_23 = _e415;
        let _e416 = P_1;
        param_24 = _e416;
        let _e417 = sway_2;
        param_25 = _e417;
        let _e418 = cloth((&param_22), (&param_23), (&param_24), (&param_25));
        let _e420 = asp;
        es = (_e418.xy / _e420);
        let _e422 = es;
        let _e423 = es;
        let _e427 = asp;
        eb = (min(_e422, (vec2(1f) - _e423)) * _e427);
        let _e429 = m_1;
        let _e430 = m_1;
        let _e434 = c[3u];
        let _e439 = c[3u];
        gap = (((1f - (_e429 * _e430)) * smoothstep(-0.01f, 0f, -(_e434))) * (1f - smoothstep(0f, 0.05f, -(_e439))));
        let _e445 = eb[0u];
        let _e447 = eb[1u];
        let _e450 = gap;
        gap = (_e450 * smoothstep(-0.01f, 0.01f, min(_e445, _e447)));
        let _e453 = uniforms.shadow;
        let _e455 = sh;
        let _e457 = lift;
        let _e461 = uniforms.shadow;
        let _e463 = gap;
        let _e467 = bg;
        let _e469 = (_e467.xyz * ((1f - (((_e453 * 0.55f) * _e455) * _e457)) * (1f - ((_e461 * 0.55f) * _e463))));
        bg[0u] = _e469.x;
        bg[1u] = _e469.y;
        bg[2u] = _e469.z;
    }
    let _e476 = bg;
    let _e477 = img;
    let _e478 = cov;
    return mix(_e476, _e477, vec4(_e478));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.center = vec2<f32>(params.center_x, params.center_y);
    uniforms.pleats = params.pleats;
    uniforms.depth = params.depth;
    uniforms.swing = params.swing;
    uniforms.shadow = params.shadow;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
