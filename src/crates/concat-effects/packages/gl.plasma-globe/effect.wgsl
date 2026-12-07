// Adapted from gl-transitions@3.7.0 (PlasmaGlobe)
struct Params {
    filaments: f32,
    writhe: f32,
    plasma_color: vec4<f32>,
    glow_color: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    filaments: f32,
    writhe: f32,
    plasmaColor: vec4<f32>,
    glowColor: vec4<f32>,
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

fn pgHash(p: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e74 = (*p);
    p3_ = fract((_e74.xyx * 0.1031f));
    let _e78 = p3_;
    let _e79 = p3_;
    let _e84 = p3_;
    p3_ = (_e84 + vec3(dot(_e78, (_e79.yzx + vec3(33.33f)))));
    let _e88 = p3_[0u];
    let _e90 = p3_[1u];
    let _e93 = p3_[2u];
    return fract(((_e88 + _e90) * _e93));
}

fn pgNoise(p_1: ptr<function, vec2<f32>>) -> f32 {
    var i: vec2<f32>;
    var f: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;

    let _e79 = (*p_1);
    i = floor(_e79);
    let _e81 = (*p_1);
    let _e82 = i;
    f = (_e81 - _e82);
    let _e84 = f;
    let _e85 = f;
    let _e87 = f;
    f = ((_e84 * _e85) * (vec2(3f) - (_e87 * 2f)));
    let _e92 = i;
    param = _e92;
    let _e93 = pgHash((&param));
    let _e94 = i;
    param_1 = (_e94 + vec2<f32>(1f, 0f));
    let _e96 = pgHash((&param_1));
    let _e98 = f[0u];
    let _e100 = i;
    param_2 = (_e100 + vec2<f32>(0f, 1f));
    let _e102 = pgHash((&param_2));
    let _e103 = i;
    param_3 = (_e103 + vec2<f32>(1f, 1f));
    let _e105 = pgHash((&param_3));
    let _e107 = f[0u];
    let _e110 = f[1u];
    return ((mix(mix(_e93, _e96, _e98), mix(_e102, _e105, _e107), _e110) * 2f) - 1f);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var q: vec2<f32>;
    var r: f32;
    var ang: f32;
    var t: f32;
    var n: f32;
    var spacing: f32;
    var env: f32;
    var push: f32;
    var reveal: f32;
    var core: f32;
    var halo: f32;
    var i_1: i32;
    var fi: f32;
    var h: f32;
    var param_4: vec2<f32>;
    var start: f32;
    var fa: f32;
    var wig: f32;
    var param_5: vec2<f32>;
    var param_6: vec2<f32>;
    var da: f32;
    var d: f32;
    var grow: f32;
    var w: f32;
    var s: f32;
    var fuzz: f32;
    var param_7: vec2<f32>;
    var shot: f32;
    var reach: f32;
    var wd: f32;
    var a: vec4<f32>;
    var param_8: vec2<f32>;
    var b: vec4<f32>;
    var param_9: vec2<f32>;
    var col: vec4<f32>;
    var luma: f32;
    var fringe: f32;
    var elec: f32;
    var light: vec3<f32>;

    let _e112 = (*uv_2);
    let _e116 = uniforms.ratio;
    q = ((_e112 - vec2(0.5f)) * vec2<f32>(_e116, 1f));
    let _e119 = q;
    r = length(_e119);
    let _e122 = q[1u];
    let _e124 = q[0u];
    ang = atan2(_e122, (_e124 + 0.000001f));
    let _e128 = uniforms.progress;
    t = (_e128 * 6f);
    let _e131 = uniforms.filaments;
    n = clamp(floor((_e131 + 0.5f)), 3f, 12f);
    let _e135 = n;
    spacing = (6.2831855f / _e135);
    let _e138 = uniforms.progress;
    let _e141 = uniforms.progress;
    env = (smoothstep(0f, 0.1f, _e138) * (1f - smoothstep(0.45f, 0.8f, _e141)));
    let _e146 = uniforms.progress;
    push = smoothstep(0.78f, 1f, _e146);
    let _e148 = push;
    let _e150 = push;
    push = (_e150 * (2.2f * _e148));
    reveal = 0f;
    core = 0f;
    halo = 0f;
    i_1 = 0i;
    loop {
        let _e152 = i_1;
        if (_e152 < 12i) {
            let _e154 = i_1;
            fi = f32(_e154);
            let _e156 = fi;
            let _e157 = n;
            if (_e156 >= _e157) {
                break;
            }
            let _e159 = fi;
            param_4 = vec2<f32>(_e159, 3.7f);
            let _e161 = pgHash((&param_4));
            h = _e161;
            let _e162 = h;
            start = (0.22f * _e162);
            let _e164 = spacing;
            let _e165 = fi;
            let _e166 = h;
            let _e169 = t;
            let _e171 = h;
            fa = (_e164 * ((_e165 + (0.3f * _e166)) + (0.2f * sin(((_e169 * 0.5f) + (6.2832f * _e171))))));
            let _e179 = uniforms.writhe;
            let _e180 = r;
            let _e182 = t;
            let _e185 = fi;
            param_5 = vec2<f32>(((_e180 * 4f) - (_e182 * 1.5f)), (_e185 * 5.3f));
            let _e188 = pgNoise((&param_5));
            let _e190 = r;
            let _e192 = t;
            let _e195 = fi;
            param_6 = vec2<f32>(((_e190 * 13f) - (_e192 * 3f)), (_e195 * 2.9f));
            let _e198 = pgNoise((&param_6));
            wig = (_e179 * ((0.7f * _e188) + (0.3f * _e198)));
            let _e202 = ang;
            let _e203 = fa;
            let _e205 = wig;
            let _e206 = spacing;
            let _e209 = r;
            da = ((_e202 - _e203) - ((_e205 * min(_e206, 0.9f)) * min(_e209, 0.8f)));
            let _e213 = da;
            let _e214 = (_e213 + 3.1415927f);
            da = ((_e214 - (floor((_e214 / 6.2831855f)) * 6.2831855f)) - 3.1415927f);
            let _e220 = da;
            let _e222 = r;
            d = (abs(_e220) * _e222);
            let _e224 = start;
            let _e226 = uniforms.progress;
            grow = smoothstep(_e224, 1f, _e226);
            let _e228 = grow;
            let _e229 = push;
            let _e231 = spacing;
            let _e233 = r;
            w = (((_e228 + _e229) * (0.04f + ((0.45f * _e231) * _e233))) - 0.004f);
            let _e238 = grow;
            s = (0.004f + (0.045f * _e238));
            let _e241 = grow;
            let _e243 = r;
            let _e245 = fi;
            let _e248 = da;
            let _e250 = t;
            param_7 = vec2<f32>(((_e243 * 9f) + (_e245 * 3f)), ((_e248 * 20f) + _e250));
            let _e253 = pgNoise((&param_7));
            fuzz = ((0.035f * _e241) * _e253);
            let _e255 = reveal;
            let _e256 = w;
            let _e257 = s;
            let _e259 = w;
            let _e260 = s;
            let _e262 = d;
            let _e263 = fuzz;
            reveal = max(_e255, (1f - smoothstep((_e256 - _e257), (_e259 + _e260), (_e262 + _e263))));
            let _e268 = start;
            let _e269 = start;
            let _e272 = uniforms.progress;
            shot = smoothstep(_e268, (_e269 + 0.1f), _e272);
            let _e274 = shot;
            let _e276 = shot;
            let _e279 = r;
            reach = (1f - smoothstep((1.6f * _e274), ((1.6f * _e276) + 0.08f), _e279));
            let _e282 = r;
            wd = (0.003f + (0.012f * _e282));
            let _e285 = core;
            let _e286 = shot;
            let _e287 = reach;
            let _e289 = d;
            let _e291 = d;
            let _e293 = wd;
            let _e294 = wd;
            core = max(_e285, ((_e286 * _e287) * exp(((-(_e289) * _e291) / (_e293 * _e294)))));
            let _e300 = shot;
            let _e301 = reach;
            let _e303 = d;
            let _e305 = r;
            let _e311 = halo;
            halo = (_e311 + ((_e300 * _e301) * exp((-(_e303) / (0.03f + (0.06f * _e305))))));
            continue;
        } else {
            break;
        }
        continuing {
            let _e313 = i_1;
            i_1 = (_e313 + 1i);
        }
    }
    let _e315 = (*uv_2);
    param_8 = _e315;
    let _e316 = getFromColor((&param_8));
    a = _e316;
    let _e317 = (*uv_2);
    param_9 = _e317;
    let _e318 = getToColor((&param_9));
    b = _e318;
    let _e319 = a;
    let _e320 = b;
    let _e321 = reveal;
    col = mix(_e319, _e320, vec4(_e321));
    let _e324 = env;
    let _e325 = reveal;
    let _e330 = col;
    let _e332 = (_e330.xyz * (1f - (_e324 * (0.55f - (0.25f * _e325)))));
    col[0u] = _e332.x;
    col[1u] = _e332.y;
    col[2u] = _e332.z;
    let _e339 = col;
    luma = dot(_e339.xyz, vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e342 = reveal;
    let _e344 = reveal;
    let _e349 = uniforms.glowColor[3u];
    fringe = (((4f * _e342) * (1f - _e344)) * _e349);
    let _e351 = col;
    let _e354 = uniforms.glowColor;
    let _e356 = luma;
    let _e361 = col[3u];
    let _e363 = fringe;
    let _e366 = mix(_e351.xyz, ((_e354.xyz * (0.35f + (0.9f * _e356))) * _e361), vec3((_e363 * 0.35f)));
    col[0u] = _e366.x;
    col[1u] = _e366.y;
    col[2u] = _e366.z;
    let _e373 = r;
    let _e378 = uniforms.progress;
    let _e382 = uniforms.progress;
    elec = ((exp((-(_e373) / 0.025f)) * smoothstep(0f, 0.08f, _e378)) * (1f - smoothstep(0.55f, 0.85f, _e382)));
    let _e388 = uniforms.plasmaColor[3u];
    let _e390 = uniforms.plasmaColor;
    let _e392 = env;
    let _e394 = core;
    let _e396 = halo;
    let _e402 = uniforms.plasmaColor;
    let _e406 = elec;
    light = ((((_e390.xyz * _e392) * ((0.85f * _e394) + (0.06f * min(_e396, 3f)))) + (mix(_e402.xyz, vec3<f32>(1f, 1f, 1f), vec3(0.6f)) * _e406)) * _e388);
    let _e410 = light;
    light = min(_e410, vec3<f32>(1f, 1f, 1f));
    let _e412 = light;
    let _e413 = col;
    let _e418 = col;
    let _e420 = (_e418.xyz + (_e412 * (vec3(1f) - _e413.xyz)));
    col[0u] = _e420.x;
    col[1u] = _e420.y;
    col[2u] = _e420.z;
    let _e428 = light[0u];
    let _e430 = light[1u];
    let _e432 = light[2u];
    let _e436 = col[3u];
    let _e440 = col[3u];
    col[3u] = (_e440 + (max(_e428, max(_e430, _e432)) * (1f - _e436)));
    let _e443 = col;
    return _e443;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.filaments = params.filaments;
    uniforms.writhe = params.writhe;
    uniforms.plasmaColor = params.plasma_color;
    uniforms.glowColor = params.glow_color;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
