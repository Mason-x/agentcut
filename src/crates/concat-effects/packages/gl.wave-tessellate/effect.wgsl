// Adapted from gl-transitions@3.7.0 (WaveTessellate)
struct Params {
    tiles: f32,
    wave_amp: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    tiles: f32,
    waveAmp: f32,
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
    var count: f32;
    var gridScale: vec2<f32>;
    var env: f32;
    var amp: f32;
    var g: vec2<f32>;
    var wy: f32;
    var wx: f32;
    var cell: vec2<f32>;
    var local: vec2<f32>;
    var parity: f32;
    var normX: f32;
    var normY: f32;
    var delay: f32;
    var tileP: f32;
    var flipAngle: f32;
    var flipScale: f32;
    var showTo: f32;
    var tileEnv: f32;
    var lx: f32;
    var slide: f32;
    var wxSample: f32;
    var wySample: f32;
    var gxSample: f32;
    var gySample: f32;
    var sampleUv: vec2<f32>;
    var col: vec4<f32>;
    var local_1: vec4<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var seam: f32;
    var bevelDark: f32;
    var tiltShade: f32;
    var phi_266_: bool;
    var phi_273_: bool;
    var phi_280_: bool;

    let _e65 = uniforms.tiles;
    count = max(floor((_e65 + 0.5f)), 2f);
    let _e69 = count;
    let _e71 = uniforms.ratio;
    let _e73 = count;
    gridScale = vec2<f32>((_e69 * _e71), _e73);
    let _e76 = uniforms.progress;
    let _e79 = uniforms.progress;
    env = ((4f * _e76) * (1f - _e79));
    let _e83 = uniforms.waveAmp;
    let _e84 = env;
    amp = (_e83 * _e84);
    let _e86 = (*uv_2);
    let _e87 = gridScale;
    g = (_e86 * _e87);
    let _e90 = g[1u];
    let _e91 = amp;
    let _e93 = g[0u];
    wy = (_e90 + (_e91 * sin((_e93 * 6.2831855f))));
    let _e99 = g[0u];
    let _e100 = amp;
    let _e101 = wy;
    wx = (_e99 + (_e100 * sin((_e101 * 6.2831855f))));
    let _e106 = wx;
    let _e107 = wy;
    cell = floor(vec2<f32>(_e106, _e107));
    let _e110 = wx;
    let _e111 = wy;
    local = fract(vec2<f32>(_e110, _e111));
    let _e115 = cell[0u];
    let _e117 = cell[1u];
    let _e118 = (_e115 + _e117);
    parity = (_e118 - (floor((_e118 / 2f)) * 2f));
    let _e124 = cell[0u];
    let _e126 = gridScale[0u];
    normX = clamp((_e124 / max(_e126, 1f)), 0f, 1f);
    let _e131 = cell[1u];
    let _e133 = gridScale[1u];
    normY = clamp((_e131 / max(_e133, 1f)), 0f, 1f);
    let _e137 = normX;
    let _e139 = normY;
    let _e142 = parity;
    delay = clamp((((_e137 * 0.28f) + (_e139 * 0.2f)) + (_e142 * 0.14f)), 0f, 0.62f);
    let _e146 = delay;
    let _e147 = delay;
    let _e150 = uniforms.progress;
    tileP = smoothstep(_e146, (_e147 + 0.38f), _e150);
    let _e152 = tileP;
    flipAngle = (_e152 * 3.1415927f);
    let _e154 = flipAngle;
    flipScale = abs(cos(_e154));
    let _e157 = tileP;
    showTo = step(0.5f, _e157);
    let _e159 = tileP;
    let _e161 = tileP;
    tileEnv = ((4f * _e159) * (1f - _e161));
    let _e165 = local[0u];
    let _e167 = flipScale;
    lx = (((_e165 - 0.5f) / max(_e167, 0.001f)) + 0.5f);
    let _e171 = lx;
    let _e173 = lx;
    if ((_e171 < 0f) || (_e173 > 1f)) {
        return vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e176 = tileP;
    let _e179 = parity;
    slide = ((sin((_e176 * 3.1415927f)) * ((_e179 * 2f) - 1f)) * 0.1f);
    let _e185 = cell[0u];
    let _e186 = lx;
    wxSample = (_e185 + _e186);
    let _e189 = cell[1u];
    let _e191 = local[1u];
    let _e192 = slide;
    wySample = (_e189 + clamp((_e191 + _e192), 0f, 1f));
    let _e196 = wxSample;
    let _e197 = amp;
    let _e198 = wySample;
    gxSample = (_e196 - (_e197 * sin((_e198 * 6.2831855f))));
    let _e203 = wySample;
    let _e204 = amp;
    let _e205 = gxSample;
    gySample = (_e203 - (_e204 * sin((_e205 * 6.2831855f))));
    let _e210 = gxSample;
    let _e211 = gySample;
    let _e213 = gridScale;
    sampleUv = (vec2<f32>(_e210, _e211) / _e213);
    let _e216 = sampleUv[0u];
    let _e217 = (_e216 < 0f);
    phi_266_ = _e217;
    if !(_e217) {
        let _e220 = sampleUv[0u];
        phi_266_ = (_e220 > 1f);
    }
    let _e223 = phi_266_;
    phi_273_ = _e223;
    if !(_e223) {
        let _e226 = sampleUv[1u];
        phi_273_ = (_e226 < 0f);
    }
    let _e229 = phi_273_;
    phi_280_ = _e229;
    if !(_e229) {
        let _e232 = sampleUv[1u];
        phi_280_ = (_e232 > 1f);
    }
    let _e235 = phi_280_;
    if _e235 {
        return vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e236 = showTo;
    if (_e236 < 0.5f) {
        let _e238 = sampleUv;
        param = _e238;
        let _e239 = getFromColor((&param));
        local_1 = _e239;
    } else {
        let _e240 = sampleUv;
        param_1 = _e240;
        let _e241 = getToColor((&param_1));
        local_1 = _e241;
    }
    let _e242 = local_1;
    col = _e242;
    let _e243 = lx;
    let _e244 = lx;
    let _e248 = local[1u];
    let _e250 = local[1u];
    seam = min(min(_e243, (1f - _e244)), min(_e248, (1f - _e250)));
    let _e254 = seam;
    let _e258 = tileEnv;
    bevelDark = (((1f - smoothstep(0f, 0.06f, _e254)) * 0.28f) * _e258);
    let _e260 = flipScale;
    let _e263 = tileEnv;
    tiltShade = mix(1f, (0.68f + (0.32f * _e260)), _e263);
    let _e265 = tiltShade;
    let _e266 = bevelDark;
    let _e269 = col;
    let _e271 = (_e269.xyz * (_e265 * (1f - _e266)));
    col[0u] = _e271.x;
    col[1u] = _e271.y;
    col[2u] = _e271.z;
    let _e278 = col;
    return _e278;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.tiles = params.tiles;
    uniforms.waveAmp = params.wave_amp;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
