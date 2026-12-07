// Adapted from gl-transitions@3.7.0 (Physarum)
struct Params {
    origin_x: f32,
    origin_y: f32,
    density: f32,
    mold_color: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    originX: f32,
    originY: f32,
    density: f32,
    moldColor: vec4<f32>,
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

fn hash2(p: ptr<function, vec2<f32>>) -> vec2<f32> {
    var p3_: vec3<f32>;

    let _e71 = (*p);
    p3_ = fract((_e71.xyx * vec3<f32>(0.1031f, 0.103f, 0.0973f)));
    let _e75 = p3_;
    let _e76 = p3_;
    let _e81 = p3_;
    p3_ = (_e81 + vec3(dot(_e75, (_e76.yzx + vec3(33.33f)))));
    let _e84 = p3_;
    let _e86 = p3_;
    let _e89 = p3_;
    return fract(((_e84.xx + _e86.yz) * _e89.zy));
}

fn cellWall(p_1: ptr<function, vec2<f32>>) -> vec2<f32> {
    var c: vec2<f32>;
    var v1_: vec2<f32>;
    var v2_: vec2<f32>;
    var j: i32;
    var i: i32;
    var id: vec2<f32>;
    var v: vec2<f32>;
    var param: vec2<f32>;

    let _e78 = (*p_1);
    c = floor(_e78);
    v1_ = vec2<f32>(9f, 9f);
    v2_ = vec2<f32>(9f, 9f);
    j = -1i;
    loop {
        let _e80 = j;
        if (_e80 <= 1i) {
            i = -1i;
            loop {
                let _e82 = i;
                if (_e82 <= 1i) {
                    let _e84 = c;
                    let _e85 = i;
                    let _e87 = j;
                    id = (_e84 + vec2<f32>(f32(_e85), f32(_e87)));
                    let _e91 = id;
                    let _e94 = id;
                    param = _e94;
                    let _e95 = hash2((&param));
                    let _e98 = (*p_1);
                    v = (((_e91 + vec2(0.1f)) + (_e95 * 0.8f)) - _e98);
                    let _e100 = v;
                    let _e101 = v;
                    let _e103 = v1_;
                    let _e104 = v1_;
                    if (dot(_e100, _e101) < dot(_e103, _e104)) {
                        let _e107 = v1_;
                        v2_ = _e107;
                        let _e108 = v;
                        v1_ = _e108;
                    } else {
                        let _e109 = v;
                        let _e110 = v;
                        let _e112 = v2_;
                        let _e113 = v2_;
                        if (dot(_e109, _e110) < dot(_e112, _e113)) {
                            let _e116 = v;
                            v2_ = _e116;
                        }
                    }
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e117 = i;
                    i = (_e117 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e119 = j;
            j = (_e119 + 1i);
        }
    }
    let _e121 = v1_;
    let _e122 = v2_;
    let _e125 = v2_;
    let _e126 = v1_;
    let _e130 = v1_;
    return vec2<f32>(dot(((_e121 + _e122) * 0.5f), normalize((_e125 - _e126))), length(_e130));
}

fn gl_hash(p_2: ptr<function, vec2<f32>>) -> f32 {
    var p3_1: vec3<f32>;

    let _e71 = (*p_2);
    p3_1 = fract((_e71.xyx * 0.1031f));
    let _e75 = p3_1;
    let _e76 = p3_1;
    let _e81 = p3_1;
    p3_1 = (_e81 + vec3(dot(_e75, (_e76.yzx + vec3(33.33f)))));
    let _e85 = p3_1[0u];
    let _e87 = p3_1[1u];
    let _e90 = p3_1[2u];
    return fract(((_e85 + _e87) * _e90));
}

fn noise(p_3: ptr<function, vec2<f32>>) -> f32 {
    var i_1: vec2<f32>;
    var f: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<f32>;

    let _e76 = (*p_3);
    i_1 = floor(_e76);
    let _e78 = (*p_3);
    let _e79 = i_1;
    f = (_e78 - _e79);
    let _e81 = f;
    let _e82 = f;
    let _e84 = f;
    f = ((_e81 * _e82) * (vec2(3f) - (_e84 * 2f)));
    let _e89 = i_1;
    param_1 = _e89;
    let _e90 = gl_hash((&param_1));
    let _e91 = i_1;
    param_2 = (_e91 + vec2<f32>(1f, 0f));
    let _e93 = gl_hash((&param_2));
    let _e95 = f[0u];
    let _e97 = i_1;
    param_3 = (_e97 + vec2<f32>(0f, 1f));
    let _e99 = gl_hash((&param_3));
    let _e100 = i_1;
    param_4 = (_e100 + vec2<f32>(1f, 1f));
    let _e102 = gl_hash((&param_4));
    let _e104 = f[0u];
    let _e107 = f[1u];
    return mix(mix(_e90, _e93, _e95), mix(_e99, _e102, _e104), _e107);
}

fn tubes(q: ptr<function, vec2<f32>>, scale: ptr<function, f32>, o: ptr<function, vec2<f32>>, w: ptr<function, f32>, core: ptr<function, f32>, hole: ptr<function, f32>) -> vec2<f32> {
    var p_4: vec2<f32>;
    var param_5: vec2<f32>;
    var param_6: vec2<f32>;
    var c_1: vec2<f32>;
    var param_7: vec2<f32>;

    let _e80 = (*q);
    let _e81 = (*scale);
    let _e83 = (*o);
    p_4 = ((_e80 * _e81) + _e83);
    let _e85 = p_4;
    param_5 = ((_e85 * 0.8f) + vec2(3.1f));
    let _e89 = noise((&param_5));
    let _e90 = p_4;
    param_6 = ((_e90 * 0.8f) + vec2(8.4f));
    let _e94 = noise((&param_6));
    let _e99 = p_4;
    p_4 = (_e99 + ((vec2<f32>(_e89, _e94) * 0.9f) - vec2(0.45f)));
    let _e101 = p_4;
    param_7 = _e101;
    let _e102 = cellWall((&param_7));
    let _e103 = (*scale);
    c_1 = (_e102 / vec2(_e103));
    let _e107 = c_1[0u];
    let _e108 = (*w);
    let _e110 = (*hole);
    let _e111 = (*scale);
    let _e115 = c_1[1u];
    let _e119 = c_1[0u];
    let _e120 = (*core);
    let _e121 = (*w);
    return vec2<f32>(min((_e107 - _e108), (((_e110 / _e111) - 0.01f) - _e115)), (_e119 - min(_e120, _e121)));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var q_1: vec2<f32>;
    var r: f32;
    var dir: vec2<f32>;
    var c0_: vec2<f32>;
    var rmax: f32;
    var lobe: f32;
    var param_8: vec2<f32>;
    var param_9: vec2<f32>;
    var tf: f32;
    var ahead: f32;
    var age: f32;
    var a: f32;
    var aa: f32;
    var young: f32;
    var hole_1: f32;
    var wf: f32;
    var tm: vec2<f32>;
    var param_10: vec2<f32>;
    var param_11: f32;
    var param_12: vec2<f32>;
    var param_13: f32;
    var param_14: f32;
    var param_15: f32;
    var tn: vec2<f32>;
    var param_16: vec2<f32>;
    var param_17: f32;
    var param_18: vec2<f32>;
    var param_19: f32;
    var param_20: f32;
    var param_21: f32;
    var d: f32;
    var born: f32;
    var m: f32;
    var from_: vec4<f32>;
    var param_22: vec2<f32>;
    var to: vec4<f32>;
    var param_23: vec2<f32>;
    var mold: vec3<f32>;
    var envelope: f32;
    var core_1: f32;
    var tube: vec3<f32>;
    var halo: f32;
    var sheet: f32;
    var margin: f32;
    var glow: f32;
    var old: vec3<f32>;

    let _e116 = (*uv_2);
    let _e118 = uniforms.originX;
    let _e120 = uniforms.originY;
    let _e124 = uniforms.ratio;
    q_1 = ((_e116 - vec2<f32>(_e118, _e120)) * vec2<f32>(_e124, 1f));
    let _e127 = q_1;
    r = length(_e127);
    let _e129 = q_1;
    let _e130 = r;
    dir = (_e129 / vec2(max(_e130, 0.0001f)));
    let _e135 = uniforms.ratio;
    let _e139 = uniforms.originX;
    let _e141 = uniforms.ratio;
    let _e144 = uniforms.originY;
    c0_ = ((vec2<f32>(_e135, 1f) * 0.5f) - vec2<f32>((_e139 * _e141), _e144));
    let _e147 = c0_;
    let _e150 = uniforms.ratio;
    rmax = length((abs(_e147) + (vec2<f32>(_e150, 1f) * 0.5f)));
    let _e155 = dir;
    param_8 = ((_e155 * 3f) + vec2(4f));
    let _e159 = noise((&param_8));
    let _e160 = dir;
    param_9 = ((_e160 * 9f) + vec2(1f));
    let _e164 = noise((&param_9));
    lobe = (_e159 + (0.5f * _e164));
    let _e167 = r;
    let _e168 = lobe;
    let _e172 = rmax;
    tf = (0.8f * min(((_e167 * (0.85f + (0.35f * _e168))) / (1.375f * _e172)), 1f));
    let _e178 = uniforms.progress;
    let _e179 = tf;
    ahead = (_e178 - _e179);
    let _e181 = ahead;
    let _e182 = tf;
    age = clamp((_e181 / (1f - _e182)), -1f, 1f);
    let _e186 = age;
    a = max(_e186, 0f);
    let _e188 = a;
    let _e190 = a;
    a = (_e190 * sqrt(_e188));
    aa = 0.0015f;
    let _e192 = a;
    young = (1f - smoothstep(0.05f, 0.75f, _e192));
    let _e195 = a;
    hole_1 = (1.2f * (1f - smoothstep(0.3f, 0.9f, _e195)));
    let _e199 = aa;
    let _e201 = a;
    let _e203 = a;
    wf = (-(_e199) + ((0.05f * _e201) * _e203));
    let _e206 = a;
    let _e209 = young;
    let _e211 = q_1;
    param_10 = _e211;
    let _e213 = uniforms.density;
    param_11 = _e213;
    param_12 = vec2<f32>(0f, 0f);
    param_13 = (0.004f + (0.04f * _e206));
    param_14 = (0.0045f * _e209);
    let _e214 = hole_1;
    param_15 = _e214;
    let _e215 = tubes((&param_10), (&param_11), (&param_12), (&param_13), (&param_14), (&param_15));
    tm = _e215;
    let _e217 = uniforms.density;
    let _e219 = young;
    let _e221 = q_1;
    param_16 = _e221;
    param_17 = (_e217 * 2.6f);
    param_18 = vec2<f32>(5.2f, 1.3f);
    let _e222 = wf;
    param_19 = _e222;
    param_20 = (0.0025f * _e219);
    let _e223 = hole_1;
    param_21 = _e223;
    let _e224 = tubes((&param_16), (&param_17), (&param_18), (&param_19), (&param_20), (&param_21));
    tn = _e224;
    let _e226 = tm[0u];
    let _e228 = tn[0u];
    d = min(_e226, _e228);
    let _e230 = ahead;
    born = smoothstep(0f, 0.01f, _e230);
    let _e232 = aa;
    let _e234 = aa;
    let _e235 = d;
    let _e238 = a;
    let _e241 = born;
    m = (max((1f - smoothstep(-(_e232), _e234, _e235)), smoothstep(0.55f, 0.95f, _e238)) * _e241);
    let _e243 = (*uv_2);
    param_22 = _e243;
    let _e244 = getFromColor((&param_22));
    from_ = _e244;
    let _e245 = (*uv_2);
    param_23 = _e245;
    let _e246 = getToColor((&param_23));
    to = _e246;
    let _e248 = uniforms.moldColor;
    mold = _e248.xyz;
    let _e251 = uniforms.progress;
    envelope = min((_e251 * 12f), 1f);
    let _e254 = aa;
    let _e256 = aa;
    let _e258 = tm[1u];
    let _e260 = tn[1u];
    let _e264 = young;
    core_1 = ((1f - smoothstep(-(_e254), _e256, min(_e258, _e260))) * smoothstep(0.2f, 0.5f, _e264));
    let _e267 = to;
    let _e269 = mold;
    let _e272 = core_1;
    let _e275 = uniforms.moldColor[3u];
    let _e278 = to[3u];
    tube = mix(_e267.xyz, mix(_e269, vec3<f32>(1f, 1f, 1f), vec3(0.15f)), vec3(((_e272 * _e275) * _e278)));
    let _e282 = d;
    let _e287 = young;
    let _e289 = born;
    halo = ((exp((-(max(_e282, 0f)) / 0.005f)) * _e287) * _e289);
    let _e291 = ahead;
    let _e293 = ahead;
    sheet = (smoothstep(-0.01f, 0f, _e291) * (1f - smoothstep(0f, 0.04f, _e293)));
    let _e297 = ahead;
    margin = exp((-(abs(_e297)) / 0.008f));
    let _e302 = halo;
    let _e304 = sheet;
    let _e307 = margin;
    let _e311 = envelope;
    let _e315 = uniforms.moldColor[3u];
    let _e318 = from_[3u];
    glow = (((clamp((((0.5f * _e302) + (0.6f * _e304)) + (0.5f * _e307)), 0f, 1f) * _e311) * _e315) * _e318);
    let _e320 = from_;
    let _e324 = mold;
    let _e325 = glow;
    old = (vec3(1f) - ((vec3(1f) - _e320.xyz) * (vec3(1f) - (_e324 * _e325))));
    let _e332 = old;
    let _e333 = mold;
    let _e334 = margin;
    let _e336 = envelope;
    let _e340 = uniforms.moldColor[3u];
    let _e343 = from_[3u];
    old = mix(_e332, _e333, vec3(((((0.35f * _e334) * _e336) * _e340) * _e343)));
    let _e347 = old;
    let _e349 = from_[3u];
    let _e354 = tube;
    let _e356 = to[3u];
    let _e361 = m;
    return mix(vec4<f32>(_e347.x, _e347.y, _e347.z, _e349), vec4<f32>(_e354.x, _e354.y, _e354.z, _e356), vec4(_e361));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.originX = params.origin_x;
    uniforms.originY = params.origin_y;
    uniforms.density = params.density;
    uniforms.moldColor = params.mold_color;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
