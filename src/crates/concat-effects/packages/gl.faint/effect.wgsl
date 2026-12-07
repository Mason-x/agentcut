// Adapted from gl-transitions@3.7.0 (Faint)
struct Params {
    separation: f32,
    blur: f32,
    color: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    separation: f32,
    blur: f32,
    color: vec4<f32>,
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

fn mirror(v: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e41 = (*v);
    let _e42 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e41 - (floor((_e41 / _e42)) * _e42)))));
}

fn image(uv_2: ptr<function, vec2<f32>>, incoming: ptr<function, bool>) -> vec4<f32> {
    var c: vec4<f32>;
    var local: vec4<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;

    let _e48 = (*incoming);
    if _e48 {
        let _e49 = (*uv_2);
        param = _e49;
        let _e50 = mirror((&param));
        param_1 = _e50;
        let _e51 = getToColor((&param_1));
        local = _e51;
    } else {
        let _e52 = (*uv_2);
        param_2 = _e52;
        let _e53 = mirror((&param_2));
        param_3 = _e53;
        let _e54 = getFromColor((&param_3));
        local = _e54;
    }
    let _e55 = local;
    c = _e55;
    let _e56 = c;
    let _e59 = c[3u];
    let _e60 = (_e56.xyz * _e59);
    let _e62 = c[3u];
    return vec4<f32>(_e60.x, _e60.y, _e60.z, _e62);
}

fn soft(uv_3: ptr<function, vec2<f32>>, r: ptr<function, f32>, incoming_1: ptr<function, bool>) -> vec4<f32> {
    var s: vec4<f32>;
    var i: i32;
    var k: f32;
    var a: f32;
    var param_4: vec2<f32>;
    var param_5: bool;

    s = vec4<f32>(0f, 0f, 0f, 0f);
    i = 0i;
    loop {
        let _e49 = i;
        if (_e49 < 8i) {
            let _e51 = i;
            k = (f32(_e51) + 0.5f);
            let _e54 = k;
            a = (2.39996f * _e54);
            let _e56 = (*uv_3);
            let _e57 = k;
            let _e60 = a;
            let _e63 = uniforms.ratio;
            let _e65 = a;
            let _e69 = (*r);
            param_4 = (_e56 + ((vec2<f32>((cos(_e60) / _e63), sin(_e65)) * sqrt((_e57 / 8f))) * _e69));
            let _e72 = (*incoming_1);
            param_5 = _e72;
            let _e73 = image((&param_4), (&param_5));
            let _e74 = s;
            s = (_e74 + _e73);
            continue;
        } else {
            break;
        }
        continuing {
            let _e76 = i;
            i = (_e76 + 1i);
        }
    }
    let _e78 = s;
    return (_e78 / vec4(8f));
}

fn gl_transition(uv_4: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p: f32;
    var incoming_2: bool;
    var a_1: f32;
    var local_1: f32;
    var g: f32;
    var local_2: f32;
    var closing: f32;
    var sway: f32;
    var off: vec2<f32>;
    var r_1: f32;
    var q: vec2<f32>;
    var d: f32;
    var R: f32;
    var v_1: f32;
    var c_1: vec4<f32>;
    var param_6: vec2<f32>;
    var param_7: bool;
    var param_8: vec2<f32>;
    var param_9: f32;
    var param_10: bool;
    var param_11: vec2<f32>;
    var param_12: f32;
    var param_13: bool;
    var w: f32;
    var other: vec4<f32>;
    var param_14: vec2<f32>;
    var param_15: f32;
    var param_16: bool;
    var param_17: vec2<f32>;
    var param_18: f32;
    var param_19: bool;
    var local_3: vec4<f32>;
    var local_4: vec4<f32>;
    var lum: f32;

    let _e76 = uniforms.progress;
    p = _e76;
    let _e77 = p;
    incoming_2 = (_e77 >= 0.5f);
    let _e79 = incoming_2;
    if _e79 {
        let _e80 = p;
        local_1 = (2f - (2f * _e80));
    } else {
        let _e83 = p;
        local_1 = (2f * _e83);
    }
    let _e85 = local_1;
    a_1 = _e85;
    let _e86 = incoming_2;
    if _e86 {
        let _e87 = a_1;
        let _e88 = a_1;
        local_2 = (_e87 * sqrt(_e88));
    } else {
        let _e91 = a_1;
        local_2 = _e91;
    }
    let _e92 = local_2;
    g = _e92;
    let _e93 = g;
    let _e94 = g;
    closing = (_e93 - (sin((12.566371f * _e94)) / 12.566371f));
    let _e99 = p;
    sway = sin(((9f * _e99) + 1.3f));
    let _e104 = uniforms.separation;
    let _e105 = a_1;
    let _e108 = sway;
    let _e113 = uniforms.ratio;
    off = ((vec2<f32>(1f, (0.25f * _e108)) * (_e104 * smoothstep(0f, 0.5f, _e105))) * vec2<f32>((1f / _e113), 1f));
    let _e118 = uniforms.blur;
    let _e120 = a_1;
    r_1 = ((0.03f * _e118) * _e120);
    let _e122 = (*uv_4);
    let _e126 = uniforms.ratio;
    q = ((_e122 - vec2(0.5f)) * vec2<f32>(_e126, 1f));
    let _e129 = q;
    let _e132 = uniforms.ratio;
    d = (length(_e129) / (0.5f * length(vec2<f32>(_e132, 1f))));
    let _e137 = closing;
    R = mix(1.8f, 0.05f, _e137);
    let _e139 = R;
    let _e142 = R;
    let _e144 = d;
    v_1 = smoothstep(((0.6f * _e139) - 0.02f), (_e142 + 0.001f), _e144);
    let _e146 = v_1;
    if (_e146 >= 1f) {
        let _e149 = uniforms.color;
        return _e149;
    }
    let _e150 = a_1;
    if (_e150 <= 0f) {
        let _e152 = (*uv_4);
        param_6 = _e152;
        let _e153 = incoming_2;
        param_7 = _e153;
        let _e154 = image((&param_6), (&param_7));
        c_1 = _e154;
    } else {
        let _e155 = (*uv_4);
        let _e156 = off;
        param_8 = (_e155 + _e156);
        let _e158 = r_1;
        param_9 = _e158;
        let _e159 = incoming_2;
        param_10 = _e159;
        let _e160 = soft((&param_8), (&param_9), (&param_10));
        let _e161 = (*uv_4);
        let _e162 = off;
        param_11 = (_e161 - _e162);
        let _e164 = r_1;
        param_12 = _e164;
        let _e165 = incoming_2;
        param_13 = _e165;
        let _e166 = soft((&param_11), (&param_12), (&param_13));
        c_1 = ((_e160 + _e166) * 0.5f);
        let _e169 = p;
        w = smoothstep(0.46f, 0.54f, _e169);
        let _e171 = w;
        let _e173 = w;
        if ((_e171 > 0f) && (_e173 < 1f)) {
            let _e176 = (*uv_4);
            let _e177 = off;
            let _e179 = incoming_2;
            param_14 = (_e176 + _e177);
            let _e181 = r_1;
            param_15 = _e181;
            param_16 = !(_e179);
            let _e182 = soft((&param_14), (&param_15), (&param_16));
            let _e183 = (*uv_4);
            let _e184 = off;
            let _e186 = incoming_2;
            param_17 = (_e183 - _e184);
            let _e188 = r_1;
            param_18 = _e188;
            param_19 = !(_e186);
            let _e189 = soft((&param_17), (&param_18), (&param_19));
            other = ((_e182 + _e189) * 0.5f);
            let _e192 = incoming_2;
            if _e192 {
                let _e193 = other;
                let _e194 = c_1;
                let _e195 = w;
                local_3 = mix(_e193, _e194, vec4(_e195));
            } else {
                let _e198 = c_1;
                let _e199 = other;
                let _e200 = w;
                local_3 = mix(_e198, _e199, vec4(_e200));
            }
            let _e203 = local_3;
            c_1 = _e203;
        }
    }
    let _e205 = c_1[3u];
    if (_e205 > 0f) {
        let _e207 = c_1;
        let _e210 = c_1[3u];
        let _e212 = (_e207.xyz / vec3(_e210));
        let _e214 = c_1[3u];
        local_4 = vec4<f32>(_e212.x, _e212.y, _e212.z, _e214);
    } else {
        local_4 = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e219 = local_4;
    c_1 = _e219;
    let _e220 = c_1;
    lum = dot(_e220.xyz, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e223 = c_1;
    let _e225 = lum;
    let _e227 = a_1;
    let _e231 = a_1;
    let _e234 = (mix(_e223.xyz, vec3(_e225), vec3((0.5f * _e227))) * (1f - (0.3f * _e231)));
    c_1[0u] = _e234.x;
    c_1[1u] = _e234.y;
    c_1[2u] = _e234.z;
    let _e241 = c_1;
    let _e243 = uniforms.color;
    let _e244 = v_1;
    return mix(_e241, _e243, vec4(_e244));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.separation = params.separation;
    uniforms.blur = params.blur;
    uniforms.color = params.color;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
