// Adapted from gl-transitions@3.7.0 (StrobeToss)
struct Params {
    flashes: f32,
    pop: f32,
    dim: f32,
    border: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    flashes: i32,
    pop: f32,
    dim: f32,
    border: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn growth(t: ptr<function, f32>) -> f32 {
    let _e49 = (*t);
    return smoothstep(0.5f, 1f, _e49);
}

fn getToColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn edgeDist(l: ptr<function, vec2<f32>>, P: ptr<function, vec4<f32>>, box: ptr<function, vec2<f32>>) -> f32 {
    var e: vec2<f32>;

    let _e52 = (*l);
    let _e54 = (*box);
    let _e57 = (*P)[2u];
    e = (abs(_e52) - ((_e54 * 0.5f) * _e57));
    let _e61 = e[0u];
    let _e63 = e[1u];
    return max(_e61, _e63);
}

fn pose(t_1: ptr<function, f32>, box_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    var u: f32;
    var g: f32;
    var param: f32;
    var a: f32;
    var r: vec2<f32>;
    var c: vec2<f32>;

    let _e56 = (*t_1);
    u = (1f - pow((1f - clamp((_e56 / 0.8f), 0f, 1f)), 1.6f));
    let _e62 = (*t_1);
    param = _e62;
    let _e63 = growth((&param));
    g = _e63;
    let _e64 = u;
    a = (3.4915926f - (3.3415926f * _e64));
    let _e68 = (*box_1)[0u];
    let _e70 = (*box_1);
    let _e77 = (*box_1)[0u];
    let _e80 = u;
    r = vec2<f32>(mix(((((0.5f * _e68) + (0.15f * length(_e70))) + 0.07f) / 0.93f), (0.31f * max(_e77, 1f)), sqrt(_e80)), 0.3f);
    let _e84 = r;
    let _e85 = a;
    let _e87 = a;
    c = ((_e84 * vec2<f32>(cos(_e85), sin(_e87))) + vec2<f32>(0f, 0.04f));
    let _e92 = c;
    let _e93 = g;
    let _e95 = (_e92 * (1f - _e93));
    let _e96 = g;
    let _e97 = g;
    let _e100 = u;
    let _e103 = g;
    let _e106 = g;
    let _e109 = u;
    return vec4<f32>(_e95.x, _e95.y, mix(0.3f, 1f, (_e96 * _e97)), ((((0.9f * (_e100 - 0.5f)) * (1f - _e103)) * (1f - _e106)) - (0.6f * (1f - _e109))));
}

fn card(acc: ptr<function, vec4<f32>>, q: ptr<function, vec2<f32>>, box_2: ptr<function, vec2<f32>>, t_2: ptr<function, f32>, age: ptr<function, f32>, shadow: ptr<function, f32>, flash: ptr<function, f32>, px: ptr<function, f32>) -> vec4<f32> {
    var P_1: vec4<f32>;
    var param_1: f32;
    var param_2: vec2<f32>;
    var k: f32;
    var param_3: f32;
    var c_1: f32;
    var s: f32;
    var rot: mat2x2<f32>;
    var l_1: vec2<f32>;
    var ds: f32;
    var param_4: vec2<f32>;
    var param_5: vec4<f32>;
    var param_6: vec2<f32>;
    var d: f32;
    var param_7: vec2<f32>;
    var param_8: vec4<f32>;
    var param_9: vec2<f32>;
    var aa: f32;
    var cov: f32;
    var col: vec4<f32>;
    var param_10: vec2<f32>;

    let _e77 = (*t_2);
    param_1 = _e77;
    let _e78 = (*box_2);
    param_2 = _e78;
    let _e79 = pose((&param_1), (&param_2));
    P_1 = _e79;
    let _e80 = (*t_2);
    param_3 = _e80;
    let _e81 = growth((&param_3));
    k = (1f - _e81);
    let _e84 = P_1[3u];
    c_1 = cos(_e84);
    let _e87 = P_1[3u];
    s = sin(_e87);
    let _e89 = c_1;
    let _e90 = s;
    let _e92 = s;
    let _e93 = c_1;
    rot = mat2x2<f32>(vec2<f32>(_e89, -(_e90)), vec2<f32>(_e92, _e93));
    let _e97 = rot;
    let _e98 = (*q);
    let _e99 = P_1;
    l_1 = (_e97 * (_e98 - _e99.xy));
    let _e103 = l_1;
    let _e104 = rot;
    let _e106 = k;
    param_4 = (_e103 - ((_e104 * vec2<f32>(0.018f, -0.026f)) * _e106));
    let _e109 = P_1;
    param_5 = _e109;
    let _e110 = (*box_2);
    param_6 = _e110;
    let _e111 = edgeDist((&param_4), (&param_5), (&param_6));
    ds = _e111;
    let _e112 = (*shadow);
    let _e114 = k;
    let _e117 = ds;
    let _e122 = (*acc);
    let _e124 = (_e122.xyz * (1f - (((0.5f * _e112) * sqrt(_e114)) * (1f - smoothstep(-0.02f, 0.03f, _e117)))));
    (*acc)[0u] = _e124.x;
    (*acc)[1u] = _e124.y;
    (*acc)[2u] = _e124.z;
    let _e131 = l_1;
    param_7 = _e131;
    let _e132 = P_1;
    param_8 = _e132;
    let _e133 = (*box_2);
    param_9 = _e133;
    let _e134 = edgeDist((&param_7), (&param_8), (&param_9));
    d = _e134;
    let _e135 = (*px);
    let _e136 = k;
    aa = (_e135 * clamp((_e136 * 12f), 0.0001f, 1f));
    let _e140 = d;
    let _e141 = aa;
    cov = clamp((0.5f - (_e140 / _e141)), 0f, 1f);
    let _e145 = l_1;
    let _e146 = (*box_2);
    let _e148 = P_1[2u];
    param_10 = clamp(((_e145 / (_e146 * _e148)) + vec2(0.5f)), vec2(0f), vec2(1f));
    let _e156 = getToColor((&param_10));
    col = _e156;
    let _e157 = col;
    let _e159 = uniforms.border;
    let _e160 = d;
    let _e161 = k;
    let _e165 = aa;
    col = mix(_e157, _e159, vec4(clamp((0.5f + ((_e160 + (0.016f * sqrt(_e161))) / _e165)), 0f, 1f)));
    let _e171 = (*age);
    let _e174 = k;
    let _e177 = col;
    let _e179 = (_e177.xyz * (1f - ((0.3f * clamp(_e171, 0f, 1f)) * _e174)));
    col[0u] = _e179.x;
    col[1u] = _e179.y;
    col[2u] = _e179.z;
    let _e186 = col;
    let _e188 = (*flash);
    let _e189 = k;
    let _e192 = mix(_e186.xyz, vec3<f32>(1f, 1f, 1f), vec3((_e188 * _e189)));
    col[0u] = _e192.x;
    col[1u] = _e192.y;
    col[2u] = _e192.z;
    let _e199 = (*acc);
    let _e200 = col;
    let _e201 = cov;
    return mix(_e199, _e200, vec4(_e201));
}

fn getFromColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var box_3: vec2<f32>;
    var q_1: vec2<f32>;
    var px_1: f32;
    var p: f32;
    var acc_1: vec4<f32>;
    var param_11: vec2<f32>;
    var n: f32;
    var i: i32;
    var t_3: f32;
    var age_1: f32;
    var param_12: vec4<f32>;
    var param_13: vec2<f32>;
    var param_14: vec2<f32>;
    var param_15: f32;
    var param_16: f32;
    var param_17: f32;
    var param_18: f32;
    var param_19: f32;
    var last: f32;
    var flash_1: f32;
    var param_20: vec4<f32>;
    var param_21: vec2<f32>;
    var param_22: vec2<f32>;
    var param_23: f32;
    var param_24: f32;
    var param_25: f32;
    var param_26: f32;
    var param_27: f32;
    var param_28: f32;

    let _e79 = uniforms.ratio;
    box_3 = vec2<f32>(_e79, 1f);
    let _e81 = (*uv_2);
    let _e84 = box_3;
    q_1 = ((_e81 - vec2(0.5f)) * _e84);
    px_1 = 0.002f;
    let _e87 = uniforms.progress;
    p = _e87;
    let _e88 = (*uv_2);
    param_11 = _e88;
    let _e89 = getFromColor((&param_11));
    acc_1 = _e89;
    let _e91 = uniforms.dim;
    let _e93 = p;
    let _e97 = acc_1;
    let _e99 = (_e97.xyz * (1f - (clamp(_e91, 0f, 1f) * smoothstep(0f, 0.5f, _e93))));
    acc_1[0u] = _e99.x;
    acc_1[1u] = _e99.y;
    acc_1[2u] = _e99.z;
    let _e107 = uniforms.flashes;
    n = clamp(f32(_e107), 2f, 10f);
    i = 1i;
    loop {
        let _e110 = i;
        if (_e110 <= 10i) {
            let _e112 = i;
            let _e114 = n;
            t_3 = (f32(_e112) / (_e114 + 1f));
            let _e117 = i;
            let _e119 = n;
            let _e121 = t_3;
            let _e122 = p;
            if ((f32(_e117) > _e119) || (_e121 > _e122)) {
                break;
            }
            let _e125 = p;
            let _e126 = t_3;
            let _e128 = n;
            age_1 = ((_e125 - _e126) * (_e128 + 1f));
            let _e131 = age_1;
            let _e133 = acc_1;
            param_12 = _e133;
            let _e134 = q_1;
            param_13 = _e134;
            let _e135 = box_3;
            param_14 = _e135;
            let _e136 = t_3;
            param_15 = _e136;
            let _e137 = age_1;
            param_16 = _e137;
            param_17 = smoothstep(0f, 0.6f, _e131);
            param_18 = 0f;
            let _e138 = px_1;
            param_19 = _e138;
            let _e139 = card((&param_12), (&param_13), (&param_14), (&param_15), (&param_16), (&param_17), (&param_18), (&param_19));
            acc_1 = _e139;
            continue;
        } else {
            break;
        }
        continuing {
            let _e140 = i;
            i = (_e140 + 1i);
        }
    }
    let _e142 = p;
    let _e143 = n;
    let _e147 = n;
    last = min(floor((_e142 * (_e143 + 1f))), _e147);
    let _e150 = uniforms.pop;
    let _e152 = last;
    let _e155 = p;
    let _e156 = n;
    let _e159 = last;
    flash_1 = ((clamp(_e150, 0f, 1f) * step(1f, _e152)) * exp((-(((_e155 * (_e156 + 1f)) - _e159)) * 9f)));
    let _e165 = flash_1;
    let _e167 = acc_1;
    param_20 = _e167;
    let _e168 = q_1;
    param_21 = _e168;
    let _e169 = box_3;
    param_22 = _e169;
    let _e170 = p;
    param_23 = _e170;
    param_24 = -1f;
    param_25 = 1f;
    param_26 = (0.6f * _e165);
    let _e171 = px_1;
    param_27 = _e171;
    let _e172 = card((&param_20), (&param_21), (&param_22), (&param_23), (&param_24), (&param_25), (&param_26), (&param_27));
    acc_1 = _e172;
    let _e173 = flash_1;
    let _e175 = p;
    param_28 = _e175;
    let _e176 = growth((&param_28));
    let _e179 = acc_1;
    let _e182 = (_e179.xyz + vec3(((0.15f * _e173) * (1f - _e176))));
    acc_1[0u] = _e182.x;
    acc_1[1u] = _e182.y;
    acc_1[2u] = _e182.z;
    let _e189 = acc_1;
    return _e189;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.flashes = i32(round(params.flashes));
    uniforms.pop = params.pop;
    uniforms.dim = params.dim;
    uniforms.border = params.border;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
