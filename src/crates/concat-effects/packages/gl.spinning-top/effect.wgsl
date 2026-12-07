// Adapted from gl-transitions@3.7.0 (SpinningTop)
struct Params {
    wobble: f32,
    turns: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    wobble: f32,
    turns: f32,
}

var<private> uniforms: GlUniforms;


var<private> rMax: f32;
var<private> a1_: f32;
var<private> shift: vec3<f32>;
var<private> prec: f32;
var<private> tilt: f32;
var<private> spin: f32;
var<private> hSheet: f32;
var<private> wRow: f32;
var<private> c1_: f32;
fn getFromColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn sheet(s: ptr<function, f32>, v: ptr<function, f32>) -> vec4<f32> {
    var o: f32;
    var local: f32;
    var m: f32;
    var inset: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;

    let _e97 = (*s);
    if (_e97 < 0.5f) {
        let _e99 = (*s);
        local = (_e99 + 1f);
    } else {
        let _e101 = (*s);
        local = (_e101 - 1f);
    }
    let _e103 = local;
    o = _e103;
    let _e104 = (*s);
    let _e105 = (*s);
    let _e111 = c1_;
    m = ((0.5f * (1f - smoothstep(0f, 0.05f, min(_e104, (1f - _e105))))) * smoothstep(0.9f, 1f, _e111));
    let _e114 = m;
    inset = vec2<f32>((0.004f * _e114), 0f);
    let _e117 = (*s);
    let _e118 = (*v);
    let _e120 = inset;
    let _e121 = inset;
    param = clamp(vec2<f32>(_e117, _e118), _e120, (vec2(1f) - _e121));
    let _e125 = getFromColor((&param));
    let _e126 = o;
    let _e127 = (*v);
    let _e129 = inset;
    let _e130 = inset;
    param_1 = clamp(vec2<f32>(_e126, _e127), _e129, (vec2(1f) - _e130));
    let _e134 = getFromColor((&param_1));
    let _e135 = m;
    return mix(_e125, _e134, vec4(_e135));
}

fn angleOf(q: ptr<function, vec2<f32>>) -> f32 {
    var a: vec2<f32>;
    var w: f32;
    var w2_: f32;
    var b: f32;
    var local_1: f32;

    let _e95 = (*q);
    a = abs(_e95);
    let _e98 = a[0u];
    let _e100 = a[1u];
    if (_e98 < (0.25f * _e100)) {
        let _e104 = a[0u];
        let _e106 = a[1u];
        w = (_e104 / _e106);
        let _e108 = w;
        let _e109 = w;
        w2_ = (_e108 * _e109);
        let _e111 = w;
        let _e112 = w2_;
        let _e113 = w2_;
        let _e114 = w2_;
        b = (_e111 * (1f - (_e112 * (0.33333334f - (_e113 * (0.2f - (_e114 / 7f)))))));
    } else {
        let _e123 = a[0u];
        let _e125 = a[1u];
        if (_e123 < _e125) {
            let _e128 = a[0u];
            let _e130 = a[1u];
            b = atan((_e128 / _e130));
        } else {
            let _e134 = a[1u];
            let _e136 = a[0u];
            b = (1.5707964f - atan((_e134 / max(_e136, 0.000000001f))));
        }
    }
    let _e142 = (*q)[1u];
    if (_e142 < 0f) {
        let _e144 = b;
        b = (3.1415927f - _e144);
    }
    let _e147 = (*q)[0u];
    if (_e147 < 0f) {
        let _e149 = b;
        local_1 = -(_e149);
    } else {
        let _e151 = b;
        local_1 = _e151;
    }
    let _e152 = local_1;
    return _e152;
}

fn profile(v_1: ptr<function, f32>) -> f32 {
    var s_1: f32;

    let _e91 = (*v_1);
    (*v_1) = clamp(_e91, 0f, 1f);
    let _e93 = (*v_1);
    s_1 = min((_e93 / 0.6f), 1f);
    let _e96 = s_1;
    let _e100 = (*v_1);
    return max(mix((1f - pow((1f - _e96), 1.6f)), 0.08f, smoothstep(0.58f, 0.85f, _e100)), 0.02f);
}

fn widthAt(v_2: ptr<function, f32>) -> f32 {
    var e: f32;
    var param_2: f32;

    let _e92 = (*v_2);
    e = clamp((abs((_e92 - 0.6f)) / 0.6f), 0f, 1f);
    let _e97 = rMax;
    let _e99 = (*v_2);
    param_2 = _e99;
    let _e100 = profile((&param_2));
    let _e103 = uniforms.ratio;
    let _e105 = a1_;
    let _e107 = e;
    return mix(1f, (((6.2831855f * _e97) * _e100) / _e103), (1f - pow((1f - _e105), (1f + (3f * _e107)))));
}

fn rotY(p: ptr<function, vec3<f32>>, a_1: ptr<function, f32>) -> vec3<f32> {
    var c: f32;
    var s_2: f32;

    let _e93 = (*a_1);
    c = cos(_e93);
    let _e95 = (*a_1);
    s_2 = sin(_e95);
    let _e97 = c;
    let _e99 = (*p)[0u];
    let _e101 = s_2;
    let _e103 = (*p)[2u];
    let _e107 = (*p)[1u];
    let _e108 = s_2;
    let _e111 = (*p)[0u];
    let _e113 = c;
    let _e115 = (*p)[2u];
    return vec3<f32>(((_e97 * _e99) + (_e101 * _e103)), _e107, ((-(_e108) * _e111) + (_e113 * _e115)));
}

fn unbend(p_1: ptr<function, vec3<f32>>) -> vec3<f32> {
    var base: f32;
    var apex: vec3<f32>;
    var q_1: vec3<f32>;
    var param_3: vec3<f32>;
    var param_4: f32;
    var c_1: f32;
    var s_3: f32;
    var param_5: vec3<f32>;
    var param_6: f32;
    var v_3: f32;
    var param_7: f32;
    var k: f32;
    var zf: f32;
    var param_8: f32;
    var sl: f32;
    var lip: f32;
    var R: f32;
    var d: vec2<f32>;
    var param_9: vec2<f32>;

    let _e109 = a1_;
    base = (-0.5f + (0.07f * _e109));
    let _e112 = base;
    let _e113 = rMax;
    let _e115 = a1_;
    apex = vec3<f32>(0f, _e112, (-(_e113) * _e115));
    let _e118 = (*p_1);
    let _e119 = shift;
    let _e121 = apex;
    let _e123 = prec;
    param_3 = ((_e118 - _e119) - _e121);
    param_4 = -(_e123);
    let _e125 = rotY((&param_3), (&param_4));
    q_1 = _e125;
    let _e126 = tilt;
    c_1 = cos(_e126);
    let _e128 = tilt;
    s_3 = sin(_e128);
    let _e130 = c_1;
    let _e131 = s_3;
    let _e133 = s_3;
    let _e134 = c_1;
    let _e138 = q_1;
    let _e140 = (mat2x2<f32>(vec2<f32>(_e130, -(_e131)), vec2<f32>(_e133, _e134)) * _e138.xy);
    q_1[0u] = _e140.x;
    q_1[1u] = _e140.y;
    let _e145 = prec;
    let _e146 = spin;
    let _e148 = q_1;
    param_5 = _e148;
    param_6 = (_e145 + _e146);
    let _e149 = rotY((&param_5), (&param_6));
    let _e150 = apex;
    q_1 = (_e149 + _e150);
    let _e153 = q_1[1u];
    let _e154 = base;
    let _e156 = hSheet;
    v_3 = ((_e153 - _e154) / _e156);
    let _e158 = v_3;
    param_7 = _e158;
    let _e159 = widthAt((&param_7));
    wRow = _e159;
    let _e160 = c1_;
    let _e164 = uniforms.ratio;
    let _e165 = wRow;
    k = (((_e160 * 2f) * 3.1415927f) / (_e164 * _e165));
    let _e168 = a1_;
    let _e170 = rMax;
    let _e172 = v_3;
    param_8 = _e172;
    let _e173 = profile((&param_8));
    zf = ((-(_e168) * _e170) * (1f - _e173));
    let _e176 = a1_;
    let _e177 = rMax;
    let _e180 = hSheet;
    sl = (((_e176 * _e177) * 5.2f) / _e180);
    let _e182 = sl;
    let _e183 = sl;
    lip = inverseSqrt((1f + (_e182 * _e183)));
    let _e187 = k;
    if (_e187 < 0.001f) {
        let _e190 = q_1[0u];
        let _e191 = v_3;
        let _e193 = q_1[2u];
        let _e194 = zf;
        let _e196 = lip;
        return vec3<f32>(_e190, _e191, ((_e193 - _e194) * _e196));
    }
    let _e199 = k;
    R = (1f / _e199);
    let _e202 = q_1[0u];
    let _e204 = q_1[2u];
    let _e205 = zf;
    let _e207 = R;
    d = vec2<f32>(_e202, ((_e204 - _e205) + _e207));
    let _e210 = d;
    param_9 = _e210;
    let _e211 = angleOf((&param_9));
    let _e212 = R;
    let _e214 = v_3;
    let _e215 = d;
    let _e217 = R;
    let _e219 = lip;
    return vec3<f32>((_e211 * _e212), _e214, ((length(_e215) - _e217) * _e219));
}

fn getToColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn sdf(p_2: ptr<function, vec3<f32>>) -> f32 {
    var u: vec3<f32>;
    var param_10: vec3<f32>;
    var o_1: vec2<f32>;

    let _e93 = (*p_2);
    param_10 = _e93;
    let _e94 = unbend((&param_10));
    u = _e94;
    let _e95 = u;
    let _e100 = uniforms.ratio;
    let _e102 = wRow;
    let _e108 = hSheet;
    o_1 = (max((abs((_e95.xy - vec2<f32>(0f, 0.5f))) - vec2<f32>(((0.5f * _e100) * _e102), 0.5f)), vec2(0f)) * vec2<f32>(1f, _e108));
    let _e111 = o_1;
    let _e113 = u[2u];
    return length(vec3<f32>(_e111.x, _e111.y, _e113));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var t: f32;
    var a2_: f32;
    var a3_: f32;
    var x2_: f32;
    var x3_: f32;
    var da2_: f32;
    var da3_: f32;
    var omega: f32;
    var hop: f32;
    var ro: vec3<f32>;
    var rd: vec3<f32>;
    var hd: f32;
    var hEnd: f32;
    var minD: f32;
    var hit: bool;
    var i: i32;
    var d_1: f32;
    var param_11: vec3<f32>;
    var bg: vec4<f32>;
    var param_12: vec2<f32>;
    var shadowAmt: f32;
    var foot: vec3<f32>;
    var fs: vec2<f32>;
    var fd: vec2<f32>;
    var contact: f32;
    var j: i32;
    var param_13: vec3<f32>;
    var p_3: vec3<f32>;
    var u_1: vec3<f32>;
    var param_14: vec3<f32>;
    var w_1: f32;
    var e_1: vec2<f32>;
    var n: vec3<f32>;
    var param_15: vec3<f32>;
    var param_16: vec3<f32>;
    var param_17: vec3<f32>;
    var param_18: vec3<f32>;
    var param_19: vec3<f32>;
    var param_20: vec3<f32>;
    var front: bool;
    var s0_: f32;
    var blur: f32;
    var c_2: vec4<f32>;
    var tw: f32;
    var j_1: i32;
    var f: f32;
    var wt: f32;
    var s_4: f32;
    var local_2: f32;
    var param_21: f32;
    var param_22: f32;
    var L: vec3<f32>;
    var diff: f32;
    var spec: f32;
    var shade: f32;
    var aa: f32;
    var ex: f32;
    var ey: f32;

    let _e149 = uniforms.progress;
    t = _e149;
    let _e150 = t;
    a1_ = smoothstep(0f, 0.3f, _e150);
    let _e152 = a1_;
    c1_ = min(1f, (1.06f * _e152));
    let _e155 = t;
    a2_ = smoothstep(0.2f, 0.75f, _e155);
    let _e157 = t;
    a3_ = smoothstep(0.6f, 1f, _e157);
    let _e160 = uniforms.ratio;
    rMax = (0.27f * min(1f, (1.4f * _e160)));
    let _e164 = rMax;
    let _e166 = a1_;
    hSheet = mix(1f, (2.6f * _e164), _e166);
    let _e169 = uniforms.turns;
    let _e172 = a2_;
    let _e174 = a2_;
    let _e176 = a3_;
    spin = (((((_e169 * 2f) * 3.1415927f) * _e172) * _e174) + (8f * _e176));
    let _e179 = t;
    x2_ = clamp(((_e179 - 0.2f) / 0.55f), 0f, 1f);
    let _e183 = t;
    x3_ = clamp(((_e183 - 0.6f) / 0.4f), 0f, 1f);
    let _e187 = x2_;
    let _e189 = x2_;
    da2_ = (((6f * _e187) * (1f - _e189)) / 0.55f);
    let _e193 = x3_;
    let _e195 = x3_;
    da3_ = (((6f * _e193) * (1f - _e195)) / 0.4f);
    let _e200 = uniforms.turns;
    let _e203 = a2_;
    let _e205 = da2_;
    let _e207 = da3_;
    omega = (((((_e200 * 4f) * 3.1415927f) * _e203) * _e205) + (8f * _e207));
    let _e210 = a2_;
    let _e212 = a2_;
    let _e214 = a3_;
    prec = (((9f * _e210) * _e212) + (3f * _e214));
    let _e218 = uniforms.wobble;
    let _e220 = a2_;
    let _e222 = a2_;
    let _e224 = a3_;
    let _e227 = a3_;
    let _e229 = a3_;
    tilt = (((((_e218 * 0.3f) * _e220) * _e222) * (1f - _e224)) + ((0.45f * _e227) * _e229));
    let _e232 = a3_;
    let _e238 = a3_;
    hop = ((0.05f * abs(sin(((_e232 * 3f) * 3.1415927f)))) * (1f - _e238));
    let _e241 = a3_;
    let _e242 = a3_;
    let _e245 = uniforms.ratio;
    let _e247 = rMax;
    let _e252 = hop;
    shift = vec3<f32>(((_e241 * _e242) * (((0.5f * _e245) + (2.5f * _e247)) + 0.5f)), _e252, 0f);
    ro = vec3<f32>(0f, 1.1f, 3f);
    let _e254 = (*uv_2);
    let _e258 = uniforms.ratio;
    let _e260 = ((_e254 - vec2(0.5f)) * vec2<f32>(_e258, 1f));
    let _e264 = ro;
    rd = normalize((vec3<f32>(_e260.x, _e260.y, 0f) - _e264));
    let _e268 = rd[2u];
    hd = (2.4f / -(_e268));
    let _e272 = rd[2u];
    hEnd = (4.2f / -(_e272));
    minD = 1000f;
    hit = false;
    i = 0i;
    loop {
        let _e275 = i;
        if (_e275 < 100i) {
            let _e277 = ro;
            let _e278 = rd;
            let _e279 = hd;
            param_11 = (_e277 + (_e278 * _e279));
            let _e282 = sdf((&param_11));
            d_1 = _e282;
            let _e283 = minD;
            let _e284 = d_1;
            minD = min(_e283, _e284);
            let _e286 = d_1;
            if (_e286 < 0.0004f) {
                hit = true;
                break;
            }
            let _e288 = d_1;
            let _e290 = hd;
            hd = (_e290 + (_e288 * 0.9f));
            let _e292 = hd;
            let _e293 = hEnd;
            if (_e292 > _e293) {
                break;
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e295 = i;
            i = (_e295 + 1i);
        }
    }
    let _e297 = (*uv_2);
    param_12 = _e297;
    let _e298 = getToColor((&param_12));
    bg = _e298;
    let _e299 = a1_;
    let _e300 = a3_;
    shadowAmt = (_e299 * (1f - _e300));
    let _e304 = shift[0u];
    let _e305 = a1_;
    let _e308 = rMax;
    foot = vec3<f32>(_e304, (-0.5f + (0.07f * _e305)), -(_e308));
    let _e311 = ro;
    let _e312 = foot;
    let _e313 = ro;
    let _e316 = foot[2u];
    fs = (_e311 + ((_e312 - _e313) * (3f / (3f - _e316)))).xy;
    let _e322 = (*uv_2);
    let _e326 = uniforms.ratio;
    let _e329 = fs;
    let _e331 = rMax;
    let _e335 = rMax;
    fd = (((((_e322 - vec2(0.5f)) * vec2<f32>(_e326, 1f)) - _e329) - vec2<f32>((0.5f * _e331), 0f)) / vec2<f32>((_e335 * 1.4f), 0.04f));
    let _e339 = fd;
    let _e340 = fd;
    let _e345 = shift[1u];
    contact = (exp(-(dot(_e339, _e340))) / (1f + (20f * _e345)));
    let _e349 = minD;
    let _e353 = contact;
    let _e356 = shadowAmt;
    let _e359 = bg;
    let _e361 = (_e359.xyz * (1f - (((0.25f * (1f - smoothstep(0f, 0.08f, _e349))) + (0.5f * _e353)) * _e356)));
    bg[0u] = _e361.x;
    bg[1u] = _e361.y;
    bg[2u] = _e361.z;
    let _e368 = hit;
    if !(_e368) {
        let _e370 = bg;
        return _e370;
    }
    j = 0i;
    loop {
        let _e371 = j;
        if (_e371 < 3i) {
            let _e373 = ro;
            let _e374 = rd;
            let _e375 = hd;
            param_13 = (_e373 + (_e374 * _e375));
            let _e378 = sdf((&param_13));
            let _e379 = hd;
            hd = (_e379 + _e378);
            continue;
        } else {
            break;
        }
        continuing {
            let _e381 = j;
            j = (_e381 + 1i);
        }
    }
    let _e383 = ro;
    let _e384 = rd;
    let _e385 = hd;
    p_3 = (_e383 + (_e384 * _e385));
    let _e388 = p_3;
    param_14 = _e388;
    let _e389 = unbend((&param_14));
    u_1 = _e389;
    let _e390 = wRow;
    w_1 = _e390;
    e_1 = vec2<f32>(0.001f, 0f);
    let _e391 = p_3;
    let _e392 = e_1;
    param_15 = (_e391 + _e392.xyy);
    let _e395 = unbend((&param_15));
    let _e397 = p_3;
    let _e398 = e_1;
    param_16 = (_e397 - _e398.xyy);
    let _e401 = unbend((&param_16));
    let _e404 = p_3;
    let _e405 = e_1;
    param_17 = (_e404 + _e405.yxy);
    let _e408 = unbend((&param_17));
    let _e410 = p_3;
    let _e411 = e_1;
    param_18 = (_e410 - _e411.yxy);
    let _e414 = unbend((&param_18));
    let _e417 = p_3;
    let _e418 = e_1;
    param_19 = (_e417 + _e418.yyx);
    let _e421 = unbend((&param_19));
    let _e423 = p_3;
    let _e424 = e_1;
    param_20 = (_e423 - _e424.yyx);
    let _e427 = unbend((&param_20));
    n = normalize(vec3<f32>((_e395.z - _e401.z), (_e408.z - _e414.z), (_e421.z - _e427.z)));
    let _e432 = n;
    let _e433 = rd;
    front = (dot(_e432, _e433) < 0f);
    let _e436 = front;
    if !(_e436) {
        let _e438 = n;
        n = -(_e438);
    }
    let _e441 = u_1[0u];
    let _e443 = uniforms.ratio;
    let _e444 = w_1;
    s0_ = ((_e441 / (_e443 * _e444)) + 0.5f);
    let _e448 = omega;
    let _e452 = c1_;
    blur = (min(((_e448 / 6.2831855f) * 0.012f), 0.4f) * smoothstep(0.9f, 1f, _e452));
    c_2 = vec4<f32>(0f, 0f, 0f, 0f);
    tw = 0f;
    j_1 = 0i;
    loop {
        let _e455 = j_1;
        if (_e455 < 12i) {
            let _e457 = j_1;
            f = (f32(_e457) / 11f);
            let _e460 = f;
            wt = (1f - (0.8f * _e460));
            let _e463 = s0_;
            let _e464 = blur;
            let _e465 = f;
            s_4 = (_e463 - (_e464 * _e465));
            let _e468 = s_4;
            if (_e468 < 0f) {
                let _e470 = s_4;
                local_2 = (_e470 + 1f);
            } else {
                let _e472 = s_4;
                local_2 = _e472;
            }
            let _e473 = local_2;
            s_4 = _e473;
            let _e474 = s_4;
            param_21 = _e474;
            let _e476 = u_1[1u];
            param_22 = _e476;
            let _e477 = sheet((&param_21), (&param_22));
            let _e478 = wt;
            let _e480 = c_2;
            c_2 = (_e480 + (_e477 * _e478));
            let _e482 = wt;
            let _e483 = tw;
            tw = (_e483 + _e482);
            let _e485 = blur;
            if (_e485 == 0f) {
                break;
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e487 = j_1;
            j_1 = (_e487 + 1i);
        }
    }
    let _e489 = tw;
    let _e490 = c_2;
    c_2 = (_e490 / vec4(_e489));
    L = vec3<f32>(-0.37904903f, 0.5306686f, 0.75809807f);
    let _e493 = n;
    let _e494 = L;
    diff = max(dot(_e493, _e494), 0f);
    let _e497 = L;
    let _e499 = n;
    let _e501 = rd;
    spec = pow(max(dot(reflect(-(_e497), _e499), -(_e501)), 0f), 24f);
    let _e506 = diff;
    let _e509 = a1_;
    shade = mix(1f, (0.45f + (0.7f * _e506)), _e509);
    let _e511 = front;
    if _e511 {
        let _e512 = c_2;
        let _e514 = shade;
        let _e516 = spec;
        let _e518 = a1_;
        let _e521 = c_2[3u];
        let _e524 = ((_e512.xyz * _e514) + vec3((((0.35f * _e516) * _e518) * _e521)));
        c_2[0u] = _e524.x;
        c_2[1u] = _e524.y;
        c_2[2u] = _e524.z;
    } else {
        let _e531 = shade;
        let _e533 = c_2;
        let _e535 = (_e533.xyz * (0.35f * _e531));
        c_2[0u] = _e535.x;
        c_2[1u] = _e535.y;
        c_2[2u] = _e535.z;
    }
    aa = 0.0075f;
    let _e542 = aa;
    let _e544 = uniforms.ratio;
    let _e546 = w_1;
    let _e549 = u_1[0u];
    let _e553 = c1_;
    let _e554 = c1_;
    ex = mix(1f, smoothstep(0f, _e542, (((0.5f * _e544) * _e546) - abs(_e549))), ((_e553 * (1f - _e554)) * 4f));
    let _e559 = aa;
    let _e560 = hSheet;
    let _e563 = u_1[1u];
    let _e568 = a1_;
    ey = mix(1f, smoothstep(0f, (_e559 / _e560), (0.5f - abs((_e563 - 0.5f)))), min((_e568 * 4f), 1f));
    let _e572 = bg;
    let _e573 = c_2;
    let _e574 = ex;
    let _e575 = ey;
    return mix(_e572, _e573, vec4(min(_e574, _e575)));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.wobble = params.wobble;
    uniforms.turns = params.turns;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
