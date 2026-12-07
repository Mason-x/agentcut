// Adapted from gl-transitions@3.7.0 (Merger)
struct Params {
    strength: f32,
    turns: f32,
    burst: f32,
    body: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    strength: f32,
    turns: f32,
    burst: f32,
    body: vec4<f32>,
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

fn orbit(x: ptr<function, f32>) -> f32 {
    var end: f32;
    var n: f32;

    end = 0.24928692f;
    let _e59 = end;
    n = (0.7823462f - _e59);
    let _e62 = uniforms.turns;
    let _e64 = n;
    let _e66 = end;
    let _e69 = (*x);
    let _e73 = end;
    let _e75 = (*x);
    return (((6.2831855f * _e62) / _e64) * (((((0.55f * _e66) / 0.08f) * max((_e69 - 0.56f), 0f)) + _e73) - pow((max((0.56f - _e75), 0f) + 0.08f), 0.55f)));
}

fn scene(z: ptr<function, vec2<f32>>, p: ptr<function, f32>, asp: ptr<function, vec2<f32>>, c1_: ptr<function, vec2<f32>>, on: ptr<function, f32>, M: ptr<function, f32>) -> vec4<f32> {
    var r: f32;
    var d: vec2<f32>;
    var x_1: f32;
    var o2_: f32;
    var param: f32;
    var d2_: vec2<f32>;
    var w: vec2<f32>;
    var after: f32;
    var amp: f32;
    var k: f32;
    var q: vec2<f32>;
    var front: f32;
    var flash: f32;
    var g1_: vec2<f32>;
    var g2_: vec2<f32>;
    var s: vec2<f32>;
    var a: vec4<f32>;
    var param_1: vec2<f32>;
    var b: vec4<f32>;
    var param_2: vec2<f32>;
    var c: vec4<f32>;
    var hr: f32;
    var dark: f32;

    let _e85 = (*z);
    r = length(_e85);
    let _e87 = (*z);
    let _e88 = r;
    d = (_e87 / vec2(max(_e88, 0.0001f)));
    let _e92 = (*p);
    let _e93 = r;
    x_1 = (_e92 - (0.22f * _e93));
    let _e96 = (*p);
    let _e97 = r;
    param = (_e96 - (0.4f * _e97));
    let _e100 = orbit((&param));
    o2_ = (2f * _e100);
    let _e103 = d[0u];
    let _e105 = d[0u];
    let _e108 = d[1u];
    let _e110 = d[1u];
    let _e114 = d[0u];
    let _e117 = d[1u];
    d2_ = vec2<f32>(((_e103 * _e105) - (_e108 * _e110)), ((2f * _e114) * _e117));
    let _e121 = d2_[0u];
    let _e122 = o2_;
    let _e126 = d2_[1u];
    let _e127 = o2_;
    let _e132 = d2_[1u];
    let _e133 = o2_;
    let _e137 = d2_[0u];
    let _e138 = o2_;
    w = vec2<f32>(((_e121 * cos(_e122)) + (_e126 * sin(_e127))), ((_e132 * cos(_e133)) - (_e137 * sin(_e138))));
    let _e143 = x_1;
    after = max((_e143 - 0.56f), 0f);
    let _e146 = (*on);
    let _e147 = after;
    let _e152 = x_1;
    let _e157 = r;
    amp = (((_e146 * exp((-(_e147) * 9f))) * (0.25f + (0.75f * smoothstep(0.1f, 0.56f, _e152)))) / (0.7f + _e157));
    let _e160 = x_1;
    let _e163 = w[0u];
    let _e165 = amp;
    k = smoothstep(0.42f, 0.58f, (smoothstep(0.2f, 0.68f, _e160) + ((0.6f * _e163) * _e165)));
    let _e169 = (*z);
    let _e171 = uniforms.strength;
    let _e172 = amp;
    let _e174 = d;
    let _e176 = w[0u];
    let _e179 = d[1u];
    let _e182 = d[0u];
    let _e185 = w[1u];
    let _e189 = r;
    q = (_e169 + ((((_e174 * _e176) + (vec2<f32>(-(_e179), _e182) * _e185)) * (_e171 * _e172)) * smoothstep(0f, 0.15f, _e189)));
    let _e193 = x_1;
    front = (((_e193 - 0.56f) - 0.01f) / 0.022f);
    let _e198 = uniforms.burst;
    let _e199 = (*on);
    let _e201 = front;
    let _e203 = front;
    let _e207 = r;
    flash = (((_e198 * _e199) * exp((-(_e201) * _e203))) / (0.6f + (1.4f * _e207)));
    let _e212 = uniforms.strength;
    let _e214 = flash;
    let _e216 = front;
    let _e218 = d;
    let _e220 = q;
    q = (_e220 - (_e218 * (((0.6f * _e212) * _e214) * _e216)));
    let _e222 = (*z);
    let _e223 = (*c1_);
    g1_ = (_e222 - _e223);
    let _e225 = (*z);
    let _e226 = (*c1_);
    g2_ = (_e225 + _e226);
    let _e228 = (*M);
    let _e229 = g1_;
    let _e230 = g1_;
    let _e231 = g1_;
    let _e236 = g2_;
    let _e237 = g2_;
    let _e238 = g2_;
    let _e245 = q;
    q = (_e245 - (((_e229 / vec2((dot(_e230, _e231) + 0.00001f))) + (_e236 / vec2((dot(_e237, _e238) + 0.00001f)))) * _e228));
    let _e247 = q;
    let _e248 = (*asp);
    let _e251 = ((_e247 / _e248) + vec2(0.5f));
    let _e252 = vec2(2f);
    s = (vec2(1f) - abs((vec2(1f) - (_e251 - (floor((_e251 / _e252)) * _e252)))));
    let _e262 = s;
    param_1 = _e262;
    let _e263 = getFromColor((&param_1));
    a = _e263;
    let _e264 = s;
    param_2 = _e264;
    let _e265 = getToColor((&param_2));
    b = _e265;
    let _e266 = a;
    let _e269 = a[3u];
    let _e270 = (_e266.xyz * _e269);
    let _e272 = a[3u];
    let _e277 = b;
    let _e280 = b[3u];
    let _e281 = (_e277.xyz * _e280);
    let _e283 = b[3u];
    let _e288 = k;
    c = mix(vec4<f32>(_e270.x, _e270.y, _e270.z, _e272), vec4<f32>(_e281.x, _e281.y, _e281.z, _e283), vec4(_e288));
    let _e291 = c;
    let _e293 = amp;
    let _e296 = w[1u];
    let _e299 = flash;
    let _e303 = flash;
    let _e306 = c[3u];
    let _e309 = ((_e291.xyz * ((1f + ((0.35f * _e293) * _e296)) + (0.5f * _e299))) + vec3(((0.25f * _e303) * _e306)));
    c[0u] = _e309.x;
    c[1u] = _e309.y;
    c[2u] = _e309.z;
    let _e316 = (*M);
    let _e317 = (*c1_);
    let _e318 = (*c1_);
    hr = (0.75f * sqrt((_e316 * (1f + exp((-(dot(_e317, _e318)) * 500f))))));
    let _e327 = (*M);
    let _e330 = hr;
    let _e332 = hr;
    let _e334 = g1_;
    let _e336 = g2_;
    dark = (min(1f, (_e327 * 2000f)) * (1f - smoothstep((_e330 * 0.88f), (_e332 + 0.00001f), min(length(_e334), length(_e336)))));
    let _e342 = c;
    let _e344 = uniforms.body;
    let _e348 = uniforms.body[3u];
    let _e349 = (_e344.xyz * _e348);
    let _e352 = uniforms.body[3u];
    let _e357 = dark;
    return mix(_e342, vec4<f32>(_e349.x, _e349.y, _e349.z, _e352), vec4(_e357));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p_1: f32;
    var asp_1: vec2<f32>;
    var on_1: f32;
    var u: f32;
    var o: f32;
    var param_3: f32;
    var c1_1: vec2<f32>;
    var M_1: f32;
    var sum: vec4<f32>;
    var aa: f32;
    var i: i32;
    var e: vec2<f32>;
    var param_4: vec2<f32>;
    var param_5: f32;
    var param_6: vec2<f32>;
    var param_7: vec2<f32>;
    var param_8: f32;
    var param_9: f32;
    var local: vec4<f32>;

    let _e77 = uniforms.progress;
    p_1 = _e77;
    let _e79 = uniforms.ratio;
    asp_1 = vec2<f32>(_e79, 1f);
    let _e81 = p_1;
    let _e83 = p_1;
    on_1 = (smoothstep(0f, 0.22f, _e81) * (1f - smoothstep(0.72f, 1f, _e83)));
    let _e87 = p_1;
    u = (max((0.56f - _e87), 0f) / 0.56f);
    let _e91 = p_1;
    param_3 = _e91;
    let _e92 = orbit((&param_3));
    o = _e92;
    let _e94 = uniforms.ratio;
    let _e97 = u;
    let _e100 = p_1;
    let _e103 = o;
    let _e105 = o;
    c1_1 = (vec2<f32>(cos(_e103), sin(_e105)) * (((0.3f * min(1f, _e94)) * pow(_e97, 0.4f)) * smoothstep(0f, 0.2f, _e100)));
    let _e109 = on_1;
    let _e111 = p_1;
    M_1 = ((0.0027f * _e109) * (1f - smoothstep(0.62f, 0.85f, _e111)));
    sum = vec4<f32>(0f, 0f, 0f, 0f);
    let _e115 = on_1;
    aa = (0.0022f * _e115);
    i = 0i;
    loop {
        let _e117 = i;
        if (_e117 < 4i) {
            let _e119 = i;
            let _e120 = f32(_e119);
            let _e125 = i;
            e = (vec2<f32>((_e120 - (floor((_e120 / 2f)) * 2f)), floor(((f32(_e125) / 2f) + 0.01f))) - vec2(0.5f));
            let _e133 = (*uv_2);
            let _e136 = asp_1;
            let _e138 = aa;
            let _e139 = e;
            param_4 = (((_e133 - vec2(0.5f)) * _e136) + (_e139 * _e138));
            let _e142 = p_1;
            param_5 = _e142;
            let _e143 = asp_1;
            param_6 = _e143;
            let _e144 = c1_1;
            param_7 = _e144;
            let _e145 = on_1;
            param_8 = _e145;
            let _e146 = M_1;
            param_9 = _e146;
            let _e147 = scene((&param_4), (&param_5), (&param_6), (&param_7), (&param_8), (&param_9));
            let _e149 = sum;
            sum = (_e149 + (_e147 * 0.25f));
            continue;
        } else {
            break;
        }
        continuing {
            let _e151 = i;
            i = (_e151 + 1i);
        }
    }
    let _e154 = sum[3u];
    if (_e154 > 0f) {
        let _e156 = sum;
        let _e159 = sum[3u];
        let _e163 = min((_e156.xyz / vec3(_e159)), vec3(1f));
        let _e165 = sum[3u];
        local = vec4<f32>(_e163.x, _e163.y, _e163.z, _e165);
    } else {
        local = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e170 = local;
    return _e170;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.strength = params.strength;
    uniforms.turns = params.turns;
    uniforms.burst = params.burst;
    uniforms.body = params.body;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
