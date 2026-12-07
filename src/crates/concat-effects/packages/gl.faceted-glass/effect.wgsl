// Adapted from gl-transitions@3.7.0 (FacetedGlass)
struct Params {
    facets: f32,
    refraction: f32,
    bevel: f32,
    highlight: vec4<f32>,
    seed: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    facets: f32,
    refraction: f32,
    bevel: f32,
    highlight: vec4<f32>,
    seed: f32,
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
    let _e57 = (*v);
    let _e58 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e57 - (floor((_e57 / _e58)) * _e58)))));
}

fn hash22(p: ptr<function, vec2<f32>>) -> vec2<f32> {
    var p3_: vec3<f32>;

    let _e58 = (*p);
    p3_ = fract((_e58.xyx * vec3<f32>(0.1031f, 0.103f, 0.0973f)));
    let _e62 = p3_;
    let _e63 = p3_;
    let _e68 = p3_;
    p3_ = (_e68 + vec3(dot(_e62, (_e63.yzx + vec3(33.33f)))));
    let _e71 = p3_;
    let _e73 = p3_;
    let _e76 = p3_;
    return fract(((_e71.xx + _e73.yz) * _e76.zy));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var h: f32;
    var amount: f32;
    var n: f32;
    var aspect: vec2<f32>;
    var p_1: vec2<f32>;
    var i: vec2<f32>;
    var f: vec2<f32>;
    var offset: vec2<f32>;
    var bw: f32;
    var mg: vec2<f32>;
    var mr: vec2<f32>;
    var md: f32;
    var y: i32;
    var x: i32;
    var g: vec2<f32>;
    var r: vec2<f32>;
    var param: vec2<f32>;
    var d: f32;
    var edge: f32;
    var normal: vec2<f32>;
    var y_1: i32;
    var x_1: i32;
    var g_1: vec2<f32>;
    var r_1: vec2<f32>;
    var param_1: vec2<f32>;
    var dr: vec2<f32>;
    var dn: vec2<f32>;
    var e: f32;
    var w: f32;
    var nl: f32;
    var local: vec2<f32>;
    var id: vec2<f32>;
    var h1_: vec2<f32>;
    var param_2: vec2<f32>;
    var h2_: vec2<f32>;
    var param_3: vec2<f32>;
    var h3_: vec2<f32>;
    var param_4: vec2<f32>;
    var angle: f32;
    var dir: vec2<f32>;
    var shift: vec2<f32>;
    var zoom: f32;
    var tilt: f32;
    var q: vec2<f32>;
    var view: vec2<f32>;
    var bv: f32;
    var bend: vec2<f32>;
    var start: f32;
    var m: f32;
    var d_1: vec2<f32>;
    var s: vec2<f32>;
    var ca: vec4<f32>;
    var param_5: vec2<f32>;
    var param_6: vec2<f32>;
    var cb: vec4<f32>;
    var param_7: vec2<f32>;
    var param_8: vec2<f32>;
    var c: vec4<f32>;
    var light: vec2<f32>;
    var slope: vec2<f32>;
    var facetLight: f32;
    var lit: f32;
    var k: f32;
    var glow: f32;
    var shade: f32;
    var turn: f32;
    var seam: f32;
    var local_1: vec4<f32>;

    let _e126 = uniforms.progress;
    h = (1f - abs(((2f * _e126) - 1f)));
    let _e131 = h;
    let _e132 = h;
    let _e134 = h;
    amount = ((_e131 * _e132) * (3f - (2f * _e134)));
    let _e139 = uniforms.facets;
    n = max(_e139, 1f);
    let _e142 = uniforms.ratio;
    aspect = vec2<f32>(_e142, 1f);
    let _e144 = (*uv_2);
    let _e145 = aspect;
    let _e147 = n;
    p_1 = ((_e144 * _e145) * _e147);
    let _e149 = p_1;
    i = floor(_e149);
    let _e151 = p_1;
    let _e152 = i;
    f = (_e151 - _e152);
    let _e155 = uniforms.seed;
    offset = (vec2<f32>(17.31f, 41.97f) * _e155);
    let _e157 = amount;
    bw = (0.18f * _e157);
    mg = vec2<f32>(0f, 0f);
    mr = vec2<f32>(0f, 0f);
    md = 8f;
    y = -1i;
    loop {
        let _e159 = y;
        if (_e159 <= 1i) {
            x = -1i;
            loop {
                let _e161 = x;
                if (_e161 <= 1i) {
                    let _e163 = x;
                    let _e165 = y;
                    g = vec2<f32>(f32(_e163), f32(_e165));
                    let _e168 = g;
                    let _e171 = i;
                    let _e172 = g;
                    let _e174 = offset;
                    param = ((_e171 + _e172) + _e174);
                    let _e176 = hash22((&param));
                    let _e179 = f;
                    r = (((_e168 + vec2(0.1f)) + (_e176 * 0.8f)) - _e179);
                    let _e181 = r;
                    let _e182 = r;
                    d = dot(_e181, _e182);
                    let _e184 = d;
                    let _e185 = md;
                    if (_e184 < _e185) {
                        let _e187 = d;
                        md = _e187;
                        let _e188 = r;
                        mr = _e188;
                        let _e189 = g;
                        mg = _e189;
                    }
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e190 = x;
                    x = (_e190 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e192 = y;
            y = (_e192 + 1i);
        }
    }
    edge = 8f;
    normal = vec2<f32>(0f, 0f);
    y_1 = -2i;
    loop {
        let _e194 = y_1;
        if (_e194 <= 2i) {
            x_1 = -2i;
            loop {
                let _e196 = x_1;
                if (_e196 <= 2i) {
                    let _e198 = mg;
                    let _e199 = x_1;
                    let _e201 = y_1;
                    g_1 = (_e198 + vec2<f32>(f32(_e199), f32(_e201)));
                    let _e205 = g_1;
                    let _e208 = i;
                    let _e209 = g_1;
                    let _e211 = offset;
                    param_1 = ((_e208 + _e209) + _e211);
                    let _e213 = hash22((&param_1));
                    let _e216 = f;
                    r_1 = (((_e205 + vec2(0.1f)) + (_e213 * 0.8f)) - _e216);
                    let _e218 = r_1;
                    let _e219 = mr;
                    dr = (_e218 - _e219);
                    let _e221 = dr;
                    let _e222 = dr;
                    if (dot(_e221, _e222) > 0.00001f) {
                        let _e225 = dr;
                        dn = normalize(_e225);
                        let _e227 = mr;
                        let _e228 = r_1;
                        let _e231 = dn;
                        e = dot(((_e227 + _e228) * 0.5f), _e231);
                        let _e233 = edge;
                        let _e234 = e;
                        edge = min(_e233, _e234);
                        let _e236 = e;
                        let _e237 = bw;
                        w = max((1f - (_e236 / _e237)), 0f);
                        let _e241 = dn;
                        let _e242 = w;
                        let _e244 = w;
                        let _e246 = normal;
                        normal = (_e246 + ((_e241 * _e242) * _e244));
                    }
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e248 = x_1;
                    x_1 = (_e248 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e250 = y_1;
            y_1 = (_e250 + 1i);
        }
    }
    let _e252 = normal;
    nl = length(_e252);
    let _e254 = nl;
    if (_e254 > 0f) {
        let _e256 = normal;
        let _e257 = nl;
        local = (_e256 / vec2(_e257));
    } else {
        local = vec2<f32>(0f, 0f);
    }
    let _e260 = local;
    normal = _e260;
    let _e261 = i;
    let _e262 = mg;
    let _e264 = offset;
    id = ((_e261 + _e262) + _e264);
    let _e266 = id;
    param_2 = (_e266 + vec2(31.7f));
    let _e269 = hash22((&param_2));
    h1_ = _e269;
    let _e270 = id;
    param_3 = (_e270 + vec2(59.3f));
    let _e273 = hash22((&param_3));
    h2_ = _e273;
    let _e274 = id;
    param_4 = (_e274 + vec2(97.1f));
    let _e277 = hash22((&param_4));
    h3_ = _e277;
    let _e279 = h1_[0u];
    angle = (6.2831855f * _e279);
    let _e281 = angle;
    let _e283 = angle;
    dir = vec2<f32>(cos(_e281), sin(_e283));
    let _e286 = dir;
    let _e288 = h1_[1u];
    let _e293 = uniforms.refraction;
    shift = ((_e286 * (0.4f + (0.6f * _e288))) * _e293);
    let _e296 = h2_[0u];
    let _e300 = uniforms.refraction;
    zoom = (((_e296 - 0.5f) * 6f) * _e300);
    let _e303 = h2_[1u];
    let _e307 = uniforms.refraction;
    tilt = (((_e303 - 0.5f) * 2f) * _e307);
    let _e309 = mr;
    let _e311 = n;
    q = (-(_e309) / vec2(_e311));
    let _e314 = q;
    let _e316 = zoom;
    let _e319 = q[1u];
    let _e322 = q[0u];
    let _e324 = tilt;
    let _e328 = q;
    let _e329 = tilt;
    view = (((-(_e314) * _e316) + (vec2<f32>(-(_e319), _e322) * sin(_e324))) + (_e328 * (cos(_e329) - 1f)));
    let _e334 = bw;
    let _e335 = edge;
    bv = (1f - smoothstep(0f, _e334, _e335));
    let _e338 = bv;
    let _e339 = bv;
    bv = (_e339 * _e338);
    let _e341 = normal;
    let _e342 = bv;
    let _e346 = uniforms.refraction;
    bend = (((_e341 * _e342) * 0.4f) * _e346);
    let _e349 = h3_[0u];
    start = (0.15f + (0.5f * _e349));
    let _e352 = start;
    let _e353 = start;
    let _e356 = uniforms.progress;
    m = smoothstep(_e352, (_e353 + 0.2f), _e356);
    let _e358 = amount;
    let _e359 = view;
    let _e360 = bend;
    d_1 = ((_e359 + _e360) * _e358);
    let _e363 = amount;
    let _e364 = shift;
    s = (_e364 * _e363);
    let _e366 = (*uv_2);
    let _e367 = s;
    let _e368 = d_1;
    let _e370 = aspect;
    param_5 = (_e366 + ((_e367 + _e368) / _e370));
    let _e373 = mirror((&param_5));
    param_6 = _e373;
    let _e374 = getFromColor((&param_6));
    ca = _e374;
    let _e375 = (*uv_2);
    let _e376 = d_1;
    let _e377 = s;
    let _e379 = aspect;
    param_7 = (_e375 + ((_e376 - _e377) / _e379));
    let _e382 = mirror((&param_7));
    param_8 = _e382;
    let _e383 = getToColor((&param_8));
    cb = _e383;
    let _e384 = ca;
    let _e387 = ca[3u];
    let _e388 = (_e384.xyz * _e387);
    let _e390 = ca[3u];
    let _e395 = cb;
    let _e398 = cb[3u];
    let _e399 = (_e395.xyz * _e398);
    let _e401 = cb[3u];
    let _e406 = m;
    c = mix(vec4<f32>(_e388.x, _e388.y, _e388.z, _e390), vec4<f32>(_e399.x, _e399.y, _e399.z, _e401), vec4(_e406));
    light = vec2<f32>(-0.6f, 0.8f);
    let _e409 = dir;
    let _e411 = h1_[1u];
    slope = (_e409 * (0.4f + (0.6f * _e411)));
    let _e415 = amount;
    let _e417 = slope;
    let _e418 = light;
    facetLight = ((0.12f * _e415) * dot(_e417, _e418));
    let _e421 = normal;
    let _e422 = light;
    lit = dot(_e421, _e422);
    let _e425 = uniforms.bevel;
    k = clamp(_e425, 0f, 1f);
    let _e427 = k;
    let _e428 = bv;
    let _e430 = lit;
    let _e434 = amount;
    glow = ((((_e427 * _e428) * max(_e430, 0f)) * 1.1f) * _e434);
    let _e436 = k;
    let _e437 = bv;
    let _e439 = lit;
    let _e444 = amount;
    shade = ((((_e436 * _e437) * max(-(_e439), 0f)) * 0.6f) * _e444);
    let _e446 = m;
    turn = sin((3.1415927f * _e446));
    let _e449 = k;
    let _e451 = amount;
    let _e453 = turn;
    let _e455 = turn;
    let _e457 = glow;
    glow = (_e457 + ((((_e449 * 0.15f) * _e451) * _e453) * _e455));
    let _e459 = amount;
    let _e461 = edge;
    let _e462 = n;
    seam = ((0.6f * _e459) * (1f - smoothstep(0f, 0.003f, ((_e461 / _e462) - 0.00075f))));
    let _e468 = facetLight;
    let _e470 = shade;
    let _e473 = seam;
    let _e476 = c;
    let _e478 = (_e476.xyz * (((1f + _e468) * (1f - _e470)) * (1f - _e473)));
    c[0u] = _e478.x;
    c[1u] = _e478.y;
    c[2u] = _e478.z;
    let _e486 = uniforms.highlight;
    let _e490 = uniforms.highlight[3u];
    let _e492 = glow;
    let _e495 = c[3u];
    let _e497 = c;
    let _e499 = (_e497.xyz + (((_e486.xyz * _e490) * _e492) * _e495));
    c[0u] = _e499.x;
    c[1u] = _e499.y;
    c[2u] = _e499.z;
    let _e507 = c[3u];
    if (_e507 > 0f) {
        let _e509 = c;
        let _e512 = c[3u];
        let _e517 = clamp((_e509.xyz / vec3(_e512)), vec3(0f), vec3(1f));
        let _e519 = c[3u];
        local_1 = vec4<f32>(_e517.x, _e517.y, _e517.z, _e519);
    } else {
        local_1 = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e524 = local_1;
    return _e524;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.facets = params.facets;
    uniforms.refraction = params.refraction;
    uniforms.bevel = params.bevel;
    uniforms.highlight = params.highlight;
    uniforms.seed = params.seed;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
