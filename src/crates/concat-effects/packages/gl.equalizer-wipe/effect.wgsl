// Adapted from gl-transitions@3.7.0 (EqualizerWipe)
struct Params {
    bars: f32,
    bounce: f32,
    segments: f32,
    cap_color: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    bars: i32,
    bounce: f32,
    segments: i32,
    capColor: vec4<f32>,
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

fn level(i: ptr<function, f32>, k: ptr<function, vec4<f32>>, lead: ptr<function, f32>, t: ptr<function, f32>, amp: ptr<function, f32>) -> f32 {
    var env: f32;
    var ramp: f32;
    var base: f32;
    var w: f32;
    var osc: f32;

    let _e66 = (*t);
    (*t) = clamp(_e66, 0f, 1f);
    let _e68 = (*t);
    env = sin((3.1415927f * _e68));
    let _e71 = (*t);
    let _e72 = (*t);
    let _e74 = (*t);
    ramp = ((_e71 * _e72) * (3f - (2f * _e74)));
    let _e78 = (*t);
    let _e79 = ramp;
    base = mix(-0.03f, 1.04f, mix(_e78, _e79, 0.3f));
    let _e82 = (*t);
    w = (6.2831855f * _e82);
    let _e84 = w;
    let _e86 = (*k)[0u];
    let _e89 = (*k)[1u];
    let _e93 = w;
    let _e95 = (*k)[2u];
    let _e98 = (*k)[3u];
    let _e103 = w;
    let _e105 = (*i);
    osc = (((0.5f * sin(((_e84 * _e86) + _e89))) + (0.3f * sin(((_e93 * _e95) + _e98)))) + (0.2f * sin(((_e103 * 2.2f) - (0.55f * _e105)))));
    let _e111 = base;
    let _e112 = (*amp);
    let _e113 = env;
    let _e115 = osc;
    let _e116 = (*lead);
    return (_e111 + ((_e112 * _e113) * (_e115 + _e116)));
}

fn hash11(n: ptr<function, f32>) -> f32 {
    let _e57 = (*n);
    (*n) = fract((_e57 * 0.1031f));
    let _e60 = (*n);
    let _e62 = (*n);
    (*n) = (_e62 * (_e60 + 33.33f));
    let _e64 = (*n);
    let _e65 = (*n);
    let _e67 = (*n);
    (*n) = (_e67 * (_e64 + _e65));
    let _e69 = (*n);
    return fract(_e69);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var n_1: f32;
    var local: i32;
    var amp_1: f32;
    var x: f32;
    var i_1: f32;
    var fx: f32;
    var aaX: f32;
    var k_1: vec4<f32>;
    var param: f32;
    var param_1: f32;
    var param_2: f32;
    var param_3: f32;
    var lead_1: f32;
    var param_4: f32;
    var h: f32;
    var param_5: f32;
    var param_6: vec4<f32>;
    var param_7: f32;
    var param_8: f32;
    var param_9: f32;
    var peak: f32;
    var j: i32;
    var dt: f32;
    var fall: f32;
    var param_10: f32;
    var param_11: vec4<f32>;
    var param_12: f32;
    var param_13: f32;
    var param_14: f32;
    var capY: f32;
    var open: f32;
    var gap: f32;
    var side: f32;
    var inGap: f32;
    var barX: f32;
    var b: vec4<f32>;
    var param_15: vec2<f32>;
    var segs: f32;
    var above: f32;
    var fill: f32;
    var lit: f32;
    var seam: f32;
    var aaS: f32;
    var across: f32;
    var m: f32;
    var a: vec4<f32>;
    var param_16: vec2<f32>;
    var beside: f32;
    var under: f32;
    var c: vec4<f32>;
    var cap: f32;
    var local_1: vec4<f32>;

    let _e110 = uniforms.bars;
    if (_e110 < 1i) {
        local = 1i;
    } else {
        let _e113 = uniforms.bars;
        local = _e113;
    }
    let _e114 = local;
    n_1 = f32(_e114);
    let _e117 = uniforms.bounce;
    amp_1 = max(_e117, 0f);
    let _e120 = (*uv_2)[0u];
    let _e121 = n_1;
    x = (_e120 * _e121);
    let _e123 = x;
    let _e125 = n_1;
    i_1 = min(floor(_e123), (_e125 - 1f));
    let _e128 = x;
    let _e129 = i_1;
    fx = (_e128 - _e129);
    let _e131 = n_1;
    let _e134 = uniforms.ratio;
    aaX = ((0.0015f * _e131) / _e134);
    let _e136 = i_1;
    param = (_e136 + 3f);
    let _e138 = hash11((&param));
    let _e141 = i_1;
    param_1 = _e141;
    let _e142 = hash11((&param_1));
    let _e144 = i_1;
    param_2 = (_e144 + 7f);
    let _e146 = hash11((&param_2));
    let _e149 = i_1;
    param_3 = (_e149 + 11f);
    let _e151 = hash11((&param_3));
    k_1 = vec4<f32>((3f + (1.5f * _e138)), (6.2831855f * _e142), (5.5f + (2f * _e146)), (6.2831855f * _e151));
    let _e154 = i_1;
    param_4 = (_e154 + 19f);
    let _e156 = hash11((&param_4));
    lead_1 = (0.35f * (_e156 - 0.5f));
    let _e159 = i_1;
    param_5 = _e159;
    let _e160 = k_1;
    param_6 = _e160;
    let _e161 = lead_1;
    param_7 = _e161;
    let _e163 = uniforms.progress;
    param_8 = _e163;
    let _e164 = amp_1;
    param_9 = _e164;
    let _e165 = level((&param_5), (&param_6), (&param_7), (&param_8), (&param_9));
    h = _e165;
    let _e166 = h;
    peak = _e166;
    j = 1i;
    loop {
        let _e167 = j;
        if (_e167 < 12i) {
            let _e169 = j;
            dt = (f32(_e169) * 0.012f);
            let _e172 = dt;
            fall = max((_e172 - 0.03f), 0f);
            let _e175 = peak;
            let _e177 = uniforms.progress;
            let _e178 = dt;
            let _e180 = i_1;
            param_10 = _e180;
            let _e181 = k_1;
            param_11 = _e181;
            let _e182 = lead_1;
            param_12 = _e182;
            param_13 = (_e177 - _e178);
            let _e183 = amp_1;
            param_14 = _e183;
            let _e184 = level((&param_10), (&param_11), (&param_12), (&param_13), (&param_14));
            let _e185 = fall;
            let _e187 = fall;
            peak = max(_e175, (_e184 - ((60f * _e185) * _e187)));
            continue;
        } else {
            break;
        }
        continuing {
            let _e191 = j;
            j = (_e191 + 1i);
        }
    }
    let _e193 = peak;
    capY = (_e193 + 0.008f);
    let _e196 = uniforms.progress;
    open = (1f - smoothstep(0.72f, 0.97f, _e196));
    let _e199 = open;
    gap = (0.09f * _e199);
    let _e201 = fx;
    let _e202 = fx;
    side = min(_e201, (1f - _e202));
    let _e205 = gap;
    let _e206 = side;
    let _e208 = aaX;
    let _e213 = gap;
    let _e214 = aaX;
    inGap = (clamp((((_e205 - _e206) / (2f * _e208)) + 0.5f), 0f, 1f) * min((_e213 / _e214), 1f));
    let _e218 = inGap;
    barX = (1f - _e218);
    let _e220 = (*uv_2);
    param_15 = _e220;
    let _e221 = getToColor((&param_15));
    b = _e221;
    let _e223 = uniforms.segments;
    if (_e223 > 0i) {
        let _e226 = uniforms.segments;
        segs = f32(_e226);
        let _e228 = h;
        let _e229 = segs;
        let _e232 = (*uv_2)[1u];
        let _e233 = segs;
        above = ((_e228 * _e229) - floor((_e232 * _e233)));
        let _e237 = above;
        fill = clamp(_e237, 0f, 1f);
        let _e239 = above;
        lit = (1f - clamp((_e239 - 1f), 0f, 1f));
        let _e244 = (*uv_2)[1u];
        let _e245 = segs;
        seam = (abs((fract((_e244 * _e245)) - 0.5f)) * 2f);
        let _e251 = segs;
        aaS = ((0.0015f * _e251) * 2f);
        let _e254 = open;
        let _e256 = aaS;
        let _e258 = aaS;
        let _e260 = seam;
        let _e264 = b;
        let _e266 = (_e264.xyz * (1f - ((0.38f * _e254) * smoothstep((0.78f - _e256), (0.78f + _e258), _e260))));
        b[0u] = _e266.x;
        b[1u] = _e266.y;
        b[2u] = _e266.z;
    } else {
        let _e273 = h;
        let _e275 = h;
        let _e278 = (*uv_2)[1u];
        fill = (1f - smoothstep((_e273 - 0.0015f), (_e275 + 0.0015f), _e278));
        let _e281 = h;
        let _e283 = (*uv_2)[1u];
        lit = (1f - smoothstep(0f, 0.04f, (_e281 - _e283)));
    }
    let _e287 = open;
    let _e289 = lit;
    let _e291 = b;
    let _e296 = b;
    let _e298 = (_e296.xyz + ((vec3(1f) - _e291.xyz) * ((0.2f * _e287) * _e289)));
    b[0u] = _e298.x;
    b[1u] = _e298.y;
    b[2u] = _e298.z;
    let _e305 = fx;
    across = ((2f * _e305) - 1f);
    let _e308 = open;
    let _e310 = across;
    let _e312 = across;
    let _e315 = b;
    let _e317 = (_e315.xyz * (1f - (((0.15f * _e308) * _e310) * _e312)));
    b[0u] = _e317.x;
    b[1u] = _e317.y;
    b[2u] = _e317.z;
    let _e324 = barX;
    let _e325 = fill;
    m = (_e324 * _e325);
    let _e327 = (*uv_2);
    param_16 = _e327;
    let _e328 = getFromColor((&param_16));
    a = _e328;
    let _e329 = gap;
    let _e330 = gap;
    let _e331 = side;
    let _e335 = h;
    let _e337 = h;
    let _e340 = (*uv_2)[1u];
    beside = ((1f - smoothstep(0f, _e329, (_e330 - _e331))) * (1f - smoothstep((_e335 - 0.01f), (_e337 + 0.01f), _e340)));
    let _e344 = barX;
    let _e345 = capY;
    let _e347 = capY;
    let _e349 = (*uv_2)[1u];
    let _e352 = capY;
    let _e354 = capY;
    let _e357 = (*uv_2)[1u];
    under = ((_e344 * smoothstep((_e345 - 0.025f), _e347, _e349)) * (1f - smoothstep((_e352 - 0.0015f), (_e354 + 0.0015f), _e357)));
    let _e361 = open;
    let _e362 = inGap;
    let _e364 = beside;
    let _e366 = under;
    let _e371 = a;
    let _e373 = (_e371.xyz * (1f - (_e361 * (((0.35f * _e362) * _e364) + (0.4f * _e366)))));
    a[0u] = _e373.x;
    a[1u] = _e373.y;
    a[2u] = _e373.z;
    let _e380 = a;
    let _e383 = a[3u];
    let _e384 = (_e380.xyz * _e383);
    let _e386 = a[3u];
    let _e391 = b;
    let _e394 = b[3u];
    let _e395 = (_e391.xyz * _e394);
    let _e397 = b[3u];
    let _e402 = m;
    c = mix(vec4<f32>(_e384.x, _e384.y, _e384.z, _e386), vec4<f32>(_e395.x, _e395.y, _e395.z, _e397), vec4(_e402));
    let _e405 = barX;
    let _e406 = capY;
    let _e408 = capY;
    let _e411 = (*uv_2)[1u];
    let _e414 = capY;
    let _e417 = capY;
    let _e421 = (*uv_2)[1u];
    cap = ((_e405 * smoothstep((_e406 - 0.0015f), (_e408 + 0.0015f), _e411)) * (1f - smoothstep(((_e414 + 0.012f) - 0.0015f), ((_e417 + 0.012f) + 0.0015f), _e421)));
    let _e427 = uniforms.capColor[3u];
    let _e429 = uniforms.progress;
    let _e433 = uniforms.progress;
    let _e437 = cap;
    cap = (_e437 * ((_e427 * smoothstep(0f, 0.05f, _e429)) * (1f - smoothstep(0.95f, 1f, _e433))));
    let _e439 = c;
    let _e441 = uniforms.capColor;
    let _e442 = _e441.xyz;
    let _e447 = cap;
    c = mix(_e439, vec4<f32>(_e442.x, _e442.y, _e442.z, 1f), vec4(_e447));
    let _e451 = c[3u];
    if (_e451 > 0f) {
        let _e453 = c;
        let _e456 = c[3u];
        let _e458 = (_e453.xyz / vec3(_e456));
        let _e460 = c[3u];
        local_1 = vec4<f32>(_e458.x, _e458.y, _e458.z, _e460);
    } else {
        local_1 = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e465 = local_1;
    return _e465;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.bars = i32(round(params.bars));
    uniforms.bounce = params.bounce;
    uniforms.segments = i32(round(params.segments));
    uniforms.capColor = params.cap_color;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
