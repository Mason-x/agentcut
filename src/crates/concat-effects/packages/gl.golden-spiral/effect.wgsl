// Adapted from gl-transitions@3.7.0 (GoldenSpiral)
struct Params {
    lines: f32,
    line_color: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    lines: f32,
    lineColor: vec4<f32>,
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
    var s: f32;
    var asp: vec2<f32>;
    var P: vec2<f32>;
    var lo: vec2<f32>;
    var hi: vec2<f32>;
    var e: vec2<f32>;
    var dur: f32;
    var t0_: f32;
    var mask: f32;
    var ink: f32;
    var shade: f32;
    var i: i32;
    var ax: vec2<f32>;
    var sz: vec2<f32>;
    var L: f32;
    var S: f32;
    var rn: f32;
    var cut: f32;
    var bl: vec2<f32>;
    var tr: vec2<f32>;
    var f: vec2<f32>;
    var psz: vec2<f32>;
    var pivot: vec2<f32>;
    var q: vec2<f32>;
    var ext: vec2<f32>;
    var a: f32;
    var th: f32;
    var h: vec2<f32>;
    var dist: f32;
    var busy: f32;
    var hand: f32;
    var l: vec2<f32>;
    var g: f32;
    var arcDist: f32;
    var arc: f32;
    var inner: vec2<f32>;
    var grid: f32;
    var c: vec4<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var w: f32;
    var alpha: f32;
    var phi_216_: bool;

    let _e82 = uniforms.progress;
    let _e84 = uniforms.progress;
    let _e86 = uniforms.progress;
    let _e89 = uniforms.progress;
    s = mix(_e82, ((_e84 * _e86) * (3f - (2f * _e89))), 0.5f);
    let _e95 = uniforms.ratio;
    asp = vec2<f32>(_e95, 1f);
    let _e97 = (*uv_2);
    let _e98 = asp;
    P = (_e97 * _e98);
    lo = vec2<f32>(0f, 0f);
    let _e100 = asp;
    hi = _e100;
    let _e102 = uniforms.ratio;
    e = select(vec2<f32>(0f, 1f), vec2<f32>(-1f, 0f), vec2((_e102 >= 1f)));
    dur = 0.35086f;
    t0_ = 0f;
    let _e106 = s;
    mask = smoothstep(0.97f, 1f, _e106);
    ink = 0f;
    shade = 0f;
    i = 0i;
    loop {
        let _e108 = i;
        if (_e108 < 12i) {
            let _e110 = e;
            ax = abs(_e110);
            let _e112 = hi;
            let _e113 = lo;
            sz = (_e112 - _e113);
            let _e115 = sz;
            let _e116 = ax;
            L = dot(_e115, _e116);
            let _e118 = sz;
            let _e119 = ax;
            S = dot(_e118, (vec2(1f) - _e119));
            let _e123 = L;
            let _e124 = S;
            rn = max((1.618034f - (0.4f * ((_e123 / _e124) - 1.618034f))), 1.2f);
            let _e130 = L;
            let _e131 = S;
            let _e132 = rn;
            cut = (_e130 - (_e131 / _e132));
            let _e135 = lo;
            bl = _e135;
            let _e136 = hi;
            tr = _e136;
            let _e138 = e[0u];
            let _e140 = e[1u];
            if ((_e138 + _e140) < 0f) {
                let _e143 = hi;
                let _e144 = lo;
                let _e145 = cut;
                let _e148 = ax;
                tr = mix(_e143, (_e144 + vec2(_e145)), _e148);
                let _e150 = lo;
                let _e151 = lo;
                let _e152 = cut;
                let _e155 = ax;
                lo = mix(_e150, (_e151 + vec2(_e152)), _e155);
            } else {
                let _e157 = lo;
                let _e158 = hi;
                let _e159 = cut;
                let _e162 = ax;
                bl = mix(_e157, (_e158 - vec2(_e159)), _e162);
                let _e164 = hi;
                let _e165 = hi;
                let _e166 = cut;
                let _e169 = ax;
                hi = mix(_e164, (_e165 - vec2(_e166)), _e169);
            }
            let _e172 = e[1u];
            let _e174 = e[0u];
            f = vec2<f32>(_e172, -(_e174));
            let _e177 = P;
            let _e178 = bl;
            let _e180 = all((_e177 >= _e178));
            phi_216_ = _e180;
            if _e180 {
                let _e181 = P;
                let _e182 = tr;
                phi_216_ = all((_e181 <= _e182));
            }
            let _e186 = phi_216_;
            if _e186 {
                let _e187 = tr;
                let _e188 = bl;
                psz = (_e187 - _e188);
                let _e190 = bl;
                let _e191 = tr;
                let _e194 = psz;
                let _e196 = e;
                let _e197 = f;
                pivot = (((_e190 + _e191) * 0.5f) - ((_e194 * 0.5f) * (_e196 + _e197)));
                let _e201 = P;
                let _e202 = pivot;
                let _e204 = e;
                let _e206 = P;
                let _e207 = pivot;
                let _e209 = f;
                q = vec2<f32>(dot((_e201 - _e202), _e204), dot((_e206 - _e207), _e209));
                let _e212 = psz;
                let _e213 = ax;
                let _e215 = psz;
                let _e216 = ax;
                ext = vec2<f32>(dot(_e212, _e213), dot(_e215, (vec2(1f) - _e216)));
                let _e221 = s;
                let _e222 = t0_;
                let _e224 = dur;
                a = clamp(((_e221 - _e222) / _e224), 0f, 1f);
                let _e227 = a;
                th = (_e227 * 1.5707963f);
                let _e229 = th;
                let _e231 = th;
                h = vec2<f32>(cos(_e229), sin(_e231));
                let _e235 = q[0u];
                let _e237 = h[1u];
                let _e240 = q[1u];
                let _e242 = h[0u];
                dist = ((_e235 * _e237) - (_e240 * _e242));
                let _e245 = dist;
                let _e246 = a;
                mask = smoothstep(-0.004f, 0.004f, (_e245 + (0.004f * ((2f * _e246) - 1f))));
                let _e252 = a;
                let _e254 = a;
                busy = ((4f * _e252) * (1f - _e254));
                let _e257 = busy;
                let _e258 = dist;
                let _e263 = mask;
                shade = ((_e257 * exp((min(_e258, 0f) * 25f))) * (1f - _e263));
                let _e266 = dist;
                let _e270 = q;
                let _e271 = h;
                let _e275 = busy;
                hand = (((1f - smoothstep(0f, 0.004f, abs(_e266))) * step(0f, dot(_e270, _e271))) * _e275);
                let _e277 = q;
                let _e278 = ext;
                l = (_e277 / _e278);
                let _e280 = l;
                g = length(_e280);
                let _e282 = g;
                let _e284 = g;
                let _e286 = l;
                let _e287 = ext;
                arcDist = (((_e282 - 1f) * _e284) / max(length((_e286 / _e287)), 0.0001f));
                let _e292 = arcDist;
                let _e296 = dist;
                arc = ((1f - smoothstep(0f, 0.004f, abs(_e292))) * smoothstep(-0.004f, 0.004f, _e296));
                let _e299 = P;
                let _e300 = bl;
                let _e302 = bl;
                let _e305 = tr;
                let _e306 = P;
                let _e308 = asp;
                let _e311 = tr;
                inner = min(((_e299 - _e300) + step(_e302, vec2<f32>(0.0001f, 0.0001f))), ((_e305 - _e306) + step((_e308 - vec2(0.0001f)), _e311)));
                let _e316 = inner[0u];
                let _e318 = inner[1u];
                grid = (0.6f * (1f - smoothstep(0f, 0.004f, min(_e316, _e318))));
                let _e323 = grid;
                let _e324 = arc;
                let _e326 = hand;
                ink = max(max(_e323, _e324), _e326);
                break;
            }
            let _e328 = f;
            e = _e328;
            let _e329 = dur;
            let _e330 = t0_;
            t0_ = (_e330 + _e329);
            let _e332 = dur;
            dur = (_e332 * 0.64f);
            continue;
        } else {
            break;
        }
        continuing {
            let _e334 = i;
            i = (_e334 + 1i);
        }
    }
    let _e336 = (*uv_2);
    param = _e336;
    let _e337 = getFromColor((&param));
    let _e338 = shade;
    let _e341 = vec3((1f - (0.4f * _e338)));
    let _e347 = (*uv_2);
    param_1 = _e347;
    let _e348 = getToColor((&param_1));
    let _e349 = mask;
    c = mix((_e337 * vec4<f32>(_e341.x, _e341.y, _e341.z, 1f)), _e348, vec4(_e349));
    let _e352 = ink;
    let _e354 = uniforms.lines;
    let _e358 = uniforms.lineColor[3u];
    let _e361 = s;
    let _e363 = s;
    w = (((((_e352 * _e354) * _e358) * 4f) * _e361) * (1f - _e363));
    let _e367 = c[3u];
    let _e368 = w;
    alpha = mix(_e367, 1f, _e368);
    let _e370 = c;
    let _e373 = uniforms.lineColor;
    let _e375 = w;
    let _e376 = alpha;
    let _e380 = mix(_e370.xyz, _e373.xyz, vec3((_e375 / max(_e376, 0.000001f))));
    let _e381 = alpha;
    return vec4<f32>(_e380.x, _e380.y, _e380.z, _e381);
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.lines = params.lines;
    uniforms.lineColor = params.line_color;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
