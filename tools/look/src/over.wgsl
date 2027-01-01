// What lies over a picture in the window: the picture itself first, then signs and the player's screen.
struct Over {
    rect: vec4f, // left, top, right and bottom, of 1
    more: vec4f, // how near it is, as the picture's depth has it, and below 0 over everything; whether it is a whole picture
}
@group(0) @binding(0) var<uniform> over: Over;
@group(0) @binding(1) var shown: texture_2d<f32>;
@group(0) @binding(2) var smooth_: sampler;
@group(0) @binding(3) var near: texture_depth_multisampled_2d;

struct Dot {
    @builtin(position) at: vec4f,
    @location(0) uv: vec2f,
}

@vertex
fn vs(@builtin(vertex_index) n: u32) -> Dot {
    let uv = vec2f(f32(n & 1u), f32(n >> 1u));
    let at = mix(over.rect.xy, over.rect.zw, uv);
    return Dot(vec4f(at.x * 2.0 - 1.0, 1.0 - at.y * 2.0, 0.0, 1.0), uv);
}

@fragment
fn fs(dot: Dot) -> @location(0) vec4f {
    if over.more.x >= 0.0 {
        // 1 is at the eye: what is nearer than the sign hides it.
        let size = vec2f(textureDimensions(near));
        let at = vec2u(dot.at.xy / over.more.zw * size);
        if textureLoad(near, at, 0) > over.more.x {
            discard;
        }
    }
    let color = textureSampleLevel(shown, smooth_, dot.uv, 0.0);
    return select(color, vec4f(color.rgb, 1.0), over.more.y > 0.5);
}
