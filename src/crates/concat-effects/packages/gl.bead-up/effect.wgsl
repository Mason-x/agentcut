// Adapted from gl-transitions@3.7.0 (BeadUp)
struct Params {
    holes: f32,
    rim: f32,
    gloss: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    holes: f32,
    rim: f32,
    gloss: f32,
}

var<private> uniforms: GlUniforms;


fn getFromColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn fold(p: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e62 = (*p);
    let _e63 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e62 - (floor((_e62 / _e63)) * _e63)))));
}

fn getToColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn hash3(p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
    var p3_: vec3<f32>;

    let _e63 = (*p_1);
    p3_ = fract((_e63.xyx * vec3<f32>(0.1031f, 0.103f, 0.0973f)));
    let _e67 = p3_;
    let _e68 = p3_;
    let _e73 = p3_;
    p3_ = (_e73 + vec3(dot(_e67, (_e68.yzx + vec3(33.33f)))));
    let _e76 = p3_;
    let _e78 = p3_;
    let _e81 = p3_;
    return fract(((_e76.xxy + _e78.yzz) * _e81.zyx));
}

fn liquid(x: ptr<function, vec2<f32>>, p_2: ptr<function, f32>) -> vec2<f32> {
    var cs: f32;
    var w: f32;
    var cell: vec2<f32>;
    var d1_: f32;
    var d2_: f32;
    var c1_: vec2<f32>;
    var c2_: vec2<f32>;
    var s1_: f32;
    var s2_: f32;
    var hRim: f32;
    var j: i32;
    var i: i32;
    var n: vec2<f32>;
    var h: vec3<f32>;
    var param: vec2<f32>;
    var c: vec2<f32>;
    var age: f32;
    var d: f32;
    var wh: f32;
    var e: f32;
    var meet: f32;
    var axis: vec2<f32>;
    var along: f32;
    var lambda: f32;
    var k: f32;
    var db: f32;
    var beading: f32;
    var dry: f32;
    var wr: f32;
    var rb: f32;
    var hRidge: f32;
    var hBead: f32;
    var inside: f32;
    var local: f32;
    var local_1: f32;

    let _e99 = uniforms.holes;
    cs = (1f / max(_e99, 1f));
    let _e103 = uniforms.rim;
    let _e104 = cs;
    w = clamp(_e103, 0.001f, (0.15f * _e104));
    let _e107 = (*x);
    let _e108 = cs;
    cell = floor((_e107 / vec2(_e108)));
    d1_ = 1000f;
    d2_ = 1000f;
    c1_ = vec2<f32>(0f, 0f);
    c2_ = vec2<f32>(1f, 0f);
    s1_ = 0f;
    s2_ = 0f;
    hRim = 0f;
    j = -2i;
    loop {
        let _e112 = j;
        if (_e112 <= 2i) {
            i = -2i;
            loop {
                let _e114 = i;
                if (_e114 <= 2i) {
                    let _e116 = cell;
                    let _e117 = i;
                    let _e119 = j;
                    n = (_e116 + vec2<f32>(f32(_e117), f32(_e119)));
                    let _e123 = n;
                    param = (_e123 + vec2(17f));
                    let _e126 = hash3((&param));
                    h = _e126;
                    let _e127 = n;
                    let _e130 = h;
                    let _e136 = cs;
                    c = (((_e127 + vec2(0.5f)) + ((_e130.xy - vec2(0.5f)) * 0.75f)) * _e136);
                    let _e138 = (*p_2);
                    let _e140 = h[2u];
                    age = (_e138 - (0.28f * _e140));
                    let _e143 = age;
                    if (_e143 <= 0f) {
                        continue;
                    }
                    let _e145 = (*x);
                    let _e146 = c;
                    let _e149 = cs;
                    let _e151 = age;
                    let _e154 = (*p_2);
                    d = ((length((_e145 - _e146)) - ((2.3f * _e149) * _e151)) - (0.6f * smoothstep(0.6f, 1f, _e154)));
                    let _e158 = w;
                    let _e159 = age;
                    wh = (_e158 * smoothstep(0f, 0.06f, _e159));
                    let _e162 = hRim;
                    let _e163 = wh;
                    let _e164 = wh;
                    let _e166 = d;
                    let _e167 = wh;
                    let _e169 = d;
                    let _e170 = wh;
                    hRim = max(_e162, sqrt(max(((_e163 * _e164) - ((_e166 - _e167) * (_e169 - _e170))), 0f)));
                    let _e177 = d;
                    let _e178 = d1_;
                    if (_e177 < _e178) {
                        let _e180 = d1_;
                        d2_ = _e180;
                        let _e181 = c1_;
                        c2_ = _e181;
                        let _e182 = s1_;
                        s2_ = _e182;
                        let _e183 = d;
                        d1_ = _e183;
                        let _e184 = c;
                        c1_ = _e184;
                        let _e186 = h[0u];
                        s1_ = _e186;
                    } else {
                        let _e187 = d;
                        let _e188 = d2_;
                        if (_e187 < _e188) {
                            let _e190 = d;
                            d2_ = _e190;
                            let _e191 = c;
                            c2_ = _e191;
                            let _e193 = h[0u];
                            s2_ = _e193;
                        }
                    }
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e194 = i;
                    i = (_e194 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e196 = j;
            j = (_e196 + 1i);
        }
    }
    let _e198 = d1_;
    let _e200 = hRim;
    hRim = (_e200 * step(0f, _e198));
    let _e202 = d2_;
    if (_e202 > 100f) {
        let _e204 = d1_;
        let _e205 = hRim;
        return vec2<f32>(_e204, _e205);
    }
    let _e207 = d2_;
    let _e208 = d1_;
    e = (0.5f * (_e207 - _e208));
    let _e211 = d1_;
    let _e212 = d2_;
    let _e215 = w;
    meet = clamp((1f - ((0.5f * (_e211 + _e212)) / (2f * _e215))), 0f, 1f);
    let _e220 = c2_;
    let _e221 = c1_;
    axis = normalize((_e220 - _e221));
    let _e225 = axis[0u];
    let _e228 = axis;
    axis = (_e228 * select(1f, -1f, (_e225 < 0f)));
    let _e230 = (*x);
    let _e231 = c1_;
    let _e232 = c2_;
    let _e237 = axis[1u];
    let _e240 = axis[0u];
    along = dot((_e230 - ((_e231 + _e232) * 0.5f)), vec2<f32>(-(_e237), _e240));
    let _e243 = w;
    lambda = (6.5f * _e243);
    let _e245 = along;
    let _e246 = lambda;
    let _e248 = s1_;
    let _e250 = s2_;
    k = (((_e245 / _e246) + _e248) + _e250);
    let _e252 = e;
    let _e253 = k;
    let _e256 = lambda;
    db = length(vec2<f32>(_e252, ((fract(_e253) - 0.5f) * _e256)));
    let _e260 = (*p_2);
    beading = smoothstep(0.4f, 0.62f, _e260);
    let _e262 = (*p_2);
    dry = (1f - smoothstep(0.62f, 0.97f, _e262));
    let _e265 = w;
    let _e266 = meet;
    let _e269 = beading;
    wr = ((_e265 * sqrt(_e266)) * (1f - _e269));
    let _e272 = w;
    let _e274 = beading;
    let _e277 = dry;
    rb = (((1.55f * _e272) * smoothstep(0f, 1f, _e274)) * _e277);
    let _e279 = wr;
    let _e280 = wr;
    let _e282 = e;
    let _e283 = e;
    hRidge = sqrt(max(((_e279 * _e280) - (_e282 * _e283)), 0f));
    let _e288 = rb;
    let _e289 = rb;
    let _e291 = db;
    let _e292 = db;
    hBead = sqrt(max(((_e288 * _e289) - (_e291 * _e292)), 0f));
    let _e297 = d1_;
    let _e298 = wr;
    if (_e298 > 0f) {
        let _e300 = wr;
        let _e301 = e;
        local = (_e300 - _e301);
    } else {
        local = -1f;
    }
    let _e303 = local;
    let _e304 = rb;
    if (_e304 > 0f) {
        let _e306 = rb;
        let _e307 = db;
        local_1 = (_e306 - _e307);
    } else {
        local_1 = -1f;
    }
    let _e309 = local_1;
    inside = max(_e297, max(_e303, _e309));
    let _e312 = inside;
    let _e313 = hRim;
    let _e314 = hRidge;
    let _e315 = hBead;
    return vec2<f32>(_e312, max(_e313, max(_e314, _e315)));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p_3: f32;
    var asp: vec2<f32>;
    var x_1: vec2<f32>;
    var L: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: f32;
    var px: f32;
    var cover: f32;
    var to: vec4<f32>;
    var param_3: vec2<f32>;
    var eps: f32;
    var g: vec2<f32>;
    var param_4: vec2<f32>;
    var param_5: f32;
    var param_6: vec2<f32>;
    var param_7: f32;
    var n_1: vec3<f32>;
    var off: vec2<f32>;
    var img: vec4<f32>;
    var param_8: vec2<f32>;
    var param_9: vec2<f32>;
    var light: vec3<f32>;
    var hv: vec3<f32>;
    var diffuse: f32;
    var spec: f32;
    var side: f32;
    var c_1: vec3<f32>;
    var wet: vec4<f32>;

    let _e91 = uniforms.progress;
    p_3 = _e91;
    let _e93 = uniforms.ratio;
    asp = vec2<f32>(_e93, 1f);
    let _e95 = (*uv_2);
    let _e96 = asp;
    x_1 = (_e95 * _e96);
    let _e98 = x_1;
    param_1 = _e98;
    let _e99 = p_3;
    param_2 = _e99;
    let _e100 = liquid((&param_1), (&param_2));
    L = _e100;
    px = 0.0015f;
    let _e102 = L[0u];
    let _e103 = px;
    cover = clamp(((_e102 / _e103) + 0.5f), 0f, 1f);
    let _e107 = (*uv_2);
    param_3 = _e107;
    let _e108 = getToColor((&param_3));
    to = _e108;
    let _e110 = uniforms.gloss;
    let _e112 = p_3;
    let _e117 = L[0u];
    let _e123 = L[0u];
    let _e127 = to;
    let _e129 = (_e127.xyz * (1f - ((((0.18f * _e110) * (1f - smoothstep(0.8f, 0.98f, _e112))) * (1f - smoothstep(0f, 0.012f, -(_e117)))) * step(_e123, 0f))));
    to[0u] = _e129.x;
    to[1u] = _e129.y;
    to[2u] = _e129.z;
    let _e136 = cover;
    if (_e136 <= 0f) {
        let _e138 = to;
        return _e138;
    }
    eps = 0.002f;
    let _e139 = x_1;
    let _e140 = eps;
    param_4 = (_e139 + vec2<f32>(_e140, 0f));
    let _e143 = p_3;
    param_5 = _e143;
    let _e144 = liquid((&param_4), (&param_5));
    let _e147 = L[1u];
    let _e149 = x_1;
    let _e150 = eps;
    param_6 = (_e149 + vec2<f32>(0f, _e150));
    let _e153 = p_3;
    param_7 = _e153;
    let _e154 = liquid((&param_6), (&param_7));
    let _e157 = L[1u];
    let _e160 = eps;
    g = (vec2<f32>((_e144.y - _e147), (_e154.y - _e157)) / vec2(_e160));
    let _e163 = g;
    g = clamp(_e163, vec2(-6f), vec2(6f));
    let _e167 = g;
    let _e168 = -(_e167);
    n_1 = normalize(vec3<f32>(_e168.x, _e168.y, 1f));
    let _e173 = g;
    let _e175 = L[1u];
    let _e179 = uniforms.gloss;
    off = (((_e173 * _e175) * 0.5f) * _e179);
    let _e181 = x_1;
    let _e182 = off;
    let _e184 = asp;
    param_8 = ((_e181 + _e182) / _e184);
    let _e186 = fold((&param_8));
    param_9 = _e186;
    let _e187 = getFromColor((&param_9));
    img = _e187;
    light = vec3<f32>(-0.45112923f, 0.55138016f, 0.7017566f);
    let _e188 = light;
    hv = normalize((_e188 + vec3<f32>(0f, 0f, 1f)));
    let _e191 = n_1;
    let _e192 = light;
    let _e195 = light[2u];
    diffuse = (dot(_e191, _e192) - _e195);
    let _e197 = n_1;
    let _e198 = hv;
    let _e203 = hv[2u];
    spec = max((pow(max(dot(_e197, _e198), 0f), 60f) - pow(_e203, 60f)), 0f);
    let _e208 = n_1[2u];
    side = pow((1f - _e208), 3f);
    let _e211 = img;
    let _e214 = uniforms.gloss;
    let _e216 = diffuse;
    let _e221 = uniforms.gloss;
    let _e223 = side;
    let _e228 = uniforms.gloss;
    let _e229 = spec;
    c_1 = (((_e211.xyz * (1f + ((0.45f * _e214) * _e216))) * (1f - ((0.5f * _e221) * _e223))) + vec3((_e228 * _e229)));
    let _e234 = uniforms.gloss;
    let _e237 = L[0u];
    let _e242 = c_1;
    c_1 = (_e242 * (1f - ((0.35f * _e234) * (1f - smoothstep(0f, 0.004f, _e237)))));
    let _e244 = c_1;
    let _e246 = img[3u];
    wet = vec4<f32>(_e244.x, _e244.y, _e244.z, _e246);
    let _e251 = to;
    let _e252 = wet;
    let _e253 = cover;
    return mix(_e251, _e252, vec4(_e253));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.holes = params.holes;
    uniforms.rim = params.rim;
    uniforms.gloss = params.gloss;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
