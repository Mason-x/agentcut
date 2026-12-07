// Adapted from gl-transitions@3.7.0 (LavaLamp)
struct Params {
    viscosity: f32,
    glow_color: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    viscosity: f32,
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

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p: vec2<f32>;
    var env: f32;
    var grow: f32;
    var field: f32;
    var grad: vec2<f32>;
    var i: i32;
    var fi: f32;
    var seed: f32;
    var xBase: f32;
    var yStart: f32;
    var dir: f32;
    var center: vec2<f32>;
    var sizeVar: f32;
    var r: f32;
    var r2_: f32;
    var d: vec2<f32>;
    var denom: f32;
    var edgeW: f32;
    var blobMask: f32;
    var nxy: vec2<f32>;
    var refractOffset: vec2<f32>;
    var fromCol: vec4<f32>;
    var param: vec2<f32>;
    var toCol: vec4<f32>;
    var param_1: vec2<f32>;
    var baseCol: vec4<f32>;
    var normal: vec3<f32>;
    var lightDir: vec3<f32>;
    var spec: f32;
    var rim: f32;
    var domeSheen: f32;
    var waxGlow: vec3<f32>;
    var specular: vec3<f32>;

    let _e90 = (*uv_2);
    let _e94 = uniforms.ratio;
    p = ((_e90 - vec2(0.5f)) * vec2<f32>(_e94, 1f));
    let _e98 = uniforms.progress;
    let _e101 = uniforms.progress;
    env = ((4f * _e98) * (1f - _e101));
    let _e105 = uniforms.progress;
    let _e107 = uniforms.progress;
    grow = (_e105 * (1.45f - (0.45f * _e107)));
    field = 0f;
    grad = vec2<f32>(0f, 0f);
    i = 0i;
    loop {
        let _e111 = i;
        if (_e111 < 7i) {
            let _e113 = i;
            fi = f32(_e113);
            let _e115 = fi;
            seed = (_e115 * 1.6180339f);
            let _e117 = seed;
            let _e124 = uniforms.ratio;
            xBase = (((fract((sin((_e117 * 19.31f)) * 43758.547f)) - 0.5f) * _e124) * 0.88f);
            let _e127 = seed;
            yStart = ((fract((sin((_e127 * 37.17f)) * 28461.232f)) - 0.5f) * 0.85f);
            let _e134 = fi;
            dir = select(-1f, 1f, ((_e134 - (floor((_e134 / 2f)) * 2f)) < 0.5f));
            let _e141 = xBase;
            let _e143 = uniforms.progress;
            let _e145 = seed;
            let _e151 = uniforms.ratio;
            let _e154 = yStart;
            let _e155 = dir;
            let _e157 = uniforms.progress;
            center = vec2<f32>((_e141 + ((sin(((_e143 * 4.2f) + (_e145 * 5f))) * 0.12f) * _e151)), (_e154 + ((_e155 * (_e157 - 0.5f)) * 0.55f)));
            let _e163 = seed;
            sizeVar = (0.24f + (0.12f * fract((sin((_e163 * 73.11f)) * 19283.41f))));
            let _e170 = grow;
            let _e171 = sizeVar;
            let _e174 = uniforms.ratio;
            r = ((_e170 * _e171) * max(_e174, 1f));
            let _e177 = r;
            let _e178 = r;
            r2_ = (_e177 * _e178);
            let _e180 = p;
            let _e181 = center;
            d = (_e180 - _e181);
            let _e183 = d;
            let _e184 = d;
            denom = (dot(_e183, _e184) + 0.018f);
            let _e187 = r2_;
            let _e188 = denom;
            let _e190 = field;
            field = (_e190 + (_e187 / _e188));
            let _e192 = r2_;
            let _e194 = d;
            let _e196 = denom;
            let _e197 = denom;
            let _e201 = grad;
            grad = (_e201 + ((_e194 * (-2f * _e192)) / vec2((_e196 * _e197))));
            continue;
        } else {
            break;
        }
        continuing {
            let _e203 = i;
            i = (_e203 + 1i);
        }
    }
    let _e206 = uniforms.progress;
    let _e209 = field;
    field = (_e209 + (smoothstep(0.62f, 0.96f, _e206) * 2.8f));
    let _e212 = uniforms.viscosity;
    edgeW = clamp(_e212, 0.05f, 0.4f);
    let _e214 = edgeW;
    let _e216 = edgeW;
    let _e218 = field;
    blobMask = smoothstep((1f - _e214), (1f + _e216), _e218);
    let _e220 = grad;
    let _e221 = grad;
    nxy = (_e220 / vec2((1f + length(_e221))));
    let _e226 = nxy;
    let _e228 = env;
    refractOffset = ((_e226 * 0.065f) * _e228);
    let _e230 = (*uv_2);
    param = _e230;
    let _e231 = getFromColor((&param));
    fromCol = _e231;
    let _e232 = (*uv_2);
    let _e233 = refractOffset;
    let _e234 = blobMask;
    param_1 = clamp((_e232 + (_e233 * _e234)), vec2(0f), vec2(1f));
    let _e240 = getToColor((&param_1));
    toCol = _e240;
    let _e241 = fromCol;
    let _e242 = toCol;
    let _e243 = blobMask;
    baseCol = mix(_e241, _e242, vec4(_e243));
    let _e246 = nxy;
    let _e247 = (_e246 * 2.4f);
    normal = normalize(vec3<f32>(_e247.x, _e247.y, 1f));
    lightDir = vec3<f32>(-0.45341346f, 0.65493053f, 0.60455126f);
    let _e252 = lightDir;
    let _e254 = normal;
    spec = pow(max(dot(reflect(-(_e252), _e254), vec3<f32>(0f, 0f, 1f)), 0.0001f), 20f);
    let _e259 = blobMask;
    let _e260 = blobMask;
    rim = ((_e259 * (1f - _e260)) * 4f);
    let _e264 = blobMask;
    let _e265 = env;
    let _e268 = normal[2u];
    domeSheen = ((_e264 * _e265) * (1f - _e268));
    let _e272 = uniforms.glowColor;
    let _e276 = uniforms.glowColor[3u];
    let _e278 = rim;
    let _e280 = domeSheen;
    let _e284 = env;
    waxGlow = (((_e272.xyz * _e276) * ((_e278 * 0.55f) + (_e280 * 0.45f))) * _e284);
    let _e286 = spec;
    let _e288 = blobMask;
    let _e290 = env;
    specular = ((((vec3<f32>(1f, 1f, 1f) * _e286) * _e288) * _e290) * 0.65f);
    let _e293 = baseCol;
    let _e295 = waxGlow;
    let _e296 = specular;
    let _e299 = baseCol[3u];
    let _e301 = (_e293.xyz + ((_e295 + _e296) * _e299));
    let _e303 = baseCol[3u];
    return vec4<f32>(_e301.x, _e301.y, _e301.z, _e303);
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.viscosity = params.viscosity;
    uniforms.glowColor = params.glow_color;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
