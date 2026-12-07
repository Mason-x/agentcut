// Adapted from gl-transitions@3.7.0 (Venn)
struct Params {
    tint: f32,
    color1: vec4<f32>,
    color2: vec4<f32>,
    color3: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    tint: f32,
    color1_: vec4<f32>,
    color2_: vec4<f32>,
    color3_: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn getToColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn back(t: ptr<function, f32>) -> f32 {
    let _e45 = (*t);
    (*t) = (clamp(_e45, 0f, 1f) - 1f);
    let _e48 = (*t);
    let _e49 = (*t);
    let _e51 = (*t);
    return (1f + ((_e48 * _e49) * ((2.6f * _e51) + 1.6f)));
}

fn getFromColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn ease(t_1: ptr<function, f32>) -> f32 {
    let _e45 = (*t_1);
    (*t_1) = clamp(_e45, 0f, 1f);
    let _e47 = (*t_1);
    let _e48 = (*t_1);
    let _e50 = (*t_1);
    return ((_e47 * _e48) * (3f - (2f * _e50)));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p: vec2<f32>;
    var sc: f32;
    var t_2: f32;
    var cover: f32;
    var w: f32;
    var spread: f32;
    var param: f32;
    var a: vec4<f32>;
    var param_1: vec2<f32>;
    var inter: f32;
    var i: i32;
    var f: f32;
    var r: f32;
    var param_2: f32;
    var an: f32;
    var d: f32;
    var col: vec4<f32>;
    var local: vec4<f32>;
    var local_1: vec4<f32>;
    var param_3: vec2<f32>;

    let _e65 = (*uv_2);
    let _e69 = uniforms.ratio;
    p = ((_e65 - vec2(0.5f)) * vec2<f32>(_e69, 1f));
    let _e73 = uniforms.ratio;
    sc = min(_e73, 1f);
    let _e76 = uniforms.progress;
    t_2 = _e76;
    let _e78 = uniforms.ratio;
    cover = ((0.5f * length(vec2<f32>(_e78, 1f))) + 0.006f);
    let _e83 = t_2;
    w = clamp(((_e83 - 0.4f) / 0.6f), 0f, 1f);
    let _e87 = t_2;
    param = ((_e87 - 0.12f) / 0.45f);
    let _e90 = ease((&param));
    let _e92 = sc;
    let _e94 = w;
    spread = ((mix(0.3f, 0.17f, _e90) * _e92) * (1f - _e94));
    let _e97 = (*uv_2);
    param_1 = _e97;
    let _e98 = getFromColor((&param_1));
    a = _e98;
    inter = -1000f;
    i = 0i;
    loop {
        let _e99 = i;
        if (_e99 < 3i) {
            let _e101 = i;
            f = f32(_e101);
            let _e103 = sc;
            let _e105 = t_2;
            let _e106 = f;
            param_2 = ((_e105 - (0.06f * _e106)) / 0.22f);
            let _e110 = back((&param_2));
            let _e113 = cover;
            let _e114 = w;
            r = mix((((0.26f * _e103) * _e110) - 0.006f), _e113, pow(_e114, 2.5f));
            let _e117 = f;
            let _e120 = t_2;
            an = ((1.5708f + (2.0944f * _e117)) + _e120);
            let _e122 = p;
            let _e123 = spread;
            let _e124 = an;
            let _e126 = an;
            let _e132 = r;
            d = (length((_e122 - (vec2<f32>(cos(_e124), sin(_e126)) * _e123))) - _e132);
            let _e134 = i;
            if (_e134 == 0i) {
                let _e137 = uniforms.color1_;
                local = _e137;
            } else {
                let _e138 = i;
                if (_e138 == 1i) {
                    let _e141 = uniforms.color2_;
                    local_1 = _e141;
                } else {
                    let _e143 = uniforms.color3_;
                    local_1 = _e143;
                }
                let _e144 = local_1;
                local = _e144;
            }
            let _e145 = local;
            col = _e145;
            let _e146 = a;
            let _e148 = col;
            let _e150 = a;
            let _e157 = uniforms.tint;
            let _e159 = col[3u];
            let _e161 = d;
            let _e166 = mix(_e146.xyz, (_e148.xyz * (0.25f + (0.75f * dot(_e150.xyz, vec3<f32>(0.3f, 0.55f, 0.15f))))), vec3(((_e157 * _e159) * (1f - smoothstep(-0.003f, 0.003f, _e161)))));
            a[0u] = _e166.x;
            a[1u] = _e166.y;
            a[2u] = _e166.z;
            let _e173 = inter;
            let _e174 = d;
            inter = max(_e173, _e174);
            continue;
        } else {
            break;
        }
        continuing {
            let _e176 = i;
            i = (_e176 + 1i);
        }
    }
    let _e178 = a;
    let _e179 = (*uv_2);
    param_3 = _e179;
    let _e180 = getToColor((&param_3));
    let _e181 = inter;
    return mix(_e178, _e180, vec4((1f - smoothstep(-0.003f, 0.003f, _e181))));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.tint = params.tint;
    uniforms.color1_ = params.color1;
    uniforms.color2_ = params.color2;
    uniforms.color3_ = params.color3;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
