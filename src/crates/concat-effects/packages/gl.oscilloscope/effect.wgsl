// Adapted from gl-transitions@3.7.0 (Oscilloscope)
struct Params {
    traces: f32,
    amplitude: f32,
    trace_color: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    traces: f32,
    amplitude: f32,
    traceColor: vec4<f32>,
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
    var morph: f32;
    var fromBase: vec4<f32>;
    var param: vec2<f32>;
    var toBase: vec4<f32>;
    var param_1: vec2<f32>;
    var baseCol: vec4<f32>;
    var yScaled: f32;
    var centerRow: f32;
    var traceEnergy: f32;
    var k: i32;
    var rIdx: f32;
    var sampleY: f32;
    var cFrom: vec4<f32>;
    var param_2: vec2<f32>;
    var cTo: vec4<f32>;
    var param_3: vec2<f32>;
    var cMix: vec4<f32>;
    var luma: f32;
    var carrier: f32;
    var waveY: f32;
    var dy: f32;
    var core: f32;
    var halo: f32;
    var gUv: vec2<f32>;
    var graticule: f32;
    var scopeBg: vec3<f32>;
    var clampedE: f32;
    var hotCore: vec3<f32>;
    var scopeRgb: vec3<f32>;
    var finalRgb: vec3<f32>;

    let _e81 = uniforms.progress;
    let _e84 = uniforms.progress;
    env = (smoothstep(0f, 0.3f, _e81) * smoothstep(1f, 0.7f, _e84));
    let _e88 = uniforms.progress;
    morph = smoothstep(0.2f, 0.8f, _e88);
    let _e90 = (*uv_2);
    param = _e90;
    let _e91 = getFromColor((&param));
    fromBase = _e91;
    let _e92 = (*uv_2);
    param_1 = _e92;
    let _e93 = getToColor((&param_1));
    toBase = _e93;
    let _e94 = fromBase;
    let _e95 = toBase;
    let _e96 = morph;
    baseCol = mix(_e94, _e95, vec4(_e96));
    let _e100 = (*uv_2)[1u];
    let _e102 = uniforms.traces;
    yScaled = (_e100 * _e102);
    let _e104 = yScaled;
    centerRow = floor(_e104);
    traceEnergy = 0f;
    k = -1i;
    loop {
        let _e106 = k;
        if (_e106 <= 1i) {
            let _e108 = centerRow;
            let _e109 = k;
            rIdx = (_e108 + f32(_e109));
            let _e112 = rIdx;
            let _e115 = uniforms.traces;
            sampleY = clamp(((_e112 + 0.5f) / _e115), 0f, 1f);
            let _e119 = (*uv_2)[0u];
            let _e120 = sampleY;
            param_2 = vec2<f32>(_e119, _e120);
            let _e122 = getFromColor((&param_2));
            cFrom = _e122;
            let _e124 = (*uv_2)[0u];
            let _e125 = sampleY;
            param_3 = vec2<f32>(_e124, _e125);
            let _e127 = getToColor((&param_3));
            cTo = _e127;
            let _e128 = cFrom;
            let _e129 = cTo;
            let _e130 = morph;
            cMix = mix(_e128, _e129, vec4(_e130));
            let _e133 = cMix;
            luma = dot(_e133.xyz, vec3<f32>(0.299f, 0.587f, 0.114f));
            let _e137 = (*uv_2)[0u];
            let _e139 = rIdx;
            let _e143 = uniforms.progress;
            let _e148 = luma;
            carrier = ((sin((((_e137 * 44f) + (_e139 * 2.1f)) + (_e143 * 16f))) * 0.08f) * _e148);
            let _e150 = rIdx;
            let _e152 = luma;
            let _e155 = uniforms.amplitude;
            let _e158 = carrier;
            waveY = (((_e150 + 0.5f) + ((_e152 - 0.5f) * _e155)) + _e158);
            let _e160 = yScaled;
            let _e161 = waveY;
            dy = abs((_e160 - _e161));
            let _e164 = dy;
            let _e168 = luma;
            core = (exp((-(_e164) * 14f)) * (0.35f + (0.85f * _e168)));
            let _e172 = dy;
            let _e177 = luma;
            halo = ((exp((-(_e172) * 3.8f)) * 0.28f) * _e177);
            let _e179 = core;
            let _e180 = halo;
            let _e183 = cMix[3u];
            let _e185 = traceEnergy;
            traceEnergy = (_e185 + ((_e179 + _e180) * _e183));
            continue;
        } else {
            break;
        }
        continuing {
            let _e187 = k;
            k = (_e187 + 1i);
        }
    }
    let _e189 = (*uv_2);
    gUv = fract((_e189 * vec2<f32>(10f, 8f)));
    let _e193 = gUv[0u];
    let _e195 = gUv[0u];
    let _e200 = gUv[1u];
    let _e202 = gUv[1u];
    graticule = (smoothstep(0.03f, 0f, min(_e193, (1f - _e195))) + smoothstep(0.03f, 0f, min(_e200, (1f - _e202))));
    let _e208 = uniforms.traceColor;
    let _e210 = graticule;
    scopeBg = (vec3<f32>(0.01f, 0.035f, 0.02f) + ((_e208.xyz * _e210) * 0.07f));
    let _e214 = traceEnergy;
    clampedE = clamp(_e214, 0f, 1.4f);
    let _e216 = clampedE;
    let _e217 = clampedE;
    let _e219 = clampedE;
    hotCore = ((vec3<f32>(0.75f, 1f, 0.85f) * ((_e216 * _e217) * _e219)) * 0.42f);
    let _e223 = scopeBg;
    let _e225 = uniforms.traceColor;
    let _e227 = traceEnergy;
    let _e230 = hotCore;
    scopeRgb = ((_e223 + (_e225.xyz * _e227)) + _e230);
    let _e232 = baseCol;
    let _e234 = scopeRgb;
    let _e235 = env;
    finalRgb = mix(_e232.xyz, _e234, vec3(_e235));
    let _e238 = finalRgb;
    let _e240 = baseCol[3u];
    return vec4<f32>(_e238.x, _e238.y, _e238.z, _e240);
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.traces = params.traces;
    uniforms.amplitude = params.amplitude;
    uniforms.traceColor = params.trace_color;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
