// Adapted from gl-transitions@3.7.0 (ImpactFrames)
struct Params {
    ink: vec4<f32>,
    paper: vec4<f32>,
    accent: vec4<f32>,
    threshold: f32,
    scratches: f32,
    zoom: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    ink: vec4<f32>,
    paper: vec4<f32>,
    accent: vec4<f32>,
    threshold: f32,
    scratches: f32,
    zoom: f32,
}

var<private> uniforms: GlUniforms;


fn getToColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn lum(c: ptr<function, vec3<f32>>) -> f32 {
    let _e75 = (*c);
    return dot(_e75, vec3<f32>(0.299f, 0.587f, 0.114f));
}

fn drawing(c_1: ptr<function, vec4<f32>>, around: ptr<function, f32>, rough: ptr<function, f32>, dark: ptr<function, vec4<f32>>, light: ptr<function, vec4<f32>>) -> vec4<f32> {
    var t: f32;
    var x: f32;
    var param: vec3<f32>;

    let _e83 = uniforms.threshold;
    let _e84 = (*around);
    t = mix(_e83, _e84, 0.35f);
    let _e86 = t;
    let _e88 = t;
    let _e90 = (*c_1);
    param = _e90.xyz;
    let _e92 = lum((&param));
    let _e93 = (*rough);
    x = smoothstep((_e86 - 0.02f), (_e88 + 0.02f), (_e92 + (0.8f * _e93)));
    let _e97 = (*c_1);
    let _e99 = (*dark);
    let _e102 = (*dark)[3u];
    let _e105 = (*c_1);
    let _e107 = (*light);
    let _e110 = (*light)[3u];
    let _e113 = x;
    let _e115 = mix(mix(_e97.xyz, _e99.xyz, vec3(_e102)), mix(_e105.xyz, _e107.xyz, vec3(_e110)), vec3(_e113));
    let _e117 = (*c_1)[3u];
    return vec4<f32>(_e115.x, _e115.y, _e115.z, _e117);
}

fn getFromColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn mirror(v: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e75 = (*v);
    let _e76 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e75 - (floor((_e75 / _e76)) * _e76)))));
}

fn localLum(q: ptr<function, vec2<f32>>, k: ptr<function, vec2<f32>>, incoming: ptr<function, bool>) -> f32 {
    var s: vec2<f32>;
    var i: i32;
    var t_1: f32;
    var o: vec2<f32>;
    var st: vec2<f32>;
    var param_1: vec2<f32>;
    var c_2: vec4<f32>;
    var local: vec4<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var param_4: vec3<f32>;

    s = vec2<f32>(0f, 0f);
    i = 0i;
    loop {
        let _e88 = i;
        if (_e88 < 12i) {
            let _e90 = i;
            t_1 = (2.39996f * f32(_e90));
            let _e93 = i;
            let _e99 = t_1;
            let _e101 = t_1;
            o = (vec2<f32>(cos(_e99), sin(_e101)) * (0.16f * sqrt(((f32(_e93) + 0.5f) / 12f))));
            let _e105 = (*q);
            let _e106 = o;
            let _e108 = (*k);
            param_1 = (((_e105 + _e106) / _e108) + vec2(0.5f));
            let _e112 = mirror((&param_1));
            st = _e112;
            let _e113 = (*incoming);
            if _e113 {
                let _e114 = st;
                param_2 = _e114;
                let _e115 = getToColor((&param_2));
                local = _e115;
            } else {
                let _e116 = st;
                param_3 = _e116;
                let _e117 = getFromColor((&param_3));
                local = _e117;
            }
            let _e118 = local;
            c_2 = _e118;
            let _e119 = c_2;
            param_4 = _e119.xyz;
            let _e121 = lum((&param_4));
            let _e124 = c_2[3u];
            let _e126 = s;
            s = (_e126 + (vec2<f32>(_e121, 1f) * _e124));
            continue;
        } else {
            break;
        }
        continuing {
            let _e128 = i;
            i = (_e128 + 1i);
        }
    }
    let _e131 = s[0u];
    let _e133 = s[1u];
    return (_e131 / max(_e133, 0.0001f));
}

fn gl_hash(n: ptr<function, f32>) -> f32 {
    let _e75 = (*n);
    (*n) = fract((_e75 * 0.1031f));
    let _e78 = (*n);
    let _e80 = (*n);
    (*n) = (_e80 * (_e78 + 33.33f));
    let _e82 = (*n);
    let _e83 = (*n);
    let _e85 = (*n);
    (*n) = (_e85 * (_e82 + _e83));
    let _e87 = (*n);
    return fract(_e87);
}

fn strand(a: ptr<function, f32>, n_1: ptr<function, f32>, seed: ptr<function, f32>) -> f32 {
    var x_1: f32;
    var i_1: f32;
    var lo: f32;
    var param_5: f32;
    var hi: f32;
    var param_6: f32;

    let _e83 = (*a);
    let _e85 = (*n_1);
    x_1 = (fract(_e83) * _e85);
    let _e87 = x_1;
    i_1 = floor(_e87);
    let _e89 = i_1;
    let _e90 = (*n_1);
    let _e95 = (*seed);
    param_5 = ((_e89 - (floor((_e89 / _e90)) * _e90)) + _e95);
    let _e97 = gl_hash((&param_5));
    lo = _e97;
    let _e98 = i_1;
    let _e99 = (_e98 + 1f);
    let _e100 = (*n_1);
    let _e105 = (*seed);
    param_6 = ((_e99 - (floor((_e99 / _e100)) * _e100)) + _e105);
    let _e107 = gl_hash((&param_6));
    hi = _e107;
    let _e108 = lo;
    let _e109 = hi;
    let _e110 = x_1;
    let _e111 = i_1;
    return mix(_e108, _e109, smoothstep(0.3f, 0.7f, (_e110 - _e111)));
}

fn scratch(a_1: ptr<function, f32>, r: ptr<function, f32>) -> f32 {
    var seed_1: f32;
    var ray: f32;
    var param_7: f32;
    var param_8: f32;
    var param_9: f32;
    var param_10: f32;
    var param_11: f32;
    var param_12: f32;
    var param_13: f32;
    var param_14: f32;
    var param_15: f32;

    let _e88 = uniforms.progress;
    seed_1 = (257f * floor(((_e88 * 12f) + 0.5f)));
    let _e93 = (*a_1);
    param_7 = _e93;
    param_8 = 240f;
    let _e94 = seed_1;
    param_9 = _e94;
    let _e95 = strand((&param_7), (&param_8), (&param_9));
    let _e97 = seed_1;
    let _e99 = (*a_1);
    param_10 = _e99;
    param_11 = 97f;
    param_12 = (_e97 + 7f);
    let _e100 = strand((&param_10), (&param_11), (&param_12));
    let _e103 = seed_1;
    let _e105 = (*a_1);
    param_13 = _e105;
    param_14 = 31f;
    param_15 = (_e103 + 3f);
    let _e106 = strand((&param_13), (&param_14), (&param_15));
    ray = (((0.45f * _e95) + (0.35f * _e100)) + (0.2f * _e106));
    let _e110 = uniforms.scratches;
    let _e111 = ray;
    let _e114 = (*r);
    return ((_e110 * (_e111 - 0.5f)) * smoothstep(0.1f, 0.7f, _e114));
}

fn star(r_1: ptr<function, f32>, R: ptr<function, f32>, j: ptr<function, f32>, slope: ptr<function, f32>) -> f32 {
    var d: f32;

    let _e79 = (*R);
    let _e80 = (*j);
    let _e82 = (*r_1);
    let _e84 = (*R);
    let _e85 = (*R);
    let _e87 = (*slope);
    let _e89 = (*slope);
    d = (((_e79 * _e80) - _e82) / sqrt((1f + (((_e84 * _e85) * _e87) * _e89))));
    let _e94 = d;
    let _e96 = (*R);
    return (smoothstep(-0.0015f, 0.0015f, _e94) * smoothstep(0f, 0.004f, _e96));
}

fn fine(r_2: ptr<function, f32>, n_2: ptr<function, f32>) -> f32 {
    let _e76 = (*r_2);
    let _e78 = (*n_2);
    return smoothstep(0.004f, 0.016f, ((6.2831855f * _e76) / _e78));
}

fn jag(a_2: ptr<function, f32>, r_3: ptr<function, f32>) -> f32 {
    var spike: f32;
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
    var param_27: f32;
    var param_28: f32;

    let _e90 = (*a_2);
    param_16 = _e90;
    param_17 = 23f;
    param_18 = 23f;
    let _e91 = strand((&param_16), (&param_17), (&param_18));
    spike = _e91;
    let _e92 = spike;
    let _e94 = spike;
    let _e97 = (*a_2);
    param_19 = _e97;
    param_20 = 53f;
    param_21 = 5f;
    let _e98 = strand((&param_19), (&param_20), (&param_21));
    let _e100 = (*r_3);
    param_22 = _e100;
    param_23 = 53f;
    let _e101 = fine((&param_22), (&param_23));
    let _e104 = (*a_2);
    param_24 = _e104;
    param_25 = 190f;
    param_26 = 11f;
    let _e105 = strand((&param_24), (&param_25), (&param_26));
    let _e107 = (*r_3);
    param_27 = _e107;
    param_28 = 190f;
    let _e108 = fine((&param_27), (&param_28));
    return (((0.75f + ((0.6f * _e92) * _e94)) + mix(0.15f, (0.35f * _e98), _e101)) + mix(0.12f, (0.3f * _e105), _e108));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var k_1: vec2<f32>;
    var p: vec2<f32>;
    var R_1: f32;
    var r_4: f32;
    var a_3: f32;
    var reach: f32;
    var j_1: f32;
    var param_29: f32;
    var param_30: f32;
    var da: f32;
    var slope_1: f32;
    var param_31: f32;
    var param_32: f32;
    var inked: f32;
    var param_33: f32;
    var param_34: f32;
    var param_35: f32;
    var param_36: f32;
    var swap: f32;
    var param_37: f32;
    var param_38: f32;
    var param_39: f32;
    var param_40: f32;
    var color: f32;
    var param_41: f32;
    var param_42: f32;
    var param_43: f32;
    var param_44: f32;
    var rough_1: f32;
    var local_1: f32;
    var param_45: f32;
    var param_46: f32;
    var A: vec4<f32>;
    var B: vec4<f32>;
    var q_1: vec2<f32>;
    var param_47: vec2<f32>;
    var param_48: vec2<f32>;
    var param_49: vec2<f32>;
    var param_50: vec2<f32>;
    var param_51: bool;
    var param_52: vec4<f32>;
    var param_53: f32;
    var param_54: f32;
    var param_55: vec4<f32>;
    var param_56: vec4<f32>;
    var q_2: vec2<f32>;
    var param_57: vec2<f32>;
    var param_58: vec2<f32>;
    var param_59: vec2<f32>;
    var param_60: vec2<f32>;
    var param_61: bool;
    var param_62: vec4<f32>;
    var param_63: f32;
    var param_64: f32;
    var param_65: vec4<f32>;
    var param_66: vec4<f32>;
    var col: vec4<f32>;
    var local_2: vec4<f32>;
    var phi_572_: bool;

    let _e134 = uniforms.ratio;
    k_1 = vec2<f32>(_e134, 1f);
    let _e136 = (*uv_2);
    let _e139 = k_1;
    p = ((_e136 - vec2(0.5f)) * _e139);
    let _e141 = k_1;
    R_1 = (0.5f * length(_e141));
    let _e144 = p;
    r_4 = length(_e144);
    let _e147 = p[1u];
    let _e149 = p[0u];
    a_3 = (atan2(_e147, (_e149 + 0.000001f)) / 6.2831855f);
    let _e153 = R_1;
    reach = (1.5f * _e153);
    let _e155 = a_3;
    param_29 = _e155;
    let _e156 = r_4;
    param_30 = _e156;
    let _e157 = jag((&param_29), (&param_30));
    j_1 = _e157;
    let _e158 = r_4;
    da = (0.0006f / (_e158 + 0.01f));
    let _e161 = a_3;
    let _e162 = da;
    param_31 = (_e161 + _e162);
    let _e164 = r_4;
    param_32 = _e164;
    let _e165 = jag((&param_31), (&param_32));
    let _e166 = j_1;
    slope_1 = ((_e165 - _e166) / 0.0037699111f);
    let _e169 = reach;
    let _e171 = uniforms.progress;
    let _e175 = r_4;
    param_33 = _e175;
    param_34 = (_e169 * (1f - smoothstep(0f, 0.28f, _e171)));
    let _e176 = j_1;
    param_35 = _e176;
    let _e177 = slope_1;
    param_36 = _e177;
    let _e178 = star((&param_33), (&param_34), (&param_35), (&param_36));
    inked = (1f - _e178);
    let _e180 = reach;
    let _e182 = uniforms.progress;
    let _e185 = r_4;
    param_37 = _e185;
    param_38 = (_e180 * smoothstep(0.41f, 0.6f, _e182));
    let _e186 = j_1;
    param_39 = _e186;
    let _e187 = slope_1;
    param_40 = _e187;
    let _e188 = star((&param_37), (&param_38), (&param_39), (&param_40));
    swap = _e188;
    let _e189 = reach;
    let _e191 = uniforms.progress;
    let _e194 = r_4;
    param_41 = _e194;
    param_42 = (_e189 * smoothstep(0.62f, 0.95f, _e191));
    let _e195 = j_1;
    param_43 = _e195;
    let _e196 = slope_1;
    param_44 = _e196;
    let _e197 = star((&param_41), (&param_42), (&param_43), (&param_44));
    color = _e197;
    let _e198 = inked;
    let _e200 = swap;
    let _e202 = ((_e198 > 0f) && (_e200 < 1f));
    phi_572_ = _e202;
    if !(_e202) {
        let _e204 = swap;
        let _e206 = color;
        phi_572_ = ((_e204 > 0f) && (_e206 < 1f));
    }
    let _e210 = phi_572_;
    if _e210 {
        let _e211 = r_4;
        let _e212 = R_1;
        let _e214 = a_3;
        param_45 = _e214;
        param_46 = (_e211 / _e212);
        let _e215 = scratch((&param_45), (&param_46));
        local_1 = _e215;
    } else {
        local_1 = 0f;
    }
    let _e216 = local_1;
    rough_1 = _e216;
    A = vec4<f32>(0f, 0f, 0f, 0f);
    B = vec4<f32>(0f, 0f, 0f, 0f);
    let _e217 = swap;
    if (_e217 < 1f) {
        let _e219 = p;
        let _e221 = uniforms.zoom;
        let _e223 = uniforms.progress;
        q_1 = (_e219 * (1f - (_e221 * smoothstep(0f, 0.5f, _e223))));
        let _e228 = q_1;
        let _e229 = k_1;
        param_47 = ((_e228 / _e229) + vec2(0.5f));
        let _e233 = mirror((&param_47));
        param_48 = _e233;
        let _e234 = getFromColor((&param_48));
        A = _e234;
        let _e235 = inked;
        if (_e235 > 0f) {
            let _e237 = A;
            let _e238 = q_1;
            param_49 = _e238;
            let _e239 = k_1;
            param_50 = _e239;
            param_51 = false;
            let _e240 = localLum((&param_49), (&param_50), (&param_51));
            let _e241 = A;
            param_52 = _e241;
            param_53 = _e240;
            let _e242 = rough_1;
            param_54 = _e242;
            let _e244 = uniforms.ink;
            param_55 = _e244;
            let _e246 = uniforms.paper;
            param_56 = _e246;
            let _e247 = drawing((&param_52), (&param_53), (&param_54), (&param_55), (&param_56));
            let _e248 = inked;
            A = mix(_e237, _e247, vec4(_e248));
        }
    }
    let _e251 = swap;
    if (_e251 > 0f) {
        let _e253 = p;
        let _e255 = uniforms.zoom;
        let _e257 = uniforms.progress;
        q_2 = (_e253 * (1f - (_e255 * (1f - smoothstep(0.4f, 1f, _e257)))));
        let _e263 = q_2;
        let _e264 = k_1;
        param_57 = ((_e263 / _e264) + vec2(0.5f));
        let _e268 = mirror((&param_57));
        param_58 = _e268;
        let _e269 = getToColor((&param_58));
        B = _e269;
        let _e270 = color;
        if (_e270 < 1f) {
            let _e272 = q_2;
            param_59 = _e272;
            let _e273 = k_1;
            param_60 = _e273;
            param_61 = true;
            let _e274 = localLum((&param_59), (&param_60), (&param_61));
            let _e275 = B;
            param_62 = _e275;
            param_63 = _e274;
            let _e276 = rough_1;
            param_64 = _e276;
            let _e278 = uniforms.accent;
            param_65 = _e278;
            let _e280 = uniforms.paper;
            param_66 = _e280;
            let _e281 = drawing((&param_62), (&param_63), (&param_64), (&param_65), (&param_66));
            let _e282 = B;
            let _e283 = color;
            B = mix(_e281, _e282, vec4(_e283));
        }
    }
    let _e286 = A;
    let _e289 = A[3u];
    let _e290 = (_e286.xyz * _e289);
    let _e292 = A[3u];
    let _e297 = B;
    let _e300 = B[3u];
    let _e301 = (_e297.xyz * _e300);
    let _e303 = B[3u];
    let _e308 = swap;
    col = mix(vec4<f32>(_e290.x, _e290.y, _e290.z, _e292), vec4<f32>(_e301.x, _e301.y, _e301.z, _e303), vec4(_e308));
    let _e312 = col[3u];
    if (_e312 > 0f) {
        let _e314 = col;
        let _e317 = col[3u];
        let _e319 = (_e314.xyz / vec3(_e317));
        let _e321 = col[3u];
        local_2 = vec4<f32>(_e319.x, _e319.y, _e319.z, _e321);
    } else {
        local_2 = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e326 = local_2;
    return _e326;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.ink = params.ink;
    uniforms.paper = params.paper;
    uniforms.accent = params.accent;
    uniforms.threshold = params.threshold;
    uniforms.scratches = params.scratches;
    uniforms.zoom = params.zoom;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
