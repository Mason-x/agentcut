// Adapted from gl-transitions@3.7.0 (Coalesce)
struct Params {
    tightness: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    tightness: f32,
}

var<private> uniforms: GlUniforms;


fn fold(p: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e66 = (*p);
    let _e67 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e66 - (floor((_e66 / _e67)) * _e67)))));
}

fn partner(i: ptr<function, f32>) -> f32 {
    let _e66 = (*i);
    let _e68 = ((_e66 * 5f) + 4f);
    return (_e68 - (floor((_e68 / 12f)) * 12f));
}

fn gl_luma(c: ptr<function, vec3<f32>>) -> f32 {
    let _e66 = (*c);
    return dot(_e66, vec3<f32>(0.299f, 0.587f, 0.114f));
}

fn spot(i_1: ptr<function, f32>) -> vec2<f32> {
    let _e66 = (*i_1);
    return (((fract(((vec2<f32>(0.754878f, 0.56984f) * _e66) + vec2(0.4f))) - vec2(0.5f)) * vec2<f32>(0.92f, 0.88f)) + vec2(0.5f));
}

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

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var a: vec4<f32>;
    var param: vec2<f32>;
    var b: vec4<f32>;
    var param_1: vec2<f32>;
    var asp: vec2<f32>;
    var p_1: vec2<f32>;
    var bend: f32;
    var soft: f32;
    var late: bool;
    var mean: vec2<f32>;
    var i_2: i32;
    var f: f32;
    var param_2: f32;
    var param_3: vec2<f32>;
    var param_4: vec3<f32>;
    var param_5: f32;
    var param_6: f32;
    var param_7: vec2<f32>;
    var param_8: vec3<f32>;
    var tight: f32;
    var sums: vec2<f32>;
    var dark: f32;
    var light: f32;
    var cd: vec4<f32>;
    var cl: vec4<f32>;
    var i_3: i32;
    var f_1: f32;
    var ca: vec4<f32>;
    var param_9: f32;
    var param_10: vec2<f32>;
    var cb: vec4<f32>;
    var param_11: f32;
    var param_12: f32;
    var param_13: vec2<f32>;
    var t: f32;
    var m: vec2<f32>;
    var param_14: f32;
    var param_15: f32;
    var param_16: f32;
    var q: vec2<f32>;
    var v: f32;
    var param_17: vec3<f32>;
    var param_18: vec3<f32>;
    var pull: vec2<f32>;
    var d: vec2<f32>;
    var g: f32;
    var c_1: vec4<f32>;
    var y: f32;
    var i_4: i32;
    var n: f32;
    var q_1: vec2<f32>;
    var param_19: vec2<f32>;
    var local: vec3<f32>;
    var param_20: vec2<f32>;
    var param_21: vec2<f32>;
    var param_22: vec3<f32>;
    var h: f32;
    var local_1: f32;
    var aa: f32;
    var dk: vec3<f32>;
    var lt: vec3<f32>;
    var param_23: vec3<f32>;
    var param_24: vec3<f32>;
    var param_25: vec3<f32>;
    var param_26: vec3<f32>;
    var col: vec3<f32>;
    var photo: vec4<f32>;
    var l: f32;
    var ink: f32;

    let _e135 = (*uv_2);
    param = _e135;
    let _e136 = getFromColor((&param));
    a = _e136;
    let _e137 = (*uv_2);
    param_1 = _e137;
    let _e138 = getToColor((&param_1));
    b = _e138;
    let _e140 = uniforms.ratio;
    asp = vec2<f32>(_e140, 1f);
    let _e142 = (*uv_2);
    let _e143 = asp;
    p_1 = (_e142 * _e143);
    let _e146 = uniforms.progress;
    let _e149 = uniforms.progress;
    bend = (smoothstep(0.02f, 0.32f, _e146) * (1f - smoothstep(0.68f, 0.98f, _e149)));
    let _e154 = uniforms.progress;
    let _e157 = uniforms.progress;
    soft = (smoothstep(0f, 0.2f, _e154) * (1f - smoothstep(0.8f, 1f, _e157)));
    let _e162 = uniforms.progress;
    late = (_e162 > 0.5f);
    mean = vec2<f32>(0f, 0f);
    i_2 = 0i;
    loop {
        let _e164 = i_2;
        if (_e164 < 12i) {
            let _e166 = i_2;
            f = f32(_e166);
            let _e168 = f;
            param_2 = _e168;
            let _e169 = spot((&param_2));
            param_3 = _e169;
            let _e170 = getFromColor((&param_3));
            param_4 = _e170.xyz;
            let _e172 = gl_luma((&param_4));
            let _e173 = f;
            param_5 = _e173;
            let _e174 = partner((&param_5));
            param_6 = _e174;
            let _e175 = spot((&param_6));
            param_7 = _e175;
            let _e176 = getToColor((&param_7));
            param_8 = _e176.xyz;
            let _e178 = gl_luma((&param_8));
            let _e180 = mean;
            mean = (_e180 + vec2<f32>(_e172, _e178));
            continue;
        } else {
            break;
        }
        continuing {
            let _e182 = i_2;
            i_2 = (_e182 + 1i);
        }
    }
    let _e184 = mean;
    mean = (_e184 / vec2(12f));
    let _e188 = uniforms.tightness;
    let _e191 = uniforms.ratio;
    tight = ((_e188 * 1.6f) / _e191);
    sums = vec2<f32>(0f, 0f);
    dark = 0.001f;
    light = 0.001f;
    cd = vec4<f32>(0f, 0f, 0f, 0f);
    cl = vec4<f32>(0f, 0f, 0f, 0f);
    i_3 = 0i;
    loop {
        let _e193 = i_3;
        if (_e193 < 12i) {
            let _e195 = i_3;
            f_1 = f32(_e195);
            let _e197 = f_1;
            param_9 = _e197;
            let _e198 = spot((&param_9));
            param_10 = _e198;
            let _e199 = getFromColor((&param_10));
            ca = _e199;
            let _e200 = f_1;
            param_11 = _e200;
            let _e201 = partner((&param_11));
            param_12 = _e201;
            let _e202 = spot((&param_12));
            param_13 = _e202;
            let _e203 = getToColor((&param_13));
            cb = _e203;
            let _e204 = f_1;
            let _e207 = f_1;
            let _e211 = uniforms.progress;
            t = smoothstep((0.06f + (0.03f * _e204)), (0.6f + (0.03f * _e207)), _e211);
            let _e213 = f_1;
            param_14 = _e213;
            let _e214 = spot((&param_14));
            let _e215 = f_1;
            param_15 = _e215;
            let _e216 = partner((&param_15));
            param_16 = _e216;
            let _e217 = spot((&param_16));
            let _e218 = t;
            m = mix(_e214, _e217, vec2(_e218));
            let _e221 = m;
            let _e222 = asp;
            let _e225 = uniforms.ratio;
            let _e228 = t;
            let _e232 = f_1;
            let _e235 = f_1;
            q = ((_e221 * _e222) + (vec2<f32>(cos((_e232 * 2.4f)), sin((_e235 * 2.4f))) * ((0.18f * min(_e225, 1.3f)) * sin((3.14159f * _e228)))));
            let _e241 = ca;
            param_17 = _e241.xyz;
            let _e243 = gl_luma((&param_17));
            let _e245 = mean[0u];
            let _e247 = cb;
            param_18 = _e247.xyz;
            let _e249 = gl_luma((&param_18));
            let _e251 = mean[1u];
            let _e253 = t;
            v = clamp((mix((_e243 - _e245), (_e249 - _e251), _e253) * 6f), -1.2f, 1.2f);
            let _e257 = v;
            let _e260 = v;
            pull = vec2<f32>(exp((-2f * _e257)), exp((2f * _e260)));
            let _e264 = pull;
            let _e265 = sums;
            sums = (_e265 + _e264);
            let _e267 = p_1;
            let _e268 = q;
            d = (_e267 - _e268);
            let _e270 = tight;
            let _e272 = d;
            let _e273 = d;
            g = exp((-(_e270) * dot(_e272, _e273)));
            let _e277 = g;
            let _e279 = pull[0u];
            let _e281 = dark;
            dark = (_e281 + (_e277 * _e279));
            let _e283 = g;
            let _e285 = pull[1u];
            let _e287 = light;
            light = (_e287 + (_e283 * _e285));
            let _e289 = ca;
            let _e291 = cb;
            let _e293 = t;
            let _e296 = mix(_e289.xyz, _e291.xyz, vec3(smoothstep(0.3f, 0.7f, _e293)));
            let _e301 = tight;
            let _e303 = d;
            let _e304 = d;
            c_1 = (vec4<f32>(_e296.x, _e296.y, _e296.z, 1f) * exp(((-0.5f * _e301) * dot(_e303, _e304))));
            let _e309 = c_1;
            let _e311 = pull[0u];
            let _e313 = cd;
            cd = (_e313 + (_e309 * _e311));
            let _e315 = c_1;
            let _e317 = pull[1u];
            let _e319 = cl;
            cl = (_e319 + (_e315 * _e317));
            continue;
        } else {
            break;
        }
        continuing {
            let _e321 = i_3;
            i_3 = (_e321 + 1i);
        }
    }
    y = 0f;
    i_4 = 0i;
    loop {
        let _e323 = i_4;
        if (_e323 < 6i) {
            let _e325 = i_4;
            n = (f32(_e325) * 1.0472f);
            let _e328 = (*uv_2);
            let _e329 = i_4;
            let _e330 = f32(_e329);
            let _e337 = soft;
            let _e339 = n;
            let _e341 = n;
            let _e345 = asp;
            param_19 = (_e328 + ((vec2<f32>(cos(_e339), sin(_e341)) * ((0.015f + (0.015f * (_e330 - (floor((_e330 / 2f)) * 2f)))) * _e337)) / _e345));
            let _e348 = fold((&param_19));
            q_1 = _e348;
            let _e349 = late;
            if _e349 {
                let _e350 = q_1;
                param_20 = _e350;
                let _e351 = getToColor((&param_20));
                local = _e351.xyz;
            } else {
                let _e353 = q_1;
                param_21 = _e353;
                let _e354 = getFromColor((&param_21));
                local = _e354.xyz;
            }
            let _e356 = local;
            param_22 = _e356;
            let _e357 = gl_luma((&param_22));
            let _e359 = y;
            y = (_e359 + (_e357 / 6f));
            continue;
        } else {
            break;
        }
        continuing {
            let _e361 = i_4;
            i_4 = (_e361 + 1i);
        }
    }
    let _e363 = y;
    let _e364 = late;
    if _e364 {
        let _e366 = mean[1u];
        local_1 = _e366;
    } else {
        let _e368 = mean[0u];
        local_1 = _e368;
    }
    let _e369 = local_1;
    let _e372 = light;
    let _e373 = dark;
    let _e376 = sums[0u];
    let _e379 = sums[1u];
    let _e382 = bend;
    h = mix(((_e363 - _e369) * 5f), log((((_e372 / _e373) * _e376) / _e379)), _e382);
    let _e384 = bend;
    aa = mix(0.12f, 0.06f, _e384);
    let _e386 = cd;
    let _e389 = cd[3u];
    dk = (_e386.xyz / vec3(max(_e389, 0.000001f)));
    let _e393 = cl;
    let _e396 = cl[3u];
    lt = (_e393.xyz / vec3(max(_e396, 0.000001f)));
    let _e400 = dk;
    param_23 = _e400;
    let _e401 = gl_luma((&param_23));
    let _e405 = dk;
    let _e406 = dk;
    param_24 = _e406;
    let _e407 = gl_luma((&param_24));
    dk = clamp((vec3(max(((_e401 * 0.75f) + 0.02f), 0.17f)) + ((_e405 - vec3(_e407)) * 1.3f)), vec3(0f), vec3(1f));
    let _e416 = lt;
    param_25 = _e416;
    let _e417 = gl_luma((&param_25));
    let _e420 = lt;
    let _e421 = lt;
    param_26 = _e421;
    let _e422 = gl_luma((&param_26));
    lt = clamp((vec3(((_e417 * 0.8f) + 0.22f)) + ((_e420 - vec3(_e422)) * 1.3f)), vec3(0f), vec3(1f));
    let _e431 = dk;
    let _e432 = lt;
    let _e433 = aa;
    let _e435 = aa;
    let _e436 = h;
    col = mix(_e431, _e432, vec3(smoothstep(-(_e433), _e435, _e436)));
    let _e440 = col;
    let _e441 = dk;
    let _e442 = lt;
    let _e445 = aa;
    let _e447 = aa;
    let _e448 = h;
    col = mix(_e440, mix(_e441, _e442, vec3(0.5f)), vec3(((1f - smoothstep(-(_e445), _e447, (abs(_e448) - 0.5f))) * 0.9f)));
    let _e456 = a;
    let _e457 = b;
    let _e459 = uniforms.progress;
    photo = mix(_e456, _e457, vec4(smoothstep(0.4f, 0.6f, _e459)));
    let _e463 = y;
    l = clamp(_e463, 0f, 1f);
    let _e466 = uniforms.progress;
    let _e467 = l;
    let _e471 = l;
    let _e474 = uniforms.progress;
    ink = (smoothstep(0f, 0.16f, (_e466 - (0.06f * _e467))) * smoothstep(0f, 0.22f, (mix(1f, 0.88f, _e471) - _e474)));
    let _e478 = photo;
    let _e480 = col;
    let _e481 = ink;
    let _e483 = mix(_e478.xyz, _e480, vec3(_e481));
    let _e485 = photo[3u];
    return vec4<f32>(_e483.x, _e483.y, _e483.z, _e485);
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.tightness = params.tightness;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
