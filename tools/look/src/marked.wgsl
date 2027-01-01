// What a `Highlight` lights up, laid over a picture: its color on each dot of it, and a line around. `light_up` in `draw.rs`
// says how wide and how strong, and does the same on the processor.
struct How {
    fill: vec4f, // the color, and how clear it is
    line: vec4f,
    more: vec4f, // how many dots wide the line is
}
@group(0) @binding(0) var<uniform> how: How;
@group(0) @binding(1) var which: texture_2d<u32>; // what each dot shows, 1 more than its number
@group(0) @binding(2) var<storage, read> ones: array<u32>; // a bit for each number that is lit up

@vertex
fn vs(@builtin(vertex_index) n: u32) -> @builtin(position) vec4f {
    return vec4f(f32(n & 1u) * 4.0 - 1.0, f32(n >> 1u) * 4.0 - 1.0, 0.0, 1.0);
}

fn on(at: vec2i) -> bool {
    if any(at < vec2i(0)) || any(at >= vec2i(textureDimensions(which))) {
        return false;
    }
    let n = textureLoad(which, at, 0).x;
    return n > 0u && (n - 1u) / 32u < arrayLength(&ones) && ((ones[(n - 1u) / 32u] >> ((n - 1u) % 32u)) & 1u) == 1u;
}

@fragment
fn fs(@builtin(position) dot: vec4f) -> @location(0) vec4f {
    let at = vec2i(dot.xy);
    if on(at) {
        return vec4f(how.fill.rgb, 1.0 - how.fill.a);
    }
    let reach = how.more.x;
    let far = i32(ceil(reach)) + 1;
    var near = 1e6;
    for (var y = -far; y <= far; y++) {
        for (var x = -far; x <= far; x++) {
            if on(at + vec2i(x, y)) {
                near = min(near, length(vec2f(f32(x), f32(y))));
            }
        }
    }
    return vec4f(how.line.rgb, (1.0 - how.line.a) * clamp(reach + 0.5 - near, 0.0, 1.0));
}
