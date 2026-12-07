// Adapted from gl-transitions@3.7.0 (HandPlane)
struct Params {
    lanes: f32,
    seed: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    lanes: f32,
    seed: f32,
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

fn bandOf(lane: ptr<function, f32>, uv_2: ptr<function, vec2<f32>>, n: ptr<function, f32>) -> f32 {
    var by: f32;
    var m: f32;

    let _e50 = (*uv_2)[1u];
    let _e51 = (*n);
    let _e53 = (*lane);
    by = (((((_e50 * _e51) - _e53) - 0.5f) / 1.2f) + 0.5f);
    let _e59 = (*uv_2)[0u];
    let _e61 = uniforms.ratio;
    let _e64 = (*lane);
    m = (0.03f * sin((((_e59 * _e61) * 23f) + (_e64 * 5f))));
    let _e69 = m;
    let _e71 = m;
    let _e72 = by;
    let _e74 = m;
    let _e76 = m;
    let _e77 = by;
    return (smoothstep((_e69 - 0.03f), _e71, _e72) * smoothstep((_e74 - 0.03f), _e76, (1f - _e77)));
}

fn stride(n_1: ptr<function, f32>) -> f32 {
    let _e45 = (*n_1);
    return select(3f, 5f, ((_e45 - (floor((_e45 / 3f)) * 3f)) == 0f));
}

fn progressOf(lane_1: ptr<function, f32>, n_2: ptr<function, f32>) -> f32 {
    var start: f32;
    var param: f32;
    var f: f32;

    let _e49 = (*lane_1);
    let _e50 = (*n_2);
    param = _e50;
    let _e51 = stride((&param));
    let _e54 = uniforms.seed;
    let _e55 = ((_e49 * _e51) + _e54);
    let _e56 = (*n_2);
    let _e61 = (*n_2);
    start = (((_e55 - (floor((_e55 / _e56)) * _e56)) / max((_e61 - 1f), 1f)) * 0.42f);
    let _e67 = uniforms.progress;
    let _e68 = start;
    f = clamp(((_e67 - _e68) / 0.58f), 0f, 1f);
    let _e72 = f;
    let _e73 = f;
    let _e74 = f;
    let _e76 = f;
    return mix(_e72, ((_e73 * _e74) * (3f - (2f * _e76))), 0.5f);
}

fn gl_transition(uv_3: ptr<function, vec2<f32>>) -> vec4<f32> {
    var n_3: f32;
    var own: f32;
    var nb: f32;
    var lo: f32;
    var hi: f32;
    var param_1: f32;
    var param_2: f32;
    var s: f32;
    var px: f32;
    var rmax: f32;
    var cut: f32;
    var col: vec4<f32>;
    var cv: f32;
    var shadow: f32;
    var k: i32;
    var lane_2: f32;
    var e: f32;
    var param_3: f32;
    var param_4: f32;
    var X: f32;
    var r: f32;
    var band: f32;
    var param_5: f32;
    var param_6: vec2<f32>;
    var param_7: f32;
    var live: f32;
    var d: f32;
    var u: f32;
    var a: f32;
    var sx: f32;
    var c: vec4<f32>;
    var param_8: vec2<f32>;
    var cov: f32;
    var local: vec4<f32>;
    var back: vec4<f32>;
    var param_9: vec2<f32>;
    var param_10: vec2<f32>;
    var phi_268_: bool;

    let _e83 = uniforms.lanes;
    n_3 = floor((_e83 + 0.5f));
    let _e87 = (*uv_3)[1u];
    let _e88 = n_3;
    let _e91 = n_3;
    own = min(floor((_e87 * _e88)), (_e91 - 1f));
    let _e94 = own;
    let _e96 = (*uv_3)[1u];
    let _e97 = n_3;
    nb = (_e94 + select(1f, -1f, (fract((_e96 * _e97)) < 0.5f)));
    let _e103 = own;
    let _e104 = nb;
    lo = min(_e103, _e104);
    let _e106 = own;
    let _e107 = nb;
    hi = max(_e106, _e107);
    let _e109 = lo;
    let _e110 = n_3;
    param_1 = _e110;
    let _e111 = stride((&param_1));
    let _e114 = uniforms.seed;
    let _e115 = ((_e109 * _e111) + _e114);
    let _e116 = n_3;
    let _e121 = hi;
    let _e122 = n_3;
    param_2 = _e122;
    let _e123 = stride((&param_2));
    let _e126 = uniforms.seed;
    let _e127 = ((_e121 * _e123) + _e126);
    let _e128 = n_3;
    if ((_e115 - (floor((_e115 / _e116)) * _e116)) > (_e127 - (floor((_e127 / _e128)) * _e128))) {
        let _e134 = lo;
        s = _e134;
        let _e135 = hi;
        lo = _e135;
        let _e136 = s;
        hi = _e136;
    }
    let _e138 = (*uv_3)[0u];
    let _e140 = uniforms.ratio;
    px = (_e138 * _e140);
    let _e142 = n_3;
    rmax = (0.6f / _e142);
    cut = 0f;
    col = vec4<f32>(0f, 0f, 0f, 0f);
    cv = 0f;
    shadow = 0f;
    k = 0i;
    loop {
        let _e144 = k;
        if (_e144 < 2i) {
            let _e146 = k;
            let _e148 = lo;
            let _e149 = hi;
            lane_2 = select(_e149, _e148, (_e146 == 0i));
            let _e151 = lane_2;
            let _e152 = (_e151 < 0f);
            phi_268_ = _e152;
            if !(_e152) {
                let _e154 = lane_2;
                let _e155 = n_3;
                phi_268_ = (_e154 > (_e155 - 1f));
            }
            let _e159 = phi_268_;
            if _e159 {
                continue;
            }
            let _e160 = lane_2;
            param_3 = _e160;
            let _e161 = n_3;
            param_4 = _e161;
            let _e162 = progressOf((&param_3), (&param_4));
            e = _e162;
            let _e163 = rmax;
            let _e166 = uniforms.ratio;
            let _e167 = rmax;
            let _e171 = e;
            X = mix((-0.9f * _e163), ((_e166 + (2f * _e167)) + 0.01f), _e171);
            let _e173 = rmax;
            let _e174 = X;
            let _e176 = uniforms.ratio;
            r = (_e173 * (0.4f + (0.6f * sqrt(clamp((_e174 / _e176), 0f, 1f)))));
            let _e183 = lane_2;
            param_5 = _e183;
            let _e184 = (*uv_3);
            param_6 = _e184;
            let _e185 = n_3;
            param_7 = _e185;
            let _e186 = bandOf((&param_5), (&param_6), (&param_7));
            band = _e186;
            let _e187 = cut;
            let _e188 = band;
            let _e189 = X;
            let _e190 = r;
            let _e192 = px;
            cut = max(_e187, (_e188 * smoothstep(-0.00375f, 0.00375f, ((_e189 - _e190) - _e192))));
            let _e197 = e;
            let _e198 = e;
            live = ((_e197 * (1f - _e198)) * 4f);
            let _e202 = px;
            let _e203 = X;
            d = (_e202 - _e203);
            let _e205 = shadow;
            let _e206 = band;
            let _e207 = live;
            let _e209 = d;
            let _e212 = d;
            shadow = max(_e205, ((((_e206 * _e207) * smoothstep(0.08f, 0f, _e209)) * smoothstep(-0.02f, 0f, _e212)) * 0.45f));
            let _e217 = px;
            let _e218 = X;
            let _e219 = r;
            let _e222 = r;
            u = ((_e217 - (_e218 - _e219)) / _e222);
            let _e224 = u;
            a = asin(clamp(_e224, -1f, 1f));
            let _e227 = X;
            let _e228 = r;
            let _e230 = r;
            let _e231 = a;
            let _e237 = uniforms.ratio;
            sx = abs((((_e227 - _e228) - ((_e230 * (_e231 + 1.5707964f)) * 2.2f)) / _e237));
            let _e240 = sx;
            let _e245 = (*uv_3)[1u];
            param_8 = vec2<f32>((1f - abs((1f - _e240))), _e245);
            let _e247 = getFromColor((&param_8));
            c = _e247;
            let _e248 = u;
            let _e249 = u;
            let _e256 = c;
            let _e258 = (_e256.xyz * (0.35f + (0.8f * sqrt(max((1f - (_e248 * _e249)), 0f)))));
            c[0u] = _e258.x;
            c[1u] = _e258.y;
            c[2u] = _e258.z;
            let _e265 = u;
            let _e273 = c;
            let _e276 = (_e273.xyz + vec3((0.25f * pow(max((1f - (abs((_e265 + 0.4f)) * 2.5f)), 0f), 2f))));
            c[0u] = _e276.x;
            c[1u] = _e276.y;
            c[2u] = _e276.z;
            let _e283 = r;
            let _e286 = u;
            let _e290 = band;
            cov = ((1f - smoothstep((1f - (0.0075f / _e283)), 1f, abs(_e286))) * _e290);
            let _e292 = cv;
            if (_e292 > 0f) {
                let _e294 = col;
                let _e295 = c;
                let _e296 = cov;
                local = mix(_e294, _e295, vec4(_e296));
            } else {
                let _e299 = c;
                local = _e299;
            }
            let _e300 = local;
            col = _e300;
            let _e301 = cv;
            let _e302 = cov;
            cv = max(_e301, _e302);
            continue;
        } else {
            break;
        }
        continuing {
            let _e304 = k;
            k = (_e304 + 1i);
        }
    }
    let _e306 = (*uv_3);
    param_9 = _e306;
    let _e307 = getFromColor((&param_9));
    let _e308 = (*uv_3);
    param_10 = _e308;
    let _e309 = getToColor((&param_10));
    let _e310 = cut;
    back = mix(_e307, _e309, vec4(_e310));
    let _e313 = shadow;
    let _e315 = back;
    let _e317 = (_e315.xyz * (1f - _e313));
    back[0u] = _e317.x;
    back[1u] = _e317.y;
    back[2u] = _e317.z;
    let _e324 = back;
    let _e325 = col;
    let _e326 = cv;
    return mix(_e324, _e325, vec4(_e326));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.lanes = params.lanes;
    uniforms.seed = params.seed;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
