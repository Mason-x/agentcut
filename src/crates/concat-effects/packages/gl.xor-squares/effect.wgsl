// Adapted from gl-transitions@3.7.0 (XorSquares)
struct Params {
    cells: f32,
    spacing: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    cells: f32,
    spacing: f32,
}

var<private> uniforms: GlUniforms;


fn getFromColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn premultiply(c: ptr<function, vec4<f32>>) -> vec4<f32> {
    let _e32 = (*c);
    let _e35 = (*c)[3u];
    let _e36 = (_e32.xyz * _e35);
    let _e38 = (*c)[3u];
    return vec4<f32>(_e36.x, _e36.y, _e36.z, _e38);
}

fn getToColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var a: vec2<f32>;
    var n: f32;
    var g: vec2<f32>;
    var c_1: vec2<f32>;
    var m: vec2<f32>;
    var d: vec2<f32>;
    var v: f32;
    var b: f32;
    var i: i32;
    var way: vec2<f32>;
    var paint: vec4<f32>;
    var i_1: i32;
    var o: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec4<f32>;
    var f: vec2<f32>;
    var r: f32;
    var lag: f32;
    var run: f32;
    var col: vec4<f32>;
    var param_2: vec2<f32>;
    var param_3: vec4<f32>;
    var i_2: i32;
    var t: f32;
    var next: vec4<f32>;
    var local: vec4<f32>;
    var param_4: vec2<f32>;
    var param_5: vec4<f32>;

    let _e61 = uniforms.ratio;
    a = vec2<f32>(_e61, 1f);
    let _e64 = uniforms.cells;
    let _e67 = uniforms.ratio;
    n = (max(_e64, 1f) / min(_e67, 1f));
    let _e70 = (*uv_2);
    let _e73 = a;
    let _e75 = n;
    g = ((((_e70 - vec2(0.5f)) * _e73) * _e75) + vec2(0.003f));
    let _e79 = g;
    c_1 = floor(abs(_e79));
    let _e82 = c_1;
    let _e83 = vec2(32f);
    m = (_e82 - (floor((_e82 / _e83)) * _e83));
    let _e88 = m;
    let _e89 = m;
    d = min(_e88, (vec2(31f) - _e89));
    v = 0f;
    b = 1f;
    i = 0i;
    loop {
        let _e93 = i;
        if (_e93 < 4i) {
            let _e95 = d;
            let _e96 = vec2(2f);
            m = (_e95 - (floor((_e95 / _e96)) * _e96));
            let _e101 = b;
            let _e103 = m[0u];
            let _e105 = m[1u];
            let _e109 = v;
            v = (_e109 + (_e101 * abs((_e103 - _e105))));
            let _e111 = d;
            d = floor((_e111 * 0.5f));
            let _e114 = b;
            b = (_e114 * 2f);
            continue;
        } else {
            break;
        }
        continuing {
            let _e116 = i;
            i = (_e116 + 1i);
        }
    }
    let _e118 = v;
    v = (_e118 / 15f);
    let _e121 = g[0u];
    let _e125 = g[1u];
    way = vec2<f32>(select(1f, -1f, (_e121 < 0f)), select(1f, -1f, (_e125 < 0f)));
    paint = vec4<f32>(0f, 0f, 0f, 0f);
    i_1 = 0i;
    loop {
        let _e129 = i_1;
        if (_e129 < 4i) {
            let _e131 = i_1;
            let _e132 = f32(_e131);
            let _e137 = i_1;
            o = (vec2<f32>((_e132 - (floor((_e132 / 2f)) * 2f)), floor((f32(_e137) / 2f))) + vec2(0.5f));
            let _e144 = way;
            let _e145 = c_1;
            let _e150 = o;
            let _e153 = n;
            let _e156 = a;
            param = clamp(((((_e144 * ((floor((_e145 / vec2(2f))) * 2f) + _e150)) / vec2(_e153)) / _e156) + vec2(0.5f)), vec2(0f), vec2(1f));
            let _e163 = getToColor((&param));
            param_1 = _e163;
            let _e164 = premultiply((&param_1));
            let _e166 = paint;
            paint = (_e166 + (_e164 * 0.25f));
            continue;
        } else {
            break;
        }
        continuing {
            let _e168 = i_1;
            i_1 = (_e168 + 1i);
        }
    }
    let _e170 = g;
    let _e172 = c_1;
    f = abs(((abs(_e170) - _e172) - vec2(0.5f)));
    let _e178 = f[0u];
    let _e180 = f[1u];
    r = max(_e178, _e180);
    let _e183 = uniforms.spacing;
    lag = mix(0.1f, 0.5f, _e183);
    let _e185 = lag;
    run = (0.92f - _e185);
    let _e187 = (*uv_2);
    param_2 = _e187;
    let _e188 = getFromColor((&param_2));
    param_3 = _e188;
    let _e189 = premultiply((&param_3));
    col = _e189;
    i_2 = 0i;
    loop {
        let _e190 = i_2;
        if (_e190 < 2i) {
            let _e193 = uniforms.progress;
            let _e194 = lag;
            let _e195 = i_2;
            let _e199 = run;
            let _e200 = v;
            t = smoothstep(0f, 0.08f, ((_e193 - (_e194 * f32(_e195))) - (_e199 * _e200)));
            let _e204 = i_2;
            if (_e204 == 0i) {
                let _e206 = paint;
                local = _e206;
            } else {
                let _e207 = (*uv_2);
                param_4 = _e207;
                let _e208 = getToColor((&param_4));
                param_5 = _e208;
                let _e209 = premultiply((&param_5));
                local = _e209;
            }
            let _e210 = local;
            next = _e210;
            let _e211 = col;
            let _e212 = next;
            let _e213 = t;
            let _e215 = r;
            col = mix(_e211, _e212, vec4(clamp((((0.56f * _e213) - _e215) / 0.05f), 0f, 1f)));
            continue;
        } else {
            break;
        }
        continuing {
            let _e221 = i_2;
            i_2 = (_e221 + 1i);
        }
    }
    let _e223 = col;
    let _e226 = col[3u];
    let _e229 = (_e223.xyz / vec3(max(_e226, 0.00001f)));
    let _e231 = col[3u];
    return vec4<f32>(_e229.x, _e229.y, _e229.z, _e231);
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.cells = params.cells;
    uniforms.spacing = params.spacing;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
