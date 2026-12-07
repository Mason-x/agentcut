// Adapted from gl-transitions@3.7.0 (Whirlwind)
struct Params {
    turns: f32,
    size: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    turns: f32,
    size: f32,
}

var<private> uniforms: GlUniforms;


fn getFromColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn getToColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn mirrored(v: ptr<function, vec2<f32>>) -> vec2<f32> {
    var m: vec2<f32>;

    let _e35 = (*v);
    let _e36 = vec2(2f);
    m = (_e35 - (floor((_e35 / _e36)) * _e36));
    let _e41 = m;
    let _e42 = m;
    let _e45 = m;
    return mix(_e41, (vec2(2f) - _e42), step(vec2(1f), _e45));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var t: f32;
    var R: f32;
    var Q: vec2<f32>;
    var S: f32;
    var reach: f32;
    var x: f32;
    var c: vec2<f32>;
    var ramp: f32;
    var g: f32;
    var d: vec2<f32>;
    var s2_: f32;
    var k: f32;
    var k3_: f32;
    var kp: f32;
    var A: f32;
    var th: f32;
    var inflow: f32;
    var spread: f32;
    var col: vec4<f32>;
    var wsum: f32;
    var i: i32;
    var u: f32;
    var a: f32;
    var w: f32;
    var ca: f32;
    var sa: f32;
    var s: vec2<f32>;
    var f: f32;
    var su: vec2<f32>;
    var param: vec2<f32>;
    var v_1: vec4<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;

    let _e68 = uniforms.progress;
    t = _e68;
    let _e70 = uniforms.ratio;
    R = _e70;
    let _e72 = (*uv_2)[0u];
    let _e73 = R;
    let _e76 = (*uv_2)[1u];
    Q = vec2<f32>((_e72 * _e73), _e76);
    let _e79 = uniforms.size;
    let _e80 = R;
    S = (_e79 * min(_e80, 1f));
    reach = 0.185f;
    let _e83 = t;
    let _e84 = t;
    x = (_e83 + ((0.3f * sin((6.2831855f * _e84))) / 6.2831855f));
    let _e90 = reach;
    let _e92 = R;
    let _e93 = reach;
    let _e95 = x;
    let _e97 = t;
    c = vec2<f32>(mix(-(_e90), (_e92 + _e93), _e95), (0.5f + (0.08f * sin((_e97 * 6f)))));
    let _e103 = S;
    let _e105 = R;
    ramp = min((2f * _e103), (0.7f * _e105));
    let _e108 = ramp;
    let _e110 = c[0u];
    let _e112 = ramp;
    let _e113 = R;
    let _e115 = c[0u];
    g = (smoothstep(0f, _e108, _e110) * smoothstep(0f, _e112, (_e113 - _e115)));
    let _e119 = Q;
    let _e120 = c;
    d = (_e119 - _e120);
    let _e122 = S;
    let _e123 = S;
    s2_ = (_e122 * _e123);
    let _e125 = s2_;
    let _e126 = d;
    let _e127 = d;
    let _e129 = s2_;
    k = (_e125 / (dot(_e126, _e127) + _e129));
    let _e132 = k;
    let _e133 = k;
    let _e135 = k;
    k3_ = ((_e132 * _e133) * _e135);
    let _e137 = k3_;
    let _e138 = g;
    kp = (_e137 * _e138);
    let _e141 = uniforms.turns;
    A = (6.2831855f * _e141);
    let _e143 = A;
    let _e144 = kp;
    th = (_e143 * _e144);
    let _e146 = kp;
    inflow = (1f + (0.5f * _e146));
    let _e149 = th;
    let _e151 = k;
    let _e153 = A;
    let _e155 = g;
    let _e157 = d;
    let _e160 = k3_;
    let _e162 = k;
    let _e164 = s2_;
    spread = min((((0.15f * _e149) * _e151) + ((((((0.024f * _e153) * _e155) * length(_e157)) * _e160) * _e162) / _e164)), 1f);
    col = vec4<f32>(0f, 0f, 0f, 0f);
    wsum = 0f;
    i = 0i;
    loop {
        let _e168 = i;
        if (_e168 < 16i) {
            let _e170 = i;
            u = ((f32(_e170) / 15f) - 0.5f);
            let _e174 = th;
            let _e175 = spread;
            let _e176 = u;
            a = (_e174 + (_e175 * _e176));
            let _e179 = u;
            w = (1f - abs(_e179));
            let _e182 = a;
            ca = cos(_e182);
            let _e184 = a;
            sa = sin(_e184);
            let _e186 = c;
            let _e187 = ca;
            let _e188 = sa;
            let _e190 = sa;
            let _e191 = ca;
            let _e195 = d;
            let _e197 = inflow;
            s = (_e186 + ((mat2x2<f32>(vec2<f32>(_e187, -(_e188)), vec2<f32>(_e190, _e191)) * _e195) * _e197));
            let _e201 = s[0u];
            let _e203 = c[0u];
            let _e206 = s[1u];
            f = ((_e201 - _e203) + (0.35f * (_e206 - 0.5f)));
            let _e211 = s[0u];
            let _e212 = R;
            let _e215 = s[1u];
            param = vec2<f32>((_e211 / _e212), _e215);
            let _e217 = mirrored((&param));
            su = _e217;
            let _e218 = su;
            param_1 = _e218;
            let _e219 = getToColor((&param_1));
            let _e220 = su;
            param_2 = _e220;
            let _e221 = getFromColor((&param_2));
            let _e222 = f;
            v_1 = mix(_e219, _e221, vec4(smoothstep(-0.004f, 0.004f, _e222)));
            let _e226 = w;
            let _e227 = v_1;
            let _e230 = v_1[3u];
            let _e231 = (_e227.xyz * _e230);
            let _e233 = v_1[3u];
            let _e239 = col;
            col = (_e239 + (vec4<f32>(_e231.x, _e231.y, _e231.z, _e233) * _e226));
            let _e241 = w;
            let _e242 = wsum;
            wsum = (_e242 + _e241);
            continue;
        } else {
            break;
        }
        continuing {
            let _e244 = i;
            i = (_e244 + 1i);
        }
    }
    let _e246 = wsum;
    let _e247 = col;
    col = (_e247 / vec4(_e246));
    let _e250 = col;
    let _e253 = col[3u];
    let _e257 = kp;
    let _e259 = k;
    let _e262 = ((_e250.xyz / vec3(max(_e253, 0.00001f))) * (1f - ((0.3f * _e257) * _e259)));
    let _e264 = col[3u];
    return vec4<f32>(_e262.x, _e262.y, _e262.z, _e264);
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.turns = params.turns;
    uniforms.size = params.size;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
