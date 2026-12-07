// Adapted from gl-transitions@3.7.0 (Toggles)
struct Params {
    flip: f32,
    background: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    flip: f32,
    background: vec4<f32>,
}

var<private> uniforms: GlUniforms;


fn getFromColor(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv);
    let _gl_c = from_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn getToColor(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
    let _gl_p = (*uv_1);
    let _gl_c = to_at(vec2<f32>(_gl_p.x, 1.0 - _gl_p.y));
    return vec4<f32>(to_display(_gl_c.rgb), _gl_c.a);
}

fn press(k: ptr<function, i32>) -> f32 {
    var v: vec4<f32>;
    var i: i32;
    var local: i32;
    var local_1: f32;
    var local_2: f32;
    var local_3: f32;

    let _e55 = (*k);
    v = select(vec4<f32>(9f, 18f, 5f, 14f), vec4<f32>(8f, 23f, 0f, 15f), vec4((_e55 < 4i)));
    let _e59 = (*k);
    if (_e59 < 4i) {
        let _e61 = (*k);
        local = _e61;
    } else {
        let _e62 = (*k);
        local = (_e62 - 4i);
    }
    let _e64 = local;
    i = _e64;
    let _e65 = i;
    if (_e65 == 0i) {
        let _e68 = v[0u];
        local_1 = _e68;
    } else {
        let _e69 = i;
        if (_e69 == 1i) {
            let _e72 = v[1u];
            local_2 = _e72;
        } else {
            let _e73 = i;
            if (_e73 == 2i) {
                let _e76 = v[2u];
                local_3 = _e76;
            } else {
                let _e78 = v[3u];
                local_3 = _e78;
            }
            let _e79 = local_3;
            local_2 = _e79;
        }
        let _e80 = local_2;
        local_1 = _e80;
    }
    let _e81 = local_1;
    return _e81;
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var st: vec2<f32>;
    var local_4: vec2<f32>;
    var frame: vec2<f32>;
    var cell: vec2<f32>;
    var q: vec2<f32>;
    var gap: f32;
    var spacing: f32;
    var turns: f32;
    var f: f32;
    var pressed: f32;
    var k_1: i32;
    var id: f32;
    var param: i32;
    var pc: vec2<f32>;
    var d: vec2<f32>;
    var dist: f32;
    var t0_: f32;
    var x: f32;
    var e: f32;
    var c: f32;
    var s: f32;
    var sy: f32;
    var lq: vec2<f32>;
    var odd: f32;
    var m: vec2<f32>;
    var inside: f32;
    var g: vec2<f32>;
    var suv: vec2<f32>;
    var local_5: vec2<f32>;
    var col: vec4<f32>;
    var local_6: vec4<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;

    let _e83 = uniforms.ratio;
    if (_e83 < 1f) {
        let _e85 = (*uv_2);
        local_4 = _e85.yx;
    } else {
        let _e87 = (*uv_2);
        local_4 = _e87;
    }
    let _e88 = local_4;
    st = _e88;
    let _e90 = uniforms.ratio;
    let _e92 = uniforms.ratio;
    frame = vec2<f32>(max(_e90, (1f / _e92)), 1f);
    let _e96 = st;
    cell = min(floor((_e96 * vec2<f32>(6f, 4f))), vec2<f32>(5f, 3f));
    let _e100 = st;
    let _e102 = cell;
    q = ((_e100 * vec2<f32>(6f, 4f)) - _e102);
    let _e105 = uniforms.progress;
    let _e108 = uniforms.progress;
    gap = (smoothstep(0f, 0.04f, _e105) * (1f - smoothstep(0.96f, 1f, _e108)));
    let _e113 = uniforms.flip;
    spacing = (0.92f - _e113);
    turns = 0f;
    f = 0f;
    pressed = 0f;
    k_1 = 0i;
    loop {
        let _e115 = k_1;
        if (_e115 < 8i) {
            let _e117 = k_1;
            param = _e117;
            let _e118 = press((&param));
            id = _e118;
            let _e119 = id;
            let _e124 = id;
            pc = vec2<f32>((_e119 - (floor((_e119 / 6f)) * 6f)), floor((_e124 / 6f)));
            let _e128 = pc;
            let _e129 = cell;
            d = abs((_e128 - _e129));
            let _e133 = d[0u];
            let _e135 = d[1u];
            dist = (_e133 + _e135);
            let _e137 = dist;
            if (_e137 < 1.5f) {
                let _e139 = k_1;
                let _e141 = spacing;
                let _e145 = dist;
                let _e147 = uniforms.flip;
                t0_ = ((0.06f + ((f32(_e139) * _e141) / 8f)) + ((_e145 * _e147) * 0.3f));
                let _e152 = uniforms.progress;
                let _e153 = t0_;
                let _e156 = uniforms.flip;
                x = clamp(((_e152 - _e153) / _e156), 0f, 1f);
                let _e159 = x;
                let _e161 = turns;
                turns = (_e161 + step(1f, _e159));
                let _e163 = x;
                let _e165 = x;
                if ((_e163 > 0f) && (_e165 < 1f)) {
                    let _e168 = x;
                    f = _e168;
                }
                let _e169 = dist;
                if (_e169 < 0.5f) {
                    let _e171 = pressed;
                    let _e173 = uniforms.progress;
                    let _e174 = t0_;
                    let _e177 = uniforms.flip;
                    let _e181 = uniforms.flip;
                    pressed = max(_e171, sin((3.1415927f * clamp((((_e173 - _e174) + (_e177 * 0.4f)) / (_e181 * 0.8f)), 0f, 1f))));
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e188 = k_1;
            k_1 = (_e188 + 1i);
        }
    }
    let _e190 = f;
    e = smoothstep(0f, 1f, _e190);
    let _e192 = e;
    c = cos((3.1415927f * _e192));
    let _e195 = c;
    let _e197 = pressed;
    s = (abs(_e195) * (1f - (0.1f * _e197)));
    let _e201 = pressed;
    let _e204 = e;
    sy = ((1f - (0.1f * _e201)) - (0.06f * sin((3.1415927f * _e204))));
    let _e209 = q;
    let _e212 = s;
    let _e214 = sy;
    lq = (((_e209 - vec2(0.5f)) / vec2<f32>(max(_e212, 0.0001f), _e214)) + vec2(0.5f));
    let _e219 = turns;
    let _e220 = e;
    let _e222 = (_e219 + step(0.5f, _e220));
    odd = (_e222 - (floor((_e222 / 2f)) * 2f));
    let _e227 = lq;
    let _e228 = lq;
    let _e232 = frame;
    m = ((min(_e227, (vec2(1f) - _e228)) * _e232) / vec2<f32>(6f, 4f));
    let _e236 = m[0u];
    let _e238 = m[1u];
    let _e242 = gap;
    inside = clamp((((min(_e236, _e238) / 0.002f) + 0.5f) - (_e242 * 2f)), 0f, 1f);
    let _e246 = inside;
    let _e247 = gap;
    let _e249 = lq[0u];
    let _e251 = q[0u];
    let _e255 = lq[1u];
    let _e257 = q[1u];
    inside = mix(1f, _e246, max(_e247, step(0.001f, (abs((_e249 - _e251)) + abs((_e255 - _e257))))));
    let _e264 = cell;
    let _e265 = lq;
    g = clamp(((_e264 + _e265) / vec2<f32>(6f, 4f)), vec2(0f), vec2(1f));
    let _e272 = uniforms.ratio;
    if (_e272 < 1f) {
        let _e274 = g;
        local_5 = _e274.yx;
    } else {
        let _e276 = g;
        local_5 = _e276;
    }
    let _e277 = local_5;
    suv = _e277;
    let _e278 = odd;
    if (_e278 > 0.5f) {
        let _e280 = suv;
        param_1 = _e280;
        let _e281 = getToColor((&param_1));
        local_6 = _e281;
    } else {
        let _e282 = suv;
        param_2 = _e282;
        let _e283 = getFromColor((&param_2));
        local_6 = _e283;
    }
    let _e284 = local_6;
    col = _e284;
    let _e285 = c;
    let _e289 = col;
    let _e291 = (_e289.xyz * (0.6f + (0.4f * abs(_e285))));
    col[0u] = _e291.x;
    col[1u] = _e291.y;
    col[2u] = _e291.z;
    let _e299 = uniforms.background;
    let _e300 = col;
    let _e301 = inside;
    return mix(_e299, _e300, vec4(_e301));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.flip = params.flip;
    uniforms.background = params.background;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
