// Adapted from gl-transitions@3.7.0 (LineFeed)
struct Params {
    rows: f32,
    cells: f32,
    cursor: vec4<f32>,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    rows: i32,
    cells: i32,
    cursor: vec4<f32>,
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
    var n: f32;
    var u: f32;
    var k: f32;
    var f: f32;
    var s: f32;
    var feed: f32;
    var local: f32;
    var y: f32;
    var param: vec2<f32>;
    var b: vec4<f32>;
    var param_1: vec2<f32>;
    var row: f32;
    var c: f32;
    var typed: f32;
    var head: f32;
    var local_1: f32;
    var local_2: f32;
    var cell: f32;
    var col: vec4<f32>;
    var local_3: vec4<f32>;
    var ly: f32;
    var lit: f32;
    var box: f32;

    let _e51 = uniforms.rows;
    n = f32(_e51);
    let _e54 = uniforms.progress;
    let _e55 = n;
    u = (_e54 * _e55);
    let _e57 = u;
    let _e59 = n;
    k = min(floor(_e57), (_e59 - 1f));
    let _e62 = u;
    let _e63 = k;
    f = (_e62 - _e63);
    let _e65 = f;
    s = clamp((_e65 / 0.3f), 0f, 1f);
    let _e68 = s;
    if (_e68 < 0.55f) {
        let _e70 = s;
        local = (1.06f * smoothstep(0f, 0.55f, _e70));
    } else {
        let _e73 = s;
        local = (1.06f - (0.06f * smoothstep(0.55f, 1f, _e73)));
    }
    let _e77 = local;
    feed = _e77;
    let _e79 = (*uv_2)[1u];
    let _e81 = k;
    let _e82 = feed;
    let _e84 = n;
    y = ((1f - _e79) + ((_e81 + _e82) / _e84));
    let _e87 = y;
    if (_e87 < 1f) {
        let _e90 = (*uv_2)[0u];
        let _e91 = y;
        param = vec2<f32>(_e90, (1f - _e91));
        let _e94 = getFromColor((&param));
        return _e94;
    }
    let _e96 = (*uv_2)[0u];
    let _e97 = y;
    param_1 = vec2<f32>(_e96, abs((2f - _e97)));
    let _e101 = getToColor((&param_1));
    b = _e101;
    let _e102 = y;
    let _e104 = n;
    let _e107 = n;
    row = min(floor(((_e102 - 1f) * _e104)), (_e107 - 1f));
    let _e111 = uniforms.cells;
    c = f32(_e111);
    let _e113 = f;
    typed = clamp(((_e113 - 0.3f) / 0.7f), 0f, 1f);
    let _e117 = row;
    let _e118 = k;
    if (_e117 < _e118) {
        let _e120 = c;
        local_1 = (_e120 + 1f);
    } else {
        let _e122 = row;
        let _e123 = k;
        if (_e122 > _e123) {
            local_2 = -1f;
        } else {
            let _e125 = typed;
            let _e126 = c;
            local_2 = floor((_e125 * (_e126 + 1f)));
        }
        let _e130 = local_2;
        local_1 = _e130;
    }
    let _e131 = local_1;
    head = _e131;
    let _e133 = (*uv_2)[0u];
    let _e134 = c;
    cell = floor((_e133 * _e134));
    let _e137 = cell;
    let _e138 = head;
    if (_e137 < _e138) {
        let _e140 = b;
        local_3 = _e140;
    } else {
        let _e141 = b;
        let _e143 = (_e141.xyz * 0.16f);
        let _e145 = b[3u];
        local_3 = vec4<f32>(_e143.x, _e143.y, _e143.z, _e145);
    }
    let _e150 = local_3;
    col = _e150;
    let _e151 = y;
    let _e153 = n;
    ly = fract(((_e151 - 1f) * _e153));
    let _e156 = s;
    lit = step(0.5f, _e156);
    let _e158 = cell;
    let _e159 = head;
    let _e162 = ly;
    let _e165 = ly;
    let _e168 = lit;
    box = (((select(0f, 1f, (_e158 == _e159)) * step(0.1f, _e162)) * step(_e165, 0.9f)) * _e168);
    let _e170 = col;
    let _e172 = uniforms.cursor;
    let _e173 = box;
    let _e177 = uniforms.cursor[3u];
    return mix(_e170, _e172, vec4(((0.9f * _e173) * _e177)));
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.rows = i32(round(params.rows));
    uniforms.cells = i32(round(params.cells));
    uniforms.cursor = params.cursor;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
