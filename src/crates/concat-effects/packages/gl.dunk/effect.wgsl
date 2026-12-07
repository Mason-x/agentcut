// Adapted from gl-transitions@3.7.0 (Dunk)
struct Params {
    hold: f32,
    stain: f32,
    coffee: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    hold: f32,
    stain: f32,
    coffee: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn getToColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn gl_hash(p: ptr<function, vec2<f32>>) -> f32 {
    var q: vec3<f32>;

    let _e62 = (*p);
    q = fract((_e62.xyx * 0.1031f));
    let _e66 = q;
    let _e67 = q;
    let _e72 = q;
    q = (_e72 + vec3(dot(_e66, (_e67.yzx + vec3(33.33f)))));
    let _e76 = q[0u];
    let _e78 = q[1u];
    let _e81 = q[2u];
    return fract(((_e76 + _e78) * _e81));
}

fn noise(p_1: ptr<function, vec2<f32>>) -> f32 {
    var i: vec2<f32>;
    var f: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;

    let _e67 = (*p_1);
    i = floor(_e67);
    let _e69 = (*p_1);
    f = fract(_e69);
    let _e71 = f;
    let _e72 = f;
    let _e74 = f;
    f = ((_e71 * _e72) * (vec2(3f) - (_e74 * 2f)));
    let _e79 = i;
    param = _e79;
    let _e80 = gl_hash((&param));
    let _e81 = i;
    param_1 = (_e81 + vec2<f32>(1f, 0f));
    let _e83 = gl_hash((&param_1));
    let _e85 = f[0u];
    let _e87 = i;
    param_2 = (_e87 + vec2<f32>(0f, 1f));
    let _e89 = gl_hash((&param_2));
    let _e90 = i;
    param_3 = (_e90 + vec2(1f));
    let _e93 = gl_hash((&param_3));
    let _e95 = f[0u];
    let _e98 = f[1u];
    return mix(mix(_e80, _e83, _e85), mix(_e89, _e93, _e95), _e98);
}

fn gl_luma(c: ptr<function, vec3<f32>>) -> f32 {
    let _e61 = (*c);
    return dot(_e61, vec3<f32>(0.299f, 0.587f, 0.114f));
}

fn getFromColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var R: vec2<f32>;
    var P: vec2<f32>;
    var slow: f32;
    var wsum: f32;
    var k: i32;
    var t: f32;
    var q_1: vec2<f32>;
    var wk: f32;
    var param_4: vec2<f32>;
    var param_5: vec3<f32>;
    var g: f32;
    var k_1: i32;
    var c_1: vec2<f32>;
    var param_6: vec2<f32>;
    var param_7: vec3<f32>;
    var rough: f32;
    var param_8: vec2<f32>;
    var param_9: vec2<f32>;
    var param_10: vec2<f32>;
    var h: f32;
    var e: f32;
    var A: f32;
    var front: f32;
    var s: f32;
    var wet: f32;
    var age: f32;
    var fade: f32;
    var a: vec4<f32>;
    var param_11: vec2<f32>;
    var b: vec4<f32>;
    var param_12: vec2<f32>;
    var tone: vec3<f32>;
    var damp: f32;
    var dry: vec3<f32>;
    var tint: f32;
    var param_13: vec2<f32>;
    var sepia: vec3<f32>;
    var param_14: vec3<f32>;
    var soaked: vec3<f32>;
    var tide: f32;

    let _e102 = uniforms.ratio;
    R = vec2<f32>(_e102, 1f);
    let _e104 = (*uv_2);
    let _e105 = R;
    P = (_e104 * _e105);
    slow = 0f;
    wsum = 0f;
    k = 0i;
    loop {
        let _e107 = k;
        if (_e107 < 12i) {
            let _e109 = k;
            t = ((f32(_e109) + 0.5f) / 12f);
            let _e113 = P;
            let _e114 = k;
            let _e119 = t;
            let _e123 = t;
            q_1 = (_e113 + vec2<f32>(((fract((f32(_e114) * 0.618f)) - 0.5f) * (0.12f + (0.5f * _e119))), (-0.4f * _e123)));
            let _e127 = t;
            wk = (1.5f - _e127);
            let _e129 = wk;
            let _e130 = q_1;
            let _e131 = R;
            param_4 = (vec2(1f) - abs((vec2(1f) - abs((_e130 / _e131)))));
            let _e139 = getFromColor((&param_4));
            param_5 = _e139.xyz;
            let _e141 = gl_luma((&param_5));
            let _e144 = slow;
            slow = (_e144 + (_e129 * (1f - _e141)));
            let _e146 = wk;
            let _e147 = wsum;
            wsum = (_e147 + _e146);
            continue;
        } else {
            break;
        }
        continuing {
            let _e149 = k;
            k = (_e149 + 1i);
        }
    }
    let _e151 = wsum;
    let _e152 = slow;
    slow = (_e152 / _e151);
    g = 0f;
    k_1 = 0i;
    loop {
        let _e154 = k_1;
        if (_e154 < 9i) {
            let _e156 = k_1;
            let _e157 = f32(_e156);
            let _e162 = k_1;
            c_1 = ((vec2<f32>((_e157 - (floor((_e157 / 3f)) * 3f)), floor((f32(_e162) / 3f))) + vec2(0.5f)) / vec2(3f));
            let _e171 = c_1;
            param_6 = _e171;
            let _e172 = getFromColor((&param_6));
            param_7 = _e172.xyz;
            let _e174 = gl_luma((&param_7));
            let _e176 = g;
            g = (_e176 + (1f - _e174));
            continue;
        } else {
            break;
        }
        continuing {
            let _e178 = k_1;
            k_1 = (_e178 + 1i);
        }
    }
    let _e180 = g;
    g = (_e180 / 9f);
    let _e182 = P;
    param_8 = (_e182 * 5f);
    let _e184 = noise((&param_8));
    let _e185 = P;
    param_9 = (_e185 * 19f);
    let _e187 = noise((&param_9));
    let _e190 = P;
    param_10 = (_e190 * 47f);
    let _e192 = noise((&param_10));
    rough = (0.08f * (((_e184 + (0.5f * _e187)) + (0.3f * _e192)) - 0.9f));
    let _e198 = (*uv_2)[1u];
    let _e199 = rough;
    h = clamp((_e198 + _e199), 0.0001f, 1f);
    let _e203 = uniforms.hold;
    let _e205 = slow;
    let _e206 = g;
    let _e211 = (*uv_2)[1u];
    e = exp((((-3.2f * _e203) * clamp((_e205 - _e206), -0.5f, 0.5f)) * smoothstep(0f, 0.35f, _e211)));
    let _e215 = h;
    let _e216 = e;
    A = pow(_e215, _e216);
    let _e219 = uniforms.progress;
    front = (1.02f * (1f - pow((1f - _e219), 1.6f)));
    let _e224 = front;
    let _e225 = A;
    let _e227 = h;
    let _e229 = e;
    let _e230 = A;
    s = (((_e224 - _e225) * _e227) / max((_e229 * _e230), 0.000001f));
    let _e234 = s;
    wet = smoothstep(0f, 0.004f, _e234);
    let _e236 = s;
    age = clamp((_e236 / 0.6f), 0f, 1f);
    let _e240 = uniforms.progress;
    let _e242 = uniforms.progress;
    let _e245 = uniforms.progress;
    fade = (1f - ((_e240 * _e242) * _e245));
    let _e248 = (*uv_2);
    param_11 = _e248;
    let _e249 = getFromColor((&param_11));
    a = _e249;
    let _e250 = (*uv_2);
    param_12 = _e250;
    let _e251 = getToColor((&param_12));
    b = _e251;
    let _e253 = uniforms.coffee;
    let _e257 = uniforms.coffee[0u];
    let _e260 = uniforms.coffee[1u];
    let _e264 = uniforms.coffee[2u];
    tone = (_e253.xyz / vec3(max(max(_e257, _e260), max(_e264, 0.01f))));
    let _e269 = s;
    let _e273 = wet;
    let _e277 = uniforms.progress;
    let _e283 = uniforms.coffee[3u];
    damp = ((((1f - smoothstep(0f, 0.05f, -(_e269))) * (1f - _e273)) * min((_e277 * 12f), 1f)) * _e283);
    let _e285 = a;
    let _e287 = tone;
    let _e289 = damp;
    let _e291 = damp;
    dry = (_e285.xyz * mix(vec3<f32>(1f, 1f, 1f), (_e287 * 0.75f), vec3(((0.45f * _e289) * _e291))));
    let _e297 = uniforms.stain;
    let _e300 = uniforms.coffee[3u];
    let _e302 = age;
    let _e303 = age;
    let _e307 = fade;
    let _e309 = P;
    param_13 = ((_e309 * 5f) + vec2(3f));
    let _e313 = noise((&param_13));
    tint = min(1f, ((((_e297 * _e300) * (1f - (_e302 * _e303))) * _e307) * (0.7f + (0.6f * _e313))));
    let _e318 = b;
    param_14 = _e318.xyz;
    let _e320 = gl_luma((&param_14));
    let _e322 = tone;
    let _e325 = uniforms.coffee;
    sepia = ((vec3(_e320) * _e322) + (_e325.xyz * 0.15f));
    let _e329 = b;
    let _e331 = b;
    let _e333 = tone;
    let _e336 = sepia;
    let _e339 = tint;
    soaked = mix(_e329.xyz, mix(((_e331.xyz * _e333) * 0.9f), _e336, vec3(0.6f)), vec3(_e339));
    let _e342 = wet;
    let _e343 = s;
    let _e347 = fade;
    let _e351 = uniforms.coffee[3u];
    tide = (((_e342 * (1f - smoothstep(0.004f, 0.03f, _e343))) * _e347) * _e351);
    let _e353 = soaked;
    let _e355 = uniforms.coffee;
    let _e357 = tide;
    soaked = mix(_e353, _e355.xyz, vec3((0.8f * _e357)));
    let _e361 = dry;
    let _e362 = soaked;
    let _e363 = wet;
    let _e365 = mix(_e361, _e362, vec3(_e363));
    let _e367 = a[3u];
    let _e369 = b[3u];
    let _e370 = wet;
    return vec4<f32>(_e365.x, _e365.y, _e365.z, mix(_e367, _e369, _e370));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.hold = params.hold;
    uniforms.stain = params.stain;
    uniforms.coffee = params.coffee;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
