// Adapted from gl-transitions@3.7.0 (SoapDrop)
struct Params {
    center_x: f32,
    center_y: f32,
    crumple: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    center: vec2<f32>,
    crumple: f32,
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

fn sdMirror(v: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e74 = (*v);
    let _e75 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e74 - (floor((_e74 / _e75)) * _e75)))));
}

fn sdHash(p: ptr<function, f32>) -> f32 {
    let _e74 = (*p);
    (*p) = fract((_e74 * 0.1031f));
    let _e77 = (*p);
    let _e79 = (*p);
    (*p) = (_e79 * (_e77 + 33.33f));
    let _e81 = (*p);
    let _e82 = (*p);
    let _e84 = (*p);
    (*p) = (_e84 * (_e81 + _e82));
    let _e86 = (*p);
    return fract(_e86);
}

fn sdNoise(x: ptr<function, f32>, n: ptr<function, f32>) -> f32 {
    var i: f32;
    var f: f32;
    var param: f32;
    var param_1: f32;

    let _e79 = (*x);
    i = floor(_e79);
    let _e81 = (*x);
    f = fract(_e81);
    let _e83 = f;
    let _e84 = f;
    let _e86 = f;
    f = ((_e83 * _e84) * (3f - (2f * _e86)));
    let _e90 = i;
    let _e91 = (*n);
    param = (_e90 - (floor((_e90 / _e91)) * _e91));
    let _e96 = sdHash((&param));
    let _e97 = i;
    let _e98 = (_e97 + 1f);
    let _e99 = (*n);
    param_1 = (_e98 - (floor((_e98 / _e99)) * _e99));
    let _e104 = sdHash((&param_1));
    let _e105 = f;
    return mix(_e96, _e104, _e105);
}

fn sdFront(th: ptr<function, f32>, R: ptr<function, f32>) -> f32 {
    var param_2: f32;
    var param_3: f32;
    var param_4: f32;
    var param_5: f32;

    let _e79 = (*R);
    let _e81 = uniforms.crumple;
    let _e83 = (*th);
    param_2 = (_e83 * 7f);
    param_3 = 7f;
    let _e85 = sdNoise((&param_2), (&param_3));
    let _e86 = (*th);
    param_4 = (_e86 * 19f);
    param_5 = 19f;
    let _e88 = sdNoise((&param_4), (&param_5));
    return (_e79 * (1f + ((0.08f * _e81) * ((_e85 + (0.5f * _e88)) - 0.75f))));
}

fn sdAngle(q: ptr<function, vec2<f32>>) -> f32 {
    let _e75 = (*q)[1u];
    let _e77 = (*q)[0u];
    return ((atan2(_e75, (_e77 + 0.000000001f)) / 6.2831855f) + 0.5f);
}

fn sdHeight(q_1: ptr<function, vec2<f32>>, R0_: ptr<function, f32>, L: ptr<function, f32>) -> f32 {
    var r: f32;
    var th_1: f32;
    var param_6: vec2<f32>;
    var R_1: f32;
    var param_7: f32;
    var param_8: f32;
    var d: f32;
    var comp: f32;
    var T: f32;
    var wob: f32;
    var param_9: f32;
    var param_10: f32;
    var param_11: f32;
    var param_12: f32;
    var folds: f32;
    var param_13: f32;
    var param_14: f32;
    var lip: f32;

    let _e94 = (*q_1);
    r = length(_e94);
    let _e96 = (*q_1);
    param_6 = _e96;
    let _e97 = sdAngle((&param_6));
    th_1 = _e97;
    let _e98 = th_1;
    param_7 = _e98;
    let _e99 = (*R0_);
    param_8 = _e99;
    let _e100 = sdFront((&param_7), (&param_8));
    R_1 = _e100;
    let _e101 = r;
    let _e102 = R_1;
    d = max((_e101 - _e102), 0f);
    let _e105 = R_1;
    let _e106 = (*L);
    let _e108 = d;
    let _e110 = (*L);
    comp = ((_e105 / _e106) * exp((-(_e108) / _e110)));
    let _e114 = comp;
    let _e115 = comp;
    T = (_e114 / (1f + _e115));
    let _e118 = th_1;
    param_9 = (_e118 * 13f);
    param_10 = 13f;
    let _e120 = sdNoise((&param_9), (&param_10));
    let _e122 = th_1;
    param_11 = (_e122 * 37f);
    param_12 = 37f;
    let _e124 = sdNoise((&param_11), (&param_12));
    wob = ((9f * _e120) + (7f * _e124));
    let _e127 = d;
    let _e129 = wob;
    let _e132 = th_1;
    let _e134 = d;
    param_13 = ((_e132 * 53f) + (_e134 * 40f));
    param_14 = 53f;
    let _e137 = sdNoise((&param_13), (&param_14));
    let _e139 = R_1;
    folds = ((sin(((_e127 * 110f) + _e129)) * _e137) * smoothstep(0.05f, 0.3f, _e139));
    let _e142 = d;
    lip = (1f - exp((-(_e142) / 0.004f)));
    let _e147 = T;
    let _e149 = lip;
    let _e152 = uniforms.crumple;
    let _e154 = T;
    let _e156 = folds;
    return (((0.008f * _e147) * _e149) * (1f + (((1.4f * _e152) * _e154) * _e156)));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var a: vec2<f32>;
    var q_2: vec2<f32>;
    var r_1: f32;
    var dir: vec2<f32>;
    var th_2: f32;
    var param_15: vec2<f32>;
    var rmax: f32;
    var t: f32;
    var e: f32;
    var L_1: f32;
    var R0_1: f32;
    var R_2: f32;
    var param_16: f32;
    var param_17: f32;
    var d_1: f32;
    var fall: f32;
    var s: f32;
    var comp_1: f32;
    var T_1: f32;
    var grad: vec2<f32>;
    var param_18: vec2<f32>;
    var param_19: f32;
    var param_20: f32;
    var param_21: vec2<f32>;
    var param_22: f32;
    var param_23: f32;
    var param_24: vec2<f32>;
    var param_25: f32;
    var param_26: f32;
    var param_27: vec2<f32>;
    var param_28: f32;
    var param_29: f32;
    var n_1: vec3<f32>;
    var diffuse: f32;
    var spec: f32;
    var suv: vec2<f32>;
    var skin: vec4<f32>;
    var param_30: vec2<f32>;
    var param_31: vec2<f32>;
    var behind: f32;
    var calm: f32;
    var k: f32;
    var env: f32;
    var wave: f32;
    var water: vec4<f32>;
    var param_32: vec2<f32>;
    var param_33: vec2<f32>;
    var shadow: f32;
    var m: f32;

    let _e124 = uniforms.ratio;
    a = vec2<f32>(_e124, 1f);
    let _e126 = (*uv_2);
    let _e128 = uniforms.center;
    let _e130 = a;
    q_2 = ((_e126 - _e128) * _e130);
    let _e132 = q_2;
    r_1 = length(_e132);
    let _e134 = q_2;
    let _e135 = r_1;
    dir = (_e134 / vec2(max(_e135, 0.00001f)));
    let _e139 = q_2;
    param_15 = _e139;
    let _e140 = sdAngle((&param_15));
    th_2 = _e140;
    let _e142 = uniforms.center;
    let _e144 = uniforms.center;
    let _e148 = a;
    rmax = length((max(_e142, (vec2(1f) - _e144)) * _e148));
    let _e152 = uniforms.progress;
    t = _e152;
    let _e153 = t;
    let _e154 = t;
    e = (_e153 * (1.4f - (0.4f * _e154)));
    let _e158 = e;
    L_1 = (0.02f + (0.05f * _e158));
    let _e161 = e;
    let _e162 = rmax;
    let _e166 = uniforms.crumple;
    R0_1 = ((_e161 * (_e162 + 0.02f)) / (1f - (0.06f * _e166)));
    let _e170 = th_2;
    param_16 = _e170;
    let _e171 = R0_1;
    param_17 = _e171;
    let _e172 = sdFront((&param_16), (&param_17));
    R_2 = _e172;
    let _e173 = r_1;
    let _e174 = R_2;
    d_1 = max((_e173 - _e174), 0f);
    let _e177 = d_1;
    let _e179 = L_1;
    fall = exp((-(_e177) / _e179));
    let _e182 = r_1;
    let _e183 = R_2;
    let _e184 = fall;
    s = max((_e182 - (_e183 * _e184)), 0f);
    let _e188 = R_2;
    let _e189 = L_1;
    let _e191 = fall;
    comp_1 = ((_e188 / _e189) * _e191);
    let _e193 = comp_1;
    let _e194 = comp_1;
    T_1 = (_e193 / (1f + _e194));
    let _e197 = q_2;
    param_18 = (_e197 + vec2<f32>(0.0015f, 0f));
    let _e199 = R0_1;
    param_19 = _e199;
    let _e200 = L_1;
    param_20 = _e200;
    let _e201 = sdHeight((&param_18), (&param_19), (&param_20));
    let _e202 = q_2;
    param_21 = (_e202 - vec2<f32>(0.0015f, 0f));
    let _e204 = R0_1;
    param_22 = _e204;
    let _e205 = L_1;
    param_23 = _e205;
    let _e206 = sdHeight((&param_21), (&param_22), (&param_23));
    let _e208 = q_2;
    param_24 = (_e208 + vec2<f32>(0f, 0.0015f));
    let _e210 = R0_1;
    param_25 = _e210;
    let _e211 = L_1;
    param_26 = _e211;
    let _e212 = sdHeight((&param_24), (&param_25), (&param_26));
    let _e213 = q_2;
    param_27 = (_e213 - vec2<f32>(0f, 0.0015f));
    let _e215 = R0_1;
    param_28 = _e215;
    let _e216 = L_1;
    param_29 = _e216;
    let _e217 = sdHeight((&param_27), (&param_28), (&param_29));
    grad = (vec2<f32>((_e201 - _e206), (_e212 - _e217)) / vec2(0.003f));
    let _e222 = grad;
    let _e223 = -(_e222);
    n_1 = normalize(vec3<f32>(_e223.x, _e223.y, 1f));
    let _e228 = n_1;
    diffuse = max((1f + (0.9f * (dot(_e228, vec3<f32>(-0.45f, 0.55f, 0.7f)) - 0.7f))), 0f);
    let _e234 = n_1;
    spec = max((pow(max(dot(_e234, vec3<f32>(-0.244f, 0.299f, 0.923f)), 0f), 50f) - 0.018200573f), 0f);
    let _e241 = uniforms.center;
    let _e242 = dir;
    let _e243 = s;
    let _e245 = grad;
    let _e248 = a;
    suv = (_e241 + (((_e242 * _e243) - (_e245 * 0.004f)) / _e248));
    let _e251 = suv;
    param_30 = _e251;
    let _e252 = sdMirror((&param_30));
    param_31 = _e252;
    let _e253 = getFromColor((&param_31));
    skin = _e253;
    let _e254 = diffuse;
    let _e255 = T_1;
    let _e259 = skin;
    let _e261 = (_e259.xyz * (_e254 * (1f - (0.18f * _e255))));
    skin[0u] = _e261.x;
    skin[1u] = _e261.y;
    skin[2u] = _e261.z;
    let _e268 = spec;
    let _e270 = T_1;
    let _e273 = skin[3u];
    let _e275 = skin;
    let _e278 = (_e275.xyz + vec3((((0.6f * _e268) * _e270) * _e273)));
    skin[0u] = _e278.x;
    skin[1u] = _e278.y;
    skin[2u] = _e278.z;
    let _e285 = R_2;
    let _e286 = r_1;
    behind = max((_e285 - _e286), 0f);
    let _e289 = t;
    calm = (1f - _e289);
    let _e291 = behind;
    let _e293 = t;
    k = ((_e291 * 70f) - (_e293 * 38f));
    let _e296 = calm;
    let _e297 = calm;
    let _e299 = behind;
    env = ((_e296 * _e297) * exp((-(_e299) * 3f)));
    let _e304 = k;
    let _e307 = k;
    wave = ((0.009f * sin(_e304)) + (0.005f * sin(((_e307 * 0.43f) + 1.7f))));
    let _e313 = (*uv_2);
    let _e314 = dir;
    let _e315 = env;
    let _e317 = wave;
    let _e319 = a;
    param_32 = (_e313 - (((_e314 * _e315) * _e317) / _e319));
    let _e322 = sdMirror((&param_32));
    param_33 = _e322;
    let _e323 = getToColor((&param_33));
    water = _e323;
    let _e324 = env;
    let _e326 = k;
    let _e329 = dir;
    let _e333 = water;
    let _e335 = (_e333.xyz * (1f + (((0.25f * _e324) * cos(_e326)) * dot(_e329, vec2<f32>(-0.633f, 0.774f)))));
    water[0u] = _e335.x;
    water[1u] = _e335.y;
    water[2u] = _e335.z;
    let _e342 = T_1;
    let _e343 = behind;
    let _e348 = dir;
    shadow = ((_e342 * exp((-(_e343) / 0.03f))) * (0.5f + (0.5f * dot(_e348, vec2<f32>(-0.633f, 0.774f)))));
    let _e353 = calm;
    let _e355 = shadow;
    let _e358 = water;
    let _e360 = (_e358.xyz * (1f - ((0.45f * _e353) * _e355)));
    water[0u] = _e360.x;
    water[1u] = _e360.y;
    water[2u] = _e360.z;
    let _e367 = r_1;
    let _e368 = R_2;
    let _e371 = R_2;
    m = mix(1f, smoothstep(-0.002f, 0.002f, (_e367 - _e368)), smoothstep(0f, 0.008f, _e371));
    let _e374 = water;
    let _e375 = skin;
    let _e376 = m;
    return mix(_e374, _e375, vec4(_e376));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.center = vec2<f32>(params.center_x, params.center_y);
    uniforms.crumple = params.crumple;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
