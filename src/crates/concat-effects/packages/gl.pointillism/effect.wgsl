// Adapted from gl-transitions@3.7.0 (Pointillism)
struct Params {
    dot_scale: f32,
    swirl: f32,
    canvas_color: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    dotScale: f32,
    swirl: f32,
    canvasColor: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn hash22(p: ptr<function, vec2<f32>>) -> vec2<f32> {
    var p3_: vec3<f32>;

    let _e49 = (*p);
    p3_ = fract((_e49.xyx * vec3<f32>(0.1031f, 0.103f, 0.0973f)));
    let _e53 = p3_;
    let _e54 = p3_;
    let _e59 = p3_;
    p3_ = (_e59 + vec3(dot(_e53, (_e54.yzx + vec3(33.33f)))));
    let _e62 = p3_;
    let _e64 = p3_;
    let _e67 = p3_;
    return fract(((_e62.xx + _e64.yz) * _e67.zy));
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
    var env: f32;
    var morph: f32;
    var baseCol: vec4<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var grid: vec2<f32>;
    var swirlShift: vec2<f32>;
    var sp: vec2<f32>;
    var baseCell: vec2<f32>;
    var local: vec2<f32>;
    var bestDist: f32;
    var bestSite: vec2<f32>;
    var bestRand: vec2<f32>;
    var y: i32;
    var x: i32;
    var neighbor: vec2<f32>;
    var cell: vec2<f32>;
    var rnd: vec2<f32>;
    var param_2: vec2<f32>;
    var site: vec2<f32>;
    var diff: vec2<f32>;
    var ang: f32;
    var ca: f32;
    var sa: f32;
    var rotDiff: vec2<f32>;
    var d: f32;
    var dabUv: vec2<f32>;
    var cellMorph: f32;
    var dabCol: vec4<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<f32>;
    var luma: f32;
    var pureHue: vec3<f32>;
    var hueSplit: vec3<f32>;
    var dabMask: f32;
    var weave: f32;
    var paintRgb: vec3<f32>;
    var finalRgb: vec3<f32>;
    var finalAlpha: f32;

    let _e88 = uniforms.progress;
    let _e91 = uniforms.progress;
    env = (smoothstep(0f, 0.28f, _e88) * smoothstep(1f, 0.72f, _e91));
    let _e95 = uniforms.progress;
    morph = smoothstep(0.22f, 0.78f, _e95);
    let _e97 = (*uv_2);
    param = _e97;
    let _e98 = getFromColor((&param));
    let _e99 = (*uv_2);
    param_1 = _e99;
    let _e100 = getToColor((&param_1));
    let _e101 = morph;
    baseCol = mix(_e98, _e100, vec4(_e101));
    let _e105 = uniforms.dotScale;
    let _e107 = uniforms.ratio;
    let _e110 = uniforms.dotScale;
    grid = vec2<f32>((_e105 * _e107), _e110);
    let _e113 = (*uv_2)[1u];
    let _e116 = uniforms.progress;
    let _e121 = (*uv_2)[0u];
    let _e124 = uniforms.progress;
    let _e130 = uniforms.swirl;
    let _e132 = env;
    swirlShift = (((vec2<f32>(sin(((_e113 * 6.28318f) + (_e116 * 6.28318f))), cos(((_e121 * 6.28318f) - (_e124 * 6.28318f)))) * _e130) * _e132) * 1.4f);
    let _e135 = (*uv_2);
    let _e136 = grid;
    let _e138 = swirlShift;
    sp = ((_e135 * _e136) + _e138);
    let _e140 = sp;
    baseCell = floor(_e140);
    let _e142 = sp;
    local = fract(_e142);
    bestDist = 10f;
    bestSite = vec2<f32>(0f, 0f);
    bestRand = vec2<f32>(0f, 0f);
    y = -1i;
    loop {
        let _e144 = y;
        if (_e144 <= 1i) {
            x = -1i;
            loop {
                let _e146 = x;
                if (_e146 <= 1i) {
                    let _e148 = x;
                    let _e150 = y;
                    neighbor = vec2<f32>(f32(_e148), f32(_e150));
                    let _e153 = baseCell;
                    let _e154 = neighbor;
                    cell = (_e153 + _e154);
                    let _e156 = cell;
                    param_2 = _e156;
                    let _e157 = hash22((&param_2));
                    rnd = _e157;
                    let _e158 = neighbor;
                    let _e161 = rnd;
                    site = ((_e158 + vec2(0.18f)) + (_e161 * 0.64f));
                    let _e164 = local;
                    let _e165 = site;
                    diff = (_e164 - _e165);
                    let _e168 = rnd[0u];
                    ang = (_e168 * 6.28318f);
                    let _e170 = ang;
                    ca = cos(_e170);
                    let _e172 = ang;
                    sa = sin(_e172);
                    let _e174 = ca;
                    let _e176 = diff[0u];
                    let _e178 = sa;
                    let _e180 = diff[1u];
                    let _e183 = sa;
                    let _e185 = diff[0u];
                    let _e187 = ca;
                    let _e189 = diff[1u];
                    rotDiff = vec2<f32>(((_e174 * _e176) - (_e178 * _e180)), ((_e183 * _e185) + (_e187 * _e189)));
                    let _e194 = rotDiff[0u];
                    rotDiff[0u] = (_e194 * 1.35f);
                    let _e197 = rotDiff;
                    d = length(_e197);
                    let _e199 = d;
                    let _e200 = bestDist;
                    if (_e199 < _e200) {
                        let _e202 = d;
                        bestDist = _e202;
                        let _e203 = cell;
                        let _e206 = rnd;
                        bestSite = ((_e203 + vec2(0.18f)) + (_e206 * 0.64f));
                        let _e209 = rnd;
                        bestRand = _e209;
                    }
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e210 = x;
                    x = (_e210 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e212 = y;
            y = (_e212 + 1i);
        }
    }
    let _e214 = bestSite;
    let _e215 = swirlShift;
    let _e217 = grid;
    dabUv = clamp(((_e214 - _e215) / _e217), vec2(0f), vec2(1f));
    let _e223 = uniforms.progress;
    let _e225 = bestRand[0u];
    cellMorph = smoothstep(0.14f, 0.86f, (_e223 + ((_e225 - 0.5f) * 0.3f)));
    let _e230 = dabUv;
    param_3 = _e230;
    let _e231 = getFromColor((&param_3));
    let _e232 = dabUv;
    param_4 = _e232;
    let _e233 = getToColor((&param_4));
    let _e234 = cellMorph;
    dabCol = mix(_e231, _e233, vec4(_e234));
    let _e237 = dabCol;
    luma = dot(_e237.xyz, vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e240 = luma;
    let _e242 = dabCol;
    pureHue = mix(vec3(_e240), _e242.xyz, vec3(1.48f));
    let _e247 = bestRand[0u];
    let _e250 = bestRand[1u];
    let _e253 = bestRand[0u];
    let _e255 = bestRand[1u];
    hueSplit = (vec3<f32>((_e247 - 0.5f), (_e250 - 0.5f), (fract((_e253 + _e255)) - 0.5f)) * 0.18f);
    let _e261 = pureHue;
    let _e262 = hueSplit;
    pureHue = clamp((_e261 + _e262), vec3(0f), vec3(1f));
    let _e267 = bestDist;
    dabMask = smoothstep(0.58f, 0.24f, _e267);
    let _e270 = (*uv_2)[0u];
    let _e273 = uniforms.ratio;
    let _e278 = (*uv_2)[1u];
    weave = (0.96f + ((0.04f * sin(((_e270 * 260f) * _e273))) * sin((_e278 * 260f))));
    let _e284 = uniforms.canvasColor;
    let _e286 = weave;
    let _e288 = pureHue;
    let _e289 = dabMask;
    paintRgb = mix((_e284.xyz * _e286), _e288, vec3(_e289));
    let _e292 = baseCol;
    let _e294 = paintRgb;
    let _e295 = env;
    finalRgb = mix(_e292.xyz, _e294, vec3(_e295));
    let _e299 = baseCol[3u];
    let _e301 = dabCol[3u];
    let _e302 = env;
    finalAlpha = mix(_e299, _e301, _e302);
    let _e304 = finalRgb;
    let _e305 = finalAlpha;
    return vec4<f32>(_e304.x, _e304.y, _e304.z, _e305);
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.dotScale = params.dot_scale;
    uniforms.swirl = params.swirl;
    uniforms.canvasColor = params.canvas_color;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
