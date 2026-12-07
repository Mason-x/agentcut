// Adapted from gl-transitions@3.7.0 (Vortex)
struct Params {
    grid: f32,
    center_x: f32,
    center_y: f32,
    spin: f32,
    randomness: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    grid: i32,
    center: vec2<f32>,
    spin: f32,
    randomness: f32,
}

var<private> uniforms: GlUniforms;


fn gl_hash(n: ptr<function, vec2<f32>>) -> f32 {
    let _e46 = (*n);
    return fract((sin(dot(_e46, vec2<f32>(12.9898f, 78.233f))) * 43758.547f));
}

fn getToColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn premultiplied(c: ptr<function, vec4<f32>>) -> vec4<f32> {
    let _e46 = (*c);
    let _e49 = (*c)[3u];
    let _e50 = (_e46.xyz * _e49);
    let _e52 = (*c)[3u];
    return vec4<f32>(_e50.x, _e50.y, _e50.z, _e52);
}

fn getFromColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn flight(g: ptr<function, i32>) -> f32 {
    var delay: f32;

    let _e47 = (*g);
    delay = ((f32(_e47) / 24f) * 0.75f);
    let _e52 = uniforms.progress;
    let _e53 = delay;
    return clamp(((_e52 - _e53) / 0.25f), 0f, 1f);
}

fn groupOf(n_1: ptr<function, vec2<f32>>, h: ptr<function, f32>, c_1: ptr<function, vec2<f32>>, maxR: ptr<function, f32>) -> i32 {
    var r: f32;
    var key: f32;
    var param: vec2<f32>;

    let _e52 = (*n_1);
    let _e55 = (*h);
    let _e57 = (*c_1);
    let _e60 = (*maxR);
    r = min((length((((_e52 + vec2(0.5f)) * _e55) - _e57)) / (0.85f * _e60)), 1f);
    let _e64 = r;
    let _e65 = r;
    let _e68 = (*n_1);
    param = _e68;
    let _e69 = gl_hash((&param));
    let _e71 = uniforms.randomness;
    key = clamp(mix((_e64 * sqrt(_e65)), _e69, clamp(_e71, 0f, 1f)), 0f, 0.9999f);
    let _e75 = key;
    return i32(floor((_e75 * 24f)));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var aspect: vec2<f32>;
    var p: vec2<f32>;
    var c_2: vec2<f32>;
    var maxR_1: f32;
    var h_1: f32;
    var local: i32;
    var reach: f32;
    var n0_: vec2<f32>;
    var k: f32;
    var param_1: vec2<f32>;
    var param_2: f32;
    var param_3: vec2<f32>;
    var param_4: f32;
    var param_5: i32;
    var col: vec4<f32>;
    var local_1: vec4<f32>;
    var param_6: vec2<f32>;
    var param_7: vec4<f32>;
    var local_2: vec4<f32>;
    var param_8: vec2<f32>;
    var param_9: vec4<f32>;
    var param_10: vec2<f32>;
    var param_11: vec4<f32>;
    var param_12: vec2<f32>;
    var param_13: vec4<f32>;
    var k_1: i32;
    var g_1: i32;
    var s: f32;
    var param_14: i32;
    var e: f32;
    var angle: f32;
    var push: f32;
    var size: f32;
    var ca: f32;
    var sa: f32;
    var rot: mat2x2<f32>;
    var u: vec2<f32>;
    var ru: f32;
    var guess: vec2<f32>;
    var local_3: vec2<f32>;
    var ng: vec2<f32>;
    var j: i32;
    var i: i32;
    var n_2: vec2<f32>;
    var param_15: vec2<f32>;
    var param_16: f32;
    var param_17: vec2<f32>;
    var param_18: f32;
    var home: vec2<f32>;
    var rel: vec2<f32>;
    var rr: f32;
    var dir: vec2<f32>;
    var local_4: vec2<f32>;
    var pos: vec2<f32>;
    var tumble: f32;
    var param_19: vec2<f32>;
    var ct: f32;
    var st: f32;
    var d: vec2<f32>;
    var edge: f32;
    var cov: f32;
    var src: vec2<f32>;
    var piece: vec4<f32>;
    var param_20: vec2<f32>;
    var param_21: vec4<f32>;
    var local_5: vec4<f32>;
    var phi_543_: bool;
    var phi_550_: bool;
    var phi_559_: bool;
    var phi_566_: bool;

    let _e113 = uniforms.ratio;
    aspect = vec2<f32>(_e113, 1f);
    let _e115 = (*uv_2);
    let _e116 = aspect;
    p = (_e115 * _e116);
    let _e119 = uniforms.center;
    let _e120 = aspect;
    c_2 = (_e119 * _e120);
    let _e122 = c_2;
    let _e124 = c_2;
    let _e126 = uniforms.ratio;
    let _e131 = c_2;
    let _e134 = c_2;
    let _e135 = aspect;
    maxR_1 = max(max(length(_e122), length((_e124 - vec2<f32>(_e126, 0f)))), max(length((_e131 - vec2<f32>(0f, 1f))), length((_e134 - _e135))));
    let _e141 = uniforms.grid;
    if (_e141 < 1i) {
        local = 1i;
    } else {
        let _e144 = uniforms.grid;
        local = _e144;
    }
    let _e145 = local;
    h_1 = (1f / f32(_e145));
    let _e148 = maxR_1;
    reach = (0.7f * _e148);
    let _e150 = p;
    let _e151 = h_1;
    n0_ = floor((_e150 / vec2(_e151)));
    let _e155 = n0_;
    param_1 = _e155;
    let _e156 = h_1;
    param_2 = _e156;
    let _e157 = c_2;
    param_3 = _e157;
    let _e158 = maxR_1;
    param_4 = _e158;
    let _e159 = groupOf((&param_1), (&param_2), (&param_3), (&param_4));
    param_5 = _e159;
    let _e160 = flight((&param_5));
    k = smoothstep(0f, 0.05f, _e160);
    let _e162 = k;
    if (_e162 <= 0f) {
        let _e164 = (*uv_2);
        param_6 = _e164;
        let _e165 = getFromColor((&param_6));
        param_7 = _e165;
        let _e166 = premultiplied((&param_7));
        local_1 = _e166;
    } else {
        let _e167 = k;
        if (_e167 >= 1f) {
            let _e169 = (*uv_2);
            param_8 = _e169;
            let _e170 = getToColor((&param_8));
            param_9 = _e170;
            let _e171 = premultiplied((&param_9));
            local_2 = _e171;
        } else {
            let _e172 = (*uv_2);
            param_10 = _e172;
            let _e173 = getFromColor((&param_10));
            param_11 = _e173;
            let _e174 = premultiplied((&param_11));
            let _e175 = (*uv_2);
            param_12 = _e175;
            let _e176 = getToColor((&param_12));
            param_13 = _e176;
            let _e177 = premultiplied((&param_13));
            let _e178 = k;
            local_2 = mix(_e174, _e177, vec4(_e178));
        }
        let _e181 = local_2;
        local_1 = _e181;
    }
    let _e182 = local_1;
    col = _e182;
    k_1 = 0i;
    loop {
        let _e183 = k_1;
        if (_e183 < 24i) {
            let _e185 = k_1;
            g_1 = (23i - _e185);
            let _e187 = g_1;
            param_14 = _e187;
            let _e188 = flight((&param_14));
            s = _e188;
            let _e189 = s;
            let _e191 = s;
            if ((_e189 <= 0f) || (_e191 >= 1f)) {
                continue;
            }
            let _e194 = s;
            let _e195 = s;
            e = (_e194 * _e195);
            let _e198 = uniforms.spin;
            let _e200 = e;
            let _e203 = g_1;
            angle = ((((_e198 * 6.2831855f) * _e200) * 2f) / (1f + ((6f * f32(_e203)) / 24f)));
            let _e209 = reach;
            let _e210 = e;
            let _e212 = s;
            push = ((_e209 * _e210) * _e212);
            let _e214 = s;
            let _e219 = s;
            let _e220 = s;
            let _e222 = s;
            size = ((1f + (0.35f * sin((3.1415927f * _e214)))) * (1f - ((_e219 * _e220) * _e222)));
            let _e226 = angle;
            ca = cos(_e226);
            let _e228 = angle;
            sa = sin(_e228);
            let _e230 = ca;
            let _e231 = sa;
            let _e232 = sa;
            let _e234 = ca;
            rot = mat2x2<f32>(vec2<f32>(_e230, _e231), vec2<f32>(-(_e232), _e234));
            let _e238 = p;
            let _e239 = c_2;
            let _e241 = rot;
            u = ((_e238 - _e239) * _e241);
            let _e243 = u;
            ru = length(_e243);
            let _e245 = c_2;
            let _e246 = ru;
            if (_e246 > 0f) {
                let _e248 = u;
                let _e249 = ru;
                local_3 = (_e248 / vec2(_e249));
            } else {
                local_3 = vec2<f32>(0f, 0f);
            }
            let _e252 = local_3;
            let _e253 = ru;
            let _e254 = push;
            guess = (_e245 + (_e252 * max((_e253 - _e254), 0f)));
            let _e259 = guess;
            let _e260 = h_1;
            ng = floor((_e259 / vec2(_e260)));
            j = -1i;
            loop {
                let _e264 = j;
                if (_e264 <= 1i) {
                    i = -1i;
                    loop {
                        let _e266 = i;
                        if (_e266 <= 1i) {
                            let _e268 = ng;
                            let _e269 = i;
                            let _e271 = j;
                            n_2 = (_e268 + vec2<f32>(f32(_e269), f32(_e271)));
                            let _e275 = n_2;
                            param_15 = _e275;
                            let _e276 = h_1;
                            param_16 = _e276;
                            let _e277 = c_2;
                            param_17 = _e277;
                            let _e278 = maxR_1;
                            param_18 = _e278;
                            let _e279 = groupOf((&param_15), (&param_16), (&param_17), (&param_18));
                            let _e280 = g_1;
                            if (_e279 != _e280) {
                                continue;
                            }
                            let _e282 = n_2;
                            let _e285 = h_1;
                            home = ((_e282 + vec2(0.5f)) * _e285);
                            let _e287 = home;
                            let _e288 = c_2;
                            rel = (_e287 - _e288);
                            let _e290 = rel;
                            rr = length(_e290);
                            let _e292 = rr;
                            if (_e292 > 0f) {
                                let _e294 = rel;
                                let _e295 = rr;
                                local_4 = (_e294 / vec2(_e295));
                            } else {
                                local_4 = vec2<f32>(0f, 0f);
                            }
                            let _e298 = local_4;
                            dir = _e298;
                            let _e299 = c_2;
                            let _e300 = rot;
                            let _e301 = dir;
                            let _e302 = rr;
                            let _e303 = push;
                            pos = (_e299 + (_e300 * (_e301 * (_e302 + _e303))));
                            let _e308 = angle;
                            let _e309 = n_2;
                            param_19 = (_e309 + vec2(17f));
                            let _e312 = gl_hash((&param_19));
                            let _e315 = e;
                            let _e318 = uniforms.spin;
                            tumble = (_e308 + ((((_e312 - 0.5f) * 3f) * _e315) * sign(_e318)));
                            let _e322 = tumble;
                            ct = cos(_e322);
                            let _e324 = tumble;
                            st = sin(_e324);
                            let _e326 = p;
                            let _e327 = pos;
                            let _e329 = ct;
                            let _e330 = st;
                            let _e331 = st;
                            let _e333 = ct;
                            let _e338 = size;
                            d = (((_e326 - _e327) * mat2x2<f32>(vec2<f32>(_e329, _e330), vec2<f32>(-(_e331), _e333))) / vec2(max(_e338, 0.0001f)));
                            let _e342 = h_1;
                            let _e345 = d[0u];
                            let _e348 = d[1u];
                            edge = ((0.5f * _e342) - max(abs(_e345), abs(_e348)));
                            let _e352 = edge;
                            let _e353 = size;
                            cov = clamp((((_e352 * _e353) / 0.003f) + 0.5f), 0f, 1f);
                            let _e358 = home;
                            let _e359 = d;
                            src = (_e358 + _e359);
                            let _e361 = cov;
                            let _e362 = (_e361 <= 0f);
                            phi_543_ = _e362;
                            if !(_e362) {
                                let _e365 = src[0u];
                                phi_543_ = (_e365 < 0f);
                            }
                            let _e368 = phi_543_;
                            phi_550_ = _e368;
                            if !(_e368) {
                                let _e371 = src[1u];
                                phi_550_ = (_e371 < 0f);
                            }
                            let _e374 = phi_550_;
                            phi_559_ = _e374;
                            if !(_e374) {
                                let _e377 = src[0u];
                                let _e379 = uniforms.ratio;
                                phi_559_ = (_e377 > _e379);
                            }
                            let _e382 = phi_559_;
                            phi_566_ = _e382;
                            if !(_e382) {
                                let _e385 = src[1u];
                                phi_566_ = (_e385 > 1f);
                            }
                            let _e388 = phi_566_;
                            if _e388 {
                                continue;
                            }
                            let _e389 = src;
                            let _e390 = aspect;
                            param_20 = (_e389 / _e390);
                            let _e392 = getFromColor((&param_20));
                            param_21 = _e392;
                            let _e393 = premultiplied((&param_21));
                            let _e394 = cov;
                            piece = (_e393 * _e394);
                            let _e396 = piece;
                            let _e397 = col;
                            let _e399 = piece[3u];
                            col = (_e396 + (_e397 * (1f - _e399)));
                            continue;
                        } else {
                            break;
                        }
                        continuing {
                            let _e403 = i;
                            i = (_e403 + 1i);
                        }
                    }
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e405 = j;
                    j = (_e405 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e407 = k_1;
            k_1 = (_e407 + 1i);
        }
    }
    let _e410 = col[3u];
    if (_e410 > 0f) {
        let _e412 = col;
        let _e415 = col[3u];
        let _e417 = (_e412.xyz / vec3(_e415));
        let _e419 = col[3u];
        local_5 = vec4<f32>(_e417.x, _e417.y, _e417.z, _e419);
    } else {
        local_5 = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e424 = local_5;
    return _e424;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.grid = i32(round(params.grid));
    uniforms.center = vec2<f32>(params.center_x, params.center_y);
    uniforms.spin = params.spin;
    uniforms.randomness = params.randomness;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
