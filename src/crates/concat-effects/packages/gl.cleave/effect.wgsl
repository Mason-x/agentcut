// Adapted from gl-transitions@3.7.0 (Cleave)
struct Params {
    direction_x: f32,
    direction_y: f32,
    opening: f32,
    squash: f32,
    shading: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    direction: vec2<f32>,
    opening: f32,
    squash: f32,
    shading: f32,
}

var<private> uniforms: GlUniforms;


fn zigzag(v: ptr<function, f32>) -> f32 {
    let _e40 = (*v);
    return ((abs((fract(_e40) - 0.5f)) * 4f) - 1f);
}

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

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p: f32;
    var S: vec2<f32>;
    var D: vec2<f32>;
    var local: vec2<f32>;
    var N: vec2<f32>;
    var q: vec2<f32>;
    var len: f32;
    var halfWidth: f32;
    var t: f32;
    var c: f32;
    var x: f32;
    var side: f32;
    var a: f32;
    var drive: f32;
    var tip: f32;
    var b: f32;
    var apart: f32;
    var k: f32;
    var wedge: f32;
    var w: f32;
    var to: vec4<f32>;
    var param: vec2<f32>;
    var shadow: f32;
    var d: f32;
    var bunch: f32;
    var fall: f32;
    var qf: vec2<f32>;
    var from_: vec4<f32>;
    var param_1: vec2<f32>;
    var ridge: f32;
    var lip: f32;
    var light: f32;
    var grow: f32;
    var crackLen: f32;
    var ahead: f32;
    var xc: f32;
    var param_2: f32;
    var param_3: f32;
    var taper: f32;
    var width: f32;
    var m: f32;

    let _e82 = uniforms.progress;
    p = _e82;
    let _e84 = uniforms.ratio;
    S = vec2<f32>(_e84, 1f);
    let _e88 = uniforms.direction[0u];
    let _e92 = uniforms.direction[1u];
    if (abs(_e88) > abs(_e92)) {
        let _e97 = uniforms.direction[0u];
        local = vec2<f32>(sign(_e97), 0f);
    } else {
        let _e102 = uniforms.direction[1u];
        local = vec2<f32>(0f, select(-1f, 1f, (_e102 > 0f)));
    }
    let _e106 = local;
    D = _e106;
    let _e108 = D[1u];
    let _e111 = D[0u];
    N = vec2<f32>(-(_e108), _e111);
    let _e113 = (*uv_2);
    let _e116 = S;
    q = ((_e113 - vec2(0.5f)) * _e116);
    let _e119 = D[0u];
    let _e122 = uniforms.ratio;
    let _e125 = D[1u];
    len = ((abs(_e119) * _e122) + abs(_e125));
    let _e129 = D[1u];
    let _e132 = uniforms.ratio;
    let _e135 = D[0u];
    halfWidth = (0.5f * ((abs(_e129) * _e132) + abs(_e135)));
    let _e139 = q;
    let _e140 = D;
    let _e142 = len;
    t = (dot(_e139, _e140) + (0.5f * _e142));
    let _e145 = q;
    let _e146 = N;
    c = dot(_e145, _e146);
    let _e148 = c;
    x = abs(_e148);
    let _e150 = c;
    side = select(1f, -1f, (_e150 < 0f));
    let _e153 = p;
    a = clamp((_e153 / 0.62f), 0f, 1f);
    let _e156 = a;
    let _e157 = a;
    let _e159 = a;
    drive = ((_e156 * _e157) * (3f - (2f * _e159)));
    let _e163 = len;
    let _e164 = drive;
    tip = (_e163 * _e164);
    let _e166 = p;
    b = clamp(((_e166 - 0.5f) / 0.5f), 0f, 1f);
    let _e170 = b;
    let _e171 = b;
    apart = (_e170 * _e171);
    let _e174 = uniforms.opening;
    k = tan(radians(_e174));
    let _e177 = k;
    let _e178 = tip;
    let _e179 = t;
    wedge = (_e177 * max((_e178 - _e179), 0f));
    let _e183 = wedge;
    let _e184 = halfWidth;
    let _e186 = len;
    let _e187 = t;
    let _e191 = apart;
    let _e193 = tip;
    let _e194 = t;
    w = (_e183 + ((((_e184 + 0.02f) + (0.3f * (_e186 - _e187))) * _e191) * clamp((1f + ((_e193 - _e194) / 0.0025f)), 0f, 1f)));
    let _e201 = q;
    let _e202 = D;
    let _e203 = len;
    let _e205 = drive;
    let _e209 = S;
    param = (((_e201 + ((_e202 * _e203) * (1f - _e205))) / _e209) + vec2(0.5f));
    let _e213 = getToColor((&param));
    to = _e213;
    let _e215 = uniforms.shading;
    let _e217 = w;
    let _e218 = x;
    let _e223 = uniforms.opening;
    let _e230 = apart;
    let _e233 = w;
    let _e234 = x;
    shadow = ((((_e215 * 0.7f) * exp(((-(max((_e217 - _e218), 0f)) * cos(radians(_e223))) / 0.035f))) * (1f - _e230)) * clamp((1f + ((_e233 - _e234) / 0.0025f)), 0f, 1f));
    let _e240 = shadow;
    let _e242 = to;
    let _e244 = (_e242.xyz * (1f - _e240));
    to[0u] = _e244.x;
    to[1u] = _e244.y;
    to[2u] = _e244.z;
    let _e251 = x;
    let _e252 = w;
    d = max((_e251 - _e252), 0f);
    let _e255 = wedge;
    let _e257 = uniforms.squash;
    let _e259 = apart;
    bunch = ((_e255 * _e257) * (1f - _e259));
    let _e262 = d;
    fall = exp((-(_e262) / 0.11f));
    let _e266 = t;
    let _e267 = len;
    let _e270 = D;
    let _e272 = side;
    let _e273 = d;
    let _e274 = bunch;
    let _e275 = fall;
    let _e280 = N;
    qf = ((_e270 * (_e266 - (0.5f * _e267))) + (_e280 * (_e272 * (_e273 + (_e274 * (1f - _e275))))));
    let _e283 = qf;
    let _e284 = S;
    param_1 = ((_e283 / _e284) + vec2(0.5f));
    let _e288 = getFromColor((&param_1));
    from_ = _e288;
    let _e289 = bunch;
    let _e291 = fall;
    ridge = ((_e289 / 0.11f) * _e291);
    let _e293 = d;
    lip = (1f - smoothstep(0f, 0.012f, _e293));
    let _e297 = uniforms.shading;
    let _e298 = lip;
    let _e300 = ridge;
    let _e303 = ridge;
    let _e306 = lip;
    let _e309 = fall;
    light = (1f + (_e297 * (((0.5f * _e298) * min(_e300, 1f)) - (((0.3f * min(_e303, 1.5f)) * (1f - _e306)) * (1f - (0.5f * _e309))))));
    let _e316 = p;
    grow = clamp((_e316 / 0.08f), 0f, 1f);
    let _e319 = grow;
    crackLen = (0.2f * _e319);
    let _e321 = t;
    let _e322 = tip;
    ahead = (_e321 - _e322);
    let _e324 = ahead;
    let _e326 = ahead;
    let _e327 = crackLen;
    if ((_e324 > 0f) && (_e326 < _e327)) {
        let _e330 = ahead;
        let _e332 = t;
        param_2 = (_e332 * 21f);
        let _e334 = zigzag((&param_2));
        let _e336 = t;
        param_3 = ((_e336 * 57f) + 0.3f);
        let _e339 = zigzag((&param_3));
        xc = (smoothstep(0f, 0.02f, _e330) * ((0.006f * _e334) + (0.0025f * _e339)));
        let _e343 = ahead;
        let _e344 = crackLen;
        taper = (1f - (_e343 / _e344));
        let _e347 = taper;
        width = (0.0015f + (0.004f * _e347));
        let _e350 = width;
        let _e351 = width;
        let _e353 = c;
        let _e354 = xc;
        let _e360 = taper;
        let _e362 = grow;
        let _e365 = light;
        light = (_e365 * (1f - (((0.75f * (1f - smoothstep(_e350, (_e351 + 0.0025f), abs((_e353 - _e354))))) * _e360) * _e362)));
    }
    let _e367 = light;
    let _e368 = from_;
    let _e370 = (_e368.xyz * _e367);
    from_[0u] = _e370.x;
    from_[1u] = _e370.y;
    from_[2u] = _e370.z;
    let _e377 = x;
    let _e378 = w;
    let _e384 = w;
    m = mix(1f, clamp((0.5f + ((0.5f * (_e377 - _e378)) / 0.0025f)), 0f, 1f), clamp((_e384 / 0.0025f), 0f, 1f));
    let _e388 = to;
    let _e389 = from_;
    let _e390 = m;
    return mix(_e388, _e389, vec4(_e390));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.direction = vec2<f32>(params.direction_x, params.direction_y);
    uniforms.opening = params.opening;
    uniforms.squash = params.squash;
    uniforms.shading = params.shading;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
