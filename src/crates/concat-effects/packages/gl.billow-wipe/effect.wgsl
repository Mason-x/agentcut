// Adapted from gl-transitions@3.7.0 (BillowWipe)
struct Params {
    direction_x: f32,
    direction_y: f32,
    spacing: f32,
    winding: f32,
    drift: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    direction: vec2<f32>,
    spacing: f32,
    winding: f32,
    drift: f32,
}

var<private> uniforms: GlUniforms;


fn mirror(v: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e39 = (*v);
    let _e40 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e39 - (floor((_e39 / _e40)) * _e40)))));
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
    var t: f32;
    var dir: vec2<f32>;
    var local: vec2<f32>;
    var side: vec2<f32>;
    var aspect: vec2<f32>;
    var p: vec2<f32>;
    var E: f32;
    var S: f32;
    var R: f32;
    var e: f32;
    var front: f32;
    var slide: f32;
    var u: f32;
    var v_1: f32;
    var cu: f32;
    var q: vec2<f32>;
    var r: f32;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var x: f32;
    var s: f32;
    var fall: f32;
    var turns: f32;
    var a: f32;
    var c: f32;
    var sn: f32;
    var w: vec2<f32>;
    var src: vec2<f32>;
    var param_2: vec2<f32>;
    var outgoing: vec4<f32>;
    var param_3: vec2<f32>;
    var incoming: vec4<f32>;
    var param_4: vec2<f32>;
    var dfall: f32;
    var grad: vec2<f32>;
    var local_1: vec2<f32>;
    var phi: f32;
    var m: f32;
    var lip: f32;
    var shadow: f32;
    var col: vec4<f32>;
    var local_2: vec4<f32>;

    let _e82 = uniforms.progress;
    t = _e82;
    let _e84 = uniforms.direction;
    if (length(_e84) > 0f) {
        let _e88 = uniforms.direction;
        local = normalize(_e88);
    } else {
        local = vec2<f32>(0f, -1f);
    }
    let _e90 = local;
    dir = _e90;
    let _e92 = dir[1u];
    let _e95 = dir[0u];
    side = vec2<f32>(-(_e92), _e95);
    let _e98 = uniforms.ratio;
    aspect = vec2<f32>(_e98, 1f);
    let _e100 = (*uv_2);
    let _e103 = aspect;
    p = ((_e100 - vec2(0.5f)) * _e103);
    let _e106 = dir[0u];
    let _e109 = uniforms.ratio;
    let _e112 = dir[1u];
    E = (0.5f * ((abs(_e106) * _e109) + abs(_e112)));
    let _e117 = uniforms.spacing;
    S = max(_e117, 0.01f);
    let _e119 = S;
    R = (0.47f * _e119);
    let _e121 = t;
    let _e122 = t;
    let _e123 = t;
    let _e125 = t;
    e = mix(_e121, ((_e122 * _e123) * (3f - (2f * _e125))), 0.3f);
    let _e130 = E;
    let _e132 = R;
    let _e136 = E;
    let _e137 = R;
    let _e140 = e;
    front = mix((-(_e130) - max((0.5f * _e132), 0.0365f)), ((_e136 + _e137) + 0.02f), _e140);
    let _e143 = uniforms.drift;
    let _e144 = t;
    slide = (_e143 * _e144);
    let _e146 = p;
    let _e147 = side;
    let _e149 = slide;
    u = (dot(_e146, _e147) - _e149);
    let _e151 = front;
    let _e152 = p;
    let _e153 = dir;
    v_1 = (_e151 - dot(_e152, _e153));
    let _e156 = u;
    let _e157 = S;
    let _e161 = S;
    cu = (floor(((_e156 / _e157) + 0.5f)) * _e161);
    let _e163 = u;
    let _e164 = cu;
    let _e166 = v_1;
    q = vec2<f32>((_e163 - _e164), _e166);
    let _e168 = q;
    r = length(_e168);
    let _e170 = v_1;
    let _e171 = R;
    if (_e170 < -(max(_e171, 0.035f))) {
        let _e175 = (*uv_2);
        param = _e175;
        let _e176 = getFromColor((&param));
        return _e176;
    }
    let _e177 = v_1;
    let _e178 = R;
    if (_e177 > max(_e178, 0.02f)) {
        let _e181 = (*uv_2);
        param_1 = _e181;
        let _e182 = getToColor((&param_1));
        return _e182;
    }
    let _e183 = r;
    let _e184 = R;
    x = clamp((_e183 / _e184), 0f, 1f);
    let _e187 = x;
    let _e188 = x;
    let _e190 = x;
    s = (1f - ((_e187 * _e188) * (3f - (2f * _e190))));
    let _e195 = s;
    let _e196 = s;
    fall = (_e195 * _e196);
    let _e199 = uniforms.winding;
    let _e200 = t;
    let _e203 = t;
    turns = ((1.5f + (_e199 * _e200)) * smoothstep(0f, 0.15f, _e203));
    let _e206 = turns;
    let _e207 = fall;
    a = (_e206 * _e207);
    let _e209 = a;
    c = cos(_e209);
    let _e211 = a;
    sn = sin(_e211);
    let _e213 = c;
    let _e215 = q[0u];
    let _e217 = sn;
    let _e219 = q[1u];
    let _e222 = c;
    let _e224 = q[1u];
    let _e226 = sn;
    let _e228 = q[0u];
    w = vec2<f32>(((_e213 * _e215) + (_e217 * _e219)), ((_e222 * _e224) - (_e226 * _e228)));
    let _e232 = (*uv_2);
    let _e234 = w[0u];
    let _e236 = q[0u];
    let _e238 = side;
    let _e241 = w[1u];
    let _e243 = q[1u];
    let _e245 = dir;
    let _e248 = aspect;
    param_2 = (_e232 + (((_e238 * (_e234 - _e236)) - (_e245 * (_e241 - _e243))) / _e248));
    let _e251 = mirror((&param_2));
    src = _e251;
    let _e252 = src;
    param_3 = _e252;
    let _e253 = getFromColor((&param_3));
    outgoing = _e253;
    let _e254 = src;
    param_4 = _e254;
    let _e255 = getToColor((&param_4));
    incoming = _e255;
    let _e256 = s;
    let _e258 = x;
    let _e260 = x;
    let _e263 = R;
    dfall = ((((-12f * _e256) * _e258) * (1f - _e260)) / _e263);
    let _e265 = sn;
    let _e267 = c;
    let _e270 = w[0u];
    let _e271 = turns;
    let _e273 = dfall;
    let _e275 = r;
    if (_e275 > 0f) {
        let _e277 = q;
        let _e278 = r;
        local_1 = (_e277 / vec2(_e278));
    } else {
        local_1 = vec2<f32>(0f, 0f);
    }
    let _e281 = local_1;
    grad = (vec2<f32>(-(_e265), _e267) - (_e281 * ((_e270 * _e271) * _e273)));
    let _e285 = w[1u];
    let _e286 = grad;
    phi = (_e285 / max(length(_e286), 0.1f));
    let _e290 = phi;
    m = smoothstep(-0.0015f, 0.0015f, _e290);
    let _e292 = phi;
    lip = (1f - smoothstep(0f, 0.02f, _e292));
    let _e295 = phi;
    shadow = (1f - smoothstep(0f, 0.035f, -(_e295)));
    let _e299 = incoming;
    let _e304 = lip;
    let _e306 = incoming;
    let _e308 = (_e306.xyz + (((vec3(1f) - _e299.xyz) * 0.25f) * _e304));
    incoming[0u] = _e308.x;
    incoming[1u] = _e308.y;
    incoming[2u] = _e308.z;
    let _e315 = shadow;
    let _e317 = shadow;
    let _e320 = outgoing;
    let _e322 = (_e320.xyz * (1f - ((0.3f * _e315) * _e317)));
    outgoing[0u] = _e322.x;
    outgoing[1u] = _e322.y;
    outgoing[2u] = _e322.z;
    let _e329 = outgoing;
    let _e332 = outgoing[3u];
    let _e333 = (_e329.xyz * _e332);
    let _e335 = outgoing[3u];
    let _e340 = incoming;
    let _e343 = incoming[3u];
    let _e344 = (_e340.xyz * _e343);
    let _e346 = incoming[3u];
    let _e351 = m;
    col = mix(vec4<f32>(_e333.x, _e333.y, _e333.z, _e335), vec4<f32>(_e344.x, _e344.y, _e344.z, _e346), vec4(_e351));
    let _e355 = col[3u];
    if (_e355 > 0f) {
        let _e357 = col;
        let _e360 = col[3u];
        let _e362 = (_e357.xyz / vec3(_e360));
        let _e364 = col[3u];
        local_2 = vec4<f32>(_e362.x, _e362.y, _e362.z, _e364);
    } else {
        local_2 = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e369 = local_2;
    return _e369;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.direction = vec2<f32>(params.direction_x, params.direction_y);
    uniforms.spacing = params.spacing;
    uniforms.winding = params.winding;
    uniforms.drift = params.drift;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
