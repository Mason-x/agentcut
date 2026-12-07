// Adapted from gl-transitions@3.7.0 (Highlighter)
struct Params {
    lines: f32,
    transparency: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    lines: f32,
    transparency: f32,
}

var<private> uniforms: GlUniforms;


fn h1(n: ptr<function, f32>) -> f32 {
    var p: f32;

    let _e53 = (*n);
    p = fract((_e53 * 0.1031f));
    let _e56 = p;
    let _e58 = p;
    p = (_e58 * (_e56 + 33.33f));
    let _e60 = p;
    let _e61 = p;
    let _e63 = p;
    p = (_e63 * (_e60 + _e61));
    let _e65 = p;
    return fract(_e65);
}

fn stroke(q: ptr<function, vec2<f32>>, i: ptr<function, f32>, t: ptr<function, f32>) -> vec2<f32> {
    var h: f32;
    var yc: f32;
    var param: f32;
    var tilt: f32;
    var param_1: f32;
    var y: f32;
    var half: f32;
    var edge: f32;
    var aa: f32;
    var band: f32;
    var x0_: f32;
    var param_2: f32;
    var front: f32;
    var start: f32;
    var along: f32;
    var rim: f32;

    let _e71 = uniforms.lines;
    h = (1f / _e71);
    let _e73 = (*i);
    let _e75 = h;
    let _e77 = (*i);
    param = (_e77 + 3f);
    let _e79 = h1((&param));
    let _e82 = h;
    yc = (((_e73 + 0.5f) * _e75) + (((_e79 - 0.5f) * 0.12f) * _e82));
    let _e85 = (*i);
    param_1 = (_e85 + 7f);
    let _e87 = h1((&param_1));
    tilt = ((_e87 - 0.5f) * 0.03f);
    let _e91 = (*q)[1u];
    let _e92 = yc;
    let _e94 = tilt;
    let _e96 = (*q)[0u];
    let _e98 = uniforms.ratio;
    let _e104 = (*q)[0u];
    let _e106 = (*i);
    y = (((_e91 - _e92) - (_e94 * (_e96 - (0.5f * _e98)))) - (0.008f * sin(((_e104 * 3f) + (_e106 * 2f)))));
    let _e112 = h;
    half = (0.57f * _e112);
    let _e114 = y;
    let _e116 = half;
    edge = (abs(_e114) - _e116);
    aa = 0.0025f;
    let _e118 = aa;
    let _e120 = aa;
    let _e121 = edge;
    band = (1f - smoothstep(-(_e118), _e120, _e121));
    let _e124 = (*i);
    param_2 = (_e124 + 11f);
    let _e126 = h1((&param_2));
    x0_ = (-0.08f + ((_e126 - 0.5f) * 0.06f));
    let _e130 = x0_;
    let _e131 = aa;
    let _e135 = uniforms.ratio;
    let _e137 = (*t);
    let _e139 = y;
    front = (mix((_e130 - (2f * _e131)), (_e135 + 0.12f), _e137) + (0.35f * _e139));
    let _e142 = x0_;
    let _e143 = y;
    start = (_e142 + (0.35f * _e143));
    let _e146 = start;
    let _e147 = aa;
    let _e149 = start;
    let _e150 = aa;
    let _e153 = (*q)[0u];
    let _e155 = front;
    let _e156 = aa;
    let _e158 = front;
    let _e159 = aa;
    let _e162 = (*q)[0u];
    along = (smoothstep((_e146 - _e147), (_e149 + _e150), _e153) * (1f - smoothstep((_e155 - _e156), (_e158 + _e159), _e162)));
    let _e166 = edge;
    let _e168 = front;
    let _e170 = (*q)[0u];
    rim = (smoothstep(-0.012f, 0f, _e166) + (0.6f * (1f - smoothstep(0f, 0.02f, (_e168 - _e170)))));
    let _e176 = band;
    let _e177 = along;
    let _e179 = rim;
    let _e181 = band;
    let _e183 = along;
    return vec2<f32>((_e176 * _e177), ((clamp(_e179, 0f, 1f) * _e181) * _e183));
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
    var param_3: vec2<f32>;
    var b: vec4<f32>;
    var param_4: vec2<f32>;
    var q_1: vec2<f32>;
    var n_1: f32;
    var draw: f32;
    var cover: f32;
    var rim_1: f32;
    var k: i32;
    var i_1: f32;
    var t_1: f32;
    var s: vec2<f32>;
    var param_5: vec2<f32>;
    var param_6: f32;
    var param_7: f32;
    var dry: f32;
    var streak: f32;
    var param_8: f32;
    var l: f32;
    var glow: vec3<f32>;
    var ink: vec3<f32>;
    var base: vec3<f32>;
    var m: f32;
    var tint: vec3<f32>;
    var local: vec3<f32>;

    let _e78 = (*uv_2);
    param_3 = _e78;
    let _e79 = getFromColor((&param_3));
    a = _e79;
    let _e80 = (*uv_2);
    param_4 = _e80;
    let _e81 = getToColor((&param_4));
    b = _e81;
    let _e83 = (*uv_2)[0u];
    let _e85 = uniforms.ratio;
    let _e88 = (*uv_2)[1u];
    q_1 = vec2<f32>((_e83 * _e85), (1f - _e88));
    let _e92 = uniforms.lines;
    n_1 = _e92;
    let _e94 = uniforms.progress;
    draw = (_e94 / 0.72f);
    cover = 0f;
    rim_1 = 0f;
    k = 0i;
    loop {
        let _e96 = k;
        if (_e96 < 9i) {
            let _e98 = k;
            i_1 = f32(_e98);
            let _e100 = i_1;
            let _e101 = n_1;
            if (_e100 >= _e101) {
                break;
            }
            let _e103 = draw;
            let _e104 = n_1;
            let _e106 = i_1;
            t_1 = clamp(((_e103 * _e104) - (_e106 * 0.92f)), 0f, 1f);
            let _e110 = t_1;
            let _e111 = t_1;
            let _e113 = t_1;
            t_1 = ((_e110 * _e111) * (3f - (2f * _e113)));
            let _e117 = q_1;
            param_5 = _e117;
            let _e118 = i_1;
            param_6 = _e118;
            let _e119 = t_1;
            param_7 = _e119;
            let _e120 = stroke((&param_5), (&param_6), (&param_7));
            s = _e120;
            let _e122 = s[0u];
            let _e123 = cover;
            cover = (_e123 + _e122);
            let _e125 = rim_1;
            let _e127 = s[1u];
            rim_1 = max(_e125, _e127);
            continue;
        } else {
            break;
        }
        continuing {
            let _e129 = k;
            k = (_e129 + 1i);
        }
    }
    let _e132 = uniforms.progress;
    dry = smoothstep(0.7f, 1f, _e132);
    let _e135 = q_1[1u];
    param_8 = (floor((_e135 * 260f)) + 0.37f);
    let _e139 = h1((&param_8));
    streak = (0.94f + (0.06f * smoothstep(0.2f, 0.8f, _e139)));
    let _e143 = b;
    l = dot(_e143.xyz, vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e146 = l;
    let _e147 = b;
    let _e149 = l;
    glow = clamp((((vec3(_e146) + ((_e147.xyz - vec3(_e149)) * 1.6f)) * 1.2f) + vec3(0.1f)), vec3(0f), vec3(1f));
    let _e161 = glow;
    let _e162 = streak;
    let _e163 = cover;
    let _e167 = rim_1;
    let _e171 = b;
    let _e173 = dry;
    ink = mix(((_e161 * mix(1f, _e162, min(_e163, 1f))) * (1f - (0.15f * _e167))), _e171.xyz, vec3(_e173));
    let _e176 = a;
    let _e179 = uniforms.transparency;
    let _e182 = cover;
    base = mix(_e176.xyz, vec3<f32>(1f, 1f, 1f), vec3(((1f - (0.6f * _e179)) * min(_e182, 1f))));
    let _e187 = base;
    let _e188 = dry;
    base = mix(_e187, vec3<f32>(1f, 1f, 1f), vec3(_e188));
    let _e191 = cover;
    let _e192 = dry;
    m = mix(_e191, 1f, _e192);
    let _e194 = m;
    if (_e194 <= 1f) {
        let _e196 = ink;
        let _e197 = m;
        local = mix(vec3<f32>(1f, 1f, 1f), _e196, vec3(_e197));
    } else {
        let _e200 = ink;
        let _e201 = ink;
        let _e202 = m;
        local = (_e200 * mix(vec3<f32>(1f, 1f, 1f), _e201, vec3((_e202 - 1f))));
    }
    let _e207 = local;
    tint = _e207;
    let _e208 = base;
    let _e209 = tint;
    let _e213 = clamp((_e208 * _e209), vec3(0f), vec3(1f));
    let _e215 = a[3u];
    let _e217 = b[3u];
    let _e218 = cover;
    let _e220 = dry;
    return vec4<f32>(_e213.x, _e213.y, _e213.z, mix(_e215, _e217, mix(min(_e218, 1f), 1f, _e220)));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.lines = params.lines;
    uniforms.transparency = params.transparency;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
