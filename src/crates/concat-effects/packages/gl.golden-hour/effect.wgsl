// Adapted from gl-transitions@3.7.0 (GoldenHour)
struct Params {
    reach: f32,
    dusk: f32,
    gold_color: vec4<f32>,
    sunset_color: vec4<f32>,
    sky_color: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    reach: f32,
    dusk: f32,
    goldColor: vec4<f32>,
    sunsetColor: vec4<f32>,
    skyColor: vec4<f32>,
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

fn lum(q: ptr<function, vec2<f32>>, to: ptr<function, bool>) -> f32 {
    var c: vec3<f32>;
    var local: vec3<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;

    let _e54 = (*q);
    (*q) = (vec2(1f) - abs((vec2(1f) - abs(_e54))));
    let _e61 = (*to);
    if _e61 {
        let _e62 = (*q);
        param = _e62;
        let _e63 = getToColor((&param));
        local = _e63.xyz;
    } else {
        let _e65 = (*q);
        param_1 = _e65;
        let _e66 = getFromColor((&param_1));
        local = _e66.xyz;
    }
    let _e68 = local;
    c = _e68;
    let _e69 = c;
    return dot(_e69, vec3<f32>(0.299f, 0.587f, 0.114f));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p: f32;
    var to_1: bool;
    var low: f32;
    var local_1: f32;
    var sunUp: f32;
    var slope: f32;
    var dir: vec2<f32>;
    var h0_: f32;
    var param_2: vec2<f32>;
    var param_3: bool;
    var occ: f32;
    var i: i32;
    var t: f32;
    var param_4: vec2<f32>;
    var param_5: bool;
    var shade: f32;
    var c_1: vec4<f32>;
    var param_6: vec2<f32>;
    var param_7: vec2<f32>;
    var sun: vec3<f32>;
    var sky: vec3<f32>;
    var light: vec3<f32>;

    let _e72 = uniforms.progress;
    p = _e72;
    let _e73 = p;
    to_1 = (_e73 > 0.5f);
    let _e75 = to_1;
    if _e75 {
        let _e76 = p;
        local_1 = (2f - (2f * _e76));
    } else {
        let _e79 = p;
        local_1 = (2f * _e79);
    }
    let _e81 = local_1;
    low = _e81;
    let _e82 = low;
    sunUp = (1f - smoothstep(0.8f, 0.98f, _e82));
    let _e85 = low;
    let _e88 = low;
    slope = (((5f * (1f - _e85)) * (1f - _e88)) + 0.03f);
    let _e92 = to_1;
    let _e97 = uniforms.ratio;
    dir = (normalize(vec2<f32>(select(1f, -1f, _e92), 0.35f)) * vec2<f32>((1f / _e97), 1f));
    let _e101 = (*uv_2);
    param_2 = _e101;
    let _e102 = to_1;
    param_3 = _e102;
    let _e103 = lum((&param_2), (&param_3));
    h0_ = _e103;
    occ = 0f;
    i = 1i;
    loop {
        let _e104 = i;
        if (_e104 <= 14i) {
            let _e107 = uniforms.reach;
            let _e108 = i;
            t = ((_e107 * f32(_e108)) / 14f);
            let _e112 = occ;
            let _e113 = (*uv_2);
            let _e114 = dir;
            let _e115 = t;
            param_4 = (_e113 + (_e114 * _e115));
            let _e118 = to_1;
            param_5 = _e118;
            let _e119 = lum((&param_4), (&param_5));
            let _e120 = h0_;
            let _e123 = t;
            let _e124 = slope;
            let _e127 = t;
            occ = max(_e112, ((((_e119 - _e120) - 0.1f) - (_e123 * _e124)) / (0.3f + (4f * _e127))));
            continue;
        } else {
            break;
        }
        continuing {
            let _e132 = i;
            i = (_e132 + 1i);
        }
    }
    let _e134 = occ;
    let _e136 = low;
    shade = (smoothstep(0f, 0.12f, _e134) * smoothstep(0f, 0.25f, _e136));
    let _e139 = (*uv_2);
    param_6 = _e139;
    let _e140 = getFromColor((&param_6));
    let _e141 = (*uv_2);
    param_7 = _e141;
    let _e142 = getToColor((&param_7));
    let _e143 = p;
    c_1 = mix(_e140, _e142, vec4(smoothstep(0.44f, 0.56f, _e143)));
    let _e148 = uniforms.goldColor;
    let _e152 = uniforms.sunsetColor;
    let _e155 = low;
    let _e159 = low;
    sun = mix(vec3<f32>(1f, 1f, 1f), mix((_e148.xyz * 1.25f), (_e152.xyz * 1.2f), vec3(smoothstep(0.55f, 0.95f, _e155))), vec3(smoothstep(0f, 0.5f, _e159)));
    let _e164 = uniforms.skyColor;
    let _e166 = low;
    sky = mix(vec3<f32>(1f, 1f, 1f), _e164.xyz, vec3(smoothstep(0.1f, 0.9f, _e166)));
    let _e170 = sky;
    let _e171 = low;
    let _e175 = sun;
    let _e176 = shade;
    let _e178 = sunUp;
    light = mix((_e170 * mix(1f, 0.6f, smoothstep(0f, 0.5f, _e171))), _e175, vec3(((1f - _e176) * _e178)));
    let _e183 = uniforms.dusk;
    let _e185 = low;
    let _e189 = light;
    light = (_e189 * (1f - ((0.4f * _e183) * smoothstep(0.85f, 1f, _e185))));
    let _e191 = c_1;
    let _e193 = light;
    let _e195 = min((_e191.xyz * _e193), vec3<f32>(1f, 1f, 1f));
    let _e197 = c_1[3u];
    return vec4<f32>(_e195.x, _e195.y, _e195.z, _e197);
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.reach = params.reach;
    uniforms.dusk = params.dusk;
    uniforms.goldColor = params.gold_color;
    uniforms.sunsetColor = params.sunset_color;
    uniforms.skyColor = params.sky_color;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
