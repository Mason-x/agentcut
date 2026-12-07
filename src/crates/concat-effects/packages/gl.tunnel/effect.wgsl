// Adapted from gl-transitions@3.7.0 (Tunnel)
struct Params {
    speed: f32,
    twist: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    speed: f32,
    twist: f32,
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

fn rotate(v: ptr<function, vec2<f32>>, a: ptr<function, f32>) -> vec2<f32> {
    var c: f32;
    var s: f32;

    let _e27 = (*a);
    c = cos(_e27);
    let _e29 = (*a);
    s = sin(_e29);
    let _e31 = c;
    let _e33 = (*v)[0u];
    let _e35 = s;
    let _e37 = (*v)[1u];
    let _e40 = s;
    let _e42 = (*v)[0u];
    let _e44 = c;
    let _e46 = (*v)[1u];
    return vec2<f32>(((_e31 * _e33) - (_e35 * _e37)), ((_e40 * _e42) + (_e44 * _e46)));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var aspect: vec2<f32>;
    var c_1: vec2<f32>;
    var r: f32;
    var R: f32;
    var far: f32;
    var e: f32;
    var d: f32;
    var t: f32;
    var k: f32;
    var local: f32;
    var a_1: f32;
    var walls: vec4<f32>;
    var param: vec2<f32>;
    var param_1: f32;
    var param_2: vec2<f32>;
    var open: f32;
    var q: vec2<f32>;
    var inside: vec2<f32>;
    var param_3: vec2<f32>;

    let _e44 = uniforms.ratio;
    aspect = vec2<f32>(_e44, 1f);
    let _e46 = (*uv_2);
    let _e49 = aspect;
    c_1 = ((_e46 - vec2(0.5f)) * _e49);
    let _e51 = c_1;
    r = length(_e51);
    let _e53 = aspect;
    R = length((_e53 * 0.5f));
    let _e57 = uniforms.speed;
    far = (1f + _e57);
    let _e60 = uniforms.progress;
    let _e62 = uniforms.progress;
    let _e64 = uniforms.progress;
    let _e67 = uniforms.progress;
    e = mix(_e60, ((_e62 * _e64) * (3f - (2f * _e67))), 0.7f);
    let _e72 = far;
    let _e73 = e;
    d = pow(_e72, (1f - _e73));
    let _e76 = far;
    let _e77 = d;
    t = (_e76 - _e77);
    let _e79 = r;
    let _e80 = d;
    let _e82 = R;
    if ((_e79 * _e80) < _e82) {
        let _e84 = d;
        let _e85 = far;
        local = (_e84 / _e85);
    } else {
        let _e87 = R;
        let _e88 = R;
        let _e89 = t;
        let _e90 = r;
        local = (_e87 / (_e88 + (_e89 * _e90)));
    }
    let _e94 = local;
    k = _e94;
    let _e96 = uniforms.twist;
    let _e97 = t;
    let _e98 = r;
    let _e100 = R;
    let _e102 = t;
    let _e103 = d;
    a_1 = (_e96 * min(((_e97 * _e98) / _e100), (_e102 / _e103)));
    let _e107 = c_1;
    let _e108 = k;
    param = (_e107 * _e108);
    let _e110 = a_1;
    param_1 = _e110;
    let _e111 = rotate((&param), (&param_1));
    let _e112 = aspect;
    param_2 = (vec2(0.5f) + (_e111 / _e112));
    let _e116 = getFromColor((&param_2));
    walls = _e116;
    let _e117 = k;
    let _e121 = walls;
    let _e123 = (_e121.xyz * (0.4f + (0.6f * sqrt(_e117))));
    walls[0u] = _e123.x;
    walls[1u] = _e123.y;
    walls[2u] = _e123.z;
    let _e131 = uniforms.progress;
    open = smoothstep(0f, 0.6f, _e131);
    let _e133 = (*uv_2);
    let _e136 = d;
    let _e138 = open;
    q = (vec2(0.5f) + (((_e133 - vec2(0.5f)) * _e136) / vec2(max(_e138, 0.0001f))));
    let _e144 = q;
    let _e147 = q;
    inside = (step(vec2(0f), _e144) * step(_e147, vec2<f32>(1f, 1f)));
    let _e150 = walls;
    let _e151 = q;
    param_3 = _e151;
    let _e152 = getToColor((&param_3));
    let _e154 = inside[0u];
    let _e156 = inside[1u];
    let _e158 = r;
    let _e159 = d;
    let _e161 = R;
    return mix(_e150, _e152, vec4(((_e154 * _e156) * step((_e158 * _e159), _e161))));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.speed = params.speed;
    uniforms.twist = params.twist;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
