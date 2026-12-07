// Adapted from gl-transitions@3.7.0 (Drench)
struct Params {
    refraction: f32,
    cling: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    refraction: f32,
    cling: f32,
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

fn mirror(v: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e87 = (*v);
    let _e88 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e87 - (floor((_e87 / _e88)) * _e88)))));
}

fn scene(uv_2: ptr<function, vec2<f32>>, swap: ptr<function, f32>) -> vec4<f32> {
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;

    let _e91 = (*uv_2);
    param = _e91;
    let _e92 = mirror((&param));
    (*uv_2) = _e92;
    let _e93 = (*uv_2);
    param_1 = _e93;
    let _e94 = getFromColor((&param_1));
    let _e95 = (*uv_2);
    param_2 = _e95;
    let _e96 = getToColor((&param_2));
    let _e97 = (*swap);
    return mix(_e94, _e96, vec4(_e97));
}

fn across(q: ptr<function, vec2<f32>>) -> f32 {
    var d: vec2<f32>;

    d = vec2<f32>(0.9119215f, 0.4103647f);
    let _e88 = (*q);
    let _e89 = d;
    let _e92 = uniforms.ratio;
    let _e94 = d[0u];
    let _e97 = d[1u];
    return (dot(_e88, _e89) / ((_e92 * _e94) + _e97));
}

fn gl_hash(p: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e88 = (*p);
    p3_ = fract((_e88.xyx * 0.1031f));
    let _e92 = p3_;
    let _e93 = p3_;
    let _e98 = p3_;
    p3_ = (_e98 + vec3(dot(_e92, (_e93.yzx + vec3(33.33f)))));
    let _e102 = p3_[0u];
    let _e104 = p3_[1u];
    let _e107 = p3_[2u];
    return fract(((_e102 + _e104) * _e107));
}

fn noise(p_1: ptr<function, vec2<f32>>) -> f32 {
    var i: vec2<f32>;
    var f: vec2<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<f32>;
    var param_5: vec2<f32>;
    var param_6: vec2<f32>;

    let _e93 = (*p_1);
    i = floor(_e93);
    let _e95 = (*p_1);
    let _e96 = i;
    f = (_e95 - _e96);
    let _e98 = f;
    let _e99 = f;
    let _e101 = f;
    f = ((_e98 * _e99) * (vec2(3f) - (_e101 * 2f)));
    let _e106 = i;
    param_3 = _e106;
    let _e107 = gl_hash((&param_3));
    let _e108 = i;
    param_4 = (_e108 + vec2<f32>(1f, 0f));
    let _e110 = gl_hash((&param_4));
    let _e112 = f[0u];
    let _e114 = i;
    param_5 = (_e114 + vec2<f32>(0f, 1f));
    let _e116 = gl_hash((&param_5));
    let _e117 = i;
    param_6 = (_e117 + vec2<f32>(1f, 1f));
    let _e119 = gl_hash((&param_6));
    let _e121 = f[0u];
    let _e124 = f[1u];
    return mix(mix(_e107, _e110, _e112), mix(_e116, _e119, _e121), _e124);
}

fn beads(q_1: ptr<function, vec2<f32>>, scale: ptr<function, f32>, density: ptr<function, f32>, seed: ptr<function, f32>) -> f32 {
    var cell: vec2<f32>;
    var id: vec2<f32>;
    var c: vec2<f32>;
    var param_7: vec2<f32>;
    var param_8: vec2<f32>;
    var r: f32;
    var param_9: vec2<f32>;
    var d_1: f32;
    var param_10: vec2<f32>;

    let _e99 = (*q_1);
    let _e100 = (*scale);
    cell = (_e99 * _e100);
    let _e102 = cell;
    let _e104 = (*seed);
    id = (floor(_e102) + vec2(_e104));
    let _e107 = id;
    param_7 = _e107;
    let _e108 = gl_hash((&param_7));
    let _e109 = id;
    param_8 = (_e109 + vec2(7.3f));
    let _e112 = gl_hash((&param_8));
    c = (vec2(0.3f) + (vec2<f32>(_e108, _e112) * 0.4f));
    let _e117 = id;
    param_9 = (_e117 + vec2(3.7f));
    let _e120 = gl_hash((&param_9));
    r = mix(0.1f, 0.28f, _e120);
    let _e122 = cell;
    let _e124 = c;
    let _e127 = r;
    d_1 = (length((fract(_e122) - _e124)) / _e127);
    let _e129 = id;
    param_10 = (_e129 + vec2(1.9f));
    let _e132 = gl_hash((&param_10));
    let _e133 = (*density);
    let _e135 = d_1;
    let _e136 = d_1;
    return (step(_e132, _e133) * sqrt(max(0f, (1f - (_e135 * _e136)))));
}

fn water(q_2: ptr<function, vec2<f32>>, p_2: ptr<function, f32>) -> f32 {
    var hitT: f32;
    var front: f32;
    var ahead: f32;
    var param_11: vec2<f32>;
    var param_12: vec2<f32>;
    var sheet: f32;
    var spray: f32;
    var param_13: vec2<f32>;
    var param_14: f32;
    var param_15: f32;
    var param_16: f32;
    var drainT: f32;
    var level: f32;
    var waves: f32;
    var param_17: vec2<f32>;
    var param_18: vec2<f32>;
    var body: f32;
    var param_19: vec2<f32>;
    var rx: f32;
    var param_20: vec2<f32>;
    var lane: f32;
    var w: f32;
    var param_21: vec2<f32>;
    var x: f32;
    var param_22: vec2<f32>;
    var bump: f32;
    var rivulet: f32;
    var param_23: vec2<f32>;
    var param_24: vec2<f32>;
    var param_25: vec2<f32>;
    var slide: f32;
    var tail: f32;
    var param_26: vec2<f32>;
    var bead: f32;
    var param_27: vec2<f32>;
    var param_28: f32;
    var param_29: f32;
    var param_30: f32;
    var left: f32;

    let _e127 = (*p_2);
    hitT = clamp((_e127 / 0.24f), 0f, 1f);
    let _e130 = hitT;
    let _e132 = hitT;
    front = mix(-0.32f, 1.3f, (1f - ((1f - _e130) * (1f - _e132))));
    let _e137 = front;
    let _e138 = (*q_2);
    param_11 = _e138;
    let _e139 = across((&param_11));
    let _e141 = (*q_2);
    let _e143 = (*p_2);
    param_12 = ((_e141 * 5f) + vec2<f32>(0f, (_e143 * 2f)));
    let _e147 = noise((&param_12));
    ahead = ((_e137 - _e139) + (0.1f * (_e147 - 0.5f)));
    let _e151 = ahead;
    sheet = smoothstep(0f, 0.08f, _e151);
    let _e153 = (*q_2);
    let _e154 = (*p_2);
    param_13 = (_e153 + vec2<f32>(0f, (0.3f * _e154)));
    param_14 = 18f;
    param_15 = 0.55f;
    param_16 = 0f;
    let _e158 = beads((&param_13), (&param_14), (&param_15), (&param_16));
    let _e159 = ahead;
    let _e162 = sheet;
    spray = ((_e158 * smoothstep(-0.28f, -0.03f, _e159)) * (1f - _e162));
    let _e166 = uniforms.cling;
    let _e169 = (*p_2);
    drainT = smoothstep(0.38f, min((0.38f + _e166), 0.95f), _e169);
    let _e171 = drainT;
    level = mix(1.3f, -0.4f, _e171);
    let _e174 = (*q_2)[0u];
    let _e177 = (*q_2)[1u];
    let _e179 = (*p_2);
    param_17 = vec2<f32>((_e174 * 4f), ((_e177 * 2f) + (_e179 * 6f)));
    let _e183 = noise((&param_17));
    let _e185 = (*q_2)[0u];
    let _e188 = (*q_2)[1u];
    let _e190 = (*p_2);
    param_18 = vec2<f32>((_e185 * 10f), ((_e188 * 5f) + (_e190 * 12f)));
    let _e194 = noise((&param_18));
    waves = (_e183 + (0.3f * _e194));
    let _e197 = sheet;
    let _e198 = level;
    let _e200 = (*q_2)[1u];
    let _e202 = (*q_2);
    param_19 = ((_e202 * 3f) + vec2(9f));
    let _e206 = noise((&param_19));
    let _e212 = waves;
    body = ((_e197 * smoothstep(0f, 0.2f, ((_e198 - _e200) + (0.3f * (_e206 - 0.5f))))) * (0.5f + _e212));
    let _e216 = (*q_2)[0u];
    let _e219 = (*q_2)[0u];
    let _e222 = (*q_2)[1u];
    param_20 = vec2<f32>((_e219 * 2f), (_e222 * 2.2f));
    let _e225 = noise((&param_20));
    rx = ((_e216 * 5f) + (0.8f * (_e225 - 0.5f)));
    let _e229 = rx;
    lane = floor(_e229);
    let _e231 = lane;
    param_21 = vec2<f32>(_e231, 2f);
    let _e233 = gl_hash((&param_21));
    w = mix(0.18f, 0.32f, _e233);
    let _e235 = rx;
    let _e238 = lane;
    param_22 = vec2<f32>(_e238, 5f);
    let _e240 = gl_hash((&param_22));
    let _e244 = w;
    x = (((fract(_e235) - 0.5f) - (0.2f * (_e240 - 0.5f))) / _e244);
    let _e246 = x;
    let _e247 = x;
    bump = max(0f, (1f - (_e246 * _e247)));
    let _e251 = lane;
    param_23 = vec2<f32>(_e251, 4f);
    let _e253 = gl_hash((&param_23));
    let _e255 = bump;
    let _e257 = bump;
    let _e259 = level;
    let _e261 = level;
    let _e263 = (*q_2)[1u];
    let _e264 = lane;
    let _e265 = (*p_2);
    param_24 = vec2<f32>(_e264, (_e265 * 4f));
    let _e268 = noise((&param_24));
    let _e274 = (*q_2)[1u];
    let _e276 = lane;
    param_25 = vec2<f32>(_e276, 6f);
    let _e278 = gl_hash((&param_25));
    rivulet = ((((step(0.65f, _e253) * _e255) * _e257) * smoothstep((_e259 - 0.6f), _e261, (_e263 + (0.3f * _e268)))) * (1f - smoothstep(0f, 0.05f, ((_e274 - 0.35f) - (0.7f * _e278)))));
    let _e284 = (*p_2);
    slide = smoothstep(0.5f, 1f, _e284);
    let _e287 = (*q_2)[1u];
    let _e288 = slide;
    let _e291 = lane;
    param_26 = vec2<f32>(_e291, 9f);
    let _e293 = gl_hash((&param_26));
    tail = smoothstep(0f, 0.2f, ((_e287 - mix(1.25f, -0.6f, _e288)) - (0.3f * _e293)));
    let _e297 = (*q_2);
    let _e298 = slide;
    let _e300 = slide;
    param_27 = (_e297 + vec2<f32>(0f, ((1.3f * _e298) * _e300)));
    param_28 = 11f;
    param_29 = 0.3f;
    param_30 = 5f;
    let _e304 = beads((&param_27), (&param_28), (&param_29), (&param_30));
    let _e305 = level;
    let _e307 = level;
    let _e310 = (*q_2)[1u];
    bead = (_e304 * smoothstep((_e305 - 0.1f), (_e307 + 0.1f), _e310));
    let _e313 = sheet;
    let _e314 = rivulet;
    let _e316 = tail;
    let _e319 = bead;
    let _e323 = (*p_2);
    left = ((_e313 * max(((0.12f * _e314) * (1f - _e316)), (0.9f * _e319))) * (1f - smoothstep(0.75f, 1f, _e323)));
    let _e327 = body;
    let _e328 = left;
    let _e330 = spray;
    return max(max(_e327, _e328), _e330);
}

fn gl_transition(uv_3: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p_3: f32;
    var q_3: vec2<f32>;
    var e: f32;
    var h: f32;
    var param_31: vec2<f32>;
    var param_32: f32;
    var n: vec2<f32>;
    var param_33: vec2<f32>;
    var param_34: f32;
    var param_35: vec2<f32>;
    var param_36: f32;
    var g: f32;
    var flow: f32;
    var param_37: vec2<f32>;
    var swap_1: f32;
    var param_38: vec2<f32>;
    var st: vec2<f32>;
    var b: f32;
    var col: vec4<f32>;
    var param_39: vec2<f32>;
    var param_40: f32;
    var param_41: vec2<f32>;
    var param_42: f32;
    var param_43: vec2<f32>;
    var param_44: f32;
    var param_45: vec2<f32>;
    var param_46: f32;
    var param_47: vec2<f32>;
    var param_48: f32;
    var nn: vec3<f32>;
    var spec: f32;
    var rim: f32;
    var c_1: vec3<f32>;

    let _e121 = uniforms.progress;
    p_3 = _e121;
    let _e123 = (*uv_3)[0u];
    let _e125 = uniforms.ratio;
    let _e128 = (*uv_3)[1u];
    q_3 = vec2<f32>((_e123 * _e125), _e128);
    e = 0.003f;
    let _e130 = q_3;
    param_31 = _e130;
    let _e131 = p_3;
    param_32 = _e131;
    let _e132 = water((&param_31), (&param_32));
    h = _e132;
    let _e133 = q_3;
    let _e134 = e;
    param_33 = (_e133 + vec2<f32>(_e134, 0f));
    let _e137 = p_3;
    param_34 = _e137;
    let _e138 = water((&param_33), (&param_34));
    let _e139 = h;
    let _e141 = q_3;
    let _e142 = e;
    param_35 = (_e141 + vec2<f32>(0f, _e142));
    let _e145 = p_3;
    param_36 = _e145;
    let _e146 = water((&param_35), (&param_36));
    let _e147 = h;
    let _e150 = e;
    n = (vec2<f32>((_e138 - _e139), (_e146 - _e147)) / vec2(_e150));
    let _e153 = n;
    g = length(_e153);
    let _e155 = g;
    let _e156 = g;
    let _e161 = n;
    n = (_e161 / vec2(sqrt((1f + ((_e155 * _e156) / 25f)))));
    let _e164 = q_3;
    let _e166 = p_3;
    param_37 = ((_e164 * vec2<f32>(4f, 2.5f)) + vec2<f32>(0f, (_e166 * 6f)));
    let _e170 = noise((&param_37));
    flow = _e170;
    let _e171 = p_3;
    let _e173 = q_3;
    param_38 = _e173;
    let _e174 = across((&param_38));
    let _e177 = flow;
    swap_1 = smoothstep(0f, 1f, ((((_e171 - 0.16f) - (0.12f * _e174)) + (0.3f * (_e177 - 0.5f))) / 0.1f));
    let _e183 = (*uv_3);
    let _e184 = n;
    let _e187 = uniforms.refraction;
    st = (_e183 - ((_e184 * 0.012f) * _e187));
    let _e191 = uniforms.refraction;
    let _e193 = h;
    b = ((0.01f * _e191) * min(_e193, 1f));
    let _e196 = st;
    param_39 = _e196;
    let _e197 = swap_1;
    param_40 = _e197;
    let _e198 = scene((&param_39), (&param_40));
    let _e200 = st;
    let _e201 = b;
    let _e202 = b;
    param_41 = (_e200 + vec2<f32>(_e201, (0.3f * _e202)));
    let _e206 = swap_1;
    param_42 = _e206;
    let _e207 = scene((&param_41), (&param_42));
    let _e208 = st;
    let _e209 = b;
    let _e210 = b;
    param_43 = (_e208 - vec2<f32>(_e209, (0.3f * _e210)));
    let _e214 = swap_1;
    param_44 = _e214;
    let _e215 = scene((&param_43), (&param_44));
    let _e217 = st;
    let _e218 = b;
    let _e220 = b;
    param_45 = (_e217 + vec2<f32>((-0.3f * _e218), _e220));
    let _e223 = swap_1;
    param_46 = _e223;
    let _e224 = scene((&param_45), (&param_46));
    let _e226 = st;
    let _e227 = b;
    let _e229 = b;
    param_47 = (_e226 - vec2<f32>((-0.3f * _e227), _e229));
    let _e232 = swap_1;
    param_48 = _e232;
    let _e233 = scene((&param_47), (&param_48));
    col = ((_e198 * 0.28f) + ((((_e207 + _e215) + _e224) + _e233) * 0.18f));
    let _e237 = n;
    let _e239 = (-(_e237) * 0.15f);
    nn = normalize(vec3<f32>(_e239.x, _e239.y, 1f));
    let _e244 = nn;
    let _e248 = h;
    spec = (pow(max(0f, dot(_e244, vec3<f32>(-0.27244598f, 0.31785363f, 0.90815324f))), 60f) * smoothstep(0f, 0.1f, _e248));
    let _e251 = g;
    let _e253 = h;
    rim = (smoothstep(12f, 30f, _e251) * smoothstep(0f, 0.05f, _e253));
    let _e256 = col;
    let _e258 = h;
    let _e262 = rim;
    let _e266 = h;
    let _e269 = spec;
    c_1 = ((_e256.xyz * ((1f + (0.06f * min(_e258, 1.5f))) - (0.2f * _e262))) + (vec3<f32>(0.9f, 0.96f, 1f) * ((0.05f * min(_e266, 1f)) + (0.6f * _e269))));
    let _e274 = c_1;
    let _e276 = min(_e274, vec3(1f));
    let _e278 = col[3u];
    return vec4<f32>(_e276.x, _e276.y, _e276.z, _e278);
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.refraction = params.refraction;
    uniforms.cling = params.cling;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
