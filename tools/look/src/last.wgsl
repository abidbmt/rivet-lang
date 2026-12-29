// From light to a picture: glow, the camera's curve, and the game's own corrections.

struct Grade {
  size: vec4f,   // of the picture | light, curve
  glow: vec4f,   // strength, size, threshold | how many corrections
  each: array<array<vec4f, 2>, 8>, // brightness, contrast, saturation | tint
};
@group(0) @binding(0) var made: texture_2d<f32>;
@group(0) @binding(1) var<uniform> G: Grade;

@vertex fn vs_all(@builtin(vertex_index) i: u32) -> @builtin(position) vec4f {
  return vec4f(f32(i & 1u) * 4.0 - 1.0, f32(i >> 1u) * 4.0 - 1.0, 0.0, 1.0);
}
fn at(p: vec2f) -> vec3f { return textureLoad(made, clamp(vec2i(p), vec2i(0), vec2i(G.size.xy) - 1), 0).rgb; }

@fragment fn fs_last(@builtin(position) p: vec4f) -> @location(0) vec4f {
  var c = at(p.xy);
  if (G.glow.x > 0.0) {
    var glow = vec3f(0.0);
    var sum = 0.0;
    for (var i = 1; i < 40; i++) {
      let a = f32(i) * 2.39996;
      let r = sqrt(f32(i)) * G.glow.y / 720.0 * G.size.y * 0.3;
      let k = exp(-f32(i) / 18.0);
      glow += k * max(at(p.xy + vec2f(cos(a), sin(a)) * r) - G.glow.z, vec3f(0.0));
      sum += k;
    }
    c += glow / sum * G.glow.x;
  }
  c *= G.size.z;
  // Narkowicz's public fit of a film curve, as much of it as was fitted.
  let film = c * (2.51 * c + 0.03) / (c * (2.43 * c + 0.59) + 0.14);
  c = mix(min(c, vec3f(1.0)), film, G.size.w);
  c = clamp(c, vec3f(0.0), vec3f(1.0));
  c = select(1.055 * pow(c, vec3f(1.0 / 2.4)) - 0.055, c * 12.92, c < vec3f(0.0031308));
  for (var i = 0; i < i32(G.glow.w); i++) {
    let q = G.each[i][0];
    let grey = dot(c, vec3f(0.299, 0.587, 0.114));
    c = mix(vec3f(grey), c, 1.0 + q.z);
    c = (c - 0.5) * (1.0 + q.y) + 0.5 + q.x;
    c = max(c, vec3f(0.0)) * G.each[i][1].rgb;
  }
  return vec4f(clamp(c, vec3f(0.0), vec3f(1.0)), 1.0);
}
