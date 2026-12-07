// Adapted from gl-transitions@3.7.0 (TwinDragons)
struct Params {
    cells: f32,
    vividness: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    cells: f32,
    vividness: f32,
}

var<private> uniforms: GlUniforms;


fn vivid(c: ptr<function, vec4<f32>>, k: ptr<function, f32>) -> vec4<f32> {
    var g: f32;

    let _e39 = (*c);
    g = dot(_e39.xyz, vec3<f32>(0.333f, 0.333f, 0.333f));
    let _e42 = g;
    let _e43 = (*c);
    let _e45 = g;
    let _e49 = uniforms.vividness;
    let _e50 = (*k);
    let _e58 = clamp((vec3(_e42) + ((_e43.xyz - vec3(_e45)) * (1f + (_e49 * _e50)))), vec3(0f), vec3(1f));
    let _e60 = (*c)[3u];
    return vec4<f32>(_e58.x, _e58.y, _e58.z, _e60);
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
    let _e37 = (*p);
    let _e38 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e37 - (floor((_e37 / _e38)) * _e38)))));
}

fn dragon(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var a: vec2<f32>;
    var z: vec2<f32>;
    var u: f32;
    var pw: vec2<f32>;
    var mid: vec2<f32>;
    var q: vec2<f32>;
    var low: f32;
    var size: f32;
    var l: i32;
    var d: f32;
    var base: vec2<f32>;
    var param: vec2<f32>;
    var late: bool;
    var c_1: vec4<f32>;
    var local: vec4<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec4<f32>;
    var param_4: f32;

    let _e57 = uniforms.ratio;
    a = vec2<f32>(_e57, 1f);
    let _e59 = (*uv_2);
    let _e62 = a;
    let _e65 = uniforms.cells;
    z = floor((((_e59 - vec2(0.5f)) * _e62) * _e65));
    let _e69 = uniforms.progress;
    let _e71 = uniforms.progress;
    u = min(_e69, (1f - _e71));
    pw = vec2<f32>(1f, 0f);
    mid = vec2<f32>(0.5f, 0.5f);
    let _e74 = (*uv_2);
    q = _e74;
    low = 0f;
    size = 1f;
    l = 0i;
    loop {
        let _e75 = l;
        if (_e75 < 11i) {
            let _e78 = z[0u];
            let _e80 = z[1u];
            let _e81 = (_e78 + _e80);
            d = (_e81 - (floor((_e81 / 2f)) * 2f));
            let _e87 = z[0u];
            let _e88 = d;
            let _e91 = z[1u];
            let _e94 = z[1u];
            let _e96 = z[0u];
            let _e98 = d;
            z = (vec2<f32>(((_e87 - _e88) + _e91), ((_e94 - _e96) + _e98)) * 0.5f);
            let _e102 = d;
            let _e103 = size;
            let _e105 = low;
            low = (_e105 + (_e102 * _e103));
            let _e107 = size;
            size = (_e107 * 2f);
            let _e109 = pw;
            let _e111 = mid;
            mid = (_e111 + (_e109 * 0.5f));
            let _e114 = pw[0u];
            let _e116 = pw[1u];
            let _e119 = pw[0u];
            let _e121 = pw[1u];
            pw = vec2<f32>((_e114 - _e116), (_e119 + _e121));
            let _e125 = z[0u];
            let _e127 = pw[0u];
            let _e130 = z[1u];
            let _e132 = pw[1u];
            let _e136 = z[0u];
            let _e138 = pw[1u];
            let _e141 = z[1u];
            let _e143 = pw[0u];
            base = vec2<f32>(((_e125 * _e127) - (_e130 * _e132)), ((_e136 * _e138) + (_e141 * _e143)));
            let _e147 = u;
            let _e148 = l;
            let _e152 = l;
            let _e156 = low;
            let _e158 = size;
            if (_e147 > ((0.014f + (0.034f * f32(_e148))) + (((0.03f + (0.006f * f32(_e152))) * _e156) / _e158))) {
                let _e162 = base;
                let _e163 = mid;
                let _e166 = uniforms.cells;
                let _e169 = a;
                param = ((((_e162 + _e163) / vec2(_e166)) / _e169) + vec2(0.5f));
                let _e173 = fold((&param));
                q = _e173;
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e174 = l;
            l = (_e174 + 1i);
        }
    }
    let _e177 = uniforms.progress;
    let _e178 = low;
    let _e181 = size;
    late = (_e177 > (0.44f + ((0.12f * (_e178 + 0.5f)) / _e181)));
    let _e185 = late;
    if _e185 {
        let _e186 = q;
        param_1 = _e186;
        let _e187 = getToColor((&param_1));
        local = _e187;
    } else {
        let _e188 = q;
        param_2 = _e188;
        let _e189 = getFromColor((&param_2));
        local = _e189;
    }
    let _e190 = u;
    let _e192 = local;
    param_3 = _e192;
    param_4 = smoothstep(0f, 0.35f, _e190);
    let _e193 = vivid((&param_3), (&param_4));
    c_1 = _e193;
    let _e194 = c_1;
    let _e197 = c_1[3u];
    let _e198 = (_e194.xyz * _e197);
    let _e200 = c_1[3u];
    return vec4<f32>(_e198.x, _e198.y, _e198.z, _e200);
}

fn gl_transition(uv_3: ptr<function, vec2<f32>>) -> vec4<f32> {
    var e: vec2<f32>;
    var s: vec4<f32>;
    var param_5: vec2<f32>;
    var param_6: vec2<f32>;
    var param_7: vec2<f32>;
    var param_8: vec2<f32>;

    let _e44 = uniforms.ratio;
    let _e49 = uniforms.progress;
    let _e51 = uniforms.progress;
    e = ((vec2(0.0011f) / vec2<f32>(_e44, 1f)) * smoothstep(0f, 0.1f, min(_e49, (1f - _e51))));
    let _e56 = (*uv_3);
    let _e57 = e;
    param_5 = (_e56 + (_e57 * vec2<f32>(0.5f, 1f)));
    let _e60 = dragon((&param_5));
    let _e61 = (*uv_3);
    let _e62 = e;
    param_6 = (_e61 + (_e62 * vec2<f32>(-1f, 0.5f)));
    let _e65 = dragon((&param_6));
    let _e67 = (*uv_3);
    let _e68 = e;
    param_7 = (_e67 - (_e68 * vec2<f32>(0.5f, 1f)));
    let _e71 = dragon((&param_7));
    let _e73 = (*uv_3);
    let _e74 = e;
    param_8 = (_e73 - (_e74 * vec2<f32>(-1f, 0.5f)));
    let _e77 = dragon((&param_8));
    s = (((_e60 + _e65) + _e71) + _e77);
    let _e79 = s;
    let _e82 = s[3u];
    let _e85 = (_e79.xyz / vec3(max(_e82, 0.00001f)));
    let _e87 = s[3u];
    return vec4<f32>(_e85.x, _e85.y, _e85.z, (0.25f * _e87));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.cells = params.cells;
    uniforms.vividness = params.vividness;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
