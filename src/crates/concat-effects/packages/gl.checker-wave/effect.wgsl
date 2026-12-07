// Adapted from gl-transitions@3.7.0 (CheckerWave)
struct Params {
    squares: f32,
    wave_amplitude: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    squares: f32,
    waveAmplitude: f32,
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
    var env: f32;
    var p1_: f32;
    var p2_: f32;
    var wave: f32;
    var dwdx: f32;
    var dwdy: f32;
    var waveUV: vec2<f32>;
    var grid: vec2<f32>;
    var cell: vec2<f32>;
    var f: vec2<f32>;
    var isLight: f32;
    var cheb: f32;
    var field: f32;
    var aa: f32;
    var thresh: f32;
    var mask: f32;
    var fromCol: vec4<f32>;
    var param: vec2<f32>;
    var toCol: vec4<f32>;
    var param_1: vec2<f32>;
    var result: vec4<f32>;
    var normal: vec3<f32>;
    var lightDir: vec3<f32>;
    var diffuse: f32;
    var neutralDiffuse: f32;
    var shade: f32;

    let _e64 = uniforms.progress;
    env = sin((_e64 * 3.1415927f));
    let _e68 = (*uv_2)[0u];
    let _e71 = (*uv_2)[1u];
    let _e75 = uniforms.progress;
    p1_ = (((_e68 * 7f) + (_e71 * 3.2f)) - (_e75 * 7.5f));
    let _e79 = (*uv_2)[1u];
    let _e82 = (*uv_2)[0u];
    let _e86 = uniforms.progress;
    p2_ = (((_e79 * 6f) - (_e82 * 2.4f)) + (_e86 * 4.8f));
    let _e89 = p1_;
    let _e92 = p2_;
    let _e97 = uniforms.waveAmplitude;
    let _e99 = env;
    wave = ((((sin(_e89) * 0.65f) + (sin(_e92) * 0.35f)) * _e97) * _e99);
    let _e101 = p1_;
    let _e105 = p2_;
    let _e111 = uniforms.waveAmplitude;
    let _e113 = env;
    dwdx = (((((cos(_e101) * 7f) * 0.65f) - ((cos(_e105) * 2.4f) * 0.35f)) * _e111) * _e113);
    let _e115 = p1_;
    let _e119 = p2_;
    let _e125 = uniforms.waveAmplitude;
    let _e127 = env;
    dwdy = (((((cos(_e115) * 3.2f) * 0.65f) + ((cos(_e119) * 6f) * 0.35f)) * _e125) * _e127);
    let _e129 = (*uv_2);
    let _e130 = dwdx;
    let _e131 = dwdy;
    waveUV = clamp((_e129 + (vec2<f32>(_e130, _e131) * 0.022f)), vec2(0f), vec2(1f));
    let _e139 = waveUV[0u];
    let _e141 = uniforms.ratio;
    let _e144 = waveUV[1u];
    let _e147 = uniforms.squares;
    grid = (vec2<f32>((_e139 * _e141), _e144) * _e147);
    let _e149 = grid;
    cell = floor(_e149);
    let _e151 = grid;
    f = (fract(_e151) - vec2(0.5f));
    let _e156 = cell[0u];
    let _e158 = cell[1u];
    let _e159 = (_e156 + _e158);
    isLight = (_e159 - (floor((_e159 / 2f)) * 2f));
    let _e165 = f[0u];
    let _e168 = f[1u];
    cheb = max(abs(_e165), abs(_e168));
    let _e171 = cheb;
    let _e173 = cheb;
    let _e174 = isLight;
    field = mix((1f - _e171), _e173, _e174);
    aa = 0.022f;
    let _e177 = uniforms.progress;
    let _e179 = wave;
    thresh = (mix(-0.04f, 1.04f, _e177) + (_e179 * 1.4f));
    let _e182 = thresh;
    let _e183 = aa;
    let _e185 = thresh;
    let _e186 = aa;
    let _e188 = field;
    mask = smoothstep((_e182 + _e183), (_e185 - _e186), _e188);
    let _e190 = waveUV;
    param = _e190;
    let _e191 = getFromColor((&param));
    fromCol = _e191;
    let _e192 = waveUV;
    param_1 = _e192;
    let _e193 = getToColor((&param_1));
    toCol = _e193;
    let _e194 = fromCol;
    let _e195 = toCol;
    let _e196 = mask;
    result = mix(_e194, _e195, vec4(_e196));
    let _e199 = dwdx;
    let _e202 = dwdy;
    normal = normalize(vec3<f32>((-(_e199) * 0.8f), (-(_e202) * 0.8f), 1f));
    lightDir = vec3<f32>(-0.43863317f, 0.58484423f, 0.6823183f);
    let _e207 = normal;
    let _e208 = lightDir;
    diffuse = dot(_e207, _e208);
    let _e211 = lightDir[2u];
    neutralDiffuse = _e211;
    let _e212 = diffuse;
    let _e213 = neutralDiffuse;
    let _e216 = env;
    shade = (1f + (((_e212 - _e213) * 0.55f) * _e216));
    let _e219 = shade;
    let _e220 = result;
    let _e222 = (_e220.xyz * _e219);
    result[0u] = _e222.x;
    result[1u] = _e222.y;
    result[2u] = _e222.z;
    let _e229 = result;
    return _e229;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.squares = params.squares;
    uniforms.waveAmplitude = params.wave_amplitude;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
