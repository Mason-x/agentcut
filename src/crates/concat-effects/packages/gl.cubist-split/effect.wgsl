// Adapted from gl-transitions@3.7.0 (CubistSplit)
struct Params {
    facets: f32,
    tilt: f32,
    warmth: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    facets: f32,
    tilt: f32,
    warmth: f32,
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

fn hash22(p: ptr<function, vec2<f32>>) -> vec2<f32> {
    var p3_: vec3<f32>;

    let _e54 = (*p);
    p3_ = fract((_e54.xyx * vec3<f32>(0.1031f, 0.103f, 0.0973f)));
    let _e58 = p3_;
    let _e59 = p3_;
    let _e64 = p3_;
    p3_ = (_e64 + vec3(dot(_e58, (_e59.yzx + vec3(33.33f)))));
    let _e67 = p3_;
    let _e69 = p3_;
    let _e72 = p3_;
    return fract(((_e67.xx + _e69.yz) * _e72.zy));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var bell: f32;
    var env: f32;
    var grid: vec2<f32>;
    var p_1: vec2<f32>;
    var baseCell: vec2<f32>;
    var local: vec2<f32>;
    var d1_: f32;
    var d2_: f32;
    var bestSite: vec2<f32>;
    var bestRand: vec2<f32>;
    var y: i32;
    var x: i32;
    var neighbor: vec2<f32>;
    var cell: vec2<f32>;
    var rnd: vec2<f32>;
    var param: vec2<f32>;
    var site: vec2<f32>;
    var d: f32;
    var planeCenter: vec2<f32>;
    var rnd2_: vec2<f32>;
    var param_1: vec2<f32>;
    var angle: f32;
    var slide: vec2<f32>;
    var planeScale: f32;
    var ca: f32;
    var sa: f32;
    var rel: vec2<f32>;
    var rotRel: vec2<f32>;
    var facetUv: vec2<f32>;
    var swapStart: f32;
    var planeSwap: f32;
    var facetCol: vec4<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var warmTone: vec3<f32>;
    var coolTone: vec3<f32>;
    var facetTint: vec3<f32>;
    var planeShade: f32;
    var rgb: vec3<f32>;
    var edgeSeam: f32;

    let _e94 = uniforms.progress;
    let _e97 = uniforms.progress;
    bell = ((4f * _e94) * (1f - _e97));
    let _e100 = bell;
    let _e101 = bell;
    env = (_e100 * (0.7f + (0.3f * _e101)));
    let _e106 = uniforms.facets;
    let _e108 = uniforms.ratio;
    let _e111 = uniforms.facets;
    grid = vec2<f32>((_e106 * _e108), _e111);
    let _e113 = (*uv_2);
    let _e114 = grid;
    p_1 = (_e113 * _e114);
    let _e116 = p_1;
    baseCell = floor(_e116);
    let _e118 = p_1;
    local = fract(_e118);
    d1_ = 10f;
    d2_ = 10f;
    bestSite = vec2<f32>(0f, 0f);
    bestRand = vec2<f32>(0f, 0f);
    y = -1i;
    loop {
        let _e120 = y;
        if (_e120 <= 1i) {
            x = -1i;
            loop {
                let _e122 = x;
                if (_e122 <= 1i) {
                    let _e124 = x;
                    let _e126 = y;
                    neighbor = vec2<f32>(f32(_e124), f32(_e126));
                    let _e129 = baseCell;
                    let _e130 = neighbor;
                    cell = (_e129 + _e130);
                    let _e132 = cell;
                    param = _e132;
                    let _e133 = hash22((&param));
                    rnd = _e133;
                    let _e134 = neighbor;
                    let _e137 = rnd;
                    site = ((_e134 + vec2(0.15f)) + (_e137 * 0.7f));
                    let _e140 = local;
                    let _e141 = site;
                    d = length((_e140 - _e141));
                    let _e144 = d;
                    let _e145 = d1_;
                    if (_e144 < _e145) {
                        let _e147 = d1_;
                        d2_ = _e147;
                        let _e148 = d;
                        d1_ = _e148;
                        let _e149 = cell;
                        let _e152 = rnd;
                        bestSite = ((_e149 + vec2(0.15f)) + (_e152 * 0.7f));
                        let _e155 = rnd;
                        bestRand = _e155;
                    } else {
                        let _e156 = d;
                        let _e157 = d2_;
                        if (_e156 < _e157) {
                            let _e159 = d;
                            d2_ = _e159;
                        }
                    }
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e160 = x;
                    x = (_e160 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e162 = y;
            y = (_e162 + 1i);
        }
    }
    let _e164 = bestSite;
    let _e165 = grid;
    planeCenter = (_e164 / _e165);
    let _e167 = bestSite;
    param_1 = (floor(_e167) + vec2(17.3f));
    let _e171 = hash22((&param_1));
    rnd2_ = _e171;
    let _e173 = bestRand[0u];
    let _e177 = uniforms.tilt;
    let _e179 = env;
    angle = ((((_e173 - 0.5f) * 2f) * _e177) * _e179);
    let _e181 = bestRand;
    let _e185 = env;
    slide = (((_e181 - vec2(0.5f)) * 0.22f) * _e185);
    let _e188 = rnd2_[0u];
    let _e191 = env;
    planeScale = (1f + (((_e188 - 0.5f) * 0.28f) * _e191));
    let _e194 = angle;
    ca = cos(_e194);
    let _e196 = angle;
    sa = sin(_e196);
    let _e198 = (*uv_2);
    let _e199 = planeCenter;
    let _e202 = uniforms.ratio;
    rel = ((_e198 - _e199) * vec2<f32>(_e202, 1f));
    let _e205 = ca;
    let _e207 = rel[0u];
    let _e209 = sa;
    let _e211 = rel[1u];
    let _e214 = sa;
    let _e216 = rel[0u];
    let _e218 = ca;
    let _e220 = rel[1u];
    let _e225 = uniforms.ratio;
    rotRel = (vec2<f32>(((_e205 * _e207) - (_e209 * _e211)), ((_e214 * _e216) + (_e218 * _e220))) / vec2<f32>(_e225, 1f));
    let _e228 = planeCenter;
    let _e229 = rotRel;
    let _e230 = planeScale;
    let _e233 = slide;
    facetUv = clamp(((_e228 + (_e229 * _e230)) + _e233), vec2(0f), vec2(1f));
    let _e239 = bestRand[1u];
    swapStart = (0.15f + (_e239 * 0.35f));
    let _e242 = swapStart;
    let _e243 = swapStart;
    let _e246 = uniforms.progress;
    planeSwap = smoothstep(_e242, (_e243 + 0.35f), _e246);
    let _e248 = facetUv;
    param_2 = _e248;
    let _e249 = getFromColor((&param_2));
    let _e250 = facetUv;
    param_3 = _e250;
    let _e251 = getToColor((&param_3));
    let _e252 = planeSwap;
    facetCol = mix(_e249, _e251, vec4(_e252));
    warmTone = vec3<f32>(1.1f, 0.96f, 0.8f);
    coolTone = vec3<f32>(0.8f, 0.92f, 1.06f);
    let _e255 = coolTone;
    let _e256 = warmTone;
    let _e258 = rnd2_[1u];
    facetTint = mix(_e255, _e256, vec3(step(0.5f, _e258)));
    let _e262 = rel;
    let _e263 = ca;
    let _e264 = sa;
    let _e269 = env;
    planeShade = (1f + (clamp((dot(_e262, vec2<f32>(_e263, _e264)) * 1.4f), -0.18f, 0.18f) * _e269));
    let _e272 = facetCol;
    let _e274 = facetCol;
    let _e276 = facetTint;
    let _e278 = planeShade;
    let _e281 = uniforms.warmth;
    let _e283 = env;
    rgb = mix(_e272.xyz, ((_e274.xyz * _e276) * _e278), vec3(((_e281 * 2.2f) * _e283)));
    let _e287 = d2_;
    let _e288 = d1_;
    let _e291 = env;
    edgeSeam = (smoothstep(0.045f, 0f, (_e287 - _e288)) * _e291);
    let _e293 = rgb;
    let _e294 = rgb;
    let _e297 = facetCol[3u];
    let _e300 = edgeSeam;
    rgb = mix(_e293, ((_e294 * 0.6f) + (vec3<f32>(0.1f, 0.09f, 0.07f) * _e297)), vec3((_e300 * 0.72f)));
    let _e304 = rgb;
    let _e306 = facetCol[3u];
    return vec4<f32>(_e304.x, _e304.y, _e304.z, _e306);
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.facets = params.facets;
    uniforms.tilt = params.tilt;
    uniforms.warmth = params.warmth;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
