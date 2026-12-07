// Adapted from gl-transitions@3.7.0 (ApertureWipe)
struct Params {
    blades: f32,
    rotation: f32,
    shadow: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    blades: i32,
    rotation: f32,
    shadow: f32,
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

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var q: vec2<f32>;
    var n: f32;
    var sector: f32;
    var turn: f32;
    var r: f32;
    var dist: f32;
    var seam: f32;
    var i: i32;
    var angle: f32;
    var d: f32;
    var next: f32;
    var s: f32;
    var rim: f32;
    var shade: f32;
    var from_: vec4<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;

    let _e46 = (*uv_2);
    let _e50 = uniforms.ratio;
    let _e54 = uniforms.ratio;
    q = (((_e46 - vec2(0.5f)) * vec2<f32>(_e50, 1f)) / vec2((0.5f * length(vec2<f32>(_e54, 1f)))));
    let _e61 = uniforms.blades;
    n = clamp(f32(_e61), 3f, 12f);
    let _e64 = n;
    sector = (6.2831855f / _e64);
    let _e67 = uniforms.rotation;
    let _e70 = uniforms.progress;
    turn = (radians(_e67) * _e70);
    let _e73 = uniforms.progress;
    r = mix(-0.006f, 1.006f, _e73);
    dist = -1000f;
    seam = 0f;
    i = 0i;
    loop {
        let _e75 = i;
        if (_e75 < 12i) {
            let _e77 = i;
            let _e79 = n;
            if (f32(_e77) < _e79) {
                let _e81 = turn;
                let _e82 = i;
                let _e84 = sector;
                angle = (_e81 + (f32(_e82) * _e84));
                let _e87 = q;
                let _e88 = angle;
                let _e90 = angle;
                let _e94 = r;
                d = (dot(_e87, vec2<f32>(cos(_e88), sin(_e90))) - _e94);
                let _e96 = q;
                let _e97 = angle;
                let _e98 = sector;
                let _e101 = angle;
                let _e102 = sector;
                let _e107 = r;
                next = (dot(_e96, vec2<f32>(cos((_e97 + _e98)), sin((_e101 + _e102)))) - _e107);
                let _e109 = dist;
                let _e110 = d;
                dist = max(_e109, _e110);
                let _e112 = d;
                s = (1f - smoothstep(0f, 0.12f, -(_e112)));
                let _e116 = seam;
                let _e117 = d;
                let _e120 = s;
                let _e122 = s;
                let _e124 = next;
                seam = max(_e116, ((((1f - smoothstep(0f, 0.006f, _e117)) * _e120) * _e122) * smoothstep(0f, 0.006f, _e124)));
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e128 = i;
            i = (_e128 + 1i);
        }
    }
    let _e130 = dist;
    rim = (1f - smoothstep(0f, 0.08f, _e130));
    let _e134 = uniforms.shadow;
    let _e135 = rim;
    let _e136 = rim;
    let _e138 = seam;
    let _e142 = uniforms.progress;
    shade = ((_e134 * max((_e135 * _e136), _e138)) * smoothstep(0f, 0.1f, _e142));
    let _e145 = (*uv_2);
    param = _e145;
    let _e146 = getFromColor((&param));
    from_ = _e146;
    let _e147 = shade;
    let _e149 = from_;
    let _e151 = (_e149.xyz * (1f - _e147));
    from_[0u] = _e151.x;
    from_[1u] = _e151.y;
    from_[2u] = _e151.z;
    let _e158 = from_;
    let _e159 = (*uv_2);
    param_1 = _e159;
    let _e160 = getToColor((&param_1));
    let _e161 = dist;
    return mix(_e158, _e160, vec4((1f - smoothstep(0f, 0.006f, _e161))));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.blades = i32(round(params.blades));
    uniforms.rotation = params.rotation;
    uniforms.shadow = params.shadow;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
