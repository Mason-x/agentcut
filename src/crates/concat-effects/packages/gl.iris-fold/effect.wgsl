// Adapted from gl-transitions@3.7.0 (IrisFold)
struct Params {
    sides: f32,
    rounds: f32,
    twist: f32,
    shading: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    sides: i32,
    rounds: i32,
    twist: f32,
    shading: f32,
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
    var aspect: vec2<f32>;
    var q: vec2<f32>;
    var R: f32;
    var ns: f32;
    var N: f32;
    var L: f32;
    var tt: f32;
    var deco: f32;
    var w0_: f32;
    var turn: f32;
    var rot: vec2<f32>;
    var n: vec2<f32>;
    var col: vec4<f32>;
    var param: vec2<f32>;
    var to: vec4<f32>;
    var param_1: vec2<f32>;
    var i: i32;
    var k: f32;
    var s: f32;
    var lift: f32;
    var e: f32;
    var target_: f32;
    var d: f32;
    var landed: f32;
    var local: f32;
    var m: f32;
    var reach: f32;
    var sh: f32;
    var b: vec4<f32>;

    let _e80 = uniforms.ratio;
    aspect = vec2<f32>(_e80, 1f);
    let _e82 = (*uv_2);
    let _e85 = aspect;
    q = ((_e82 - vec2(0.5f)) * _e85);
    let _e87 = aspect;
    R = (0.5f * length(_e87));
    let _e91 = uniforms.sides;
    ns = clamp(f32(_e91), 3f, 6f);
    let _e94 = ns;
    let _e96 = uniforms.rounds;
    N = (_e94 * clamp(f32(_e96), 2f, 5f));
    let _e100 = N;
    let _e101 = ns;
    L = (_e100 - _e101);
    let _e104 = uniforms.progress;
    let _e108 = L;
    let _e109 = ns;
    tt = (pow(clamp((_e104 / 0.9f), 0f, 1f), 0.85f) * ((_e108 + (0.4f * (_e109 - 1f))) + 1.8f));
    let _e116 = uniforms.shading;
    let _e118 = uniforms.progress;
    deco = (_e116 * (1f - smoothstep(0.88f, 1f, _e118)));
    let _e122 = R;
    w0_ = (0.6f * _e122);
    let _e124 = ns;
    let _e127 = uniforms.twist;
    turn = ((6.2831855f / _e124) + _e127);
    let _e129 = turn;
    let _e131 = turn;
    rot = vec2<f32>(cos(_e129), sin(_e131));
    n = vec2<f32>(0.9553365f, 0.29552022f);
    let _e134 = (*uv_2);
    param = _e134;
    let _e135 = getFromColor((&param));
    col = _e135;
    let _e136 = (*uv_2);
    param_1 = _e136;
    let _e137 = getToColor((&param_1));
    to = _e137;
    i = 0i;
    loop {
        let _e138 = i;
        if (_e138 < 30i) {
            let _e140 = i;
            k = f32(_e140);
            let _e142 = k;
            let _e143 = N;
            if (_e142 >= _e143) {
                break;
            }
            let _e145 = tt;
            let _e146 = k;
            let _e147 = L;
            let _e148 = k;
            let _e149 = L;
            s = clamp(((_e145 - min(_e146, (_e147 + (0.4f * (_e148 - _e149))))) / 1.8f), 0f, 1f);
            let _e157 = s;
            if (_e157 <= 0f) {
                break;
            }
            let _e159 = s;
            lift = (1f - _e159);
            let _e161 = lift;
            let _e162 = lift;
            let _e164 = lift;
            e = (1f - ((_e161 * _e162) * _e164));
            let _e167 = R;
            let _e169 = k;
            let _e171 = L;
            target_ = mix((0.68f * _e167), -0.03f, min(((_e169 + 1f) / (_e171 + 1f)), 1f));
            let _e176 = q;
            let _e177 = n;
            let _e179 = target_;
            let _e181 = R;
            let _e183 = target_;
            let _e185 = e;
            d = ((dot(_e176, _e177) - _e179) - (((_e181 + 0.06f) - _e183) * (1f - _e185)));
            let _e189 = k;
            let _e190 = ns;
            if (_e189 < _e190) {
                local = 1f;
            } else {
                let _e192 = s;
                local = smoothstep(0.7f, 1f, _e192);
            }
            let _e194 = local;
            landed = _e194;
            let _e195 = d;
            let _e197 = w0_;
            let _e199 = w0_;
            let _e201 = d;
            let _e204 = landed;
            m = (smoothstep(-0.004f, 0.004f, _e195) * mix((1f - smoothstep((_e197 - 0.004f), (_e199 + 0.004f), _e201)), 1f, _e204));
            let _e207 = lift;
            reach = (0.025f + (0.03f * _e207));
            let _e210 = reach;
            let _e211 = d;
            let _e215 = d;
            let _e218 = landed;
            let _e220 = reach;
            let _e222 = d;
            let _e223 = w0_;
            let _e228 = w0_;
            let _e229 = d;
            sh = (((1f - smoothstep(0f, _e210, -(_e211))) * step(_e215, 0f)) + (((1f - _e218) * (1f - smoothstep(0f, (0.6f * _e220), (_e222 - _e223)))) * step(_e228, _e229)));
            let _e233 = lift;
            let _e236 = deco;
            let _e238 = sh;
            let _e240 = sh;
            let _e243 = col;
            let _e245 = (_e243.xyz * (1f - ((((0.4f + (0.2f * _e233)) * _e236) * _e238) * _e240)));
            col[0u] = _e245.x;
            col[1u] = _e245.y;
            col[2u] = _e245.z;
            let _e252 = to;
            b = _e252;
            let _e253 = b;
            let _e255 = deco;
            let _e258 = b[3u];
            let _e260 = d;
            let _e267 = mix(_e253.xyz, vec3<f32>(1f, 1f, 1f), vec3((((0.35f * _e255) * _e258) * exp((-(max(_e260, 0f)) / 0.005f)))));
            b[0u] = _e267.x;
            b[1u] = _e267.y;
            b[2u] = _e267.z;
            let _e274 = deco;
            let _e275 = w0_;
            let _e276 = d;
            let _e279 = k;
            let _e287 = lift;
            let _e292 = b;
            let _e294 = (_e292.xyz * (1f - (_e274 * (((0.12f * smoothstep(0f, _e275, _e276)) * select(0.5f, 1f, ((_e279 - (floor((_e279 / 2f)) * 2f)) < 0.5f))) + (0.1f * _e287)))));
            b[0u] = _e294.x;
            b[1u] = _e294.y;
            b[2u] = _e294.z;
            let _e301 = col;
            let _e302 = b;
            let _e303 = m;
            col = mix(_e301, _e302, vec4(_e303));
            let _e307 = n[0u];
            let _e309 = rot[0u];
            let _e312 = n[1u];
            let _e314 = rot[1u];
            let _e318 = n[0u];
            let _e320 = rot[1u];
            let _e323 = n[1u];
            let _e325 = rot[0u];
            n = vec2<f32>(((_e307 * _e309) - (_e312 * _e314)), ((_e318 * _e320) + (_e323 * _e325)));
            continue;
        } else {
            break;
        }
        continuing {
            let _e329 = i;
            i = (_e329 + 1i);
        }
    }
    let _e331 = col;
    return _e331;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.sides = i32(round(params.sides));
    uniforms.rounds = i32(round(params.rounds));
    uniforms.twist = params.twist;
    uniforms.shading = params.shading;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
