// Adapted from gl-transitions@3.7.0 (ScratchOff)
struct Params {
    brush_size: f32,
    roughness: f32,
    foil_color: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    brushSize: f32,
    roughness: f32,
    foilColor: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn hash1(p: ptr<function, vec2<f32>>) -> f32 {
    let _e76 = (*p);
    return fract((sin(dot(_e76, vec2<f32>(127.1f, 311.7f))) * 43758.547f));
}

fn vnoise(p_1: ptr<function, vec2<f32>>) -> f32 {
    var i: vec2<f32>;
    var f: vec2<f32>;
    var u: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;

    let _e83 = (*p_1);
    i = floor(_e83);
    let _e85 = (*p_1);
    f = fract(_e85);
    let _e87 = f;
    let _e88 = f;
    let _e90 = f;
    u = ((_e87 * _e88) * (vec2(3f) - (_e90 * 2f)));
    let _e95 = i;
    param = _e95;
    let _e96 = hash1((&param));
    let _e97 = i;
    param_1 = (_e97 + vec2<f32>(1f, 0f));
    let _e99 = hash1((&param_1));
    let _e101 = u[0u];
    let _e103 = i;
    param_2 = (_e103 + vec2<f32>(0f, 1f));
    let _e105 = hash1((&param_2));
    let _e106 = i;
    param_3 = (_e106 + vec2<f32>(1f, 1f));
    let _e108 = hash1((&param_3));
    let _e110 = u[0u];
    let _e113 = u[1u];
    return mix(mix(_e96, _e99, _e101), mix(_e105, _e108, _e110), _e113);
}

fn sdSegment(p_2: ptr<function, vec2<f32>>, a: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>) -> f32 {
    var pa: vec2<f32>;
    var ba: vec2<f32>;
    var h: f32;

    let _e81 = (*p_2);
    let _e82 = (*a);
    pa = (_e81 - _e82);
    let _e84 = (*b);
    let _e85 = (*a);
    ba = (_e84 - _e85);
    let _e87 = pa;
    let _e88 = ba;
    let _e90 = ba;
    let _e91 = ba;
    h = clamp((dot(_e87, _e88) / max(dot(_e90, _e91), 0.0001f)), 0f, 1f);
    let _e96 = pa;
    let _e97 = ba;
    let _e98 = h;
    return length((_e96 - (_e97 * _e98)));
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
    var fromCol: vec4<f32>;
    var param_4: vec2<f32>;
    var toCol: vec4<f32>;
    var param_5: vec2<f32>;
    var ang: f32;
    var ca: f32;
    var sa: f32;
    var c: vec2<f32>;
    var q: vec2<f32>;
    var totalT: f32;
    var minDist: f32;
    var i_1: i32;
    var fi: f32;
    var segT: f32;
    var y0_: f32;
    var y1_: f32;
    var dir: f32;
    var a_1: vec2<f32>;
    var b_1: vec2<f32>;
    var param_6: vec2<f32>;
    var param_7: vec2<f32>;
    var param_8: vec2<f32>;
    var n1_: f32;
    var param_9: vec2<f32>;
    var n2_: f32;
    var param_10: vec2<f32>;
    var ragged: f32;
    var endBoost: f32;
    var effectiveR: f32;
    var edgeVal: f32;
    var revealed: f32;
    var rimFade: f32;
    var foilRim: f32;
    var crumbNoise: f32;
    var param_11: vec2<f32>;
    var crumbZone: f32;
    var crumbs: f32;
    var brushGrain: f32;
    var silverRgb: vec3<f32>;
    var lipShadow: f32;
    var shadedTo: vec4<f32>;
    var col: vec4<f32>;
    var foilMask: f32;
    var refAlpha: f32;

    let _e120 = (*uv_2);
    param_4 = _e120;
    let _e121 = getFromColor((&param_4));
    fromCol = _e121;
    let _e122 = (*uv_2);
    param_5 = _e122;
    let _e123 = getToColor((&param_5));
    toCol = _e123;
    ang = -0.52f;
    let _e124 = ang;
    ca = cos(_e124);
    let _e126 = ang;
    sa = sin(_e126);
    let _e128 = (*uv_2);
    c = (_e128 - vec2(0.5f));
    let _e132 = c[0u];
    let _e133 = ca;
    let _e136 = c[1u];
    let _e137 = sa;
    let _e141 = c[0u];
    let _e142 = sa;
    let _e145 = c[1u];
    let _e146 = ca;
    q = vec2<f32>(((_e132 * _e133) - (_e136 * _e137)), ((_e141 * _e142) + (_e145 * _e146)));
    let _e151 = uniforms.progress;
    totalT = (_e151 * 8f);
    minDist = 10f;
    i_1 = 0i;
    loop {
        let _e153 = i_1;
        if (_e153 < 8i) {
            let _e155 = i_1;
            fi = f32(_e155);
            let _e157 = totalT;
            let _e158 = fi;
            segT = clamp((_e157 - _e158), 0f, 1f);
            let _e161 = segT;
            if (_e161 > 0.0001f) {
                let _e163 = fi;
                y0_ = mix(0.82f, -0.82f, (_e163 / 7f));
                let _e166 = fi;
                y1_ = mix(0.82f, -0.82f, (min((_e166 + 1f), 7f) / 7f));
                let _e171 = fi;
                dir = select(-1f, 1f, ((_e171 - (floor((_e171 / 2f)) * 2f)) < 0.5f));
                let _e178 = dir;
                let _e180 = y0_;
                a_1 = vec2<f32>((-0.92f * _e178), _e180);
                let _e182 = dir;
                let _e184 = y0_;
                let _e185 = y1_;
                b_1 = vec2<f32>((0.92f * _e182), mix(_e184, _e185, 0.55f));
                let _e188 = minDist;
                let _e189 = a_1;
                let _e190 = b_1;
                let _e191 = segT;
                let _e194 = q;
                param_6 = _e194;
                let _e195 = a_1;
                param_7 = _e195;
                param_8 = mix(_e189, _e190, vec2(_e191));
                let _e196 = sdSegment((&param_6), (&param_7), (&param_8));
                minDist = min(_e188, _e196);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e198 = i_1;
            i_1 = (_e198 + 1i);
        }
    }
    let _e200 = q;
    param_9 = ((_e200 * 18f) + vec2<f32>(3.1f, 7.4f));
    let _e203 = vnoise((&param_9));
    n1_ = _e203;
    let _e204 = q;
    param_10 = ((_e204 * 48f) + vec2<f32>(11.3f, 2.7f));
    let _e207 = vnoise((&param_10));
    n2_ = _e207;
    let _e208 = n1_;
    let _e211 = n2_;
    let _e216 = uniforms.roughness;
    ragged = ((((_e208 - 0.5f) * 0.055f) + ((_e211 - 0.5f) * 0.024f)) * _e216);
    let _e219 = uniforms.progress;
    endBoost = (0.65f * smoothstep(0.82f, 0.99f, _e219));
    let _e223 = uniforms.brushSize;
    let _e225 = uniforms.progress;
    let _e228 = endBoost;
    effectiveR = ((_e223 * smoothstep(0f, 0.025f, _e225)) + _e228);
    let _e230 = minDist;
    let _e231 = effectiveR;
    let _e233 = ragged;
    edgeVal = ((_e230 - _e231) + _e233);
    let _e235 = edgeVal;
    revealed = smoothstep(0.012f, -0.012f, _e235);
    let _e237 = revealed;
    let _e239 = uniforms.progress;
    revealed = mix(_e237, 1f, smoothstep(0.95f, 1f, _e239));
    let _e243 = uniforms.progress;
    rimFade = (1f - smoothstep(0.9f, 1f, _e243));
    let _e246 = edgeVal;
    let _e251 = uniforms.progress;
    let _e254 = rimFade;
    foilRim = ((smoothstep(0.036f, 0f, abs((_e246 - 0.01f))) * smoothstep(0f, 0.02f, _e251)) * _e254);
    let _e256 = (*uv_2);
    let _e258 = uniforms.ratio;
    param_11 = floor((_e256 * vec2<f32>((120f * _e258), 120f)));
    let _e263 = hash1((&param_11));
    crumbNoise = _e263;
    let _e264 = edgeVal;
    let _e266 = edgeVal;
    crumbZone = (smoothstep(0f, -0.06f, _e264) * smoothstep(-0.14f, -0.02f, _e266));
    let _e269 = crumbNoise;
    let _e271 = crumbZone;
    let _e274 = uniforms.progress;
    crumbs = ((step(0.91f, _e269) * _e271) * (1f - smoothstep(0.88f, 1f, _e274)));
    let _e279 = q[0u];
    let _e281 = n1_;
    let _e287 = n2_;
    brushGrain = ((0.8f + (0.25f * sin(((_e279 * 260f) + (_e281 * 8f))))) + (0.15f * _e287));
    let _e291 = uniforms.foilColor;
    let _e293 = brushGrain;
    let _e295 = n2_;
    let _e296 = n2_;
    let _e298 = n2_;
    silverRgb = ((_e291.xyz * _e293) + (vec3<f32>(0.18f, 0.18f, 0.18f) * ((_e295 * _e296) * _e298)));
    let _e302 = edgeVal;
    let _e304 = edgeVal;
    let _e307 = rimFade;
    lipShadow = ((smoothstep(-0.035f, 0f, _e302) * smoothstep(0.012f, -0.005f, _e304)) * _e307);
    let _e309 = toCol;
    let _e311 = lipShadow;
    let _e314 = (_e309.xyz * (1f - (0.3f * _e311)));
    let _e316 = toCol[3u];
    shadedTo = vec4<f32>(_e314.x, _e314.y, _e314.z, _e316);
    let _e321 = fromCol;
    let _e322 = shadedTo;
    let _e323 = revealed;
    col = mix(_e321, _e322, vec4(_e323));
    let _e326 = foilRim;
    let _e328 = crumbs;
    foilMask = clamp(max((_e326 * 0.92f), (_e328 * 0.85f)), 0f, 1f);
    let _e333 = fromCol[3u];
    let _e335 = toCol[3u];
    refAlpha = max(_e333, _e335);
    let _e337 = col;
    let _e339 = silverRgb;
    let _e340 = foilMask;
    let _e343 = uniforms.foilColor[3u];
    let _e345 = refAlpha;
    let _e348 = mix(_e337.xyz, _e339, vec3(((_e340 * _e343) * _e345)));
    col[0u] = _e348.x;
    col[1u] = _e348.y;
    col[2u] = _e348.z;
    let _e356 = col[3u];
    let _e357 = foilMask;
    let _e360 = uniforms.foilColor[3u];
    let _e362 = refAlpha;
    col[3u] = max(_e356, ((_e357 * _e360) * _e362));
    let _e366 = col;
    return _e366;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.brushSize = params.brush_size;
    uniforms.roughness = params.roughness;
    uniforms.foilColor = params.foil_color;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
