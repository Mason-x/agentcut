// Adapted from gl-transitions@3.7.0 (Tableau)
struct Params {
    folds: f32,
    shading: f32,
    hitch: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    folds: f32,
    shading: f32,
    hitch: f32,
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

fn edgeY(x: ptr<function, f32>, c: ptr<function, vec2<f32>>, k: ptr<function, f32>, q: ptr<function, f32>) -> f32 {
    var b: f32;
    var r: f32;

    let _e58 = (*x);
    let _e60 = (*c)[0u];
    if (_e58 >= _e60) {
        let _e62 = (*x);
        let _e65 = (*c)[0u];
        b = clamp(((0.5f - _e62) / max((0.5f - _e65), 0.0001f)), 0f, 1f);
        let _e71 = (*c)[1u];
        let _e73 = b;
        let _e74 = (*q);
        let _e78 = (*q);
        return (1f - ((1f - _e71) * (1f - pow(max((1f - pow(_e73, _e74)), 0f), (1f / _e78)))));
    }
    let _e84 = (*x);
    let _e86 = (*c)[0u];
    r = (_e84 / _e86);
    let _e89 = (*c)[1u];
    let _e90 = (*k);
    let _e91 = (*k);
    let _e93 = r;
    let _e95 = r;
    return (_e89 * (_e90 + (((1f - _e91) * _e93) * _e95)));
}

fn edgeX(y: ptr<function, f32>, c_1: ptr<function, vec2<f32>>, k_1: ptr<function, f32>, q_1: ptr<function, f32>) -> f32 {
    var t: f32;
    var r_1: f32;
    var local: f32;

    let _e59 = (*y);
    let _e61 = (*c_1)[1u];
    if (_e59 >= _e61) {
        let _e63 = (*y);
        let _e66 = (*c_1)[1u];
        t = clamp(((1f - _e63) / max((1f - _e66), 0.0001f)), 0f, 1f);
        let _e72 = (*c_1)[0u];
        let _e74 = t;
        let _e76 = (*q_1);
        let _e80 = (*q_1);
        return (0.5f - ((0.5f - _e72) * pow(max((1f - pow((1f - _e74), _e76)), 0f), (1f / _e80))));
    }
    let _e85 = (*y);
    let _e87 = (*c_1)[1u];
    let _e90 = (*k_1);
    let _e92 = (*k_1);
    r_1 = (((_e85 / max(_e87, 0.0001f)) - _e90) / (1f - _e92));
    let _e96 = (*c_1)[0u];
    let _e97 = r_1;
    if (_e97 >= 0f) {
        let _e99 = r_1;
        local = sqrt(_e99);
    } else {
        let _e101 = r_1;
        local = -(sqrt(-(_e101)));
    }
    let _e105 = local;
    return (_e96 * _e105);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p: f32;
    var G: f32;
    var f: f32;
    var fly: f32;
    var k_2: f32;
    var lift: f32;
    var bunch: f32;
    var c_2: vec2<f32>;
    var q_2: f32;
    var right: f32;
    var x_1: f32;
    var y_1: f32;
    var e: f32;
    var param: f32;
    var param_1: vec2<f32>;
    var param_2: f32;
    var param_3: f32;
    var dx: f32;
    var dy: f32;
    var param_4: f32;
    var param_5: vec2<f32>;
    var param_6: f32;
    var param_7: f32;
    var d: f32;
    var w: f32;
    var inside: f32;
    var span: f32;
    var u: f32;
    var hem: f32;
    var v: f32;
    var n: f32;
    var a: f32;
    var squeeze: f32;
    var amp: f32;
    var su: f32;
    var from_: vec4<f32>;
    var param_8: vec2<f32>;
    var slope: f32;
    var tilt: f32;
    var nrm: vec3<f32>;
    var L: vec3<f32>;
    var diffuse: f32;
    var sheen: f32;
    var crease: f32;
    var edge: f32;
    var light: f32;
    var to: vec4<f32>;
    var param_9: vec2<f32>;
    var shadow: f32;

    let _e103 = uniforms.progress;
    p = _e103;
    let _e104 = p;
    G = smoothstep(0f, 0.62f, _e104);
    let _e106 = p;
    f = clamp(((_e106 - 0.42f) / 0.58f), 0f, 1f);
    let _e110 = f;
    let _e111 = f;
    let _e113 = f;
    fly = ((_e110 * _e111) * (3f - (2f * _e113)));
    let _e117 = fly;
    k_2 = (0.7f * _e117);
    let _e119 = k_2;
    let _e121 = uniforms.hitch;
    let _e124 = f;
    let _e126 = f;
    lift = (((1.08f - (_e119 * _e121)) * _e124) * _e126);
    let _e129 = uniforms.ratio;
    bunch = clamp((0.2f / _e129), 0.1f, 0.18f);
    let _e132 = bunch;
    let _e134 = G;
    let _e138 = uniforms.hitch;
    let _e139 = G;
    c_2 = vec2<f32>((0.5f - ((0.5f - _e132) * _e134)), (_e138 * smoothstep(0f, 0.8f, _e139)));
    let _e143 = G;
    q_2 = mix(0.6f, 2f, smoothstep(0f, 0.7f, _e143));
    let _e147 = (*uv_2)[0u];
    right = step(0.5f, _e147);
    let _e150 = (*uv_2)[0u];
    let _e152 = (*uv_2)[0u];
    let _e154 = right;
    x_1 = mix(_e150, (1f - _e152), _e154);
    let _e157 = (*uv_2)[1u];
    let _e158 = lift;
    y_1 = (_e157 - _e158);
    let _e160 = y_1;
    param = _e160;
    let _e161 = c_2;
    param_1 = _e161;
    let _e162 = k_2;
    param_2 = _e162;
    let _e163 = q_2;
    param_3 = _e163;
    let _e164 = edgeX((&param), (&param_1), (&param_2), (&param_3));
    e = _e164;
    let _e165 = e;
    let _e166 = x_1;
    let _e169 = uniforms.ratio;
    dx = ((_e165 - _e166) * _e169);
    let _e171 = y_1;
    let _e172 = x_1;
    param_4 = _e172;
    let _e173 = c_2;
    param_5 = _e173;
    let _e174 = k_2;
    param_6 = _e174;
    let _e175 = q_2;
    param_7 = _e175;
    let _e176 = edgeY((&param_4), (&param_5), (&param_6), (&param_7));
    dy = (_e171 - _e176);
    let _e178 = dx;
    let _e179 = dy;
    let _e182 = dx;
    let _e183 = dy;
    d = ((_e178 * abs(_e179)) / max(length(vec2<f32>(_e182, _e183)), 0.000001f));
    let _e188 = G;
    w = ((0.002f * _e188) + 0.0001f);
    let _e191 = d;
    let _e192 = w;
    inside = clamp((1f + (_e191 / _e192)), 0f, 1f);
    let _e197 = c_2[0u];
    let _e198 = e;
    let _e200 = c_2[1u];
    let _e201 = y_1;
    span = mix(_e197, _e198, step(_e200, _e201));
    let _e204 = x_1;
    let _e205 = span;
    u = clamp((_e204 / max(_e205, 0.0001f)), 0f, 1f);
    let _e210 = c_2[1u];
    let _e211 = u;
    let _e212 = u;
    let _e214 = k_2;
    hem = (_e210 * mix((_e211 * _e212), 1f, _e214));
    let _e217 = y_1;
    let _e219 = hem;
    v = clamp(((1f - _e217) / max((1f - _e219), 0.0001f)), 0f, 1f);
    let _e225 = uniforms.folds;
    let _e227 = uniforms.ratio;
    n = max(2f, floor(((_e225 * min(_e227, 1f)) + 0.5f)));
    let _e233 = n;
    let _e235 = u;
    let _e237 = n;
    let _e239 = u;
    a = (((6.2831855f * _e233) * _e235) + (0.7f * sin(((((3.1415927f * _e237) * _e239) * 0.73f) + 1.3f))));
    let _e246 = span;
    squeeze = (1f - (2f * _e246));
    let _e249 = G;
    let _e250 = squeeze;
    let _e253 = n;
    let _e255 = u;
    amp = ((_e249 * mix(0.3f, 0.95f, _e250)) * (0.8f + (0.2f * sin(((((3.1415927f * _e253) * _e255) * 0.41f) + 0.4f)))));
    let _e263 = u;
    let _e264 = amp;
    let _e265 = a;
    let _e268 = n;
    su = clamp((_e263 + ((_e264 * sin(_e265)) / (6.2831855f * _e268))), 0f, 1f);
    let _e273 = su;
    let _e275 = su;
    let _e278 = right;
    let _e280 = v;
    param_8 = vec2<f32>(mix((0.5f * _e273), (1f - (0.5f * _e275)), _e278), (1f - _e280));
    let _e283 = getFromColor((&param_8));
    from_ = _e283;
    let _e284 = amp;
    let _e286 = a;
    slope = ((2.2f * _e284) * cos(_e286));
    let _e289 = G;
    let _e291 = v;
    let _e293 = v;
    let _e295 = u;
    tilt = ((((1.1f * _e289) * _e291) * _e293) * (0.3f + (0.7f * _e295)));
    let _e299 = slope;
    let _e301 = tilt;
    nrm = normalize(vec3<f32>(-(_e299), -(_e301), 1f));
    L = vec3<f32>(-0.28745556f, 0.49278092f, 0.8213016f);
    let _e305 = nrm;
    let _e306 = L;
    let _e310 = L[2u];
    diffuse = (max(dot(_e305, _e306), 0f) / _e310);
    let _e312 = nrm;
    let _e313 = L;
    sheen = pow(max(dot(_e312, normalize((_e313 + vec3<f32>(0f, 0f, 1f)))), 0f), 10f);
    let _e319 = a;
    crease = (0.5f + (0.5f * sin(_e319)));
    let _e323 = d;
    edge = exp((-(max(_e323, 0f)) * 70f));
    let _e328 = diffuse;
    let _e329 = crease;
    let _e331 = crease;
    let _e333 = amp;
    let _e337 = squeeze;
    let _e339 = v;
    let _e341 = G;
    let _e345 = edge;
    let _e349 = sheen;
    let _e351 = amp;
    light = ((((_e328 * (1f - (((0.5f * _e329) * _e331) * _e333))) * (1f - (((0.3f * _e337) * _e339) * _e341))) * (1f - (0.3f * _e345))) + ((0.22f * _e349) * _e351));
    let _e354 = light;
    let _e356 = uniforms.shading;
    let _e357 = G;
    let _e361 = from_;
    let _e363 = (_e361.xyz * mix(1f, _e354, (_e356 * smoothstep(0f, 0.25f, _e357))));
    from_[0u] = _e363.x;
    from_[1u] = _e363.y;
    from_[2u] = _e363.z;
    let _e370 = (*uv_2);
    param_9 = _e370;
    let _e371 = getToColor((&param_9));
    to = _e371;
    let _e373 = uniforms.shading;
    let _e375 = d;
    let _e381 = G;
    let _e383 = fly;
    shadow = ((((0.5f * _e373) * exp((max(-(_e375), 0f) * -30f))) * _e381) * (1f - _e383));
    let _e386 = shadow;
    let _e388 = to;
    let _e390 = (_e388.xyz * (1f - _e386));
    to[0u] = _e390.x;
    to[1u] = _e390.y;
    to[2u] = _e390.z;
    let _e397 = to;
    let _e398 = from_;
    let _e399 = inside;
    return mix(_e397, _e398, vec4(_e399));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.folds = params.folds;
    uniforms.shading = params.shading;
    uniforms.hitch = params.hitch;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
