// Adapted from gl-transitions@3.7.0 (BentRays)
struct Params {
    rays: f32,
    turns: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    rays: f32,
    turns: f32,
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

fn stair(s: ptr<function, f32>, m: ptr<function, f32>) -> f32 {
    var f: f32;

    let _e44 = (*s);
    f = ((2f * fract(_e44)) - 1f);
    let _e48 = (*s);
    let _e51 = f;
    let _e54 = f;
    let _e56 = (*m);
    return ((floor(_e48) + 0.5f) + ((0.5f * sign(_e51)) * pow(abs(_e54), _e56)));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var asp: vec2<f32>;
    var count: f32;
    var k: f32;
    var m_1: f32;
    var soft: f32;
    var spin: f32;
    var sum: vec4<f32>;
    var i: i32;
    var o: vec2<f32>;
    var p: vec2<f32>;
    var lr: f32;
    var odd: f32;
    var a: f32;
    var b: f32;
    var g: f32;
    var late: bool;
    var param: f32;
    var param_1: f32;
    var q: vec2<f32>;
    var c: vec4<f32>;
    var local: vec4<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;

    let _e66 = uniforms.ratio;
    asp = vec2<f32>(_e66, 1f);
    let _e69 = uniforms.rays;
    count = max(floor((_e69 + 0.5f)), 1f);
    let _e74 = uniforms.progress;
    let _e77 = uniforms.progress;
    k = (smoothstep(0f, 0.4f, _e74) * (1f - smoothstep(0.6f, 1f, _e77)));
    let _e81 = k;
    m_1 = (1f / max((1f - _e81), 0.03f));
    let _e85 = k;
    soft = (16f * pow(_e85, 8f));
    let _e89 = uniforms.turns;
    let _e92 = uniforms.progress;
    spin = ((6.2831855f * _e89) * _e92);
    sum = vec4<f32>(0f, 0f, 0f, 0f);
    i = 0i;
    loop {
        let _e94 = i;
        if (_e94 < 16i) {
            let _e96 = i;
            let _e97 = f32(_e96);
            let _e102 = i;
            o = ((vec2<f32>((_e97 - (floor((_e97 / 4f)) * 4f)), floor((f32(_e102) / 4f))) - vec2(1.5f)) / vec2(1200f));
            let _e111 = (*uv_2);
            let _e114 = asp;
            let _e116 = o;
            let _e117 = k;
            p = (((_e111 - vec2(0.5f)) * _e114) + (_e116 * _e117));
            let _e120 = p;
            let _e127 = uniforms.progress;
            lr = ((log((max(length(_e120), 0.001f) / 0.4f)) / 0.7f) - (1.1f * _e127));
            let _e130 = lr;
            let _e131 = floor(_e130);
            odd = (_e131 - (floor((_e131 / 2f)) * 2f));
            let _e137 = p[1u];
            let _e139 = p[0u];
            let _e141 = odd;
            let _e144 = lr;
            let _e149 = odd;
            a = (atan2(_e137, _e139) + ((1f - (2f * _e141)) * (acos(exp((-0.7f * fract(_e144)))) - (1.0519f * _e149))));
            let _e154 = a;
            let _e155 = spin;
            let _e158 = count;
            b = (((_e154 - _e155) / 6.2831855f) * _e158);
            let _e161 = uniforms.progress;
            let _e163 = b;
            let _e164 = floor(_e163);
            let _e165 = count;
            g = smoothstep(0f, 0.3f, ((_e161 - 0.25f) - (0.2f * fract(((_e164 - (floor((_e164 / _e165)) * _e165)) * 0.618f)))));
            let _e175 = b;
            let _e177 = g;
            late = (fract(_e175) < ((_e177 * 1.02f) - 0.01f));
            let _e181 = b;
            param = _e181;
            let _e182 = m_1;
            param_1 = _e182;
            let _e183 = stair((&param), (&param_1));
            let _e184 = count;
            let _e187 = spin;
            a = (((_e183 / _e184) * 6.2831855f) + _e187);
            let _e189 = a;
            let _e191 = a;
            let _e195 = uniforms.progress;
            q = (vec2<f32>(cos(_e189), sin(_e191)) * (0.4f - (0.12f * _e195)));
            let _e199 = p;
            let _e200 = q;
            let _e201 = k;
            let _e204 = asp;
            let _e208 = soft;
            let _e209 = o;
            q = (((mix(_e199, _e200, vec2(_e201)) / _e204) + vec2(0.5f)) + (_e209 * _e208));
            let _e212 = q;
            let _e213 = vec2(2f);
            q = (vec2(1f) - abs((vec2(1f) - (_e212 - (floor((_e212 / _e213)) * _e213)))));
            let _e223 = late;
            if _e223 {
                let _e224 = q;
                param_2 = _e224;
                let _e225 = getToColor((&param_2));
                local = _e225;
            } else {
                let _e226 = q;
                param_3 = _e226;
                let _e227 = getFromColor((&param_3));
                local = _e227;
            }
            let _e228 = local;
            c = _e228;
            let _e229 = c;
            let _e232 = c[3u];
            let _e233 = (_e229.xyz * _e232);
            let _e235 = c[3u];
            let _e240 = sum;
            sum = (_e240 + vec4<f32>(_e233.x, _e233.y, _e233.z, _e235));
            continue;
        } else {
            break;
        }
        continuing {
            let _e242 = i;
            i = (_e242 + 1i);
        }
    }
    let _e244 = sum;
    let _e247 = sum[3u];
    let _e250 = (_e244.xyz / vec3(max(_e247, 0.00001f)));
    let _e252 = sum[3u];
    return vec4<f32>(_e250.x, _e250.y, _e250.z, (_e252 / 16f));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.rays = params.rays;
    uniforms.turns = params.turns;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
