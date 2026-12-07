// Adapted from gl-transitions@3.7.0 (SpectralTrails)
struct Params {
    lag: f32,
    turn: f32,
    zoom: f32,
    vividness: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    lag: f32,
    turn: f32,
    zoom: f32,
    vividness: f32,
}

var<private> uniforms: GlUniforms;


fn spectrum(x: ptr<function, f32>) -> vec3<f32> {
    let _e47 = (*x);
    return max(vec3<f32>(0f, 0f, 0f), (vec3(1f) - (abs((vec3(_e47) - vec3<f32>(0.12f, 0.5f, 0.88f))) / vec3<f32>(0.4f, 0.36f, 0.4f))));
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

fn fold(p: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e47 = (*p);
    let _e48 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e47 - (floor((_e47 / _e48)) * _e48)))));
}

fn gl_hash(p_1: ptr<function, vec2<f32>>) -> f32 {
    var q: vec3<f32>;

    let _e48 = (*p_1);
    q = fract((_e48.xyx * 0.1031f));
    let _e52 = q;
    let _e53 = q;
    let _e58 = q;
    q = (_e58 + vec3(dot(_e52, (_e53.yzx + vec3(33.33f)))));
    let _e62 = q[0u];
    let _e64 = q[1u];
    let _e67 = q[2u];
    return fract(((_e62 + _e64) * _e67));
}

fn grain(p_2: ptr<function, vec2<f32>>) -> f32 {
    var c: vec2<f32>;
    var f: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;

    let _e53 = (*p_2);
    c = floor(_e53);
    let _e55 = (*p_2);
    let _e56 = c;
    f = (_e55 - _e56);
    let _e58 = c;
    param = _e58;
    let _e59 = gl_hash((&param));
    let _e60 = c;
    param_1 = (_e60 + vec2<f32>(1f, 0f));
    let _e62 = gl_hash((&param_1));
    let _e64 = f[0u];
    let _e66 = c;
    param_2 = (_e66 + vec2<f32>(0f, 1f));
    let _e68 = gl_hash((&param_2));
    let _e69 = c;
    param_3 = (_e69 + vec2(1f));
    let _e72 = gl_hash((&param_3));
    let _e74 = f[0u];
    let _e77 = f[1u];
    return mix(mix(_e59, _e62, _e64), mix(_e68, _e72, _e74), _e77);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var asp: vec2<f32>;
    var p_3: vec2<f32>;
    var jitter: f32;
    var param_4: vec2<f32>;
    var lz: f32;
    var sum: vec3<f32>;
    var norm: vec3<f32>;
    var alpha: f32;
    var i: i32;
    var x_1: f32;
    var t: f32;
    var e: f32;
    var late: f32;
    var a: f32;
    var c_1: f32;
    var s: f32;
    var q_1: vec2<f32>;
    var param_5: vec2<f32>;
    var tap: vec4<f32>;
    var local: vec4<f32>;
    var param_6: vec2<f32>;
    var param_7: vec2<f32>;
    var w: vec3<f32>;
    var param_8: f32;
    var col: vec3<f32>;
    var l: f32;
    var act: f32;

    let _e75 = uniforms.ratio;
    asp = vec2<f32>(_e75, 1f);
    let _e77 = (*uv_2);
    let _e80 = asp;
    p_3 = ((_e77 - vec2(0.5f)) * _e80);
    let _e82 = (*uv_2);
    let _e83 = asp;
    param_4 = ((_e82 * _e83) * 360f);
    let _e86 = grain((&param_4));
    jitter = _e86;
    let _e88 = uniforms.zoom;
    lz = (2f * log2(max(_e88, 0.1f)));
    sum = vec3<f32>(0f, 0f, 0f);
    norm = vec3<f32>(0f, 0f, 0f);
    alpha = 0f;
    i = 0i;
    loop {
        let _e92 = i;
        if (_e92 < 32i) {
            let _e94 = i;
            let _e96 = jitter;
            x_1 = ((f32(_e94) + _e96) / 32f);
            let _e100 = uniforms.progress;
            let _e102 = uniforms.lag;
            let _e104 = uniforms.progress;
            let _e105 = x_1;
            t = clamp((_e100 + (_e102 * (_e104 - _e105))), 0f, 1f);
            let _e110 = t;
            let _e111 = t;
            let _e113 = t;
            e = ((_e110 * _e111) * (3f - (2f * _e113)));
            let _e117 = e;
            late = step(0.5f, _e117);
            let _e120 = uniforms.turn;
            let _e122 = e;
            let _e123 = late;
            a = ((6.2831855f * _e120) * (_e122 - _e123));
            let _e126 = a;
            c_1 = cos(_e126);
            let _e128 = a;
            s = sin(_e128);
            let _e130 = c_1;
            let _e132 = p_3[0u];
            let _e134 = s;
            let _e136 = p_3[1u];
            let _e139 = s;
            let _e141 = p_3[0u];
            let _e143 = c_1;
            let _e145 = p_3[1u];
            let _e149 = lz;
            let _e151 = e;
            let _e152 = late;
            q_1 = (vec2<f32>(((_e130 * _e132) - (_e134 * _e136)), ((_e139 * _e141) + (_e143 * _e145))) * exp2((-(_e149) * (_e151 - _e152))));
            let _e157 = q_1;
            let _e158 = asp;
            param_5 = ((_e157 / _e158) + vec2(0.5f));
            let _e162 = fold((&param_5));
            q_1 = _e162;
            let _e163 = late;
            if (_e163 > 0.5f) {
                let _e165 = q_1;
                param_6 = _e165;
                let _e166 = getToColor((&param_6));
                local = _e166;
            } else {
                let _e167 = q_1;
                param_7 = _e167;
                let _e168 = getFromColor((&param_7));
                local = _e168;
            }
            let _e169 = local;
            tap = _e169;
            let _e170 = x_1;
            param_8 = _e170;
            let _e171 = spectrum((&param_8));
            let _e173 = tap[3u];
            w = (_e171 * _e173);
            let _e175 = tap;
            let _e177 = w;
            let _e179 = sum;
            sum = (_e179 + (_e175.xyz * _e177));
            let _e181 = w;
            let _e182 = norm;
            norm = (_e182 + _e181);
            let _e185 = tap[3u];
            let _e186 = alpha;
            alpha = (_e186 + _e185);
            continue;
        } else {
            break;
        }
        continuing {
            let _e188 = i;
            i = (_e188 + 1i);
        }
    }
    let _e190 = sum;
    let _e191 = norm;
    col = (_e190 / max(_e191, vec3<f32>(0.00001f, 0.00001f, 0.00001f)));
    let _e194 = col;
    l = dot(_e194, vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e197 = uniforms.progress;
    let _e200 = uniforms.progress;
    act = (smoothstep(0.05f, 0.4f, _e197) * (1f - smoothstep(0.6f, 0.95f, _e200)));
    let _e204 = l;
    let _e206 = col;
    let _e208 = uniforms.vividness;
    let _e209 = act;
    let _e216 = clamp(mix(vec3(_e204), _e206, vec3((1f + (_e208 * _e209)))), vec3(0f), vec3(1f));
    let _e217 = alpha;
    return vec4<f32>(_e216.x, _e216.y, _e216.z, (_e217 / 32f));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.lag = params.lag;
    uniforms.turn = params.turn;
    uniforms.zoom = params.zoom;
    uniforms.vividness = params.vividness;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
