// Adapted from gl-transitions@3.7.0 (Sandblast)
struct Params {
    sand: f32,
    frost: f32,
    pits: f32,
    sand_color: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    sand: f32,
    frost: f32,
    pits: f32,
    sandColor: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn sbHash(p: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e80 = (*p);
    p3_ = fract((_e80.xyx * 0.1031f));
    let _e84 = p3_;
    let _e85 = p3_;
    let _e90 = p3_;
    p3_ = (_e90 + vec3(dot(_e84, (_e85.yzx + vec3(33.33f)))));
    let _e94 = p3_[0u];
    let _e96 = p3_[1u];
    let _e99 = p3_[2u];
    return fract(((_e94 + _e96) * _e99));
}

fn sbGrains(q: ptr<function, vec2<f32>>, t: ptr<function, f32>, cells: ptr<function, vec2<f32>>, speed: ptr<function, f32>, seed: ptr<function, f32>) -> f32 {
    var row: f32;
    var rh: f32;
    var param: vec2<f32>;
    var c: vec2<f32>;
    var id: vec2<f32>;
    var f: vec2<f32>;
    var h: f32;
    var param_1: vec2<f32>;
    var y0_: f32;
    var param_2: vec2<f32>;
    var len: f32;
    var param_3: vec2<f32>;
    var x0_: f32;
    var u: f32;
    var along: f32;
    var across: f32;
    var param_4: vec2<f32>;

    let _e101 = (*q)[1u];
    let _e103 = (*cells)[1u];
    row = floor((_e101 * _e103));
    let _e106 = row;
    let _e107 = (*seed);
    param = vec2<f32>(_e106, _e107);
    let _e109 = sbHash((&param));
    rh = _e109;
    let _e111 = (*q)[0u];
    let _e112 = (*t);
    let _e113 = (*speed);
    let _e115 = rh;
    let _e121 = (*cells)[0u];
    let _e123 = rh;
    let _e127 = (*q)[1u];
    let _e129 = (*cells)[1u];
    c = vec2<f32>((((_e111 - ((_e112 * _e113) * (0.7f + (0.6f * _e115)))) * _e121) + (_e123 * 13f)), (_e127 * _e129));
    let _e132 = c;
    id = floor(_e132);
    let _e134 = c;
    let _e135 = id;
    f = (_e134 - _e135);
    let _e137 = id;
    let _e138 = (*seed);
    param_1 = (_e137 + vec2(_e138));
    let _e141 = sbHash((&param_1));
    h = _e141;
    let _e142 = id;
    let _e143 = (*seed);
    param_2 = ((_e142 + vec2(_e143)) + vec2(3.1f));
    let _e148 = sbHash((&param_2));
    y0_ = (0.3f + (0.4f * _e148));
    let _e151 = id;
    let _e152 = (*seed);
    param_3 = ((_e151 + vec2(_e152)) + vec2(7.7f));
    let _e157 = sbHash((&param_3));
    len = (0.35f + (0.5f * _e157));
    let _e160 = len;
    let _e162 = h;
    x0_ = ((1f - _e160) * _e162);
    let _e165 = f[0u];
    let _e166 = x0_;
    let _e168 = len;
    u = clamp(((_e165 - _e166) / _e168), 0f, 1f);
    let _e171 = u;
    let _e173 = u;
    along = (smoothstep(0f, 0.08f, _e171) * (1f - smoothstep(0.85f, 1f, _e173)));
    let _e178 = f[1u];
    let _e179 = y0_;
    across = (1f - smoothstep(0.12f, 0.3f, abs((_e178 - _e179))));
    let _e184 = id;
    let _e185 = (*seed);
    param_4 = ((_e184 + vec2(_e185)) + vec2(1.3f));
    let _e190 = sbHash((&param_4));
    let _e192 = along;
    let _e194 = across;
    let _e196 = u;
    return (((step(0.45f, _e190) * _e192) * _e194) * mix(0.3f, 1f, _e196));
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

fn sbNoise(p_1: ptr<function, vec2<f32>>) -> f32 {
    var i: vec2<f32>;
    var f_1: vec2<f32>;
    var param_5: vec2<f32>;
    var param_6: vec2<f32>;
    var param_7: vec2<f32>;
    var param_8: vec2<f32>;

    let _e85 = (*p_1);
    i = floor(_e85);
    let _e87 = (*p_1);
    let _e88 = i;
    f_1 = (_e87 - _e88);
    let _e90 = f_1;
    let _e91 = f_1;
    let _e93 = f_1;
    f_1 = ((_e90 * _e91) * (vec2(3f) - (_e93 * 2f)));
    let _e98 = i;
    param_5 = _e98;
    let _e99 = sbHash((&param_5));
    let _e100 = i;
    param_6 = (_e100 + vec2<f32>(1f, 0f));
    let _e102 = sbHash((&param_6));
    let _e104 = f_1[0u];
    let _e106 = i;
    param_7 = (_e106 + vec2<f32>(0f, 1f));
    let _e108 = sbHash((&param_7));
    let _e109 = i;
    param_8 = (_e109 + vec2<f32>(1f, 1f));
    let _e111 = sbHash((&param_8));
    let _e113 = f_1[0u];
    let _e116 = f_1[1u];
    return mix(mix(_e99, _e102, _e104), mix(_e108, _e111, _e113), _e116);
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var p_2: f32;
    var q_1: vec2<f32>;
    var band: f32;
    var param_9: vec2<f32>;
    var param_10: vec2<f32>;
    var f_2: f32;
    var s: f32;
    var from_: vec4<f32>;
    var param_11: vec2<f32>;
    var to: vec4<f32>;
    var param_12: vec2<f32>;
    var scratch: f32;
    var param_13: vec2<f32>;
    var param_14: vec2<f32>;
    var matte: f32;
    var l: f32;
    var frosted: vec3<f32>;
    var old: vec3<f32>;
    var c_1: vec2<f32>;
    var ci: vec2<f32>;
    var rag: f32;
    var param_15: vec2<f32>;
    var d: f32;
    var j: i32;
    var i_1: i32;
    var id_1: vec2<f32>;
    var o: vec2<f32>;
    var param_16: vec2<f32>;
    var param_17: vec2<f32>;
    var onset: f32;
    var param_18: vec2<f32>;
    var r: f32;
    var through: f32;
    var shade: f32;
    var chip: f32;
    var bare: vec3<f32>;
    var act: f32;
    var col: vec3<f32>;
    var a: f32;
    var g1_: f32;
    var param_19: vec2<f32>;
    var param_20: f32;
    var param_21: vec2<f32>;
    var param_22: f32;
    var param_23: f32;
    var g2_: f32;
    var param_24: vec2<f32>;
    var param_25: f32;
    var param_26: vec2<f32>;
    var param_27: f32;
    var param_28: f32;
    var grains: f32;
    var stream: f32;
    var param_29: vec2<f32>;
    var sa: f32;
    var sc: vec3<f32>;
    var outA: f32;
    var outC: vec3<f32>;

    let _e138 = uniforms.progress;
    p_2 = _e138;
    let _e140 = (*uv_2)[0u];
    let _e142 = uniforms.ratio;
    let _e145 = (*uv_2)[1u];
    q_1 = vec2<f32>((_e140 * _e142), _e145);
    let _e148 = q_1[0u];
    let _e150 = p_2;
    let _e154 = (*uv_2)[1u];
    param_9 = vec2<f32>(((_e148 * 0.8f) - (_e150 * 1.5f)), (_e154 * 4.5f));
    let _e157 = sbNoise((&param_9));
    let _e160 = q_1[0u];
    let _e162 = p_2;
    let _e166 = (*uv_2)[1u];
    param_10 = vec2<f32>(((_e160 * 2.2f) - (_e162 * 3f)), (_e166 * 12f));
    let _e169 = sbNoise((&param_10));
    band = ((_e157 * 0.7f) + (_e169 * 0.3f));
    let _e173 = (*uv_2)[0u];
    let _e175 = band;
    f_2 = clamp((((0.25f * _e173) + (1.5f * (0.5f - _e175))) + 0.38f), 0f, 1f);
    let _e181 = f_2;
    let _e183 = f_2;
    let _e186 = p_2;
    s = smoothstep((_e181 * 0.45f), ((_e183 * 0.45f) + 0.55f), _e186);
    let _e188 = (*uv_2);
    param_11 = _e188;
    let _e189 = getFromColor((&param_11));
    from_ = _e189;
    let _e190 = (*uv_2);
    param_12 = _e190;
    let _e191 = getToColor((&param_12));
    to = _e191;
    let _e193 = q_1[0u];
    let _e196 = (*uv_2)[1u];
    param_13 = vec2<f32>((_e193 * 6f), (_e196 * 140f));
    let _e199 = sbNoise((&param_13));
    let _e201 = q_1;
    param_14 = floor((_e201 * vec2<f32>(90f, 260f)));
    let _e204 = sbHash((&param_14));
    scratch = ((_e199 * 0.6f) + (_e204 * 0.4f));
    let _e208 = uniforms.frost;
    let _e209 = s;
    let _e212 = scratch;
    matte = ((_e208 * smoothstep(0.02f, 0.4f, _e209)) * (0.75f + (0.25f * _e212)));
    let _e216 = from_;
    l = dot(_e216.xyz, vec3<f32>(0.3f, 0.59f, 0.11f));
    let _e219 = l;
    let _e224 = uniforms.sandColor;
    let _e228 = uniforms.sandColor[3u];
    let _e232 = scratch;
    frosted = (mix(vec3((0.5f + (0.45f * _e219))), _e224.xyz, vec3((0.18f * _e228))) + vec3(((_e232 - 0.5f) * 0.12f)));
    let _e237 = from_;
    let _e239 = frosted;
    let _e240 = matte;
    old = mix(_e237.xyz, _e239, vec3(_e240));
    let _e243 = q_1;
    let _e245 = uniforms.pits;
    c_1 = (_e243 * _e245);
    let _e247 = c_1;
    ci = floor(_e247);
    let _e249 = c_1;
    param_15 = ((_e249 * 3f) + vec2(7f));
    let _e253 = sbNoise((&param_15));
    rag = (0.8f + (0.4f * _e253));
    d = 9f;
    j = -1i;
    loop {
        let _e256 = j;
        if (_e256 <= 1i) {
            i_1 = -1i;
            loop {
                let _e258 = i_1;
                if (_e258 <= 1i) {
                    let _e260 = ci;
                    let _e261 = i_1;
                    let _e263 = j;
                    id_1 = (_e260 + vec2<f32>(f32(_e261), f32(_e263)));
                    let _e267 = id_1;
                    let _e270 = id_1;
                    param_16 = (_e270 + vec2(0.5f));
                    let _e273 = sbHash((&param_16));
                    let _e274 = id_1;
                    param_17 = (_e274 + vec2(9.1f));
                    let _e277 = sbHash((&param_17));
                    o = ((_e267 + vec2(0.2f)) + (vec2<f32>(_e273, _e277) * 0.6f));
                    let _e281 = id_1;
                    param_18 = (_e281 + vec2(4.7f));
                    let _e284 = sbHash((&param_18));
                    onset = (0.25f + (0.55f * _e284));
                    let _e287 = onset;
                    let _e288 = s;
                    let _e292 = s;
                    r = ((1.1f * pow(smoothstep(_e287, 1f, _e288), 0.7f)) + (0.5f * smoothstep(0.85f, 1f, _e292)));
                    let _e296 = d;
                    let _e297 = c_1;
                    let _e298 = o;
                    let _e301 = rag;
                    let _e303 = r;
                    d = min(_e296, ((length((_e297 - _e298)) * _e301) - _e303));
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e306 = i_1;
                    i_1 = (_e306 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e308 = j;
            j = (_e308 + 1i);
        }
    }
    let _e310 = d;
    through = (1f - smoothstep(-0.06f, 0f, _e310));
    let _e313 = d;
    let _e315 = through;
    let _e317 = s;
    shade = ((smoothstep(-0.22f, 0f, _e313) * _e315) * (1f - smoothstep(0.8f, 1f, _e317)));
    let _e321 = d;
    let _e324 = through;
    let _e327 = s;
    chip = (((1f - smoothstep(0f, 0.12f, _e321)) * (1f - _e324)) * smoothstep(0.2f, 0.3f, _e327));
    let _e330 = to;
    let _e332 = shade;
    bare = (_e330.xyz * (1f - (0.45f * _e332)));
    let _e336 = old;
    let _e337 = chip;
    old = mix(_e336, vec3<f32>(1f, 1f, 1f), vec3((0.3f * _e337)));
    let _e341 = s;
    let _e343 = s;
    act = (smoothstep(0f, 0.12f, _e341) * (1f - smoothstep(0.6f, 1f, _e343)));
    let _e347 = bare;
    let _e349 = uniforms.sandColor;
    let _e351 = act;
    let _e355 = uniforms.sandColor[3u];
    bare = mix(_e347, _e349.xyz, vec3(((0.12f * _e351) * _e355)));
    let _e359 = old;
    let _e360 = bare;
    let _e361 = through;
    col = mix(_e359, _e360, vec3(_e361));
    let _e365 = from_[3u];
    let _e367 = to[3u];
    let _e368 = through;
    a = mix(_e365, _e367, _e368);
    let _e370 = q_1;
    param_19 = _e370;
    let _e371 = p_2;
    param_20 = _e371;
    param_21 = vec2<f32>(4f, 60f);
    param_22 = 9f;
    param_23 = 1f;
    let _e372 = sbGrains((&param_19), (&param_20), (&param_21), (&param_22), (&param_23));
    g1_ = _e372;
    let _e373 = q_1;
    param_24 = _e373;
    let _e374 = p_2;
    param_25 = _e374;
    param_26 = vec2<f32>(2.5f, 32f);
    param_27 = 6f;
    param_28 = 17f;
    let _e375 = sbGrains((&param_24), (&param_25), (&param_26), (&param_27), (&param_28));
    g2_ = _e375;
    let _e376 = g1_;
    let _e377 = g2_;
    grains = max(_e376, _e377);
    let _e380 = q_1[0u];
    let _e382 = p_2;
    let _e386 = (*uv_2)[1u];
    param_29 = vec2<f32>(((_e380 * 2.5f) - (_e382 * 30f)), (_e386 * 50f));
    let _e389 = sbNoise((&param_29));
    stream = _e389;
    let _e390 = act;
    let _e392 = uniforms.sand;
    let _e394 = stream;
    let _e396 = grains;
    let _e402 = uniforms.sandColor[3u];
    sa = (clamp(((_e390 * _e392) * ((0.4f * _e394) + _e396)), 0f, 1f) * _e402);
    let _e405 = uniforms.sandColor;
    let _e407 = grains;
    sc = (_e405.xyz * (0.8f + (0.3f * _e407)));
    let _e411 = sa;
    let _e412 = a;
    let _e413 = sa;
    outA = (_e411 + (_e412 * (1f - _e413)));
    let _e417 = sc;
    let _e418 = sa;
    let _e420 = col;
    let _e421 = a;
    let _e423 = sa;
    let _e427 = outA;
    outC = (((_e417 * _e418) + ((_e420 * _e421) * (1f - _e423))) / vec3(max(_e427, 0.0001f)));
    let _e431 = outC;
    let _e432 = outA;
    return vec4<f32>(_e431.x, _e431.y, _e431.z, _e432);
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.sand = params.sand;
    uniforms.frost = params.frost;
    uniforms.pits = params.pits;
    uniforms.sandColor = params.sand_color;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
