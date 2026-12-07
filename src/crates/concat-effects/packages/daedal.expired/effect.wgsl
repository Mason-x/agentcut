// The table, carried past its ends, and nothing else; the host mixes it
// by intensity.
fn effect(uv: vec2<f32>) -> vec4<f32> {
    let c = sample(uv);
    return vec4<f32>(look(c.rgb), c.a);
}
