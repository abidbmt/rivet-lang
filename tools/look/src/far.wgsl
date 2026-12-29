// How deep each point of a picture is, for what is laid over it later.
@group(0) @binding(0) var near: texture_depth_multisampled_2d;

@vertex fn vs_all(@builtin(vertex_index) i: u32) -> @builtin(position) vec4f {
  return vec4f(f32(i & 1u) * 4.0 - 1.0, f32(i >> 1u) * 4.0 - 1.0, 0.0, 1.0);
}
@fragment fn fs_far(@builtin(position) p: vec4f) -> @location(0) f32 {
  return textureLoad(near, vec2i(p.xy), 0);
}
