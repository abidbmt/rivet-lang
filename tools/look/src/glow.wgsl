// The glow round what is too bright: what goes over the threshold, softened in three widths, each on a smaller picture.

struct Pass {
  step: vec4f, // one dot aside or down in the picture read, how wide the glow is in its dots | 1 where it only grows smaller
  over: vec4f, // from what light on a thing glows, how much light the camera takes in
};
@group(0) @binding(0) var from_: texture_2d<f32>;
@group(0) @binding(1) var held_: sampler;
@group(0) @binding(2) var<uniform> P: Pass;

struct S { @builtin(position) at: vec4f, @location(0) uv: vec2f };
@vertex fn vs_all(@builtin(vertex_index) i: u32) -> S {
  let p = vec2f(f32(i & 1u) * 2.0, f32(i >> 1u) * 2.0);
  return S(vec4f(p * vec2f(2.0, -2.0) + vec2f(-1.0, 1.0), 0.0, 1.0), p);
}

// What glows: at most 4 of light counts, so a lamp and the sun glow alike.
fn glows(uv: vec2f) -> vec3f {
  let c = textureSampleLevel(from_, held_, uv, 0.0).rgb;
  let light = c * c * P.over.y;
  let most = max(max(light.r, light.g), max(light.b, 1e-4));
  return light / most * max(min(most, 4.0) - P.over.x, 0.0);
}
@fragment fn fs_bright(s: S) -> @location(0) vec4f {
  var sum = vec3f(0.0);
  for (var x = 0; x < 4; x++) { for (var y = 0; y < 4; y++) {
    sum += glows(s.uv + ((vec2f(f32(x), f32(y)) + 0.5) / 4.0 - 0.5) * vec2f(abs(dpdx(s.uv.x)), abs(dpdy(s.uv.y))));
  } }
  return vec4f(sum / 16.0, 1.0);
}

@fragment fn fs_soft(s: S) -> @location(0) vec4f {
  if (P.step.w > 0.0) { return textureSampleLevel(from_, held_, s.uv, 0.0); }
  var sum = vec3f(0.0);
  var all = 0.0;
  for (var i = -8; i <= 8; i++) {
    let k = exp(-0.5 * f32(i * i) / (P.step.z * P.step.z));
    sum += k * textureSampleLevel(from_, held_, s.uv + f32(i) * P.step.xy, 0.0).rgb;
    all += k;
  }
  return vec4f(sum / all, 1.0);
}
