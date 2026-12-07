// Adapted from gl-transitions@3.7.0 (SandDrift)
struct Params {
    light: vec4<f32>,
    sand: vec4<f32>,
    drift: f32,
    swirl: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    light: vec4<f32>,
    sand: vec4<f32>,
    drift: f32,
    swirl: f32,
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

fn sdLuma(c: ptr<function, vec3<f32>>) -> f32 {
    let _e117 = (*c);
    return dot(_e117, vec3<f32>(0.299f, 0.587f, 0.114f));
}

fn sdDark(c_1: ptr<function, vec4<f32>>) -> f32 {
    var param: vec3<f32>;

    let _e118 = (*c_1);
    param = _e118.xyz;
    let _e120 = sdLuma((&param));
    let _e125 = (*c_1)[3u];
    return ((0.03f + (0.97f * smoothstep(0.95f, 0.1f, _e120))) * _e125);
}

fn sdHash(p: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e118 = (*p);
    p3_ = fract((_e118.xyx * vec3<f32>(0.1031f, 0.103f, 0.0973f)));
    let _e122 = p3_;
    let _e123 = p3_;
    let _e124 = p3_;
    p3_ = fract((_e122 + vec3(dot(_e123, (_e124.yzx + vec3(33.33f))))));
    let _e133 = p3_[0u];
    let _e135 = p3_[1u];
    let _e138 = p3_[2u];
    return fract(((_e133 + _e135) * _e138));
}

fn sdNoise(p_1: ptr<function, vec2<f32>>) -> f32 {
    var i: vec2<f32>;
    var f: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<f32>;

    let _e123 = (*p_1);
    i = floor(_e123);
    let _e125 = (*p_1);
    f = fract(_e125);
    let _e127 = f;
    let _e128 = f;
    let _e130 = f;
    f = ((_e127 * _e128) * (vec2(3f) - (_e130 * 2f)));
    let _e135 = i;
    param_1 = _e135;
    let _e136 = sdHash((&param_1));
    let _e137 = i;
    param_2 = (_e137 + vec2<f32>(1f, 0f));
    let _e139 = sdHash((&param_2));
    let _e141 = f[0u];
    let _e143 = i;
    param_3 = (_e143 + vec2<f32>(0f, 1f));
    let _e145 = sdHash((&param_3));
    let _e146 = i;
    param_4 = (_e146 + vec2<f32>(1f, 1f));
    let _e148 = sdHash((&param_4));
    let _e150 = f[0u];
    let _e153 = f[1u];
    return mix(mix(_e136, _e139, _e141), mix(_e145, _e148, _e150), _e153);
}

fn sdFold(q: ptr<function, vec2<f32>>) -> vec2<f32> {
    let _e118 = (*q)[0u];
    let _e120 = uniforms.ratio;
    let _e123 = (*q)[1u];
    let _e124 = vec2<f32>((_e118 / _e120), _e123);
    let _e125 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e124 - (floor((_e124 / _e125)) * _e125)))));
}

fn sdEddies(q_1: ptr<function, vec2<f32>>, k: ptr<function, f32>, r: ptr<function, mat2x2<f32>>, phase: ptr<function, vec2<f32>>) -> vec2<f32> {
    var x: vec2<f32>;

    let _e121 = (*k);
    let _e122 = (*r);
    let _e123 = (*q_1);
    let _e126 = (*phase);
    x = (((_e122 * _e123) * _e121) + _e126);
    let _e129 = x[0u];
    let _e132 = x[1u];
    let _e136 = x[0u];
    let _e140 = x[1u];
    let _e144 = (*r);
    return (vec2<f32>((sin(_e129) * cos(_e132)), (-(cos(_e136)) * sin(_e140))) * _e144);
}

fn sdWind(q_2: ptr<function, vec2<f32>>, time: ptr<function, f32>) -> vec2<f32> {
    var param_5: vec2<f32>;
    var param_6: f32;
    var param_7: mat2x2<f32>;
    var param_8: vec2<f32>;
    var param_9: vec2<f32>;
    var param_10: f32;
    var param_11: mat2x2<f32>;
    var param_12: vec2<f32>;

    let _e126 = (*time);
    let _e128 = (*q_2);
    (*q_2) = (_e128 - (vec2<f32>(0.55f, 0.23f) * _e126));
    let _e131 = uniforms.swirl;
    let _e132 = (*q_2);
    param_5 = _e132;
    param_6 = 4.3f;
    param_7 = mat2x2<f32>(vec2<f32>(0.8776f, 0.4794f), vec2<f32>(-0.4794f, 0.8776f));
    param_8 = vec2<f32>(0.7f, 2.1f);
    let _e133 = sdEddies((&param_5), (&param_6), (&param_7), (&param_8));
    let _e135 = (*q_2);
    param_9 = _e135;
    param_10 = 9.1f;
    param_11 = mat2x2<f32>(vec2<f32>(0.6967f, -0.7174f), vec2<f32>(0.7174f, 0.6967f));
    param_12 = vec2<f32>(4f, 1.3f);
    let _e136 = sdEddies((&param_9), (&param_10), (&param_11), (&param_12));
    return (vec2<f32>(0.92f, 0.38f) + (((_e133 * 1.1f) + (_e136 * 0.45f)) * _e131));
}

fn sdSand(q_3: ptr<function, vec2<f32>>, t: ptr<function, f32>, swap: ptr<function, f32>, incoming: ptr<function, bool>) -> f32 {
    var sum: f32;
    var p_2: vec2<f32>;
    var turn: mat2x2<f32>;
    var i_1: i32;
    var param_13: vec2<f32>;
    var param_14: f32;
    var fi: f32;
    var cells: f32;
    var g: vec2<f32>;
    var c_2: vec2<f32>;
    var centre: vec2<f32>;
    var param_15: vec2<f32>;
    var param_16: vec2<f32>;
    var r_1: f32;
    var param_17: vec2<f32>;
    var grain: f32;
    var col: vec4<f32>;
    var local: vec4<f32>;
    var param_18: vec2<f32>;
    var param_19: vec2<f32>;
    var param_20: vec2<f32>;
    var param_21: vec2<f32>;
    var lift: f32;
    var param_22: vec2<f32>;
    var param_23: vec4<f32>;
    var local_1: f32;

    sum = 0f;
    let _e146 = (*q_3);
    p_2 = _e146;
    turn = mat2x2<f32>(vec2<f32>(-0.1288f, -0.9917f), vec2<f32>(0.9917f, -0.1288f));
    i_1 = 0i;
    loop {
        let _e147 = i_1;
        if (_e147 < 8i) {
            let _e149 = (*t);
            let _e150 = i_1;
            let _e155 = p_2;
            param_13 = _e155;
            param_14 = (_e149 * (1f - (0.125f * f32(_e150))));
            let _e156 = sdWind((&param_13), (&param_14));
            let _e157 = (*t);
            let _e160 = p_2;
            p_2 = (_e160 - (_e156 * (_e157 * 0.19f)));
            let _e162 = turn;
            turn = (_e162 * mat2x2<f32>(vec2<f32>(-0.1288f, 0.9917f), vec2<f32>(-0.9917f, -0.1288f)));
            let _e164 = i_1;
            if (_e164 >= 2i) {
                let _e166 = i_1;
                fi = f32(_e166);
                let _e168 = fi;
                cells = (60f + (16f * _e168));
                let _e171 = turn;
                let _e172 = p_2;
                let _e174 = cells;
                g = ((_e171 * _e172) * _e174);
                let _e176 = g;
                let _e178 = fi;
                let _e182 = (*incoming);
                c_2 = ((floor(_e176) + vec2((_e178 * 37f))) + vec2(select(0f, 400f, _e182)));
                let _e186 = g;
                let _e190 = c_2;
                param_15 = _e190;
                let _e191 = sdHash((&param_15));
                let _e192 = c_2;
                param_16 = (_e192 + vec2(17.3f));
                let _e195 = sdHash((&param_16));
                centre = ((floor(_e186) + vec2(0.15f)) + (vec2<f32>(_e191, _e195) * 0.7f));
                let _e199 = c_2;
                param_17 = (_e199 + vec2(5.9f));
                let _e202 = sdHash((&param_17));
                r_1 = (0.2f + (0.2f * _e202));
                let _e205 = r_1;
                let _e207 = r_1;
                let _e209 = g;
                let _e210 = centre;
                grain = (1f - smoothstep((_e205 - 0.12f), (_e207 + 0.04f), length((_e209 - _e210))));
                let _e215 = (*incoming);
                if _e215 {
                    let _e216 = p_2;
                    param_18 = _e216;
                    let _e217 = sdFold((&param_18));
                    param_19 = _e217;
                    let _e218 = getToColor((&param_19));
                    local = _e218;
                } else {
                    let _e219 = p_2;
                    param_20 = _e219;
                    let _e220 = sdFold((&param_20));
                    param_21 = _e220;
                    let _e221 = getFromColor((&param_21));
                    local = _e221;
                }
                let _e222 = local;
                col = _e222;
                let _e223 = (*swap);
                let _e225 = p_2;
                let _e227 = fi;
                let _e231 = (*incoming);
                param_22 = (((_e225 * 7f) + vec2((_e227 * 5.3f))) + vec2(select(0f, 9f, _e231)));
                let _e235 = sdNoise((&param_22));
                lift = smoothstep(-0.1f, 0.1f, ((_e223 - 0.15f) - (0.7f * _e235)));
                let _e239 = col;
                param_23 = _e239;
                let _e240 = sdDark((&param_23));
                let _e241 = grain;
                let _e245 = (*incoming);
                if _e245 {
                    let _e246 = lift;
                    local_1 = _e246;
                } else {
                    let _e247 = lift;
                    local_1 = (1f - _e247);
                }
                let _e249 = local_1;
                let _e251 = sum;
                sum = (_e251 + ((_e240 * (0.6f + (1.6f * _e241))) * _e249));
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e253 = i_1;
            i_1 = (_e253 + 1i);
        }
    }
    let _e255 = sum;
    return (_e255 / 6f);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var q_4: vec2<f32>;
    var u: f32;
    var gust: f32;
    var param_24: vec2<f32>;
    var swap_1: f32;
    var param_25: vec2<f32>;
    var th: f32;
    var param_26: vec2<f32>;
    var param_27: f32;
    var param_28: f32;
    var param_29: bool;
    var param_30: vec2<f32>;
    var param_31: f32;
    var param_32: f32;
    var param_33: bool;
    var f_1: f32;
    var m1_: f32;
    var m2_: f32;
    var glow: vec3<f32>;
    var param_34: vec3<f32>;
    var sandImg: vec3<f32>;
    var a: vec4<f32>;
    var param_35: vec2<f32>;
    var b: vec4<f32>;
    var param_36: vec2<f32>;
    var sandA: f32;
    var c_3: vec4<f32>;
    var local_2: vec4<f32>;

    let _e146 = (*uv_2)[0u];
    let _e148 = uniforms.ratio;
    let _e151 = (*uv_2)[1u];
    q_4 = vec2<f32>((_e146 * _e148), _e151);
    let _e154 = uniforms.progress;
    u = smoothstep(0.06f, 0.82f, _e154);
    let _e156 = q_4;
    let _e158 = u;
    param_24 = (((_e156 * 1.6f) - (vec2<f32>(1.4f, 0.6f) * _e158)) + vec2<f32>(3.1f, 7.7f));
    let _e162 = sdNoise((&param_24));
    gust = (0.6f + (0.8f * _e162));
    let _e165 = u;
    let _e166 = q_4;
    param_25 = ((_e166 * 2.3f) + vec2(11f));
    let _e170 = sdNoise((&param_25));
    swap_1 = smoothstep(0.2f, 0.8f, (_e165 + (0.25f * (_e170 - 0.5f))));
    let _e176 = uniforms.drift;
    let _e177 = gust;
    let _e179 = u;
    let _e181 = u;
    let _e183 = q_4;
    param_26 = _e183;
    param_27 = (((_e176 * _e177) * _e179) * _e181);
    let _e184 = swap_1;
    param_28 = _e184;
    param_29 = false;
    let _e185 = sdSand((&param_26), (&param_27), (&param_28), (&param_29));
    let _e187 = uniforms.drift;
    let _e189 = gust;
    let _e191 = u;
    let _e194 = u;
    let _e197 = q_4;
    param_30 = _e197;
    param_31 = (((-(_e187) * _e189) * (1f - _e191)) * (1f - _e194));
    let _e198 = swap_1;
    param_32 = _e198;
    param_33 = true;
    let _e199 = sdSand((&param_30), (&param_31), (&param_32), (&param_33));
    th = (_e185 + _e199);
    let _e201 = th;
    f_1 = (1f - exp((-2.2f * _e201)));
    let _e206 = uniforms.progress;
    let _e207 = f_1;
    m1_ = smoothstep(0f, 0.1f, (_e206 - (0.05f * (1f - _e207))));
    let _e213 = uniforms.progress;
    let _e215 = f_1;
    m2_ = smoothstep(0f, 1f, (((_e213 - 0.8f) - (0.08f * _e215)) / 0.11f));
    let _e221 = uniforms.light;
    let _e224 = uniforms.light;
    param_34 = _e224.xyz;
    let _e226 = sdLuma((&param_34));
    let _e228 = m2_;
    let _e232 = (*uv_2);
    let _e235 = (*uv_2);
    glow = (mix(_e221.xyz, vec3(_e226), vec3((0.7f * _e228))) * (1f - (0.4f * dot((_e232 - vec2(0.5f)), (_e235 - vec2(0.5f))))));
    let _e242 = glow;
    let _e244 = uniforms.sand;
    let _e246 = f_1;
    let _e249 = f_1;
    let _e251 = f_1;
    sandImg = (mix(_e242, _e244.xyz, vec3(_e246)) * (vec3(1f) + (vec3<f32>(0.25f, -0.05f, -0.35f) * ((0.5f * _e249) * (1f - _e251)))));
    let _e258 = (*uv_2);
    param_35 = _e258;
    let _e259 = getFromColor((&param_35));
    a = _e259;
    let _e260 = (*uv_2);
    param_36 = _e260;
    let _e261 = getToColor((&param_36));
    b = _e261;
    let _e263 = a[3u];
    let _e265 = b[3u];
    let _e266 = swap_1;
    sandA = mix(_e263, _e265, _e266);
    let _e268 = a;
    let _e271 = a[3u];
    let _e272 = (_e268.xyz * _e271);
    let _e274 = a[3u];
    let _e279 = sandImg;
    let _e280 = sandA;
    let _e281 = (_e279 * _e280);
    let _e282 = sandA;
    let _e287 = m1_;
    let _e290 = b;
    let _e293 = b[3u];
    let _e294 = (_e290.xyz * _e293);
    let _e296 = b[3u];
    let _e301 = m2_;
    c_3 = mix(mix(vec4<f32>(_e272.x, _e272.y, _e272.z, _e274), vec4<f32>(_e281.x, _e281.y, _e281.z, _e282), vec4(_e287)), vec4<f32>(_e294.x, _e294.y, _e294.z, _e296), vec4(_e301));
    let _e305 = c_3[3u];
    if (_e305 > 0f) {
        let _e307 = c_3;
        let _e310 = c_3[3u];
        let _e312 = (_e307.xyz / vec3(_e310));
        let _e314 = c_3[3u];
        local_2 = vec4<f32>(_e312.x, _e312.y, _e312.z, _e314);
    } else {
        local_2 = vec4<f32>(0f, 0f, 0f, 0f);
    }
    let _e319 = local_2;
    return _e319;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.light = params.light;
    uniforms.sand = params.sand;
    uniforms.drift = params.drift;
    uniforms.swirl = params.swirl;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
