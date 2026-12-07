// Adapted from gl-transitions@3.7.0 (KickSnare)
struct Params {
    punch: f32,
    spread: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    punch: f32,
    spread: f32,
}

var<private> uniforms: GlUniforms;


fn getToColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn pm(c: ptr<function, vec4<f32>>) -> vec4<f32> {
    let _e43 = (*c);
    let _e46 = (*c)[3u];
    let _e47 = (_e43.xyz * _e46);
    let _e49 = (*c)[3u];
    return vec4<f32>(_e47.x, _e47.y, _e47.z, _e49);
}

fn getFromColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn mirror(v: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e43 = (*v);
    let _e44 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e43 - (floor((_e43 / _e44)) * _e44)))));
}

fn beat(t: ptr<function, f32>) -> f32 {
    var local: f32;

    let _e44 = (*t);
    if (_e44 < 0f) {
        local = 0f;
    } else {
        let _e46 = (*t);
        let _e48 = (*t);
        local = ((_e46 * 22.2f) * exp((1f - (_e48 * 22f))));
    }
    let _e53 = local;
    return _e53;
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p: vec2<f32>;
    var low: f32;
    var high: f32;
    var kick: f32;
    var param: f32;
    var snare: f32;
    var param_1: f32;
    var split: f32;
    var pl: vec2<f32>;
    var ph: vec2<f32>;
    var r: vec2<f32>;
    var jit: f32;
    var gain: f32;
    var base: vec4<f32>;
    var i: i32;
    var f: f32;
    var a: f32;
    var d: vec2<f32>;
    var turn: f32;
    var l: f32;
    var h: f32;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var param_4: vec4<f32>;
    var param_5: vec2<f32>;
    var param_6: vec2<f32>;
    var param_7: vec4<f32>;
    var param_8: vec2<f32>;
    var param_9: vec2<f32>;
    var param_10: vec4<f32>;
    var param_11: vec2<f32>;
    var param_12: vec2<f32>;
    var param_13: vec4<f32>;
    var param_14: vec2<f32>;
    var param_15: vec2<f32>;
    var param_16: vec4<f32>;
    var param_17: vec2<f32>;
    var param_18: vec2<f32>;
    var param_19: vec4<f32>;
    var local_1: vec4<f32>;

    let _e83 = (*uv_2);
    p = (_e83 - vec2(0.5f));
    let _e87 = uniforms.progress;
    low = smoothstep(0.2f, 0.28f, _e87);
    let _e90 = uniforms.progress;
    high = smoothstep(0.6f, 0.68f, _e90);
    let _e93 = uniforms.progress;
    param = (_e93 - 0.2f);
    let _e95 = beat((&param));
    kick = _e95;
    let _e97 = uniforms.progress;
    param_1 = (_e97 - 0.6f);
    let _e99 = beat((&param_1));
    let _e101 = uniforms.progress;
    snare = (_e99 * (1f - smoothstep(0.8f, 1f, _e101)));
    let _e106 = uniforms.progress;
    let _e109 = uniforms.progress;
    split = (smoothstep(0.02f, 0.24f, _e106) * (1f - smoothstep(0.6f, 0.95f, _e109)));
    let _e113 = p;
    let _e115 = uniforms.punch;
    let _e116 = kick;
    pl = ((_e113 * (1f - (_e115 * _e116))) + vec2(0.5f));
    let _e122 = p;
    let _e123 = split;
    let _e127 = uniforms.punch;
    let _e128 = snare;
    ph = ((_e122 * ((1f - (0.1f * _e123)) - (_e127 * _e128))) + vec2(0.5f));
    let _e135 = uniforms.spread;
    let _e136 = split;
    let _e139 = uniforms.ratio;
    r = (vec2((_e135 * _e136)) / vec2<f32>(_e139, 1f));
    let _e143 = (*uv_2);
    let _e145 = uniforms.ratio;
    jit = fract((52.982918f * fract(dot(floor((((_e143 * vec2<f32>(_e145, 1f)) * 1080f) + vec2(0.283f))), vec2<f32>(0.06711056f, 0.00583715f)))));
    let _e156 = split;
    gain = (1f + (0.6f * _e156));
    base = vec4<f32>(0f, 0f, 0f, 0f);
    i = 0i;
    loop {
        let _e159 = i;
        if (_e159 < 14i) {
            let _e161 = i;
            f = f32(_e161);
            let _e163 = f;
            let _e165 = jit;
            a = ((_e163 * 2.4f) + (0.9f * _e165));
            let _e168 = f;
            let _e169 = jit;
            let _e173 = a;
            let _e175 = a;
            let _e179 = r;
            d = ((vec2<f32>(cos(_e173), sin(_e175)) * sqrt(((_e168 + _e169) / 14f))) * _e179);
            let _e181 = f;
            let _e182 = (_e181 * 5f);
            turn = (_e182 - (floor((_e182 / 14f)) * 14f));
            let _e187 = low;
            let _e189 = turn;
            l = clamp(((_e187 * 14f) - _e189), 0f, 1f);
            let _e192 = high;
            let _e194 = turn;
            let _e197 = gain;
            h = (clamp(((_e192 * 14f) - _e194), 0f, 1f) * _e197);
            let _e199 = l;
            if (_e199 < 1f) {
                let _e201 = l;
                let _e203 = pl;
                let _e204 = d;
                param_2 = (_e203 + _e204);
                let _e206 = mirror((&param_2));
                param_3 = _e206;
                let _e207 = getFromColor((&param_3));
                param_4 = _e207;
                let _e208 = pm((&param_4));
                let _e210 = base;
                base = (_e210 + (_e208 * (1f - _e201)));
            }
            let _e212 = l;
            if (_e212 > 0f) {
                let _e214 = l;
                let _e215 = pl;
                let _e216 = d;
                param_5 = (_e215 + _e216);
                let _e218 = mirror((&param_5));
                param_6 = _e218;
                let _e219 = getToColor((&param_6));
                param_7 = _e219;
                let _e220 = pm((&param_7));
                let _e222 = base;
                base = (_e222 + (_e220 * _e214));
            }
            let _e224 = h;
            let _e225 = gain;
            if (_e224 < _e225) {
                let _e227 = gain;
                let _e228 = h;
                let _e230 = ph;
                let _e231 = d;
                param_8 = (_e230 + _e231);
                let _e233 = mirror((&param_8));
                param_9 = _e233;
                let _e234 = getFromColor((&param_9));
                param_10 = _e234;
                let _e235 = pm((&param_10));
                let _e237 = base;
                base = (_e237 - (_e235 * (_e227 - _e228)));
            }
            let _e239 = h;
            if (_e239 > 0f) {
                let _e241 = h;
                let _e242 = ph;
                let _e243 = d;
                param_11 = (_e242 + _e243);
                let _e245 = mirror((&param_11));
                param_12 = _e245;
                let _e246 = getToColor((&param_12));
                param_13 = _e246;
                let _e247 = pm((&param_13));
                let _e249 = base;
                base = (_e249 - (_e247 * _e241));
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e251 = i;
            i = (_e251 + 1i);
        }
    }
    let _e253 = base;
    base = (_e253 / vec4(14f));
    let _e256 = gain;
    let _e257 = ph;
    param_14 = _e257;
    let _e258 = mirror((&param_14));
    param_15 = _e258;
    let _e259 = getFromColor((&param_15));
    param_16 = _e259;
    let _e260 = pm((&param_16));
    let _e261 = ph;
    param_17 = _e261;
    let _e262 = mirror((&param_17));
    param_18 = _e262;
    let _e263 = getToColor((&param_18));
    param_19 = _e263;
    let _e264 = pm((&param_19));
    let _e265 = high;
    let _e269 = base;
    base = (_e269 + (mix(_e260, _e264, vec4(_e265)) * _e256));
    let _e271 = kick;
    let _e272 = snare;
    let _e276 = base;
    let _e278 = (_e276.xyz * (1f + (0.3f * (_e271 + _e272))));
    base[0u] = _e278.x;
    base[1u] = _e278.y;
    base[2u] = _e278.z;
    let _e285 = base;
    base = clamp(_e285, vec4(0f), vec4(1f));
    let _e290 = base[3u];
    if (_e290 > 0f) {
        let _e292 = base;
        let _e295 = base[3u];
        let _e299 = min((_e292.xyz / vec3(_e295)), vec3(1f));
        let _e301 = base[3u];
        local_1 = vec4<f32>(_e299.x, _e299.y, _e299.z, _e301);
    } else {
        local_1 = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e306 = local_1;
    return _e306;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.punch = params.punch;
    uniforms.spread = params.spread;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
