// Adapted from gl-transitions@3.7.0 (Undulate)
struct Params {
    swing: f32,
    waves: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    swing: f32,
    waves: f32,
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

fn fold(p: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e44 = (*p);
    let _e45 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e44 - (floor((_e44 / _e45)) * _e45)))));
}

fn tone(uv_2: ptr<function, vec2<f32>>, incoming: ptr<function, bool>) -> f32 {
    var n: vec2<f32>;
    var p_1: vec2<f32>;
    var c: vec2<f32>;
    var s: f32;
    var j: i32;
    var i: i32;
    var o: vec2<f32>;
    var a: vec2<f32>;
    var w: vec2<f32>;
    var q: vec2<f32>;
    var param: vec2<f32>;
    var t: vec4<f32>;
    var local: vec4<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;

    let _e61 = uniforms.ratio;
    let _e65 = uniforms.ratio;
    n = ((vec2<f32>(_e61, 1f) * 6f) / vec2(min(_e65, 1f)));
    let _e69 = (*uv_2);
    let _e70 = n;
    p_1 = (_e69 * _e70);
    let _e72 = p_1;
    c = (floor(_e72) + vec2(0.5f));
    s = 0f;
    j = -1i;
    loop {
        let _e76 = j;
        if (_e76 <= 1i) {
            i = -1i;
            loop {
                let _e78 = i;
                if (_e78 <= 1i) {
                    let _e80 = c;
                    let _e81 = i;
                    let _e83 = j;
                    o = (_e80 + vec2<f32>(f32(_e81), f32(_e83)));
                    let _e87 = p_1;
                    let _e88 = o;
                    a = abs((_e87 - _e88));
                    let _e91 = a;
                    let _e92 = a;
                    let _e96 = a;
                    let _e100 = a;
                    let _e104 = a;
                    w = mix((vec2(0.75f) - (_e91 * _e92)), (((vec2(1.5f) - _e96) * 0.5f) * (vec2(1.5f) - _e100)), step(vec2(0.5f), _e104));
                    let _e108 = o;
                    let _e109 = n;
                    param = (_e108 / _e109);
                    let _e111 = fold((&param));
                    q = _e111;
                    let _e112 = (*incoming);
                    if _e112 {
                        let _e113 = q;
                        param_1 = _e113;
                        let _e114 = getToColor((&param_1));
                        local = _e114;
                    } else {
                        let _e115 = q;
                        param_2 = _e115;
                        let _e116 = getFromColor((&param_2));
                        local = _e116;
                    }
                    let _e117 = local;
                    t = _e117;
                    let _e118 = t;
                    let _e122 = t[3u];
                    let _e125 = w[0u];
                    let _e128 = w[1u];
                    let _e130 = s;
                    s = (_e130 + (((dot(_e118.xyz, vec3<f32>(0.299f, 0.587f, 0.114f)) * _e122) * _e125) * _e128));
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e132 = i;
                    i = (_e132 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e134 = j;
            j = (_e134 + 1i);
        }
    }
    let _e136 = s;
    return _e136;
}

fn gl_transition(uv_3: ptr<function, vec2<f32>>) -> vec4<f32> {
    var asp: vec2<f32>;
    var f: f32;
    var param_3: vec2<f32>;
    var param_4: bool;
    var param_5: vec2<f32>;
    var param_6: bool;
    var ph: f32;
    var amp: f32;
    var q_1: vec2<f32>;
    var level: f32;
    var sum: vec4<f32>;
    var i_1: i32;
    var n_1: f32;
    var an: f32;
    var r: vec2<f32>;
    var param_7: vec2<f32>;
    var c_1: vec4<f32>;
    var local_1: vec4<f32>;
    var param_8: vec2<f32>;
    var param_9: vec2<f32>;

    let _e65 = uniforms.ratio;
    asp = vec2<f32>(_e65, 1f);
    let _e67 = (*uv_3);
    param_3 = _e67;
    param_4 = false;
    let _e68 = tone((&param_3), (&param_4));
    let _e69 = (*uv_3);
    param_5 = _e69;
    param_6 = true;
    let _e70 = tone((&param_5), (&param_6));
    let _e72 = uniforms.progress;
    f = mix(_e68, _e70, smoothstep(0.1f, 0.9f, _e72));
    let _e76 = uniforms.waves;
    let _e77 = f;
    let _e80 = uniforms.progress;
    let _e83 = (*uv_3);
    let _e86 = asp;
    ph = (((_e76 * _e77) - (20f * _e80)) + dot(((_e83 - vec2(0.5f)) * _e86), vec2<f32>(4f, 2.5f)));
    let _e91 = uniforms.swing;
    let _e93 = uniforms.progress;
    let _e97 = uniforms.progress;
    amp = ((_e91 * smoothstep(0f, 0.5f, _e93)) * (1f - smoothstep(0.5f, 1f, _e97)));
    let _e101 = (*uv_3);
    let _e102 = amp;
    let _e103 = ph;
    let _e105 = ph;
    let _e109 = asp;
    q_1 = (_e101 + ((vec2<f32>(cos(_e103), sin(_e105)) * _e102) / _e109));
    let _e113 = uniforms.progress;
    let _e117 = ph;
    level = (((2.2f * smoothstep(0f, 1f, _e113)) - 1.1f) + (0.55f * cos(_e117)));
    sum = vec4<f32>(0f, 0f, 0f, 0f);
    i_1 = 0i;
    loop {
        let _e121 = i_1;
        if (_e121 < 12i) {
            let _e123 = i_1;
            n_1 = ((f32(_e123) + 0.5f) / 12f);
            let _e127 = i_1;
            an = (2.399963f * f32(_e127));
            let _e130 = q_1;
            let _e131 = amp;
            let _e133 = n_1;
            let _e136 = an;
            let _e138 = an;
            let _e142 = asp;
            param_7 = (_e130 + ((vec2<f32>(cos(_e136), sin(_e138)) * ((0.04f * _e131) * sqrt(_e133))) / _e142));
            let _e145 = fold((&param_7));
            r = _e145;
            let _e146 = level;
            let _e147 = n_1;
            if ((_e146 + (0.03f * (_e147 - 0.5f))) < 0f) {
                let _e152 = r;
                param_8 = _e152;
                let _e153 = getFromColor((&param_8));
                local_1 = _e153;
            } else {
                let _e154 = r;
                param_9 = _e154;
                let _e155 = getToColor((&param_9));
                local_1 = _e155;
            }
            let _e156 = local_1;
            c_1 = _e156;
            let _e157 = c_1;
            let _e160 = c_1[3u];
            let _e161 = (_e157.xyz * _e160);
            let _e163 = c_1[3u];
            let _e168 = sum;
            sum = (_e168 + vec4<f32>(_e161.x, _e161.y, _e161.z, _e163));
            continue;
        } else {
            break;
        }
        continuing {
            let _e170 = i_1;
            i_1 = (_e170 + 1i);
        }
    }
    let _e172 = sum;
    let _e175 = sum[3u];
    let _e178 = (_e172.xyz / vec3(max(_e175, 0.00001f)));
    let _e180 = sum[3u];
    return vec4<f32>(_e178.x, _e178.y, _e178.z, (_e180 / 12f));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.swing = params.swing;
    uniforms.waves = params.waves;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
