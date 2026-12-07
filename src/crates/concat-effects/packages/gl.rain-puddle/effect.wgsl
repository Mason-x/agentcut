// Adapted from gl-transitions@3.7.0 (RainPuddle)
struct Params {
    drop_size: f32,
    refraction: f32,
    shine: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    dropSize: f32,
    refraction: f32,
    shine: f32,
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

fn hash22(p: ptr<function, vec2<f32>>) -> vec2<f32> {
    var p3_: vec3<f32>;

    let _e83 = (*p);
    p3_ = fract((_e83.xyx * vec3<f32>(0.1031f, 0.103f, 0.0973f)));
    let _e87 = p3_;
    let _e88 = p3_;
    let _e93 = p3_;
    p3_ = (_e93 + vec3(dot(_e87, (_e88.yzx + vec3(33.33f)))));
    let _e96 = p3_;
    let _e98 = p3_;
    let _e101 = p3_;
    return fract(((_e96.xx + _e98.yz) * _e101.zy));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p_1: f32;
    var asp: vec2<f32>;
    var q: vec2<f32>;
    var size: f32;
    var S: f32;
    var slope: vec2<f32>;
    var h: f32;
    var opened: f32;
    var splash: f32;
    var l: i32;
    var fl: f32;
    var g: vec2<f32>;
    var gi: vec2<f32>;
    var j: i32;
    var cell: vec2<f32>;
    var h1_: vec2<f32>;
    var param: vec2<f32>;
    var h2_: vec2<f32>;
    var param_1: vec2<f32>;
    var t0_: f32;
    var age: f32;
    var d: vec2<f32>;
    var dl: f32;
    var R: f32;
    var w: f32;
    var x: f32;
    var a: f32;
    var wave: f32;
    var soft: f32;
    var late: f32;
    var flash: f32;
    var crown: f32;
    var calm: f32;
    var heavy: f32;
    var tuv: vec2<f32>;
    var m: f32;
    var a_1: vec4<f32>;
    var param_2: vec2<f32>;
    var b: vec4<f32>;
    var param_3: vec2<f32>;
    var c: vec4<f32>;
    var n: vec3<f32>;
    var H: vec3<f32>;
    var glint: f32;
    var tilt: f32;
    var rest: f32;
    var light: f32;
    var local: vec4<f32>;

    let _e131 = uniforms.progress;
    p_1 = _e131;
    let _e133 = uniforms.ratio;
    asp = vec2<f32>(_e133, 1f);
    let _e135 = (*uv_2);
    let _e138 = asp;
    q = ((_e135 - vec2(0.5f)) * _e138);
    let _e141 = uniforms.dropSize;
    size = max(_e141, 0.1f);
    let _e143 = size;
    S = (0.17f * _e143);
    slope = vec2<f32>(0f, 0f);
    h = 0f;
    opened = 0f;
    splash = 0f;
    l = 0i;
    loop {
        let _e145 = l;
        if (_e145 < 3i) {
            let _e147 = l;
            fl = f32(_e147);
            let _e149 = q;
            let _e150 = S;
            let _e153 = fl;
            g = ((_e149 / vec2(_e150)) + (vec2<f32>(5.7f, 1.3f) * _e153));
            let _e156 = g;
            gi = floor(_e156);
            j = 0i;
            loop {
                let _e158 = j;
                if (_e158 < 9i) {
                    let _e160 = gi;
                    let _e161 = j;
                    let _e162 = f32(_e161);
                    let _e168 = j;
                    cell = (_e160 + vec2<f32>(((_e162 - (floor((_e162 / 3f)) * 3f)) - 1f), (floor(((f32(_e168) + 0.5f) / 3f)) - 1f)));
                    let _e176 = cell;
                    let _e177 = fl;
                    param = (_e176 + vec2((17f * _e177)));
                    let _e181 = hash22((&param));
                    h1_ = _e181;
                    let _e182 = cell;
                    let _e185 = fl;
                    param_1 = ((_e182 + vec2(53f)) + vec2((29f * _e185)));
                    let _e189 = hash22((&param_1));
                    h2_ = _e189;
                    let _e191 = h2_[0u];
                    let _e193 = h2_[1u];
                    t0_ = (0.01f + (0.82f * (mix(_e191, (0.25f + (0.5f * _e193)), 0.45f) - 0.11f)));
                    let _e200 = p_1;
                    let _e201 = t0_;
                    age = (_e200 - _e201);
                    let _e203 = age;
                    if (_e203 <= 0f) {
                        continue;
                    }
                    let _e205 = g;
                    let _e206 = cell;
                    let _e210 = h1_;
                    let _e213 = S;
                    d = ((((_e205 - _e206) - vec2(0.2f)) - (_e210 * 0.6f)) * _e213);
                    let _e215 = d;
                    dl = length(_e215);
                    let _e217 = S;
                    let _e219 = age;
                    R = ((_e217 * 1.15f) * (1f - exp((-(_e219) * 2.6f))));
                    let _e225 = size;
                    let _e227 = age;
                    let _e229 = size;
                    w = ((0.009f * _e225) + ((0.02f * _e227) * _e229));
                    let _e232 = dl;
                    let _e233 = R;
                    let _e235 = w;
                    x = ((_e232 - _e233) / _e235);
                    let _e237 = x;
                    let _e239 = x;
                    let _e243 = age;
                    let _e249 = h2_[1u];
                    let _e253 = age;
                    let _e256 = age;
                    a = ((((exp(((-(_e237) * _e239) * 0.45f)) * exp((-(_e243) * 7f))) * (0.55f + (0.45f * _e249))) * smoothstep(0f, 0.025f, _e253)) * (1f - smoothstep(0.3f, 0.4f, _e256)));
                    let _e260 = x;
                    wave = cos((_e260 * 2.2f));
                    let _e263 = a;
                    let _e264 = x;
                    let _e268 = x;
                    let _e270 = wave;
                    let _e274 = w;
                    let _e276 = d;
                    let _e278 = dl;
                    let _e282 = slope;
                    slope = (_e282 + ((_e276 * ((_e263 * ((-2.2f * sin((_e264 * 2.2f))) - ((0.9f * _e268) * _e270))) / _e274)) / vec2(max(_e278, 0.0001f))));
                    let _e284 = a;
                    let _e285 = wave;
                    let _e287 = h;
                    h = (_e287 + (_e284 * _e285));
                    let _e289 = w;
                    let _e291 = age;
                    let _e293 = S;
                    let _e296 = S;
                    soft = min(((0.6f * _e289) + ((0.5f * _e291) * _e293)), (0.2f * _e296));
                    let _e299 = t0_;
                    late = step(0.28f, _e299);
                    let _e301 = opened;
                    let _e302 = late;
                    let _e303 = soft;
                    let _e305 = soft;
                    let _e306 = dl;
                    let _e307 = R;
                    let _e308 = S;
                    let _e312 = w;
                    let _e317 = age;
                    opened = max(_e301, ((_e302 * (1f - smoothstep(-(_e303), _e305, ((_e306 - min(_e307, (0.8f * _e308))) + _e312)))) * smoothstep(0f, 0.04f, _e317)));
                    let _e321 = age;
                    let _e323 = age;
                    flash = (smoothstep(0f, 0.008f, _e321) * (1f - smoothstep(0.01f, 0.045f, _e323)));
                    let _e327 = size;
                    let _e329 = size;
                    let _e331 = age;
                    crown = ((0.004f * _e327) + ((0.2f * _e329) * _e331));
                    let _e334 = splash;
                    let _e335 = flash;
                    let _e336 = size;
                    let _e338 = dl;
                    let _e339 = crown;
                    splash = max(_e334, (_e335 * (1f - smoothstep(0f, (0.0035f * _e336), (abs((_e338 - _e339)) - 0.001f)))));
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e347 = j;
                    j = (_e347 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e349 = l;
            l = (_e349 + 1i);
        }
    }
    let _e351 = p_1;
    calm = (1f - smoothstep(0.76f, 1f, _e351));
    let _e354 = p_1;
    let _e356 = p_1;
    heavy = (smoothstep(0.15f, 0.45f, _e354) * (1f - smoothstep(0.5f, 0.8f, _e356)));
    let _e360 = calm;
    let _e361 = size;
    let _e363 = slope;
    slope = (_e363 * (_e360 * _e361));
    let _e365 = calm;
    let _e366 = h;
    h = (_e366 * _e365);
    let _e368 = (*uv_2);
    let _e369 = slope;
    let _e370 = heavy;
    let _e375 = uniforms.refraction;
    let _e377 = asp;
    tuv = (_e368 + (((_e369 * (0.00028f + (0.00022f * _e370))) * _e375) / _e377));
    let _e380 = tuv;
    let _e381 = vec2(2f);
    tuv = (vec2(1f) - abs((vec2(1f) - (_e380 - (floor((_e380 / _e381)) * _e381)))));
    let _e391 = opened;
    let _e392 = p_1;
    let _e393 = h;
    let _e397 = q[0u];
    let _e403 = q[1u];
    m = max(_e391, smoothstep(0.46f, 0.68f, ((_e392 + (0.03f * _e393)) + ((0.07f * sin(((5f * _e397) + 2f))) * sin(((6f * _e403) + 1f))))));
    let _e411 = tuv;
    param_2 = _e411;
    let _e412 = getFromColor((&param_2));
    a_1 = _e412;
    let _e413 = tuv;
    param_3 = _e413;
    let _e414 = getToColor((&param_3));
    b = _e414;
    let _e415 = a_1;
    let _e418 = a_1[3u];
    let _e419 = (_e415.xyz * _e418);
    let _e421 = a_1[3u];
    let _e426 = b;
    let _e429 = b[3u];
    let _e430 = (_e426.xyz * _e429);
    let _e432 = b[3u];
    let _e437 = m;
    c = mix(vec4<f32>(_e419.x, _e419.y, _e419.z, _e421), vec4<f32>(_e430.x, _e430.y, _e430.z, _e432), vec4(_e437));
    let _e440 = slope;
    let _e442 = (-(_e440) * 0.012f);
    n = normalize(vec3<f32>(_e442.x, _e442.y, 1f));
    H = vec3<f32>(-0.17538407f, 0.2505487f, 0.95208496f);
    let _e447 = n;
    let _e448 = H;
    glint = pow(max(dot(_e447, _e448), 0f), 60f);
    let _e452 = n;
    let _e454 = H;
    tilt = dot(_e452.xy, normalize(_e454.xy));
    let _e459 = uniforms.shine;
    let _e461 = tilt;
    let _e464 = c;
    let _e466 = (_e464.xyz * (1f + ((_e459 * 0.3f) * _e461)));
    c[0u] = _e466.x;
    c[1u] = _e466.y;
    c[2u] = _e466.z;
    let _e474 = H[2u];
    rest = pow(_e474, 60f);
    let _e477 = uniforms.shine;
    let _e478 = glint;
    let _e479 = rest;
    let _e483 = n;
    let _e488 = splash;
    let _e490 = calm;
    light = (_e477 * (((0.8f * clamp((_e478 - _e479), 0f, 1f)) * smoothstep(0.02f, 0.2f, length(_e483.xy))) + ((0.7f * _e488) * _e490)));
    let _e494 = light;
    let _e496 = c[3u];
    let _e497 = c;
    let _e503 = c;
    let _e505 = (_e503.xyz + ((vec3(_e496) - (_e497.xyz * 0.5f)) * _e494));
    c[0u] = _e505.x;
    c[1u] = _e505.y;
    c[2u] = _e505.z;
    let _e513 = c[3u];
    if (_e513 > 0f) {
        let _e515 = c;
        let _e518 = c[3u];
        let _e520 = (_e515.xyz / vec3(_e518));
        let _e522 = c[3u];
        local = vec4<f32>(_e520.x, _e520.y, _e520.z, _e522);
    } else {
        local = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e527 = local;
    return _e527;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.dropSize = params.drop_size;
    uniforms.refraction = params.refraction;
    uniforms.shine = params.shine;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
