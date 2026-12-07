// Adapted from gl-transitions@3.7.0 (RingsWipe)
struct Params {
    count: f32,
    center_x: f32,
    center_y: f32,
    stagger: f32,
    radial: f32,
    border_width: f32,
    border_color: vec4<f32>,
    smoothness: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    count: i32,
    center: vec2<f32>,
    stagger: f32,
    radial: i32,
    borderWidth: f32,
    borderColor: vec4<f32>,
    smoothness: f32,
}

var<private> uniforms: GlUniforms;


fn ringMask(i: ptr<function, f32>, lp: ptr<function, f32>, w: ptr<function, f32>, rad: ptr<function, f32>, a: ptr<function, f32>, s: ptr<function, f32>) -> f32 {
    var odd: bool;
    var e: f32;
    var f: f32;
    var x: f32;
    var dist: f32;
    var local: f32;
    var aa: f32;
    var local_1: f32;
    var arc: f32;
    var e_1: f32;
    var lo: f32;
    var hi: f32;
    var dist_1: f32;

    let _e51 = (*i);
    odd = ((_e51 - (floor((_e51 / 2f)) * 2f)) > 0.5f);
    let _e58 = uniforms.radial;
    if (_e58 != 0i) {
        let _e60 = (*s);
        let _e61 = (*w);
        e = (_e60 / _e61);
        let _e63 = e;
        let _e65 = e;
        let _e67 = (*lp);
        f = mix(-(_e63), (1f + _e65), _e67);
        let _e69 = (*rad);
        let _e70 = (*i);
        let _e71 = (*w);
        let _e74 = (*w);
        x = clamp(((_e69 - (_e70 * _e71)) / _e74), 0f, 1f);
        let _e77 = odd;
        if _e77 {
            let _e78 = f;
            let _e79 = x;
            local = (_e78 - (1f - _e79));
        } else {
            let _e82 = f;
            let _e83 = x;
            local = (_e82 - _e83);
        }
        let _e85 = local;
        let _e86 = (*w);
        dist = (_e85 * _e86);
        let _e88 = (*s);
        let _e90 = (*s);
        let _e91 = dist;
        return smoothstep(-(_e88), _e90, _e91);
    }
    let _e93 = odd;
    if _e93 {
        let _e94 = (*a);
        local_1 = (1f - _e94);
    } else {
        let _e96 = (*a);
        local_1 = _e96;
    }
    let _e97 = local_1;
    aa = _e97;
    let _e98 = (*rad);
    let _e99 = (*s);
    arc = (6.2831855f * max(_e98, _e99));
    let _e102 = (*s);
    let _e103 = arc;
    e_1 = (_e102 / _e103);
    let _e105 = e_1;
    let _e106 = e_1;
    let _e108 = (*lp);
    lo = mix(_e105, -(_e106), _e108);
    let _e110 = e_1;
    let _e112 = e_1;
    let _e114 = (*lp);
    hi = mix(-(_e110), (1f + _e112), _e114);
    let _e116 = aa;
    let _e117 = lo;
    let _e119 = hi;
    let _e120 = aa;
    let _e123 = aa;
    let _e125 = lo;
    let _e127 = hi;
    let _e128 = aa;
    dist_1 = max(min((_e116 - _e117), (_e119 - _e120)), min(((_e123 - 1f) - _e125), ((_e127 - _e128) + 1f)));
    let _e133 = (*s);
    let _e135 = (*s);
    let _e136 = dist_1;
    let _e137 = arc;
    return smoothstep(-(_e133), _e135, (_e136 * _e137));
}

fn ringProgress(i_1: ptr<function, f32>, k: ptr<function, f32>, d: ptr<function, f32>, t: ptr<function, f32>) -> f32 {
    let _e36 = (*t);
    let _e37 = (*i_1);
    let _e38 = (*k);
    let _e40 = (*d);
    let _e43 = (*d);
    return clamp(((_e36 - ((_e37 * _e38) * _e40)) / _e43), 0f, 1f);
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
    var a_1: vec4<f32>;
    var param: vec2<f32>;
    var b: vec4<f32>;
    var param_1: vec2<f32>;
    var n: f32;
    var local_2: i32;
    var p: vec2<f32>;
    var far: vec2<f32>;
    var R: f32;
    var w_1: f32;
    var rad_1: f32;
    var turn: f32;
    var local_3: f32;
    var s_1: f32;
    var t_1: f32;
    var k_1: f32;
    var d_1: f32;
    var j: f32;
    var inner: f32;
    var outer: f32;
    var li: f32;
    var param_2: f32;
    var param_3: f32;
    var param_4: f32;
    var param_5: f32;
    var lo_1: f32;
    var param_6: f32;
    var param_7: f32;
    var param_8: f32;
    var param_9: f32;
    var m: f32;
    var param_10: f32;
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
    var c: vec4<f32>;
    var on: f32;
    var hw: f32;
    var line: f32;
    var o: f32;
    var local_4: vec4<f32>;
    var phi_433_: bool;

    let _e82 = (*uv_2);
    param = _e82;
    let _e83 = getFromColor((&param));
    a_1 = _e83;
    let _e84 = (*uv_2);
    param_1 = _e84;
    let _e85 = getToColor((&param_1));
    b = _e85;
    let _e87 = uniforms.count;
    if (_e87 < 1i) {
        local_2 = 1i;
    } else {
        let _e90 = uniforms.count;
        local_2 = _e90;
    }
    let _e91 = local_2;
    n = f32(_e91);
    let _e93 = (*uv_2);
    let _e95 = uniforms.center;
    let _e98 = uniforms.ratio;
    p = ((_e93 - _e95) * vec2<f32>(_e98, 1f));
    let _e102 = uniforms.center;
    let _e104 = uniforms.center;
    let _e109 = uniforms.ratio;
    far = (max(_e102, (vec2(1f) - _e104)) * vec2<f32>(_e109, 1f));
    let _e112 = far;
    R = (length(_e112) + 0.0015f);
    let _e115 = R;
    let _e116 = n;
    w_1 = (_e115 / _e116);
    let _e118 = p;
    rad_1 = length(_e118);
    let _e120 = rad_1;
    if (_e120 > 0f) {
        let _e123 = p[0u];
        let _e125 = p[1u];
        local_3 = fract((atan2(_e123, _e125) / 6.2831855f));
    } else {
        local_3 = 0f;
    }
    let _e129 = local_3;
    turn = _e129;
    let _e131 = uniforms.smoothness;
    let _e132 = w_1;
    s_1 = max(min(_e131, (0.25f * _e132)), 0.0015f);
    let _e137 = uniforms.progress;
    let _e139 = uniforms.progress;
    let _e141 = uniforms.progress;
    let _e144 = uniforms.progress;
    t_1 = mix(_e137, ((_e139 * _e141) * (3f - (2f * _e144))), 0.35f);
    let _e150 = uniforms.stagger;
    k_1 = clamp(_e150, 0f, 1f);
    let _e152 = k_1;
    let _e153 = n;
    d_1 = (1f / (1f + (_e152 * (_e153 - 1f))));
    let _e158 = rad_1;
    let _e159 = w_1;
    j = floor(((_e158 / _e159) + 0.5f));
    let _e163 = j;
    let _e165 = n;
    inner = clamp((_e163 - 1f), 0f, (_e165 - 1f));
    let _e168 = j;
    let _e169 = n;
    outer = clamp(_e168, 0f, (_e169 - 1f));
    let _e172 = inner;
    param_2 = _e172;
    let _e173 = k_1;
    param_3 = _e173;
    let _e174 = d_1;
    param_4 = _e174;
    let _e175 = t_1;
    param_5 = _e175;
    let _e176 = ringProgress((&param_2), (&param_3), (&param_4), (&param_5));
    li = _e176;
    let _e177 = outer;
    param_6 = _e177;
    let _e178 = k_1;
    param_7 = _e178;
    let _e179 = d_1;
    param_8 = _e179;
    let _e180 = t_1;
    param_9 = _e180;
    let _e181 = ringProgress((&param_6), (&param_7), (&param_8), (&param_9));
    lo_1 = _e181;
    let _e182 = inner;
    param_10 = _e182;
    let _e183 = li;
    param_11 = _e183;
    let _e184 = w_1;
    param_12 = _e184;
    let _e185 = rad_1;
    param_13 = _e185;
    let _e186 = turn;
    param_14 = _e186;
    let _e187 = s_1;
    param_15 = _e187;
    let _e188 = ringMask((&param_10), (&param_11), (&param_12), (&param_13), (&param_14), (&param_15));
    let _e189 = outer;
    param_16 = _e189;
    let _e190 = lo_1;
    param_17 = _e190;
    let _e191 = w_1;
    param_18 = _e191;
    let _e192 = rad_1;
    param_19 = _e192;
    let _e193 = turn;
    param_20 = _e193;
    let _e194 = s_1;
    param_21 = _e194;
    let _e195 = ringMask((&param_16), (&param_17), (&param_18), (&param_19), (&param_20), (&param_21));
    let _e196 = rad_1;
    let _e197 = j;
    let _e198 = w_1;
    m = mix(_e188, _e195, smoothstep(-0.0015f, 0.0015f, (_e196 - (_e197 * _e198))));
    let _e203 = a_1;
    let _e206 = a_1[3u];
    let _e207 = (_e203.xyz * _e206);
    let _e209 = a_1[3u];
    let _e214 = b;
    let _e217 = b[3u];
    let _e218 = (_e214.xyz * _e217);
    let _e220 = b[3u];
    let _e225 = m;
    c = mix(vec4<f32>(_e207.x, _e207.y, _e207.z, _e209), vec4<f32>(_e218.x, _e218.y, _e218.z, _e220), vec4(_e225));
    let _e229 = uniforms.borderWidth;
    let _e231 = j;
    let _e233 = ((_e229 > 0f) && (_e231 >= 1f));
    phi_433_ = _e233;
    if _e233 {
        let _e234 = j;
        let _e235 = n;
        phi_433_ = (_e234 <= (_e235 - 1f));
    }
    let _e239 = phi_433_;
    if _e239 {
        let _e240 = li;
        let _e242 = lo_1;
        on = min(1f, ((4f * _e240) * (1f - _e242)));
        let _e247 = uniforms.borderWidth;
        let _e249 = w_1;
        hw = min((0.5f * _e247), ((0.5f * _e249) - 0.0015f));
        let _e253 = hw;
        let _e255 = hw;
        let _e257 = rad_1;
        let _e258 = j;
        let _e259 = w_1;
        let _e266 = uniforms.borderWidth;
        line = ((1f - smoothstep((_e253 - 0.0015f), (_e255 + 0.0015f), abs((_e257 - (_e258 * _e259))))) * min(1f, (_e266 / 0.003f)));
        let _e272 = uniforms.borderColor[3u];
        let _e273 = line;
        let _e275 = on;
        o = ((_e272 * _e273) * _e275);
        let _e278 = uniforms.borderColor;
        let _e280 = o;
        let _e281 = (_e278.xyz * _e280);
        let _e282 = o;
        let _e287 = c;
        let _e288 = o;
        c = (vec4<f32>(_e281.x, _e281.y, _e281.z, _e282) + (_e287 * (1f - _e288)));
    }
    let _e293 = c[3u];
    if (_e293 > 0f) {
        let _e295 = c;
        let _e298 = c[3u];
        let _e300 = (_e295.xyz / vec3(_e298));
        let _e302 = c[3u];
        local_4 = vec4<f32>(_e300.x, _e300.y, _e300.z, _e302);
    } else {
        local_4 = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e307 = local_4;
    return _e307;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.count = i32(round(params.count));
    uniforms.center = vec2<f32>(params.center_x, params.center_y);
    uniforms.stagger = params.stagger;
    uniforms.radial = select(0i, 1i, params.radial >= 0.5);
    uniforms.borderWidth = params.border_width;
    uniforms.borderColor = params.border_color;
    uniforms.smoothness = params.smoothness;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
