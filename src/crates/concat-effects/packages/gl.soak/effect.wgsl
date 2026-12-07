// Adapted from gl-transitions@3.7.0 (Soak)
struct Params {
    center_x: f32,
    center_y: f32,
    see_through: f32,
    sag: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    center: vec2<f32>,
    seeThrough: f32,
    sag: f32,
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

fn mirror(v: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e68 = (*v);
    let _e69 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e68 - (floor((_e68 / _e69)) * _e69)))));
}

fn bowl(r: ptr<function, f32>, rr: ptr<function, f32>) -> f32 {
    var s: f32;

    let _e70 = (*r);
    let _e71 = (*rr);
    s = min((_e70 / _e71), 1f);
    let _e74 = s;
    let _e75 = s;
    let _e78 = s;
    let _e79 = s;
    return ((1f - (_e74 * _e75)) * (1f - (_e78 * _e79)));
}

fn ease(x: ptr<function, f32>) -> f32 {
    let _e68 = (*x);
    (*x) = clamp(_e68, 0f, 1f);
    let _e70 = (*x);
    let _e71 = (*x);
    let _e73 = (*x);
    return ((_e70 * _e71) * (3f - (2f * _e73)));
}

fn gl_hash(p: ptr<function, vec2<f32>>) -> f32 {
    var q: vec3<f32>;

    let _e69 = (*p);
    q = fract((_e69.xyx * 0.1031f));
    let _e73 = q;
    let _e74 = q;
    let _e79 = q;
    q = (_e79 + vec3(dot(_e73, (_e74.yzx + vec3(33.33f)))));
    let _e83 = q[0u];
    let _e85 = q[1u];
    let _e88 = q[2u];
    return fract(((_e83 + _e85) * _e88));
}

fn noise(p_1: ptr<function, vec2<f32>>) -> f32 {
    var i: vec2<f32>;
    var f: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;

    let _e74 = (*p_1);
    i = floor(_e74);
    let _e76 = (*p_1);
    f = fract(_e76);
    let _e78 = f;
    let _e79 = f;
    let _e81 = f;
    f = ((_e78 * _e79) * (vec2(3f) - (_e81 * 2f)));
    let _e86 = i;
    param = _e86;
    let _e87 = gl_hash((&param));
    let _e88 = i;
    param_1 = (_e88 + vec2<f32>(1f, 0f));
    let _e90 = gl_hash((&param_1));
    let _e92 = f[0u];
    let _e94 = i;
    param_2 = (_e94 + vec2<f32>(0f, 1f));
    let _e96 = gl_hash((&param_2));
    let _e97 = i;
    param_3 = (_e97 + vec2(1f));
    let _e100 = gl_hash((&param_3));
    let _e102 = f[0u];
    let _e105 = f[1u];
    return mix(mix(_e87, _e90, _e92), mix(_e96, _e100, _e102), _e105);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var R: vec2<f32>;
    var c: vec2<f32>;
    var P: vec2<f32>;
    var far: f32;
    var p_2: f32;
    var d: vec2<f32>;
    var r_1: f32;
    var dir: vec2<f32>;
    var local: vec2<f32>;
    var ragW: f32;
    var param_4: vec2<f32>;
    var param_5: vec2<f32>;
    var ragH: f32;
    var param_6: vec2<f32>;
    var param_7: vec2<f32>;
    var stain: f32;
    var param_8: f32;
    var rw: f32;
    var th: f32;
    var rh: f32;
    var rr_1: f32;
    var depth: f32;
    var param_9: f32;
    var param_10: f32;
    var droop: f32;
    var param_11: f32;
    var param_12: f32;
    var S: vec2<f32>;
    var i_1: i32;
    var param_13: f32;
    var param_14: f32;
    var outside: f32;
    var s_1: f32;
    var z: f32;
    var slope: f32;
    var from_: vec4<f32>;
    var param_15: vec2<f32>;
    var param_16: vec2<f32>;
    var to: vec4<f32>;
    var param_17: vec2<f32>;
    var wetEdge: f32;
    var wet: f32;
    var soak: f32;
    var n: vec2<f32>;
    var n0_: f32;
    var param_18: vec2<f32>;
    var cockle: f32;
    var param_19: vec2<f32>;
    var param_20: vec2<f32>;
    var paper: vec3<f32>;
    var tide: f32;
    var rim: f32;
    var param_21: f32;
    var sheet: vec4<f32>;
    var fall: f32;
    var zp: f32;
    var Sp: vec2<f32>;
    var inPlug: f32;
    var plug: vec4<f32>;
    var param_22: vec2<f32>;
    var param_23: vec2<f32>;
    var below: vec4<f32>;
    var param_24: f32;
    var hole: f32;

    let _e133 = uniforms.ratio;
    R = vec2<f32>(_e133, 1f);
    let _e136 = uniforms.center;
    let _e137 = R;
    c = (_e136 * _e137);
    let _e139 = (*uv_2);
    let _e140 = R;
    P = (_e139 * _e140);
    let _e142 = c;
    let _e143 = R;
    let _e144 = c;
    far = length(max(_e142, (_e143 - _e144)));
    let _e149 = uniforms.progress;
    p_2 = _e149;
    let _e150 = P;
    let _e151 = c;
    d = (_e150 - _e151);
    let _e153 = d;
    r_1 = length(_e153);
    let _e155 = r_1;
    if (_e155 > 0.00001f) {
        let _e157 = d;
        let _e158 = r_1;
        local = (_e157 / vec2(_e158));
    } else {
        local = vec2<f32>(1f, 0f);
    }
    let _e161 = local;
    dir = _e161;
    let _e162 = dir;
    param_4 = ((_e162 * 2.2f) + vec2(3.1f));
    let _e166 = noise((&param_4));
    let _e170 = dir;
    param_5 = ((_e170 * 7f) + vec2(9f));
    let _e174 = noise((&param_5));
    ragW = ((1f + (0.35f * (_e166 - 0.5f))) + (0.12f * (_e174 - 0.5f)));
    let _e178 = dir;
    param_6 = ((_e178 * 2.6f) + vec2(5.7f));
    let _e182 = noise((&param_6));
    let _e186 = dir;
    param_7 = ((_e186 * 6f) + vec2(1.3f));
    let _e190 = noise((&param_7));
    ragH = ((1f + (0.3f * (_e182 - 0.5f))) + (0.12f * (_e190 - 0.5f)));
    let _e194 = far;
    let _e196 = p_2;
    param_8 = (_e196 / 0.7f);
    let _e198 = ease((&param_8));
    stain = ((1.35f * _e194) * _e198);
    let _e200 = stain;
    let _e201 = ragW;
    rw = (_e200 * _e201);
    let _e203 = p_2;
    th = clamp(((_e203 - 0.3f) / 0.7f), 0f, 1f);
    let _e207 = far;
    let _e209 = th;
    let _e212 = ragH;
    rh = (((1.3f * _e207) * pow(_e209, 1.3f)) * _e212);
    let _e214 = stain;
    rr_1 = max((0.8f * _e214), 0.001f);
    let _e218 = uniforms.sag;
    let _e220 = rr_1;
    let _e223 = p_2;
    param_9 = (_e223 / 0.3f);
    let _e225 = ease((&param_9));
    let _e227 = th;
    param_10 = (_e227 / 0.15f);
    let _e229 = ease((&param_10));
    depth = ((((_e218 * 0.6f) * min(_e220, 0.5f)) * _e225) * (1f - _e229));
    let _e233 = uniforms.sag;
    let _e235 = th;
    param_11 = (_e235 / 0.06f);
    let _e237 = ease((&param_11));
    let _e239 = th;
    param_12 = (_e239 / 0.9f);
    let _e241 = ease((&param_12));
    let _e244 = r_1;
    let _e245 = rh;
    droop = ((((_e233 * 0.3f) * _e237) * (1f - _e241)) * exp((-(max((_e244 - _e245), 0f)) / 0.06f)));
    let _e252 = P;
    S = _e252;
    i_1 = 0i;
    loop {
        let _e253 = i_1;
        if (_e253 < 3i) {
            let _e255 = c;
            let _e256 = d;
            let _e257 = depth;
            let _e258 = S;
            let _e259 = c;
            param_13 = length((_e258 - _e259));
            let _e262 = rr_1;
            param_14 = _e262;
            let _e263 = bowl((&param_13), (&param_14));
            let _e266 = droop;
            S = (_e255 + ((_e256 * ((1.6f + (_e257 * _e263)) + _e266)) / vec2(1.6f)));
            continue;
        } else {
            break;
        }
        continuing {
            let _e272 = i_1;
            i_1 = (_e272 + 1i);
        }
    }
    let _e274 = r_1;
    let _e275 = rh;
    outside = clamp((((_e274 - _e275) * 300f) + 1f), 0f, 1f);
    let _e280 = r_1;
    let _e281 = rr_1;
    s_1 = min((_e280 / _e281), 1f);
    let _e284 = depth;
    let _e285 = s_1;
    let _e286 = s_1;
    let _e290 = s_1;
    let _e291 = s_1;
    let _e295 = droop;
    z = (((_e284 * (1f - (_e285 * _e286))) * (1f - (_e290 * _e291))) + _e295);
    let _e297 = depth;
    let _e299 = s_1;
    let _e301 = s_1;
    let _e302 = s_1;
    let _e306 = rr_1;
    let _e308 = droop;
    let _e310 = outside;
    slope = (((((4f * _e297) * _e299) * (1f - (_e301 * _e302))) / _e306) + ((_e308 / 0.06f) * _e310));
    let _e313 = S;
    let _e314 = R;
    param_15 = (_e313 / _e314);
    let _e316 = mirror((&param_15));
    param_16 = _e316;
    let _e317 = getFromColor((&param_16));
    from_ = _e317;
    let _e318 = (*uv_2);
    param_17 = _e318;
    let _e319 = getToColor((&param_17));
    to = _e319;
    let _e320 = rw;
    let _e321 = S;
    let _e322 = c;
    wetEdge = (_e320 - length((_e321 - _e322)));
    let _e326 = wetEdge;
    wet = clamp((_e326 * 300f), 0f, 1f);
    let _e329 = wetEdge;
    soak = smoothstep(0f, 0.2f, _e329);
    let _e331 = S;
    n = (_e331 * 14f);
    let _e333 = n;
    param_18 = _e333;
    let _e334 = noise((&param_18));
    n0_ = _e334;
    let _e335 = n;
    param_19 = (_e335 - vec2<f32>(0.3f, 0f));
    let _e337 = noise((&param_19));
    let _e338 = n0_;
    let _e340 = n;
    param_20 = (_e340 - vec2<f32>(0f, 0.3f));
    let _e342 = noise((&param_20));
    let _e343 = n0_;
    let _e347 = soak;
    cockle = ((((_e337 - _e338) - (_e342 - _e343)) * 0.7f) * _e347);
    let _e349 = from_;
    let _e351 = wet;
    let _e354 = soak;
    let _e357 = cockle;
    paper = (_e349.xyz * (((1f - (0.18f * _e351)) - (0.1f * _e354)) + _e357));
    let _e360 = paper;
    let _e361 = to;
    let _e365 = uniforms.seeThrough;
    let _e366 = soak;
    paper = mix(_e360, (_e361.xyz * 0.85f), vec3((_e365 * _e366)));
    let _e370 = wetEdge;
    tide = (_e370 / 0.012f);
    let _e372 = tide;
    let _e374 = tide;
    let _e378 = wet;
    let _e381 = paper;
    paper = (_e381 * (1f - ((0.3f * exp((-(_e372) * _e374))) * _e378)));
    let _e383 = z;
    let _e386 = slope;
    let _e388 = dir;
    let _e393 = paper;
    paper = (_e393 * clamp(((1f - (0.8f * _e383)) + ((0.35f * _e386) * dot(_e388, vec2<f32>(-0.6f, 0.8f)))), 0.3f, 1.15f));
    let _e395 = r_1;
    let _e396 = rh;
    let _e400 = outside;
    let _e402 = th;
    param_21 = (_e402 / 0.02f);
    let _e404 = ease((&param_21));
    rim = (((1f - smoothstep(0f, 0.012f, (_e395 - _e396))) * _e400) * _e404);
    let _e406 = paper;
    let _e407 = rim;
    paper = mix(_e406, vec3<f32>(0.93f, 0.91f, 0.86f), vec3((0.75f * _e407)));
    let _e411 = paper;
    let _e413 = from_[3u];
    let _e415 = to[3u];
    let _e417 = uniforms.seeThrough;
    let _e418 = soak;
    sheet = vec4<f32>(_e411.x, _e411.y, _e411.z, mix(_e413, _e415, (_e417 * _e418)));
    let _e425 = p_2;
    fall = clamp(((_e425 - 0.3f) / 0.35f), 0f, 1f);
    let _e429 = depth;
    let _e430 = fall;
    let _e432 = fall;
    zp = (_e429 + ((6f * _e430) * _e432));
    let _e435 = c;
    let _e436 = d;
    let _e437 = zp;
    Sp = (_e435 + ((_e436 * (1.6f + _e437)) / vec2(1.6f)));
    let _e443 = ragH;
    let _e445 = fall;
    let _e449 = Sp;
    let _e450 = c;
    let _e456 = fall;
    inPlug = (clamp(((((0.16f * _e443) * (1f - (0.1f * _e445))) - length((_e449 - _e450))) * 300f), 0f, 1f) * (1f - _e456));
    let _e459 = Sp;
    let _e460 = R;
    param_22 = (_e459 / _e460);
    let _e462 = mirror((&param_22));
    param_23 = _e462;
    let _e463 = getFromColor((&param_23));
    plug = _e463;
    let _e464 = plug;
    let _e466 = (_e464.xyz * 0.72f);
    let _e468 = plug[3u];
    let _e473 = to;
    let _e475 = (_e473.xyz * 0.85f);
    let _e477 = to[3u];
    let _e483 = uniforms.seeThrough;
    plug = mix(vec4<f32>(_e466.x, _e466.y, _e466.z, _e468), vec4<f32>(_e475.x, _e475.y, _e475.z, _e477), vec4(_e483));
    let _e486 = depth;
    let _e489 = fall;
    let _e493 = plug;
    let _e495 = (_e493.xyz * ((1f - (0.8f * _e486)) * (1f - (0.6f * _e489))));
    plug[0u] = _e495.x;
    plug[1u] = _e495.y;
    plug[2u] = _e495.z;
    let _e502 = to;
    let _e503 = plug;
    let _e504 = inPlug;
    let _e505 = th;
    param_24 = (_e505 / 0.02f);
    let _e507 = ease((&param_24));
    below = mix(_e502, _e503, vec4((_e504 * _e507)));
    let _e511 = rh;
    let _e512 = r_1;
    let _e519 = th;
    let _e523 = below;
    let _e525 = (_e523.xyz * (1f - ((0.35f * exp((-(max((_e511 - _e512), 0f)) / 0.05f))) * (1f - _e519))));
    below[0u] = _e525.x;
    below[1u] = _e525.y;
    below[2u] = _e525.z;
    let _e532 = rh;
    let _e533 = r_1;
    hole = clamp(((_e532 - _e533) * 300f), 0f, 1f);
    let _e537 = sheet;
    let _e538 = below;
    let _e539 = hole;
    return mix(_e537, _e538, vec4(_e539));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.center = vec2<f32>(params.center_x, params.center_y);
    uniforms.seeThrough = params.see_through;
    uniforms.sag = params.sag;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
