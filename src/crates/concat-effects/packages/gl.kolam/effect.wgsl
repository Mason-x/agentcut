// Adapted from gl-transitions@3.7.0 (Kolam)
struct Params {
    dots: f32,
    curl: f32,
    wobble: f32,
    flour: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    dots: f32,
    curl: f32,
    wobble: f32,
    flour: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn hash21(p: ptr<function, vec2<f32>>) -> f32 {
    var q: vec3<f32>;

    let _e53 = (*p);
    q = fract((_e53.xyx * 0.1031f));
    let _e57 = q;
    let _e58 = q;
    let _e63 = q;
    q = (_e63 + vec3(dot(_e57, (_e58.yzx + vec3(33.33f)))));
    let _e67 = q[0u];
    let _e69 = q[1u];
    let _e72 = q[2u];
    return fract(((_e67 + _e69) * _e72));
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

fn hash11(n: ptr<function, f32>) -> f32 {
    let _e52 = (*n);
    (*n) = fract((_e52 * 0.1031f));
    let _e55 = (*n);
    let _e57 = (*n);
    (*n) = (_e57 * (_e55 + 33.33f));
    let _e59 = (*n);
    let _e60 = (*n);
    let _e62 = (*n);
    (*n) = (_e62 * (_e59 + _e60));
    let _e64 = (*n);
    return fract(_e64);
}

fn strands(u: ptr<function, f32>, v: ptr<function, f32>, L: ptr<function, f32>, fam: ptr<function, f32>, p_1: ptr<function, f32>, aa: ptr<function, f32>) -> vec3<f32> {
    var sd: f32;
    var k0_: f32;
    var full: f32;
    var swell: f32;
    var i: i32;
    var k: f32;
    var sg: f32;
    var h: f32;
    var param: f32;
    var off: f32;
    var slope: f32;
    var d: f32;
    var t0_: f32;
    var head: f32;
    var behind: f32;
    var w: f32;

    sd = 1000f;
    let _e73 = (*u);
    k0_ = floor(_e73);
    let _e76 = uniforms.curl;
    let _e79 = uniforms.wobble;
    full = ((0.56f + _e76) + _e79);
    let _e81 = full;
    let _e82 = (*p_1);
    swell = (_e81 * smoothstep(0.25f, 1f, _e82));
    i = -2i;
    loop {
        let _e85 = i;
        if (_e85 <= 2i) {
            let _e87 = k0_;
            let _e88 = i;
            k = (_e87 + f32(_e88));
            let _e91 = k;
            sg = select(-1f, 1f, ((_e91 - (floor((_e91 / 2f)) * 2f)) < 0.5f));
            let _e98 = k;
            let _e100 = (*fam);
            param = ((_e98 * 7.13f) + (_e100 * 91.7f));
            let _e103 = hash11((&param));
            h = _e103;
            let _e105 = uniforms.curl;
            let _e106 = sg;
            let _e108 = (*v);
            let _e113 = uniforms.wobble;
            let _e114 = (*v);
            let _e116 = h;
            let _e121 = (*v);
            let _e123 = k;
            off = (((_e105 * _e106) * cos((3.1415927f * _e108))) + ((_e113 * sin(((_e114 * 1.9f) + (_e116 * 6.283f)))) * sin(((_e121 * 0.7f) + _e123))));
            let _e129 = uniforms.curl;
            let _e131 = (*v);
            slope = ((_e129 * 3.1415927f) * sin((3.1415927f * _e131)));
            let _e135 = (*u);
            let _e136 = k;
            let _e138 = off;
            let _e142 = slope;
            let _e143 = slope;
            d = (abs((_e135 - ((_e136 + 0.5f) + _e138))) / sqrt((1f + (_e142 * _e143))));
            let _e148 = h;
            let _e151 = (*fam);
            t0_ = ((0.02f + (0.3f * _e148)) + (_e151 * 0.05f));
            let _e154 = (*L);
            let _e157 = (*L);
            let _e159 = t0_;
            let _e160 = t0_;
            let _e162 = (*p_1);
            head = mix((-(_e154) - 0.6f), (_e157 + 0.6f), smoothstep(_e159, (_e160 + 0.3f), _e162));
            let _e165 = head;
            let _e166 = sg;
            let _e167 = (*v);
            behind = (_e165 - (_e166 * _e167));
            let _e170 = swell;
            let _e172 = behind;
            w = (max(0.07f, _e170) * smoothstep(0f, 0.5f, _e172));
            let _e175 = w;
            let _e176 = full;
            let _e177 = (*p_1);
            w = max(_e175, (_e176 * smoothstep(0.9f, 1f, _e177)));
            let _e181 = sd;
            let _e182 = d;
            let _e183 = w;
            let _e185 = w;
            sd = min(_e181, ((_e182 - _e183) + (4f * (1f - smoothstep(0f, 0.02f, _e185)))));
            continue;
        } else {
            break;
        }
        continuing {
            let _e191 = i;
            i = (_e191 + 1i);
        }
    }
    let _e193 = (*aa);
    let _e195 = sd;
    let _e198 = (*aa);
    let _e200 = sd;
    let _e204 = sd;
    return vec3<f32>((1f - smoothstep((-2f * _e193), 0f, _e195)), (1f - smoothstep(0f, (0.045f + _e198), abs(_e200))), (1f - smoothstep(0f, 0.12f, _e204)));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var q_1: vec2<f32>;
    var u_1: f32;
    var v_1: f32;
    var L_1: f32;
    var aa_1: f32;
    var a: vec3<f32>;
    var param_1: f32;
    var param_2: f32;
    var param_3: f32;
    var param_4: f32;
    var param_5: f32;
    var param_6: f32;
    var b: vec3<f32>;
    var param_7: f32;
    var param_8: f32;
    var param_9: f32;
    var param_10: f32;
    var param_11: f32;
    var param_12: f32;
    var band: f32;
    var rim: f32;
    var c: vec4<f32>;
    var param_13: vec2<f32>;
    var param_14: vec2<f32>;
    var fade: f32;
    var grain: f32;
    var param_15: vec2<f32>;
    var rimA: f32;
    var g: vec2<f32>;
    var dotA: f32;

    let _e82 = (*uv_2);
    let _e86 = uniforms.ratio;
    let _e90 = uniforms.dots;
    q_1 = (((_e82 - vec2(0.5f)) * vec2<f32>(_e86, 1f)) * _e90);
    let _e93 = q_1[0u];
    let _e95 = q_1[1u];
    u_1 = (((_e93 + _e95) * 0.70710677f) + 0.5f);
    let _e100 = q_1[0u];
    let _e102 = q_1[1u];
    v_1 = (((_e100 - _e102) * 0.70710677f) + 0.5f);
    let _e107 = uniforms.ratio;
    let _e111 = uniforms.dots;
    L_1 = (((((0.5f * _e107) + 0.5f) * _e111) * 0.70710677f) + 1f);
    let _e116 = uniforms.dots;
    aa_1 = (0.0017f * _e116);
    let _e118 = u_1;
    param_1 = _e118;
    let _e119 = v_1;
    param_2 = _e119;
    let _e120 = L_1;
    param_3 = _e120;
    param_4 = 0f;
    let _e122 = uniforms.progress;
    param_5 = _e122;
    let _e123 = aa_1;
    param_6 = _e123;
    let _e124 = strands((&param_1), (&param_2), (&param_3), (&param_4), (&param_5), (&param_6));
    a = _e124;
    let _e125 = v_1;
    param_7 = _e125;
    let _e126 = u_1;
    param_8 = _e126;
    let _e127 = L_1;
    param_9 = _e127;
    param_10 = 1f;
    let _e129 = uniforms.progress;
    param_11 = _e129;
    let _e130 = aa_1;
    param_12 = _e130;
    let _e131 = strands((&param_7), (&param_8), (&param_9), (&param_10), (&param_11), (&param_12));
    b = _e131;
    let _e133 = a[0u];
    let _e135 = b[0u];
    band = max(_e133, _e135);
    let _e138 = a[1u];
    let _e140 = b[0u];
    let _e144 = b[1u];
    let _e146 = a[0u];
    rim = max((_e138 * (1f - _e140)), (_e144 * (1f - _e146)));
    let _e150 = (*uv_2);
    param_13 = _e150;
    let _e151 = getFromColor((&param_13));
    let _e152 = (*uv_2);
    param_14 = _e152;
    let _e153 = getToColor((&param_14));
    let _e154 = band;
    c = mix(_e151, _e153, vec4(_e154));
    let _e158 = uniforms.progress;
    fade = (1f - smoothstep(0.85f, 1f, _e158));
    let _e163 = uniforms.flour[3u];
    let _e166 = a[2u];
    let _e168 = b[2u];
    let _e171 = band;
    let _e174 = fade;
    let _e177 = c;
    let _e179 = (_e177.xyz * (1f - ((((0.25f * _e163) * max(_e166, _e168)) * (1f - _e171)) * _e174)));
    c[0u] = _e179.x;
    c[1u] = _e179.y;
    c[2u] = _e179.z;
    let _e186 = (*uv_2);
    let _e188 = uniforms.ratio;
    param_15 = floor(((_e186 * vec2<f32>(_e188, 1f)) * 300f));
    let _e193 = hash21((&param_15));
    grain = _e193;
    let _e194 = rim;
    let _e195 = grain;
    let _e199 = fade;
    rimA = ((_e194 * (0.55f + (0.45f * _e195))) * _e199);
    let _e201 = u_1;
    let _e202 = v_1;
    let _e205 = u_1;
    let _e206 = v_1;
    g = (fract(vec2<f32>(_e201, _e202)) - step(vec2(0.5f), fract(vec2<f32>(_e205, _e206))));
    let _e212 = g;
    let _e217 = uniforms.progress;
    dotA = ((1f - smoothstep(0.07f, 0.1f, length(_e212))) * smoothstep(0f, 0.12f, _e217));
    let _e220 = grain;
    let _e223 = band;
    let _e226 = dotA;
    dotA = (_e226 * ((0.6f + (0.4f * _e220)) * (1f - _e223)));
    let _e228 = c;
    let _e230 = uniforms.flour;
    let _e231 = _e230.xyz;
    let _e233 = c[3u];
    let _e236 = uniforms.flour[3u];
    let _e242 = rimA;
    let _e243 = dotA;
    let _e247 = uniforms.flour[3u];
    return mix(_e228, vec4<f32>(_e231.x, _e231.y, _e231.z, max(_e233, _e236)), vec4((max(_e242, _e243) * _e247)));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.dots = params.dots;
    uniforms.curl = params.curl;
    uniforms.wobble = params.wobble;
    uniforms.flour = params.flour;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
