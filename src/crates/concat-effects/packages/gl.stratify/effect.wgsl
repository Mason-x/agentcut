// Adapted from gl-transitions@3.7.0 (Stratify)
struct Params {
    shadow: f32,
    softness: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    shadow: f32,
    softness: f32,
}

var<private> uniforms: GlUniforms;


fn getToColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn unit(r: ptr<function, f32>) -> vec2<f32> {
    let _e46 = (*r);
    let _e48 = uniforms.ratio;
    let _e51 = (*r);
    let _e53 = uniforms.ratio;
    return vec2<f32>((_e46 / max(_e48, 1f)), (_e51 * min(_e53, 1f)));
}

fn getFromColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn gl_luma(p: ptr<function, vec2<f32>>) -> f32 {
    var param: vec2<f32>;

    let _e47 = (*p);
    param = _e47;
    let _e48 = getFromColor((&param));
    return dot(_e48.xyz, vec3<f32>(0.299f, 0.587f, 0.114f));
}

fn around(p_1: ptr<function, vec2<f32>>) -> f32 {
    var d: vec2<f32>;
    var param_1: f32;
    var sum: f32;
    var i: i32;
    var a: f32;
    var q: vec2<f32>;
    var param_2: vec2<f32>;

    param_1 = 0.05f;
    let _e53 = unit((&param_1));
    d = _e53;
    sum = 0f;
    i = 0i;
    loop {
        let _e54 = i;
        if (_e54 < 5i) {
            let _e56 = i;
            a = ((1.2566f * f32(_e56)) + 0.3f);
            let _e60 = (*p_1);
            let _e61 = d;
            let _e62 = a;
            let _e64 = a;
            q = (_e60 + (_e61 * vec2<f32>(cos(_e62), sin(_e64))));
            let _e69 = q;
            let _e70 = vec2(2f);
            param_2 = (vec2(1f) - abs((vec2(1f) - (_e69 - (floor((_e69 / _e70)) * _e70)))));
            let _e80 = gl_luma((&param_2));
            let _e81 = sum;
            sum = (_e81 + _e80);
            continue;
        } else {
            break;
        }
        continuing {
            let _e83 = i;
            i = (_e83 + 1i);
        }
    }
    let _e85 = sum;
    return (0.2f * _e85);
}

fn lightness(p_2: ptr<function, vec2<f32>>, c: ptr<function, vec4<f32>>, th: ptr<function, f32>, soft: ptr<function, f32>) -> f32 {
    var param_3: vec2<f32>;

    let _e50 = (*th);
    let _e51 = (*soft);
    let _e53 = (*th);
    let _e54 = (*soft);
    let _e57 = (*c);
    let _e61 = (*th);
    let _e62 = (*th);
    let _e64 = (*p_2);
    param_3 = _e64;
    let _e65 = around((&param_3));
    return (smoothstep((_e50 - _e51), ((_e53 + _e54) + 0.0001f), dot(_e57.xyz, vec3<f32>(0.299f, 0.587f, 0.114f))) * smoothstep(_e61, (_e62 + 0.08f), _e65));
}

fn inside(y: ptr<function, f32>, aa: ptr<function, f32>) -> f32 {
    let _e47 = (*y);
    let _e48 = (*y);
    let _e51 = (*aa);
    return clamp(((min(_e47, (1f - _e48)) / _e51) + 0.5f), 0f, 1f);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var th_1: f32;
    var param_4: vec2<f32>;
    var param_5: vec2<f32>;
    var param_6: vec2<f32>;
    var param_7: vec2<f32>;
    var t: f32;
    var rise: f32;
    var sink: f32;
    var lift: f32;
    var aa_1: f32;
    var pL: vec2<f32>;
    var pD: vec2<f32>;
    var light: vec4<f32>;
    var param_8: vec2<f32>;
    var dark: vec4<f32>;
    var param_9: vec2<f32>;
    var mL: f32;
    var param_10: f32;
    var param_11: f32;
    var param_12: vec2<f32>;
    var param_13: vec4<f32>;
    var param_14: f32;
    var param_15: f32;
    var mD: f32;
    var param_16: f32;
    var param_17: f32;
    var param_18: vec2<f32>;
    var param_19: vec4<f32>;
    var param_20: f32;
    var param_21: f32;
    var wD: f32;
    var so: vec2<f32>;
    var param_22: f32;
    var sL: vec2<f32>;
    var sD: vec2<f32>;
    var shL: f32;
    var param_23: f32;
    var param_24: f32;
    var param_25: vec2<f32>;
    var param_26: vec2<f32>;
    var param_27: vec4<f32>;
    var param_28: f32;
    var param_29: f32;
    var shD: f32;
    var param_30: f32;
    var param_31: f32;
    var param_32: vec2<f32>;
    var param_33: vec2<f32>;
    var param_34: vec4<f32>;
    var param_35: f32;
    var param_36: f32;
    var to: vec4<f32>;
    var param_37: vec2<f32>;

    param_4 = vec2<f32>(0.25f, 0.25f);
    let _e99 = gl_luma((&param_4));
    param_5 = vec2<f32>(0.75f, 0.75f);
    let _e100 = gl_luma((&param_5));
    param_6 = vec2<f32>(0.25f, 0.75f);
    let _e102 = gl_luma((&param_6));
    param_7 = vec2<f32>(0.75f, 0.25f);
    let _e104 = gl_luma((&param_7));
    th_1 = (0.25f * (((_e99 + _e100) + _e102) + _e104));
    let _e107 = th_1;
    th_1 = clamp(_e107, 0.1f, 0.9f);
    let _e110 = uniforms.progress;
    t = _e110;
    let _e111 = t;
    let _e113 = t;
    let _e115 = t;
    rise = (((1.08f * _e111) * _e113) * (1.6f - (0.6f * _e115)));
    let _e119 = t;
    let _e121 = t;
    let _e123 = t;
    let _e125 = t;
    sink = ((((1.08f * _e119) * _e121) * _e123) * (2f - _e125));
    let _e128 = t;
    lift = sin((3.14159f * _e128));
    let _e131 = t;
    aa_1 = ((0.0015f * smoothstep(0f, 0.1f, _e131)) + 0.000001f);
    let _e135 = (*uv_2);
    let _e136 = rise;
    pL = (_e135 - vec2<f32>(0f, _e136));
    let _e139 = (*uv_2);
    let _e140 = sink;
    pD = (_e139 + vec2<f32>(0f, _e140));
    let _e143 = pL;
    param_8 = _e143;
    let _e144 = getFromColor((&param_8));
    light = _e144;
    let _e145 = pD;
    param_9 = _e145;
    let _e146 = getFromColor((&param_9));
    dark = _e146;
    let _e148 = pL[1u];
    param_10 = _e148;
    let _e149 = aa_1;
    param_11 = _e149;
    let _e150 = inside((&param_10), (&param_11));
    let _e151 = pL;
    param_12 = _e151;
    let _e152 = light;
    param_13 = _e152;
    let _e153 = th_1;
    param_14 = _e153;
    let _e155 = uniforms.softness;
    param_15 = _e155;
    let _e156 = lightness((&param_12), (&param_13), (&param_14), (&param_15));
    mL = (_e150 * _e156);
    let _e159 = pD[1u];
    param_16 = _e159;
    let _e160 = aa_1;
    param_17 = _e160;
    let _e161 = inside((&param_16), (&param_17));
    let _e162 = pD;
    param_18 = _e162;
    let _e163 = dark;
    param_19 = _e163;
    let _e164 = th_1;
    param_20 = _e164;
    let _e166 = uniforms.softness;
    param_21 = _e166;
    let _e167 = lightness((&param_18), (&param_19), (&param_20), (&param_21));
    mD = (_e161 * (1f - _e167));
    let _e170 = mD;
    let _e171 = mL;
    wD = min(_e170, (1f - _e171));
    param_22 = 1f;
    let _e174 = unit((&param_22));
    let _e176 = lift;
    so = ((_e174 * vec2<f32>(-0.012f, 0.02f)) * _e176);
    let _e178 = pL;
    let _e179 = so;
    sL = (_e178 + _e179);
    let _e181 = pD;
    let _e182 = so;
    sD = (_e181 + _e182);
    let _e185 = sL[1u];
    param_23 = _e185;
    let _e186 = aa_1;
    param_24 = _e186;
    let _e187 = inside((&param_23), (&param_24));
    let _e188 = sL;
    param_25 = _e188;
    let _e189 = getFromColor((&param_25));
    let _e190 = sL;
    param_26 = _e190;
    param_27 = _e189;
    let _e191 = th_1;
    param_28 = _e191;
    param_29 = 0.1f;
    let _e192 = lightness((&param_26), (&param_27), (&param_28), (&param_29));
    shL = (_e187 * _e192);
    let _e195 = sD[1u];
    param_30 = _e195;
    let _e196 = aa_1;
    param_31 = _e196;
    let _e197 = inside((&param_30), (&param_31));
    let _e198 = sD;
    param_32 = _e198;
    let _e199 = getFromColor((&param_32));
    let _e200 = sD;
    param_33 = _e200;
    param_34 = _e199;
    let _e201 = th_1;
    param_35 = _e201;
    param_36 = 0.1f;
    let _e202 = lightness((&param_33), (&param_34), (&param_35), (&param_36));
    shD = (_e197 * (1f - _e202));
    let _e205 = (*uv_2);
    param_37 = _e205;
    let _e206 = getToColor((&param_37));
    to = _e206;
    let _e208 = uniforms.shadow;
    let _e209 = lift;
    let _e211 = shL;
    let _e212 = shD;
    let _e216 = to;
    let _e218 = (_e216.xyz * (1f - ((_e208 * _e209) * max(_e211, _e212))));
    to[0u] = _e218.x;
    to[1u] = _e218.y;
    to[2u] = _e218.z;
    let _e226 = uniforms.shadow;
    let _e227 = lift;
    let _e229 = shL;
    let _e232 = dark;
    let _e234 = (_e232.xyz * (1f - ((_e226 * _e227) * _e229)));
    dark[0u] = _e234.x;
    dark[1u] = _e234.y;
    dark[2u] = _e234.z;
    let _e241 = to;
    let _e242 = mL;
    let _e244 = wD;
    let _e247 = dark;
    let _e248 = wD;
    let _e251 = light;
    let _e252 = mL;
    return (((_e241 * ((1f - _e242) - _e244)) + (_e247 * _e248)) + (_e251 * _e252));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.shadow = params.shadow;
    uniforms.softness = params.softness;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
