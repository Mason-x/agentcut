// Adapted from gl-transitions@3.7.0 (Subdivide)
struct Params {
    gap: f32,
    shadow: f32,
    background: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    gap: f32,
    shadow: f32,
    background: vec4<f32>,
}

var<private> uniforms: GlUniforms;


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

fn turn(node: ptr<function, f32>, t: ptr<function, f32>) -> f32 {
    var n: f32;
    var u: f32;

    n = 32f;
    let _e67 = (*t);
    let _e69 = n;
    let _e72 = (*node);
    let _e75 = n;
    u = clamp((((_e67 - 0.4f) - ((0.26f * (((2f * _e69) - 1f) - _e72)) / (_e75 - 1f))) / 0.12f), 0f, 1f);
    let _e81 = u;
    let _e82 = u;
    let _e84 = u;
    return ((_e81 * _e82) * (3f - (2f * _e84)));
}

fn cardPoint(p: ptr<function, vec2<f32>>, m: ptr<function, mat3x3<f32>>, t_1: ptr<function, f32>, aa: ptr<function, f32>) -> vec4<f32> {
    var lo: vec2<f32>;
    var hi: vec2<f32>;
    var hs: vec2<f32>;
    var q: vec2<f32>;
    var alongX: bool;
    var lq: vec2<f32>;
    var local: vec2<f32>;
    var lh: vec2<f32>;
    var local_1: vec2<f32>;
    var a: f32;
    var param: f32;
    var param_1: f32;
    var c: f32;
    var s: f32;
    var k: f32;
    var m0_: f32;
    var den: f32;
    var x: f32;
    var w: f32;
    var l: vec2<f32>;
    var e: vec2<f32>;
    var vis: f32;
    var local_2: vec2<f32>;

    let _e91 = (*m)[0];
    lo = _e91.xy;
    let _e95 = (*m)[0][2u];
    let _e98 = (*m)[1][0u];
    hi = vec2<f32>(_e95, _e98);
    let _e100 = hi;
    let _e101 = lo;
    hs = ((_e100 - _e101) * 0.5f);
    let _e104 = (*p);
    let _e105 = lo;
    let _e106 = hi;
    let _e111 = (*m)[1];
    q = ((_e104 - ((_e105 + _e106) * 0.5f)) - _e111.yz);
    let _e115 = hs[0u];
    let _e117 = hs[1u];
    alongX = (_e115 > _e117);
    let _e119 = alongX;
    if _e119 {
        let _e120 = q;
        local = _e120;
    } else {
        let _e121 = q;
        local = _e121.yx;
    }
    let _e123 = local;
    lq = _e123;
    let _e124 = alongX;
    if _e124 {
        let _e125 = hs;
        local_1 = _e125;
    } else {
        let _e126 = hs;
        local_1 = _e126.yx;
    }
    let _e128 = local_1;
    lh = _e128;
    let _e131 = (*m)[2][2u];
    param = _e131;
    let _e132 = (*t_1);
    param_1 = _e132;
    let _e133 = turn((&param), (&param_1));
    a = (3.1415927f * _e133);
    let _e135 = a;
    c = cos(_e135);
    let _e137 = a;
    s = sin(_e137);
    let _e139 = s;
    k = (0.6f * _e139);
    let _e142 = lh[0u];
    let _e143 = k;
    m0_ = (1f - (_e142 * _e143));
    let _e146 = c;
    let _e147 = m0_;
    let _e150 = lq[0u];
    let _e151 = k;
    den = ((_e146 * _e147) - (_e150 * _e151));
    let _e155 = lq[0u];
    let _e156 = den;
    let _e159 = den;
    x = (_e155 / select(_e159, 0.000001f, (abs(_e156) < 0.000001f)));
    let _e162 = x;
    let _e163 = k;
    let _e166 = m0_;
    w = ((1f + (_e162 * _e163)) / _e166);
    let _e168 = x;
    let _e170 = lq[1u];
    let _e171 = w;
    let _e174 = lh;
    l = (vec2<f32>(_e168, (_e170 * _e171)) / _e174);
    let _e176 = l;
    let _e180 = lh;
    let _e182 = c;
    let _e186 = w;
    e = ((((vec2(1f) - abs(_e176)) * _e180) * vec2<f32>(abs(_e182), 1f)) / vec2(_e186));
    let _e190 = e[0u];
    let _e192 = e[1u];
    let _e194 = (*aa);
    let _e198 = s;
    vis = mix(1f, clamp((0.5f + (min(_e190, _e192) / _e194)), 0f, 1f), min((20f * _e198), 1f));
    let _e202 = alongX;
    if _e202 {
        let _e203 = l;
        local_2 = _e203;
    } else {
        let _e204 = l;
        local_2 = _e204.yx;
    }
    let _e206 = local_2;
    let _e207 = c;
    let _e208 = vis;
    return vec4<f32>(_e206.x, _e206.y, _e207, _e208);
}

fn opening(t_2: ptr<function, f32>, l_1: ptr<function, f32>) -> f32 {
    var u_1: f32;
    var c_1: f32;

    let _e67 = (*t_2);
    let _e69 = (*l_1);
    u_1 = (clamp((((_e67 - 0.03f) - (_e69 * 0.07f)) / 0.08f), 0f, 1f) - 1f);
    let _e75 = (*t_2);
    let _e77 = (*l_1);
    c_1 = clamp((((_e75 - 0.77f) - ((4f - _e77) * 0.04f)) / 0.06f), 0f, 1f);
    let _e83 = u_1;
    let _e85 = u_1;
    let _e87 = u_1;
    let _e90 = u_1;
    let _e92 = u_1;
    let _e95 = c_1;
    let _e96 = c_1;
    return (((1f + (((2.4f * _e83) * _e85) * _e87)) + ((1.4f * _e90) * _e92)) * (1f - (_e95 * _e96)));
}

fn gl_hash(n_1: ptr<function, f32>) -> f32 {
    var p_1: vec3<f32>;

    let _e65 = (*n_1);
    p_1 = fract((vec3(_e65) * vec3<f32>(0.1031f, 0.103f, 0.0973f)));
    let _e69 = p_1;
    let _e70 = p_1;
    let _e75 = p_1;
    p_1 = (_e75 + vec3(dot(_e69, (_e70.yzx + vec3(33.33f)))));
    let _e79 = p_1[0u];
    let _e81 = p_1[1u];
    let _e84 = p_1[2u];
    return fract(((_e79 + _e81) * _e84));
}

fn descend(p_2: ptr<function, vec2<f32>>, t_3: ptr<function, f32>, aa_1: ptr<function, f32>) -> mat3x3<f32> {
    var lo_1: vec2<f32>;
    var hi_1: vec2<f32>;
    var off: vec2<f32>;
    var node_1: f32;
    var cov: f32;
    var edge: f32;
    var g: f32;
    var l_2: i32;
    var size: vec2<f32>;
    var ax: vec2<f32>;
    var cut: f32;
    var param_2: f32;
    var s_1: f32;
    var param_3: f32;
    var param_4: f32;
    var d: f32;
    var side: f32;
    var dg: f32;
    var fade: f32;

    lo_1 = vec2<f32>(0f, 0f);
    let _e86 = uniforms.ratio;
    hi_1 = vec2<f32>(_e86, 1f);
    off = vec2<f32>(0f, 0f);
    node_1 = 1f;
    cov = 1f;
    edge = 1f;
    let _e89 = uniforms.gap;
    g = _e89;
    l_2 = 0i;
    loop {
        let _e90 = l_2;
        if (_e90 < 5i) {
            let _e92 = hi_1;
            let _e93 = lo_1;
            size = (_e92 - _e93);
            let _e96 = size[0u];
            let _e98 = size[1u];
            ax = select(vec2<f32>(0f, 1f), vec2<f32>(1f, 0f), vec2((_e96 > _e98)));
            let _e102 = lo_1;
            let _e103 = node_1;
            param_2 = _e103;
            let _e104 = gl_hash((&param_2));
            let _e107 = size;
            let _e110 = ax;
            cut = dot((_e102 + (_e107 * (0.32f + (0.36f * _e104)))), _e110);
            let _e112 = g;
            let _e113 = l_2;
            let _e115 = (*t_3);
            param_3 = _e115;
            param_4 = f32(_e113);
            let _e116 = opening((&param_3), (&param_4));
            s_1 = (_e112 * _e116);
            let _e118 = (*p_2);
            let _e119 = off;
            let _e121 = ax;
            let _e123 = cut;
            d = (dot((_e118 - _e119), _e121) - _e123);
            let _e125 = d;
            side = step(0f, _e125);
            let _e127 = d;
            let _e129 = s_1;
            dg = (abs(_e127) - (0.5f * _e129));
            let _e132 = s_1;
            let _e133 = (*aa_1);
            fade = clamp((_e132 / _e133), 0f, 1f);
            let _e136 = cov;
            let _e137 = dg;
            let _e138 = (*aa_1);
            let _e142 = fade;
            cov = min(_e136, mix(1f, clamp((0.5f + (_e137 / _e138)), 0f, 1f), _e142));
            let _e145 = edge;
            let _e146 = dg;
            let _e148 = fade;
            edge = min(_e145, ((_e146 + 1f) - _e148));
            let _e151 = ax;
            let _e152 = side;
            let _e155 = s_1;
            let _e157 = off;
            off = (_e157 + ((_e151 * (_e152 - 0.5f)) * _e155));
            let _e159 = lo_1;
            let _e160 = lo_1;
            let _e161 = ax;
            let _e165 = cut;
            let _e166 = ax;
            let _e169 = side;
            lo_1 = mix(_e159, ((_e160 * (vec2(1f) - _e161)) + (_e166 * _e165)), vec2(_e169));
            let _e172 = hi_1;
            let _e173 = ax;
            let _e177 = cut;
            let _e178 = ax;
            let _e181 = hi_1;
            let _e182 = side;
            hi_1 = mix(((_e172 * (vec2(1f) - _e173)) + (_e178 * _e177)), _e181, vec2(_e182));
            let _e185 = node_1;
            let _e187 = side;
            node_1 = ((2f * _e185) + _e187);
            let _e189 = g;
            g = (_e189 * 0.8f);
            continue;
        } else {
            break;
        }
        continuing {
            let _e191 = l_2;
            l_2 = (_e191 + 1i);
        }
    }
    let _e193 = lo_1;
    let _e195 = hi_1[0u];
    let _e197 = hi_1[1u];
    let _e198 = off;
    let _e199 = cov;
    let _e200 = edge;
    let _e201 = node_1;
    return mat3x3<f32>(vec3<f32>(_e193.x, _e193.y, _e195), vec3<f32>(_e197, _e198.x, _e198.y), vec3<f32>(_e199, _e200, _e201));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var t_4: f32;
    var p_3: vec2<f32>;
    var aa_2: f32;
    var m_1: mat3x3<f32>;
    var param_5: vec2<f32>;
    var param_6: f32;
    var param_7: f32;
    var cp: vec4<f32>;
    var param_8: vec2<f32>;
    var param_9: mat3x3<f32>;
    var param_10: f32;
    var param_11: f32;
    var cov_1: f32;
    var lo_2: vec2<f32>;
    var hi_2: vec2<f32>;
    var c_2: vec2<f32>;
    var h: vec2<f32>;
    var back: bool;
    var lp: vec2<f32>;
    var local_3: vec2<f32>;
    var local_4: vec2<f32>;
    var src: vec2<f32>;
    var card: vec4<f32>;
    var local_5: vec4<f32>;
    var param_12: vec2<f32>;
    var param_13: vec2<f32>;
    var lift: f32;
    var bevel: f32;
    var sp: vec2<f32>;
    var ms: mat3x3<f32>;
    var param_14: vec2<f32>;
    var param_15: f32;
    var param_16: f32;
    var sh: f32;
    var param_17: vec2<f32>;
    var param_18: mat3x3<f32>;
    var param_19: f32;
    var param_20: f32;
    var bg: vec4<f32>;

    let _e104 = uniforms.progress;
    t_4 = _e104;
    let _e105 = (*uv_2);
    let _e107 = uniforms.ratio;
    p_3 = (_e105 * vec2<f32>(_e107, 1f));
    aa_2 = 0.0033333334f;
    let _e110 = p_3;
    param_5 = _e110;
    let _e111 = t_4;
    param_6 = _e111;
    let _e112 = aa_2;
    param_7 = _e112;
    let _e113 = descend((&param_5), (&param_6), (&param_7));
    m_1 = _e113;
    let _e114 = p_3;
    param_8 = _e114;
    let _e115 = m_1;
    param_9 = _e115;
    let _e116 = t_4;
    param_10 = _e116;
    let _e117 = aa_2;
    param_11 = _e117;
    let _e118 = cardPoint((&param_8), (&param_9), (&param_10), (&param_11));
    cp = _e118;
    let _e121 = m_1[2][0u];
    let _e123 = cp[3u];
    cov_1 = (_e121 * _e123);
    let _e126 = m_1[0];
    lo_2 = _e126.xy;
    let _e130 = m_1[0][2u];
    let _e133 = m_1[1][0u];
    hi_2 = vec2<f32>(_e130, _e133);
    let _e135 = lo_2;
    let _e136 = hi_2;
    c_2 = ((_e135 + _e136) * 0.5f);
    let _e139 = hi_2;
    let _e140 = lo_2;
    h = ((_e139 - _e140) * 0.5f);
    let _e144 = cp[2u];
    back = (_e144 < 0f);
    let _e146 = back;
    if _e146 {
        let _e148 = h[0u];
        let _e150 = h[1u];
        if (_e148 > _e150) {
            let _e153 = cp[0u];
            let _e156 = cp[1u];
            local_4 = vec2<f32>(-(_e153), _e156);
        } else {
            let _e159 = cp[0u];
            let _e161 = cp[1u];
            local_4 = vec2<f32>(_e159, -(_e161));
        }
        let _e164 = local_4;
        local_3 = _e164;
    } else {
        let _e165 = cp;
        local_3 = _e165.xy;
    }
    let _e167 = local_3;
    lp = _e167;
    let _e168 = c_2;
    let _e169 = lp;
    let _e173 = h;
    let _e177 = uniforms.ratio;
    src = clamp(((_e168 + (clamp(_e169, vec2(-1f), vec2(1f)) * _e173)) / vec2<f32>(_e177, 1f)), vec2(0f), vec2(1f));
    let _e183 = back;
    if _e183 {
        let _e184 = src;
        param_12 = _e184;
        let _e185 = getToColor((&param_12));
        local_5 = _e185;
    } else {
        let _e186 = src;
        param_13 = _e186;
        let _e187 = getFromColor((&param_13));
        local_5 = _e187;
    }
    let _e188 = local_5;
    card = _e188;
    let _e189 = t_4;
    let _e191 = t_4;
    lift = (smoothstep(0.02f, 0.18f, _e189) * (1f - smoothstep(0.72f, 0.99f, _e191)));
    let _e195 = lift;
    let _e198 = m_1[2][1u];
    bevel = (_e195 * (1f - smoothstep(0f, 0.005f, _e198)));
    let _e202 = card;
    let _e204 = card;
    let _e209 = bevel;
    let _e212 = mix(_e202.xyz, ((_e204.xyz * 0.7f) + vec3(0.3f)), vec3((0.5f * _e209)));
    card[0u] = _e212.x;
    card[1u] = _e212.y;
    card[2u] = _e212.z;
    let _e220 = cp[2u];
    let _e224 = card;
    let _e226 = (_e224.xyz * (0.55f + (0.45f * abs(_e220))));
    card[0u] = _e226.x;
    card[1u] = _e226.y;
    card[2u] = _e226.z;
    let _e233 = p_3;
    let _e234 = lift;
    sp = (_e233 + (vec2<f32>(-0.012f, 0.018f) * _e234));
    let _e237 = sp;
    param_14 = _e237;
    let _e238 = t_4;
    param_15 = _e238;
    param_16 = 0.03f;
    let _e239 = descend((&param_14), (&param_15), (&param_16));
    ms = _e239;
    let _e242 = ms[2][0u];
    let _e243 = sp;
    param_17 = _e243;
    let _e244 = ms;
    param_18 = _e244;
    let _e245 = t_4;
    param_19 = _e245;
    param_20 = 0.03f;
    let _e246 = cardPoint((&param_17), (&param_18), (&param_19), (&param_20));
    sh = (_e242 * _e246.w);
    let _e250 = uniforms.background;
    bg = _e250;
    let _e252 = uniforms.shadow;
    let _e253 = sh;
    let _e255 = lift;
    let _e258 = bg;
    let _e260 = (_e258.xyz * (1f - ((_e252 * _e253) * _e255)));
    bg[0u] = _e260.x;
    bg[1u] = _e260.y;
    bg[2u] = _e260.z;
    let _e267 = bg;
    let _e268 = card;
    let _e269 = cov_1;
    return mix(_e267, _e268, vec4(_e269));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.gap = params.gap;
    uniforms.shadow = params.shadow;
    uniforms.background = params.background;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
