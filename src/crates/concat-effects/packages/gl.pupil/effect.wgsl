// Adapted from gl-transitions@3.7.0 (Pupil)
struct Params {
    size: f32,
    pinpoint: f32,
    fibers: f32,
    sclera: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    size: f32,
    pinpoint: f32,
    fibers: f32,
    sclera: vec4<f32>,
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
    let _e123 = (*v);
    let _e124 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e123 - (floor((_e123 / _e124)) * _e124)))));
}

fn pictures(uv_2: ptr<function, vec2<f32>>, k: ptr<function, f32>) -> vec4<f32> {
    var a: vec4<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var b: vec4<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;

    let _e130 = (*uv_2);
    param = _e130;
    let _e131 = mirror((&param));
    param_1 = _e131;
    let _e132 = getFromColor((&param_1));
    a = _e132;
    let _e133 = (*uv_2);
    param_2 = _e133;
    let _e134 = mirror((&param_2));
    param_3 = _e134;
    let _e135 = getToColor((&param_3));
    b = _e135;
    let _e136 = a;
    let _e139 = a[3u];
    let _e140 = (_e136.xyz * _e139);
    let _e142 = a[3u];
    let _e147 = b;
    let _e150 = b[3u];
    let _e151 = (_e147.xyz * _e150);
    let _e153 = b[3u];
    let _e158 = (*k);
    return mix(vec4<f32>(_e140.x, _e140.y, _e140.z, _e142), vec4<f32>(_e151.x, _e151.y, _e151.z, _e153), vec4(_e158));
}

fn gl_hash(p: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e124 = (*p);
    p3_ = fract((_e124.xyx * 0.1031f));
    let _e128 = p3_;
    let _e129 = p3_;
    let _e134 = p3_;
    p3_ = (_e134 + vec3(dot(_e128, (_e129.yzx + vec3(33.33f)))));
    let _e138 = p3_[0u];
    let _e140 = p3_[1u];
    let _e143 = p3_[2u];
    return fract(((_e138 + _e140) * _e143));
}

fn noise(p_1: ptr<function, vec2<f32>>, n: ptr<function, f32>) -> f32 {
    var i: vec2<f32>;
    var f: vec2<f32>;
    var x0_: f32;
    var x1_: f32;
    var param_4: vec2<f32>;
    var param_5: vec2<f32>;
    var param_6: vec2<f32>;
    var param_7: vec2<f32>;

    let _e132 = (*p_1);
    i = floor(_e132);
    let _e134 = (*p_1);
    let _e135 = i;
    f = (_e134 - _e135);
    let _e137 = f;
    let _e138 = f;
    let _e140 = f;
    f = ((_e137 * _e138) * (vec2(3f) - (_e140 * 2f)));
    let _e146 = i[0u];
    let _e147 = (*n);
    let _e148 = (*n);
    let _e150 = i[0u];
    x0_ = (_e146 - (_e147 * step(_e148, _e150)));
    let _e155 = i[0u];
    let _e157 = (*n);
    let _e158 = (*n);
    let _e160 = i[0u];
    x1_ = ((_e155 + 1f) - (_e157 * step(_e158, (_e160 + 1f))));
    let _e165 = x0_;
    let _e167 = i[1u];
    param_4 = vec2<f32>(_e165, _e167);
    let _e169 = gl_hash((&param_4));
    let _e170 = x1_;
    let _e172 = i[1u];
    param_5 = vec2<f32>(_e170, _e172);
    let _e174 = gl_hash((&param_5));
    let _e176 = f[0u];
    let _e178 = x0_;
    let _e180 = i[1u];
    param_6 = vec2<f32>(_e178, (_e180 + 1f));
    let _e183 = gl_hash((&param_6));
    let _e184 = x1_;
    let _e186 = i[1u];
    param_7 = vec2<f32>(_e184, (_e186 + 1f));
    let _e189 = gl_hash((&param_7));
    let _e191 = f[0u];
    let _e194 = f[1u];
    return mix(mix(_e169, _e174, _e176), mix(_e183, _e189, _e191), _e194);
}

fn turn(v_1: ptr<function, vec2<f32>>) -> f32 {
    var w: vec2<f32>;
    var z: f32;
    var z2_: f32;
    var a_1: f32;
    var local: f32;
    var local_1: f32;
    var local_2: f32;

    let _e130 = (*v_1);
    w = abs(_e130);
    let _e133 = w[0u];
    let _e135 = w[1u];
    let _e138 = w[0u];
    let _e140 = w[1u];
    z = (min(_e133, _e135) / max(max(_e138, _e140), 0.000001f));
    let _e144 = z;
    let _e145 = z;
    z2_ = (_e144 * _e145);
    let _e147 = z;
    let _e148 = z2_;
    let _e149 = z2_;
    let _e150 = z2_;
    let _e151 = z2_;
    let _e152 = z2_;
    a_1 = (_e147 * (0.99997723f + (_e148 * (-0.33262348f + (_e149 * (0.19354346f + (_e150 * (-0.11643287f + (_e151 * (0.05265332f - (0.0117212f * _e152)))))))))));
    let _e165 = w[1u];
    let _e167 = w[0u];
    if (_e165 > _e167) {
        let _e169 = a_1;
        local = (1.5707964f - _e169);
    } else {
        let _e171 = a_1;
        local = _e171;
    }
    let _e172 = local;
    a_1 = _e172;
    let _e174 = (*v_1)[0u];
    if (_e174 < 0f) {
        let _e176 = a_1;
        local_1 = (3.1415927f - _e176);
    } else {
        let _e178 = a_1;
        local_1 = _e178;
    }
    let _e179 = local_1;
    a_1 = _e179;
    let _e181 = (*v_1)[1u];
    if (_e181 < 0f) {
        let _e183 = a_1;
        local_2 = (6.2831855f - _e183);
    } else {
        let _e185 = a_1;
        local_2 = _e185;
    }
    let _e186 = local_2;
    a_1 = _e186;
    let _e187 = a_1;
    return (_e187 / 6.2831855f);
}

fn gl_transition(uv_3: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p_2: f32;
    var asp: vec2<f32>;
    var q: vec2<f32>;
    var side: f32;
    var Rmax: f32;
    var sz: f32;
    var pin: f32;
    var shut: f32;
    var mid: f32;
    var swap: f32;
    var R: f32;
    var tw: f32;
    var gaze: vec2<f32>;
    var d: vec2<f32>;
    var r: f32;
    var dir: vec2<f32>;
    var th: f32;
    var param_8: vec2<f32>;
    var ruff: f32;
    var param_9: vec2<f32>;
    var param_10: f32;
    var param_11: vec2<f32>;
    var param_12: f32;
    var Rp: f32;
    var Ri: f32;
    var s: f32;
    var dilated: f32;
    var tone4_: vec4<f32>;
    var i_1: i32;
    var k_1: f32;
    var param_13: vec2<f32>;
    var param_14: f32;
    var tone: vec3<f32>;
    var local_3: vec3<f32>;
    var wob: f32;
    var param_15: vec2<f32>;
    var param_16: f32;
    var f1_: f32;
    var param_17: vec2<f32>;
    var param_18: f32;
    var f2_: f32;
    var param_19: vec2<f32>;
    var param_20: f32;
    var f3_: f32;
    var param_21: vec2<f32>;
    var param_22: f32;
    var strand: f32;
    var fib: f32;
    var coll: f32;
    var param_23: vec2<f32>;
    var param_24: f32;
    var cx: f32;
    var ridge: f32;
    var pit: f32;
    var param_25: vec2<f32>;
    var param_26: f32;
    var zone: f32;
    var crypt: f32;
    var brink: f32;
    var wave: f32;
    var param_27: vec2<f32>;
    var param_28: f32;
    var furrow: f32;
    var param_29: vec2<f32>;
    var param_30: f32;
    var lum: f32;
    var iris: vec3<f32>;
    var deep: f32;
    var toLight: vec2<f32>;
    var out1_: f32;
    var white: vec3<f32>;
    var eye: vec4<f32>;
    var f_1: f32;
    var scale: f32;
    var rr: f32;
    var bulge: f32;
    var seen: vec4<f32>;
    var param_31: vec2<f32>;
    var param_32: f32;
    var soft: f32;
    var c: vec4<f32>;
    var w_1: vec2<f32>;
    var wr: f32;
    var wd: vec2<f32>;
    var across: f32;
    var box: vec2<f32>;
    var ab: vec2<f32>;
    var corner: f32;
    var win: f32;
    var shown: f32;
    var shine: vec4<f32>;
    var param_33: vec2<f32>;
    var param_34: f32;
    var low: f32;
    var light: vec3<f32>;
    var lid: vec2<f32>;
    var local_4: vec4<f32>;

    let _e221 = uniforms.progress;
    p_2 = _e221;
    let _e223 = uniforms.ratio;
    asp = vec2<f32>(_e223, 1f);
    let _e225 = (*uv_3);
    let _e228 = asp;
    q = ((_e225 - vec2(0.5f)) * _e228);
    let _e231 = uniforms.ratio;
    side = min(_e231, 1f);
    let _e233 = asp;
    Rmax = ((0.5f * length(_e233)) * 1.08f);
    let _e238 = uniforms.size;
    let _e240 = side;
    sz = (max(_e238, 0.1f) * _e240);
    let _e243 = uniforms.pinpoint;
    let _e245 = side;
    pin = (clamp(_e243, 0.01f, 0.4f) * _e245);
    let _e247 = p_2;
    let _e249 = p_2;
    shut = (smoothstep(0f, 0.46f, _e247) * (1f - smoothstep(0.5f, 1f, _e249)));
    let _e253 = p_2;
    let _e255 = p_2;
    mid = (smoothstep(0f, 0.3f, _e253) * (1f - smoothstep(0.7f, 1f, _e255)));
    let _e259 = p_2;
    swap = smoothstep(0.4f, 0.56f, _e259);
    let _e261 = Rmax;
    let _e263 = pin;
    let _e265 = shut;
    R = exp(mix(log(_e261), log(_e263), _e265));
    let _e268 = p_2;
    tw = ((_e268 - 0.48f) / 0.12f);
    let _e271 = mid;
    let _e273 = p_2;
    let _e277 = tw;
    let _e279 = tw;
    let _e284 = R;
    R = (_e284 * (1f + (((0.09f * _e271) * sin((_e273 * 40f))) * exp((-(_e277) * _e279)))));
    let _e286 = side;
    let _e288 = p_2;
    let _e293 = mid;
    gaze = (((vec2<f32>(0.07f, 0.03f) * _e286) * sin((vec2<f32>(2f, 4f) * (_e288 * 3.1415927f)))) * _e293);
    let _e295 = q;
    let _e296 = gaze;
    let _e297 = R;
    let _e298 = side;
    d = (_e295 - (_e296 * (1f - smoothstep(0.3f, 0.9f, (_e297 / _e298)))));
    let _e304 = d;
    r = length(_e304);
    let _e306 = d;
    let _e307 = r;
    dir = (_e306 / vec2(max(_e307, 0.00001f)));
    let _e311 = d;
    param_8 = _e311;
    let _e312 = turn((&param_8));
    th = _e312;
    let _e313 = th;
    param_9 = vec2<f32>((_e313 * 54f), 2f);
    param_10 = 54f;
    let _e316 = noise((&param_9), (&param_10));
    let _e317 = th;
    param_11 = vec2<f32>((_e317 * 130f), 5f);
    param_12 = 130f;
    let _e320 = noise((&param_11), (&param_12));
    ruff = ((_e316 + (0.5f * _e320)) - 0.75f);
    let _e324 = R;
    let _e325 = mid;
    let _e327 = ruff;
    Rp = (_e324 * (1f + ((0.07f * _e325) * _e327)));
    let _e331 = sz;
    let _e332 = sz;
    let _e334 = R;
    let _e336 = R;
    Ri = sqrt(((_e331 * _e332) + ((1.9f * _e334) * _e336)));
    let _e340 = r;
    let _e341 = Rp;
    let _e343 = Ri;
    let _e344 = Rp;
    s = clamp(((_e340 - _e341) / (_e343 - _e344)), 0f, 1f);
    let _e348 = R;
    let _e349 = side;
    dilated = smoothstep(0.1f, 0.5f, (_e348 / _e349));
    tone4_ = vec4<f32>(0f, 0f, 0f, 0f);
    i_1 = 0i;
    loop {
        let _e352 = i_1;
        if (_e352 < 4i) {
            let _e354 = i_1;
            k_1 = ((f32(_e354) + 0.5f) / 4f);
            let _e358 = dir;
            let _e359 = side;
            let _e361 = asp;
            let _e363 = k_1;
            let _e366 = s;
            param_13 = (vec2(0.5f) + (((_e358 * _e359) / _e361) * ((0.12f + (0.34f * _e363)) + (0.1f * _e366))));
            let _e372 = swap;
            param_14 = _e372;
            let _e373 = pictures((&param_13), (&param_14));
            let _e375 = tone4_;
            tone4_ = (_e375 + (_e373 * 0.25f));
            continue;
        } else {
            break;
        }
        continuing {
            let _e377 = i_1;
            i_1 = (_e377 + 1i);
        }
    }
    let _e380 = tone4_[3u];
    if (_e380 > 0f) {
        let _e382 = tone4_;
        let _e385 = tone4_[3u];
        local_3 = (_e382.xyz / vec3(_e385));
    } else {
        local_3 = vec3<f32>(0f, 0f, 0f);
    }
    let _e388 = local_3;
    tone = _e388;
    let _e389 = th;
    let _e391 = s;
    param_15 = vec2<f32>((_e389 * 20f), (_e391 * 3f));
    param_16 = 20f;
    let _e394 = noise((&param_15), (&param_16));
    wob = (1.1f * _e394);
    let _e396 = th;
    let _e398 = wob;
    let _e401 = s;
    param_17 = vec2<f32>(((_e396 * 120f) + (_e398 * 1.6f)), (_e401 * 2.4f));
    param_18 = 120f;
    let _e404 = noise((&param_17), (&param_18));
    f1_ = _e404;
    let _e405 = th;
    let _e407 = wob;
    let _e410 = s;
    param_19 = vec2<f32>(((_e405 * 300f) + (_e407 * 2.5f)), ((_e410 * 4f) + 9f));
    param_20 = 300f;
    let _e414 = noise((&param_19), (&param_20));
    f2_ = _e414;
    let _e415 = th;
    let _e417 = wob;
    let _e419 = s;
    param_21 = vec2<f32>(((_e415 * 44f) + _e417), ((_e419 * 1.5f) + 4f));
    param_22 = 44f;
    let _e423 = noise((&param_21), (&param_22));
    f3_ = _e423;
    let _e424 = f1_;
    let _e425 = r;
    f1_ = mix(0.5f, _e424, smoothstep(0.02f, 0.08f, _e425));
    let _e428 = f2_;
    let _e429 = r;
    f2_ = mix(0.5f, _e428, smoothstep(0.04f, 0.16f, _e429));
    let _e432 = f1_;
    strand = (1f - abs(((2f * _e432) - 1f)));
    let _e437 = strand;
    let _e439 = strand;
    let _e441 = f2_;
    let _e444 = f3_;
    fib = ((((0.45f * _e437) * _e439) + (0.3f * _e441)) + (0.45f * _e444));
    let _e447 = th;
    param_23 = vec2<f32>((_e447 * 30f), 1f);
    param_24 = 30f;
    let _e450 = noise((&param_23), (&param_24));
    let _e454 = f3_;
    coll = ((0.28f + (0.11f * (_e450 - 0.5f))) + (0.04f * (_e454 - 0.5f)));
    let _e458 = s;
    let _e459 = coll;
    cx = ((_e458 - _e459) / 0.035f);
    let _e462 = cx;
    let _e464 = cx;
    ridge = exp((-(_e462) * _e464));
    let _e467 = th;
    let _e469 = wob;
    let _e472 = s;
    param_25 = vec2<f32>(((_e467 * 42f) + (0.5f * _e469)), ((_e472 * 6f) + 17f));
    param_26 = 42f;
    let _e476 = noise((&param_25), (&param_26));
    pit = _e476;
    let _e477 = coll;
    let _e478 = coll;
    let _e480 = s;
    let _e482 = s;
    zone = (smoothstep(_e477, (_e478 + 0.08f), _e480) * (1f - smoothstep(0.55f, 0.85f, _e482)));
    let _e486 = pit;
    let _e488 = zone;
    crypt = (smoothstep(0.6f, 0.76f, _e486) * _e488);
    let _e490 = pit;
    let _e492 = pit;
    let _e496 = zone;
    brink = ((smoothstep(0.48f, 0.6f, _e490) * (1f - smoothstep(0.6f, 0.7f, _e492))) * _e496);
    let _e498 = s;
    let _e499 = th;
    param_27 = vec2<f32>((_e499 * 12f), 8f);
    param_28 = 12f;
    let _e502 = noise((&param_27), (&param_28));
    wave = (7.3f * (_e498 + (0.03f * _e502)));
    let _e506 = wave;
    let _e509 = s;
    let _e512 = th;
    let _e514 = wave;
    param_29 = vec2<f32>((_e512 * 9f), (floor(_e514) + 3f));
    param_30 = 9f;
    let _e518 = noise((&param_29), (&param_30));
    furrow = ((sin((6.2831855f * _e506)) * smoothstep(0.45f, 0.62f, _e509)) * _e518);
    let _e520 = tone;
    lum = dot(_e520, vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e522 = lum;
    let _e524 = tone;
    let _e529 = lum;
    iris = ((max(mix(vec3(_e522), _e524, vec3(1.6f)), vec3(0f)) / vec3((0.75f + (0.45f * _e529)))) + vec3(0.05f));
    let _e536 = iris;
    iris = (_e536 * 1.3f);
    let _e539 = iris[0u];
    let _e541 = iris[1u];
    let _e544 = iris[2u];
    let _e548 = iris;
    iris = (_e548 / vec3((1f + (0.6f * max(max(_e539, _e541), _e544)))));
    let _e552 = uniforms.fibers;
    let _e553 = mid;
    deep = (_e552 * (0.3f + (0.7f * _e553)));
    let _e557 = fib;
    let _e560 = deep;
    let _e562 = iris;
    iris = (_e562 * mix(1f, (0.3f + (1.25f * _e557)), _e560));
    let _e564 = deep;
    let _e566 = crypt;
    let _e569 = iris;
    iris = (_e569 * (1f - ((0.42f * _e564) * _e566)));
    let _e571 = deep;
    let _e573 = brink;
    let _e576 = iris;
    iris = (_e576 * (1f + ((0.35f * _e571) * _e573)));
    let _e578 = deep;
    let _e580 = furrow;
    let _e582 = dilated;
    let _e587 = iris;
    iris = (_e587 * (1f - (((0.22f * _e578) * _e580) * (0.35f + (0.65f * _e582)))));
    let _e589 = iris;
    let _e590 = iris;
    let _e592 = coll;
    let _e594 = coll;
    let _e596 = s;
    iris = mix(_e589, (_e590 * vec3<f32>(1.3f, 1.05f, 0.75f)), vec3((1f - smoothstep((_e592 - 0.05f), (_e594 + 0.1f), _e596))));
    let _e601 = ridge;
    let _e603 = fib;
    let _e605 = tone;
    let _e609 = iris;
    iris = (_e609 + ((_e605 + vec3(0.2f)) * ((_e601 * 0.22f) * _e603)));
    let _e611 = s;
    let _e612 = f1_;
    let _e618 = iris;
    iris = (_e618 * mix(0.22f, 1f, smoothstep(0f, 0.13f, (_e611 + (0.04f * (_e612 - 0.5f))))));
    let _e620 = s;
    let _e621 = fib;
    let _e628 = iris;
    iris = (_e628 * (1f - (0.8f * smoothstep(0.76f, 1f, (_e620 + (0.1f * (_e621 - 0.55f)))))));
    toLight = vec2<f32>(-0.5547f, 0.8321f);
    let _e630 = dir;
    let _e631 = toLight;
    let _e634 = s;
    let _e638 = iris;
    iris = (_e638 * (1f - ((0.4f * dot(_e630, _e631)) * smoothstep(0.1f, 0.6f, _e634))));
    let _e640 = r;
    let _e641 = Ri;
    let _e643 = side;
    out1_ = ((_e640 - _e641) / _e643);
    let _e646 = uniforms.sclera;
    let _e648 = tone;
    let _e652 = tone4_[3u];
    let _e657 = out1_;
    white = ((_e646.xyz * mix(vec3<f32>(1f, 1f, 1f), (_e648 + vec3(0.35f)), vec3((0.25f * _e652)))) * (vec3(1f) - (vec3<f32>(0f, 0.1f, 0.1f) * smoothstep(0.1f, 0.6f, _e657))));
    let _e663 = out1_;
    let _e667 = out1_;
    let _e674 = white;
    white = (_e674 * ((1f - (0.4f * smoothstep(0.1f, 0.6f, _e663))) - (0.4f * exp((-(max(_e667, 0f)) * 18f)))));
    let _e676 = iris;
    let _e678 = tone4_[3u];
    let _e679 = (_e676 * _e678);
    let _e681 = tone4_[3u];
    let _e686 = white;
    let _e689 = uniforms.sclera[3u];
    let _e690 = (_e686 * _e689);
    let _e693 = uniforms.sclera[3u];
    let _e698 = out1_;
    eye = mix(vec4<f32>(_e679.x, _e679.y, _e679.z, _e681), vec4<f32>(_e690.x, _e690.y, _e690.z, _e693), vec4(smoothstep(-0.02f, 0.05f, _e698)));
    let _e702 = side;
    f_1 = (0.5f * _e702);
    let _e704 = f_1;
    let _e705 = R;
    let _e710 = f_1;
    let _e711 = Rmax;
    scale = (pow((1f + pow((_e704 / _e705), 8f)), 0.125f) / pow((1f + pow((_e710 / _e711), 8f)), 0.125f));
    let _e717 = r;
    let _e718 = R;
    rr = min((_e717 / _e718), 1f);
    let _e721 = rr;
    let _e722 = rr;
    let _e726 = shut;
    bulge = (1f - ((0.3f * (1f - (_e721 * _e722))) * smoothstep(0f, 0.5f, _e726)));
    let _e730 = d;
    let _e731 = asp;
    let _e733 = scale;
    let _e735 = bulge;
    param_31 = (vec2(0.5f) + (((_e730 / _e731) * _e733) * _e735));
    let _e739 = swap;
    param_32 = _e739;
    let _e740 = pictures((&param_31), (&param_32));
    seen = _e740;
    let _e741 = shut;
    let _e744 = rr;
    let _e748 = seen;
    let _e750 = (_e748.xyz * (1f - ((0.75f * smoothstep(0f, 0.4f, _e741)) * smoothstep(0.45f, 1f, _e744))));
    seen[0u] = _e750.x;
    seen[1u] = _e750.y;
    seen[2u] = _e750.z;
    let _e757 = R;
    soft = min(0.006f, (0.1f * _e757));
    let _e760 = seen;
    let _e761 = eye;
    let _e762 = soft;
    let _e764 = soft;
    let _e765 = r;
    let _e766 = Rp;
    c = mix(_e760, _e761, vec4(smoothstep(-(_e762), _e764, (_e765 - _e766))));
    let _e771 = d;
    let _e772 = gaze;
    w_1 = (_e771 + (_e772 * 0.6f));
    let _e775 = w_1;
    wr = length(_e775);
    let _e777 = w_1;
    let _e778 = wr;
    wd = (_e777 / vec2(max(_e778, 0.00001f)));
    let _e783 = wd[0u];
    let _e785 = toLight[1u];
    let _e788 = wd[1u];
    let _e790 = toLight[0u];
    across = ((_e783 * _e785) - (_e788 * _e790));
    let _e793 = across;
    let _e795 = wr;
    let _e796 = sz;
    box = vec2<f32>((_e793 / 0.36f), (((_e795 / _e796) - 0.56f) / 0.16f));
    let _e801 = box;
    ab = abs(_e801);
    let _e804 = ab[0u];
    let _e806 = ab[0u];
    let _e809 = ab[0u];
    let _e812 = ab[0u];
    let _e815 = ab[1u];
    let _e817 = ab[1u];
    let _e820 = ab[1u];
    let _e823 = ab[1u];
    corner = pow(((((_e804 * _e806) * _e809) * _e812) + (((_e815 * _e817) * _e820) * _e823)), 0.25f);
    let _e827 = corner;
    let _e830 = wd;
    let _e831 = toLight;
    win = ((1f - smoothstep(0.55f, 1f, _e827)) * step(0f, dot(_e830, _e831)));
    let _e835 = mid;
    let _e836 = R;
    let _e837 = sz;
    shown = (_e835 * (1f - smoothstep(0.35f, 0.9f, (_e836 / _e837))));
    let _e842 = box;
    let _e846 = swap;
    param_33 = (vec2(0.5f) + (vec2<f32>(0.06f, 0.42f) * _e842));
    param_34 = (1f - _e846);
    let _e848 = pictures((&param_33), (&param_34));
    shine = _e848;
    let _e849 = w_1;
    let _e850 = toLight;
    let _e852 = sz;
    let _e855 = sz;
    low = length(((_e849 + ((_e850 * 0.68f) * _e852)) / vec2(_e855)));
    let _e859 = win;
    let _e861 = shine[3u];
    let _e863 = shine;
    let _e870 = box[1u];
    light = (((vec3((0.3f * _e861)) + (_e863.xyz * 0.55f)) * _e859) * (0.75f + (0.25f * _e870)));
    let _e874 = low;
    let _e876 = low;
    let _e881 = tone4_;
    let _e884 = tone4_[3u];
    let _e889 = light;
    light = (_e889 + ((_e881.xyz + vec3((0.3f * _e884))) * (0.14f * exp(((-(_e874) * _e876) * 26f)))));
    let _e891 = shown;
    let _e892 = light;
    let _e895 = c[3u];
    let _e896 = c;
    let _e902 = c;
    let _e904 = (_e902.xyz + ((_e892 * _e891) * (vec3(_e895) - (_e896.xyz * 0.6f))));
    c[0u] = _e904.x;
    c[1u] = _e904.y;
    c[2u] = _e904.z;
    let _e911 = q;
    let _e912 = side;
    lid = (_e911 / vec2(_e912));
    let _e915 = mid;
    let _e917 = R;
    let _e918 = side;
    let _e924 = lid[1u];
    let _e926 = lid[0u];
    let _e929 = lid[0u];
    let _e935 = c;
    let _e937 = (_e935.xyz * (1f - (((0.45f * _e915) * (1f - smoothstep(0.2f, 0.6f, (_e917 / _e918)))) * smoothstep(0.12f, 0.62f, (_e924 - ((0.25f * _e926) * _e929))))));
    c[0u] = _e937.x;
    c[1u] = _e937.y;
    c[2u] = _e937.z;
    let _e945 = c[3u];
    if (_e945 > 0f) {
        let _e947 = c;
        let _e950 = c[3u];
        let _e952 = (_e947.xyz / vec3(_e950));
        let _e954 = c[3u];
        local_4 = vec4<f32>(_e952.x, _e952.y, _e952.z, _e954);
    } else {
        local_4 = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e959 = local_4;
    return _e959;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.size = params.size;
    uniforms.pinpoint = params.pinpoint;
    uniforms.fibers = params.fibers;
    uniforms.sclera = params.sclera;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
