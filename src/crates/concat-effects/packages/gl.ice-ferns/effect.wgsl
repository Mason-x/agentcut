// Adapted from gl-transitions@3.7.0 (IceFerns)
struct Params {
    bend: f32,
    shine: f32,
    size: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    bend: f32,
    shine: f32,
    size: f32,
}

var<private> uniforms: GlUniforms;


fn getToColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn mirror(v: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e81 = (*v);
    let _e82 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e81 - (floor((_e81 / _e82)) * _e82)))));
}

fn pm(c: ptr<function, vec4<f32>>) -> vec4<f32> {
    let _e81 = (*c);
    let _e84 = (*c)[3u];
    let _e85 = (_e81.xyz * _e84);
    let _e87 = (*c)[3u];
    return vec4<f32>(_e85.x, _e85.y, _e85.z, _e87);
}

fn getFromColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn hash2(p: ptr<function, vec2<f32>>) -> vec2<f32> {
    var p3_: vec3<f32>;

    let _e82 = (*p);
    p3_ = fract((_e82.xyx * vec3<f32>(0.1031f, 0.103f, 0.0973f)));
    let _e86 = p3_;
    let _e87 = p3_;
    let _e92 = p3_;
    p3_ = (_e92 + vec3(dot(_e86, (_e87.yzx + vec3(33.33f)))));
    let _e95 = p3_;
    let _e97 = p3_;
    let _e100 = p3_;
    return fract(((_e95.xx + _e97.yz) * _e100.zy));
}

fn gl_look(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p_1: f32;
    var asp: vec2<f32>;
    var q: vec2<f32>;
    var first: f32;
    var edge: f32;
    var seam: f32;
    var dir: vec2<f32>;
    var freq: f32;
    var i: i32;
    var fi: f32;
    var r: vec2<f32>;
    var param: vec2<f32>;
    var r2_: vec2<f32>;
    var param_1: vec2<f32>;
    var c_1: vec2<f32>;
    var an: f32;
    var d: vec2<f32>;
    var n: vec2<f32>;
    var x: f32;
    var y: f32;
    var ay: f32;
    var sx: f32;
    var sy: f32;
    var xb: f32;
    var k: f32;
    var f: f32;
    var tooth: f32;
    var off: f32;
    var h: f32;
    var param_2: vec2<f32>;
    var barb: f32;
    var tt: f32;
    var bd: vec2<f32>;
    var s: f32;
    var s2_: f32;
    var p3_1: f32;
    var age: f32;
    var m: f32;
    var e: f32;
    var a: vec4<f32>;
    var param_3: vec2<f32>;
    var param_4: vec4<f32>;
    var b: vec4<f32>;
    var param_5: vec2<f32>;
    var param_6: vec2<f32>;
    var param_7: vec4<f32>;
    var lit: f32;
    var fresh: f32;
    var cold: f32;
    var glint: f32;

    let _e132 = uniforms.progress;
    p_1 = _e132;
    let _e134 = uniforms.ratio;
    let _e138 = uniforms.ratio;
    asp = ((vec2<f32>(_e134, 1f) * 1.33f) / vec2(sqrt(_e138)));
    let _e142 = (*uv_2);
    let _e145 = asp;
    q = ((_e142 - vec2(0.5f)) * _e145);
    first = 9f;
    edge = 0f;
    seam = 1f;
    dir = vec2<f32>(0f, 0f);
    let _e148 = uniforms.size;
    freq = (18f / max(_e148, 0.1f));
    i = 0i;
    loop {
        let _e151 = i;
        if (_e151 < 10i) {
            let _e153 = i;
            fi = f32(_e153);
            let _e155 = fi;
            param = vec2<f32>(_e155, 4f);
            let _e157 = hash2((&param));
            r = _e157;
            let _e158 = fi;
            param_1 = vec2<f32>(_e158, 14f);
            let _e160 = hash2((&param_1));
            r2_ = _e160;
            let _e161 = fi;
            let _e167 = asp;
            let _e169 = r;
            c_1 = (((fract((vec2<f32>(0.7549f, 0.5698f) * (_e161 + 1f))) - vec2(0.5f)) * _e167) + ((_e169 - vec2(0.5f)) * 0.2f));
            let _e175 = r2_[0u];
            let _e181 = r2_[1u];
            an = (((1.0472f * floor((_e175 * 3f))) + 0.3f) + (0.2f * _e181));
            let _e184 = an;
            let _e186 = an;
            d = vec2<f32>(cos(_e184), sin(_e186));
            let _e190 = d[1u];
            let _e193 = d[0u];
            n = vec2<f32>(-(_e190), _e193);
            let _e195 = q;
            let _e196 = c_1;
            let _e198 = d;
            x = dot((_e195 - _e196), _e198);
            let _e200 = q;
            let _e201 = c_1;
            let _e203 = n;
            y = dot((_e200 - _e201), _e203);
            let _e205 = y;
            ay = abs(_e205);
            let _e207 = x;
            sx = select(1f, -1f, (_e207 < 0f));
            let _e210 = y;
            sy = select(1f, -1f, (_e210 < 0f));
            let _e213 = x;
            let _e215 = ay;
            xb = (abs(_e213) - (0.577f * _e215));
            let _e218 = xb;
            let _e219 = freq;
            let _e222 = r[1u];
            k = ((_e218 * _e219) + _e222);
            let _e224 = k;
            f = fract(_e224);
            let _e226 = f;
            tooth = abs((_e226 - 0.5f));
            let _e229 = ay;
            off = smoothstep(0f, 0.05f, _e229);
            let _e231 = k;
            let _e233 = sx;
            let _e236 = fi;
            let _e237 = sy;
            param_2 = vec2<f32>((floor(_e231) + (40f * _e233)), (_e236 + (20f * _e237)));
            let _e241 = hash2((&param_2));
            h = _e241.x;
            let _e243 = ay;
            let _e245 = freq;
            let _e247 = tooth;
            barb = abs((fract((((_e243 * 3f) * _e245) + (1.5f * _e247))) - 0.5f));
            let _e253 = fi;
            let _e255 = xb;
            let _e259 = ay;
            let _e260 = h;
            let _e265 = barb;
            let _e268 = tooth;
            let _e270 = off;
            tt = ((((0.035f * _e253) + (abs(_e255) * 0.3f)) + (_e259 * (0.62f + (0.75f * _e260)))) + (((0.15f + (0.07f * _e265)) * _e268) * _e270));
            let _e273 = tt;
            let _e274 = first;
            if (_e273 < _e274) {
                let _e276 = tt;
                first = _e276;
                let _e277 = d;
                let _e279 = sx;
                let _e281 = n;
                let _e283 = sy;
                bd = (((_e277 * 0.5f) * _e279) + ((_e281 * 0.866f) * _e283));
                let _e287 = bd[1u];
                let _e290 = bd[0u];
                let _e292 = f;
                let _e295 = n;
                let _e297 = sy;
                let _e299 = ay;
                dir = ((vec2<f32>(-(_e287), _e290) * (_e292 - 0.5f)) + (((_e295 * 0.35f) * _e297) * smoothstep(0f, 0.03f, _e299)));
                let _e303 = ay;
                seam = min((_e303 * 30f), 1f);
                let _e306 = tooth;
                let _e308 = off;
                edge = (smoothstep(0.4f, 0.5f, _e306) * _e308);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e310 = i;
            i = (_e310 + 1i);
        }
    }
    let _e312 = p_1;
    s = (1f - _e312);
    let _e314 = s;
    let _e315 = s;
    s2_ = (_e314 * _e315);
    let _e317 = p_1;
    let _e318 = p_1;
    let _e320 = p_1;
    p3_1 = ((_e317 * _e318) * _e320);
    let _e322 = p_1;
    let _e324 = p_1;
    let _e326 = s2_;
    let _e328 = s2_;
    let _e331 = p3_1;
    let _e333 = p3_1;
    let _e337 = first;
    age = (((((0.6f * _e322) + (((0.45f * _e324) * _e326) * _e328)) + ((0.2f * _e331) * _e333)) - 0.02f) - _e337);
    let _e339 = age;
    m = smoothstep(0f, 0.006f, _e339);
    let _e341 = p_1;
    e = (1f - smoothstep(0.62f, 1f, _e341));
    let _e344 = (*uv_2);
    param_3 = _e344;
    let _e345 = getFromColor((&param_3));
    param_4 = _e345;
    let _e346 = pm((&param_4));
    a = _e346;
    let _e347 = (*uv_2);
    let _e349 = uniforms.bend;
    let _e351 = e;
    let _e353 = dir;
    let _e355 = asp;
    param_5 = (_e347 + ((_e353 * ((_e349 * 0.1f) * _e351)) / _e355));
    let _e358 = mirror((&param_5));
    param_6 = _e358;
    let _e359 = getToColor((&param_6));
    param_7 = _e359;
    let _e360 = pm((&param_7));
    b = _e360;
    let _e361 = dir;
    lit = dot(normalize((_e361 + vec2(0.0001f))), vec2<f32>(-0.6f, 0.8f));
    let _e366 = age;
    fresh = exp((-(max(_e366, 0f)) * 22f));
    let _e371 = age;
    cold = exp((-(max(_e371, 0f)) * 5f));
    let _e377 = uniforms.shine;
    let _e378 = e;
    glint = (_e377 * _e378);
    let _e380 = b;
    let _e382 = b;
    let _e386 = cold;
    let _e389 = glint;
    let _e393 = mix(_e380.xyz, vec3(dot(_e382.xyz, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(min(((0.15f + (0.35f * _e386)) * _e389), 1f)));
    b[0u] = _e393.x;
    b[1u] = _e393.y;
    b[2u] = _e393.z;
    let _e400 = glint;
    let _e401 = lit;
    let _e408 = b;
    let _e410 = (_e408.xyz * (vec3(1f) + ((vec3((0.22f * _e401)) + vec3<f32>(-0.1f, 0.06f, 0.2f)) * _e400)));
    b[0u] = _e410.x;
    b[1u] = _e410.y;
    b[2u] = _e410.z;
    let _e418 = b[3u];
    let _e420 = b;
    let _e423 = glint;
    let _e424 = fresh;
    let _e426 = seam;
    let _e430 = edge;
    let _e433 = cold;
    let _e439 = b;
    let _e441 = (_e439.xyz + (((vec3<f32>(0.85f, 0.96f, 1f) * _e418) - _e420.xyz) * min((_e423 * ((((0.5f * _e424) + (0.2f * (1f - _e426))) + (0.16f * _e430)) + (0.1f * _e433))), 1f)));
    b[0u] = _e441.x;
    b[1u] = _e441.y;
    b[2u] = _e441.z;
    let _e448 = a;
    let _e449 = b;
    let _e450 = m;
    return mix(_e448, _e449, vec4(_e450));
}

fn gl_transition(uv_3: ptr<function, vec2<f32>>) -> vec4<f32> {
    var spread: f32;
    var c_2: vec4<f32>;
    var i_1: i32;
    var param_8: vec2<f32>;
    var local: vec4<f32>;

    let _e87 = uniforms.progress;
    let _e90 = uniforms.progress;
    spread = (0.0005f * min(1f, ((20f * _e87) * (1f - _e90))));
    c_2 = vec4<f32>(0f, 0f, 0f, 0f);
    i_1 = 0i;
    loop {
        let _e95 = i_1;
        if (_e95 < 2i) {
            let _e97 = (*uv_3);
            let _e98 = i_1;
            let _e101 = spread;
            let _e104 = uniforms.ratio;
            param_8 = (_e97 + (vec2<f32>((1f / _e104), 0.7f) * ((f32(_e98) - 0.5f) * _e101)));
            let _e109 = gl_look((&param_8));
            let _e110 = c_2;
            c_2 = (_e110 + _e109);
            continue;
        } else {
            break;
        }
        continuing {
            let _e112 = i_1;
            i_1 = (_e112 + 1i);
        }
    }
    let _e115 = c_2[3u];
    if (_e115 > 0f) {
        let _e117 = c_2;
        let _e120 = c_2[3u];
        let _e124 = min((_e117.xyz / vec3(_e120)), vec3(1f));
        let _e126 = c_2[3u];
        local = vec4<f32>(_e124.x, _e124.y, _e124.z, (_e126 / 2f));
    } else {
        local = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e132 = local;
    return _e132;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.bend = params.bend;
    uniforms.shine = params.shine;
    uniforms.size = params.size;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
