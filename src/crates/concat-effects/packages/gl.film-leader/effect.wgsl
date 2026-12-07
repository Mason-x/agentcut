// Adapted from gl-transitions@3.7.0 (FilmLeader)
struct Params {
    count: f32,
    wear: f32,
    leader_color: vec4<f32>,
    ink_color: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    count: i32,
    wear: f32,
    leaderColor: vec4<f32>,
    inkColor: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn hash12(v: ptr<function, vec2<f32>>) -> f32 {
    var v3_: vec3<f32>;

    let _e113 = (*v);
    v3_ = fract((_e113.xyx * 0.1031f));
    let _e117 = v3_;
    let _e118 = v3_;
    let _e123 = v3_;
    v3_ = (_e123 + vec3(dot(_e117, (_e118.yzx + vec3(33.33f)))));
    let _e127 = v3_[0u];
    let _e129 = v3_[1u];
    let _e132 = v3_[2u];
    return fract(((_e127 + _e129) * _e132));
}

fn arc(p: ptr<function, vec2<f32>>, c: ptr<function, vec2<f32>>, r: ptr<function, f32>, mid: ptr<function, f32>, halfAngle: ptr<function, f32>) -> f32 {
    var q: vec2<f32>;
    var t: f32;
    var sc: vec2<f32>;
    var local: f32;

    let _e120 = (*p);
    let _e121 = (*c);
    q = (_e120 - _e121);
    let _e123 = (*mid);
    t = (1.5707964f - _e123);
    let _e126 = q[0u];
    let _e127 = t;
    let _e131 = q[1u];
    let _e132 = t;
    let _e137 = q[0u];
    let _e138 = t;
    let _e142 = q[1u];
    let _e143 = t;
    q = vec2<f32>(((_e126 * cos(_e127)) - (_e131 * sin(_e132))), ((_e137 * sin(_e138)) + (_e142 * cos(_e143))));
    let _e149 = q[0u];
    q[0u] = abs(_e149);
    let _e152 = (*halfAngle);
    let _e154 = (*halfAngle);
    sc = vec2<f32>(sin(_e152), cos(_e154));
    let _e158 = sc[1u];
    let _e160 = q[0u];
    let _e163 = sc[0u];
    let _e165 = q[1u];
    if ((_e158 * _e160) > (_e163 * _e165)) {
        let _e168 = q;
        let _e169 = sc;
        let _e170 = (*r);
        local = length((_e168 - (_e169 * _e170)));
    } else {
        let _e174 = q;
        let _e176 = (*r);
        local = abs((length(_e174) - _e176));
    }
    let _e179 = local;
    return _e179;
}

fn segment(p_1: ptr<function, vec2<f32>>, a: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>) -> f32 {
    var pa: vec2<f32>;
    var ba: vec2<f32>;

    let _e116 = (*p_1);
    let _e117 = (*a);
    pa = (_e116 - _e117);
    let _e119 = (*b);
    let _e120 = (*a);
    ba = (_e119 - _e120);
    let _e122 = pa;
    let _e123 = ba;
    let _e124 = pa;
    let _e125 = ba;
    let _e127 = ba;
    let _e128 = ba;
    return length((_e122 - (_e123 * clamp((dot(_e124, _e125) / dot(_e127, _e128)), 0f, 1f))));
}

fn numeral(p_2: ptr<function, vec2<f32>>, n: ptr<function, f32>) -> f32 {
    var w: f32;
    var top: f32;
    var bottom: f32;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<f32>;
    var param_5: vec2<f32>;
    var d: f32;
    var param_6: vec2<f32>;
    var param_7: vec2<f32>;
    var param_8: f32;
    var param_9: f32;
    var param_10: f32;
    var param_11: vec2<f32>;
    var param_12: vec2<f32>;
    var param_13: vec2<f32>;
    var param_14: vec2<f32>;
    var param_15: vec2<f32>;
    var param_16: vec2<f32>;
    var d_1: f32;
    var param_17: vec2<f32>;
    var param_18: vec2<f32>;
    var param_19: f32;
    var param_20: f32;
    var param_21: f32;
    var param_22: vec2<f32>;
    var param_23: vec2<f32>;
    var param_24: f32;
    var param_25: f32;
    var param_26: f32;
    var d_2: f32;
    var param_27: vec2<f32>;
    var param_28: vec2<f32>;
    var param_29: vec2<f32>;
    var param_30: vec2<f32>;
    var param_31: vec2<f32>;
    var param_32: vec2<f32>;
    var param_33: vec2<f32>;
    var param_34: vec2<f32>;
    var param_35: vec2<f32>;
    var d_3: f32;
    var param_36: vec2<f32>;
    var param_37: vec2<f32>;
    var param_38: vec2<f32>;
    var param_39: vec2<f32>;
    var param_40: vec2<f32>;
    var param_41: vec2<f32>;
    var param_42: vec2<f32>;
    var param_43: vec2<f32>;
    var param_44: f32;
    var param_45: f32;
    var param_46: f32;

    w = 0.14f;
    let _e167 = w;
    top = (1f - _e167);
    let _e169 = w;
    bottom = (-1f + _e169);
    let _e171 = (*n);
    if (_e171 < 1.5f) {
        let _e173 = bottom;
        let _e175 = top;
        let _e177 = (*p_2);
        param = _e177;
        param_1 = vec2<f32>(0.08f, _e173);
        param_2 = vec2<f32>(0.08f, _e175);
        let _e178 = segment((&param), (&param_1), (&param_2));
        let _e179 = top;
        let _e181 = (*p_2);
        param_3 = _e181;
        param_4 = vec2<f32>(0.08f, _e179);
        param_5 = vec2<f32>(-0.32f, 0.62f);
        let _e182 = segment((&param_3), (&param_4), (&param_5));
        return min(_e178, _e182);
    }
    let _e184 = (*n);
    if (_e184 < 2.5f) {
        let _e186 = (*p_2);
        param_6 = _e186;
        param_7 = vec2<f32>(0f, 0.42f);
        param_8 = 0.44f;
        param_9 = 1.05f;
        param_10 = 1.75f;
        let _e187 = arc((&param_6), (&param_7), (&param_8), (&param_9), (&param_10));
        d = _e187;
        let _e188 = d;
        let _e189 = bottom;
        let _e191 = (*p_2);
        param_11 = _e191;
        param_12 = vec2<f32>(0.337f, 0.137f);
        param_13 = vec2<f32>(-0.46f, _e189);
        let _e192 = segment((&param_11), (&param_12), (&param_13));
        d = min(_e188, _e192);
        let _e194 = d;
        let _e195 = bottom;
        let _e197 = bottom;
        let _e199 = (*p_2);
        param_14 = _e199;
        param_15 = vec2<f32>(-0.46f, _e195);
        param_16 = vec2<f32>(0.5f, _e197);
        let _e200 = segment((&param_14), (&param_15), (&param_16));
        return min(_e194, _e200);
    }
    let _e202 = (*n);
    if (_e202 < 3.5f) {
        let _e204 = (*p_2);
        param_17 = _e204;
        param_18 = vec2<f32>(0f, 0.47f);
        param_19 = 0.4f;
        param_20 = 0.6f;
        param_21 = 2.35f;
        let _e205 = arc((&param_17), (&param_18), (&param_19), (&param_20), (&param_21));
        d_1 = _e205;
        let _e206 = d_1;
        let _e207 = (*p_2);
        param_22 = _e207;
        param_23 = vec2<f32>(0f, -0.42f);
        param_24 = 0.46f;
        param_25 = -0.6f;
        param_26 = 2.35f;
        let _e208 = arc((&param_22), (&param_23), (&param_24), (&param_25), (&param_26));
        return min(_e206, _e208);
    }
    let _e210 = (*n);
    if (_e210 < 4.5f) {
        let _e212 = bottom;
        let _e214 = top;
        let _e216 = (*p_2);
        param_27 = _e216;
        param_28 = vec2<f32>(0.26f, _e212);
        param_29 = vec2<f32>(0.26f, _e214);
        let _e217 = segment((&param_27), (&param_28), (&param_29));
        d_2 = _e217;
        let _e218 = d_2;
        let _e219 = top;
        let _e221 = (*p_2);
        param_30 = _e221;
        param_31 = vec2<f32>(0.26f, _e219);
        param_32 = vec2<f32>(-0.52f, -0.36f);
        let _e222 = segment((&param_30), (&param_31), (&param_32));
        d_2 = min(_e218, _e222);
        let _e224 = d_2;
        let _e225 = (*p_2);
        param_33 = _e225;
        param_34 = vec2<f32>(-0.52f, -0.36f);
        param_35 = vec2<f32>(0.56f, -0.36f);
        let _e226 = segment((&param_33), (&param_34), (&param_35));
        return min(_e224, _e226);
    }
    let _e228 = top;
    let _e230 = top;
    let _e232 = (*p_2);
    param_36 = _e232;
    param_37 = vec2<f32>(-0.36f, _e228);
    param_38 = vec2<f32>(0.46f, _e230);
    let _e233 = segment((&param_36), (&param_37), (&param_38));
    d_3 = _e233;
    let _e234 = d_3;
    let _e235 = top;
    let _e237 = (*p_2);
    param_39 = _e237;
    param_40 = vec2<f32>(-0.36f, _e235);
    param_41 = vec2<f32>(-0.4f, 0.06f);
    let _e238 = segment((&param_39), (&param_40), (&param_41));
    d_3 = min(_e234, _e238);
    let _e240 = d_3;
    let _e241 = (*p_2);
    param_42 = _e241;
    param_43 = vec2<f32>(0f, -0.4f);
    param_44 = 0.52f;
    param_45 = -0.09f;
    param_46 = 2.5f;
    let _e242 = arc((&param_42), (&param_43), (&param_44), (&param_45), (&param_46));
    return min(_e240, _e242);
}

fn leaderFrame(q_1: ptr<function, vec2<f32>>, n_1: ptr<function, f32>, px: ptr<function, f32>) -> vec3<f32> {
    var tone: f32;
    var c_1: vec3<f32>;
    var r_1: f32;
    var aa: f32;
    var ink: f32;
    var d_4: f32;
    var param_47: vec2<f32>;
    var param_48: f32;
    var num: f32;
    var disc: f32;

    let _e124 = (*n_1);
    tone = select(1f, 0.86f, ((_e124 - (floor((_e124 / 2f)) * 2f)) < 0.5f));
    let _e132 = uniforms.leaderColor;
    let _e134 = tone;
    c_1 = (_e132.xyz * _e134);
    let _e136 = (*q_1);
    r_1 = length(_e136);
    let _e138 = (*px);
    aa = (0.0015f * _e138);
    let _e140 = aa;
    let _e142 = aa;
    let _e144 = r_1;
    ink = (1f - smoothstep((0.003f - _e140), (0.003f + _e142), abs((_e144 - 0.31f))));
    let _e149 = ink;
    let _e150 = aa;
    let _e152 = aa;
    let _e154 = r_1;
    ink = max(_e149, (1f - smoothstep((0.0045f - _e150), (0.0045f + _e152), abs((_e154 - 0.37f)))));
    let _e160 = ink;
    let _e161 = aa;
    let _e163 = aa;
    let _e166 = (*q_1)[0u];
    let _e169 = (*q_1)[1u];
    ink = max(_e160, (1f - smoothstep((0.0015f - _e161), (0.0015f + _e163), min(abs(_e166), abs(_e169)))));
    let _e175 = (*q_1);
    param_47 = (_e175 / vec2(0.21f));
    let _e178 = (*n_1);
    param_48 = _e178;
    let _e179 = numeral((&param_47), (&param_48));
    d_4 = ((_e179 * 0.21f) - 0.031f);
    let _e182 = aa;
    let _e184 = aa;
    let _e185 = d_4;
    num = (1f - smoothstep(-(_e182), _e184, _e185));
    let _e188 = aa;
    let _e190 = r_1;
    disc = (1f - smoothstep((0.307f - _e188), 0.307f, _e190));
    let _e193 = ink;
    let _e194 = disc;
    let _e197 = num;
    ink = max((_e193 * (1f - _e194)), _e197);
    let _e199 = disc;
    let _e202 = c_1;
    c_1 = (_e202 * (1f + (0.06f * _e199)));
    let _e204 = c_1;
    let _e206 = uniforms.inkColor;
    let _e208 = ink;
    let _e211 = uniforms.inkColor[3u];
    return mix(_e204, _e206.xyz, vec3((_e208 * _e211)));
}

fn hash11(n_2: ptr<function, f32>) -> f32 {
    let _e112 = (*n_2);
    (*n_2) = fract((_e112 * 0.1031f));
    let _e115 = (*n_2);
    let _e117 = (*n_2);
    (*n_2) = (_e117 * (_e115 + 33.33f));
    let _e119 = (*n_2);
    let _e120 = (*n_2);
    let _e122 = (*n_2);
    (*n_2) = (_e122 * (_e119 + _e120));
    let _e124 = (*n_2);
    return fract(_e124);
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
    var from_: vec4<f32>;
    var param_49: vec2<f32>;
    var to: vec4<f32>;
    var param_50: vec2<f32>;
    var n_3: f32;
    var sweeps: f32;
    var e: f32;
    var t_1: f32;
    var k: f32;
    var f: f32;
    var frame: f32;
    var weave: f32;
    var jitter: vec2<f32>;
    var param_51: f32;
    var param_52: f32;
    var s: f32;
    var p_3: vec2<f32>;
    var q_2: vec2<f32>;
    var px_1: f32;
    var ha: f32;
    var dir: vec2<f32>;
    var along: f32;
    var across: f32;
    var dWedge: f32;
    var local_1: f32;
    var behind: f32;
    var ahead: f32;
    var swept: f32;
    var aheadLeader: bool;
    var sweptLeader: bool;
    var ang: f32;
    var local_2: f32;
    var nearCenter: f32;
    var aheadColor: vec3<f32>;
    var aheadAlpha: f32;
    var param_53: vec2<f32>;
    var param_54: f32;
    var param_55: f32;
    var sweptColor: vec3<f32>;
    var sweptAlpha: f32;
    var param_56: vec2<f32>;
    var param_57: f32;
    var param_58: f32;
    var c_2: vec3<f32>;
    var a_1: f32;
    var onLeader: f32;
    var env: f32;
    var amount: f32;
    var cell: vec2<f32>;
    var param_59: vec2<f32>;
    var i: i32;
    var fi: f32;
    var seg: f32;
    var on: f32;
    var param_60: f32;
    var x: f32;
    var param_61: f32;
    var param_62: f32;
    var dx: f32;
    var line: f32;
    var fade: f32;
    var grid: vec2<f32>;
    var dc: vec2<f32>;
    var h: f32;
    var param_63: vec2<f32>;
    var center: vec2<f32>;
    var param_64: vec2<f32>;
    var speck: f32;
    var lamp: f32;
    var param_65: f32;
    var handOn: f32;
    var handW: f32;
    var hand: f32;
    var shadow: f32;

    let _e186 = (*uv_2);
    param_49 = _e186;
    let _e187 = getFromColor((&param_49));
    from_ = _e187;
    let _e188 = (*uv_2);
    param_50 = _e188;
    let _e189 = getToColor((&param_50));
    to = _e189;
    let _e191 = uniforms.count;
    n_3 = clamp(f32(_e191), 1f, 5f);
    let _e194 = n_3;
    sweeps = (_e194 + 1f);
    let _e197 = uniforms.progress;
    let _e199 = uniforms.progress;
    e = (_e197 - ((0.35f * sin((6.2831855f * _e199))) / 6.2831855f));
    let _e205 = e;
    let _e206 = sweeps;
    t_1 = (_e205 * _e206);
    let _e208 = t_1;
    let _e210 = sweeps;
    k = min(floor(_e208), (_e210 - 1f));
    let _e213 = t_1;
    let _e214 = k;
    f = (_e213 - _e214);
    let _e217 = uniforms.progress;
    let _e219 = sweeps;
    frame = floor(((_e217 * 12f) * _e219));
    let _e223 = uniforms.wear;
    weave = (_e223 * 0.0015f);
    let _e225 = frame;
    param_51 = ((_e225 * 1.3f) + 0.7f);
    let _e228 = hash11((&param_51));
    let _e230 = frame;
    param_52 = ((_e230 * 2.1f) + 5.3f);
    let _e233 = hash11((&param_52));
    let _e236 = weave;
    jitter = (vec2<f32>((_e228 - 0.5f), (_e233 - 0.5f)) * _e236);
    let _e239 = uniforms.ratio;
    s = min(_e239, 1f);
    let _e242 = (*uv_2)[0u];
    let _e245 = uniforms.ratio;
    let _e248 = (*uv_2)[1u];
    p_3 = vec2<f32>(((_e242 - 0.5f) * _e245), (_e248 - 0.5f));
    let _e251 = p_3;
    let _e252 = jitter;
    let _e254 = s;
    q_2 = ((_e251 + _e252) / vec2(_e254));
    let _e257 = s;
    px_1 = (1f / _e257);
    let _e259 = f;
    ha = (_e259 * 6.2831855f);
    let _e261 = ha;
    let _e263 = ha;
    dir = vec2<f32>(sin(_e261), cos(_e263));
    let _e266 = p_3;
    let _e267 = dir;
    along = dot(_e266, _e267);
    let _e269 = p_3;
    let _e271 = dir[1u];
    let _e274 = dir[0u];
    across = dot(_e269, vec2<f32>(-(_e271), _e274));
    let _e277 = f;
    if (_e277 <= 0.5f) {
        let _e280 = p_3[0u];
        let _e281 = across;
        local_1 = min(_e280, _e281);
    } else {
        let _e284 = p_3[0u];
        let _e285 = across;
        local_1 = max(_e284, _e285);
    }
    let _e287 = local_1;
    dWedge = _e287;
    let _e288 = f;
    let _e291 = f;
    let _e295 = dWedge;
    dWedge = (_e295 + (0.0015f * ((smoothstep(0.9f, 1f, _e288) - 1f) + smoothstep(0f, 0.1f, _e291))));
    let _e297 = dWedge;
    behind = clamp(((_e297 / 0.0015f) + 0.5f), 0f, 1f);
    let _e301 = k;
    ahead = _e301;
    let _e302 = k;
    swept = (_e302 + 1f);
    let _e304 = ahead;
    aheadLeader = (_e304 > 0.5f);
    let _e306 = swept;
    let _e307 = sweeps;
    sweptLeader = (_e306 < (_e307 - 0.5f));
    let _e310 = p_3;
    let _e311 = p_3;
    if (dot(_e310, _e311) > 0f) {
        let _e315 = p_3[0u];
        let _e317 = p_3[1u];
        local_2 = fract(((atan2(_e315, _e317) / 6.2831855f) + 1f));
    } else {
        local_2 = 0f;
    }
    let _e322 = local_2;
    ang = _e322;
    let _e323 = p_3;
    let _e325 = s;
    nearCenter = smoothstep(0f, 0.05f, (length(_e323) / _e325));
    let _e328 = from_;
    aheadColor = _e328.xyz;
    let _e331 = from_[3u];
    aheadAlpha = _e331;
    let _e332 = behind;
    let _e334 = aheadLeader;
    if ((_e332 < 1f) && _e334) {
        let _e336 = n_3;
        let _e337 = ahead;
        let _e340 = q_2;
        param_53 = _e340;
        param_54 = ((_e336 - _e337) + 1f);
        let _e341 = px_1;
        param_55 = _e341;
        let _e342 = leaderFrame((&param_53), (&param_54), (&param_55));
        let _e343 = f;
        let _e345 = ang;
        let _e352 = nearCenter;
        aheadColor = (_e342 * (1f - ((0.18f * exp(((-(((_e343 + 1f) - _e345)) * 6.2831855f) * 2.5f))) * _e352)));
        let _e358 = uniforms.leaderColor[3u];
        aheadAlpha = _e358;
    }
    let _e359 = to;
    sweptColor = _e359.xyz;
    let _e362 = to[3u];
    sweptAlpha = _e362;
    let _e363 = behind;
    let _e365 = sweptLeader;
    if ((_e363 > 0f) && _e365) {
        let _e367 = n_3;
        let _e368 = swept;
        let _e371 = q_2;
        param_56 = _e371;
        param_57 = ((_e367 - _e368) + 1f);
        let _e372 = px_1;
        param_58 = _e372;
        let _e373 = leaderFrame((&param_56), (&param_57), (&param_58));
        let _e374 = f;
        let _e375 = ang;
        let _e383 = nearCenter;
        sweptColor = (_e373 * (1f - ((0.18f * exp(((-(max((_e374 - _e375), 0f)) * 6.2831855f) * 2.5f))) * _e383)));
        let _e389 = uniforms.leaderColor[3u];
        sweptAlpha = _e389;
    }
    let _e390 = aheadColor;
    let _e391 = sweptColor;
    let _e392 = behind;
    c_2 = mix(_e390, _e391, vec3(_e392));
    let _e395 = aheadAlpha;
    let _e396 = sweptAlpha;
    let _e397 = behind;
    a_1 = mix(_e395, _e396, _e397);
    let _e399 = aheadLeader;
    let _e401 = sweptLeader;
    let _e403 = behind;
    onLeader = mix(select(0f, 1f, _e399), select(0f, 1f, _e401), _e403);
    let _e406 = uniforms.progress;
    let _e409 = uniforms.progress;
    env = (smoothstep(0f, 0.1f, _e406) * (1f - smoothstep(0.9f, 1f, _e409)));
    let _e414 = uniforms.wear;
    let _e415 = env;
    let _e417 = onLeader;
    amount = (_e414 * mix((0.35f * _e415), 1f, _e417));
    let _e420 = (*uv_2);
    let _e422 = uniforms.ratio;
    cell = floor(((_e420 * vec2<f32>(_e422, 1f)) * 300f));
    let _e427 = cell;
    let _e428 = frame;
    param_59 = (_e427 + vec2((_e428 * 37f)));
    let _e432 = hash12((&param_59));
    let _e435 = amount;
    let _e437 = c_2;
    c_2 = (_e437 + vec3((((_e432 - 0.5f) * 0.09f) * _e435)));
    i = 0i;
    loop {
        let _e440 = i;
        if (_e440 < 4i) {
            let _e442 = i;
            fi = f32(_e442);
            let _e444 = frame;
            seg = floor((_e444 / 3f));
            let _e447 = seg;
            let _e449 = fi;
            param_60 = (((_e447 * 7f) + (_e449 * 13f)) + 1f);
            let _e453 = hash11((&param_60));
            on = step(0.45f, _e453);
            let _e455 = fi;
            param_61 = ((_e455 * 3.7f) + 2f);
            let _e458 = hash11((&param_61));
            let _e459 = seg;
            let _e460 = fi;
            param_62 = (_e459 + (_e460 * 5.1f));
            let _e463 = hash11((&param_62));
            x = (_e458 + (0.04f * (_e463 - 0.5f)));
            let _e468 = (*uv_2)[0u];
            let _e469 = x;
            let _e473 = uniforms.ratio;
            dx = (abs((_e468 - _e469)) * _e473);
            let _e475 = dx;
            line = (1f - smoothstep(0f, 0.00155f, _e475));
            let _e479 = (*uv_2)[1u];
            let _e480 = fi;
            let _e483 = fi;
            let _e486 = seg;
            fade = (0.6f + (0.4f * sin((((_e479 * (5f + _e480)) + (_e483 * 2f)) + _e486))));
            let _e491 = c_2;
            let _e492 = line;
            let _e493 = on;
            let _e495 = fade;
            let _e498 = amount;
            c_2 = mix(_e491, vec3<f32>(1f, 1f, 1f), vec3(((((_e492 * _e493) * _e495) * 0.55f) * _e498)));
            continue;
        } else {
            break;
        }
        continuing {
            let _e502 = i;
            i = (_e502 + 1i);
        }
    }
    grid = vec2<f32>(9f, 6f);
    let _e504 = (*uv_2);
    let _e505 = grid;
    dc = floor((_e504 * _e505));
    let _e508 = dc;
    let _e509 = frame;
    param_63 = (_e508 + vec2((_e509 * 17f)));
    let _e513 = hash12((&param_63));
    h = _e513;
    let _e514 = dc;
    let _e517 = h;
    let _e518 = dc;
    let _e520 = frame;
    param_64 = ((_e518.yx + vec2((_e520 * 11f))) + vec2(3f));
    let _e526 = hash12((&param_64));
    let _e530 = grid;
    center = (((_e514 + vec2(0.2f)) + (vec2<f32>(_e517, _e526) * 0.6f)) / _e530);
    let _e532 = (*uv_2);
    let _e533 = center;
    let _e536 = uniforms.ratio;
    let _e540 = h;
    speck = (1f - smoothstep(0.0015f, 0.003f, (length(((_e532 - _e533) * vec2<f32>(_e536, 1f))) - (0.002f * _e540))));
    let _e545 = speck;
    let _e546 = h;
    let _e550 = amount;
    let _e553 = c_2;
    c_2 = (_e553 * (1f - (((_e545 * step(0.9f, _e546)) * 0.85f) * _e550)));
    let _e555 = frame;
    param_65 = (_e555 + 0.5f);
    let _e557 = hash11((&param_65));
    let _e561 = uniforms.wear;
    lamp = (1f - ((0.06f * (_e557 - 0.5f)) * _e561));
    let _e564 = q_2;
    let _e569 = lamp;
    lamp = (_e569 * (1f - (0.35f * smoothstep(0.35f, 0.95f, length(_e564)))));
    let _e571 = lamp;
    let _e572 = onLeader;
    let _e574 = c_2;
    c_2 = (_e574 * mix(1f, _e571, _e572));
    let _e577 = uniforms.progress;
    let _e580 = uniforms.progress;
    handOn = (smoothstep(0f, 0.03f, _e577) * (1f - smoothstep(0.97f, 1f, _e580)));
    let _e584 = s;
    handW = (0.0022f * _e584);
    let _e586 = handW;
    let _e588 = handW;
    let _e590 = across;
    let _e594 = along;
    hand = ((1f - smoothstep((_e586 - 0.0015f), (_e588 + 0.0015f), abs(_e590))) * step(0f, _e594));
    let _e597 = across;
    let _e600 = s;
    let _e604 = across;
    let _e607 = along;
    shadow = (((exp((-(max(_e597, 0f)) / (0.012f * _e600))) * step(0f, _e604)) * step(0f, _e607)) * 0.35f);
    let _e611 = shadow;
    let _e612 = handOn;
    let _e615 = c_2;
    c_2 = (_e615 * (1f - (_e611 * _e612)));
    let _e617 = c_2;
    let _e619 = uniforms.inkColor;
    let _e621 = hand;
    let _e622 = handOn;
    let _e626 = uniforms.inkColor[3u];
    c_2 = mix(_e617, _e619.xyz, vec3(((_e621 * _e622) * _e626)));
    let _e630 = a_1;
    let _e631 = a_1;
    let _e634 = uniforms.inkColor[3u];
    let _e636 = hand;
    let _e637 = handOn;
    a_1 = mix(_e630, max(_e631, _e634), (_e636 * _e637));
    let _e640 = c_2;
    let _e643 = clamp(_e640, vec3(0f), vec3(1f));
    let _e644 = a_1;
    return vec4<f32>(_e643.x, _e643.y, _e643.z, _e644);
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.count = i32(round(params.count));
    uniforms.wear = params.wear;
    uniforms.leaderColor = params.leader_color;
    uniforms.inkColor = params.ink_color;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
