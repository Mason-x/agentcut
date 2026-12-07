// Adapted from gl-transitions@3.7.0 (Treemap)
struct Params {
    gutter: f32,
    gutter_color: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    gutter: f32,
    gutterColor: vec4<f32>,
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

fn ease(t: ptr<function, f32>) -> f32 {
    let _e42 = (*t);
    (*t) = clamp(_e42, 0f, 1f);
    let _e44 = (*t);
    let _e45 = (*t);
    let _e47 = (*t);
    return ((_e44 * _e45) * (3f - (2f * _e47)));
}

fn gl_hash(n: ptr<function, f32>) -> f32 {
    var p: vec3<f32>;

    let _e43 = (*n);
    p = fract((vec3(_e43) * vec3<f32>(0.1031f, 0.103f, 0.0973f)));
    let _e47 = p;
    let _e48 = p;
    let _e53 = p;
    p = (_e53 + vec3(dot(_e47, (_e48.yzx + vec3(33.33f)))));
    let _e57 = p[0u];
    let _e59 = p[1u];
    let _e62 = p[2u];
    return fract(((_e57 + _e59) * _e62));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var t_1: f32;
    var p_1: vec2<f32>;
    var lo: vec2<f32>;
    var hi: vec2<f32>;
    var lo0_: vec2<f32>;
    var hi0_: vec2<f32>;
    var lo1_: vec2<f32>;
    var hi1_: vec2<f32>;
    var node: f32;
    var edge: f32;
    var alongX: f32;
    var l: i32;
    var ax: vec2<f32>;
    var r0_: f32;
    var param: f32;
    var r1_: f32;
    var param_1: f32;
    var k: f32;
    var param_2: f32;
    var r: f32;
    var param_3: f32;
    var c: f32;
    var c0_: f32;
    var c1_: f32;
    var d: f32;
    var ax_1: vec2<f32>;
    var start: f32;
    var s: f32;
    var param_4: f32;
    var flip: f32;
    var param_5: f32;
    var q: vec2<f32>;
    var a: f32;
    var d_1: f32;
    var af: f32;
    var at: f32;
    var qf: vec2<f32>;
    var qt: vec2<f32>;
    var c_1: vec4<f32>;
    var local: vec4<f32>;
    var param_6: vec2<f32>;
    var param_7: vec2<f32>;
    var env: f32;
    var param_8: f32;
    var param_9: f32;
    var g: f32;
    var aa: f32;
    var m: f32;

    let _e91 = uniforms.progress;
    t_1 = _e91;
    let _e92 = (*uv_2);
    let _e94 = uniforms.ratio;
    p_1 = (_e92 * vec2<f32>(_e94, 1f));
    lo = vec2<f32>(0f, 0f);
    let _e98 = uniforms.ratio;
    hi = vec2<f32>(_e98, 1f);
    let _e100 = lo;
    lo0_ = _e100;
    let _e101 = hi;
    hi0_ = _e101;
    let _e102 = lo;
    lo1_ = _e102;
    let _e103 = hi;
    hi1_ = _e103;
    node = 1f;
    edge = 1000f;
    let _e105 = uniforms.ratio;
    alongX = select(1f, 0f, (_e105 >= 1f));
    l = 0i;
    loop {
        let _e108 = l;
        if (_e108 < 3i) {
            let _e110 = alongX;
            alongX = (1f - _e110);
            let _e112 = alongX;
            let _e113 = alongX;
            ax = vec2<f32>(_e112, (1f - _e113));
            let _e116 = node;
            param = _e116;
            let _e117 = gl_hash((&param));
            r0_ = (0.22f + (0.56f * _e117));
            let _e120 = node;
            param_1 = (_e120 + 71f);
            let _e122 = gl_hash((&param_1));
            r1_ = (0.22f + (0.56f * _e122));
            let _e125 = node;
            param_2 = (_e125 + 13f);
            let _e127 = gl_hash((&param_2));
            k = (0.02f + (0.18f * _e127));
            let _e130 = r0_;
            let _e131 = r1_;
            let _e132 = t_1;
            let _e133 = k;
            param_3 = ((_e132 - _e133) / 0.78f);
            let _e136 = ease((&param_3));
            r = mix(_e130, _e131, _e136);
            let _e138 = lo;
            let _e139 = hi;
            let _e140 = r;
            let _e143 = ax;
            c = dot(mix(_e138, _e139, vec2(_e140)), _e143);
            let _e145 = lo0_;
            let _e146 = hi0_;
            let _e147 = r0_;
            let _e150 = ax;
            c0_ = dot(mix(_e145, _e146, vec2(_e147)), _e150);
            let _e152 = lo1_;
            let _e153 = hi1_;
            let _e154 = r1_;
            let _e157 = ax;
            c1_ = dot(mix(_e152, _e153, vec2(_e154)), _e157);
            let _e159 = p_1;
            let _e160 = ax;
            let _e162 = c;
            d = (dot(_e159, _e160) - _e162);
            let _e164 = edge;
            let _e165 = d;
            edge = min(_e164, abs(_e165));
            let _e168 = d;
            if (_e168 < 0f) {
                let _e170 = hi;
                let _e171 = c;
                let _e173 = ax;
                hi = mix(_e170, vec2(_e171), _e173);
                let _e175 = hi0_;
                let _e176 = c0_;
                let _e178 = ax;
                hi0_ = mix(_e175, vec2(_e176), _e178);
                let _e180 = hi1_;
                let _e181 = c1_;
                let _e183 = ax;
                hi1_ = mix(_e180, vec2(_e181), _e183);
                let _e185 = node;
                node = (2f * _e185);
            } else {
                let _e187 = lo;
                let _e188 = c;
                let _e190 = ax;
                lo = mix(_e187, vec2(_e188), _e190);
                let _e192 = lo0_;
                let _e193 = c0_;
                let _e195 = ax;
                lo0_ = mix(_e192, vec2(_e193), _e195);
                let _e197 = lo1_;
                let _e198 = c1_;
                let _e200 = ax;
                lo1_ = mix(_e197, vec2(_e198), _e200);
                let _e202 = node;
                node = ((2f * _e202) + 1f);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e205 = l;
            l = (_e205 + 1i);
        }
    }
    let _e207 = alongX;
    alongX = (1f - _e207);
    let _e209 = alongX;
    let _e210 = alongX;
    ax_1 = vec2<f32>(_e209, (1f - _e210));
    let _e213 = node;
    let _e214 = (5f * _e213);
    start = (0.06f + (0.075f * (_e214 - (floor((_e214 / 8f)) * 8f))));
    let _e221 = t_1;
    let _e222 = start;
    param_4 = ((_e221 - _e222) / 0.3f);
    let _e225 = ease((&param_4));
    s = _e225;
    let _e226 = node;
    param_5 = (_e226 + 31f);
    let _e228 = gl_hash((&param_5));
    flip = step(0.5f, _e228);
    let _e230 = p_1;
    let _e231 = lo;
    let _e233 = hi;
    let _e234 = lo;
    q = ((_e230 - _e231) / (_e233 - _e234));
    let _e237 = q;
    let _e238 = ax_1;
    a = dot(_e237, _e238);
    let _e240 = a;
    let _e241 = a;
    let _e243 = flip;
    a = mix(_e240, (1f - _e241), _e243);
    let _e245 = a;
    let _e246 = s;
    d_1 = (_e245 - (1f - _e246));
    let _e249 = edge;
    let _e250 = d_1;
    let _e252 = hi;
    let _e253 = lo;
    let _e255 = ax_1;
    edge = min(_e249, (abs(_e250) * dot((_e252 - _e253), _e255)));
    let _e259 = a;
    let _e260 = s;
    af = (_e259 / max((1f - _e260), 0.0001f));
    let _e264 = a;
    let _e266 = s;
    let _e268 = s;
    at = (((_e264 - 1f) + _e266) / max(_e268, 0.0001f));
    let _e271 = af;
    let _e272 = af;
    let _e274 = flip;
    af = mix(_e271, (1f - _e272), _e274);
    let _e276 = at;
    let _e277 = at;
    let _e279 = flip;
    at = mix(_e276, (1f - _e277), _e279);
    let _e281 = q;
    let _e282 = af;
    let _e284 = ax_1;
    qf = mix(_e281, vec2(_e282), _e284);
    let _e286 = q;
    let _e287 = at;
    let _e289 = ax_1;
    qt = mix(_e286, vec2(_e287), _e289);
    let _e291 = d_1;
    if (_e291 < 0f) {
        let _e293 = lo0_;
        let _e294 = qf;
        let _e295 = hi0_;
        let _e296 = lo0_;
        let _e301 = uniforms.ratio;
        param_6 = ((_e293 + (_e294 * (_e295 - _e296))) / vec2<f32>(_e301, 1f));
        let _e304 = getFromColor((&param_6));
        local = _e304;
    } else {
        let _e305 = lo1_;
        let _e306 = qt;
        let _e307 = hi1_;
        let _e308 = lo1_;
        let _e313 = uniforms.ratio;
        param_7 = ((_e305 + (_e306 * (_e307 - _e308))) / vec2<f32>(_e313, 1f));
        let _e316 = getToColor((&param_7));
        local = _e316;
    }
    let _e317 = local;
    c_1 = _e317;
    let _e318 = t_1;
    param_8 = (_e318 / 0.2f);
    let _e320 = ease((&param_8));
    let _e321 = t_1;
    param_9 = ((1f - _e321) / 0.2f);
    let _e324 = ease((&param_9));
    env = (_e320 * _e324);
    let _e327 = uniforms.gutter;
    let _e329 = env;
    g = ((0.5f * _e327) * _e329);
    aa = 0.0025f;
    let _e331 = g;
    let _e332 = aa;
    let _e334 = g;
    let _e335 = aa;
    let _e337 = edge;
    let _e340 = aa;
    let _e341 = g;
    m = ((smoothstep((_e331 - _e332), (_e334 + _e335), _e337) + 1f) - smoothstep(0f, _e340, _e341));
    let _e345 = uniforms.gutterColor;
    let _e346 = c_1;
    let _e347 = m;
    return mix(_e345, _e346, vec4(clamp(_e347, 0f, 1f)));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.gutter = params.gutter;
    uniforms.gutterColor = params.gutter_color;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
