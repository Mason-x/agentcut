// Adapted from gl-transitions@3.7.0 (HoneycombFill)
struct Params {
    size: f32,
    honey_color: vec4<f32>,
    wax_color: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    size: f32,
    honeyColor: vec4<f32>,
    waxColor: vec4<f32>,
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

fn mirror(v: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e50 = (*v);
    let _e51 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e50 - (floor((_e50 / _e51)) * _e51)))));
}

fn gl_hash(p: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e51 = (*p);
    p3_ = fract((_e51.xyx * 0.1031f));
    let _e55 = p3_;
    let _e56 = p3_;
    let _e61 = p3_;
    p3_ = (_e61 + vec3(dot(_e55, (_e56.yzx + vec3(33.33f)))));
    let _e65 = p3_[0u];
    let _e67 = p3_[1u];
    let _e70 = p3_[2u];
    return fract(((_e65 + _e67) * _e70));
}

fn stage(center: ptr<function, vec2<f32>>, toCells: ptr<function, vec2<f32>>) -> f32 {
    var cy: f32;
    var start: f32;
    var param: vec2<f32>;

    let _e55 = (*center)[1u];
    let _e57 = (*toCells)[1u];
    cy = clamp(((_e55 / _e57) + 0.5f), 0f, 1f);
    let _e61 = (*center);
    param = ((_e61 * 7.13f) + vec2(3.1f));
    let _e65 = gl_hash((&param));
    let _e67 = cy;
    start = (0.42f * ((0.6f * _e65) + (0.4f * _e67)));
    let _e72 = uniforms.progress;
    let _e73 = start;
    return clamp(((_e72 - _e73) / 0.55f), 0f, 1f);
}

fn hexDist(p_1: ptr<function, vec2<f32>>) -> f32 {
    let _e50 = (*p_1);
    (*p_1) = abs(_e50);
    let _e53 = (*p_1)[0u];
    let _e54 = (*p_1);
    return max(_e53, dot(_e54, vec2<f32>(0.5f, 0.8660254f)));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var toCells_1: vec2<f32>;
    var p_2: vec2<f32>;
    var a: vec2<f32>;
    var b: vec2<f32>;
    var center_1: vec2<f32>;
    var q: vec2<f32>;
    var hd: f32;
    var param_1: vec2<f32>;
    var px: f32;
    var u: f32;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var fill: f32;
    var wall: f32;
    var level: f32;
    var below: f32;
    var inHoney: f32;
    var tint: f32;
    var toc: vec4<f32>;
    var param_4: vec2<f32>;
    var param_5: vec2<f32>;
    var amber: vec3<f32>;
    var honey: vec3<f32>;
    var surface: f32;
    var busy: f32;
    var from_: vec4<f32>;
    var param_6: vec2<f32>;
    var c: vec4<f32>;
    var aq: vec2<f32>;
    var side: vec2<f32>;
    var local: vec2<f32>;
    var other: f32;
    var param_7: vec2<f32>;
    var param_8: vec2<f32>;
    var comb: f32;
    var wax: f32;

    let _e87 = uniforms.ratio;
    let _e90 = uniforms.size;
    let _e93 = uniforms.ratio;
    toCells_1 = ((vec2<f32>(_e87, 1f) * _e90) / vec2(min(_e93, 1f)));
    let _e97 = (*uv_2);
    let _e100 = toCells_1;
    p_2 = ((_e97 - vec2(0.5f)) * _e100);
    let _e102 = p_2;
    a = ((floor((_e102 / vec2<f32>(1f, 1.7320508f))) + vec2(0.5f)) * vec2<f32>(1f, 1.7320508f));
    let _e108 = p_2;
    b = ((floor(((_e108 - vec2<f32>(0.5f, 0.8660254f)) / vec2<f32>(1f, 1.7320508f))) + vec2(1f)) * vec2<f32>(1f, 1.7320508f));
    let _e115 = p_2;
    let _e116 = a;
    let _e118 = p_2;
    let _e119 = a;
    let _e122 = p_2;
    let _e123 = b;
    let _e125 = p_2;
    let _e126 = b;
    let _e130 = a;
    let _e131 = b;
    center_1 = select(_e131, _e130, vec2((dot((_e115 - _e116), (_e118 - _e119)) < dot((_e122 - _e123), (_e125 - _e126)))));
    let _e134 = p_2;
    let _e135 = center_1;
    q = (_e134 - _e135);
    let _e137 = q;
    param_1 = _e137;
    let _e138 = hexDist((&param_1));
    hd = _e138;
    let _e140 = toCells_1[1u];
    px = (0.0015f * _e140);
    let _e142 = center_1;
    param_2 = _e142;
    let _e143 = toCells_1;
    param_3 = _e143;
    let _e144 = stage((&param_2), (&param_3));
    u = _e144;
    let _e145 = u;
    fill = smoothstep(0f, 0.62f, _e145);
    let _e147 = hd;
    wall = smoothstep(0.3f, 0.5f, _e147);
    let _e149 = fill;
    let _e151 = wall;
    let _e153 = fill;
    let _e155 = fill;
    level = (mix(-0.64f, 0.66f, _e149) + (((0.36f * _e151) * _e153) * (1f - _e155)));
    let _e159 = level;
    let _e161 = q[1u];
    below = (_e159 - _e161);
    let _e163 = px;
    let _e165 = px;
    let _e166 = below;
    inHoney = smoothstep(-(_e163), _e165, _e166);
    let _e170 = uniforms.honeyColor[3u];
    let _e171 = u;
    tint = (_e170 * (1f - smoothstep(0.55f, 1f, _e171)));
    let _e175 = (*uv_2);
    let _e176 = q;
    let _e178 = tint;
    let _e180 = toCells_1;
    param_4 = (_e175 - (((_e176 * 0.3f) * _e178) / _e180));
    let _e183 = mirror((&param_4));
    param_5 = _e183;
    let _e184 = getToColor((&param_5));
    toc = _e184;
    let _e185 = toc;
    let _e189 = toc[3u];
    let _e194 = uniforms.honeyColor;
    amber = (((_e185.xyz * 1.1f) + vec3((0.16f * _e189))) * _e194.xyz);
    let _e197 = toc;
    let _e199 = amber;
    let _e200 = tint;
    honey = mix(_e197.xyz, _e199, vec3(_e200));
    let _e203 = below;
    let _e208 = level;
    surface = (exp((-(max(_e203, 0f)) * 22f)) * smoothstep(0f, 0.08f, (0.66f - _e208)));
    let _e212 = tint;
    let _e214 = toc[3u];
    let _e217 = uniforms.honeyColor;
    let _e223 = surface;
    let _e225 = honey;
    honey = (_e225 + (((mix(_e217.xyz, vec3<f32>(1f, 1f, 1f), vec3(0.5f)) * (_e212 * _e214)) * 0.55f) * _e223));
    let _e227 = tint;
    let _e230 = q[1u];
    let _e235 = honey;
    honey = (_e235 * (1f - ((0.15f * _e227) * smoothstep(0.05f, 0.55f, -(_e230)))));
    let _e237 = u;
    busy = sin((3.1415927f * _e237));
    let _e240 = (*uv_2);
    param_6 = _e240;
    let _e241 = getFromColor((&param_6));
    from_ = _e241;
    let _e242 = busy;
    let _e244 = inHoney;
    let _e248 = from_;
    let _e250 = (_e248.xyz * (1f - ((0.14f * _e242) * (1f - _e244))));
    from_[0u] = _e250.x;
    from_[1u] = _e250.y;
    from_[2u] = _e250.z;
    let _e257 = from_;
    let _e258 = honey;
    let _e260 = toc[3u];
    let _e265 = inHoney;
    c = mix(_e257, vec4<f32>(_e258.x, _e258.y, _e258.z, _e260), vec4(_e265));
    let _e268 = q;
    aq = abs(_e268);
    let _e271 = aq[0u];
    let _e272 = aq;
    if (_e271 > dot(_e272, vec2<f32>(0.5f, 0.8660254f))) {
        let _e276 = q[0u];
        local = vec2<f32>(sign(_e276), 0f);
    } else {
        let _e279 = q;
        local = (vec2<f32>(0.5f, 0.8660254f) * sign(_e279));
    }
    let _e282 = local;
    side = _e282;
    let _e283 = center_1;
    let _e284 = side;
    param_7 = (_e283 + _e284);
    let _e286 = toCells_1;
    param_8 = _e286;
    let _e287 = stage((&param_7), (&param_8));
    other = sin((3.1415927f * _e287));
    let _e290 = busy;
    let _e291 = other;
    let _e294 = uniforms.progress;
    comb = max(max(_e290, _e291), (0.4f * sin((3.1415927f * _e294))));
    let _e299 = comb;
    let _e300 = px;
    let _e302 = px;
    let _e304 = hd;
    wax = (_e299 * smoothstep((0.455f - _e300), (0.455f + _e302), _e304));
    let _e307 = busy;
    let _e309 = hd;
    let _e312 = wax;
    let _e316 = c;
    let _e318 = (_e316.xyz * (1f - (((0.2f * _e307) * smoothstep(0.3f, 0.455f, _e309)) * (1f - _e312))));
    c[0u] = _e318.x;
    c[1u] = _e318.y;
    c[2u] = _e318.z;
    let _e325 = c;
    let _e328 = uniforms.waxColor;
    let _e331 = c[3u];
    let _e335 = uniforms.waxColor[3u];
    let _e337 = wax;
    let _e340 = mix(_e325.xyz, (_e328.xyz * _e331), vec3(((0.85f * _e335) * _e337)));
    c[0u] = _e340.x;
    c[1u] = _e340.y;
    c[2u] = _e340.z;
    let _e347 = c;
    return _e347;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.size = params.size;
    uniforms.honeyColor = params.honey_color;
    uniforms.waxColor = params.wax_color;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
