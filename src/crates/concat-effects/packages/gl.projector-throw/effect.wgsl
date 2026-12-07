// Adapted from gl-transitions@3.7.0 (ProjectorThrow)
struct Params {
    darkness: f32,
    keystone: f32,
    blur: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    darkness: f32,
    keystone: f32,
    blur: f32,
}

var<private> uniforms: GlUniforms;


fn getToColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn mirror(v: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e45 = (*v);
    let _e46 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e45 - (floor((_e45 / _e46)) * _e46)))));
}

fn projected(q: ptr<function, vec2<f32>>, r: ptr<function, vec2<f32>>) -> vec4<f32> {
    var c: vec4<f32>;
    var i: i32;
    var a: f32;
    var o: vec2<f32>;
    var t: vec4<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var local: vec4<f32>;

    c = vec4<f32>(0f, 0f, 0f, 0f);
    i = 0i;
    loop {
        let _e54 = i;
        if (_e54 < 8i) {
            let _e56 = i;
            a = (f32(_e56) * 2.39996f);
            let _e59 = i;
            let _e64 = a;
            let _e66 = a;
            o = (vec2<f32>(cos(_e64), sin(_e66)) * sqrt(((f32(_e59) + 0.5f) / 8f)));
            let _e70 = (*q);
            let _e71 = o;
            let _e72 = (*r);
            param = (_e70 + (_e71 * _e72));
            let _e75 = mirror((&param));
            param_1 = _e75;
            let _e76 = getToColor((&param_1));
            t = _e76;
            let _e77 = t;
            let _e80 = t[3u];
            let _e81 = (_e77.xyz * _e80);
            let _e83 = t[3u];
            let _e88 = c;
            c = (_e88 + vec4<f32>(_e81.x, _e81.y, _e81.z, _e83));
            continue;
        } else {
            break;
        }
        continuing {
            let _e90 = i;
            i = (_e90 + 1i);
        }
    }
    let _e93 = c[3u];
    if (_e93 > 0f) {
        let _e95 = c;
        let _e98 = c[3u];
        let _e100 = (_e95.xyz / vec3(_e98));
        let _e102 = c[3u];
        local = vec4<f32>(_e100.x, _e100.y, _e100.z, (_e102 / 8f));
    } else {
        local = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e108 = local;
    return _e108;
}

fn getFromColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p: f32;
    var from_: vec4<f32>;
    var param_2: vec2<f32>;
    var on: f32;
    var ambient: f32;
    var g: f32;
    var focus: f32;
    var size: f32;
    var k: f32;
    var cy: f32;
    var y: f32;
    var wy: f32;
    var q_1: vec2<f32>;
    var e: f32;
    var soft: f32;
    var cov: f32;
    var halo: f32;
    var d: vec2<f32>;
    var gain: f32;
    var r_1: vec2<f32>;
    var pic: vec4<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<f32>;
    var light: vec3<f32>;
    var screen: f32;
    var surface: vec3<f32>;
    var col: vec3<f32>;

    let _e73 = uniforms.progress;
    p = _e73;
    let _e74 = (*uv_2);
    param_2 = _e74;
    let _e75 = getFromColor((&param_2));
    from_ = _e75;
    let _e76 = p;
    on = smoothstep(0.06f, 0.26f, _e76);
    let _e79 = uniforms.darkness;
    let _e80 = p;
    ambient = (1f - (_e79 * smoothstep(0f, 0.2f, _e80)));
    let _e84 = p;
    g = smoothstep(0.02f, 1f, _e84);
    let _e86 = p;
    focus = (1f - smoothstep(0.15f, 0.85f, _e86));
    let _e89 = g;
    let _e90 = g;
    size = mix(0.32f, 1f, (_e89 * (0.6f + (0.4f * _e90))));
    let _e96 = uniforms.keystone;
    let _e97 = g;
    k = (_e96 * (1f - _e97));
    let _e100 = g;
    cy = mix(0.58f, 0.5f, _e100);
    let _e103 = (*uv_2)[1u];
    let _e104 = cy;
    let _e106 = size;
    y = (((_e103 - _e104) / _e106) + 0.5f);
    let _e109 = k;
    let _e112 = k;
    let _e113 = y;
    wy = max(((1f - (0.5f * _e109)) + (_e112 * _e113)), 0.05f);
    let _e118 = (*uv_2)[0u];
    let _e120 = size;
    let _e121 = wy;
    let _e125 = y;
    let _e126 = k;
    let _e130 = wy;
    q_1 = vec2<f32>((((_e118 - 0.5f) / (_e120 * _e121)) + 0.5f), ((_e125 * (1f + (0.5f * _e126))) / _e130));
    let _e133 = size;
    let _e135 = wy;
    let _e138 = (*uv_2)[0u];
    let _e143 = uniforms.ratio;
    let _e145 = size;
    let _e146 = y;
    let _e147 = y;
    e = min(((((0.5f * _e133) * _e135) - abs((_e138 - 0.5f))) * _e143), (_e145 * min(_e146, (1f - _e147))));
    let _e152 = focus;
    soft = (0.0015f + (0.035f * _e152));
    let _e155 = soft;
    let _e157 = soft;
    let _e158 = e;
    let _e160 = p;
    cov = mix(smoothstep(-(_e155), _e157, _e158), 1f, smoothstep(0.9f, 1f, _e160));
    let _e163 = focus;
    let _e165 = on;
    let _e167 = e;
    let _e173 = cov;
    halo = ((((0.15f * _e163) * _e165) * exp((-24f * max(-(_e167), 0f)))) * (1f - _e173));
    let _e176 = q_1;
    d = (_e176 - vec2(0.5f));
    let _e179 = on;
    let _e180 = g;
    let _e183 = focus;
    let _e184 = d;
    let _e185 = d;
    gain = ((_e179 * mix(1.25f, 1f, _e180)) * (1f + (_e183 * (0.15f - (1.2f * dot(_e184, _e185))))));
    let _e193 = uniforms.blur;
    let _e194 = focus;
    let _e196 = size;
    let _e197 = wy;
    let _e201 = uniforms.ratio;
    let _e203 = k;
    let _e205 = k;
    let _e208 = wy;
    r_1 = (vec2<f32>((1f / _e201), ((1f - ((0.25f * _e203) * _e205)) / _e208)) * ((_e193 * _e194) / (_e196 * _e197)));
    let _e212 = q_1;
    param_3 = _e212;
    let _e213 = r_1;
    param_4 = _e213;
    let _e214 = projected((&param_3), (&param_4));
    pic = _e214;
    let _e215 = pic;
    let _e217 = gain;
    let _e219 = cov;
    let _e221 = halo;
    light = (((_e215.xyz * _e217) * _e219) + vec3(_e221));
    let _e224 = p;
    screen = smoothstep(0.35f, 0.95f, _e224);
    let _e226 = from_;
    let _e228 = screen;
    surface = mix(_e226.xyz, vec3<f32>(1f, 1f, 1f), vec3((0.35f + (0.65f * _e228))));
    let _e233 = from_;
    let _e235 = ambient;
    let _e237 = cov;
    let _e238 = screen;
    let _e242 = surface;
    let _e243 = light;
    col = (((_e233.xyz * _e235) * (1f - (_e237 * _e238))) + (_e242 * _e243));
    let _e246 = col;
    let _e248 = from_[3u];
    let _e250 = pic[3u];
    let _e251 = cov;
    let _e253 = on;
    let _e257 = pic[3u];
    let _e258 = cov;
    let _e259 = screen;
    return vec4<f32>(_e246.x, _e246.y, _e246.z, mix(max(_e248, ((_e250 * _e251) * _e253)), _e257, (_e258 * _e259)));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.darkness = params.darkness;
    uniforms.keystone = params.keystone;
    uniforms.blur = params.blur;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
