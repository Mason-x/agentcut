// Adapted from gl-transitions@3.7.0 (Atom)
struct Params {
    laps: f32,
    flatness: f32,
    rim: vec4<f32>,
    electron: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    laps: f32,
    flatness: f32,
    rim: vec4<f32>,
    electron: vec4<f32>,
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

fn atomSmin(a: ptr<function, f32>, b: ptr<function, f32>, r: ptr<function, f32>) -> f32 {
    var h: f32;

    let _e50 = (*r);
    let _e51 = (*a);
    let _e52 = (*b);
    let _e57 = (*r);
    h = (max((_e50 - abs((_e51 - _e52))), 0f) / _e57);
    let _e59 = (*a);
    let _e60 = (*b);
    let _e62 = h;
    let _e63 = h;
    let _e65 = (*r);
    return (min(_e59, _e60) - (((_e62 * _e63) * _e65) * 0.25f));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var t: f32;
    var p: vec2<f32>;
    var k: f32;
    var g: f32;
    var fit: f32;
    var far: f32;
    var size: f32;
    var lane: f32;
    var run: f32;
    var grow: f32;
    var aa: f32;
    var sk: f32;
    var edge: f32;
    var spark: f32;
    var spin: f32;
    var i: i32;
    var a_1: f32;
    var q: vec2<f32>;
    var f: f32;
    var grad: f32;
    var d: f32;
    var start: f32;
    var phi: f32;
    var local: f32;
    var age: f32;
    var w: f32;
    var param: f32;
    var param_1: f32;
    var param_2: f32;
    var head: f32;
    var r_1: f32;
    var nr: f32;
    var param_3: f32;
    var param_4: f32;
    var param_5: f32;
    var m: f32;
    var on: f32;
    var c: vec4<f32>;
    var param_6: vec2<f32>;
    var param_7: vec2<f32>;

    let _e88 = uniforms.progress;
    t = _e88;
    let _e89 = (*uv_2);
    let _e93 = uniforms.ratio;
    p = ((_e89 - vec2(0.5f)) * vec2<f32>(_e93, 1f));
    let _e97 = uniforms.flatness;
    k = clamp(_e97, 0.1f, 1f);
    let _e99 = t;
    g = pow(clamp(((_e99 - 0.15f) / 0.85f), 0f, 1f), 1.4f);
    let _e105 = uniforms.ratio;
    fit = mix(0.4f, 1f, clamp(_e105, 0f, 1f));
    let _e109 = uniforms.ratio;
    far = (0.5f * length(vec2<f32>(_e109, 1f)));
    let _e113 = fit;
    let _e115 = far;
    let _e116 = g;
    size = mix((0.28f * _e113), _e115, _e116);
    let _e118 = size;
    let _e120 = k;
    lane = ((0.42f * _e118) * _e120);
    let _e123 = uniforms.laps;
    let _e126 = t;
    let _e128 = t;
    run = ((6.2831855f * max(_e123, 1.05f)) * (1f - ((1f - _e126) * (1f - _e128))));
    let _e133 = k;
    let _e137 = far;
    let _e139 = g;
    grow = ((max((0.42f - (0.8f * _e133)), 0.03f) * _e137) * _e139);
    aa = 0.0016666667f;
    let _e141 = far;
    let _e143 = g;
    sk = (0.004f + ((0.2f * _e141) * _e143));
    edge = 1f;
    spark = 0f;
    let _e146 = t;
    spin = (0.6f * _e146);
    i = 0i;
    loop {
        let _e148 = i;
        if (_e148 < 3i) {
            let _e150 = spin;
            let _e151 = i;
            a_1 = (_e150 + ((f32(_e151) * 3.1415927f) / 3f));
            let _e156 = a_1;
            let _e158 = a_1;
            let _e161 = a_1;
            let _e163 = a_1;
            let _e168 = p;
            q = (mat2x2<f32>(vec2<f32>(cos(_e156), -(sin(_e158))), vec2<f32>(sin(_e161), cos(_e163))) * _e168);
            let _e171 = q[0u];
            let _e173 = q[1u];
            let _e174 = k;
            f = length(vec2<f32>(_e171, (_e173 / _e174)));
            let _e179 = q[0u];
            let _e181 = q[1u];
            let _e182 = k;
            let _e183 = k;
            let _e188 = f;
            grad = (length(vec2<f32>(_e179, (_e181 / (_e182 * _e183)))) / max(_e188, 0.0001f));
            let _e191 = f;
            let _e192 = size;
            let _e195 = grad;
            d = (abs((_e191 - _e192)) / max(_e195, 0.0001f));
            let _e198 = i;
            start = ((f32(_e198) * 6.2831855f) / 3f);
            let _e203 = q[1u];
            let _e204 = k;
            let _e207 = q[0u];
            if (abs(_e207) < 0.000001f) {
                local = 0.000001f;
            } else {
                let _e211 = q[0u];
                local = _e211;
            }
            let _e212 = local;
            let _e214 = start;
            let _e215 = (atan2((_e203 / _e204), _e212) - _e214);
            phi = (_e215 - (floor((_e215 / 6.2831855f)) * 6.2831855f));
            let _e220 = run;
            let _e221 = phi;
            let _e223 = run;
            let _e226 = phi;
            age = min((_e220 - _e221), (max((_e223 - 6.2831855f), 0f) + _e226));
            let _e229 = lane;
            let _e230 = age;
            let _e232 = g;
            let _e237 = grow;
            w = ((_e229 * (0.12f + (0.5f * max(smoothstep(0f, 6.2831855f, _e230), _e232)))) + _e237);
            let _e239 = d;
            let _e240 = w;
            let _e242 = age;
            let _e245 = edge;
            param = _e245;
            param_1 = mix(1f, (_e239 - _e240), smoothstep(0f, 0.2f, _e242));
            let _e246 = sk;
            param_2 = _e246;
            let _e247 = atomSmin((&param), (&param_1), (&param_2));
            edge = _e247;
            let _e248 = start;
            let _e249 = run;
            head = (_e248 + _e249);
            let _e251 = q;
            let _e252 = head;
            let _e254 = head;
            let _e256 = k;
            let _e259 = size;
            r_1 = length((_e251 - (vec2<f32>(cos(_e252), (sin(_e254) * _e256)) * _e259)));
            let _e263 = r_1;
            let _e267 = r_1;
            let _e273 = spark;
            spark = (_e273 + (exp((-(_e263) / 0.014f)) + (0.6f * exp((-(_e267) / 0.045f)))));
            continue;
        } else {
            break;
        }
        continuing {
            let _e275 = i;
            i = (_e275 + 1i);
        }
    }
    let _e277 = fit;
    let _e279 = aa;
    let _e282 = t;
    let _e285 = aa;
    let _e288 = grow;
    let _e290 = size;
    let _e292 = k;
    let _e294 = g;
    nr = ((((((0.06f * _e277) + (2f * _e279)) * smoothstep(0f, 0.25f, _e282)) - (2f * _e285)) + _e288) + (((0.8f * _e290) * _e292) * _e294));
    let _e297 = p;
    let _e299 = nr;
    let _e301 = edge;
    param_3 = _e301;
    param_4 = (length(_e297) - _e299);
    let _e302 = sk;
    param_5 = _e302;
    let _e303 = atomSmin((&param_3), (&param_4), (&param_5));
    edge = _e303;
    let _e304 = aa;
    let _e306 = aa;
    let _e307 = edge;
    m = (1f - smoothstep(-(_e304), _e306, _e307));
    let _e310 = t;
    let _e312 = t;
    on = (smoothstep(0f, 0.06f, _e310) * (1f - smoothstep(0.75f, 1f, _e312)));
    let _e316 = (*uv_2);
    param_6 = _e316;
    let _e317 = getFromColor((&param_6));
    let _e318 = (*uv_2);
    param_7 = _e318;
    let _e319 = getToColor((&param_7));
    let _e320 = m;
    c = mix(_e317, _e319, vec4(_e320));
    let _e323 = c;
    let _e325 = uniforms.rim;
    let _e326 = _e325.xyz;
    let _e328 = c[3u];
    let _e333 = edge;
    let _e338 = m;
    let _e343 = on;
    let _e348 = uniforms.rim[3u];
    c = mix(_e323, vec4<f32>(_e326.x, _e326.y, _e326.z, _e328), vec4(((((exp((-(abs(_e333)) / 0.003f)) * min((2f * (1f - _e338)), 1f)) * _e343) * 0.7f) * _e348)));
    let _e352 = c;
    let _e354 = uniforms.electron;
    let _e355 = _e354.xyz;
    let _e357 = c[3u];
    let _e360 = uniforms.electron[3u];
    let _e366 = spark;
    let _e367 = on;
    let _e372 = uniforms.electron[3u];
    return mix(_e352, vec4<f32>(_e355.x, _e355.y, _e355.z, max(_e357, _e360)), vec4((clamp((_e366 * _e367), 0f, 1f) * _e372)));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.laps = params.laps;
    uniforms.flatness = params.flatness;
    uniforms.rim = params.rim;
    uniforms.electron = params.electron;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
