// Adapted from gl-transitions@3.7.0 (Gliders)
struct Params {
    glow: f32,
    cell_color: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    glow: f32,
    cellColor: vec4<f32>,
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

fn alive(rel: ptr<function, vec2<f32>>, phase: ptr<function, f32>) -> f32 {
    var m: f32;
    var local: f32;
    var local_1: f32;
    var row: f32;
    var local_2: f32;
    var local_3: f32;
    var bit: f32;
    var local_4: f32;
    var local_5: f32;
    var phi_95_: bool;
    var phi_103_: bool;
    var phi_110_: bool;

    let _e60 = (*rel)[0u];
    let _e61 = (_e60 < 0f);
    phi_95_ = _e61;
    if !(_e61) {
        let _e64 = (*rel)[1u];
        phi_95_ = (_e64 < 0f);
    }
    let _e67 = phi_95_;
    phi_103_ = _e67;
    if !(_e67) {
        let _e70 = (*rel)[0u];
        phi_103_ = (_e70 > 3f);
    }
    let _e73 = phi_103_;
    phi_110_ = _e73;
    if !(_e73) {
        let _e76 = (*rel)[1u];
        phi_110_ = (_e76 > 3f);
    }
    let _e79 = phi_110_;
    if _e79 {
        return 0f;
    }
    let _e80 = (*phase);
    if (_e80 < 0.5f) {
        local = 1858f;
    } else {
        let _e82 = (*phase);
        if (_e82 < 1.5f) {
            local_1 = 9808f;
        } else {
            let _e84 = (*phase);
            local_1 = select(27680f, 25920f, (_e84 < 2.5f));
        }
        let _e87 = local_1;
        local = _e87;
    }
    let _e88 = local;
    m = _e88;
    let _e90 = (*rel)[1u];
    if (_e90 < 0.5f) {
        local_2 = 1f;
    } else {
        let _e93 = (*rel)[1u];
        if (_e93 < 1.5f) {
            local_3 = 16f;
        } else {
            let _e96 = (*rel)[1u];
            local_3 = select(4096f, 256f, (_e96 < 2.5f));
        }
        let _e99 = local_3;
        local_2 = _e99;
    }
    let _e100 = local_2;
    row = _e100;
    let _e102 = (*rel)[0u];
    if (_e102 < 0.5f) {
        local_4 = 1f;
    } else {
        let _e105 = (*rel)[0u];
        if (_e105 < 1.5f) {
            local_5 = 2f;
        } else {
            let _e108 = (*rel)[0u];
            local_5 = select(8f, 4f, (_e108 < 2.5f));
        }
        let _e111 = local_5;
        local_4 = _e111;
    }
    let _e112 = local_4;
    bit = _e112;
    let _e113 = m;
    let _e114 = row;
    let _e115 = bit;
    let _e118 = floor((_e113 / (_e114 * _e115)));
    return (_e118 - (floor((_e118 / 2f)) * 2f));
}

fn gl_hash(n: ptr<function, f32>) -> f32 {
    let _e49 = (*n);
    (*n) = fract((_e49 * 0.1031f));
    let _e52 = (*n);
    let _e54 = (*n);
    (*n) = (_e54 * (_e52 + 33.33f));
    let _e56 = (*n);
    let _e57 = (*n);
    let _e59 = (*n);
    (*n) = (_e59 * (_e56 + _e57));
    let _e61 = (*n);
    return fract(_e61);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var cols: f32;
    var cell: vec2<f32>;
    var f: vec2<f32>;
    var lane: f32;
    var m_1: f32;
    var local_6: f32;
    var b0_: vec2<f32>;
    var start: f32;
    var param: f32;
    var gens: f32;
    var gen: f32;
    var born: f32;
    var j: i32;
    var k: f32;
    var p: i32;
    var g: f32;
    var param_1: vec2<f32>;
    var param_2: f32;
    var gc: f32;
    var kc: f32;
    var live: f32;
    var local_7: f32;
    var param_3: vec2<f32>;
    var param_4: f32;
    var env: f32;
    var col: vec4<f32>;
    var local_8: vec4<f32>;
    var param_5: vec2<f32>;
    var param_6: vec2<f32>;
    var age: f32;
    var e: vec2<f32>;
    var edge: f32;
    var inner: vec2<f32>;
    var sq: f32;
    var phi_339_: bool;

    let _e84 = uniforms.ratio;
    cols = floor(((12f * _e84) + 0.5f));
    let _e89 = (*uv_2)[0u];
    let _e90 = cols;
    let _e93 = cols;
    let _e97 = (*uv_2)[1u];
    cell = vec2<f32>(min(floor((_e89 * _e90)), (_e93 - 1f)), (11f - min(floor((_e97 * 12f)), 11f)));
    let _e103 = (*uv_2);
    let _e104 = cols;
    f = fract((_e103 * vec2<f32>(_e104, 12f)));
    let _e109 = cell[0u];
    let _e111 = cell[1u];
    lane = (4f * floor((((_e109 - _e111) + 2f) / 4f)));
    let _e117 = lane;
    if (_e117 >= 0f) {
        local_6 = -4f;
    } else {
        let _e119 = lane;
        local_6 = (-(_e119) - 4f);
    }
    let _e122 = local_6;
    m_1 = _e122;
    let _e123 = lane;
    let _e124 = m_1;
    let _e126 = m_1;
    b0_ = vec2<f32>((_e123 + _e124), _e126);
    let _e128 = lane;
    param = (_e128 + 11f);
    let _e130 = gl_hash((&param));
    start = (0.17f * _e130);
    let _e132 = cols;
    gens = ((4f * min(_e132, 12f)) + 22f);
    let _e137 = uniforms.progress;
    let _e138 = start;
    let _e140 = start;
    let _e143 = gens;
    gen = (3f + (((_e137 - _e138) / (0.95f - _e140)) * (_e143 - 3f)));
    born = 10000f;
    j = 0i;
    loop {
        let _e147 = j;
        if (_e147 < 4i) {
            let _e150 = cell[1u];
            let _e152 = b0_[1u];
            let _e155 = j;
            k = (((_e150 - _e152) - 3f) + f32(_e155));
            p = 0i;
            loop {
                let _e158 = p;
                if (_e158 < 4i) {
                    let _e160 = k;
                    let _e162 = p;
                    g = ((4f * _e160) + f32(_e162));
                    let _e165 = k;
                    let _e166 = (_e165 >= 0f);
                    phi_339_ = _e166;
                    if _e166 {
                        let _e167 = cell;
                        let _e168 = b0_;
                        let _e170 = k;
                        let _e173 = p;
                        param_1 = ((_e167 - _e168) - vec2(_e170));
                        param_2 = f32(_e173);
                        let _e175 = alive((&param_1), (&param_2));
                        phi_339_ = (_e175 > 0.5f);
                    }
                    let _e178 = phi_339_;
                    if _e178 {
                        let _e179 = born;
                        let _e180 = g;
                        born = min(_e179, _e180);
                    }
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e182 = p;
                    p = (_e182 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e184 = j;
            j = (_e184 + 1i);
        }
    }
    let _e186 = gen;
    gc = floor(_e186);
    let _e188 = gc;
    kc = floor((_e188 / 4f));
    let _e191 = gen;
    if (_e191 >= 0f) {
        let _e193 = cell;
        let _e194 = b0_;
        let _e196 = kc;
        let _e199 = gc;
        let _e200 = kc;
        param_3 = ((_e193 - _e194) - vec2(_e196));
        param_4 = (_e199 - (4f * _e200));
        let _e203 = alive((&param_3), (&param_4));
        local_7 = _e203;
    } else {
        local_7 = 0f;
    }
    let _e204 = local_7;
    live = _e204;
    let _e206 = uniforms.progress;
    let _e209 = uniforms.progress;
    env = (smoothstep(0f, 0.04f, _e206) * (1f - smoothstep(0.94f, 1f, _e209)));
    let _e213 = born;
    let _e214 = gen;
    if (_e213 <= _e214) {
        let _e216 = (*uv_2);
        param_5 = _e216;
        let _e217 = getToColor((&param_5));
        local_8 = _e217;
    } else {
        let _e218 = (*uv_2);
        param_6 = _e218;
        let _e219 = getFromColor((&param_6));
        local_8 = _e219;
    }
    let _e220 = local_8;
    col = _e220;
    let _e221 = gen;
    let _e222 = born;
    age = clamp(((_e221 - _e222) / 12f), 0f, 1f);
    let _e226 = age;
    let _e229 = born;
    let _e230 = gen;
    let _e233 = env;
    let _e236 = col;
    let _e238 = (_e236.xyz * (1f + (((0.35f * (1f - _e226)) * step(_e229, _e230)) * _e233)));
    col[0u] = _e238.x;
    col[1u] = _e238.y;
    col[2u] = _e238.z;
    let _e245 = f;
    let _e246 = f;
    let _e251 = uniforms.ratio;
    let _e252 = cols;
    e = ((min(_e245, (vec2(1f) - _e246)) * vec2<f32>((_e251 / _e252), 0.083333336f)) * 1080f);
    let _e258 = e[0u];
    let _e260 = e[1u];
    edge = clamp((1.2f - min(_e258, _e260)), 0f, 1f);
    let _e264 = env;
    let _e266 = edge;
    let _e269 = col;
    let _e271 = (_e269.xyz * (1f - ((0.25f * _e264) * _e266)));
    col[0u] = _e271.x;
    col[1u] = _e271.y;
    col[2u] = _e271.z;
    let _e278 = f;
    let _e283 = uniforms.ratio;
    let _e284 = cols;
    inner = ((abs((_e278 - vec2(0.5f))) * vec2<f32>((_e283 / _e284), 0.083333336f)) * 1080f);
    let _e290 = inner[0u];
    let _e292 = inner[1u];
    sq = clamp((38.7f - max(_e290, _e292)), 0f, 1f);
    let _e296 = col;
    let _e299 = uniforms.cellColor;
    let _e301 = col;
    let _e307 = uniforms.glow;
    let _e308 = live;
    let _e310 = sq;
    let _e313 = mix(_e296.xyz, mix(_e299.xyz, (_e301.xyz * 1.8f), vec3(0.25f)), vec3(((_e307 * _e308) * _e310)));
    col[0u] = _e313.x;
    col[1u] = _e313.y;
    col[2u] = _e313.z;
    let _e320 = col;
    return _e320;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.glow = params.glow;
    uniforms.cellColor = params.cell_color;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
