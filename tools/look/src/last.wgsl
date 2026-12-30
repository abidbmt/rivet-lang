// From light to a picture: glow, the camera's curve, and the game's own corrections.

struct Grade {
  size: vec4f,   // of the picture | light
  glow: vec4f,   // how strong
  rays: vec4f,   // the sun's place, in heights of the picture | how strong its rays are | how wide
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
    c += G.glow.x * (1.327 * textureSampleLevel(glow, held_, uv, 0.0).rgb + 1.073 * textureSampleLevel(glow, held_, uv, 1.0).rgb
      + 0.160 * textureSampleLevel(glow, held_, uv, 2.0).rgb);
  }
  if (G.rays.z > 0.0) {
    let way = (p.xy / G.size.y - G.rays.xy) / G.rays.w;
    c += vec3f(0.7, 0.8, 1.0) * G.rays.z * exp(-0.5 * dot(way, way));
  }
  // From light to how a color is written, in one step: read off 17 greys in six exposures, right to a third of a 255th.
  c = clamp(c * (4.1052 * c + 3.3922) / (c * (3.9506 * c + 3.5865) + 1.0), vec3f(0.0), vec3f(1.0));
  let grey = dot(c, vec3f(0.341, 0.550, 0.111));
  c = mix(vec3f(grey), c, 1.0 + G.adds.z);
  c = (c - 0.5) * (1.0 + G.adds.y) + 0.5 + G.adds.x;
  c = max(c, vec3f(0.0)) * G.tint.rgb;
  return vec4f(clamp(c, vec3f(0.0), vec3f(1.0)), 1.0);
}
