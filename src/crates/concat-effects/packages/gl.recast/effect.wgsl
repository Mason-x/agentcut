// Adapted from gl-transitions@3.7.0 (Recast)
struct Params {
    reach: f32,
    strictness: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    reach: f32,
    strictness: f32,
}

var<private> uniforms: GlUniforms;


fn getFromColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn fold(p: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e35 = (*p);
    let _e36 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e35 - (floor((_e35 / _e36)) * _e36)))));
}

fn tone(c: ptr<function, vec3<f32>>) -> vec3<f32> {
    var y: f32;

    let _e36 = (*c);
    y = dot(_e36, vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e38 = y;
    let _e40 = (*c)[0u];
    let _e41 = y;
    let _e45 = (*c)[2u];
    let _e46 = y;
    return vec3<f32>(_e38, (0.6f * (_e40 - _e41)), (0.6f * (_e45 - _e46)));
}

fn pm(c_1: ptr<function, vec4<f32>>) -> vec4<f32> {
    let _e35 = (*c_1);
    let _e38 = (*c_1)[3u];
    let _e39 = (_e35.xyz * _e38);
    let _e41 = (*c_1)[3u];
    return vec4<f32>(_e39.x, _e39.y, _e39.z, _e41);
}

fn getToColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var grow: f32;
    var r: f32;
    var b: vec4<f32>;
    var param: vec2<f32>;
    var param_1: vec4<f32>;
    var goal: vec3<f32>;
    var param_2: vec3<f32>;
    var k: f32;
    var sum: vec4<f32>;
    var total: f32;
    var i: i32;
    var f: f32;
    var a: f32;
    var o: vec2<f32>;
    var c_2: vec4<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<f32>;
    var param_5: vec4<f32>;
    var w: f32;
    var param_6: vec3<f32>;
    var col: vec4<f32>;
    var local: vec4<f32>;

    let _e58 = uniforms.progress;
    grow = smoothstep(0f, 0.8f, _e58);
    let _e61 = uniforms.reach;
    let _e63 = grow;
    r = ((0.9f * _e61) * pow(_e63, 1.4f));
    let _e66 = (*uv_2);
    param = _e66;
    let _e67 = getToColor((&param));
    param_1 = _e67;
    let _e68 = pm((&param_1));
    b = _e68;
    let _e69 = b;
    param_2 = _e69.xyz;
    let _e71 = tone((&param_2));
    goal = _e71;
    let _e73 = uniforms.strictness;
    let _e76 = uniforms.progress;
    k = ((_e73 * 1.6f) * smoothstep(0f, 0.25f, _e76));
    sum = vec4<f32>(0f, 0f, 0f, 0f);
    total = 0f;
    i = 0i;
    loop {
        let _e79 = i;
        if (_e79 < 31i) {
            let _e81 = i;
            f = f32(_e81);
            let _e83 = f;
            a = (_e83 * 2.399963f);
            let _e85 = r;
            let _e86 = f;
            let _e90 = a;
            let _e92 = a;
            o = (vec2<f32>(cos(_e90), sin(_e92)) * (_e85 * pow((_e86 / 30f), 0.7f)));
            let _e96 = (*uv_2);
            let _e97 = o;
            let _e99 = uniforms.ratio;
            param_3 = (_e96 + (_e97 / vec2<f32>(_e99, 1f)));
            let _e103 = fold((&param_3));
            param_4 = _e103;
            let _e104 = getFromColor((&param_4));
            param_5 = _e104;
            let _e105 = pm((&param_5));
            c_2 = _e105;
            let _e106 = k;
            let _e108 = c_2;
            param_6 = _e108.xyz;
            let _e110 = tone((&param_6));
            let _e111 = goal;
            let _e114 = o;
            w = (exp((-(_e106) * (length((_e110 - _e111)) + (0.2f * length(_e114))))) + 0.0000001f);
            let _e121 = c_2;
            let _e122 = w;
            let _e124 = sum;
            sum = (_e124 + (_e121 * _e122));
            let _e126 = w;
            let _e127 = total;
            total = (_e127 + _e126);
            continue;
        } else {
            break;
        }
        continuing {
            let _e129 = i;
            i = (_e129 + 1i);
        }
    }
    let _e131 = sum;
    let _e132 = total;
    let _e135 = b;
    let _e137 = uniforms.progress;
    col = mix((_e131 / vec4(_e132)), _e135, vec4(smoothstep(0.6f, 1f, _e137)));
    let _e142 = col[3u];
    if (_e142 > 0f) {
        let _e144 = col;
        let _e147 = col[3u];
        let _e149 = (_e144.xyz / vec3(_e147));
        let _e151 = col[3u];
        local = vec4<f32>(_e149.x, _e149.y, _e149.z, _e151);
    } else {
        local = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e156 = local;
    return _e156;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.reach = params.reach;
    uniforms.strictness = params.strictness;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
