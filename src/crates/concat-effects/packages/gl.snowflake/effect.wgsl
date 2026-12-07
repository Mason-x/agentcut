// Adapted from gl-transitions@3.7.0 (Snowflake)
struct Params {
    size: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    size: f32,
}

var<private> uniforms: GlUniforms;


fn armAngle(v: ptr<function, vec2<f32>>) -> f32 {
    let _e85 = (*v)[0u];
    let _e87 = (*v)[1u];
    let _e90 = (atan2(_e85, (_e87 + 0.000001f)) + 0.5235988f);
    return ((_e90 - (floor((_e90 / 1.0471976f)) * 1.0471976f)) - 0.5235988f);
}

fn aa(d: ptr<function, f32>) -> f32 {
    let _e84 = (*d);
    return clamp(((_e84 * 400f) + 1f), 0f, 1f);
}

fn cutSweep(v_1: ptr<function, vec2<f32>>, t: ptr<function, f32>) -> f32 {
    let _e86 = (*v_1)[0u];
    let _e88 = (*v_1)[1u];
    let _e95 = (*t);
    return step(fract((((atan2(_e86, (_e88 + 0.000001f)) * 0.5f) / 3.1415927f) + 1f)), _e95);
}

fn getFromColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn frameDist(S: ptr<function, vec2<f32>>) -> f32 {
    var d_1: vec2<f32>;

    let _e85 = (*S);
    let _e87 = uniforms.ratio;
    let _e89 = (*S);
    d_1 = min(_e85, (vec2<f32>(_e87, 1f) - _e89));
    let _e93 = d_1[0u];
    let _e95 = d_1[1u];
    return min(_e93, _e95);
}

fn rot(a: ptr<function, f32>) -> mat2x2<f32> {
    var c: f32;
    var s: f32;

    let _e86 = (*a);
    c = cos(_e86);
    let _e88 = (*a);
    s = sin(_e88);
    let _e90 = c;
    let _e91 = s;
    let _e93 = s;
    let _e94 = c;
    return mat2x2<f32>(vec2<f32>(_e90, -(_e91)), vec2<f32>(_e93, _e94));
}

fn sheet(Q: ptr<function, vec2<f32>>, t_1: ptr<function, f32>) -> vec2<f32> {
    var param: f32;

    let _e86 = (*t_1);
    param = (0.15f * _e86);
    let _e88 = rot((&param));
    let _e89 = (*Q);
    let _e90 = (*t_1);
    return ((_e88 * (_e89 + vec2<f32>(0f, ((2.6f * _e90) - 1f)))) + vec2<f32>(0f, 1f));
}

fn fold6(v_2: ptr<function, vec2<f32>>) -> vec2<f32> {
    var a_1: f32;
    var param_1: vec2<f32>;

    let _e86 = (*v_2);
    param_1 = _e86;
    let _e87 = armAngle((&param_1));
    a_1 = abs(_e87);
    let _e89 = (*v_2);
    let _e91 = a_1;
    let _e93 = a_1;
    return (vec2<f32>(cos(_e91), sin(_e93)) * length(_e89));
}

fn holes(v_3: ptr<function, vec2<f32>>) -> f32 {
    var q: vec2<f32>;
    var param_2: vec2<f32>;
    var h: f32;

    let _e87 = (*v_3);
    param_2 = _e87;
    let _e88 = fold6((&param_2));
    q = _e88;
    let _e89 = q;
    let _e93 = q;
    h = min((length((_e89 - vec2<f32>(0.24f, 0f))) - 0.05f), (length((_e93 - vec2<f32>(0.24f, 0.14f))) - 0.035f));
    let _e98 = h;
    let _e99 = q;
    return min(_e98, (length(_e99) - 0.07f));
}

fn segment(p: ptr<function, vec2<f32>>, a_2: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>) -> f32 {
    var pa: vec2<f32>;
    var ba: vec2<f32>;

    let _e88 = (*p);
    let _e89 = (*a_2);
    pa = (_e88 - _e89);
    let _e91 = (*b);
    let _e92 = (*a_2);
    ba = (_e91 - _e92);
    let _e94 = pa;
    let _e95 = ba;
    let _e96 = pa;
    let _e97 = ba;
    let _e99 = ba;
    let _e100 = ba;
    return length((_e94 - (_e95 * clamp((dot(_e96, _e97) / dot(_e99, _e100)), 0f, 1f))));
}

fn flakeShape(v_4: ptr<function, vec2<f32>>) -> f32 {
    var q_1: vec2<f32>;
    var param_3: vec2<f32>;
    var d_2: f32;
    var param_4: vec2<f32>;
    var param_5: vec2<f32>;
    var param_6: vec2<f32>;
    var param_7: vec2<f32>;
    var param_8: vec2<f32>;
    var param_9: vec2<f32>;

    let _e93 = (*v_4);
    param_3 = _e93;
    let _e94 = fold6((&param_3));
    q_1 = _e94;
    let _e95 = q_1;
    d_2 = (length(_e95) - 0.38f);
    let _e98 = d_2;
    let _e100 = q_1[1u];
    let _e104 = q_1[0u];
    let _e108 = q_1[0u];
    d_2 = min(_e98, max(((abs(_e100) - 0.12f) + (0.05f * _e104)), (_e108 - 0.9f)));
    let _e112 = d_2;
    let _e113 = q_1;
    param_4 = _e113;
    param_5 = vec2<f32>(0.46f, 0f);
    param_6 = vec2<f32>(0.61f, 0.25f);
    let _e114 = segment((&param_4), (&param_5), (&param_6));
    d_2 = min(_e112, (_e114 - 0.072f));
    let _e117 = d_2;
    let _e118 = q_1;
    param_7 = _e118;
    param_8 = vec2<f32>(0.7f, 0f);
    param_9 = vec2<f32>(0.79f, 0.15f);
    let _e119 = segment((&param_7), (&param_8), (&param_9));
    d_2 = min(_e117, (_e119 - 0.058f));
    let _e122 = d_2;
    let _e123 = q_1;
    d_2 = min(_e122, (length((_e123 - vec2<f32>(0.9f, 0f))) - 0.095f));
    let _e128 = d_2;
    return _e128;
}

fn flake(S_1: ptr<function, vec2<f32>>, c_1: ptr<function, vec2<f32>>, sc: ptr<function, f32>) -> f32 {
    var tab: f32;
    var param_10: vec2<f32>;

    let _e89 = (*S_1)[0u];
    let _e91 = (*c_1)[0u];
    let _e94 = (*sc);
    let _e98 = (*c_1)[1u];
    let _e99 = (*sc);
    let _e103 = (*S_1)[1u];
    let _e106 = (*S_1)[1u];
    tab = max((abs((_e89 - _e91)) - (0.02f * _e94)), max(((_e98 + (0.9f * _e99)) - _e103), (_e106 - 1f)));
    let _e110 = (*S_1);
    let _e111 = (*c_1);
    let _e113 = (*sc);
    param_10 = ((_e110 - _e111) / vec2(_e113));
    let _e116 = flakeShape((&param_10));
    let _e117 = (*sc);
    let _e119 = tab;
    return min((_e116 * _e117), _e119);
}

fn hang(Q_1: ptr<function, vec2<f32>>, tab_1: ptr<function, vec2<f32>>, ang: ptr<function, f32>, squeeze: ptr<function, f32>) -> vec2<f32> {
    var d_3: vec2<f32>;
    var param_11: f32;

    let _e89 = (*ang);
    param_11 = _e89;
    let _e90 = rot((&param_11));
    let _e91 = (*Q_1);
    let _e92 = (*tab_1);
    d_3 = (_e90 * (_e91 - _e92));
    let _e95 = (*tab_1);
    let _e97 = d_3[0u];
    let _e98 = (*squeeze);
    let _e101 = d_3[1u];
    return (_e95 + vec2<f32>((_e97 / _e98), _e101));
}

fn getToColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn drop(t_2: ptr<function, f32>) -> f32 {
    let _e84 = (*t_2);
    (*t_2) = clamp(_e84, 0f, 1f);
    let _e86 = (*t_2);
    let _e87 = (*t_2);
    return (_e86 * _e87);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p_1: f32;
    var R: f32;
    var Q_2: vec2<f32>;
    var sc_1: f32;
    var c_2: vec2<f32>;
    var tab_2: vec2<f32>;
    var cutT: f32;
    var cutA: f32;
    var wasteT: f32;
    var param_12: f32;
    var holeT: f32;
    var param_13: f32;
    var s_1: f32;
    var fall: f32;
    var param_14: f32;
    var ang_1: f32;
    var turn: f32;
    var squeeze_1: f32;
    var lift: f32;
    var drop2_: vec2<f32>;
    var col: vec4<f32>;
    var param_15: vec2<f32>;
    var Ssh: vec2<f32>;
    var param_16: vec2<f32>;
    var param_17: vec2<f32>;
    var param_18: f32;
    var param_19: f32;
    var fsh: f32;
    var param_20: vec2<f32>;
    var param_21: vec2<f32>;
    var param_22: f32;
    var param_23: vec2<f32>;
    var W: vec2<f32>;
    var param_24: vec2<f32>;
    var param_25: f32;
    var Wsh: vec2<f32>;
    var param_26: vec2<f32>;
    var param_27: f32;
    var param_28: vec2<f32>;
    var param_29: vec2<f32>;
    var param_30: vec2<f32>;
    var param_31: f32;
    var f: f32;
    var param_32: vec2<f32>;
    var param_33: vec2<f32>;
    var param_34: f32;
    var a_3: vec4<f32>;
    var param_35: vec2<f32>;
    var param_36: vec2<f32>;
    var param_37: f32;
    var param_38: f32;
    var param_39: vec2<f32>;
    var param_40: f32;
    var H: vec2<f32>;
    var h_1: f32;
    var param_41: vec2<f32>;
    var param_42: vec2<f32>;
    var param_43: f32;
    var S_2: vec2<f32>;
    var param_44: vec2<f32>;
    var param_45: vec2<f32>;
    var param_46: f32;
    var param_47: f32;
    var v_5: vec2<f32>;
    var param_48: vec2<f32>;
    var param_49: vec2<f32>;
    var param_50: f32;
    var param_51: vec2<f32>;
    var edge: f32;
    var param_52: vec2<f32>;
    var aA: f32;
    var param_53: vec2<f32>;
    var crease: f32;
    var param_54: vec2<f32>;
    var param_55: f32;
    var param_56: f32;
    var param_57: f32;
    var param_58: vec2<f32>;
    var param_59: f32;

    let _e164 = uniforms.progress;
    p_1 = _e164;
    let _e166 = uniforms.ratio;
    R = _e166;
    let _e168 = (*uv_2)[0u];
    let _e169 = R;
    let _e172 = (*uv_2)[1u];
    Q_2 = vec2<f32>((_e168 * _e169), _e172);
    let _e175 = uniforms.size;
    let _e176 = R;
    sc_1 = (_e175 * min(1f, (_e176 * 1.1f)));
    let _e180 = R;
    let _e182 = sc_1;
    c_2 = vec2<f32>((0.5f * _e180), (0.97f - (0.9f * _e182)));
    let _e187 = c_2[0u];
    tab_2 = vec2<f32>(_e187, 1f);
    let _e189 = p_1;
    cutT = ((1.2f * smoothstep(0f, 0.13f, _e189)) - 0.1f);
    let _e193 = p_1;
    let _e195 = p_1;
    cutA = (smoothstep(0f, 0.05f, _e193) * (1f - smoothstep(0.75f, 0.95f, _e195)));
    let _e199 = p_1;
    param_12 = ((_e199 - 0.13f) / 0.34f);
    let _e202 = drop((&param_12));
    wasteT = _e202;
    let _e203 = p_1;
    param_13 = ((_e203 - 0.26f) / 0.3f);
    let _e206 = drop((&param_13));
    holeT = _e206;
    let _e207 = p_1;
    s_1 = clamp(((_e207 - 0.36f) / 0.64f), 0f, 1f);
    let _e211 = p_1;
    param_14 = ((_e211 - 0.7f) / 0.3f);
    let _e214 = drop((&param_14));
    fall = _e214;
    let _e215 = s_1;
    let _e219 = s_1;
    let _e223 = s_1;
    let _e226 = fall;
    ang_1 = ((((0.3f * sin((_e215 * 10f))) * exp((-3.5f * _e219))) * smoothstep(0f, 0.12f, _e223)) + (0.6f * _e226));
    let _e229 = s_1;
    let _e234 = s_1;
    let _e238 = s_1;
    let _e241 = fall;
    turn = ((((0.5f * sin(((_e229 * 7f) + 0.6f))) * exp((-2.5f * _e234))) * smoothstep(0f, 0.15f, _e238)) + (1.1f * _e241));
    let _e244 = turn;
    squeeze_1 = cos(_e244);
    let _e246 = p_1;
    lift = smoothstep(0.08f, 0.3f, _e246);
    let _e248 = fall;
    drop2_ = vec2<f32>(0f, (2.2f * _e248));
    let _e251 = (*uv_2);
    param_15 = _e251;
    let _e252 = getToColor((&param_15));
    col = _e252;
    let _e253 = Q_2;
    let _e255 = drop2_;
    param_16 = ((_e253 - vec2<f32>(0.016f, -0.028f)) + _e255);
    let _e257 = tab_2;
    param_17 = _e257;
    let _e258 = ang_1;
    param_18 = _e258;
    let _e259 = squeeze_1;
    param_19 = _e259;
    let _e260 = hang((&param_16), (&param_17), (&param_18), (&param_19));
    Ssh = _e260;
    let _e261 = Ssh;
    param_20 = _e261;
    let _e262 = c_2;
    param_21 = _e262;
    let _e263 = sc_1;
    param_22 = _e263;
    let _e264 = flake((&param_20), (&param_21), (&param_22));
    let _e265 = Ssh;
    let _e266 = c_2;
    let _e268 = sc_1;
    param_23 = ((_e265 - _e266) / vec2(_e268));
    let _e271 = holes((&param_23));
    let _e273 = sc_1;
    fsh = max(_e264, (-(_e271) * _e273));
    let _e276 = lift;
    let _e278 = fsh;
    let _e282 = col;
    let _e284 = (_e282.xyz * (1f - ((0.4f * _e276) * smoothstep(0.02f, -0.02f, _e278))));
    col[0u] = _e284.x;
    col[1u] = _e284.y;
    col[2u] = _e284.z;
    let _e291 = Q_2;
    param_24 = _e291;
    let _e292 = wasteT;
    param_25 = _e292;
    let _e293 = sheet((&param_24), (&param_25));
    W = _e293;
    let _e294 = Q_2;
    param_26 = (_e294 - vec2<f32>(0.016f, -0.028f));
    let _e296 = wasteT;
    param_27 = _e296;
    let _e297 = sheet((&param_26), (&param_27));
    Wsh = _e297;
    let _e298 = wasteT;
    let _e301 = Wsh;
    param_28 = _e301;
    let _e302 = frameDist((&param_28));
    let _e303 = Wsh;
    param_29 = _e303;
    let _e304 = c_2;
    param_30 = _e304;
    let _e305 = sc_1;
    param_31 = _e305;
    let _e306 = flake((&param_29), (&param_30), (&param_31));
    let _e311 = col;
    let _e313 = (_e311.xyz * (1f - ((0.35f * smoothstep(0f, 0.1f, _e298)) * smoothstep(-0.03f, 0.03f, min(_e302, _e306)))));
    col[0u] = _e313.x;
    col[1u] = _e313.y;
    col[2u] = _e313.z;
    let _e320 = W;
    param_32 = _e320;
    let _e321 = c_2;
    param_33 = _e321;
    let _e322 = sc_1;
    param_34 = _e322;
    let _e323 = flake((&param_32), (&param_33), (&param_34));
    f = _e323;
    let _e325 = W[0u];
    let _e326 = R;
    let _e329 = W[1u];
    param_35 = clamp(vec2<f32>((_e325 / _e326), _e329), vec2(0f), vec2(1f));
    let _e334 = getFromColor((&param_35));
    a_3 = _e334;
    let _e335 = cutA;
    let _e337 = f;
    let _e340 = W;
    let _e341 = c_2;
    param_36 = (_e340 - _e341);
    let _e343 = cutT;
    param_37 = _e343;
    let _e344 = cutSweep((&param_36), (&param_37));
    let _e347 = a_3;
    let _e349 = (_e347.xyz * (1f - (((0.45f * _e335) * smoothstep(0.004f, 0f, _e337)) * _e344)));
    a_3[0u] = _e349.x;
    a_3[1u] = _e349.y;
    a_3[2u] = _e349.z;
    let _e356 = col;
    let _e357 = a_3;
    let _e358 = f;
    param_38 = _e358;
    let _e359 = aa((&param_38));
    let _e360 = W;
    param_39 = _e360;
    let _e361 = frameDist((&param_39));
    param_40 = _e361;
    let _e362 = aa((&param_40));
    col = mix(_e356, _e357, vec4((_e359 * _e362)));
    let _e366 = Q_2;
    let _e367 = holeT;
    H = (_e366 + vec2<f32>(0f, (2.6f * _e367)));
    let _e371 = H;
    let _e372 = c_2;
    let _e374 = sc_1;
    param_41 = ((_e371 - _e372) / vec2(_e374));
    let _e377 = holes((&param_41));
    let _e378 = sc_1;
    h_1 = (_e377 * _e378);
    let _e381 = H[0u];
    let _e382 = R;
    let _e385 = H[1u];
    param_42 = clamp(vec2<f32>((_e381 / _e382), _e385), vec2(0f), vec2(1f));
    let _e390 = getFromColor((&param_42));
    a_3 = _e390;
    let _e391 = cutA;
    let _e393 = h_1;
    let _e398 = a_3;
    let _e400 = (_e398.xyz * (1f - ((0.45f * _e391) * smoothstep(0.004f, 0f, -(_e393)))));
    a_3[0u] = _e400.x;
    a_3[1u] = _e400.y;
    a_3[2u] = _e400.z;
    let _e407 = col;
    let _e408 = a_3;
    let _e409 = h_1;
    param_43 = -(_e409);
    let _e411 = aa((&param_43));
    col = mix(_e407, _e408, vec4(_e411));
    let _e414 = Q_2;
    let _e415 = drop2_;
    param_44 = (_e414 + _e415);
    let _e417 = tab_2;
    param_45 = _e417;
    let _e418 = ang_1;
    param_46 = _e418;
    let _e419 = squeeze_1;
    param_47 = _e419;
    let _e420 = hang((&param_44), (&param_45), (&param_46), (&param_47));
    S_2 = _e420;
    let _e421 = S_2;
    let _e422 = c_2;
    let _e424 = sc_1;
    v_5 = ((_e421 - _e422) / vec2(_e424));
    let _e427 = S_2;
    param_48 = _e427;
    let _e428 = c_2;
    param_49 = _e428;
    let _e429 = sc_1;
    param_50 = _e429;
    let _e430 = flake((&param_48), (&param_49), (&param_50));
    f = _e430;
    let _e431 = v_5;
    param_51 = _e431;
    let _e432 = holes((&param_51));
    let _e433 = sc_1;
    h_1 = (_e432 * _e433);
    let _e435 = f;
    let _e437 = h_1;
    edge = min(-(_e435), _e437);
    let _e440 = S_2[0u];
    let _e441 = R;
    let _e444 = S_2[1u];
    param_52 = clamp(vec2<f32>((_e440 / _e441), _e444), vec2(0f), vec2(1f));
    let _e449 = getFromColor((&param_52));
    a_3 = _e449;
    let _e450 = v_5;
    param_53 = _e450;
    let _e451 = armAngle((&param_53));
    aA = _e451;
    let _e452 = aA;
    let _e454 = aA;
    let _e456 = v_5;
    let _e461 = aA;
    let _e464 = v_5;
    crease = ((sign(_e452) * smoothstep(0f, 0.02f, (abs(_e454) * length(_e456)))) * smoothstep(0f, 0.02f, ((0.5235988f - abs(_e461)) * length(_e464))));
    let _e469 = lift;
    let _e470 = crease;
    let _e472 = turn;
    let _e479 = a_3;
    let _e481 = (_e479.xyz * (1f + (_e469 * ((0.04f * _e470) - (0.12f * abs(sin(_e472)))))));
    a_3[0u] = _e481.x;
    a_3[1u] = _e481.y;
    a_3[2u] = _e481.z;
    let _e488 = a_3;
    let _e490 = lift;
    let _e492 = edge;
    let _e497 = mix(_e488.xyz, vec3<f32>(0.94f, 0.93f, 0.9f), vec3(((0.65f * _e490) * (1f - smoothstep(0f, 0.0035f, _e492)))));
    a_3[0u] = _e497.x;
    a_3[1u] = _e497.y;
    a_3[2u] = _e497.z;
    let _e504 = cutA;
    let _e506 = lift;
    let _e509 = edge;
    let _e512 = v_5;
    param_54 = _e512;
    let _e513 = cutT;
    param_55 = _e513;
    let _e514 = cutSweep((&param_54), (&param_55));
    let _e515 = h_1;
    let _e520 = a_3;
    let _e522 = (_e520.xyz * (1f - ((((0.45f * _e504) * (1f - _e506)) * smoothstep(0.004f, 0f, _e509)) * max(_e514, step(_e515, 0.01f)))));
    a_3[0u] = _e522.x;
    a_3[1u] = _e522.y;
    a_3[2u] = _e522.z;
    let _e529 = col;
    let _e530 = a_3;
    let _e531 = f;
    param_56 = -(_e531);
    let _e533 = aa((&param_56));
    let _e534 = h_1;
    param_57 = _e534;
    let _e535 = aa((&param_57));
    let _e537 = S_2;
    param_58 = _e537;
    let _e538 = frameDist((&param_58));
    param_59 = _e538;
    let _e539 = aa((&param_59));
    col = mix(_e529, _e530, vec4(((_e533 * _e535) * _e539)));
    let _e543 = col;
    return _e543;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.size = params.size;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
