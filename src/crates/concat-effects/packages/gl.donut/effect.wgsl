// Adapted from gl-transitions@3.7.0 (Donut)
struct GlUniforms {
    progress: f32,
    ratio: f32,
}

var<private> uniforms: GlUniforms;


var<private> portrait: bool;
var<private> shiftX: f32;
var<private> ang: f32;
var<private> lift: f32;
var<private> k2_: f32;
var<private> k1_: f32;
var<private> size: vec2<f32>;
var<private> seamB: f32;
var<private> seamA: f32;
var<private> wrap: vec2<f32>;
fn getFromColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn sheet(l: ptr<function, vec2<f32>>) -> vec4<f32> {
    var sw: vec2<f32>;
    var inset: vec2<f32>;
    var q: vec2<f32>;
    var local: vec2<f32>;
    var param: vec2<f32>;

    let _e71 = seamB;
    let _e72 = seamA;
    sw = vec2<f32>(_e71, _e72);
    let _e74 = size;
    let _e75 = wrap;
    let _e76 = sw;
    let _e79 = sw;
    inset = ((mix(_e74, _e75, _e76) * 0.5f) - (_e79 * 0.012f));
    let _e82 = (*l);
    let _e83 = inset;
    let _e85 = inset;
    (*l) = clamp(_e82, -(_e83), _e85);
    let _e87 = portrait;
    if _e87 {
        let _e89 = (*l)[1u];
        let _e92 = (*l)[0u];
        local = vec2<f32>(-(_e89), _e92);
    } else {
        let _e94 = (*l);
        local = _e94;
    }
    let _e95 = local;
    q = _e95;
    let _e96 = q;
    let _e98 = uniforms.ratio;
    param = ((_e96 / vec2<f32>(_e98, 1f)) + vec2(0.5f));
    let _e103 = getFromColor((&param));
    return _e103;
}

fn sheetSeamless(l_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    var d: vec2<f32>;
    var w: vec2<f32>;
    var o: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<f32>;

    let _e73 = wrap;
    let _e75 = (*l_1);
    d = ((_e73 * 0.5f) - abs(_e75));
    let _e78 = d;
    let _e85 = seamB;
    let _e86 = seamA;
    w = (((vec2(1f) - smoothstep(vec2(0f), vec2(0.06f), _e78)) * 0.5f) * vec2<f32>(_e85, _e86));
    let _e89 = (*l_1);
    let _e90 = (*l_1);
    let _e92 = wrap;
    o = (_e89 - (sign(_e90) * _e92));
    let _e95 = (*l_1);
    param_1 = _e95;
    let _e96 = sheet((&param_1));
    let _e98 = o[0u];
    let _e100 = (*l_1)[1u];
    param_2 = vec2<f32>(_e98, _e100);
    let _e102 = sheet((&param_2));
    let _e104 = w[0u];
    let _e108 = (*l_1)[0u];
    let _e110 = o[1u];
    param_3 = vec2<f32>(_e108, _e110);
    let _e112 = sheet((&param_3));
    let _e113 = o;
    param_4 = _e113;
    let _e114 = sheet((&param_4));
    let _e116 = w[0u];
    let _e120 = w[1u];
    return mix(mix(_e96, _e102, vec4(_e104)), mix(_e112, _e114, vec4(_e116)), vec4(_e120));
}

fn angleOf(q_1: ptr<function, vec2<f32>>) -> f32 {
    var w_1: f32;
    var w2_: f32;
    var phi_113_: bool;

    let _e69 = (*q_1)[1u];
    let _e70 = (_e69 > 0f);
    phi_113_ = _e70;
    if _e70 {
        let _e72 = (*q_1)[0u];
        let _e75 = (*q_1)[1u];
        phi_113_ = (abs(_e72) < (0.25f * _e75));
    }
    let _e79 = phi_113_;
    if _e79 {
        let _e81 = (*q_1)[0u];
        let _e83 = (*q_1)[1u];
        w_1 = (_e81 / _e83);
        let _e85 = w_1;
        let _e86 = w_1;
        w2_ = (_e85 * _e86);
        let _e88 = w_1;
        let _e89 = w2_;
        let _e90 = w2_;
        let _e91 = w2_;
        return (_e88 * (1f - (_e89 * (0.33333334f - (_e90 * (0.2f - (_e91 / 7f)))))));
    }
    let _e100 = (*q_1)[0u];
    let _e103 = (*q_1)[1u];
    return atan2((_e100 + 0.0000001f), _e103);
}

fn toLocal(q_2: ptr<function, vec2<f32>>) -> vec2<f32> {
    var local_1: vec2<f32>;

    let _e67 = portrait;
    if _e67 {
        let _e69 = (*q_2)[1u];
        let _e71 = (*q_2)[0u];
        local_1 = vec2<f32>(_e69, -(_e71));
    } else {
        let _e74 = (*q_2);
        local_1 = _e74;
    }
    let _e75 = local_1;
    return _e75;
}

fn unbend(p: ptr<function, vec3<f32>>) -> vec3<f32> {
    var c: f32;
    var s: f32;
    var param_5: vec2<f32>;
    var st: vec2<f32>;
    var R: f32;
    var q_3: vec2<f32>;
    var param_6: vec2<f32>;
    var vn: vec2<f32>;
    var R_1: f32;
    var q_4: vec2<f32>;
    var param_7: vec2<f32>;

    let _e77 = shiftX;
    let _e79 = (*p)[0u];
    (*p)[0u] = (_e79 - _e77);
    let _e82 = ang;
    c = cos(_e82);
    let _e84 = ang;
    s = sin(_e84);
    let _e86 = c;
    let _e87 = s;
    let _e88 = s;
    let _e90 = c;
    let _e94 = (*p);
    let _e96 = (mat2x2<f32>(vec2<f32>(_e86, _e87), vec2<f32>(-(_e88), _e90)) * _e94.xy);
    (*p)[0u] = _e96.x;
    (*p)[1u] = _e96.y;
    let _e101 = (*p);
    param_5 = _e101.xy;
    let _e103 = toLocal((&param_5));
    (*p)[0u] = _e103.x;
    (*p)[1u] = _e103.y;
    let _e108 = lift;
    let _e110 = (*p)[1u];
    (*p)[1u] = (_e110 + _e108);
    let _e113 = (*p);
    st = _e113.xy;
    let _e115 = k2_;
    if (_e115 > 0.001f) {
        let _e117 = k2_;
        R = (1f / _e117);
        let _e120 = (*p)[0u];
        let _e121 = R;
        let _e123 = (*p)[1u];
        q_3 = vec2<f32>(_e120, (_e121 - _e123));
        let _e126 = q_3;
        param_6 = _e126;
        let _e127 = angleOf((&param_6));
        let _e128 = R;
        let _e130 = R;
        let _e131 = q_3;
        st = vec2<f32>((_e127 * _e128), (_e130 - length(_e131)));
    }
    let _e136 = st[1u];
    let _e138 = (*p)[2u];
    vn = vec2<f32>(_e136, _e138);
    let _e140 = k1_;
    if (_e140 > 0.001f) {
        let _e142 = k1_;
        R_1 = (1f / _e142);
        let _e145 = st[1u];
        let _e147 = (*p)[2u];
        let _e148 = R_1;
        q_4 = vec2<f32>(_e145, (_e147 + _e148));
        let _e151 = q_4;
        param_7 = _e151;
        let _e152 = angleOf((&param_7));
        let _e153 = R_1;
        let _e155 = q_4;
        let _e157 = R_1;
        vn = vec2<f32>((_e152 * _e153), (length(_e155) - _e157));
    }
    let _e161 = st[0u];
    let _e163 = vn[0u];
    let _e165 = vn[1u];
    return vec3<f32>(_e161, _e163, _e165);
}

fn getToColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn sdf(p_1: ptr<function, vec3<f32>>) -> f32 {
    var u: vec3<f32>;
    var param_8: vec3<f32>;
    var o_1: vec2<f32>;

    let _e69 = (*p_1);
    param_8 = _e69;
    let _e70 = unbend((&param_8));
    u = _e70;
    let _e71 = u;
    let _e74 = size;
    o_1 = max((abs(_e71.xy) - (_e74 * 0.5f)), vec2(0f));
    let _e79 = o_1;
    let _e81 = u[2u];
    return length(vec3<f32>(_e79.x, _e79.y, _e81));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var local_2: vec2<f32>;
    var t: f32;
    var a1_: f32;
    var a2_: f32;
    var a3_: f32;
    var c1_: f32;
    var c2_: f32;
    var R_2: f32;
    var ro: vec3<f32>;
    var rd: vec3<f32>;
    var h: f32;
    var minD: f32;
    var hit: bool;
    var i: i32;
    var d_1: f32;
    var param_9: vec3<f32>;
    var bg: vec4<f32>;
    var param_10: vec2<f32>;
    var j: i32;
    var param_11: vec3<f32>;
    var p_2: vec3<f32>;
    var u_1: vec3<f32>;
    var param_12: vec3<f32>;
    var e: vec2<f32>;
    var n: vec3<f32>;
    var param_13: vec3<f32>;
    var param_14: vec3<f32>;
    var param_15: vec3<f32>;
    var param_16: vec3<f32>;
    var param_17: vec3<f32>;
    var param_18: vec3<f32>;
    var c_1: vec4<f32>;
    var param_19: vec2<f32>;
    var front: bool;
    var L: vec3<f32>;
    var diff: f32;
    var spec: f32;
    var bendAmt: f32;
    var shade: f32;
    var aa: f32;
    var ex: f32;
    var ey: f32;

    let _e109 = uniforms.ratio;
    portrait = (_e109 < 1f);
    let _e111 = portrait;
    if _e111 {
        let _e113 = uniforms.ratio;
        local_2 = vec2<f32>(1f, _e113);
    } else {
        let _e116 = uniforms.ratio;
        local_2 = vec2<f32>(_e116, 1f);
    }
    let _e118 = local_2;
    size = _e118;
    let _e120 = size[0u];
    let _e122 = size[1u];
    let _e124 = size[0u];
    wrap = vec2<f32>(_e120, min(_e122, (0.6f * _e124)));
    let _e129 = uniforms.progress;
    t = _e129;
    let _e130 = t;
    a1_ = smoothstep(0f, 0.38f, _e130);
    let _e132 = t;
    a2_ = smoothstep(0.28f, 0.62f, _e132);
    let _e134 = t;
    a3_ = smoothstep(0.58f, 1f, _e134);
    let _e136 = a1_;
    c1_ = min(1f, (1.06f * _e136));
    let _e139 = a2_;
    c2_ = min(1f, (1.06f * _e139));
    let _e142 = c1_;
    seamA = smoothstep(0.8f, 1f, _e142);
    let _e144 = c2_;
    seamB = smoothstep(0.8f, 1f, _e144);
    let _e147 = wrap[1u];
    let _e149 = c1_;
    k1_ = ((6.2831855f / _e147) * _e149);
    let _e152 = size[0u];
    let _e154 = c2_;
    k2_ = ((6.2831855f / _e152) * _e154);
    let _e157 = size[0u];
    let _e159 = wrap[1u];
    R_2 = ((_e157 + _e159) / 6.2831855f);
    let _e162 = a3_;
    let _e163 = a3_;
    let _e166 = uniforms.ratio;
    let _e168 = R_2;
    shiftX = ((_e162 * _e163) * (((0.5f * _e166) + (1.15f * _e168)) + 0.06f));
    let _e173 = shiftX;
    let _e174 = R_2;
    ang = (_e173 / _e174);
    let _e176 = c2_;
    let _e178 = size[0u];
    lift = ((_e176 * _e178) / 6.2831855f);
    ro = vec3<f32>(0f, 0f, 3f);
    let _e181 = (*uv_2);
    let _e185 = uniforms.ratio;
    let _e187 = ((_e181 - vec2(0.5f)) * vec2<f32>(_e185, 1f));
    let _e191 = ro;
    rd = normalize((vec3<f32>(_e187.x, _e187.y, 0f) - _e191));
    h = 2.5f;
    minD = 1000f;
    hit = false;
    i = 0i;
    loop {
        let _e194 = i;
        if (_e194 < 90i) {
            let _e196 = ro;
            let _e197 = rd;
            let _e198 = h;
            param_9 = (_e196 + (_e197 * _e198));
            let _e201 = sdf((&param_9));
            d_1 = _e201;
            let _e202 = minD;
            let _e203 = d_1;
            minD = min(_e202, _e203);
            let _e205 = d_1;
            if (_e205 < 0.0004f) {
                hit = true;
                break;
            }
            let _e207 = d_1;
            let _e209 = h;
            h = (_e209 + (_e207 * 0.6f));
            let _e211 = h;
            if (_e211 > 4.5f) {
                break;
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e213 = i;
            i = (_e213 + 1i);
        }
    }
    let _e215 = (*uv_2);
    param_10 = _e215;
    let _e216 = getToColor((&param_10));
    bg = _e216;
    let _e217 = minD;
    let _e221 = a3_;
    let _e222 = a3_;
    let _e227 = bg;
    let _e229 = (_e227.xyz * (1f - ((0.5f * (1f - smoothstep(0f, 0.12f, _e217))) * (1f - (_e221 * _e222)))));
    bg[0u] = _e229.x;
    bg[1u] = _e229.y;
    bg[2u] = _e229.z;
    let _e236 = hit;
    if !(_e236) {
        let _e238 = bg;
        return _e238;
    }
    j = 0i;
    loop {
        let _e239 = j;
        if (_e239 < 3i) {
            let _e241 = ro;
            let _e242 = rd;
            let _e243 = h;
            param_11 = (_e241 + (_e242 * _e243));
            let _e246 = sdf((&param_11));
            let _e247 = h;
            h = (_e247 + _e246);
            continue;
        } else {
            break;
        }
        continuing {
            let _e249 = j;
            j = (_e249 + 1i);
        }
    }
    let _e251 = ro;
    let _e252 = rd;
    let _e253 = h;
    p_2 = (_e251 + (_e252 * _e253));
    let _e256 = p_2;
    param_12 = _e256;
    let _e257 = unbend((&param_12));
    u_1 = _e257;
    e = vec2<f32>(0.001f, 0f);
    let _e258 = p_2;
    let _e259 = e;
    param_13 = (_e258 + _e259.xyy);
    let _e262 = unbend((&param_13));
    let _e264 = p_2;
    let _e265 = e;
    param_14 = (_e264 - _e265.xyy);
    let _e268 = unbend((&param_14));
    let _e271 = p_2;
    let _e272 = e;
    param_15 = (_e271 + _e272.yxy);
    let _e275 = unbend((&param_15));
    let _e277 = p_2;
    let _e278 = e;
    param_16 = (_e277 - _e278.yxy);
    let _e281 = unbend((&param_16));
    let _e284 = p_2;
    let _e285 = e;
    param_17 = (_e284 + _e285.yyx);
    let _e288 = unbend((&param_17));
    let _e290 = p_2;
    let _e291 = e;
    param_18 = (_e290 - _e291.yyx);
    let _e294 = unbend((&param_18));
    n = normalize(vec3<f32>((_e262.z - _e268.z), (_e275.z - _e281.z), (_e288.z - _e294.z)));
    let _e299 = u_1;
    param_19 = _e299.xy;
    let _e301 = sheetSeamless((&param_19));
    c_1 = _e301;
    let _e302 = n;
    let _e303 = rd;
    front = (dot(_e302, _e303) < 0f);
    let _e306 = front;
    if !(_e306) {
        let _e308 = n;
        n = -(_e308);
    }
    L = vec3<f32>(-0.32444283f, 0.48666427f, 0.8111071f);
    let _e310 = n;
    let _e311 = L;
    diff = max(dot(_e310, _e311), 0f);
    let _e314 = L;
    let _e316 = n;
    let _e318 = rd;
    spec = pow(max(dot(reflect(-(_e314), _e316), -(_e318)), 0f), 30f);
    let _e323 = a1_;
    let _e324 = a2_;
    bendAmt = max(_e323, _e324);
    let _e326 = diff;
    let _e329 = bendAmt;
    shade = mix(1f, (0.4f + (0.75f * _e326)), _e329);
    let _e331 = front;
    if _e331 {
        let _e332 = c_1;
        let _e334 = shade;
        let _e336 = spec;
        let _e338 = bendAmt;
        let _e341 = ((_e332.xyz * _e334) + vec3(((0.3f * _e336) * _e338)));
        c_1[0u] = _e341.x;
        c_1[1u] = _e341.y;
        c_1[2u] = _e341.z;
    } else {
        let _e348 = shade;
        let _e350 = c_1;
        let _e352 = (_e350.xyz * (0.35f * _e348));
        c_1[0u] = _e352.x;
        c_1[1u] = _e352.y;
        c_1[2u] = _e352.z;
    }
    aa = 0.0075f;
    let _e359 = aa;
    let _e361 = size[0u];
    let _e364 = u_1[0u];
    let _e368 = c2_;
    let _e369 = c2_;
    ex = mix(1f, smoothstep(0f, _e359, ((0.5f * _e361) - abs(_e364))), ((_e368 * (1f - _e369)) * 4f));
    let _e374 = aa;
    let _e376 = size[1u];
    let _e379 = u_1[1u];
    let _e383 = c1_;
    let _e384 = c1_;
    ey = mix(1f, smoothstep(0f, _e374, ((0.5f * _e376) - abs(_e379))), ((_e383 * (1f - _e384)) * 4f));
    let _e389 = bg;
    let _e390 = c_1;
    let _e391 = ex;
    let _e392 = ey;
    return mix(_e389, _e390, vec4(min(_e391, _e392)));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
