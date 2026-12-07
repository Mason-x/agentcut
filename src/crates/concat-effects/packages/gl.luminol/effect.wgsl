// Adapted from gl-transitions@3.7.0 (Luminol)
struct Params {
    interval: f32,
    dim: f32,
    glow: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    interval: f32,
    dim: f32,
    glow: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn gl_hash(p: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e64 = (*p);
    p3_ = fract((_e64.xyx * 0.1031f));
    let _e68 = p3_;
    let _e69 = p3_;
    let _e74 = p3_;
    p3_ = (_e74 + vec3(dot(_e68, (_e69.yzx + vec3(33.33f)))));
    let _e78 = p3_[0u];
    let _e80 = p3_[1u];
    let _e83 = p3_[2u];
    return fract(((_e78 + _e80) * _e83));
}

fn vnoise(p_1: ptr<function, vec2<f32>>) -> f32 {
    var i: vec2<f32>;
    var f: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;

    let _e69 = (*p_1);
    i = floor(_e69);
    let _e71 = (*p_1);
    f = fract(_e71);
    let _e73 = f;
    let _e74 = f;
    let _e76 = f;
    f = ((_e73 * _e74) * (vec2(3f) - (_e76 * 2f)));
    let _e81 = i;
    param = _e81;
    let _e82 = gl_hash((&param));
    let _e83 = i;
    param_1 = (_e83 + vec2<f32>(1f, 0f));
    let _e85 = gl_hash((&param_1));
    let _e87 = f[0u];
    let _e89 = i;
    param_2 = (_e89 + vec2<f32>(0f, 1f));
    let _e91 = gl_hash((&param_2));
    let _e92 = i;
    param_3 = (_e92 + vec2(1f));
    let _e95 = gl_hash((&param_3));
    let _e97 = f[0u];
    let _e100 = f[1u];
    return mix(mix(_e82, _e85, _e87), mix(_e91, _e95, _e97), _e100);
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
    var p_2: vec2<f32>;
    var a0_: vec4<f32>;
    var param_4: vec2<f32>;
    var b0_: vec4<f32>;
    var param_5: vec2<f32>;
    var dark: f32;
    var lights: f32;
    var mist: f32;
    var spray: f32;
    var fresh: f32;
    var rough: f32;
    var param_6: vec2<f32>;
    var param_7: vec2<f32>;
    var i_1: i32;
    var fi: f32;
    var c: vec2<f32>;
    var param_8: vec2<f32>;
    var param_9: vec2<f32>;
    var t0_: f32;
    var age: f32;
    var R: f32;
    var param_10: vec2<f32>;
    var d: f32;
    var on: f32;
    var blot: f32;
    var fleck: f32;
    var param_11: vec2<f32>;
    var l: f32;
    var drops: f32;
    var param_12: vec2<f32>;
    var lum: vec3<f32>;
    var room: vec3<f32>;
    var col: vec3<f32>;

    let _e96 = (*uv_2);
    let _e98 = uniforms.ratio;
    p_2 = (_e96 * vec2<f32>(_e98, 1f));
    let _e101 = (*uv_2);
    param_4 = _e101;
    let _e102 = getFromColor((&param_4));
    a0_ = _e102;
    let _e103 = (*uv_2);
    param_5 = _e103;
    let _e104 = getToColor((&param_5));
    b0_ = _e104;
    let _e106 = uniforms.progress;
    dark = smoothstep(0f, 0.3f, _e106);
    let _e109 = uniforms.progress;
    lights = smoothstep(0.42f, 1f, _e109);
    mist = 0f;
    spray = 0f;
    fresh = 0f;
    let _e111 = p_2;
    param_6 = (_e111 * 7f);
    let _e113 = vnoise((&param_6));
    let _e115 = p_2;
    param_7 = (_e115 * 19f);
    let _e117 = vnoise((&param_7));
    rough = ((_e113 * 0.6f) + (_e117 * 0.4f));
    i_1 = 0i;
    loop {
        let _e120 = i_1;
        if (_e120 < 7i) {
            let _e122 = i_1;
            fi = f32(_e122);
            let _e124 = fi;
            param_8 = vec2<f32>(_e124, 3.7f);
            let _e126 = gl_hash((&param_8));
            let _e129 = fi;
            param_9 = vec2<f32>(_e129, 11.7f);
            let _e131 = gl_hash((&param_9));
            let _e136 = uniforms.ratio;
            c = (vec2<f32>(((_e126 * 0.8f) + 0.1f), ((_e131 * 0.7f) + 0.15f)) * vec2<f32>(_e136, 1f));
            let _e139 = fi;
            let _e142 = uniforms.interval;
            t0_ = (0.03f + ((_e139 * 0.058f) * _e142));
            let _e146 = uniforms.progress;
            let _e147 = t0_;
            age = clamp(((_e146 - _e147) / 0.45f), 0f, 1f);
            let _e151 = age;
            let _e154 = age;
            let _e157 = fi;
            param_10 = vec2<f32>(_e157, 1.3f);
            let _e159 = gl_hash((&param_10));
            R = (((0.25f + (0.55f * _e151)) * sqrt(_e154)) * (0.8f + (0.4f * _e159)));
            let _e163 = p_2;
            let _e164 = c;
            let _e167 = R;
            d = (length((_e163 - _e164)) / max(_e167, 0.001f));
            let _e170 = age;
            on = smoothstep(0f, 0.04f, _e170);
            let _e172 = d;
            let _e173 = rough;
            let _e178 = on;
            blot = (smoothstep(1f, 0.55f, (_e172 + (0.45f * (_e173 - 0.5f)))) * _e178);
            let _e180 = mist;
            let _e181 = blot;
            mist = max(_e180, _e181);
            let _e183 = fresh;
            let _e184 = blot;
            let _e185 = age;
            let _e188 = age;
            fresh = max(_e183, ((_e184 * (1f - _e185)) * (1f - _e188)));
            let _e192 = spray;
            let _e193 = d;
            let _e195 = age;
            let _e198 = on;
            spray = max(_e192, ((smoothstep(1.8f, 1.05f, _e193) * (1f - _e195)) * _e198));
            continue;
        } else {
            break;
        }
        continuing {
            let _e201 = i_1;
            i_1 = (_e201 + 1i);
        }
    }
    let _e203 = p_2;
    param_11 = (floor((_e203 * 140f)) + vec2(7f));
    let _e208 = gl_hash((&param_11));
    let _e210 = spray;
    fleck = (step(0.975f, _e208) * _e210);
    let _e212 = b0_;
    l = dot(_e212.xyz, vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e215 = mist;
    let _e216 = p_2;
    param_12 = floor((_e216 * 260f));
    let _e219 = gl_hash((&param_12));
    drops = (_e215 * (0.75f + (0.25f * smoothstep(0.3f, 0.9f, _e219))));
    let _e225 = uniforms.glow;
    let _e229 = uniforms.glow[3u];
    let _e231 = l;
    let _e234 = drops;
    let _e236 = fresh;
    let _e240 = fleck;
    lum = ((_e225.xyz * _e229) * max((((0.12f + (0.8f * _e231)) * _e234) * (0.6f + (0.6f * _e236))), (0.75f * _e240)));
    let _e244 = a0_;
    let _e247 = uniforms.dim;
    let _e249 = dark;
    room = (_e244.xyz * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.8f, 0.95f, 1.25f) * _e247), vec3(_e249)));
    let _e253 = mist;
    let _e255 = dark;
    let _e258 = room;
    room = (_e258 * (1f - ((0.8f * _e253) * _e255)));
    let _e260 = room;
    let _e261 = lum;
    let _e263 = b0_;
    let _e266 = mist;
    let _e269 = dark;
    col = (_e260 + (((_e261 * 1.15f) + ((_e263.xyz * 0.15f) * _e266)) * _e269));
    let _e272 = col;
    let _e273 = b0_;
    let _e275 = lights;
    col = mix(_e272, _e273.xyz, vec3(_e275));
    let _e278 = col;
    let _e280 = min(_e278, vec3(1f));
    let _e282 = a0_[3u];
    let _e284 = b0_[3u];
    let _e285 = lights;
    let _e286 = mist;
    let _e287 = dark;
    return vec4<f32>(_e280.x, _e280.y, _e280.z, mix(_e282, _e284, max(_e285, (_e286 * _e287))));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.interval = params.interval;
    uniforms.dim = params.dim;
    uniforms.glow = params.glow;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
