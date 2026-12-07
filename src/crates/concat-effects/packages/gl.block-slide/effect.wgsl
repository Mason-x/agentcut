// Adapted from gl-transitions@3.7.0 (BlockSlide)
struct Params {
    grid_x: f32,
    grid_y: f32,
    direction_x: f32,
    direction_y: f32,
    stagger: f32,
    zoom: f32,
    background: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    grid: vec2<i32>,
    direction: vec2<f32>,
    stagger: f32,
    zoom: f32,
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

fn gl_hash(p: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e33 = (*p);
    p3_ = fract((_e33.xyx * 0.1031f));
    let _e37 = p3_;
    let _e38 = p3_;
    let _e43 = p3_;
    p3_ = (_e43 + vec3(dot(_e37, (_e38.yzx + vec3(33.33f)))));
    let _e47 = p3_[0u];
    let _e49 = p3_[1u];
    let _e52 = p3_[2u];
    return fract(((_e47 + _e49) * _e52));
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var vertical: bool;
    var backward: bool;
    var local: bool;
    var g: vec2<f32>;
    var a: f32;
    var local_1: f32;
    var b: f32;
    var local_2: f32;
    var n: f32;
    var local_3: f32;
    var strips: f32;
    var local_4: f32;
    var r: f32;
    var rowOrder: f32;
    var local_5: f32;
    var local_6: f32;
    var st: f32;
    var z: f32;
    var an: f32;
    var bn: f32;
    var rear: f32;
    var k: i32;
    var i: f32;
    var order: f32;
    var local_7: f32;
    var p_1: f32;
    var pin: f32;
    var zi: f32;
    var param: vec2<f32>;
    var sFrom: f32;
    var sTo: f32;
    var l: vec4<f32>;
    var inFrom: bool;
    var inTo: bool;
    var q: vec2<f32>;
    var local_8: vec2<f32>;
    var local_9: vec2<f32>;
    var local_10: vec4<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var phi_410_: bool;
    var phi_422_: bool;

    let _e74 = uniforms.direction[1u];
    let _e78 = uniforms.direction[0u];
    vertical = (abs(_e74) > abs(_e78));
    let _e81 = vertical;
    if _e81 {
        let _e84 = uniforms.direction[1u];
        local = (_e84 < 0f);
    } else {
        let _e88 = uniforms.direction[0u];
        local = (_e88 < 0f);
    }
    let _e90 = local;
    backward = _e90;
    let _e92 = uniforms.grid;
    g = max(vec2<f32>(_e92), vec2(1f));
    let _e96 = vertical;
    if _e96 {
        let _e98 = (*uv_2)[1u];
        local_1 = _e98;
    } else {
        let _e100 = (*uv_2)[0u];
        local_1 = _e100;
    }
    let _e101 = local_1;
    a = _e101;
    let _e102 = vertical;
    if _e102 {
        let _e104 = (*uv_2)[0u];
        local_2 = _e104;
    } else {
        let _e106 = (*uv_2)[1u];
        local_2 = _e106;
    }
    let _e107 = local_2;
    b = _e107;
    let _e108 = backward;
    if _e108 {
        let _e109 = a;
        a = (1f - _e109);
    }
    let _e111 = vertical;
    if _e111 {
        let _e113 = g[1u];
        local_3 = _e113;
    } else {
        let _e115 = g[0u];
        local_3 = _e115;
    }
    let _e116 = local_3;
    n = min(_e116, 40f);
    let _e118 = vertical;
    if _e118 {
        let _e120 = g[0u];
        local_4 = _e120;
    } else {
        let _e122 = g[1u];
        local_4 = _e122;
    }
    let _e123 = local_4;
    strips = _e123;
    let _e124 = b;
    let _e125 = strips;
    let _e128 = strips;
    r = min(floor((_e124 * _e125)), (_e128 - 1f));
    let _e131 = strips;
    if (_e131 > 1f) {
        let _e133 = vertical;
        if _e133 {
            let _e134 = r;
            local_6 = _e134;
        } else {
            let _e135 = strips;
            let _e137 = r;
            local_6 = ((_e135 - 1f) - _e137);
        }
        let _e139 = local_6;
        let _e140 = strips;
        local_5 = (_e139 / (_e140 - 1f));
    } else {
        local_5 = 0f;
    }
    let _e143 = local_5;
    rowOrder = _e143;
    let _e145 = uniforms.stagger;
    st = clamp(_e145, 0f, 0.95f);
    let _e148 = uniforms.zoom;
    z = clamp(_e148, 0f, 0.9f);
    let _e150 = a;
    let _e151 = n;
    an = (_e150 * _e151);
    let _e153 = b;
    let _e154 = strips;
    let _e156 = r;
    bn = ((_e153 * _e154) - _e156);
    let _e159 = uniforms.progress;
    let _e160 = st;
    let _e161 = rowOrder;
    let _e165 = st;
    rear = clamp(((_e159 - (_e160 * mix(_e161, 1f, 0.2f))) / (1f - _e165)), 0f, 1f);
    let _e169 = rear;
    let _e170 = rear;
    let _e172 = rear;
    rear = ((_e169 * _e170) * (3f - (2f * _e172)));
    k = 0i;
    loop {
        let _e176 = k;
        if (_e176 < 40i) {
            let _e178 = k;
            i = f32(_e178);
            let _e180 = i;
            let _e181 = n;
            if (_e180 >= _e181) {
                break;
            }
            let _e183 = rowOrder;
            let _e184 = n;
            if (_e184 > 1f) {
                let _e186 = n;
                let _e188 = i;
                let _e190 = n;
                local_7 = (((_e186 - 1f) - _e188) / (_e190 - 1f));
            } else {
                local_7 = 0f;
            }
            let _e193 = local_7;
            order = mix(_e183, _e193, 0.2f);
            let _e196 = uniforms.progress;
            let _e197 = st;
            let _e198 = order;
            let _e201 = st;
            p_1 = clamp(((_e196 - (_e197 * _e198)) / (1f - _e201)), 0f, 1f);
            let _e205 = p_1;
            let _e206 = p_1;
            let _e208 = p_1;
            p_1 = ((_e205 * _e206) * (3f - (2f * _e208)));
            let _e212 = rear;
            let _e214 = n;
            let _e216 = i;
            let _e218 = n;
            pin = max(0f, (1f - ((1f - _e212) * (1f + (((_e214 - 1f) - _e216) / _e218)))));
            let _e224 = i;
            let _e225 = r;
            param = (vec2<f32>(_e224, _e225) + vec2(3.7f));
            let _e229 = gl_hash((&param));
            let _e231 = z;
            zi = select(0f, _e231, (_e229 < 0.5f));
            let _e233 = zi;
            let _e234 = p_1;
            let _e236 = p_1;
            sFrom = (1f - ((_e233 * _e234) * _e236));
            let _e239 = zi;
            let _e240 = pin;
            let _e243 = pin;
            sTo = (1f - ((_e239 * (1f - _e240)) * (1f - _e243)));
            let _e247 = an;
            let _e248 = i;
            let _e250 = p_1;
            let _e251 = n;
            let _e254 = sFrom;
            let _e258 = sFrom;
            let _e260 = bn;
            let _e261 = sFrom;
            let _e265 = sFrom;
            let _e267 = an;
            let _e268 = i;
            let _e270 = pin;
            let _e272 = n;
            let _e275 = sTo;
            let _e279 = sTo;
            let _e281 = bn;
            let _e282 = sTo;
            let _e286 = sTo;
            l = vec4<f32>(((((_e247 - _e248) - (_e250 * _e251)) - (0.5f * (1f - _e254))) / _e258), ((_e260 - (0.5f * (1f - _e261))) / _e265), ((((_e267 - _e268) - ((_e270 - 1f) * _e272)) - (0.5f * (1f - _e275))) / _e279), ((_e281 - (0.5f * (1f - _e282))) / _e286));
            let _e289 = l;
            let _e292 = all((_e289.xy >= vec2<f32>(0f, 0f)));
            phi_410_ = _e292;
            if _e292 {
                let _e293 = l;
                phi_410_ = all((_e293.xy < vec2<f32>(1f, 1f)));
            }
            let _e298 = phi_410_;
            inFrom = _e298;
            let _e299 = l;
            let _e302 = all((_e299.zw >= vec2<f32>(0f, 0f)));
            phi_422_ = _e302;
            if _e302 {
                let _e303 = l;
                phi_422_ = all((_e303.zw < vec2<f32>(1f, 1f)));
            }
            let _e308 = phi_422_;
            inTo = _e308;
            let _e309 = inFrom;
            let _e310 = inTo;
            if (_e309 || _e310) {
                let _e312 = i;
                let _e313 = r;
                let _e315 = inTo;
                if _e315 {
                    let _e316 = l;
                    local_8 = _e316.zw;
                } else {
                    let _e318 = l;
                    local_8 = _e318.xy;
                }
                let _e320 = local_8;
                let _e322 = n;
                let _e323 = strips;
                q = ((vec2<f32>(_e312, _e313) + _e320) / vec2<f32>(_e322, _e323));
                let _e326 = backward;
                if _e326 {
                    let _e328 = q[0u];
                    q[0u] = (1f - _e328);
                }
                let _e331 = vertical;
                if _e331 {
                    let _e332 = q;
                    local_9 = _e332.yx;
                } else {
                    let _e334 = q;
                    local_9 = _e334;
                }
                let _e335 = local_9;
                q = _e335;
                let _e336 = inTo;
                if _e336 {
                    let _e337 = q;
                    param_1 = _e337;
                    let _e338 = getToColor((&param_1));
                    local_10 = _e338;
                } else {
                    let _e339 = q;
                    param_2 = _e339;
                    let _e340 = getFromColor((&param_2));
                    local_10 = _e340;
                }
                let _e341 = local_10;
                return _e341;
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e342 = k;
            k = (_e342 + 1i);
        }
    }
    let _e345 = uniforms.background;
    return _e345;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.grid = vec2<i32>(i32(round(params.grid_x)), i32(round(params.grid_y)));
    uniforms.direction = vec2<f32>(params.direction_x, params.direction_y);
    uniforms.stagger = params.stagger;
    uniforms.zoom = params.zoom;
    uniforms.background = params.background;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
