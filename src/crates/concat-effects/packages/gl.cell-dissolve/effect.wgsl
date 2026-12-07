// Adapted from gl-transitions@3.7.0 (CellDissolve)
struct Params {
    cells: f32,
    smoothness: f32,
    border: f32,
    border_color: vec4<f32>,
    seed: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    cells: f32,
    smoothness: f32,
    border: f32,
    borderColor: vec4<f32>,
    seed: f32,
}

var<private> uniforms: GlUniforms;


fn hash22(p: ptr<function, vec2<f32>>) -> vec2<f32> {
    var p3_: vec3<f32>;

    let _e40 = (*p);
    p3_ = fract((_e40.xyx * vec3<f32>(0.1031f, 0.103f, 0.0973f)));
    let _e44 = p3_;
    let _e45 = p3_;
    let _e50 = p3_;
    p3_ = (_e50 + vec3(dot(_e44, (_e45.yzx + vec3(33.33f)))));
    let _e53 = p3_;
    let _e55 = p3_;
    let _e58 = p3_;
    return fract(((_e53.xx + _e55.yz) * _e58.zy));
}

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

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var a: vec4<f32>;
    var param: vec2<f32>;
    var b: vec4<f32>;
    var param_1: vec2<f32>;
    var n: f32;
    var p_1: vec2<f32>;
    var i: vec2<f32>;
    var f: vec2<f32>;
    var offset: vec2<f32>;
    var mg: vec2<f32>;
    var mr: vec2<f32>;
    var md: f32;
    var y: i32;
    var x: i32;
    var g: vec2<f32>;
    var r: vec2<f32>;
    var param_2: vec2<f32>;
    var d: f32;
    var edge: f32;
    var y_1: i32;
    var x_1: i32;
    var g_1: vec2<f32>;
    var r_1: vec2<f32>;
    var param_3: vec2<f32>;
    var dr: vec2<f32>;
    var h: f32;
    var param_4: vec2<f32>;
    var w: f32;
    var start: f32;
    var m: f32;
    var local: f32;
    var c: vec4<f32>;
    var open: f32;
    var bw: f32;
    var l: f32;
    var ba: f32;
    var local_1: vec4<f32>;

    let _e76 = (*uv_2);
    param = _e76;
    let _e77 = getFromColor((&param));
    a = _e77;
    let _e78 = (*uv_2);
    param_1 = _e78;
    let _e79 = getToColor((&param_1));
    b = _e79;
    let _e81 = uniforms.cells;
    n = max(_e81, 1f);
    let _e83 = (*uv_2);
    let _e85 = uniforms.ratio;
    let _e88 = n;
    p_1 = ((_e83 * vec2<f32>(_e85, 1f)) * _e88);
    let _e90 = p_1;
    i = floor(_e90);
    let _e92 = p_1;
    let _e93 = i;
    f = (_e92 - _e93);
    let _e96 = uniforms.seed;
    offset = (vec2<f32>(17.31f, 41.97f) * _e96);
    mg = vec2<f32>(0f, 0f);
    mr = vec2<f32>(0f, 0f);
    md = 8f;
    y = -1i;
    loop {
        let _e98 = y;
        if (_e98 <= 1i) {
            x = -1i;
            loop {
                let _e100 = x;
                if (_e100 <= 1i) {
                    let _e102 = x;
                    let _e104 = y;
                    g = vec2<f32>(f32(_e102), f32(_e104));
                    let _e107 = g;
                    let _e108 = i;
                    let _e109 = g;
                    let _e111 = offset;
                    param_2 = ((_e108 + _e109) + _e111);
                    let _e113 = hash22((&param_2));
                    let _e115 = f;
                    r = ((_e107 + _e113) - _e115);
                    let _e117 = r;
                    let _e118 = r;
                    d = dot(_e117, _e118);
                    let _e120 = d;
                    let _e121 = md;
                    if (_e120 < _e121) {
                        let _e123 = d;
                        md = _e123;
                        let _e124 = r;
                        mr = _e124;
                        let _e125 = g;
                        mg = _e125;
                    }
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e126 = x;
                    x = (_e126 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e128 = y;
            y = (_e128 + 1i);
        }
    }
    edge = 8f;
    y_1 = -2i;
    loop {
        let _e130 = y_1;
        if (_e130 <= 2i) {
            x_1 = -2i;
            loop {
                let _e132 = x_1;
                if (_e132 <= 2i) {
                    let _e134 = mg;
                    let _e135 = x_1;
                    let _e137 = y_1;
                    g_1 = (_e134 + vec2<f32>(f32(_e135), f32(_e137)));
                    let _e141 = g_1;
                    let _e142 = i;
                    let _e143 = g_1;
                    let _e145 = offset;
                    param_3 = ((_e142 + _e143) + _e145);
                    let _e147 = hash22((&param_3));
                    let _e149 = f;
                    r_1 = ((_e141 + _e147) - _e149);
                    let _e151 = r_1;
                    let _e152 = mr;
                    dr = (_e151 - _e152);
                    let _e154 = dr;
                    let _e155 = dr;
                    if (dot(_e154, _e155) > 0.00001f) {
                        let _e158 = edge;
                        let _e159 = mr;
                        let _e160 = r_1;
                        let _e163 = dr;
                        edge = min(_e158, dot(((_e159 + _e160) * 0.5f), normalize(_e163)));
                    }
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e167 = x_1;
                    x_1 = (_e167 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e169 = y_1;
            y_1 = (_e169 + 1i);
        }
    }
    let _e171 = n;
    let _e172 = edge;
    edge = (_e172 / _e171);
    let _e174 = i;
    let _e175 = mg;
    let _e177 = offset;
    param_4 = (((_e174 + _e175) + _e177) + vec2(97.13f));
    let _e181 = hash22((&param_4));
    h = _e181.x;
    let _e184 = uniforms.smoothness;
    w = clamp(_e184, 0f, 1f);
    let _e186 = h;
    let _e187 = w;
    start = (_e186 * (1f - _e187));
    let _e190 = w;
    if (_e190 > 0f) {
        let _e192 = start;
        let _e193 = start;
        let _e194 = w;
        let _e197 = uniforms.progress;
        local = smoothstep(_e192, (_e193 + _e194), _e197);
    } else {
        let _e199 = start;
        let _e201 = uniforms.progress;
        local = step(_e199, _e201);
    }
    let _e203 = local;
    m = _e203;
    let _e204 = a;
    let _e207 = a[3u];
    let _e208 = (_e204.xyz * _e207);
    let _e210 = a[3u];
    let _e215 = b;
    let _e218 = b[3u];
    let _e219 = (_e215.xyz * _e218);
    let _e221 = b[3u];
    let _e226 = m;
    c = mix(vec4<f32>(_e208.x, _e208.y, _e208.z, _e210), vec4<f32>(_e219.x, _e219.y, _e219.z, _e221), vec4(_e226));
    let _e230 = uniforms.progress;
    let _e233 = uniforms.progress;
    open = (smoothstep(0f, 0.2f, _e230) * (1f - smoothstep(0.8f, 1f, _e233)));
    let _e238 = uniforms.border;
    let _e240 = open;
    bw = (max(_e238, 0f) * _e240);
    let _e242 = bw;
    if (_e242 > 0f) {
        let _e244 = bw;
        let _e247 = bw;
        let _e250 = edge;
        l = (1f - smoothstep(((0.5f * _e244) - 0.0015f), ((0.5f * _e247) + 0.0015f), _e250));
        let _e255 = uniforms.borderColor[3u];
        let _e256 = l;
        let _e258 = bw;
        ba = ((_e255 * _e256) * min(1f, (_e258 / 0.003f)));
        let _e263 = uniforms.borderColor;
        let _e265 = ba;
        let _e266 = (_e263.xyz * _e265);
        let _e267 = ba;
        let _e272 = c;
        let _e273 = ba;
        c = (vec4<f32>(_e266.x, _e266.y, _e266.z, _e267) + (_e272 * (1f - _e273)));
    }
    let _e278 = c[3u];
    if (_e278 > 0f) {
        let _e280 = c;
        let _e283 = c[3u];
        let _e285 = (_e280.xyz / vec3(_e283));
        let _e287 = c[3u];
        local_1 = vec4<f32>(_e285.x, _e285.y, _e285.z, _e287);
    } else {
        local_1 = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e292 = local_1;
    return _e292;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.cells = params.cells;
    uniforms.smoothness = params.smoothness;
    uniforms.border = params.border;
    uniforms.borderColor = params.border_color;
    uniforms.seed = params.seed;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
