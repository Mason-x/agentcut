// Adapted from gl-transitions@3.7.0 (ViscousFingers)
struct Params {
    center_x: f32,
    center_y: f32,
    fingers: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    center: vec2<f32>,
    fingers: i32,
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

fn vfMirror(v: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e72 = (*v);
    let _e73 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e72 - (floor((_e72 / _e73)) * _e73)))));
}

fn vfCap(r: ptr<function, f32>, lim: ptr<function, f32>, w: ptr<function, f32>) -> f32 {
    var x: f32;

    let _e75 = (*lim);
    let _e76 = (*r);
    let _e78 = (*w);
    x = clamp(((_e75 - _e76) / max(_e78, 0.0001f)), 0f, 1f);
    let _e82 = x;
    let _e83 = x;
    return sqrt((_e82 * (2f - _e83)));
}

fn vfHash(p: ptr<function, f32>) -> f32 {
    let _e72 = (*p);
    (*p) = fract((_e72 * 0.1031f));
    let _e75 = (*p);
    let _e77 = (*p);
    (*p) = (_e77 * (_e75 + 33.33f));
    let _e79 = (*p);
    let _e80 = (*p);
    let _e82 = (*p);
    (*p) = (_e82 * (_e79 + _e80));
    let _e84 = (*p);
    return fract(_e84);
}

fn vfSplit(c: ptr<function, f32>, l: ptr<function, f32>, s: ptr<function, f32>) -> f32 {
    var param: f32;

    let _e75 = (*s);
    let _e77 = (*c);
    let _e78 = (*l);
    param = ((_e77 + (97f * _e78)) + 11.7f);
    let _e82 = vfHash((&param));
    return ((0.07f * _e75) * (0.8f + (0.4f * _e82)));
}

fn vfFinger(l_1: ptr<function, f32>, n: ptr<function, f32>, c_1: ptr<function, f32>, a: ptr<function, f32>, r_1: ptr<function, f32>, n0_: ptr<function, f32>, Rt: ptr<function, f32>, fill: ptr<function, f32>) -> f32 {
    var g: f32;
    var ck: f32;
    var lk: f32;
    var k: i32;
    var param_1: f32;
    var split: f32;
    var param_2: f32;
    var param_3: f32;
    var param_4: f32;
    var rs: f32;
    var local: f32;
    var param_5: f32;
    var param_6: f32;
    var param_7: f32;
    var cell: f32;
    var fork: f32;
    var local_1: f32;
    var ac: f32;
    var tip: f32;
    var w_1: f32;
    var end: f32;
    var local_2: f32;
    var param_8: f32;
    var param_9: f32;
    var param_10: f32;

    g = 1f;
    let _e104 = (*c_1);
    ck = _e104;
    let _e105 = (*l_1);
    lk = _e105;
    k = 0i;
    loop {
        let _e106 = k;
        if (_e106 < 5i) {
            let _e108 = lk;
            if (_e108 < 0f) {
                break;
            }
            let _e110 = g;
            let _e111 = ck;
            let _e112 = lk;
            param_1 = ((_e111 + (97f * _e112)) + 3.1f);
            let _e116 = vfHash((&param_1));
            g = min(_e110, (0.68f + (0.32f * _e116)));
            let _e120 = ck;
            ck = floor((_e120 * 0.5f));
            let _e123 = lk;
            lk = (_e123 - 1f);
            continue;
        } else {
            break;
        }
        continuing {
            let _e125 = k;
            k = (_e125 + 1i);
        }
    }
    let _e127 = (*n);
    let _e129 = (*n0_);
    let _e131 = (*c_1);
    param_2 = _e131;
    let _e132 = (*l_1);
    param_3 = _e132;
    param_4 = ((2f * _e127) / _e129);
    let _e133 = vfSplit((&param_2), (&param_3), (&param_4));
    split = _e133;
    let _e134 = (*l_1);
    if (_e134 < 0.5f) {
        local = 0f;
    } else {
        let _e136 = (*c_1);
        let _e139 = (*l_1);
        let _e141 = (*n);
        let _e142 = (*n0_);
        param_5 = floor((_e136 * 0.5f));
        param_6 = (_e139 - 1f);
        param_7 = (_e141 / _e142);
        let _e144 = vfSplit((&param_5), (&param_6), (&param_7));
        let _e145 = (*n);
        local = (_e144 * (1f - (3.7699113f / _e145)));
    }
    let _e149 = local;
    rs = _e149;
    let _e150 = (*r_1);
    let _e152 = (*n);
    cell = ((6.2831855f * _e150) / _e152);
    let _e154 = (*l_1);
    if (_e154 < 0.5f) {
        local_1 = 1f;
    } else {
        let _e156 = rs;
        let _e157 = rs;
        let _e158 = split;
        let _e159 = rs;
        let _e163 = (*r_1);
        local_1 = smoothstep(_e156, (_e157 + (0.6f * (_e158 - _e159))), _e163);
    }
    let _e165 = local_1;
    fork = _e165;
    let _e166 = (*c_1);
    let _e173 = fork;
    ac = (select(-0.5f, 0.5f, ((_e166 - (floor((_e166 / 2f)) * 2f)) < 0.5f)) * (1f - _e173));
    let _e176 = (*Rt);
    let _e177 = g;
    let _e178 = (*fill);
    tip = (_e176 * mix(_e177, 1f, _e178));
    let _e181 = tip;
    let _e182 = (*r_1);
    let _e186 = (*fill);
    let _e188 = fork;
    let _e191 = cell;
    let _e193 = (*fill);
    w_1 = (((mix(mix(0.2f, 0.3f, smoothstep(0f, 0.3f, (_e181 - _e182))), 0.56f, _e186) * (2f - _e188)) * _e191) + (0.0075f * _e193));
    let _e196 = (*l_1);
    if (_e196 < 3.5f) {
        let _e198 = tip;
        let _e199 = split;
        let _e200 = w_1;
        local_2 = min(_e198, (_e199 + _e200));
    } else {
        let _e203 = tip;
        local_2 = _e203;
    }
    let _e204 = local_2;
    end = _e204;
    let _e205 = (*a);
    let _e206 = ac;
    let _e209 = cell;
    let _e211 = w_1;
    let _e212 = (*r_1);
    param_8 = _e212;
    let _e213 = end;
    param_9 = _e213;
    let _e214 = w_1;
    param_10 = _e214;
    let _e215 = vfCap((&param_8), (&param_9), (&param_10));
    let _e218 = (*r_1);
    let _e219 = end;
    let _e221 = rs;
    let _e222 = (*r_1);
    return max(((abs((_e205 - _e206)) * _e209) - (_e211 * _e215)), max((_e218 - _e219), (_e221 - _e222)));
}

fn vfField(q: ptr<function, vec2<f32>>, Rt_1: ptr<function, f32>, fill_1: ptr<function, f32>) -> f32 {
    var r_2: f32;
    var th: f32;
    var local_3: f32;
    var n0_1: f32;
    var dist: f32;
    var n_1: f32;
    var l_2: i32;
    var fl: f32;
    var x_1: f32;
    var c_2: f32;
    var a_1: f32;
    var side: f32;
    var param_11: f32;
    var param_12: f32;
    var param_13: f32;
    var param_14: f32;
    var param_15: f32;
    var param_16: f32;
    var param_17: f32;
    var param_18: f32;
    var param_19: f32;
    var param_20: f32;
    var param_21: f32;
    var param_22: f32;
    var param_23: f32;
    var param_24: f32;
    var param_25: f32;
    var param_26: f32;

    let _e102 = (*q);
    r_2 = length(_e102);
    let _e105 = (*q)[1u];
    let _e106 = (*q);
    let _e107 = (*q);
    if (dot(_e106, _e107) > 0f) {
        let _e111 = (*q)[0u];
        local_3 = _e111;
    } else {
        local_3 = 1f;
    }
    let _e112 = local_3;
    th = ((atan2(_e105, _e112) / 6.2831855f) + 0.5f);
    let _e116 = r_2;
    let _e118 = th;
    let _e124 = r_2;
    let _e126 = th;
    let _e133 = r_2;
    let _e136 = th;
    th = (_e136 + (((0.012f * sin(((_e116 * 11f) + ((6.2831855f * _e118) * 3f)))) + (0.007f * sin(((_e124 * 23f) - ((6.2831855f * _e126) * 7f))))) / (0.3f + _e133)));
    let _e139 = uniforms.fingers;
    n0_1 = f32(_e139);
    let _e141 = r_2;
    let _e142 = (*Rt_1);
    dist = (_e141 - min(_e142, 0.07f));
    let _e145 = n0_1;
    n_1 = _e145;
    l_2 = 0i;
    loop {
        let _e146 = l_2;
        if (_e146 < 5i) {
            let _e148 = l_2;
            fl = f32(_e148);
            let _e150 = th;
            let _e151 = n_1;
            x_1 = (_e150 * _e151);
            let _e153 = x_1;
            c_2 = floor(_e153);
            let _e155 = x_1;
            let _e156 = c_2;
            a_1 = ((_e155 - _e156) - 0.5f);
            let _e159 = a_1;
            side = select(1f, -1f, (_e159 < 0f));
            let _e162 = dist;
            let _e163 = c_2;
            let _e164 = n_1;
            let _e169 = fl;
            param_11 = _e169;
            let _e170 = n_1;
            param_12 = _e170;
            param_13 = (_e163 - (floor((_e163 / _e164)) * _e164));
            let _e171 = a_1;
            param_14 = _e171;
            let _e172 = r_2;
            param_15 = _e172;
            let _e173 = n0_1;
            param_16 = _e173;
            let _e174 = (*Rt_1);
            param_17 = _e174;
            let _e175 = (*fill_1);
            param_18 = _e175;
            let _e176 = vfFinger((&param_11), (&param_12), (&param_13), (&param_14), (&param_15), (&param_16), (&param_17), (&param_18));
            dist = min(_e162, _e176);
            let _e178 = dist;
            let _e179 = c_2;
            let _e180 = side;
            let _e181 = (_e179 + _e180);
            let _e182 = n_1;
            let _e187 = a_1;
            let _e188 = side;
            let _e190 = fl;
            param_19 = _e190;
            let _e191 = n_1;
            param_20 = _e191;
            param_21 = (_e181 - (floor((_e181 / _e182)) * _e182));
            param_22 = (_e187 - _e188);
            let _e192 = r_2;
            param_23 = _e192;
            let _e193 = n0_1;
            param_24 = _e193;
            let _e194 = (*Rt_1);
            param_25 = _e194;
            let _e195 = (*fill_1);
            param_26 = _e195;
            let _e196 = vfFinger((&param_19), (&param_20), (&param_21), (&param_22), (&param_23), (&param_24), (&param_25), (&param_26));
            dist = min(_e178, _e196);
            let _e198 = n_1;
            n_1 = (_e198 * 2f);
            continue;
        } else {
            break;
        }
        continuing {
            let _e200 = l_2;
            l_2 = (_e200 + 1i);
        }
    }
    let _e202 = dist;
    return _e202;
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var asp: vec2<f32>;
    var q_1: vec2<f32>;
    var dir: vec2<f32>;
    var rmax: f32;
    var t: f32;
    var Rt_2: f32;
    var fill_2: f32;
    var grow: f32;
    var d: f32;
    var param_27: vec2<f32>;
    var param_28: f32;
    var param_29: f32;
    var grad: vec2<f32>;
    var param_30: vec2<f32>;
    var param_31: f32;
    var param_32: f32;
    var param_33: vec2<f32>;
    var param_34: f32;
    var param_35: f32;
    var gdir: vec2<f32>;
    var slope: f32;
    var nrm: vec3<f32>;
    var diffuse: f32;
    var spec: f32;
    var suv: vec2<f32>;
    var oil: vec4<f32>;
    var param_36: vec2<f32>;
    var param_37: vec2<f32>;
    var air: vec4<f32>;
    var param_38: vec2<f32>;

    let _e103 = uniforms.ratio;
    asp = vec2<f32>(_e103, 1f);
    let _e105 = (*uv_2);
    let _e107 = uniforms.center;
    let _e109 = asp;
    q_1 = ((_e105 - _e107) * _e109);
    let _e111 = q_1;
    let _e112 = q_1;
    dir = (_e111 / vec2(max(length(_e112), 0.0001f)));
    let _e118 = uniforms.center;
    let _e120 = uniforms.center;
    let _e124 = asp;
    rmax = length((max(_e118, (vec2(1f) - _e120)) * _e124));
    let _e128 = uniforms.progress;
    t = _e128;
    let _e129 = t;
    let _e130 = rmax;
    Rt_2 = ((_e129 * (_e130 + 0.1f)) / 0.55f);
    let _e134 = t;
    fill_2 = clamp(((_e134 - 0.45f) / 0.55f), 0f, 1f);
    let _e138 = Rt_2;
    let _e140 = fill_2;
    let _e141 = fill_2;
    grow = (smoothstep(0f, 0.08f, _e138) * (1f - (_e140 * _e141)));
    let _e145 = q_1;
    param_27 = _e145;
    let _e146 = Rt_2;
    param_28 = _e146;
    let _e147 = fill_2;
    param_29 = _e147;
    let _e148 = vfField((&param_27), (&param_28), (&param_29));
    d = _e148;
    let _e149 = q_1;
    param_30 = (_e149 + vec2<f32>(0.002f, 0f));
    let _e151 = Rt_2;
    param_31 = _e151;
    let _e152 = fill_2;
    param_32 = _e152;
    let _e153 = vfField((&param_30), (&param_31), (&param_32));
    let _e154 = d;
    let _e156 = q_1;
    param_33 = (_e156 + vec2<f32>(0f, 0.002f));
    let _e158 = Rt_2;
    param_34 = _e158;
    let _e159 = fill_2;
    param_35 = _e159;
    let _e160 = vfField((&param_33), (&param_34), (&param_35));
    let _e161 = d;
    grad = (vec2<f32>((_e153 - _e154), (_e160 - _e161)) / vec2(0.002f));
    let _e166 = grad;
    let _e167 = grad;
    gdir = (_e166 / vec2(max(length(_e167), 0.0001f)));
    let _e172 = d;
    let _e178 = grow;
    slope = ((0.4f * exp((-(max(_e172, 0f)) / 0.01f))) * _e178);
    let _e180 = slope;
    let _e182 = gdir;
    let _e183 = (_e182 * -(_e180));
    nrm = normalize(vec3<f32>(_e183.x, _e183.y, 1f));
    let _e188 = nrm;
    diffuse = max((1f + (0.9f * (dot(_e188, vec3<f32>(-0.4511f, 0.5514f, 0.7018f)) - 0.7018f))), 0f);
    let _e194 = nrm;
    spec = max((pow(max(dot(_e194, vec3<f32>(-0.2445f, 0.2989f, 0.9224f)), 0f), 40f) - 0.03951589f), 0f);
    let _e200 = (*uv_2);
    let _e201 = dir;
    let _e203 = d;
    let _e209 = grow;
    let _e211 = asp;
    suv = (_e200 - ((((_e201 * 0.03f) * exp((-(max(_e203, 0f)) / 0.05f))) * _e209) / _e211));
    let _e214 = suv;
    param_36 = _e214;
    let _e215 = vfMirror((&param_36));
    param_37 = _e215;
    let _e216 = getFromColor((&param_37));
    oil = _e216;
    let _e217 = oil;
    let _e219 = diffuse;
    let _e221 = spec;
    let _e224 = oil[3u];
    let _e227 = ((_e217.xyz * _e219) + vec3(((0.4f * _e221) * _e224)));
    oil[0u] = _e227.x;
    oil[1u] = _e227.y;
    oil[2u] = _e227.z;
    let _e234 = (*uv_2);
    param_38 = _e234;
    let _e235 = getToColor((&param_38));
    air = _e235;
    let _e236 = grow;
    let _e238 = d;
    let _e244 = air;
    let _e246 = (_e244.xyz * (1f - ((0.35f * _e236) * exp((min(_e238, 0f) / 0.006f)))));
    air[0u] = _e246.x;
    air[1u] = _e246.y;
    air[2u] = _e246.z;
    let _e253 = air;
    let _e254 = oil;
    let _e255 = d;
    return mix(_e253, _e254, vec4(smoothstep(-0.005f, 0f, _e255)));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.center = vec2<f32>(params.center_x, params.center_y);
    uniforms.fingers = i32(round(params.fingers));
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
