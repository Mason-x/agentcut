// Adapted from gl-transitions@3.7.0 (HilbertWipe)
struct Params {
    ribbon_width: f32,
    glow_color: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    ribbonWidth: f32,
    glowColor: vec4<f32>,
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

fn distToSegment(p: ptr<function, vec2<f32>>, a: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>) -> f32 {
    var pa: vec2<f32>;
    var ba: vec2<f32>;
    var h: f32;

    let _e51 = (*p);
    let _e52 = (*a);
    pa = (_e51 - _e52);
    let _e54 = (*b);
    let _e55 = (*a);
    ba = (_e54 - _e55);
    let _e57 = pa;
    let _e58 = ba;
    let _e60 = ba;
    let _e61 = ba;
    h = clamp((dot(_e57, _e58) / dot(_e60, _e61)), 0f, 1f);
    let _e65 = pa;
    let _e66 = ba;
    let _e67 = h;
    return length((_e65 - (_e66 * _e67)));
}

fn hilbertIndex(cell: ptr<function, vec2<f32>>) -> f32 {
    var x: f32;
    var y: f32;
    var d: f32;
    var s: f32;
    var i: i32;
    var rx: f32;
    var ry: f32;
    var q: f32;
    var tmp: f32;

    let _e56 = (*cell)[0u];
    x = clamp(floor(_e56), 0f, 15f);
    let _e60 = (*cell)[1u];
    y = clamp(floor(_e60), 0f, 15f);
    d = 0f;
    s = 8f;
    i = 0i;
    loop {
        let _e63 = i;
        if (_e63 < 4i) {
            let _e65 = s;
            let _e66 = x;
            rx = step(_e65, _e66);
            let _e68 = s;
            let _e69 = y;
            ry = step(_e68, _e69);
            let _e71 = rx;
            let _e72 = ry;
            let _e75 = rx;
            let _e77 = ry;
            q = ((_e71 * (3f - _e72)) + ((1f - _e75) * _e77));
            let _e80 = s;
            let _e81 = s;
            let _e83 = q;
            let _e85 = d;
            d = (_e85 + ((_e80 * _e81) * _e83));
            let _e87 = rx;
            let _e88 = s;
            let _e90 = x;
            x = (_e90 - (_e87 * _e88));
            let _e92 = ry;
            let _e93 = s;
            let _e95 = y;
            y = (_e95 - (_e92 * _e93));
            let _e97 = ry;
            if (_e97 < 0.5f) {
                let _e99 = rx;
                if (_e99 > 0.5f) {
                    let _e101 = s;
                    let _e103 = x;
                    x = ((_e101 - 1f) - _e103);
                    let _e105 = s;
                    let _e107 = y;
                    y = ((_e105 - 1f) - _e107);
                }
                let _e109 = x;
                tmp = _e109;
                let _e110 = y;
                x = _e110;
                let _e111 = tmp;
                y = _e111;
            }
            let _e112 = s;
            s = (_e112 * 0.5f);
            continue;
        } else {
            break;
        }
        continuing {
            let _e114 = i;
            i = (_e114 + 1i);
        }
    }
    let _e116 = d;
    return _e116;
}

fn gl_transition(uv_2: ptr<function, vec2<f32>>) -> vec4<f32> {
    var gridPos: vec2<f32>;
    var cell_1: vec2<f32>;
    var local: vec2<f32>;
    var d0_: f32;
    var param: vec2<f32>;
    var dist: f32;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<f32>;
    var param_5: vec2<f32>;
    var param_6: vec2<f32>;
    var param_7: vec2<f32>;
    var param_8: vec2<f32>;
    var param_9: vec2<f32>;
    var param_10: vec2<f32>;
    var param_11: vec2<f32>;
    var param_12: vec2<f32>;
    var param_13: vec2<f32>;
    var param_14: vec2<f32>;
    var param_15: vec2<f32>;
    var param_16: vec2<f32>;
    var tCell: f32;
    var localP: f32;
    var aa: f32;
    var baseW: f32;
    var halfW: f32;
    var ribbonMask: f32;
    var fromCol: vec4<f32>;
    var param_17: vec2<f32>;
    var toCol: vec4<f32>;
    var param_18: vec2<f32>;
    var baseCol: vec4<f32>;
    var edgeGlow: f32;
    var finalRgb: vec3<f32>;
    var phi_223_: bool;
    var phi_250_: bool;
    var phi_276_: bool;
    var phi_301_: bool;

    let _e81 = (*uv_2);
    gridPos = (_e81 * 16f);
    let _e83 = gridPos;
    cell_1 = floor(clamp(_e83, vec2(0f), vec2(15.999f)));
    let _e88 = gridPos;
    local = (fract(_e88) - vec2(0.5f));
    let _e92 = cell_1;
    param = _e92;
    let _e93 = hilbertIndex((&param));
    d0_ = _e93;
    let _e94 = local;
    dist = length(_e94);
    let _e97 = cell_1[0u];
    let _e98 = (_e97 < 15f);
    phi_223_ = _e98;
    if _e98 {
        let _e99 = cell_1;
        param_1 = (_e99 + vec2<f32>(1f, 0f));
        let _e101 = hilbertIndex((&param_1));
        let _e102 = d0_;
        phi_223_ = (abs((_e101 - _e102)) < 1.5f);
    }
    let _e107 = phi_223_;
    if _e107 {
        let _e108 = dist;
        let _e109 = local;
        param_2 = _e109;
        param_3 = vec2<f32>(0f, 0f);
        param_4 = vec2<f32>(0.5f, 0f);
        let _e110 = distToSegment((&param_2), (&param_3), (&param_4));
        dist = min(_e108, _e110);
    }
    let _e113 = cell_1[0u];
    let _e114 = (_e113 > 0f);
    phi_250_ = _e114;
    if _e114 {
        let _e115 = cell_1;
        param_5 = (_e115 + vec2<f32>(-1f, 0f));
        let _e117 = hilbertIndex((&param_5));
        let _e118 = d0_;
        phi_250_ = (abs((_e117 - _e118)) < 1.5f);
    }
    let _e123 = phi_250_;
    if _e123 {
        let _e124 = dist;
        let _e125 = local;
        param_6 = _e125;
        param_7 = vec2<f32>(0f, 0f);
        param_8 = vec2<f32>(-0.5f, 0f);
        let _e126 = distToSegment((&param_6), (&param_7), (&param_8));
        dist = min(_e124, _e126);
    }
    let _e129 = cell_1[1u];
    let _e130 = (_e129 < 15f);
    phi_276_ = _e130;
    if _e130 {
        let _e131 = cell_1;
        param_9 = (_e131 + vec2<f32>(0f, 1f));
        let _e133 = hilbertIndex((&param_9));
        let _e134 = d0_;
        phi_276_ = (abs((_e133 - _e134)) < 1.5f);
    }
    let _e139 = phi_276_;
    if _e139 {
        let _e140 = dist;
        let _e141 = local;
        param_10 = _e141;
        param_11 = vec2<f32>(0f, 0f);
        param_12 = vec2<f32>(0f, 0.5f);
        let _e142 = distToSegment((&param_10), (&param_11), (&param_12));
        dist = min(_e140, _e142);
    }
    let _e145 = cell_1[1u];
    let _e146 = (_e145 > 0f);
    phi_301_ = _e146;
    if _e146 {
        let _e147 = cell_1;
        param_13 = (_e147 + vec2<f32>(0f, -1f));
        let _e149 = hilbertIndex((&param_13));
        let _e150 = d0_;
        phi_301_ = (abs((_e149 - _e150)) < 1.5f);
    }
    let _e155 = phi_301_;
    if _e155 {
        let _e156 = dist;
        let _e157 = local;
        param_14 = _e157;
        param_15 = vec2<f32>(0f, 0f);
        param_16 = vec2<f32>(0f, -0.5f);
        let _e158 = distToSegment((&param_14), (&param_15), (&param_16));
        dist = min(_e156, _e158);
    }
    let _e160 = d0_;
    tCell = (_e160 / 255f);
    let _e162 = tCell;
    let _e164 = tCell;
    let _e168 = uniforms.progress;
    localP = smoothstep((_e162 * 0.55f), ((_e164 * 0.55f) + 0.45f), _e168);
    aa = 0.04f;
    let _e171 = uniforms.ribbonWidth;
    baseW = clamp(_e171, 0.1f, 0.4f);
    let _e173 = aa;
    let _e176 = localP;
    let _e178 = baseW;
    let _e179 = aa;
    let _e184 = localP;
    let _e186 = baseW;
    halfW = (((-(_e173) * 1.5f) + (smoothstep(0f, 0.38f, _e176) * (_e178 + (_e179 * 1.5f)))) + (smoothstep(0.32f, 1f, _e184) * (0.82f - _e186)));
    let _e190 = halfW;
    let _e191 = aa;
    let _e193 = halfW;
    let _e194 = aa;
    let _e196 = dist;
    ribbonMask = smoothstep((_e190 + _e191), (_e193 - _e194), _e196);
    let _e198 = (*uv_2);
    param_17 = _e198;
    let _e199 = getFromColor((&param_17));
    fromCol = _e199;
    let _e200 = (*uv_2);
    param_18 = _e200;
    let _e201 = getToColor((&param_18));
    toCol = _e201;
    let _e202 = fromCol;
    let _e203 = toCol;
    let _e204 = ribbonMask;
    baseCol = mix(_e202, _e203, vec4(_e204));
    let _e207 = aa;
    let _e209 = dist;
    let _e210 = halfW;
    let _e215 = localP;
    let _e217 = localP;
    edgeGlow = (((smoothstep((_e207 * 3f), 0f, abs((_e209 - _e210))) * 4f) * _e215) * (1f - _e217));
    let _e220 = baseCol;
    let _e223 = uniforms.glowColor;
    let _e227 = uniforms.glowColor[3u];
    let _e229 = edgeGlow;
    let _e233 = baseCol[3u];
    finalRgb = (_e220.xyz + ((((_e223.xyz * _e227) * _e229) * 0.85f) * _e233));
    let _e236 = finalRgb;
    let _e238 = baseCol[3u];
    return vec4<f32>(_e236.x, _e236.y, _e236.z, _e238);
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.ribbonWidth = params.ribbon_width;
    uniforms.glowColor = params.glow_color;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
