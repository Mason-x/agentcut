// Adapted from gl-transitions@3.7.0 (Whirl)
struct Params {
    squares: f32,
    twist: f32,
    shadow: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    squares: f32,
    twist: f32,
    shadow: f32,
}

var<private> uniforms: GlUniforms;


fn premultiplied(c: ptr<function, vec4<f32>>) -> vec4<f32> {
    let _e38 = (*c);
    let _e41 = (*c)[3u];
    let _e42 = (_e38.xyz * _e41);
    let _e44 = (*c)[3u];
    return vec4<f32>(_e42.x, _e42.y, _e42.z, _e44);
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

fn mirrored(v: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e38 = (*v);
    let _e39 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e38 - (floor((_e38 / _e39)) * _e39)))));
}

fn picture(spot: ptr<function, vec3<f32>>) -> vec4<f32> {
    var st: vec2<f32>;
    var param: vec2<f32>;
    var local: vec4<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec4<f32>;

    let _e44 = (*spot);
    let _e47 = uniforms.ratio;
    param = ((_e44.xy / vec2<f32>(_e47, 1f)) + vec2(0.5f));
    let _e52 = mirrored((&param));
    st = _e52;
    let _e54 = (*spot)[2u];
    if (_e54 > 0.5f) {
        let _e56 = st;
        param_1 = _e56;
        let _e57 = getFromColor((&param_1));
        local = _e57;
    } else {
        let _e58 = st;
        param_2 = _e58;
        let _e59 = getToColor((&param_2));
        local = _e59;
    }
    let _e60 = local;
    param_3 = _e60;
    let _e61 = premultiplied((&param_3));
    return _e61;
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var n: f32;
    var P: vec2<f32>;
    var R: f32;
    var bend: f32;
    var gap: f32;
    var t: f32;
    var z: f32;
    var top: vec3<f32>;
    var under: vec3<f32>;
    var cover: f32;
    var shade: f32;
    var parent: bool;
    var i: i32;
    var k: f32;
    var h: f32;
    var u: f32;
    var v_1: f32;
    var local_1: f32;
    var local_2: f32;
    var a: f32;
    var q: vec2<f32>;
    var d: f32;
    var m: f32;
    var col: vec4<f32>;
    var param_4: vec3<f32>;
    var param_5: vec3<f32>;
    var local_3: vec4<f32>;

    let _e66 = uniforms.squares;
    n = ((2f * floor((clamp(_e66, 1f, 11f) * 0.5f))) + 1f);
    let _e72 = (*uv_2);
    let _e76 = uniforms.ratio;
    P = ((_e72 - vec2(0.5f)) * vec2<f32>(_e76, 1f));
    let _e80 = uniforms.ratio;
    R = ((0.5f * length(vec2<f32>(_e80, 1f))) + 0.02f);
    let _e86 = uniforms.twist;
    bend = clamp(_e86, -0.75f, 0.75f);
    let _e88 = bend;
    let _e90 = bend;
    gap = (log((cos(_e88) + abs(sin(_e90)))) + 0.1f);
    let _e97 = uniforms.progress;
    let _e99 = uniforms.progress;
    t = (_e97 * (1.5f - (0.5f * _e99)));
    let _e103 = gap;
    let _e104 = n;
    let _e107 = R;
    let _e112 = t;
    z = (((_e103 * (_e104 - 1f)) + log((1f + (_e107 / 0.07f)))) * _e112);
    let _e114 = P;
    top = vec3<f32>(_e114.x, _e114.y, 1f);
    let _e118 = top;
    under = _e118;
    cover = 1f;
    shade = 1f;
    parent = true;
    i = 0i;
    loop {
        let _e119 = i;
        if (_e119 < 11i) {
            let _e121 = i;
            k = f32(_e121);
            let _e123 = z;
            let _e124 = gap;
            let _e125 = k;
            h = (0.07f * (exp(max((_e123 - (_e124 * _e125)), 0f)) - 1f));
            let _e132 = k;
            let _e133 = n;
            let _e135 = h;
            if ((_e132 >= _e133) || (_e135 <= 0.0001f)) {
                break;
            }
            let _e138 = h;
            let _e139 = R;
            u = log((_e138 / (0.5f * _e139)));
            let _e143 = u;
            if (_e143 < -0.65f) {
                let _e145 = u;
                local_1 = _e145;
            } else {
                let _e146 = u;
                if (_e146 < 0.65f) {
                    let _e148 = u;
                    let _e151 = u;
                    local_2 = ((-((0.65f - _e148)) * (0.65f - _e151)) / 2.6f);
                } else {
                    local_2 = 0f;
                }
                let _e155 = local_2;
                local_1 = _e155;
            }
            let _e156 = local_1;
            v_1 = _e156;
            let _e157 = bend;
            let _e158 = gap;
            let _e160 = v_1;
            a = ((_e157 / _e158) * _e160);
            let _e162 = a;
            let _e165 = P[0u];
            let _e167 = a;
            let _e170 = P[1u];
            let _e173 = a;
            let _e176 = P[1u];
            let _e178 = a;
            let _e181 = P[0u];
            q = vec2<f32>(((cos(_e162) * _e165) + (sin(_e167) * _e170)), ((cos(_e173) * _e176) - (sin(_e178) * _e181)));
            let _e185 = h;
            let _e187 = q[0u];
            let _e190 = q[1u];
            d = (_e185 - max(abs(_e187), abs(_e190)));
            let _e194 = d;
            m = clamp((_e194 / 0.0025f), 0f, 1f);
            let _e197 = m;
            if (_e197 > 0f) {
                let _e199 = top;
                under = _e199;
                let _e200 = q;
                let _e201 = v_1;
                let _e205 = (_e200 * exp(-(max(_e201, -2.2f))));
                let _e206 = k;
                top = vec3<f32>(_e205.x, _e205.y, (_e206 - (floor((_e206 / 2f)) * 2f)));
                let _e214 = m;
                cover = _e214;
                shade = 1f;
            }
            let _e215 = parent;
            let _e216 = m;
            if (_e215 || (_e216 > 0f)) {
                let _e220 = uniforms.shadow;
                let _e222 = d;
                let _e224 = h;
                let _e229 = m;
                let _e233 = shade;
                shade = (_e233 * (1f - (((0.45f * _e220) * exp((min(_e222, 0f) / (0.22f * _e224)))) * (1f - _e229))));
            }
            let _e235 = m;
            parent = (_e235 > 0f);
            continue;
        } else {
            break;
        }
        continuing {
            let _e237 = i;
            i = (_e237 + 1i);
        }
    }
    let _e239 = under;
    param_4 = _e239;
    let _e240 = picture((&param_4));
    let _e241 = top;
    param_5 = _e241;
    let _e242 = picture((&param_5));
    let _e243 = cover;
    col = mix(_e240, _e242, vec4(_e243));
    let _e246 = shade;
    let _e247 = col;
    let _e249 = (_e247.xyz * _e246);
    col[0u] = _e249.x;
    col[1u] = _e249.y;
    col[2u] = _e249.z;
    let _e257 = col[3u];
    if (_e257 > 0f) {
        let _e259 = col;
        let _e262 = col[3u];
        let _e264 = (_e259.xyz / vec3(_e262));
        let _e266 = col[3u];
        local_3 = vec4<f32>(_e264.x, _e264.y, _e264.z, _e266);
    } else {
        local_3 = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e271 = local_3;
    return _e271;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.squares = params.squares;
    uniforms.twist = params.twist;
    uniforms.shadow = params.shadow;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
