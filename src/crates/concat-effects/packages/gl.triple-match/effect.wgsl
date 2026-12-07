// Adapted from gl-transitions@3.7.0 (TripleMatch)
struct Params {
    flash: f32,
    board_color: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    flash: f32,
    boardColor: vec4<f32>,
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

fn gl_hash(p: ptr<function, vec2<f32>>) -> f32 {
    var q: vec3<f32>;

    let _e49 = (*p);
    q = fract((_e49.xyx * 0.1031f));
    let _e53 = q;
    let _e54 = q;
    let _e59 = q;
    q = (_e59 + vec3(dot(_e53, (_e54.yzx + vec3(33.33f)))));
    let _e63 = q[0u];
    let _e65 = q[1u];
    let _e68 = q[2u];
    return fract(((_e63 + _e65) * _e68));
}

fn group_u0028_f1_u003b_f1_u003b(c: ptr<function, f32>, r: ptr<function, f32>) -> f32 {
    let _e49 = (*c);
    let _e50 = (*r);
    let _e51 = (_e50 * 2f);
    return floor(((_e49 + (_e51 - (floor((_e51 / 3f)) * 3f))) / 3f));
}

fn matchRow(c_1: ptr<function, f32>, r_1: ptr<function, f32>) -> f32 {
    var g: f32;
    var param: f32;
    var param_1: f32;
    var par: f32;
    var n: f32;
    var local: f32;
    var param_2: vec2<f32>;

    let _e56 = (*c_1);
    param = _e56;
    let _e57 = (*r_1);
    param_1 = _e57;
    let _e58 = group_u0028_f1_u003b_f1_u003b((&param), (&param_1));
    g = _e58;
    let _e59 = g;
    par = (_e59 - (floor((_e59 / 2f)) * 2f));
    let _e64 = (*r_1);
    let _e66 = par;
    n = floor(((((6f - _e64) - _e66) + 1f) / 2f));
    let _e71 = n;
    if (_e71 > 0f) {
        let _e73 = par;
        let _e74 = g;
        let _e75 = (*r_1);
        param_2 = vec2<f32>(_e74, (_e75 + 7f));
        let _e78 = gl_hash((&param_2));
        let _e79 = n;
        local = (_e73 + (2f * floor((_e78 * _e79))));
    } else {
        local = 0f;
    }
    let _e84 = local;
    return _e84;
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var C: f32;
    var c_2: f32;
    var yp: f32;
    var env: f32;
    var rt: f32;
    var r_2: f32;
    var u: f32;
    var yr: f32;
    var param_3: f32;
    var param_4: f32;
    var jit: f32;
    var param_5: f32;
    var param_6: f32;
    var param_7: vec2<f32>;
    var pop: f32;
    var local_1: f32;
    var x: f32;
    var local_2: f32;
    var g_1: f32;
    var q_1: f32;
    var shift: f32;
    var popping: bool;
    var hole: bool;
    var fy: f32;
    var h: f32;
    var isTo: bool;
    var row: f32;
    var k: i32;
    var i: f32;
    var param_8: f32;
    var param_9: f32;
    var suv: vec2<f32>;
    var col: vec4<f32>;
    var local_3: vec4<f32>;
    var param_10: vec2<f32>;
    var param_11: vec2<f32>;
    var local_4: vec2<f32>;
    var s: f32;
    var fl: f32;
    var d: vec2<f32>;
    var aspect: vec2<f32>;
    var rr: f32;
    var sd: f32;
    var inside: f32;

    let _e93 = uniforms.ratio;
    C = floor(((6f * _e93) + 0.5f));
    let _e98 = (*uv_2)[0u];
    let _e99 = C;
    let _e102 = C;
    c_2 = min(floor((_e98 * _e99)), (_e102 - 1f));
    let _e106 = (*uv_2)[1u];
    yp = (_e106 * 6f);
    let _e109 = uniforms.progress;
    let _e112 = uniforms.progress;
    env = (smoothstep(0f, 0.05f, _e109) * (1f - smoothstep(0.93f, 1f, _e112)));
    let _e117 = uniforms.progress;
    rt = ((_e117 - 0.06f) / 0.145f);
    let _e120 = rt;
    r_2 = clamp(floor(_e120), 0f, 6f);
    let _e123 = rt;
    let _e124 = r_2;
    u = (_e123 - _e124);
    let _e126 = c_2;
    param_3 = _e126;
    let _e127 = r_2;
    param_4 = _e127;
    let _e128 = matchRow((&param_3), (&param_4));
    yr = _e128;
    let _e129 = c_2;
    param_5 = _e129;
    let _e130 = r_2;
    param_6 = _e130;
    let _e131 = group_u0028_f1_u003b_f1_u003b((&param_5), (&param_6));
    let _e132 = r_2;
    param_7 = vec2<f32>(_e131, (_e132 + 19f));
    let _e135 = gl_hash((&param_7));
    jit = (_e135 * 0.3f);
    let _e137 = r_2;
    if (_e137 < 6f) {
        let _e139 = u;
        let _e140 = jit;
        local_1 = clamp(((_e139 - _e140) / 0.25f), 0f, 1f);
    } else {
        local_1 = 0f;
    }
    let _e144 = local_1;
    pop = _e144;
    let _e145 = r_2;
    if (_e145 < 6f) {
        let _e147 = u;
        let _e148 = jit;
        local_2 = clamp((((_e147 - _e148) - 0.24f) / 0.36f), 0f, 1f);
    } else {
        local_2 = 0f;
    }
    let _e153 = local_2;
    x = _e153;
    let _e154 = x;
    let _e155 = x;
    g_1 = (_e154 * _e155);
    let _e157 = u;
    let _e158 = jit;
    let _e166 = x;
    let _e169 = g_1;
    g_1 = (_e169 - ((0.06f * sin((3.1415927f * clamp((((_e157 - _e158) - 0.6f) / 0.1f), 0f, 1f)))) * step(1f, _e166)));
    let _e171 = yp;
    q_1 = floor(_e171);
    shift = 0f;
    popping = false;
    hole = false;
    let _e173 = r_2;
    let _e175 = yp;
    let _e176 = yr;
    if ((_e173 < 6f) && (_e175 >= _e176)) {
        let _e179 = g_1;
        if (_e179 > 0f) {
            let _e181 = yp;
            let _e182 = g_1;
            q_1 = floor((_e181 + _e182));
            let _e185 = g_1;
            shift = _e185;
            let _e186 = q_1;
            let _e187 = yr;
            hole = (_e186 <= _e187);
        } else {
            let _e189 = q_1;
            let _e190 = yr;
            popping = (_e189 == _e190);
        }
    }
    let _e192 = yp;
    let _e193 = shift;
    let _e195 = q_1;
    fy = ((_e192 + _e193) - _e195);
    let _e197 = r_2;
    h = (6f - _e197);
    let _e199 = q_1;
    let _e200 = h;
    isTo = (_e199 >= _e200);
    let _e202 = isTo;
    if _e202 {
        let _e203 = q_1;
        let _e204 = h;
        row = (_e203 - _e204);
    } else {
        let _e206 = q_1;
        row = _e206;
        k = 0i;
        loop {
            let _e207 = k;
            if (_e207 < 6i) {
                let _e209 = r_2;
                let _e211 = k;
                i = ((_e209 - 1f) - f32(_e211));
                let _e214 = i;
                if (_e214 < 0f) {
                    break;
                }
                let _e216 = row;
                let _e217 = c_2;
                param_8 = _e217;
                let _e218 = i;
                param_9 = _e218;
                let _e219 = matchRow((&param_8), (&param_9));
                if (_e216 >= _e219) {
                    let _e221 = row;
                    row = (_e221 + 1f);
                }
                continue;
            } else {
                break;
            }
            continuing {
                let _e223 = k;
                k = (_e223 + 1i);
            }
        }
    }
    let _e226 = (*uv_2)[0u];
    let _e227 = row;
    let _e228 = fy;
    suv = vec2<f32>(_e226, clamp(((_e227 + _e228) / 6f), 0f, 1f));
    let _e233 = isTo;
    if _e233 {
        let _e234 = suv;
        param_10 = _e234;
        let _e235 = getToColor((&param_10));
        local_3 = _e235;
    } else {
        let _e236 = suv;
        param_11 = _e236;
        let _e237 = getFromColor((&param_11));
        local_3 = _e237;
    }
    let _e238 = local_3;
    col = _e238;
    let _e240 = (*uv_2)[0u];
    let _e241 = C;
    let _e244 = fy;
    local_4 = (vec2<f32>(fract((_e240 * _e241)), _e244) - vec2(0.5f));
    s = 1f;
    let _e248 = popping;
    if _e248 {
        let _e249 = pop;
        s = (1f - smoothstep(0.35f, 1f, _e249));
        let _e252 = pop;
        fl = sin((3.1415927f * min((_e252 * 1.6f), 1f)));
        let _e257 = col;
        let _e260 = uniforms.flash;
        let _e261 = fl;
        let _e264 = mix(_e257.xyz, vec3<f32>(1f, 0.97f, 0.85f), vec3((_e260 * _e261)));
        col[0u] = _e264.x;
        col[1u] = _e264.y;
        col[2u] = _e264.z;
        let _e271 = fl;
        let _e274 = col;
        let _e276 = (_e274.xyz * (1f + (0.3f * _e271)));
        col[0u] = _e276.x;
        col[1u] = _e276.y;
        col[2u] = _e276.z;
    }
    let _e283 = local_4;
    let _e285 = s;
    let _e287 = env;
    d = (abs(_e283) - vec2(((0.5f * _e285) - (0.022f * _e287))));
    let _e293 = uniforms.ratio;
    let _e295 = C;
    aspect = (vec2<f32>(((6f * _e293) / _e295), 1f) / vec2(6f));
    let _e300 = env;
    rr = (0.08f * _e300);
    let _e302 = d;
    let _e303 = rr;
    let _e310 = d[0u];
    let _e312 = d[1u];
    let _e314 = rr;
    let _e318 = rr;
    sd = ((length(max((_e302 + vec2(_e303)), vec2(0f))) + min((max(_e310, _e312) + _e314), 0f)) - _e318);
    let _e320 = sd;
    let _e322 = aspect[0u];
    let _e324 = aspect[1u];
    inside = clamp((0.5f - (((_e320 * min(_e322, _e324)) * 1080f) / 1.5f)), 0f, 1f);
    let _e331 = inside;
    let _e332 = env;
    let _e333 = s;
    inside = mix(1f, _e331, max(_e332, step(0.001f, (1f - _e333))));
    let _e338 = hole;
    if _e338 {
        inside = 0f;
    }
    let _e339 = env;
    let _e341 = sd;
    let _e345 = col;
    let _e347 = (_e345.xyz * (1f - ((0.25f * _e339) * smoothstep(-0.12f, 0f, _e341))));
    col[0u] = _e347.x;
    col[1u] = _e347.y;
    col[2u] = _e347.z;
    let _e355 = uniforms.boardColor;
    let _e356 = col;
    let _e357 = inside;
    return mix(_e355, _e356, vec4(_e357));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.flash = params.flash;
    uniforms.boardColor = params.board_color;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
