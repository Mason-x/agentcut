// Adapted from gl-transitions@3.7.0 (Crumple)
struct Params {
    creases: f32,
    size: f32,
    direction_x: f32,
    direction_y: f32,
    paper: vec4<f32>,
    shadow: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    creases: i32,
    size: f32,
    direction: vec2<f32>,
    paper: vec4<f32>,
    shadow: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn getFromColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn hash2(p: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e83 = (*p);
    let _e85 = (*p);
    (*p) = vec2<f32>(dot(_e83, vec2<f32>(127.1f, 311.7f)), dot(_e85, vec2<f32>(269.5f, 183.3f)));
    let _e88 = (*p);
    return fract((sin(_e88) * 43758.547f));
}

fn fold(x: ptr<function, vec2<f32>>, seed: ptr<function, f32>, n: ptr<function, i32>, span: ptr<function, vec2<f32>>, len: ptr<function, f32>, c: ptr<function, f32>, px: ptr<function, f32>, weight: ptr<function, f32>, grad: ptr<function, vec2<f32>>, shift: ptr<function, vec2<f32>>, valley: ptr<function, f32>, ridge: ptr<function, f32>) {
    var tilt: f32;
    var i: i32;
    var fi: f32;
    var h: vec2<f32>;
    var param: vec2<f32>;
    var g: vec2<f32>;
    var param_1: vec2<f32>;
    var o: vec2<f32>;
    var nrm: vec2<f32>;
    var d: f32;
    var along: f32;
    var l: f32;
    var start: f32;
    var act: f32;
    var amp: f32;
    var side: f32;
    var line: f32;

    let _e111 = (*n);
    tilt = (2f / sqrt(f32(_e111)));
    i = 0i;
    loop {
        let _e115 = i;
        if (_e115 < 32i) {
            let _e117 = i;
            let _e118 = (*n);
            if (_e117 >= _e118) {
                break;
            }
            let _e120 = i;
            fi = f32(_e120);
            let _e122 = fi;
            let _e123 = (*seed);
            param = vec2<f32>(_e122, _e123);
            let _e125 = hash2((&param));
            h = _e125;
            let _e126 = fi;
            let _e127 = (*seed);
            param_1 = vec2<f32>(_e126, (_e127 + 11.8f));
            let _e130 = hash2((&param_1));
            g = _e130;
            let _e131 = h;
            let _e135 = (*span);
            o = (((_e131 - vec2(0.5f)) * 2f) * _e135);
            let _e138 = g[0u];
            let _e142 = g[0u];
            nrm = vec2<f32>(cos((6.2831855f * _e138)), sin((6.2831855f * _e142)));
            let _e146 = (*x);
            let _e147 = o;
            let _e149 = nrm;
            d = dot((_e146 - _e147), _e149);
            let _e151 = (*x);
            let _e152 = o;
            let _e155 = nrm[1u];
            let _e158 = nrm[0u];
            along = dot((_e151 - _e152), vec2<f32>(-(_e155), _e158));
            let _e161 = (*len);
            let _e163 = g[1u];
            l = (_e161 * (0.5f + _e163));
            let _e166 = fi;
            let _e168 = (*n);
            start = ((0.4f * _e166) / f32(_e168));
            let _e171 = (*weight);
            let _e172 = start;
            let _e173 = start;
            let _e175 = (*c);
            let _e178 = l;
            let _e180 = l;
            let _e181 = along;
            act = ((_e171 * smoothstep(_e172, (_e173 + 0.3f), _e175)) * (1f - smoothstep((0.5f * _e178), _e180, abs(_e181))));
            let _e187 = h[0u];
            let _e191 = h[1u];
            amp = (select(-1f, 1f, (_e187 > 0.5f)) * (0.5f + (0.5f * _e191)));
            let _e195 = d;
            let _e196 = d;
            let _e198 = (*px);
            side = (_e195 / (abs(_e196) + _e198));
            let _e201 = act;
            let _e202 = amp;
            let _e204 = side;
            let _e206 = nrm;
            let _e208 = tilt;
            let _e210 = (*grad);
            (*grad) = (_e210 + ((_e206 * ((_e201 * _e202) * _e204)) * _e208));
            let _e212 = act;
            let _e214 = side;
            let _e216 = nrm;
            let _e218 = (*shift);
            (*shift) = (_e218 + (_e216 * ((_e212 * 0.03f) * _e214)));
            let _e220 = (*px);
            let _e222 = d;
            line = (1f - smoothstep(0f, (2f * _e220), abs(_e222)));
            let _e226 = amp;
            if (_e226 < 0f) {
                let _e228 = act;
                let _e229 = line;
                let _e231 = (*valley);
                (*valley) = (_e231 + (_e228 * _e229));
            } else {
                let _e233 = act;
                let _e234 = line;
                let _e236 = amp;
                let _e238 = (*ridge);
                (*ridge) = (_e238 + ((_e233 * _e234) * _e236));
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e240 = i;
            i = (_e240 + 1i);
        }
    }
    return;
}

fn gl_frame(a: ptr<function, vec2<f32>>) -> f32 {
    let _e84 = uniforms.ratio;
    let _e87 = (*a)[0u];
    let _e92 = (*a)[1u];
    return min(((0.5f * _e84) / max(abs(_e87), 0.0001f)), (0.5f / max(abs(_e92), 0.0001f)));
}

fn outline(a_1: ptr<function, vec2<f32>>, c_1: ptr<function, f32>, k: ptr<function, f32>, radius: ptr<function, f32>) -> f32 {
    var rect: f32;
    var param_2: vec2<f32>;
    var th: f32;
    var buckle: f32;
    var i_1: f32;
    var a0_: f32;
    var a1_: f32;
    var v0_: vec2<f32>;
    var param_3: vec2<f32>;
    var v1_: vec2<f32>;
    var param_4: vec2<f32>;
    var e: vec2<f32>;
    var ball: f32;

    let _e99 = (*a_1);
    param_2 = _e99;
    let _e100 = gl_frame((&param_2));
    rect = _e100;
    let _e102 = (*a_1)[1u];
    let _e104 = (*a_1)[0u];
    th = atan2(_e102, _e104);
    let _e106 = th;
    let _e113 = th;
    let _e120 = th;
    buckle = (((0.03f + (0.05f * abs(sin(((4f * _e106) + 0.7f))))) + (0.03f * abs(sin(((9f * _e113) + 2f))))) + (0.015f * abs(sin(((23f * _e120) + 1.3f)))));
    let _e127 = th;
    i_1 = floor((((_e127 / 6.2831855f) + 0.5f) * 9f));
    let _e132 = i_1;
    a0_ = ((((_e132 * 2f) * 3.1415927f) / 9f) - 3.1415927f);
    let _e137 = a0_;
    a1_ = (_e137 + 0.6981317f);
    let _e139 = a0_;
    let _e141 = a0_;
    let _e144 = i_1;
    param_3 = vec2<f32>((_e144 - (floor((_e144 / 9f)) * 9f)), 3f);
    let _e150 = hash2((&param_3));
    v0_ = (vec2<f32>(cos(_e139), sin(_e141)) * (0.78f + (0.27f * _e150.x)));
    let _e155 = a1_;
    let _e157 = a1_;
    let _e160 = i_1;
    let _e161 = (_e160 + 1f);
    param_4 = vec2<f32>((_e161 - (floor((_e161 / 9f)) * 9f)), 3f);
    let _e167 = hash2((&param_4));
    v1_ = (vec2<f32>(cos(_e155), sin(_e157)) * (0.78f + (0.27f * _e167.x)));
    let _e172 = v1_;
    let _e173 = v0_;
    e = (_e172 - _e173);
    let _e175 = (*radius);
    let _e177 = v0_[0u];
    let _e179 = e[1u];
    let _e182 = v0_[1u];
    let _e184 = e[0u];
    let _e189 = (*a_1)[0u];
    let _e191 = e[1u];
    let _e194 = (*a_1)[1u];
    let _e196 = e[0u];
    ball = ((_e175 * ((_e177 * _e179) - (_e182 * _e184))) / ((_e189 * _e191) - (_e194 * _e196)));
    let _e200 = rect;
    let _e201 = (*c_1);
    let _e204 = (*c_1);
    let _e205 = buckle;
    let _e209 = ball;
    let _e210 = (*k);
    return mix(((_e200 * mix(1f, 0.75f, _e201)) * (1f - (_e204 * _e205))), _e209, _e210);
}

fn rot(a_2: ptr<function, f32>) -> mat2x2<f32> {
    var s: f32;
    var c_2: f32;

    let _e85 = (*a_2);
    s = sin(_e85);
    let _e87 = (*a_2);
    c_2 = cos(_e87);
    let _e89 = c_2;
    let _e90 = s;
    let _e92 = s;
    let _e93 = c_2;
    return mat2x2<f32>(vec2<f32>(_e89, -(_e90)), vec2<f32>(_e92, _e93));
}

fn getToColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var b: vec4<f32>;
    var param_5: vec2<f32>;
    var c_3: f32;
    var k_1: f32;
    var t: f32;
    var dir: vec2<f32>;
    var local: vec2<f32>;
    var radius_1: f32;
    var reach: f32;
    var bend: f32;
    var center: vec2<f32>;
    var angle: f32;
    var lift: f32;
    var p_1: vec2<f32>;
    var sp: vec2<f32>;
    var param_6: f32;
    var sl: f32;
    var sd: f32;
    var local_1: vec2<f32>;
    var param_7: vec2<f32>;
    var param_8: f32;
    var param_9: f32;
    var param_10: f32;
    var blur: f32;
    var col: vec4<f32>;
    var q: vec2<f32>;
    var param_11: f32;
    var l_1: f32;
    var dq: vec2<f32>;
    var local_2: vec2<f32>;
    var edge: f32;
    var param_12: vec2<f32>;
    var param_13: f32;
    var param_14: f32;
    var param_15: f32;
    var aa: f32;
    var inside: f32;
    var r: f32;
    var rect_1: f32;
    var param_16: vec2<f32>;
    var s_1: vec2<f32>;
    var count: i32;
    var local_3: i32;
    var grad_1: vec2<f32>;
    var shift_1: vec2<f32>;
    var valley_1: f32;
    var ridge_1: f32;
    var param_17: vec2<f32>;
    var param_18: f32;
    var param_19: i32;
    var param_20: vec2<f32>;
    var param_21: f32;
    var param_22: f32;
    var param_23: f32;
    var param_24: f32;
    var param_25: vec2<f32>;
    var param_26: vec2<f32>;
    var param_27: f32;
    var param_28: f32;
    var g2_: vec2<f32>;
    var s2_: vec2<f32>;
    var v2_: f32;
    var r2_: f32;
    var param_29: vec2<f32>;
    var param_30: f32;
    var param_31: i32;
    var param_32: vec2<f32>;
    var param_33: f32;
    var param_34: f32;
    var param_35: f32;
    var param_36: f32;
    var param_37: vec2<f32>;
    var param_38: vec2<f32>;
    var param_39: f32;
    var param_40: f32;
    var piece: vec2<f32>;
    var rr: f32;
    var sphere: vec3<f32>;
    var n_1: vec3<f32>;
    var param_41: f32;
    var light: vec3<f32>;
    var diffuse: f32;
    var hv: vec3<f32>;
    var spec: f32;
    var level: f32;
    var relief: f32;
    var shade: f32;
    var f: vec2<f32>;
    var img: vec4<f32>;
    var param_42: vec2<f32>;
    var ball_1: vec4<f32>;
    var m: f32;
    var o_1: vec4<f32>;
    var local_4: vec4<f32>;

    let _e177 = (*uv_2);
    param_5 = _e177;
    let _e178 = getToColor((&param_5));
    b = _e178;
    let _e180 = uniforms.progress;
    c_3 = smoothstep(0f, 0.6f, _e180);
    let _e183 = uniforms.progress;
    k_1 = smoothstep(0.1f, 0.62f, _e183);
    let _e186 = uniforms.progress;
    t = smoothstep(0.58f, 1f, _e186);
    let _e188 = t;
    let _e189 = t;
    t = (_e189 * _e188);
    let _e192 = uniforms.direction;
    if (length(_e192) > 0f) {
        let _e196 = uniforms.direction;
        local = normalize(_e196);
    } else {
        local = vec2<f32>(1f, 0f);
    }
    let _e198 = local;
    dir = _e198;
    let _e200 = uniforms.size;
    let _e202 = t;
    radius_1 = (max(_e200, 0.01f) * mix(1f, 0.6f, _e202));
    let _e206 = dir[0u];
    let _e209 = uniforms.ratio;
    let _e212 = dir[1u];
    let _e216 = radius_1;
    reach = (((0.5f * ((abs(_e206) * _e209) + abs(_e212))) + (1.2f * _e216)) + 0.3f);
    let _e221 = dir[0u];
    bend = select(1f, -1f, (_e221 < 0f));
    let _e224 = dir;
    let _e225 = reach;
    let _e227 = t;
    let _e230 = dir[1u];
    let _e233 = dir[0u];
    let _e236 = bend;
    let _e238 = t;
    center = (((_e224 * _e225) * _e227) + (((vec2<f32>(-(_e230), _e233) * 0.15f) * _e236) * sin((3.1415927f * _e238))));
    let _e243 = c_3;
    let _e245 = bend;
    let _e247 = t;
    angle = ((0.6f * _e243) - ((5f * _e245) * _e247));
    let _e250 = c_3;
    let _e252 = t;
    lift = ((0.012f * _e250) + (0.06f * _e252));
    let _e255 = (*uv_2);
    let _e259 = uniforms.ratio;
    p_1 = ((_e255 - vec2(0.5f)) * vec2<f32>(_e259, 1f));
    let _e262 = angle;
    param_6 = _e262;
    let _e263 = rot((&param_6));
    let _e264 = p_1;
    let _e265 = center;
    let _e267 = lift;
    sp = (_e263 * ((_e264 - _e265) - (vec2<f32>(0.6f, -1f) * _e267)));
    let _e271 = sp;
    sl = length(_e271);
    let _e273 = sl;
    let _e274 = sl;
    if (_e274 > 0.00001f) {
        let _e276 = sp;
        let _e277 = sl;
        local_1 = (_e276 / vec2(_e277));
    } else {
        local_1 = vec2<f32>(1f, 0f);
    }
    let _e280 = local_1;
    param_7 = _e280;
    let _e281 = c_3;
    param_8 = _e281;
    let _e282 = k_1;
    param_9 = _e282;
    let _e283 = radius_1;
    param_10 = _e283;
    let _e284 = outline((&param_7), (&param_8), (&param_9), (&param_10));
    sd = (_e273 - _e284);
    let _e286 = lift;
    blur = (0.005f + (1.2f * _e286));
    let _e289 = b;
    let _e292 = uniforms.shadow;
    let _e296 = uniforms.shadow[3u];
    let _e297 = c_3;
    let _e299 = blur;
    let _e301 = blur;
    let _e302 = sd;
    let _e307 = mix(_e289.xyz, _e292.xyz, vec3(((_e296 * _e297) * (1f - smoothstep(-(_e299), _e301, _e302)))));
    let _e309 = b[3u];
    col = vec4<f32>(_e307.x, _e307.y, _e307.z, _e309);
    let _e314 = angle;
    param_11 = _e314;
    let _e315 = rot((&param_11));
    let _e316 = p_1;
    let _e317 = center;
    q = (_e315 * (_e316 - _e317));
    let _e320 = q;
    l_1 = length(_e320);
    let _e322 = l_1;
    if (_e322 > 0.00001f) {
        let _e324 = q;
        let _e325 = l_1;
        local_2 = (_e324 / vec2(_e325));
    } else {
        local_2 = vec2<f32>(1f, 0f);
    }
    let _e328 = local_2;
    dq = _e328;
    let _e329 = dq;
    param_12 = _e329;
    let _e330 = c_3;
    param_13 = _e330;
    let _e331 = k_1;
    param_14 = _e331;
    let _e332 = radius_1;
    param_15 = _e332;
    let _e333 = outline((&param_12), (&param_13), (&param_14), (&param_15));
    edge = _e333;
    let _e335 = uniforms.progress;
    aa = ((0.003f * smoothstep(0f, 0.1f, _e335)) + 0.00001f);
    let _e339 = aa;
    let _e341 = aa;
    let _e342 = l_1;
    let _e343 = edge;
    inside = (1f - smoothstep(-(_e339), _e341, (_e342 - _e343)));
    let _e347 = inside;
    if (_e347 <= 0f) {
        let _e349 = col;
        return _e349;
    }
    let _e350 = l_1;
    let _e351 = edge;
    r = (_e350 / _e351);
    let _e353 = dq;
    param_16 = _e353;
    let _e354 = gl_frame((&param_16));
    rect_1 = _e354;
    let _e355 = dq;
    let _e356 = rect_1;
    let _e358 = r;
    let _e359 = r;
    let _e360 = r;
    let _e364 = k_1;
    s_1 = ((_e355 * _e356) * mix(_e358, (_e359 * (0.6f + (0.4f * _e360))), _e364));
    let _e368 = uniforms.creases;
    if (_e368 < 1i) {
        local_3 = 1i;
    } else {
        let _e371 = uniforms.creases;
        local_3 = _e371;
    }
    let _e372 = local_3;
    count = _e372;
    grad_1 = vec2<f32>(0f, 0f);
    shift_1 = vec2<f32>(0f, 0f);
    valley_1 = 0f;
    ridge_1 = 0f;
    let _e374 = uniforms.ratio;
    let _e377 = rect_1;
    let _e379 = edge;
    let _e381 = k_1;
    let _e384 = s_1;
    param_17 = _e384;
    param_18 = 7.3f;
    let _e385 = count;
    param_19 = _e385;
    param_20 = (vec2<f32>(_e374, 1f) * 0.45f);
    param_21 = 0.6f;
    let _e386 = c_3;
    param_22 = _e386;
    param_23 = ((0.003f * _e377) / _e379);
    param_24 = (1f - (0.8f * _e381));
    let _e387 = grad_1;
    param_25 = _e387;
    let _e388 = shift_1;
    param_26 = _e388;
    let _e389 = valley_1;
    param_27 = _e389;
    let _e390 = ridge_1;
    param_28 = _e390;
    fold((&param_17), (&param_18), (&param_19), (&param_20), (&param_21), (&param_22), (&param_23), (&param_24), (&param_25), (&param_26), (&param_27), (&param_28));
    let _e391 = param_25;
    grad_1 = _e391;
    let _e392 = param_26;
    shift_1 = _e392;
    let _e393 = param_27;
    valley_1 = _e393;
    let _e394 = param_28;
    ridge_1 = _e394;
    g2_ = vec2<f32>(0f, 0f);
    s2_ = vec2<f32>(0f, 0f);
    v2_ = 0f;
    r2_ = 0f;
    let _e395 = q;
    let _e396 = radius_1;
    let _e399 = radius_1;
    param_29 = (_e395 / vec2(_e396));
    param_30 = 2.9f;
    let _e401 = count;
    param_31 = _e401;
    param_32 = vec2<f32>(0.7f, 0.7f);
    param_33 = 8f;
    let _e402 = k_1;
    param_34 = _e402;
    param_35 = (0.003f / _e399);
    let _e403 = k_1;
    param_36 = _e403;
    let _e404 = g2_;
    param_37 = _e404;
    let _e405 = s2_;
    param_38 = _e405;
    let _e406 = v2_;
    param_39 = _e406;
    let _e407 = r2_;
    param_40 = _e407;
    fold((&param_29), (&param_30), (&param_31), (&param_32), (&param_33), (&param_34), (&param_35), (&param_36), (&param_37), (&param_38), (&param_39), (&param_40));
    let _e408 = param_37;
    g2_ = _e408;
    let _e409 = param_38;
    s2_ = _e409;
    let _e410 = param_39;
    v2_ = _e410;
    let _e411 = param_40;
    r2_ = _e411;
    let _e412 = g2_;
    let _e414 = grad_1;
    grad_1 = (_e414 + (_e412 * 0.8f));
    let _e416 = s_1;
    let _e417 = shift_1;
    let _e419 = s2_;
    piece = ((_e416 + _e417) + (_e419 * 3f));
    let _e422 = l_1;
    let _e423 = radius_1;
    rr = clamp((_e422 / (_e423 * 1.1f)), 0f, 1f);
    let _e427 = q;
    let _e428 = radius_1;
    let _e432 = k_1;
    let _e434 = (((_e427 / vec2((_e428 * 1.1f))) * _e432) * 0.8f);
    let _e435 = rr;
    let _e437 = rr;
    let _e439 = k_1;
    sphere = vec3<f32>(_e434.x, _e434.y, sqrt((1f - (((0.64f * _e435) * _e437) * _e439))));
    let _e446 = sphere;
    let _e447 = grad_1;
    n_1 = normalize((_e446 + vec3<f32>(_e447.x, _e447.y, 0f)));
    let _e453 = angle;
    param_41 = -(_e453);
    let _e455 = rot((&param_41));
    let _e456 = n_1;
    let _e458 = (_e455 * _e456.xy);
    n_1[0u] = _e458.x;
    n_1[1u] = _e458.y;
    light = vec3<f32>(-0.4472136f, 0.5366563f, 0.7155418f);
    let _e463 = n_1;
    let _e464 = light;
    diffuse = max(dot(_e463, _e464), 0f);
    let _e467 = light;
    hv = normalize((_e467 + vec3<f32>(0f, 0f, 1f)));
    let _e470 = n_1;
    let _e471 = hv;
    let _e476 = hv[2u];
    spec = max((pow(max(dot(_e470, _e471), 0f), 20f) - pow(_e476, 20f)), 0f);
    let _e481 = light[2u];
    level = _e481;
    let _e482 = c_3;
    relief = min((2f * _e482), 1f);
    let _e485 = relief;
    let _e486 = diffuse;
    let _e488 = level;
    let _e494 = spec;
    let _e496 = relief;
    shade = ((1f + (_e485 * (((0.12f + _e486) / (0.12f + _e488)) - 1f))) + ((0.7f * _e494) * _e496));
    let _e499 = relief;
    let _e501 = valley_1;
    let _e504 = shade;
    shade = (_e504 - ((0.2f * _e499) * min(_e501, 1f)));
    let _e506 = k_1;
    let _e508 = r;
    let _e512 = shade;
    shade = (_e512 * (1f - ((0.3f * _e506) * smoothstep(0.6f, 1f, _e508))));
    let _e514 = piece;
    let _e516 = uniforms.ratio;
    f = ((_e514 / vec2<f32>(_e516, 1f)) + vec2(0.5f));
    let _e521 = f;
    let _e522 = vec2(2f);
    param_42 = (vec2(1f) - abs((vec2(1f) - (_e521 - (floor((_e521 / _e522)) * _e522)))));
    let _e532 = getFromColor((&param_42));
    img = _e532;
    let _e533 = img;
    let _e536 = uniforms.paper;
    let _e538 = ridge_1;
    let _e543 = uniforms.paper[3u];
    let _e545 = c_3;
    let _e548 = mix(_e533.xyz, _e536.xyz, vec3((((0.6f * min(_e538, 1f)) * _e543) * _e545)));
    img[0u] = _e548.x;
    img[1u] = _e548.y;
    img[2u] = _e548.z;
    let _e555 = img;
    let _e557 = shade;
    let _e558 = (_e555.xyz * _e557);
    let _e560 = img[3u];
    ball_1 = vec4<f32>(_e558.x, _e558.y, _e558.z, _e560);
    let _e565 = inside;
    let _e567 = ball_1[3u];
    m = (_e565 * _e567);
    let _e569 = col;
    let _e572 = col[3u];
    let _e574 = ball_1;
    let _e576 = m;
    let _e578 = mix((_e569.xyz * _e572), _e574.xyz, vec3(_e576));
    let _e580 = col[3u];
    let _e581 = m;
    o_1 = vec4<f32>(_e578.x, _e578.y, _e578.z, mix(_e580, 1f, _e581));
    let _e588 = o_1[3u];
    if (_e588 > 0f) {
        let _e590 = o_1;
        let _e593 = o_1[3u];
        let _e595 = (_e590.xyz / vec3(_e593));
        let _e597 = o_1[3u];
        local_4 = vec4<f32>(_e595.x, _e595.y, _e595.z, _e597);
    } else {
        local_4 = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e602 = local_4;
    return _e602;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.creases = i32(round(params.creases));
    uniforms.size = params.size;
    uniforms.direction = vec2<f32>(params.direction_x, params.direction_y);
    uniforms.paper = params.paper;
    uniforms.shadow = params.shadow;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
