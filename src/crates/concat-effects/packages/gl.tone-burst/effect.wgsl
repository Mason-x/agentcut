// Adapted from gl-transitions@3.7.0 (ToneBurst)
struct Params {
    color1: vec4<f32>,
    color2: vec4<f32>,
    color3: vec4<f32>,
    color4: vec4<f32>,
    color5: vec4<f32>,
    spread: f32,
    softness: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    color1_: vec4<f32>,
    color2_: vec4<f32>,
    color3_: vec4<f32>,
    color4_: vec4<f32>,
    color5_: vec4<f32>,
    spread: f32,
    softness: f32,
}

var<private> uniforms: GlUniforms;


fn fold(p: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e65 = (*p);
    let _e66 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e65 - (floor((_e65 / _e66)) * _e66)))));
}

fn gl_luma(c: ptr<function, vec4<f32>>) -> f32 {
    let _e65 = (*c);
    return dot(_e65.xyz, vec3<f32>(0.299f, 0.587f, 0.114f));
}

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

fn pixel(p_1: ptr<function, vec2<f32>>, incoming: ptr<function, bool>) -> vec4<f32> {
    var local: vec4<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;

    let _e69 = (*incoming);
    if _e69 {
        let _e70 = (*p_1);
        param = _e70;
        let _e71 = getToColor((&param));
        local = _e71;
    } else {
        let _e72 = (*p_1);
        param_1 = _e72;
        let _e73 = getFromColor((&param_1));
        local = _e73;
    }
    let _e74 = local;
    return _e74;
}

fn spot(i: ptr<function, i32>) -> vec2<f32> {
    let _e65 = (*i);
    return fract(((vec2<f32>(0.754878f, 0.56984f) * f32(_e65)) + vec2(0.4f)));
}

fn delay(uv_2: ptr<function, vec2<f32>>, here: ptr<function, vec4<f32>>, incoming_1: ptr<function, bool>, sharp: ptr<function, f32>) -> vec2<f32> {
    var k: vec2<f32>;
    var stats: vec3<f32>;
    var i_1: i32;
    var c_1: vec4<f32>;
    var param_2: i32;
    var param_3: vec2<f32>;
    var param_4: bool;
    var tone: array<vec2<f32>, 7>;
    var param_5: vec4<f32>;
    var mean: f32;
    var dev: f32;
    var light: vec3<f32>;
    var broad: vec2<f32>;
    var i_2: i32;
    var d: vec2<f32>;
    var param_6: i32;
    var param_7: i32;
    var y: f32;
    var grain: f32;
    var l: f32;
    var param_8: vec4<f32>;
    var acc: vec3<f32>;
    var i_3: i32;
    var q: f32;
    var a: f32;
    var c_2: vec4<f32>;
    var param_9: vec2<f32>;
    var param_10: vec2<f32>;
    var param_11: bool;
    var param_12: vec4<f32>;
    var near: vec2<f32>;
    var i_4: i32;
    var d_1: f32;
    var c_3: vec2<f32>;
    var far: f32;
    var w: f32;
    var dark: f32;

    let _e106 = uniforms.ratio;
    k = vec2<f32>(_e106, 1f);
    stats = vec3<f32>(0f, 0f, 0.0001f);
    i_1 = 0i;
    loop {
        let _e108 = i_1;
        if (_e108 < 7i) {
            let _e110 = i_1;
            param_2 = _e110;
            let _e111 = spot((&param_2));
            param_3 = _e111;
            let _e112 = (*incoming_1);
            param_4 = _e112;
            let _e113 = pixel((&param_3), (&param_4));
            c_1 = _e113;
            let _e114 = i_1;
            let _e115 = c_1;
            param_5 = _e115;
            let _e116 = gl_luma((&param_5));
            let _e118 = c_1[3u];
            tone[_e114] = vec2<f32>(_e116, _e118);
            let _e121 = i_1;
            let _e124 = tone[_e121][0u];
            let _e125 = i_1;
            let _e128 = tone[_e125][0u];
            let _e129 = i_1;
            let _e132 = tone[_e129][0u];
            let _e136 = c_1[3u];
            let _e138 = stats;
            stats = (_e138 + (vec3<f32>(_e124, (_e128 * _e132), 1f) * _e136));
            continue;
        } else {
            break;
        }
        continuing {
            let _e140 = i_1;
            i_1 = (_e140 + 1i);
        }
    }
    let _e143 = stats[0u];
    let _e145 = stats[2u];
    mean = (_e143 / _e145);
    let _e148 = stats[1u];
    let _e150 = stats[2u];
    let _e152 = mean;
    let _e153 = mean;
    dev = (sqrt(max(((_e148 / _e150) - (_e152 * _e153)), 0f)) + 0.02f);
    light = vec3<f32>(0.00005f, 0.00005f, 0.0001f);
    let _e159 = mean;
    broad = (vec2<f32>(_e159, 1f) * 0.001f);
    i_2 = 0i;
    loop {
        let _e162 = i_2;
        if (_e162 < 7i) {
            let _e164 = (*uv_2);
            let _e165 = i_2;
            param_6 = _e165;
            let _e166 = spot((&param_6));
            let _e168 = k;
            d = ((_e164 - _e166) * _e168);
            let _e170 = i_2;
            let _e173 = tone[_e170][0u];
            let _e175 = i_2;
            let _e178 = tone[_e175][1u];
            let _e180 = d;
            let _e181 = d;
            let _e186 = broad;
            broad = (_e186 + ((vec2<f32>(_e173, 1f) * _e178) * exp((-22f * dot(_e180, _e181)))));
            let _e188 = i_2;
            param_7 = _e188;
            let _e189 = spot((&param_7));
            let _e193 = i_2;
            let _e196 = tone[_e193][1u];
            let _e198 = i_2;
            let _e201 = tone[_e198][0u];
            let _e202 = mean;
            let _e205 = dev;
            let _e209 = light;
            light = (_e209 + ((vec3<f32>(_e189.x, _e189.y, 1f) * _e196) * exp(((2.5f * (_e201 - _e202)) / _e205))));
            continue;
        } else {
            break;
        }
        continuing {
            let _e211 = i_2;
            i_2 = (_e211 + 1i);
        }
    }
    let _e213 = mean;
    let _e215 = broad[0u];
    let _e217 = broad[1u];
    let _e219 = mean;
    y = (_e213 + (1.4f * ((_e215 / _e217) - _e219)));
    grain = 0f;
    let _e223 = (*sharp);
    if (_e223 > 0f) {
        let _e225 = (*here);
        param_8 = _e225;
        let _e226 = gl_luma((&param_8));
        l = _e226;
        let _e227 = l;
        let _e228 = l;
        let _e229 = l;
        let _e233 = (*here)[3u];
        acc = ((vec3<f32>(_e227, (_e228 * _e229), 1f) * _e233) + vec3<f32>(0f, 0f, 0.0001f));
        i_3 = 0i;
        loop {
            let _e236 = i_3;
            if (_e236 < 16i) {
                let _e238 = i_3;
                q = ((f32(_e238) + 0.5f) / 16f);
                let _e242 = i_3;
                a = (2.399963f * f32(_e242));
                let _e245 = (*uv_2);
                let _e247 = uniforms.softness;
                let _e248 = q;
                let _e251 = a;
                let _e253 = a;
                let _e257 = k;
                param_9 = (_e245 + ((vec2<f32>(cos(_e251), sin(_e253)) * (_e247 * sqrt(_e248))) / _e257));
                let _e260 = fold((&param_9));
                param_10 = _e260;
                let _e261 = (*incoming_1);
                param_11 = _e261;
                let _e262 = pixel((&param_10), (&param_11));
                c_2 = _e262;
                let _e263 = c_2;
                param_12 = _e263;
                let _e264 = gl_luma((&param_12));
                l = _e264;
                let _e265 = l;
                let _e266 = l;
                let _e267 = l;
                let _e271 = c_2[3u];
                let _e273 = q;
                let _e277 = acc;
                acc = (_e277 + ((vec3<f32>(_e265, (_e266 * _e267), 1f) * _e271) * (1f - (0.7f * _e273))));
                continue;
            } else {
                break;
            }
            continuing {
                let _e279 = i_3;
                i_3 = (_e279 + 1i);
            }
        }
        let _e282 = acc[0u];
        let _e284 = acc[2u];
        l = (_e282 / _e284);
        let _e286 = (*sharp);
        let _e288 = acc[1u];
        let _e290 = acc[2u];
        let _e292 = l;
        let _e293 = l;
        let _e299 = dev;
        grain = ((_e286 * sqrt(max(((_e288 / _e290) - (_e292 * _e293)), 0f))) / _e299);
        let _e301 = l;
        near = (vec2<f32>(_e301, 1f) * 0.02f);
        i_4 = 0i;
        loop {
            let _e304 = i_4;
            if (_e304 < 7i) {
                let _e306 = i_4;
                let _e309 = tone[_e306][0u];
                let _e310 = l;
                let _e312 = dev;
                d_1 = ((_e309 - _e310) / _e312);
                let _e314 = i_4;
                let _e317 = tone[_e314][0u];
                let _e319 = i_4;
                let _e322 = tone[_e319][1u];
                let _e324 = d_1;
                let _e326 = d_1;
                let _e330 = near;
                near = (_e330 + ((vec2<f32>(_e317, 1f) * _e322) * exp(((-9f * _e324) * _e326))));
                continue;
            } else {
                break;
            }
            continuing {
                let _e332 = i_4;
                i_4 = (_e332 + 1i);
            }
        }
        let _e334 = y;
        let _e336 = near[0u];
        let _e338 = near[1u];
        let _e340 = (*sharp);
        y = mix(_e334, (_e336 / _e338), _e340);
    }
    let _e342 = light;
    let _e345 = light[2u];
    c_3 = (_e342.xy / vec2(_e345));
    let _e348 = (*uv_2);
    let _e349 = c_3;
    let _e351 = k;
    let _e354 = c_3;
    let _e360 = k;
    far = (length(((_e348 - _e349) * _e351)) / length(((vec2(0.5f) + abs((_e354 - vec2(0.5f)))) * _e360)));
    let _e365 = uniforms.spread;
    let _e366 = dev;
    w = mix(0.9f, _e365, smoothstep(0.03f, 0.12f, _e366));
    let _e369 = y;
    let _e370 = mean;
    let _e372 = dev;
    dark = (1f - smoothstep(-1.8f, 1.8f, ((_e369 - _e370) / _e372)));
    let _e376 = dark;
    let _e377 = far;
    let _e378 = w;
    let _e380 = w;
    let _e383 = grain;
    return vec2<f32>(mix(_e376, _e377, _e378), min(((0.06f * (1f - _e380)) * _e383), 0.04f));
}

fn gl_transition(uv_3: ptr<function, vec2<f32>>) -> vec4<f32> {
    var a_1: vec4<f32>;
    var param_13: vec2<f32>;
    var b: vec4<f32>;
    var param_14: vec2<f32>;
    var da: vec2<f32>;
    var param_15: vec2<f32>;
    var param_16: vec4<f32>;
    var param_17: bool;
    var param_18: f32;
    var db: vec2<f32>;
    var param_19: vec2<f32>;
    var param_20: vec4<f32>;
    var param_21: bool;
    var param_22: f32;
    var t: f32;
    var lead: f32;
    var tail: f32;
    var s: f32;
    var aa: f32;
    var col: vec4<f32>;

    let _e85 = (*uv_3);
    param_13 = _e85;
    let _e86 = getFromColor((&param_13));
    a_1 = _e86;
    let _e87 = (*uv_3);
    param_14 = _e87;
    let _e88 = getToColor((&param_14));
    b = _e88;
    let _e90 = uniforms.progress;
    let _e93 = (*uv_3);
    param_15 = _e93;
    let _e94 = a_1;
    param_16 = _e94;
    param_17 = false;
    param_18 = (1f - smoothstep(0.38f, 0.5f, _e90));
    let _e95 = delay((&param_15), (&param_16), (&param_17), (&param_18));
    da = _e95;
    let _e97 = uniforms.progress;
    let _e99 = (*uv_3);
    param_19 = _e99;
    let _e100 = b;
    param_20 = _e100;
    param_21 = true;
    param_22 = smoothstep(0.5f, 0.62f, _e97);
    let _e101 = delay((&param_19), (&param_20), (&param_21), (&param_22));
    db = _e101;
    let _e103 = uniforms.progress;
    t = mix(-0.02f, 2.5f, _e103);
    let _e105 = t;
    let _e107 = da[0u];
    lead = (_e105 - _e107);
    let _e110 = db[0u];
    let _e112 = t;
    tail = ((1.4f + _e110) - _e112);
    let _e114 = lead;
    let _e115 = lead;
    let _e116 = tail;
    s = (5f * clamp((_e114 / (_e115 + _e116)), 0f, 1f));
    let _e122 = da[1u];
    let _e124 = db[1u];
    aa = (0.015f + (2f * (_e122 + _e124)));
    let _e129 = uniforms.color1_;
    let _e131 = uniforms.color2_;
    let _e132 = aa;
    let _e134 = aa;
    let _e136 = s;
    col = mix(_e129, _e131, vec4(smoothstep((1f - _e132), (1f + _e134), _e136)));
    let _e140 = col;
    let _e142 = uniforms.color3_;
    let _e143 = aa;
    let _e145 = aa;
    let _e147 = s;
    col = mix(_e140, _e142, vec4(smoothstep((2f - _e143), (2f + _e145), _e147)));
    let _e151 = col;
    let _e153 = uniforms.color4_;
    let _e154 = aa;
    let _e156 = aa;
    let _e158 = s;
    col = mix(_e151, _e153, vec4(smoothstep((3f - _e154), (3f + _e156), _e158)));
    let _e162 = col;
    let _e164 = uniforms.color5_;
    let _e165 = aa;
    let _e167 = aa;
    let _e169 = s;
    col = mix(_e162, _e164, vec4(smoothstep((4f - _e165), (4f + _e167), _e169)));
    let _e174 = a_1[3u];
    let _e176 = b[3u];
    let _e177 = s;
    let _e181 = col[3u];
    col[3u] = (_e181 * mix(_e174, _e176, (0.2f * _e177)));
    let _e184 = a_1;
    let _e185 = col;
    let _e187 = da[1u];
    let _e190 = lead;
    col = mix(_e184, _e185, vec4(smoothstep(0f, (0.012f + (2f * _e187)), _e190)));
    let _e194 = col;
    let _e195 = b;
    let _e197 = db[1u];
    let _e200 = tail;
    return mix(_e194, _e195, vec4(smoothstep(0f, (0.012f + (2f * _e197)), -(_e200))));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.color1_ = params.color1;
    uniforms.color2_ = params.color2;
    uniforms.color3_ = params.color3;
    uniforms.color4_ = params.color4;
    uniforms.color5_ = params.color5;
    uniforms.spread = params.spread;
    uniforms.softness = params.softness;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
