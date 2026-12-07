// Adapted from gl-transitions@3.7.0 (DiscCascade)
struct Params {
    levels: f32,
    shadow: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    levels: i32,
    shadow: f32,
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

fn bump(x: ptr<function, f32>) -> f32 {
    let _e41 = (*x);
    return sin((3.1415927f * clamp(_e41, 0f, 1f)));
}

fn ease3(x_1: ptr<function, f32>) -> f32 {
    var y: f32;
    var local: f32;

    let _e43 = (*x_1);
    (*x_1) = clamp(_e43, 0f, 1f);
    let _e45 = (*x_1);
    y = (2f - (2f * _e45));
    let _e48 = (*x_1);
    if (_e48 < 0.5f) {
        let _e50 = (*x_1);
        let _e52 = (*x_1);
        let _e54 = (*x_1);
        local = (((4f * _e50) * _e52) * _e54);
    } else {
        let _e56 = y;
        let _e58 = y;
        let _e60 = y;
        local = (1f - (((0.5f * _e56) * _e58) * _e60));
    }
    let _e63 = local;
    return _e63;
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var N: f32;
    var q: f32;
    var asp: vec2<f32>;
    var p: vec2<f32>;
    var lit: f32;
    var n: f32;
    var i: i32;
    var k: f32;
    var t: f32;
    var a: f32;
    var param: f32;
    var m: f32;
    var param_1: f32;
    var t0_: f32;
    var t1_: f32;
    var param_2: f32;
    var param_3: f32;
    var param_4: f32;
    var param_5: f32;
    var cc: vec2<f32>;
    var d: vec2<f32>;
    var R: f32;
    var l: f32;
    var aa: f32;
    var seam: f32;
    var cell: vec2<f32>;
    var ls: f32;
    var b: f32;
    var c: f32;
    var s: f32;
    var x_2: f32;
    var col: vec4<f32>;
    var param_6: vec2<f32>;
    var param_7: vec2<f32>;

    let _e76 = uniforms.levels;
    N = clamp(f32(_e76), 2f, 4f);
    let _e80 = uniforms.progress;
    let _e81 = N;
    q = (_e80 * (((2f * _e81) - 1f) + 1.5f));
    let _e87 = uniforms.ratio;
    asp = vec2<f32>(_e87, 1f);
    let _e89 = (*uv_2);
    p = _e89;
    lit = 1f;
    n = 8f;
    i = 3i;
    loop {
        let _e90 = i;
        if (_e90 >= 0i) {
            let _e92 = i;
            k = f32(_e92);
            let _e94 = k;
            let _e95 = N;
            if (_e94 >= _e95) {
                let _e97 = n;
                n = (_e97 * 0.5f);
                continue;
            }
            let _e99 = k;
            let _e100 = N;
            if (_e99 == (_e100 - 1f)) {
                let _e103 = q;
                let _e104 = k;
                t = ((_e103 - _e104) / 2.5f);
                let _e107 = t;
                param = _e107;
                let _e108 = ease3((&param));
                a = (6.2831855f * fract(_e108));
                let _e111 = t;
                param_1 = _e111;
                let _e112 = bump((&param_1));
                m = _e112;
            } else {
                let _e113 = q;
                let _e114 = k;
                t0_ = ((_e113 - _e114) / 1.5f);
                let _e117 = q;
                let _e118 = N;
                let _e121 = k;
                t1_ = ((_e117 - (((2f * _e118) - 1f) - _e121)) / 1.5f);
                let _e125 = t0_;
                param_2 = _e125;
                let _e126 = ease3((&param_2));
                let _e127 = t1_;
                param_3 = _e127;
                let _e128 = ease3((&param_3));
                a = (3.1415927f * (_e126 - _e128));
                let _e131 = t0_;
                param_4 = _e131;
                let _e132 = bump((&param_4));
                let _e133 = t1_;
                param_5 = _e133;
                let _e134 = bump((&param_5));
                m = (_e132 + _e134);
            }
            let _e136 = m;
            m = clamp(_e136, 0f, 1f);
            let _e138 = k;
            let _e145 = a;
            a = (_e145 * select(-1f, 1f, ((_e138 - (floor((_e138 / 2f)) * 2f)) < 0.5f)));
            let _e147 = p;
            let _e148 = n;
            let _e153 = n;
            cc = ((floor((_e147 * _e148)) + vec2(0.5f)) / vec2(_e153));
            let _e156 = p;
            let _e157 = cc;
            let _e159 = asp;
            d = ((_e156 - _e157) * _e159);
            let _e162 = uniforms.ratio;
            let _e165 = n;
            R = ((0.5f * min(_e162, 1f)) / _e165);
            let _e167 = d;
            l = length(_e167);
            aa = 0.002f;
            let _e169 = aa;
            let _e170 = l;
            let _e171 = R;
            seam = (1f - smoothstep(0f, _e169, abs((_e170 - _e171))));
            let _e176 = seam;
            let _e177 = a;
            let _e182 = m;
            let _e187 = lit;
            lit = (_e187 * (1f - (_e176 * ((0.2f * abs(sin((_e177 * 0.5f)))) + (0.35f * _e182)))));
            let _e189 = asp;
            let _e191 = n;
            let _e194 = d;
            cell = (((_e189 * 0.5f) / vec2(_e191)) - abs(_e194));
            let _e197 = d;
            let _e198 = R;
            ls = length((_e197 - (vec2<f32>(0.024f, -0.036f) * _e198)));
            let _e203 = uniforms.shadow;
            let _e205 = m;
            let _e207 = R;
            let _e208 = aa;
            let _e210 = R;
            let _e211 = l;
            let _e214 = R;
            let _e216 = R;
            let _e218 = ls;
            let _e222 = R;
            let _e225 = cell[0u];
            let _e227 = cell[1u];
            let _e232 = lit;
            lit = (_e232 * (1f - (((((_e203 * 0.6f) * _e205) * smoothstep((_e207 - _e208), _e210, _e211)) * (1f - smoothstep((_e214 * 0.85f), (_e216 * 1.12f), _e218))) * smoothstep(0f, (0.1f * _e222), min(_e225, _e227)))));
            let _e234 = l;
            let _e235 = R;
            if (_e234 < _e235) {
                let _e237 = a;
                let _e238 = R;
                let _e239 = aa;
                let _e241 = R;
                let _e242 = l;
                b = (_e237 * (1f - smoothstep((_e238 - _e239), _e241, _e242)));
                let _e246 = b;
                c = cos(_e246);
                let _e248 = b;
                s = sin(_e248);
                let _e250 = c;
                let _e251 = s;
                let _e252 = s;
                let _e254 = c;
                let _e258 = d;
                let _e260 = d;
                let _e262 = asp;
                let _e264 = p;
                p = (_e264 + (((mat2x2<f32>(vec2<f32>(_e250, _e251), vec2<f32>(-(_e252), _e254)) * _e258) - _e260) / _e262));
                let _e266 = m;
                let _e268 = R;
                let _e270 = R;
                let _e271 = l;
                let _e274 = d;
                let _e281 = lit;
                lit = (_e281 * (1f + (((0.12f * _e266) * smoothstep((_e268 * 0.8f), _e270, _e271)) * dot(normalize((_e274 + vec2(0.000001f))), vec2<f32>(-0.6f, 0.8f)))));
            }
            let _e283 = n;
            n = (_e283 * 0.5f);
            continue;
        } else {
            break;
        }
        continuing {
            let _e285 = i;
            i = (_e285 - 1i);
        }
    }
    let _e287 = N;
    let _e289 = N;
    let _e292 = q;
    x_2 = smoothstep((_e287 - 0.9f), ((_e289 + 1.5f) - 0.1f), _e292);
    let _e294 = p;
    param_6 = _e294;
    let _e295 = getFromColor((&param_6));
    let _e296 = p;
    param_7 = _e296;
    let _e297 = getToColor((&param_7));
    let _e298 = x_2;
    col = mix(_e295, _e297, vec4(_e298));
    let _e301 = lit;
    let _e302 = col;
    let _e304 = (_e302.xyz * _e301);
    col[0u] = _e304.x;
    col[1u] = _e304.y;
    col[2u] = _e304.z;
    let _e311 = col;
    return _e311;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.levels = i32(round(params.levels));
    uniforms.shadow = params.shadow;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
