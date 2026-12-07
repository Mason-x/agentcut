// Adapted from gl-transitions@3.7.0 (LightningRift)
struct Params {
    strikes: f32,
    jag: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    strikes: i32,
    jag: f32,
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

fn h11(n: ptr<function, f32>) -> f32 {
    let _e84 = (*n);
    (*n) = fract((_e84 * 0.1031f));
    let _e87 = (*n);
    let _e89 = (*n);
    (*n) = (_e89 * (_e87 + 33.33f));
    let _e91 = (*n);
    let _e92 = (*n);
    let _e94 = (*n);
    (*n) = (_e94 * (_e91 + _e92));
    let _e96 = (*n);
    return fract(_e96);
}

fn zz(x: ptr<function, f32>) -> f32 {
    var i: f32;
    var param: f32;
    var param_1: f32;

    let _e87 = (*x);
    i = floor(_e87);
    let _e89 = i;
    param = _e89;
    let _e90 = h11((&param));
    let _e91 = i;
    param_1 = (_e91 + 1f);
    let _e93 = h11((&param_1));
    let _e94 = (*x);
    let _e95 = i;
    return (mix(_e90, _e93, (_e94 - _e95)) - 0.5f);
}

fn boltX(y: ptr<function, f32>, s: ptr<function, f32>, x0_: ptr<function, f32>, fine: ptr<function, f32>) -> f32 {
    var a: f32;
    var param_2: f32;
    var param_3: f32;
    var param_4: f32;
    var param_5: f32;

    let _e93 = uniforms.jag;
    a = (0.4f + _e93);
    let _e95 = (*x0_);
    let _e96 = (*s);
    param_2 = (_e96 * 3.7f);
    let _e98 = h11((&param_2));
    let _e101 = (*y);
    let _e105 = a;
    let _e106 = (*y);
    let _e108 = (*s);
    param_3 = ((_e106 * 5f) + (_e108 * 11f));
    let _e111 = zz((&param_3));
    let _e113 = (*fine);
    let _e114 = (*y);
    let _e116 = (*s);
    param_4 = ((_e114 * 16f) + (_e116 * 7f));
    let _e119 = zz((&param_4));
    let _e121 = (*y);
    let _e123 = (*s);
    param_5 = ((_e121 * 47f) + (_e123 * 5f));
    let _e126 = zz((&param_5));
    return ((_e95 + (((_e98 - 0.5f) * 0.35f) * (1f - _e101))) + (_e105 * ((0.07f * _e111) + (_e113 * ((0.03f * _e119) + (0.01f * _e126))))));
}

fn bolt(P: ptr<function, vec2<f32>>, s_1: ptr<function, f32>, x0_1: ptr<function, f32>, age: ptr<function, f32>, far: ptr<function, f32>) -> f32 {
    var yf: f32;
    var fine_1: f32;
    var fy: f32;
    var param_6: f32;
    var param_7: f32;
    var param_8: f32;
    var param_9: f32;
    var h: f32;
    var sl: f32;
    var param_10: f32;
    var param_11: f32;
    var param_12: f32;
    var param_13: f32;
    var param_14: f32;
    var param_15: f32;
    var param_16: f32;
    var param_17: f32;
    var d: f32;
    var k: i32;
    var fk: f32;
    var sk: f32;
    var yb: f32;
    var param_18: f32;
    var side: f32;
    var param_19: f32;
    var th: f32;
    var param_20: f32;
    var dir: vec2<f32>;
    var L: f32;
    var param_21: f32;
    var Lg: f32;
    var q: vec2<f32>;
    var param_22: f32;
    var param_23: f32;
    var param_24: f32;
    var param_25: f32;
    var u: f32;
    var v: f32;
    var param_26: f32;
    var param_27: f32;
    var db: f32;
    var local: f32;

    let _e130 = (*age);
    yf = (1.02f - (_e130 * 22f));
    let _e133 = (*far);
    fine_1 = (1f - _e133);
    let _e136 = (*P)[1u];
    param_6 = _e136;
    let _e137 = (*s_1);
    param_7 = _e137;
    let _e138 = (*x0_1);
    param_8 = _e138;
    let _e139 = fine_1;
    param_9 = _e139;
    let _e140 = boltX((&param_6), (&param_7), (&param_8), (&param_9));
    fy = _e140;
    let _e141 = (*far);
    h = mix(0.004f, 0.1f, _e141);
    let _e144 = (*P)[1u];
    let _e145 = h;
    param_10 = (_e144 + _e145);
    let _e147 = (*s_1);
    param_11 = _e147;
    let _e148 = (*x0_1);
    param_12 = _e148;
    let _e149 = fine_1;
    param_13 = _e149;
    let _e150 = boltX((&param_10), (&param_11), (&param_12), (&param_13));
    let _e152 = (*P)[1u];
    let _e153 = h;
    param_14 = (_e152 - _e153);
    let _e155 = (*s_1);
    param_15 = _e155;
    let _e156 = (*x0_1);
    param_16 = _e156;
    let _e157 = fine_1;
    param_17 = _e157;
    let _e158 = boltX((&param_14), (&param_15), (&param_16), (&param_17));
    let _e160 = h;
    sl = ((_e150 - _e158) / (2f * _e160));
    let _e164 = (*P)[0u];
    let _e165 = fy;
    let _e168 = sl;
    let _e169 = sl;
    let _e174 = yf;
    let _e176 = (*P)[1u];
    d = max((abs((_e164 - _e165)) / sqrt((1f + (_e168 * _e169)))), (_e174 - _e176));
    k = 0i;
    loop {
        let _e179 = k;
        if (_e179 < 3i) {
            let _e181 = k;
            fk = f32(_e181);
            let _e183 = (*s_1);
            let _e185 = fk;
            sk = ((_e183 * 13f) + _e185);
            let _e187 = fk;
            let _e190 = sk;
            param_18 = _e190;
            let _e191 = h11((&param_18));
            yb = ((0.82f - (0.24f * _e187)) - (0.08f * _e191));
            let _e194 = sk;
            param_19 = (_e194 * 1.7f);
            let _e196 = h11((&param_19));
            side = select(1f, -1f, (_e196 < 0.5f));
            let _e199 = side;
            let _e200 = sk;
            param_20 = (_e200 * 2.3f);
            let _e202 = h11((&param_20));
            th = (_e199 * (0.45f + (0.5f * _e202)));
            let _e206 = th;
            let _e208 = th;
            dir = vec2<f32>(sin(_e206), -(cos(_e208)));
            let _e212 = fk;
            let _e215 = sk;
            param_21 = (_e215 * 3.1f);
            let _e217 = h11((&param_21));
            L = ((0.42f - (0.08f * _e212)) * (0.7f + (0.5f * _e217)));
            let _e221 = L;
            let _e222 = yb;
            let _e223 = yf;
            let _e225 = L;
            let _e226 = th;
            Lg = (_e221 * clamp(((_e222 - _e223) / (_e225 * cos(_e226))), 0f, 1f));
            let _e232 = (*P);
            let _e233 = yb;
            param_22 = _e233;
            let _e234 = (*s_1);
            param_23 = _e234;
            let _e235 = (*x0_1);
            param_24 = _e235;
            let _e236 = fine_1;
            param_25 = _e236;
            let _e237 = boltX((&param_22), (&param_23), (&param_24), (&param_25));
            let _e238 = yb;
            q = (_e232 - vec2<f32>(_e237, _e238));
            let _e241 = q;
            let _e242 = dir;
            u = dot(_e241, _e242);
            let _e244 = q;
            let _e246 = dir[1u];
            let _e249 = dir[0u];
            let _e253 = uniforms.jag;
            let _e255 = u;
            let _e257 = sk;
            param_26 = ((_e255 * 12f) + (_e257 * 5f));
            let _e260 = zz((&param_26));
            let _e262 = u;
            let _e264 = sk;
            param_27 = ((_e262 * 40f) + _e264);
            let _e266 = zz((&param_27));
            let _e270 = u;
            v = (dot(_e244, vec2<f32>(-(_e246), _e249)) - (((0.4f + _e253) * ((0.04f * _e260) + (0.012f * _e266))) * clamp((_e270 * 8f), 0f, 1f)));
            let _e275 = u;
            let _e278 = u;
            let _e279 = Lg;
            let _e283 = v;
            db = length(vec2<f32>((max(-(_e275), 0f) + max((_e278 - _e279), 0f)), _e283));
            let _e286 = d;
            let _e287 = yb;
            let _e288 = yf;
            if (_e287 < _e288) {
                local = 9f;
            } else {
                let _e290 = db;
                local = ((_e290 * 1.7f) + 0.004f);
            }
            let _e293 = local;
            d = min(_e286, _e293);
            continue;
        } else {
            break;
        }
        continuing {
            let _e295 = k;
            k = (_e295 + 1i);
        }
    }
    let _e297 = d;
    return _e297;
}

fn vn(p: ptr<function, vec2<f32>>) -> f32 {
    var i_1: vec2<f32>;
    var f: vec2<f32>;
    var a_1: f32;
    var param_28: f32;
    var b: f32;
    var param_29: f32;
    var c: f32;
    var param_30: f32;
    var d_1: f32;
    var param_31: f32;

    let _e94 = (*p);
    i_1 = floor(_e94);
    let _e96 = (*p);
    let _e97 = i_1;
    f = (_e96 - _e97);
    let _e99 = f;
    let _e100 = f;
    let _e105 = f;
    f = (_e105 * (_e99 * (vec2(3f) - (_e100 * 2f))));
    let _e108 = i_1[0u];
    let _e110 = i_1[1u];
    param_28 = (_e108 + (_e110 * 57f));
    let _e113 = h11((&param_28));
    a_1 = _e113;
    let _e115 = i_1[0u];
    let _e118 = i_1[1u];
    param_29 = ((_e115 + 1f) + (_e118 * 57f));
    let _e121 = h11((&param_29));
    b = _e121;
    let _e123 = i_1[0u];
    let _e125 = i_1[1u];
    param_30 = (_e123 + ((_e125 + 1f) * 57f));
    let _e129 = h11((&param_30));
    c = _e129;
    let _e131 = i_1[0u];
    let _e134 = i_1[1u];
    param_31 = ((_e131 + 1f) + ((_e134 + 1f) * 57f));
    let _e138 = h11((&param_31));
    d_1 = _e138;
    let _e139 = a_1;
    let _e140 = b;
    let _e142 = f[0u];
    let _e144 = c;
    let _e145 = d_1;
    let _e147 = f[0u];
    let _e150 = f[1u];
    return mix(mix(_e139, _e140, _e142), mix(_e144, _e145, _e147), _e150);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p_1: f32;
    var R: f32;
    var P_1: vec2<f32>;
    var n_1: f32;
    var x_1: f32;
    var grow: f32;
    var far_1: f32;
    var rn: f32;
    var param_32: vec2<f32>;
    var param_33: vec2<f32>;
    var e: f32;
    var heat: f32;
    var i_2: i32;
    var fi: f32;
    var t0_: f32;
    var age_1: f32;
    var slot: f32;
    var local_1: f32;
    var x0_2: f32;
    var param_34: f32;
    var d_2: f32;
    var param_35: vec2<f32>;
    var param_36: f32;
    var param_37: f32;
    var param_38: f32;
    var param_39: f32;
    var w: f32;
    var param_40: f32;
    var hole: f32;
    var fade: f32;
    var rim: f32;
    var singe: f32;
    var A: vec4<f32>;
    var param_41: vec2<f32>;
    var B: vec4<f32>;
    var param_42: vec2<f32>;
    var a_2: vec3<f32>;
    var b_1: vec3<f32>;

    let _e123 = uniforms.progress;
    p_1 = _e123;
    let _e125 = uniforms.ratio;
    R = _e125;
    let _e127 = (*uv_2)[0u];
    let _e128 = R;
    let _e131 = (*uv_2)[1u];
    P_1 = vec2<f32>((_e127 * _e128), _e131);
    let _e134 = uniforms.strikes;
    n_1 = clamp(f32(_e134), 1f, 5f);
    let _e137 = p_1;
    x_1 = clamp(((_e137 - 0.3f) / 0.7f), 0f, 1f);
    let _e141 = x_1;
    let _e142 = x_1;
    let _e144 = R;
    let _e146 = n_1;
    let _e148 = R;
    let _e153 = p_1;
    grow = (((_e141 * _e142) * ((((0.55f * _e144) / _e146) + (0.04f * _e148)) + 0.04f)) + (0.12f * smoothstep(0.85f, 1f, _e153)));
    let _e157 = grow;
    far_1 = smoothstep(0f, 0.08f, _e157);
    let _e159 = P_1;
    param_32 = (_e159 * 40f);
    let _e161 = vn((&param_32));
    let _e163 = P_1;
    param_33 = (_e163 * 110f);
    let _e165 = vn((&param_33));
    rn = ((_e161 - 0.5f) + (0.5f * (_e165 - 0.5f)));
    e = 9f;
    heat = 0f;
    i_2 = 0i;
    loop {
        let _e169 = i_2;
        if (_e169 < 5i) {
            let _e171 = i_2;
            fi = f32(_e171);
            let _e173 = fi;
            let _e174 = n_1;
            if (_e173 < _e174) {
                let _e176 = fi;
                let _e178 = n_1;
                t0_ = (0.05f + ((0.3f * _e176) / max((_e178 - 1f), 1f)));
                let _e183 = p_1;
                let _e184 = t0_;
                age_1 = (_e183 - _e184);
                let _e186 = age_1;
                if (_e186 > 0f) {
                    let _e188 = n_1;
                    let _e192 = fi;
                    if ((_e192 - (floor((_e192 / 2f)) * 2f)) > 0.5f) {
                        let _e198 = fi;
                        local_1 = ((_e198 + 1f) * 0.5f);
                    } else {
                        let _e201 = fi;
                        local_1 = (-(_e201) * 0.5f);
                    }
                    let _e204 = local_1;
                    slot = (floor(((_e188 - 1f) * 0.5f)) + _e204);
                    let _e206 = R;
                    let _e207 = slot;
                    let _e209 = fi;
                    param_34 = ((_e209 * 9.1f) + 2f);
                    let _e212 = h11((&param_34));
                    let _e217 = n_1;
                    x0_2 = ((_e206 * ((_e207 + 0.5f) + (0.5f * (_e212 - 0.5f)))) / _e217);
                    let _e219 = fi;
                    let _e221 = P_1;
                    param_35 = _e221;
                    param_36 = (_e219 + 1f);
                    let _e222 = x0_2;
                    param_37 = _e222;
                    let _e223 = age_1;
                    param_38 = _e223;
                    let _e224 = far_1;
                    param_39 = _e224;
                    let _e225 = bolt((&param_35), (&param_36), (&param_37), (&param_38), (&param_39));
                    d_2 = _e225;
                    let _e226 = age_1;
                    w = (0.003f + (0.03f * sqrt(_e226)));
                    let _e230 = e;
                    let _e231 = d_2;
                    let _e232 = w;
                    let _e233 = rn;
                    e = min(_e230, (_e231 - (_e232 * (1f + (0.9f * _e233)))));
                    let _e239 = age_1;
                    let _e241 = age_1;
                    let _e246 = age_1;
                    let _e248 = fi;
                    param_40 = ((_e246 * 300f) + (_e248 * 7f));
                    let _e251 = zz((&param_40));
                    let _e255 = d_2;
                    let _e256 = w;
                    let _e263 = heat;
                    heat = (_e263 + (((smoothstep(0f, 0.008f, _e239) * exp((-(_e241) * 14f))) * (0.75f + (0.5f * _e251))) * exp((-(max((_e255 - _e256), 0f)) * 40f))));
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e265 = i_2;
            i_2 = (_e265 + 1i);
        }
    }
    let _e267 = e;
    let _e268 = grow;
    let _e270 = rn;
    let _e272 = grow;
    e = ((_e267 - _e268) + ((0.012f * _e270) * smoothstep(0f, 0.05f, _e272)));
    let _e276 = e;
    hole = (1f - smoothstep(-0.0025f, 0.0025f, _e276));
    let _e279 = p_1;
    fade = (1f - smoothstep(0.7f, 1f, _e279));
    let _e282 = e;
    rim = exp((-(abs(_e282)) * 260f));
    let _e287 = e;
    let _e292 = e;
    let _e297 = fade;
    singe = ((exp((-(max(_e287, 0f)) * 70f)) * smoothstep(0f, 0.004f, (-(_e292) + 0.02f))) * _e297);
    let _e299 = (*uv_2);
    param_41 = _e299;
    let _e300 = getFromColor((&param_41));
    A = _e300;
    let _e301 = (*uv_2);
    param_42 = _e301;
    let _e302 = getToColor((&param_42));
    B = _e302;
    let _e303 = A;
    let _e305 = singe;
    let _e307 = rim;
    a_2 = (_e303.xyz * (1f - ((0.55f * _e305) * (1f - _e307))));
    let _e312 = heat;
    let _e314 = a_2;
    a_2 = (_e314 + (vec3<f32>(0.55f, 0.62f, 0.75f) * _e312));
    let _e316 = rim;
    let _e317 = fade;
    let _e319 = heat;
    let _e325 = a_2;
    a_2 = (_e325 + (mix(vec3<f32>(1f, 0.55f, 0.25f), vec3<f32>(0.85f, 0.92f, 1f), vec3(clamp((_e319 * 2f), 0f, 1f))) * (_e316 * _e317)));
    let _e327 = B;
    let _e329 = heat;
    let _e331 = rim;
    let _e334 = fade;
    let _e337 = e;
    b_1 = (_e327.xyz + ((vec3<f32>(0.8f, 0.88f, 1f) * (((_e329 * 0.8f) + (0.6f * _e331)) * _e334)) * exp((min(_e337, 0f) * 80f))));
    let _e343 = a_2;
    let _e344 = b_1;
    let _e345 = hole;
    let _e350 = clamp(mix(_e343, _e344, vec3(_e345)), vec3(0f), vec3(1f));
    let _e352 = A[3u];
    let _e354 = B[3u];
    let _e355 = hole;
    return vec4<f32>(_e350.x, _e350.y, _e350.z, mix(_e352, _e354, _e355));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.strikes = i32(round(params.strikes));
    uniforms.jag = params.jag;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
