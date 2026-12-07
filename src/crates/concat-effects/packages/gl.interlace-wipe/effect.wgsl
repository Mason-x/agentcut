// Adapted from gl-transitions@3.7.0 (InterlaceWipe)
struct Params {
    rows: f32,
    passes: f32,
    glow: f32,
}

struct GlUniforms {
    progress: f32,
    ratio: f32,
    rows: f32,
    passes: i32,
    glow: f32,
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
    var lines: f32;
    var cols: f32;
    var n: f32;
    var row: f32;
    var col: f32;
    var p: f32;
    var T: f32;
    var bestB: f32;
    var light: f32;
    var i: i32;
    var k: f32;
    var b: f32;
    var u: f32;
    var glowRows: f32;
    var blockRows: f32;
    var sweep: f32;
    var behind: f32;
    var param: vec2<f32>;
    var c: vec4<f32>;
    var param_1: vec2<f32>;
    var top: f32;
    var left: f32;
    var param_2: vec2<f32>;

    let _e50 = uniforms.rows;
    lines = max(floor(_e50), 1f);
    let _e53 = lines;
    let _e55 = uniforms.ratio;
    cols = max(floor(((_e53 * _e55) + 0.5f)), 1f);
    let _e61 = uniforms.passes;
    let _e64 = lines;
    n = max(min(clamp(f32(_e61), 2f, 6f), (1f + floor((log2(_e64) + 0.01f)))), 2f);
    let _e72 = (*uv_2)[1u];
    let _e74 = lines;
    let _e77 = lines;
    row = min(floor(((1f - _e72) * _e74)), (_e77 - 1f));
    let _e81 = (*uv_2)[0u];
    let _e82 = cols;
    let _e85 = cols;
    col = min(floor((_e81 * _e82)), (_e85 - 1f));
    let _e89 = uniforms.progress;
    let _e91 = uniforms.progress;
    let _e93 = uniforms.progress;
    let _e96 = uniforms.progress;
    p = mix(_e89, ((_e91 * _e93) * (3f - (2f * _e96))), 0.5f);
    let _e101 = n;
    T = (1.5f / (_e101 + 0.5f));
    bestB = 0f;
    light = 0f;
    i = 0i;
    loop {
        let _e104 = i;
        if (_e104 < 6i) {
            let _e106 = n;
            let _e108 = i;
            k = ((_e106 - 1f) - f32(_e108));
            let _e111 = k;
            if (_e111 < 0f) {
                break;
            }
            let _e113 = i;
            b = floor((exp2(f32(_e113)) + 0.5f));
            let _e118 = p;
            let _e119 = T;
            let _e121 = k;
            let _e123 = n;
            let _e127 = T;
            u = clamp(((_e118 - (((1f - _e119) * _e121) / (_e123 - 1f))) / _e127), 0f, 1f);
            let _e130 = b;
            let _e132 = lines;
            glowRows = max((1.5f * _e130), (0.05f * _e132));
            let _e135 = lines;
            let _e136 = b;
            blockRows = ceil((_e135 / _e136));
            let _e139 = u;
            let _e140 = blockRows;
            let _e141 = glowRows;
            let _e142 = b;
            sweep = (_e139 * (_e140 + (_e141 / _e142)));
            let _e146 = sweep;
            let _e147 = row;
            let _e148 = b;
            let _e152 = col;
            let _e153 = b;
            let _e157 = cols;
            let _e158 = b;
            behind = ((_e146 - floor((_e147 / _e148))) - ((floor((_e152 / _e153)) + 1f) / ceil((_e157 / _e158))));
            let _e163 = behind;
            if (_e163 >= -0.0001f) {
                let _e165 = b;
                bestB = _e165;
                let _e166 = glowRows;
                let _e167 = behind;
                let _e168 = b;
                light = (1f - smoothstep(0f, _e166, (_e167 * _e168)));
                break;
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e172 = i;
            i = (_e172 + 1i);
        }
    }
    let _e174 = bestB;
    if (_e174 == 0f) {
        let _e176 = (*uv_2);
        param = _e176;
        let _e177 = getFromColor((&param));
        return _e177;
    }
    let _e178 = bestB;
    if (_e178 <= 1f) {
        let _e180 = (*uv_2);
        param_1 = _e180;
        let _e181 = getToColor((&param_1));
        c = _e181;
    } else {
        let _e182 = row;
        let _e183 = bestB;
        let _e186 = bestB;
        top = (floor((_e182 / _e183)) * _e186);
        let _e188 = col;
        let _e189 = bestB;
        let _e192 = bestB;
        left = (floor((_e188 / _e189)) * _e192);
        let _e194 = left;
        let _e196 = cols;
        let _e198 = top;
        let _e200 = lines;
        param_2 = vec2<f32>(((_e194 + 0.5f) / _e196), (1f - ((_e198 + 0.5f) / _e200)));
        let _e204 = getToColor((&param_2));
        c = _e204;
    }
    let _e206 = uniforms.glow;
    let _e208 = light;
    let _e210 = c;
    let _e215 = c;
    let _e217 = (_e215.xyz + ((vec3(1f) - _e210.xyz) * ((0.5f * _e206) * _e208)));
    c[0u] = _e217.x;
    c[1u] = _e217.y;
    c[2u] = _e217.z;
    let _e224 = c;
    return _e224;
}

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    uniforms.progress = clamp(progress, 0.0, 1.0);
    uniforms.ratio = frame.size.x / max(frame.size.y, 1.0);
    uniforms.rows = params.rows;
    uniforms.passes = i32(round(params.passes));
    uniforms.glow = params.glow;
    var gl_uv = vec2<f32>(uv.x, 1.0 - uv.y);
    let out = gl_transition(&gl_uv);
    return held(vec4<f32>(from_display(out.rgb), clamp(out.a, 0.0, 1.0)));
}
