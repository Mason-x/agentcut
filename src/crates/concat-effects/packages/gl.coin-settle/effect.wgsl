// Adapted from gl-transitions@3.7.0 (CoinSettle)
struct Params {
    whirls: f32,
    twist: f32,
    shading: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    whirls: f32,
    twist: f32,
    shading: f32,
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

fn nonZero(x: ptr<function, f32>) -> f32 {
    var local: f32;

    let _e54 = (*x);
    if (_e54 < 0f) {
        let _e56 = (*x);
        local = min(_e56, -0.00001f);
    } else {
        let _e58 = (*x);
        local = max(_e58, 0.00001f);
    }
    let _e60 = local;
    return _e60;
}

fn rotAxis(v: ptr<function, vec3<f32>>, a: ptr<function, vec3<f32>>, t: ptr<function, f32>) -> vec3<f32> {
    let _e55 = (*v);
    let _e56 = (*t);
    let _e59 = (*a);
    let _e60 = (*v);
    let _e62 = (*t);
    let _e66 = (*a);
    let _e67 = (*a);
    let _e68 = (*v);
    let _e71 = (*t);
    return (((_e55 * cos(_e56)) + (cross(_e59, _e60) * sin(_e62))) + ((_e66 * dot(_e67, _e68)) * (1f - cos(_e71))));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var s: f32;
    var tilt: f32;
    var phi: f32;
    var psi: f32;
    var axis: vec3<f32>;
    var e1_: vec3<f32>;
    var param: vec3<f32>;
    var param_1: vec3<f32>;
    var param_2: f32;
    var e2_: vec3<f32>;
    var param_3: vec3<f32>;
    var param_4: vec3<f32>;
    var param_5: f32;
    var n: vec3<f32>;
    var sc: f32;
    var hs: vec2<f32>;
    var h: f32;
    var C: vec3<f32>;
    var p: vec2<f32>;
    var d: vec3<f32>;
    var dn: f32;
    var param_6: f32;
    var t_1: f32;
    var g: vec3<f32>;
    var q: vec2<f32>;
    var eq: vec2<f32>;
    var g1_: vec2<f32>;
    var g2_: vec2<f32>;
    var ex: vec2<f32>;
    var m: f32;
    var L: vec3<f32>;
    var P: vec3<f32>;
    var ln: f32;
    var ts: f32;
    var param_7: f32;
    var gs: vec3<f32>;
    var es: vec2<f32>;
    var soft: f32;
    var shadow: f32;
    var bg: vec4<f32>;
    var param_8: vec2<f32>;
    var img: vec4<f32>;
    var param_9: vec2<f32>;
    var lit: f32;
    var spec: f32;
    var rim: vec2<f32>;

    let _e100 = uniforms.progress;
    s = (1f - _e100);
    let _e102 = s;
    tilt = (1.5707964f * pow(_e102, 1.2f));
    let _e106 = uniforms.whirls;
    let _e108 = s;
    phi = ((((6.2831855f * _e106) * (1.0198039f - sqrt((_e108 + 0.04f)))) / 0.8198039f) - 0.4f);
    let _e116 = uniforms.twist;
    let _e117 = s;
    let _e119 = s;
    psi = ((_e116 * _e117) * _e119);
    let _e121 = phi;
    let _e124 = phi;
    axis = vec3<f32>(-(sin(_e121)), cos(_e124), 0f);
    let _e127 = psi;
    let _e129 = psi;
    param = vec3<f32>(cos(_e127), sin(_e129), 0f);
    let _e132 = axis;
    param_1 = _e132;
    let _e133 = tilt;
    param_2 = _e133;
    let _e134 = rotAxis((&param), (&param_1), (&param_2));
    e1_ = _e134;
    let _e135 = psi;
    let _e138 = psi;
    param_3 = vec3<f32>(-(sin(_e135)), cos(_e138), 0f);
    let _e141 = axis;
    param_4 = _e141;
    let _e142 = tilt;
    param_5 = _e142;
    let _e143 = rotAxis((&param_3), (&param_4), (&param_5));
    e2_ = _e143;
    let _e144 = e1_;
    let _e145 = e2_;
    n = cross(_e144, _e145);
    let _e147 = tilt;
    sc = mix(1f, 0.72f, (1f - cos(_e147)));
    let _e152 = uniforms.ratio;
    let _e155 = sc;
    hs = (vec2<f32>((0.5f * _e152), 0.5f) * _e155);
    let _e158 = hs[0u];
    let _e160 = e1_[2u];
    let _e164 = hs[1u];
    let _e166 = e2_[2u];
    h = (abs((_e158 * _e160)) + abs((_e164 * _e166)));
    let _e170 = h;
    C = vec3<f32>(0f, 0f, -(_e170));
    let _e174 = (*uv_2)[0u];
    let _e177 = uniforms.ratio;
    let _e180 = (*uv_2)[1u];
    p = vec2<f32>(((_e174 - 0.5f) * _e177), (_e180 - 0.5f));
    let _e183 = p;
    d = vec3<f32>(_e183.x, _e183.y, 6f);
    let _e187 = d;
    let _e188 = n;
    param_6 = dot(_e187, _e188);
    let _e190 = nonZero((&param_6));
    dn = _e190;
    let _e191 = h;
    let _e194 = n[2u];
    let _e196 = dn;
    t_1 = (((6f - _e191) * _e194) / _e196);
    let _e198 = d;
    let _e199 = t_1;
    let _e202 = C;
    g = ((vec3<f32>(0f, 0f, -6f) + (_e198 * _e199)) - _e202);
    let _e204 = g;
    let _e205 = e1_;
    let _e207 = g;
    let _e208 = e2_;
    q = vec2<f32>(dot(_e204, _e205), dot(_e207, _e208));
    let _e211 = q;
    let _e213 = hs;
    eq = (abs(_e211) - _e213);
    let _e215 = t_1;
    let _e216 = e1_;
    let _e218 = d;
    let _e219 = e1_;
    let _e221 = dn;
    let _e223 = n;
    g1_ = ((_e216.xy - (_e223.xy * (dot(_e218, _e219) / _e221))) * _e215);
    let _e228 = t_1;
    let _e229 = e2_;
    let _e231 = d;
    let _e232 = e2_;
    let _e234 = dn;
    let _e236 = n;
    g2_ = ((_e229.xy - (_e236.xy * (dot(_e231, _e232) / _e234))) * _e228);
    let _e241 = eq;
    let _e242 = g1_;
    let _e244 = g2_;
    ex = (_e241 / clamp(vec2<f32>(length(_e242), length(_e244)), vec2(0.001f), vec2(40f)));
    let _e252 = ex[0u];
    let _e254 = ex[1u];
    m = (1f - smoothstep(0f, 0.0015f, max(_e252, _e254)));
    let _e259 = n[2u];
    let _e262 = m;
    m = (_e262 * smoothstep(0.001f, 0.02f, abs(_e259)));
    L = vec3<f32>(-0.33686078f, 0.42107597f, -0.84215194f);
    let _e264 = p;
    P = vec3<f32>(_e264.x, _e264.y, 0f);
    let _e268 = L;
    let _e269 = n;
    ln = dot(_e268, _e269);
    let _e271 = C;
    let _e272 = P;
    let _e274 = n;
    let _e276 = ln;
    param_7 = _e276;
    let _e277 = nonZero((&param_7));
    ts = (dot((_e271 - _e272), _e274) / _e277);
    let _e279 = P;
    let _e280 = L;
    let _e281 = ts;
    let _e284 = C;
    gs = ((_e279 + (_e280 * _e281)) - _e284);
    let _e286 = gs;
    let _e287 = e1_;
    let _e289 = gs;
    let _e290 = e2_;
    let _e294 = hs;
    es = (abs(vec2<f32>(dot(_e286, _e287), dot(_e289, _e290))) - _e294);
    let _e296 = ts;
    soft = (0.01f + (0.15f * clamp(_e296, 0f, 2f)));
    let _e300 = soft;
    let _e302 = soft;
    let _e304 = es[0u];
    let _e306 = es[1u];
    let _e310 = h;
    let _e314 = uniforms.progress;
    let _e317 = ts;
    shadow = ((((1f - smoothstep(-(_e300), _e302, max(_e304, _e306))) * smoothstep(0f, 0.15f, _e310)) * smoothstep(0f, 0.06f, _e314)) * smoothstep(0f, 0.02f, _e317));
    let _e320 = ln;
    let _e323 = shadow;
    shadow = (_e323 * smoothstep(0.03f, 0.15f, abs(_e320)));
    let _e325 = (*uv_2);
    param_8 = _e325;
    let _e326 = getFromColor((&param_8));
    bg = _e326;
    let _e328 = uniforms.shading;
    let _e330 = shadow;
    let _e333 = bg;
    let _e335 = (_e333.xyz * (1f - ((0.6f * _e328) * _e330)));
    bg[0u] = _e335.x;
    bg[1u] = _e335.y;
    bg[2u] = _e335.z;
    let _e343 = q[0u];
    let _e345 = uniforms.ratio;
    let _e348 = q[1u];
    let _e350 = sc;
    param_9 = clamp(((vec2<f32>((_e343 / _e345), _e348) / vec2(_e350)) + vec2(0.5f)), vec2(0f), vec2(1f));
    let _e358 = getToColor((&param_9));
    img = _e358;
    let _e360 = L[2u];
    let _e361 = n;
    let _e362 = L;
    lit = (_e360 - dot(_e361, _e362));
    let _e365 = n;
    let _e366 = L;
    let _e373 = tilt;
    spec = (pow(max(-(dot(_e365, normalize((_e366 + vec3<f32>(0f, 0f, -1f))))), 0f), 30f) * sin(_e373));
    let _e377 = hs[1u];
    let _e379 = eq;
    rim = (vec2(1f) - smoothstep(vec2(0f), vec2((0.025f * _e377)), -(_e379)));
    let _e386 = img;
    let _e389 = uniforms.shading;
    let _e390 = lit;
    let _e397 = uniforms.shading;
    let _e398 = spec;
    let _e400 = tilt;
    let _e404 = rim[0u];
    let _e406 = rim[1u];
    let _e412 = ((_e386.xyz * (1f + (_e389 * max((1.2f * _e390), -0.45f)))) + vec3((_e397 * ((0.3f * _e398) + ((0.25f * sin(_e400)) * max(_e404, _e406))))));
    img[0u] = _e412.x;
    img[1u] = _e412.y;
    img[2u] = _e412.z;
    let _e419 = bg;
    let _e420 = img;
    let _e421 = m;
    return mix(_e419, _e420, vec4(_e421));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.whirls = params.whirls;
    uniforms.twist = params.twist;
    uniforms.shading = params.shading;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
