// Adapted from gl-transitions@3.7.0 (Quicksilver)
struct Params {
    chrome: f32,
    bead_size: f32,
    shadow: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    chrome: f32,
    beadSize: f32,
    shadow: f32,
}

var<private> uniforms: GlUniforms;


fn getFromColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn pm(c: ptr<function, vec4<f32>>) -> vec4<f32> {
    let _e99 = (*c);
    let _e102 = (*c)[3u];
    let _e103 = (_e99.xyz * _e102);
    let _e105 = (*c)[3u];
    return vec4<f32>(_e103.x, _e103.y, _e103.z, _e105);
}

fn getToColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn mirror(v: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e99 = (*v);
    let _e100 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e99 - (floor((_e99 / _e100)) * _e100)))));
}

fn gl_hash(i: ptr<function, f32>) -> vec2<f32> {
    var q: vec3<f32>;

    let _e100 = (*i);
    q = fract((vec3((_e100 + 3.7f)) * vec3<f32>(0.1031f, 0.103f, 0.0973f)));
    let _e105 = q;
    let _e106 = q;
    let _e111 = q;
    q = (_e111 + vec3(dot(_e105, (_e106.yzx + vec3(33.33f)))));
    let _e114 = q;
    let _e116 = q;
    let _e119 = q;
    return fract(((_e114.xx + _e116.yz) * _e119.zy));
}

fn mercury(q_1: ptr<function, vec2<f32>>, asp: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p: f32;
    var sum: f32;
    var acc: vec3<f32>;
    var i_1: i32;
    var fi: f32;
    var h: vec2<f32>;
    var param: f32;
    var a: f32;
    var home: vec2<f32>;
    var at: f32;
    var g: f32;
    var twist: f32;
    var c_1: vec2<f32>;
    var born: f32;
    var r: f32;
    var s: f32;
    var d: vec2<f32>;
    var l: f32;
    var w: f32;

    let _e120 = uniforms.progress;
    p = _e120;
    sum = 0.000000001f;
    acc = vec3<f32>(0f, 0f, 0f);
    i_1 = 0i;
    loop {
        let _e121 = i_1;
        if (_e121 < 15i) {
            let _e123 = i_1;
            fi = f32(_e123);
            let _e125 = fi;
            param = _e125;
            let _e126 = gl_hash((&param));
            h = _e126;
            let _e127 = fi;
            a = ((2.39996f * _e127) + 0.8f);
            let _e130 = (*asp);
            let _e132 = fi;
            let _e137 = a;
            let _e139 = a;
            home = (((_e130 * 0.53f) * sqrt(((_e132 + 0.4f) / 15f))) * vec2<f32>(cos(_e137), sin(_e139)));
            let _e143 = home;
            let _e148 = h[1u];
            at = ((0.2f + (0.3f * length(_e143))) + (0.12f * _e148));
            let _e151 = p;
            let _e152 = at;
            g = clamp(((_e151 - _e152) / 0.42f), 0f, 1f);
            let _e156 = g;
            let _e157 = g;
            let _e161 = g;
            g = (_e161 * (_e156 * (1.5f - (0.5f * _e157))));
            let _e163 = g;
            let _e165 = g;
            twist = ((0.9f * _e163) * (1f - _e165));
            let _e168 = home;
            let _e169 = g;
            let _e172 = twist;
            let _e174 = home[1u];
            let _e177 = home[0u];
            c_1 = ((_e168 * (1f - _e169)) + (vec2<f32>(-(_e174), _e177) * _e172));
            let _e181 = p;
            let _e184 = h[0u];
            let _e188 = p;
            let _e191 = h[1u];
            let _e197 = c_1;
            c_1 = (_e197 + (vec2<f32>(sin(((_e181 * 21f) + (6.28f * _e184))), cos(((_e188 * 17f) + (6.28f * _e191)))) * 0.012f));
            let _e199 = p;
            let _e201 = h[0u];
            born = clamp(((_e199 - (0.12f * _e201)) / 0.2f), 0f, 1f);
            let _e206 = born;
            let _e208 = born;
            born = (_e208 * (2f - _e206));
            let _e211 = h[1u];
            let _e215 = uniforms.beadSize;
            let _e217 = born;
            r = mix(-0.06f, ((0.065f + (0.06f * _e211)) * _e215), _e217);
            let _e219 = i_1;
            if (_e219 == 0i) {
                let _e221 = p;
                let _e224 = c_1;
                c_1 = (_e224 * (1f - smoothstep(0.1f, 0.4f, _e221)));
                let _e226 = p;
                s = clamp(((_e226 - 0.2f) / 0.72f), 0f, 1f);
                let _e230 = (*asp);
                let _e234 = s;
                let _e236 = s;
                let _e238 = s;
                let _e242 = r;
                r = (_e242 + (((((0.5f * length(_e230)) + 0.5f) * _e234) * _e236) * (0.45f + (0.55f * _e238))));
            }
            let _e244 = (*q_1);
            let _e245 = c_1;
            d = (_e244 - _e245);
            let _e247 = d;
            let _e248 = d;
            l = sqrt((dot(_e247, _e248) + 0.0004f));
            let _e252 = p;
            let _e256 = d[0u];
            let _e258 = l;
            let _e261 = fi;
            let _e265 = born;
            let _e267 = p;
            let _e270 = r;
            r = (_e270 + (((0.004f * sin(((((3f * _e252) * 14f) + ((5f * _e256) / _e258)) + _e261))) * _e265) * (1f - _e267)));
            let _e272 = r;
            let _e273 = l;
            w = exp(clamp((22f * (_e272 - _e273)), -60f, 60f));
            let _e278 = w;
            let _e279 = sum;
            sum = (_e279 + _e278);
            let _e281 = w;
            let _e282 = d;
            let _e283 = l;
            let _e285 = (_e282 / vec2(_e283));
            let _e286 = r;
            let _e292 = acc;
            acc = (_e292 + (vec3<f32>(_e285.x, _e285.y, max(_e286, 0f)) * _e281));
            continue;
        } else {
            break;
        }
        continuing {
            let _e294 = i_1;
            i_1 = (_e294 + 1i);
        }
    }
    let _e296 = acc;
    let _e298 = sum;
    let _e300 = (_e296.xy / vec2(_e298));
    let _e301 = sum;
    let _e306 = acc[2u];
    let _e307 = sum;
    return vec4<f32>(_e300.x, _e300.y, (-(log(_e301)) / 22f), (_e306 / _e307));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p_1: f32;
    var asp_1: vec2<f32>;
    var q_2: vec2<f32>;
    var f: vec4<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var d_1: f32;
    var m: f32;
    var calm: f32;
    var dome: f32;
    var s_1: f32;
    var slope: vec2<f32>;
    var lr: f32;
    var ring: vec2<f32>;
    var sl: f32;
    var n: vec3<f32>;
    var base: vec2<f32>;
    var at_1: vec2<f32>;
    var px: f32;
    var b: vec4<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<f32>;
    var param_5: vec4<f32>;
    var param_6: vec2<f32>;
    var param_7: vec2<f32>;
    var param_8: vec4<f32>;
    var param_9: vec2<f32>;
    var param_10: vec2<f32>;
    var param_11: vec4<f32>;
    var param_12: vec2<f32>;
    var param_13: vec2<f32>;
    var param_14: vec4<f32>;
    var param_15: vec2<f32>;
    var param_16: vec2<f32>;
    var param_17: vec4<f32>;
    var bent: f32;
    var lum: f32;
    var sky: f32;
    var metal: vec3<f32>;
    var spec: f32;
    var a_1: vec4<f32>;
    var param_18: vec2<f32>;
    var param_19: vec4<f32>;
    var sd: f32;
    var param_20: vec2<f32>;
    var param_21: vec2<f32>;
    var c_2: vec4<f32>;
    var local: vec4<f32>;

    let _e148 = uniforms.progress;
    p_1 = _e148;
    let _e150 = uniforms.ratio;
    let _e153 = uniforms.ratio;
    asp_1 = (vec2<f32>(_e150, 1f) / vec2(sqrt((_e153 / 1.6f))));
    let _e158 = (*uv_2);
    let _e161 = asp_1;
    q_2 = ((_e158 - vec2(0.5f)) * _e161);
    let _e163 = q_2;
    param_1 = _e163;
    let _e164 = asp_1;
    param_2 = _e164;
    let _e165 = mercury((&param_1), (&param_2));
    f = _e165;
    let _e167 = f[2u];
    d_1 = _e167;
    let _e168 = d_1;
    m = (1f - smoothstep(-0.0015f, 0.0015f, _e168));
    let _e171 = p_1;
    calm = (1f - smoothstep(0.6f, 1f, _e171));
    let _e175 = f[3u];
    dome = clamp(_e175, 0.03f, 0.2f);
    let _e177 = d_1;
    let _e178 = dome;
    s_1 = clamp((1f + (_e177 / _e178)), 0f, 1f);
    let _e182 = f;
    let _e184 = s_1;
    let _e186 = s_1;
    let _e188 = s_1;
    slope = ((((_e182.xy * _e184) * _e186) * (0.6f + (0.4f * _e188))) * 0.97f);
    let _e193 = q_2;
    lr = length(_e193);
    let _e195 = q_2;
    let _e196 = lr;
    ring = (_e195 / vec2(max(_e196, 0.001f)));
    let _e200 = calm;
    let _e202 = f[3u];
    let _e205 = s_1;
    let _e209 = ring;
    let _e210 = lr;
    let _e212 = p_1;
    let _e217 = lr;
    let _e221 = q_2[1u];
    let _e223 = p_1;
    let _e228 = q_2[0u];
    let _e230 = p_1;
    let _e238 = slope;
    slope = (_e238 + ((((_e209 * sin(((_e210 * 34f) - (_e212 * 60f)))) * smoothstep(0f, 0.3f, _e217)) + (vec2<f32>(sin(((_e221 * 13f) + (_e223 * 25f))), sin(((_e228 * 11f) - (_e230 * 22f)))) * 0.5f)) * (((_e200 * smoothstep(0.1f, 0.4f, _e202)) * (1f - _e205)) * 0.13f)));
    let _e240 = p_1;
    let _e243 = slope;
    slope = (_e243 * smoothstep(0f, 0.15f, (1f - _e240)));
    let _e245 = slope;
    let _e246 = slope;
    sl = dot(_e245, _e246);
    let _e248 = sl;
    let _e253 = slope;
    slope = (_e253 * min(1f, (0.97f / sqrt(max(_e248, 0.000001f)))));
    let _e255 = slope;
    let _e256 = slope;
    let _e257 = slope;
    n = vec3<f32>(_e255.x, _e255.y, sqrt(max((1f - dot(_e256, _e257)), 0f)));
    let _e265 = (*uv_2);
    let _e267 = f[3u];
    base = mix(vec2<f32>(0.5f, 0.5f), _e265, vec2(smoothstep(0.1f, 0.3f, _e267)));
    let _e271 = base;
    let _e272 = n;
    let _e275 = n[2u];
    at_1 = (_e271 + (_e272.xy * (0.4f + (0.16f * _e275))));
    let _e280 = n;
    px = (0.02f * length(_e280.xy));
    let _e284 = at_1;
    param_3 = _e284;
    let _e285 = mirror((&param_3));
    param_4 = _e285;
    let _e286 = getToColor((&param_4));
    param_5 = _e286;
    let _e287 = pm((&param_5));
    let _e288 = at_1;
    let _e289 = px;
    param_6 = (_e288 + vec2(_e289));
    let _e292 = mirror((&param_6));
    param_7 = _e292;
    let _e293 = getToColor((&param_7));
    param_8 = _e293;
    let _e294 = pm((&param_8));
    let _e296 = at_1;
    let _e297 = px;
    param_9 = (_e296 - vec2(_e297));
    let _e300 = mirror((&param_9));
    param_10 = _e300;
    let _e301 = getToColor((&param_10));
    param_11 = _e301;
    let _e302 = pm((&param_11));
    let _e304 = at_1;
    let _e305 = px;
    let _e306 = px;
    param_12 = (_e304 + vec2<f32>(_e305, -(_e306)));
    let _e310 = mirror((&param_12));
    param_13 = _e310;
    let _e311 = getToColor((&param_13));
    param_14 = _e311;
    let _e312 = pm((&param_14));
    let _e314 = at_1;
    let _e315 = px;
    let _e317 = px;
    param_15 = (_e314 + vec2<f32>(-(_e315), _e317));
    let _e320 = mirror((&param_15));
    param_16 = _e320;
    let _e321 = getToColor((&param_16));
    param_17 = _e321;
    let _e322 = pm((&param_17));
    b = (((((_e287 + _e294) + _e302) + _e312) + _e322) * 0.2f);
    let _e325 = n;
    bent = smoothstep(0.1f, 0.75f, length(_e325.xy));
    let _e329 = b;
    lum = dot(_e329.xyz, vec3<f32>(0.3f, 0.59f, 0.11f));
    let _e333 = n[1u];
    let _e336 = n[2u];
    sky = ((2f * _e333) * _e336);
    let _e338 = lum;
    let _e339 = sky;
    let _e346 = b[3u];
    metal = (mix(vec3<f32>(0.1f, 0.12f, 0.16f), vec3<f32>(0.96f, 0.98f, 1f), vec3(smoothstep(-0.1f, 1f, (_e338 + (0.35f * _e339))))) * _e346);
    let _e348 = b;
    let _e350 = metal;
    let _e352 = b;
    let _e357 = uniforms.chrome;
    let _e358 = bent;
    let _e361 = mix(_e348.xyz, ((_e350 * 0.8f) + (_e352.xyz * 0.3f)), vec3((_e357 * _e358)));
    b[0u] = _e361.x;
    b[1u] = _e361.y;
    b[2u] = _e361.z;
    let _e368 = n;
    let _e374 = b;
    let _e376 = (_e374.xyz * (1f - (0.6f * smoothstep(0.85f, 0.97f, length(_e368.xy)))));
    b[0u] = _e376.x;
    b[1u] = _e376.y;
    b[2u] = _e376.z;
    let _e383 = n;
    spec = pow(max(dot(_e383, vec3<f32>(-0.4056161f, 0.5070201f, 0.7605302f)), 0f), 70f);
    let _e387 = spec;
    let _e389 = n;
    let _e395 = b[3u];
    let _e397 = b;
    let _e400 = (_e397.xyz + vec3((((_e387 * 0.9f) * smoothstep(0.05f, 0.3f, length(_e389.xy))) * _e395)));
    b[0u] = _e400.x;
    b[1u] = _e400.y;
    b[2u] = _e400.z;
    let _e407 = (*uv_2);
    param_18 = _e407;
    let _e408 = getFromColor((&param_18));
    param_19 = _e408;
    let _e409 = pm((&param_19));
    a_1 = _e409;
    let _e410 = q_2;
    param_20 = (_e410 + vec2<f32>(-0.01f, 0.018f));
    let _e412 = asp_1;
    param_21 = _e412;
    let _e413 = mercury((&param_20), (&param_21));
    sd = _e413.z;
    let _e416 = uniforms.shadow;
    let _e418 = f[3u];
    let _e421 = sd;
    let _e426 = a_1;
    let _e428 = (_e426.xyz * (1f - ((_e416 * smoothstep(0.03f, 0.07f, _e418)) * (1f - smoothstep(-0.02f, 0.07f, _e421)))));
    a_1[0u] = _e428.x;
    a_1[1u] = _e428.y;
    a_1[2u] = _e428.z;
    let _e435 = a_1;
    let _e436 = b;
    let _e437 = m;
    c_2 = mix(_e435, _e436, vec4(_e437));
    let _e441 = c_2[3u];
    if (_e441 > 0f) {
        let _e443 = c_2;
        let _e446 = c_2[3u];
        let _e450 = min((_e443.xyz / vec3(_e446)), vec3(1f));
        let _e452 = c_2[3u];
        local = vec4<f32>(_e450.x, _e450.y, _e450.z, _e452);
    } else {
        local = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e457 = local;
    return _e457;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.chrome = params.chrome;
    uniforms.beadSize = params.bead_size;
    uniforms.shadow = params.shadow;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
