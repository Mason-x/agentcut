// Adapted from gl-transitions@3.7.0 (Minesweeper)
struct Params {
    rows: f32,
    mines: f32,
    highlight: vec4<f32>,
    shade: vec4<f32>,
    plate: vec4<f32>,
    one: vec4<f32>,
    two: vec4<f32>,
    three: vec4<f32>,
    flash: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    rows: f32,
    mines: f32,
    highlight: vec4<f32>,
    shade: vec4<f32>,
    plate: vec4<f32>,
    one: vec4<f32>,
    two: vec4<f32>,
    three: vec4<f32>,
    flash: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn digitBit(d: ptr<function, f32>, q: ptr<function, vec2<f32>>) -> f32 {
    var code: f32;
    var phi_332_: bool;
    var phi_339_: bool;
    var phi_347_: bool;

    let _e86 = (*q)[0u];
    let _e87 = (_e86 < 0f);
    phi_332_ = _e87;
    if !(_e87) {
        let _e90 = (*q)[0u];
        phi_332_ = (_e90 > 2f);
    }
    let _e93 = phi_332_;
    phi_339_ = _e93;
    if !(_e93) {
        let _e96 = (*q)[1u];
        phi_339_ = (_e96 < 0f);
    }
    let _e99 = phi_339_;
    phi_347_ = _e99;
    if !(_e99) {
        let _e102 = (*q)[1u];
        phi_347_ = (_e102 > 4f);
    }
    let _e105 = phi_347_;
    if _e105 {
        return 0f;
    }
    code = 29850f;
    let _e106 = (*d);
    if (_e106 > 1.5f) {
        code = 29671f;
    }
    let _e108 = (*d);
    if (_e108 > 2.5f) {
        code = 31207f;
    }
    let _e110 = (*d);
    if (_e110 > 3.5f) {
        code = 18925f;
    }
    let _e112 = (*d);
    if (_e112 > 4.5f) {
        code = 31183f;
    }
    let _e114 = (*d);
    if (_e114 > 5.5f) {
        code = 31695f;
    }
    let _e116 = (*d);
    if (_e116 > 6.5f) {
        code = 18727f;
    }
    let _e118 = (*d);
    if (_e118 > 7.5f) {
        code = 31727f;
    }
    let _e120 = code;
    let _e122 = (*q)[1u];
    let _e125 = (*q)[0u];
    let _e129 = floor((_e120 / exp2(((_e122 * 3f) + _e125))));
    return (_e129 - (floor((_e129 / 2f)) * 2f));
}

fn digitMask(d_1: ptr<function, f32>, q_1: ptr<function, vec2<f32>>, e: ptr<function, vec2<f32>>) -> f32 {
    var g: vec2<f32>;
    var i: vec2<f32>;
    var w: vec2<f32>;
    var r: vec2<f32>;
    var param: f32;
    var param_1: vec2<f32>;
    var param_2: f32;
    var param_3: vec2<f32>;
    var param_4: f32;
    var param_5: vec2<f32>;
    var param_6: f32;
    var param_7: vec2<f32>;

    let _e97 = (*q_1);
    g = ((_e97 * vec2<f32>(3f, 5f)) - vec2(0.5f));
    let _e101 = g;
    i = floor(_e101);
    let _e103 = (*e);
    let _e106 = (*e);
    let _e109 = g;
    let _e110 = i;
    w = smoothstep((vec2(0.5f) - _e103), (vec2(0.5f) + _e106), (_e109 - _e110));
    let _e114 = i[0u];
    let _e116 = i[1u];
    r = vec2<f32>(_e114, (4f - _e116));
    let _e119 = (*d_1);
    param = _e119;
    let _e120 = r;
    param_1 = _e120;
    let _e121 = digitBit((&param), (&param_1));
    let _e122 = r;
    let _e124 = (*d_1);
    param_2 = _e124;
    param_3 = (_e122 + vec2<f32>(1f, 0f));
    let _e125 = digitBit((&param_2), (&param_3));
    let _e127 = w[0u];
    let _e129 = r;
    let _e131 = (*d_1);
    param_4 = _e131;
    param_5 = (_e129 - vec2<f32>(0f, 1f));
    let _e132 = digitBit((&param_4), (&param_5));
    let _e133 = r;
    let _e135 = (*d_1);
    param_6 = _e135;
    param_7 = (_e133 + vec2<f32>(1f, -1f));
    let _e136 = digitBit((&param_6), (&param_7));
    let _e138 = w[0u];
    let _e141 = w[1u];
    return mix(mix(_e121, _e125, _e127), mix(_e132, _e136, _e138), _e141);
}

fn gl_hash(p: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e84 = (*p);
    p3_ = fract((_e84.xyx * 0.1031f));
    let _e88 = p3_;
    let _e89 = p3_;
    let _e94 = p3_;
    p3_ = (_e94 + vec3(dot(_e88, (_e89.yzx + vec3(33.33f)))));
    let _e98 = p3_[0u];
    let _e100 = p3_[1u];
    let _e103 = p3_[2u];
    return fract(((_e98 + _e100) * _e103));
}

fn mineTime(c: ptr<function, vec2<f32>>, flood: ptr<function, f32>) -> f32 {
    var param_8: vec2<f32>;

    let _e85 = (*flood);
    let _e86 = (*c);
    param_8 = (_e86 + vec2(13.7f));
    let _e89 = gl_hash((&param_8));
    return mix(_e85, 0.94f, (0.35f + (0.6f * _e89)));
}

fn vnoise(p_1: ptr<function, vec2<f32>>) -> f32 {
    var i_1: vec2<f32>;
    var f: vec2<f32>;
    var param_9: vec2<f32>;
    var param_10: vec2<f32>;
    var param_11: vec2<f32>;
    var param_12: vec2<f32>;

    let _e89 = (*p_1);
    i_1 = floor(_e89);
    let _e91 = (*p_1);
    f = fract(_e91);
    let _e93 = f;
    let _e94 = f;
    let _e96 = f;
    f = ((_e93 * _e94) * (vec2(3f) - (_e96 * 2f)));
    let _e101 = i_1;
    param_9 = _e101;
    let _e102 = gl_hash((&param_9));
    let _e103 = i_1;
    param_10 = (_e103 + vec2<f32>(1f, 0f));
    let _e105 = gl_hash((&param_10));
    let _e107 = f[0u];
    let _e109 = i_1;
    param_11 = (_e109 + vec2<f32>(0f, 1f));
    let _e111 = gl_hash((&param_11));
    let _e112 = i_1;
    param_12 = (_e112 + vec2<f32>(1f, 1f));
    let _e114 = gl_hash((&param_12));
    let _e116 = f[0u];
    let _e119 = f[1u];
    return mix(mix(_e102, _e105, _e107), mix(_e111, _e114, _e116), _e119);
}

fn floodTime(c_1: ptr<function, vec2<f32>>, grid: ptr<function, vec2<f32>>) -> f32 {
    var t: f32;
    var k: i32;
    var fk: f32;
    var click: vec2<f32>;
    var param_13: vec2<f32>;
    var param_14: vec2<f32>;
    var d_2: vec2<f32>;
    var dist: f32;
    var n: f32;
    var param_15: vec2<f32>;
    var param_16: vec2<f32>;

    t = 1f;
    k = 0i;
    loop {
        let _e95 = k;
        if (_e95 < 6i) {
            let _e97 = k;
            fk = f32(_e97);
            let _e99 = fk;
            param_13 = vec2<f32>(_e99, 3.1f);
            let _e101 = gl_hash((&param_13));
            let _e102 = fk;
            param_14 = vec2<f32>(_e102, 8.7f);
            let _e104 = gl_hash((&param_14));
            let _e106 = (*grid);
            let _e109 = (*grid);
            click = floor((((vec2<f32>(_e101, _e104) * _e106) * 0.8f) + (_e109 * 0.1f)));
            let _e113 = (*c_1);
            let _e114 = click;
            d_2 = abs((_e113 - _e114));
            let _e118 = d_2[0u];
            let _e120 = d_2[1u];
            let _e123 = d_2[0u];
            let _e125 = d_2[1u];
            let _e130 = (*grid)[0u];
            let _e132 = (*grid)[1u];
            dist = ((max(_e118, _e120) + (0.6f * min(_e123, _e125))) / max(_e130, _e132));
            let _e135 = (*c_1);
            let _e138 = (*grid)[1u];
            let _e141 = fk;
            param_15 = (((_e135 * 3.3f) / vec2(_e138)) + vec2((_e141 * 5f)));
            let _e145 = vnoise((&param_15));
            n = _e145;
            let _e146 = t;
            let _e147 = fk;
            let _e150 = dist;
            let _e152 = n;
            let _e154 = n;
            t = min(_e146, ((0.02f + (_e147 * 0.11f)) + ((0.75f * _e150) * (1f + ((2f * _e152) * _e154)))));
            continue;
        } else {
            break;
        }
        continuing {
            let _e160 = k;
            k = (_e160 + 1i);
        }
    }
    let _e162 = t;
    let _e163 = (*c_1);
    param_16 = (_e163 + vec2(5.1f));
    let _e166 = gl_hash((&param_16));
    return min(_e162, (0.64f + (0.12f * _e166)));
}

fn isMine(c_2: ptr<function, vec2<f32>>, grid_1: ptr<function, vec2<f32>>) -> f32 {
    var inside: vec2<f32>;
    var param_17: vec2<f32>;

    let _e86 = (*c_2);
    let _e88 = (*c_2);
    let _e89 = (*grid_1);
    inside = (step(vec2<f32>(0f, 0f), _e86) * step(_e88, (_e89 - vec2(1f))));
    let _e94 = (*c_2);
    param_17 = (_e94 + vec2(71.3f));
    let _e97 = gl_hash((&param_17));
    let _e99 = uniforms.mines;
    let _e102 = inside[0u];
    let _e105 = inside[1u];
    return ((step(_e97, _e99) * _e102) * _e105);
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
    var nr: f32;
    var grid_2: vec2<f32>;
    var p_2: vec2<f32>;
    var c_3: vec2<f32>;
    var f_1: vec2<f32>;
    var a: vec4<f32>;
    var param_18: vec2<f32>;
    var b: vec4<f32>;
    var param_19: vec2<f32>;
    var e_1: f32;
    var mine: f32;
    var param_20: vec2<f32>;
    var param_21: vec2<f32>;
    var ft: f32;
    var param_22: vec2<f32>;
    var param_23: vec2<f32>;
    var t0_: f32;
    var local: f32;
    var param_24: vec2<f32>;
    var param_25: f32;
    var o: f32;
    var count: f32;
    var closedMines: f32;
    var j: i32;
    var i_2: i32;
    var n_1: vec2<f32>;
    var param_26: vec2<f32>;
    var param_27: vec2<f32>;
    var tn: f32;
    var param_28: vec2<f32>;
    var param_29: vec2<f32>;
    var param_30: vec2<f32>;
    var param_31: f32;
    var numbered: f32;
    var amp: f32;
    var bw: f32;
    var lt: f32;
    var rb: f32;
    var band: f32;
    var lit: f32;
    var closed: vec3<f32>;
    var fin: f32;
    var lo: vec2<f32>;
    var hi: vec2<f32>;
    var edge: vec2<f32>;
    var line: f32;
    var opened: vec3<f32>;
    var ink: vec4<f32>;
    var local_1: vec4<f32>;
    var local_2: vec4<f32>;
    var q_2: vec2<f32>;
    var param_32: f32;
    var param_33: vec2<f32>;
    var param_34: vec2<f32>;
    var col: vec3<f32>;

    let _e139 = uniforms.rows;
    nr = floor((_e139 + 0.5f));
    let _e142 = nr;
    let _e144 = uniforms.ratio;
    let _e149 = nr;
    grid_2 = vec2<f32>(max(1f, floor(((_e142 * _e144) + 0.5f))), _e149);
    let _e151 = (*uv_2);
    let _e152 = grid_2;
    p_2 = (_e151 * _e152);
    let _e154 = p_2;
    c_3 = floor(_e154);
    let _e156 = p_2;
    f_1 = fract(_e156);
    let _e158 = (*uv_2);
    param_18 = _e158;
    let _e159 = getFromColor((&param_18));
    a = _e159;
    let _e160 = (*uv_2);
    param_19 = _e160;
    let _e161 = getToColor((&param_19));
    b = _e161;
    let _e162 = nr;
    e_1 = (0.0012f * _e162);
    let _e164 = c_3;
    param_20 = _e164;
    let _e165 = grid_2;
    param_21 = _e165;
    let _e166 = isMine((&param_20), (&param_21));
    mine = _e166;
    let _e167 = c_3;
    param_22 = _e167;
    let _e168 = grid_2;
    param_23 = _e168;
    let _e169 = floodTime((&param_22), (&param_23));
    ft = _e169;
    let _e170 = mine;
    if (_e170 > 0.5f) {
        let _e172 = c_3;
        param_24 = _e172;
        let _e173 = ft;
        param_25 = _e173;
        let _e174 = mineTime((&param_24), (&param_25));
        local = _e174;
    } else {
        let _e175 = ft;
        local = _e175;
    }
    let _e176 = local;
    t0_ = _e176;
    let _e177 = t0_;
    let _e178 = t0_;
    let _e181 = uniforms.progress;
    o = smoothstep(_e177, (_e178 + 0.05f), _e181);
    count = 0f;
    closedMines = 0f;
    j = -1i;
    loop {
        let _e183 = j;
        if (_e183 <= 1i) {
            i_2 = -1i;
            loop {
                let _e185 = i_2;
                if (_e185 <= 1i) {
                    let _e187 = c_3;
                    let _e188 = i_2;
                    let _e190 = j;
                    n_1 = (_e187 + vec2<f32>(f32(_e188), f32(_e190)));
                    let _e194 = n_1;
                    param_26 = _e194;
                    let _e195 = grid_2;
                    param_27 = _e195;
                    let _e196 = isMine((&param_26), (&param_27));
                    if (_e196 > 0.5f) {
                        let _e198 = n_1;
                        param_28 = _e198;
                        let _e199 = grid_2;
                        param_29 = _e199;
                        let _e200 = floodTime((&param_28), (&param_29));
                        let _e201 = n_1;
                        param_30 = _e201;
                        param_31 = _e200;
                        let _e202 = mineTime((&param_30), (&param_31));
                        tn = _e202;
                        let _e203 = count;
                        count = (_e203 + 1f);
                        let _e205 = tn;
                        let _e206 = tn;
                        let _e209 = uniforms.progress;
                        let _e212 = closedMines;
                        closedMines = (_e212 + (1f - smoothstep(_e205, (_e206 + 0.05f), _e209)));
                    }
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e214 = i_2;
                    i_2 = (_e214 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e216 = j;
            j = (_e216 + 1i);
        }
    }
    let _e218 = mine;
    let _e220 = count;
    let _e223 = closedMines;
    let _e225 = count;
    numbered = ((((1f - _e218) * step(0.5f, _e220)) * _e223) / max(_e225, 1f));
    let _e229 = uniforms.progress;
    amp = smoothstep(0f, 0.08f, _e229);
    bw = 0.11f;
    let _e232 = f_1[0u];
    let _e234 = f_1[1u];
    lt = min(_e232, (1f - _e234));
    let _e238 = f_1[0u];
    let _e241 = f_1[1u];
    rb = min((1f - _e238), _e241);
    let _e243 = bw;
    let _e244 = e_1;
    let _e246 = bw;
    let _e247 = e_1;
    let _e249 = lt;
    let _e250 = rb;
    band = (1f - smoothstep((_e243 - _e244), (_e246 + _e247), min(_e249, _e250)));
    let _e254 = e_1;
    let _e256 = e_1;
    let _e257 = rb;
    let _e258 = lt;
    lit = smoothstep(-(_e254), _e256, (_e257 - _e258));
    let _e261 = a;
    let _e264 = uniforms.highlight;
    let _e268 = uniforms.highlight[3u];
    let _e269 = band;
    let _e271 = lit;
    let _e273 = amp;
    closed = mix(_e261.xyz, _e264.xyz, vec3((((_e268 * _e269) * _e271) * _e273)));
    let _e277 = closed;
    let _e279 = uniforms.shade;
    let _e283 = uniforms.shade[3u];
    let _e284 = band;
    let _e286 = lit;
    let _e289 = amp;
    closed = mix(_e277, _e279.xyz, vec3((((_e283 * _e284) * (1f - _e286)) * _e289)));
    let _e294 = uniforms.progress;
    fin = (1f - smoothstep(0.7f, 1f, _e294));
    let _e297 = f_1;
    let _e298 = c_3;
    lo = mix(vec2<f32>(1f, 1f), _e297, step(vec2(1f), _e298));
    let _e302 = f_1;
    let _e305 = c_3;
    let _e306 = grid_2;
    hi = mix(vec2<f32>(1f, 1f), (vec2(1f) - _e302), step(_e305, (_e306 - vec2(2f))));
    let _e311 = lo;
    let _e312 = hi;
    edge = min(_e311, _e312);
    let _e314 = e_1;
    let _e317 = edge[0u];
    let _e319 = edge[1u];
    line = (1f - smoothstep(0f, (2f * _e314), min(_e317, _e319)));
    let _e323 = b;
    let _e326 = uniforms.shade;
    let _e330 = uniforms.shade[3u];
    let _e332 = line;
    let _e334 = fin;
    opened = mix(_e323.xyz, _e326.xyz, vec3((((_e330 * 0.6f) * _e332) * _e334)));
    let _e338 = opened;
    let _e340 = uniforms.plate;
    let _e344 = uniforms.plate[3u];
    let _e345 = numbered;
    opened = mix(_e338, _e340.xyz, vec3((_e344 * _e345)));
    let _e349 = count;
    if (_e349 < 1.5f) {
        let _e352 = uniforms.one;
        local_1 = _e352;
    } else {
        let _e353 = count;
        if (_e353 < 2.5f) {
            let _e356 = uniforms.two;
            local_2 = _e356;
        } else {
            let _e358 = uniforms.three;
            local_2 = _e358;
        }
        let _e359 = local_2;
        local_1 = _e359;
    }
    let _e360 = local_1;
    ink = _e360;
    let _e361 = f_1;
    q_2 = ((_e361 - vec2<f32>(0.24f, 0.17f)) / vec2<f32>(0.52f, 0.66f));
    let _e364 = opened;
    let _e365 = ink;
    let _e368 = ink[3u];
    let _e369 = numbered;
    let _e371 = e_1;
    let _e373 = count;
    param_32 = _e373;
    let _e374 = q_2;
    param_33 = _e374;
    param_34 = (vec2<f32>(5.8f, 7.6f) * _e371);
    let _e375 = digitMask((&param_32), (&param_33), (&param_34));
    opened = mix(_e364, _e365.xyz, vec3(((_e368 * _e369) * _e375)));
    let _e379 = closed;
    let _e380 = opened;
    let _e381 = o;
    col = mix(_e379, _e380, vec3(_e381));
    let _e384 = col;
    let _e386 = uniforms.flash;
    let _e390 = uniforms.flash[3u];
    let _e392 = mine;
    let _e394 = o;
    let _e396 = o;
    col = mix(_e384, _e386.xyz, vec3(((((_e390 * 4f) * _e392) * _e394) * (1f - _e396))));
    let _e401 = col;
    let _e403 = a[3u];
    let _e405 = b[3u];
    let _e406 = o;
    return vec4<f32>(_e401.x, _e401.y, _e401.z, mix(_e403, _e405, _e406));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.rows = params.rows;
    uniforms.mines = params.mines;
    uniforms.highlight = params.highlight;
    uniforms.shade = params.shade;
    uniforms.plate = params.plate;
    uniforms.one = params.one;
    uniforms.two = params.two;
    uniforms.three = params.three;
    uniforms.flash = params.flash;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
