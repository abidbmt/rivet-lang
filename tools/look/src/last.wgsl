// From light to a picture: glow, the camera's curve, and the game's own corrections.

struct Grade {
  size: vec4f,   // of the picture | light | how high it is, from its middle, one ahead of the eye
  glow: vec4f,   // how strong
  rays: vec4f,   // the sun, to the right and up as the eye sees it | how strong its rays are | how much of the way to it they gather
  adds: vec4f,   // brightness, contrast, saturation: each the sum over all of the game's corrections
  tint: vec4f,   // theirs multiplied
};
@group(0) @binding(0) var made: texture_2d<f32>;
@group(0) @binding(1) var<uniform> G: Grade;
@group(0) @binding(2) var glow: texture_2d<f32>; // narrow, wider, widest
@group(0) @binding(3) var held_: sampler;

@vertex fn vs_all(@builtin(vertex_index) i: u32) -> @builtin(position) vec4f {
  return vec4f(f32(i & 1u) * 4.0 - 1.0, f32(i >> 1u) * 4.0 - 1.0, 0.0, 1.0);
}
// The picture keeps the root of the light.
fn at(p: vec2f) -> vec3f {
  let c = textureLoad(made, clamp(vec2i(p), vec2i(0), vec2i(G.size.xy) - 1), 0).rgb;
  return c * c;
}

@fragment fn fs_last(@builtin(position) p: vec4f) -> @location(0) vec4f {
  var c = at(p.xy);
  c *= G.size.z;
  if (G.glow.x > 0.0) {
    // Read off the glow round white squares of three sizes, and round cards of 17 brightnesses.
    let uv = p.xy / G.size.xy;
    // What is too bright glows on itself as well: read off the crypt's gold lamp on tiles and chest, and right for cards 6, 13 and 15,
    // which it wasn't read off.
    let most = max(max(c.r, c.g), max(c.b, 1e-4));
    c += G.glow.x * (2.0 * c / most * max(min(most, 4.0) - G.glow.z, 0.0)
      + 1.327 * textureSampleLevel(glow, held_, uv, 0.0).rgb + 1.073 * textureSampleLevel(glow, held_, uv, 1.0).rgb
      + 0.160 * textureSampleLevel(glow, held_, uv, 2.0).rgb);
  }
  if (G.rays.z > 0.0) {
    let to = normalize(vec3f((p.xy - 0.5 * G.size.xy) * vec2f(1.0, -1.0) / (0.5 * G.size.y) * G.size.w, 1.0));
    let sun = vec3f(G.rays.xy, sqrt(max(1.0 - dot(G.rays.xy, G.rays.xy), 0.0)));
    // Each place gathers the light round the sun along its way there, the more of that way the wider the rays spread, and the
    // near part of it counts more. What the way crosses outside the picture counts as the picture's edge does.
    let edge = vec2f(G.size.x / G.size.y, 1.0) * G.size.w;
    var sum = 0.0;
    var all = 0.0;
    for (var i = 0; i < 8; i++) {
      let t = (f32(i) + 0.5) / 8.0;
      let there = clamp(mix(to.xy / to.z, sun.xy / sun.z, t * G.rays.w), -edge, edge);
      let k = exp(-3.16 * t);
      sum += k * exp(-degrees(acos(clamp(dot(normalize(vec3f(there, 1.0)), sun), -1.0, 1.0))) / 9.7);
      all += k;
    }
    c += vec3f(1.0, 1.13, 1.70) * G.rays.z * sum / all;
  }
  // From light to how a color is written, in one step: read off 17 greys in six exposures and 109 colors of
  // Roblox's own sky, which are all but two right to half a step of 255, as fine as a picture can say.
  c = clamp(c * (3.11 * c + 3.422) / (c * (3.05 * c + 3.381) + 1.0), vec3f(0.0), vec3f(1.0));
  let grey = dot(c, vec3f(0.341, 0.550, 0.111));
  c = mix(vec3f(grey), c, 1.0 + G.adds.z);
  c = (c - 0.5) * (1.0 + G.adds.y) + 0.5 + G.adds.x;
  c = max(c, vec3f(0.0)) * G.tint.rgb;
  return vec4f(clamp(c, vec3f(0.0), vec3f(1.0)), 1.0);
}
