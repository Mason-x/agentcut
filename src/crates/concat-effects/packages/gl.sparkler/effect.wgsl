// Adapted from gl-transitions@3.7.0 (Sparkler)
struct Params {
    loops: f32,
    sparks: f32,
    spark_color: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    loops: f32,
    sparks: f32,
    sparkColor: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn hash12(p: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e59 = (*p);
    p3_ = fract((_e59.xyx * 0.1031f));
    let _e63 = p3_;
    let _e64 = p3_;
    let _e69 = p3_;
    p3_ = (_e69 + vec3(dot(_e63, (_e64.yzx + vec3(33.33f)))));
    let _e73 = p3_[0u];
    let _e75 = p3_[1u];
    let _e78 = p3_[2u];
    return fract(((_e73 + _e75) * _e78));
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

fn path(s: ptr<function, f32>) -> vec2<f32> {
    var w: f32;

    let _e60 = uniforms.loops;
    let _e62 = (*s);
    w = ((6.2831855f * _e60) * _e62);
    let _e64 = (*s);
    let _e68 = uniforms.ratio;
    let _e70 = w;
    let _e74 = w;
    let _e78 = (*s);
    return vec2<f32>((((0.05f + (0.95f * _e64)) * _e68) - (0.13f * sin(_e70))), ((0.5f + (0.17f * cos(_e74))) + (0.12f * sin((8.168141f * _e78)))));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var q: vec2<f32>;
    var head: f32;
    var tip: vec2<f32>;
    var param: f32;
    var fill: f32;
    var sd: f32;
    var glowAge: f32;
    var dw: f32;
    var dv: f32;
    var rw: mat2x2<f32>;
    var rv: mat2x2<f32>;
    var cs: vec2<f32>;
    var cv: vec2<f32>;
    var a: vec2<f32>;
    var param_1: f32;
    var k: i32;
    var s1_: f32;
    var s0_: f32;
    var b: vec2<f32>;
    var local: vec2<f32>;
    var se: f32;
    var ab: vec2<f32>;
    var h: f32;
    var age: f32;
    var w_1: f32;
    var d: f32;
    var px: f32;
    var cover: f32;
    var col: vec4<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var live: f32;
    var rim: f32;
    var dt: vec2<f32>;
    var r: f32;
    var ang: f32;
    var flick: f32;
    var rays: f32;
    var param_4: vec2<f32>;
    var param_5: vec2<f32>;
    var spark: f32;

    let _e100 = (*uv_2)[0u];
    let _e102 = uniforms.ratio;
    let _e105 = (*uv_2)[1u];
    q = vec2<f32>((_e100 * _e102), _e105);
    let _e108 = uniforms.progress;
    head = clamp((_e108 / 0.62f), 0f, 1f);
    let _e111 = head;
    param = _e111;
    let _e112 = path((&param));
    tip = _e112;
    let _e114 = uniforms.ratio;
    fill = min(_e114, 1f);
    sd = 1000f;
    glowAge = 1f;
    let _e117 = uniforms.loops;
    dw = ((6.2831855f * _e117) / 64f);
    dv = 0.12762721f;
    let _e120 = dw;
    let _e122 = dw;
    let _e124 = dw;
    let _e127 = dw;
    rw = mat2x2<f32>(vec2<f32>(cos(_e120), sin(_e122)), vec2<f32>(-(sin(_e124)), cos(_e127)));
    let _e132 = dv;
    let _e134 = dv;
    let _e136 = dv;
    let _e139 = dv;
    rv = mat2x2<f32>(vec2<f32>(cos(_e132), sin(_e134)), vec2<f32>(-(sin(_e136)), cos(_e139)));
    cs = vec2<f32>(1f, 0f);
    cv = vec2<f32>(1f, 0f);
    param_1 = 0f;
    let _e144 = path((&param_1));
    a = _e144;
    k = 1i;
    loop {
        let _e145 = k;
        if (_e145 <= 64i) {
            let _e147 = k;
            s1_ = (f32(_e147) / 64f);
            let _e150 = s1_;
            s0_ = (_e150 - 0.015625f);
            let _e152 = rw;
            let _e153 = cs;
            cs = (_e152 * _e153);
            let _e155 = rv;
            let _e156 = cv;
            cv = (_e155 * _e156);
            let _e158 = s0_;
            let _e159 = head;
            if (_e158 >= _e159) {
                break;
            }
            let _e161 = s1_;
            let _e162 = head;
            if (_e161 < _e162) {
                let _e164 = s1_;
                let _e168 = uniforms.ratio;
                let _e171 = cs[1u];
                let _e175 = cs[0u];
                let _e179 = cv[1u];
                local = vec2<f32>((((0.05f + (0.95f * _e164)) * _e168) - (0.13f * _e171)), ((0.5f + (0.17f * _e175)) + (0.12f * _e179)));
            } else {
                let _e183 = tip;
                local = _e183;
            }
            let _e184 = local;
            b = _e184;
            let _e185 = s1_;
            let _e186 = head;
            se = min(_e185, _e186);
            let _e188 = b;
            let _e189 = a;
            ab = (_e188 - _e189);
            let _e191 = q;
            let _e192 = a;
            let _e194 = ab;
            let _e196 = ab;
            let _e197 = ab;
            h = clamp((dot((_e191 - _e192), _e194) / max(dot(_e196, _e197), 0.000001f)), 0f, 1f);
            let _e203 = uniforms.progress;
            let _e204 = s0_;
            let _e205 = se;
            let _e206 = h;
            age = (_e203 - (mix(_e204, _e205, _e206) * 0.62f));
            let _e210 = age;
            let _e213 = age;
            let _e215 = age;
            let _e217 = age;
            let _e220 = fill;
            w_1 = ((0.006f * smoothstep(0f, 0.02f, _e210)) + (((0.08f * _e213) + ((1.4f * _e215) * _e217)) * _e220));
            let _e223 = q;
            let _e224 = a;
            let _e226 = ab;
            let _e227 = h;
            let _e231 = w_1;
            d = (length(((_e223 - _e224) - (_e226 * _e227))) - _e231);
            let _e233 = d;
            let _e234 = sd;
            if (_e233 < _e234) {
                let _e236 = d;
                sd = _e236;
                let _e237 = age;
                glowAge = _e237;
            }
            let _e238 = b;
            a = _e238;
            continue;
        } else {
            break;
        }
        continuing {
            let _e239 = k;
            k = (_e239 + 1i);
        }
    }
    px = 0.0025f;
    let _e241 = px;
    let _e243 = px;
    let _e244 = sd;
    let _e245 = px;
    cover = (1f - smoothstep(-(_e241), _e243, (_e244 + _e245)));
    let _e249 = cover;
    let _e251 = uniforms.progress;
    cover = max(_e249, smoothstep(0.8f, 1f, _e251));
    let _e254 = (*uv_2);
    param_2 = _e254;
    let _e255 = getFromColor((&param_2));
    let _e256 = (*uv_2);
    param_3 = _e256;
    let _e257 = getToColor((&param_3));
    let _e258 = cover;
    col = mix(_e255, _e257, vec4(_e258));
    let _e262 = uniforms.progress;
    let _e266 = uniforms.progress;
    let _e270 = uniforms.sparks;
    live = (((1f - smoothstep(0.7f, 1f, _e262)) * smoothstep(0.005f, 0.04f, _e266)) * _e270);
    let _e272 = sd;
    let _e277 = glowAge;
    let _e282 = live;
    rim = ((exp((-(abs(_e272)) * 160f)) * exp((-(_e277) * 9f))) * _e282);
    let _e284 = q;
    let _e285 = tip;
    dt = (_e284 - _e285);
    let _e287 = dt;
    r = length(_e287);
    let _e290 = dt[1u];
    let _e292 = dt[0u];
    ang = atan2(_e290, _e292);
    let _e295 = uniforms.progress;
    flick = floor((_e295 * 90f));
    let _e298 = ang;
    let _e300 = flick;
    param_4 = vec2<f32>(_e300, 1f);
    let _e302 = hash12((&param_4));
    let _e308 = ang;
    let _e310 = flick;
    param_5 = vec2<f32>(_e310, 2f);
    let _e312 = hash12((&param_5));
    rays = (pow(max(cos(((_e298 * 7f) + (_e302 * 6.28f))), 0f), 30f) + pow(max(cos(((_e308 * 11f) + (_e312 * 6.28f))), 0f), 40f));
    let _e319 = rays;
    let _e320 = r;
    let _e325 = r;
    let _e331 = live;
    let _e333 = head;
    spark = ((((_e319 * exp((-(_e320) * 22f))) + (exp((-(_e325) * 90f)) * 2f)) * _e331) * (1f - smoothstep(0.97f, 1f, _e333)));
    let _e337 = rim;
    let _e339 = spark;
    let _e342 = uniforms.sparkColor;
    let _e347 = uniforms.sparkColor[3u];
    let _e349 = col;
    let _e351 = (_e349.xyz + ((_e342.xyz * ((_e337 * 1.2f) + _e339)) * _e347));
    col[0u] = _e351.x;
    col[1u] = _e351.y;
    col[2u] = _e351.z;
    let _e358 = col;
    return _e358;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.loops = params.loops;
    uniforms.sparks = params.sparks;
    uniforms.sparkColor = params.spark_color;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
