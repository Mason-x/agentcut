// Adapted from gl-transitions@3.7.0 (PhotoDevelop)
struct Params {
    card: vec4<f32>,
    wash: f32,
    tint: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    card: vec4<f32>,
    wash: f32,
    tint: f32,
}

var<private> uniforms: GlUniforms;


fn gl_saturation(c: ptr<function, vec3<f32>>, s: ptr<function, f32>) -> vec3<f32> {
    var lum: f32;

    let _e45 = (*c);
    lum = dot(_e45, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e47 = lum;
    let _e49 = (*c);
    let _e50 = (*s);
    return mix(vec3(_e47), _e49, vec3(_e50));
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
    var a: vec4<f32>;
    var param: vec2<f32>;
    var b: vec4<f32>;
    var param_1: vec2<f32>;
    var p: f32;
    var split: f32;
    var cardAlpha: f32;
    var cardColor: vec3<f32>;
    var w: f32;
    var fromLum: f32;
    var wl: f32;
    var washed: vec3<f32>;
    var outgoing: vec3<f32>;
    var outAlpha: f32;
    var x: f32;
    var d: f32;
    var lum_1: f32;
    var dev: f32;
    var early: f32;
    var tinted: vec3<f32>;
    var param_2: vec3<f32>;
    var param_3: f32;
    var tone: vec3<f32>;
    var incoming: vec3<f32>;
    var inAlpha: f32;
    var color: vec3<f32>;
    var alpha: f32;

    let _e70 = (*uv_2);
    param = _e70;
    let _e71 = getFromColor((&param));
    a = _e71;
    let _e72 = (*uv_2);
    param_1 = _e72;
    let _e73 = getToColor((&param_1));
    b = _e73;
    let _e75 = uniforms.progress;
    p = _e75;
    let _e77 = uniforms.wash;
    split = mix(0.1f, 0.7f, clamp(_e77, 0f, 1f));
    let _e82 = uniforms.card[3u];
    let _e84 = a[3u];
    let _e86 = b[3u];
    let _e87 = split;
    let _e89 = split;
    let _e91 = p;
    cardAlpha = (_e82 * mix(_e84, _e86, smoothstep((0.6f * _e87), (_e89 + 0.1f), _e91)));
    let _e96 = uniforms.card;
    let _e98 = cardAlpha;
    cardColor = (_e96.xyz * _e98);
    let _e100 = split;
    let _e101 = p;
    w = smoothstep(0f, _e100, _e101);
    let _e103 = a;
    fromLum = dot(_e103.xyz, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e106 = w;
    let _e107 = fromLum;
    wl = clamp((_e106 * (1f + (0.5f * _e107))), 0f, 1f);
    let _e112 = a;
    let _e114 = fromLum;
    let _e116 = a;
    let _e120 = w;
    let _e124 = a[3u];
    washed = (mix(_e112.xyz, mix(vec3(_e114), _e116.xyz, vec3(0.4f)), vec3(_e120)) * _e124);
    let _e126 = washed;
    let _e127 = cardColor;
    let _e128 = wl;
    outgoing = mix(_e126, _e127, vec3(_e128));
    let _e132 = a[3u];
    let _e133 = cardAlpha;
    let _e134 = wl;
    outAlpha = mix(_e132, _e133, _e134);
    let _e136 = p;
    let _e137 = split;
    let _e139 = split;
    x = clamp(((_e136 - _e137) / max((1f - _e139), 0.001f)), 0f, 1f);
    let _e144 = x;
    d = (1f - pow((1f - _e144), 1.5f));
    let _e148 = b;
    lum_1 = dot(_e148.xyz, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e151 = d;
    let _e152 = lum_1;
    dev = clamp(((_e151 - (0.45f * _e152)) / 0.55f), 0f, 1f);
    let _e157 = dev;
    let _e158 = dev;
    let _e160 = dev;
    dev = ((_e157 * _e158) * (3f - (2f * _e160)));
    let _e164 = d;
    early = (1f - smoothstep(0.2f, 0.95f, _e164));
    let _e167 = d;
    let _e169 = b;
    param_2 = _e169.xyz;
    param_3 = smoothstep(0.3f, 1f, _e167);
    let _e171 = gl_saturation((&param_2), (&param_3));
    tinted = _e171;
    let _e172 = tinted;
    let _e173 = d;
    tinted = mix(vec3<f32>(0.6f, 0.6f, 0.6f), _e172, vec3(mix(0.55f, 1f, _e173)));
    let _e177 = lum_1;
    tone = mix(vec3<f32>(-0.2f, 0.06f, 0.1f), vec3<f32>(0.12f, -0.1f, 0.06f), vec3(smoothstep(0.15f, 0.6f, _e177)));
    let _e181 = tone;
    let _e183 = uniforms.tint;
    let _e185 = early;
    let _e187 = tinted;
    tinted = (_e187 + ((_e181 * _e183) * _e185));
    let _e189 = cardColor;
    let _e190 = tinted;
    let _e195 = b[3u];
    let _e197 = dev;
    incoming = mix(_e189, (clamp(_e190, vec3(0f), vec3(1f)) * _e195), vec3(_e197));
    let _e200 = cardAlpha;
    let _e202 = b[3u];
    let _e203 = dev;
    inAlpha = mix(_e200, _e202, _e203);
    let _e205 = p;
    let _e206 = split;
    let _e208 = outgoing;
    let _e209 = incoming;
    color = select(_e209, _e208, vec3((_e205 < _e206)));
    let _e212 = p;
    let _e213 = split;
    let _e215 = outAlpha;
    let _e216 = inAlpha;
    alpha = select(_e216, _e215, (_e212 < _e213));
    let _e218 = alpha;
    if (_e218 <= 0f) {
        return vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e220 = color;
    let _e221 = alpha;
    let _e226 = clamp((_e220 / vec3(_e221)), vec3(0f), vec3(1f));
    let _e227 = alpha;
    return vec4<f32>(_e226.x, _e226.y, _e226.z, _e227);
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.card = params.card;
    uniforms.wash = params.wash;
    uniforms.tint = params.tint;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
