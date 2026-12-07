// Adapted from gl-transitions@3.7.0 (EuclidSquares)
struct Params {
    glide: f32,
    vividness: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    glide: f32,
    vividness: f32,
}

var<private> uniforms: GlUniforms;


fn vivid(c: ptr<function, vec4<f32>>, k: ptr<function, f32>) -> vec4<f32> {
    var g: f32;

    let _e60 = (*c);
    g = dot(_e60.xyz, vec3<f32>(0.333f, 0.333f, 0.333f));
    let _e63 = g;
    let _e64 = (*c);
    let _e66 = g;
    let _e70 = uniforms.vividness;
    let _e71 = (*k);
    let _e79 = clamp((vec3(_e63) + ((_e64.xyz - vec3(_e66)) * (1f + (_e70 * _e71)))), vec3(0f), vec3(1f));
    let _e81 = (*c)[3u];
    return vec4<f32>(_e79.x, _e79.y, _e79.z, _e81);
}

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

fn paint(uv_2: ptr<function, vec2<f32>>, c_1: ptr<function, vec2<f32>>, r: ptr<function, vec2<f32>>, k_1: ptr<function, f32>, incoming: ptr<function, bool>) -> vec4<f32> {
    var acc: vec4<f32>;
    var total: f32;
    var i: i32;
    var o: vec2<f32>;
    var q: vec2<f32>;
    var t: vec4<f32>;
    var local: vec4<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var w: f32;
    var param_2: vec4<f32>;
    var param_3: f32;

    acc = vec4<f32>(0f, 0f, 0f, 0f);
    total = 0f;
    let _e74 = (*k_1);
    let _e76 = (*r);
    (*r) = (_e76 * smoothstep(0.6f, 1f, _e74));
    i = 0i;
    loop {
        let _e78 = i;
        if (_e78 < 8i) {
            let _e80 = i;
            o = (fract((vec2<f32>(0.754878f, 0.56984f) * (f32(_e80) + 0.5f))) - vec2(0.5f));
            let _e87 = (*uv_2);
            let _e88 = (*c_1);
            let _e89 = o;
            let _e90 = (*r);
            let _e93 = (*k_1);
            q = mix(_e87, (_e88 + (_e89 * _e90)), vec2(_e93));
            let _e96 = (*incoming);
            if _e96 {
                let _e97 = q;
                param = _e97;
                let _e98 = getToColor((&param));
                local = _e98;
            } else {
                let _e99 = q;
                param_1 = _e99;
                let _e100 = getFromColor((&param_1));
                local = _e100;
            }
            let _e101 = local;
            t = _e101;
            let _e103 = t[0u];
            let _e105 = t[1u];
            let _e107 = t[2u];
            let _e112 = t[0u];
            let _e114 = t[1u];
            let _e116 = t[2u];
            w = ((0.15f + max(_e103, max(_e105, _e107))) - min(_e112, min(_e114, _e116)));
            let _e120 = t;
            let _e123 = t[3u];
            let _e124 = (_e120.xyz * _e123);
            let _e126 = t[3u];
            let _e131 = w;
            let _e133 = acc;
            acc = (_e133 + (vec4<f32>(_e124.x, _e124.y, _e124.z, _e126) * _e131));
            let _e135 = w;
            let _e136 = total;
            total = (_e136 + _e135);
            continue;
        } else {
            break;
        }
        continuing {
            let _e138 = i;
            i = (_e138 + 1i);
        }
    }
    let _e140 = acc;
    let _e143 = acc[3u];
    let _e146 = (_e140.xyz / vec3(max(_e143, 0.00001f)));
    let _e148 = acc[3u];
    let _e149 = total;
    param_2 = vec4<f32>(_e146.x, _e146.y, _e146.z, (_e148 / _e149));
    let _e155 = (*k_1);
    param_3 = _e155;
    let _e156 = vivid((&param_2), (&param_3));
    return _e156;
}

fn squareAt(uv_3: ptr<function, vec2<f32>>) -> vec4<f32> {
    var a: vec2<f32>;
    var tall: bool;
    var L: vec2<f32>;
    var local_1: vec2<f32>;
    var P: vec2<f32>;
    var local_2: vec2<f32>;
    var t_1: f32;
    var x0_: f32;
    var side: f32;
    var org: vec2<f32>;
    var C: vec2<f32>;
    var s: vec2<f32>;
    var wh: vec2<f32>;
    var p: vec2<f32>;
    var o_1: vec2<f32>;
    var size: f32;
    var i_1: i32;
    var wide: bool;
    var m: f32;
    var n: f32;
    var local_3: f32;
    var k_2: f32;
    var local_4: f32;
    var dir: vec2<f32>;
    var c_2: vec2<f32>;
    var loc: vec2<f32>;
    var big: f32;
    var open: f32;
    var fresh: bool;
    var k_3: f32;
    var local_5: f32;
    var col: vec4<f32>;
    var param_4: vec2<f32>;
    var param_5: vec2<f32>;
    var param_6: vec2<f32>;
    var param_7: f32;
    var param_8: bool;

    let _e96 = uniforms.ratio;
    a = vec2<f32>(_e96, 1f);
    let _e99 = uniforms.ratio;
    tall = (_e99 < 1f);
    let _e101 = tall;
    if _e101 {
        let _e102 = a;
        local_1 = _e102.yx;
    } else {
        let _e104 = a;
        local_1 = _e104;
    }
    let _e105 = local_1;
    L = _e105;
    let _e106 = tall;
    if _e106 {
        let _e107 = (*uv_3);
        let _e108 = a;
        local_2 = (_e107 * _e108).yx;
    } else {
        let _e111 = (*uv_3);
        let _e112 = a;
        local_2 = (_e111 * _e112);
    }
    let _e114 = local_2;
    P = _e114;
    let _e116 = uniforms.progress;
    let _e118 = uniforms.glide;
    t_1 = mix(0.5f, _e116, _e118);
    let _e121 = L[0u];
    let _e122 = t_1;
    x0_ = (_e121 * (0.5f + (0.2f * sin(((3f * _e122) - 0.5f)))));
    let _e129 = x0_;
    let _e131 = P[0u];
    side = step(_e129, _e131);
    let _e133 = side;
    let _e134 = x0_;
    org = vec2<f32>((_e133 * _e134), 0f);
    let _e137 = x0_;
    let _e139 = L[0u];
    let _e140 = x0_;
    let _e142 = side;
    L[0u] = mix(_e137, (_e139 - _e140), _e142);
    let _e145 = L;
    let _e146 = t_1;
    let _e149 = side;
    let _e153 = t_1;
    let _e156 = side;
    C = (_e145 * (vec2(0.5f) + (vec2<f32>(sin((((4.2f * _e146) - 2.4f) + (2.4f * _e149))), cos((((3.3f * _e153) - 2.6f) + (2f * _e156)))) * 0.36f)));
    let _e165 = org;
    let _e166 = P;
    P = (_e166 - _e165);
    let _e168 = C;
    let _e169 = P;
    s = step(_e168, _e169);
    let _e171 = C;
    let _e172 = L;
    let _e173 = C;
    let _e175 = s;
    wh = mix(_e171, (_e172 - _e173), _e175);
    let _e177 = P;
    let _e178 = L;
    let _e179 = P;
    let _e181 = s;
    p = abs(mix(_e177, (_e178 - _e179), _e181));
    o_1 = vec2<f32>(0f, 0f);
    size = 0f;
    i_1 = 0i;
    loop {
        let _e184 = i_1;
        if (_e184 < 12i) {
            let _e187 = wh[0u];
            let _e189 = wh[1u];
            wide = (_e187 > _e189);
            let _e192 = wh[0u];
            let _e194 = wh[1u];
            m = max(min(_e192, _e194), 0.001f);
            let _e197 = wide;
            if _e197 {
                let _e199 = wh[0u];
                local_3 = _e199;
            } else {
                let _e201 = wh[1u];
                local_3 = _e201;
            }
            let _e202 = local_3;
            let _e203 = m;
            n = floor(((_e202 / _e203) + 0.0001f));
            let _e207 = wide;
            if _e207 {
                let _e209 = p[0u];
                let _e211 = o_1[0u];
                local_4 = (_e209 - _e211);
            } else {
                let _e214 = p[1u];
                let _e216 = o_1[1u];
                local_4 = (_e214 - _e216);
            }
            let _e218 = local_4;
            let _e219 = m;
            k_2 = floor((_e218 / _e219));
            let _e222 = wide;
            dir = select(vec2<f32>(0f, 1f), vec2<f32>(1f, 0f), vec2(_e222));
            let _e225 = m;
            size = _e225;
            let _e226 = dir;
            let _e227 = k_2;
            let _e228 = n;
            let _e231 = m;
            let _e233 = o_1;
            o_1 = (_e233 + ((_e226 * min(_e227, _e228)) * _e231));
            let _e235 = k_2;
            let _e236 = n;
            if (_e235 < _e236) {
                break;
            }
            let _e238 = dir;
            let _e239 = n;
            let _e241 = m;
            let _e243 = wh;
            wh = (_e243 - ((_e238 * _e239) * _e241));
            let _e246 = wh[0u];
            let _e248 = wh[1u];
            if (min(_e246, _e248) < 0.004f) {
                break;
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e251 = i_1;
            i_1 = (_e251 + 1i);
        }
    }
    let _e253 = o_1;
    let _e254 = size;
    c_2 = (_e253 + vec2((0.5f * _e254)));
    let _e258 = p;
    let _e259 = c_2;
    let _e262 = size;
    loc = (abs((_e258 - _e259)) / vec2(_e262));
    let _e265 = c_2;
    let _e266 = L;
    let _e267 = c_2;
    let _e269 = s;
    let _e271 = org;
    c_2 = (mix(_e265, (_e266 - _e267), _e269) + _e271);
    let _e273 = tall;
    if _e273 {
        let _e274 = c_2;
        c_2 = _e274.yx;
    }
    let _e276 = size;
    big = clamp((1f + (log2((_e276 / 0.5f)) / 5f)), 0f, 1f);
    let _e283 = uniforms.progress;
    let _e285 = big;
    open = smoothstep(0f, 0.2f, ((_e283 - 0.26f) - (0.28f * _e285)));
    let _e290 = loc[0u];
    let _e292 = loc[1u];
    let _e294 = open;
    fresh = (max(_e290, _e292) < (0.52f * _e294));
    let _e297 = fresh;
    if _e297 {
        let _e299 = uniforms.progress;
        local_5 = (1f - smoothstep(0.68f, 0.98f, _e299));
    } else {
        let _e303 = uniforms.progress;
        local_5 = smoothstep(0.02f, 0.32f, _e303);
    }
    let _e305 = local_5;
    k_3 = _e305;
    let _e306 = c_2;
    let _e307 = a;
    let _e309 = size;
    let _e311 = a;
    let _e314 = (*uv_3);
    param_4 = _e314;
    param_5 = (_e306 / _e307);
    param_6 = (vec2((0.85f * _e309)) / _e311);
    let _e315 = k_3;
    param_7 = _e315;
    let _e316 = fresh;
    param_8 = _e316;
    let _e317 = paint((&param_4), (&param_5), (&param_6), (&param_7), (&param_8));
    col = _e317;
    let _e318 = col;
    let _e321 = col[3u];
    let _e322 = (_e318.xyz * _e321);
    let _e324 = col[3u];
    return vec4<f32>(_e322.x, _e322.y, _e322.z, _e324);
}

fn gl_transition(uv_4: ptr<function, vec2<f32>>) -> vec4<f32> {
    var e: vec2<f32>;
    var s_1: vec4<f32>;
    var param_9: vec2<f32>;
    var param_10: vec2<f32>;
    var param_11: vec2<f32>;
    var param_12: vec2<f32>;

    let _e65 = uniforms.ratio;
    let _e70 = uniforms.progress;
    let _e72 = uniforms.progress;
    e = ((vec2(0.0011f) / vec2<f32>(_e65, 1f)) * smoothstep(0f, 0.1f, min(_e70, (1f - _e72))));
    let _e77 = (*uv_4);
    let _e78 = e;
    param_9 = (_e77 + (_e78 * vec2<f32>(0.5f, 1f)));
    let _e81 = squareAt((&param_9));
    let _e82 = (*uv_4);
    let _e83 = e;
    param_10 = (_e82 + (_e83 * vec2<f32>(-1f, 0.5f)));
    let _e86 = squareAt((&param_10));
    let _e88 = (*uv_4);
    let _e89 = e;
    param_11 = (_e88 - (_e89 * vec2<f32>(0.5f, 1f)));
    let _e92 = squareAt((&param_11));
    let _e94 = (*uv_4);
    let _e95 = e;
    param_12 = (_e94 - (_e95 * vec2<f32>(-1f, 0.5f)));
    let _e98 = squareAt((&param_12));
    s_1 = (((_e81 + _e86) + _e92) + _e98);
    let _e100 = s_1;
    let _e103 = s_1[3u];
    let _e106 = (_e100.xyz / vec3(max(_e103, 0.00001f)));
    let _e108 = s_1[3u];
    return vec4<f32>(_e106.x, _e106.y, _e106.z, (0.25f * _e108));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.glide = params.glide;
    uniforms.vividness = params.vividness;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
