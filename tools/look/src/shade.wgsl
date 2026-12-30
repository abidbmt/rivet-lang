// The sun's shadows as Roblox draws them. Each dot keeps e to the height of what stands nearest to the sun, and the square
// of it, softened over the dots around. A place then guesses from the two how much of what lies over it stands before the
// sun. Where nothing throws a shadow it keeps 0: so a thin thing close before a wall that throws none loses its own.
// The guess alone leaves bright lines where something high and something low both stand over a place. So a third number says
// how high the lowest of the dots around is: what lies below that has all of its sun covered.

// What stands higher counts as this high, 65 studs in the near pictures. Without it light leaks in a thin line where the
// shadow of something high goes over into that of something lower. Of 3 to 8, this comes nearest to the racer in Studio.
const HIGHEST = 6.0;
const SOFT = 1024.0; // how many dots wide the softened picture is, in `scene.wgsl` too

struct Pass {
  // the dot beside this one, in dots | how wide it is softened, in dots | how many dots the picture is wide. At first: how
  // deep the eye's level lies, for each step right, upward and in the middle | e to how much from one end to the other. For a lamp: how much it sees, to one side of 1 before it | how many dots
  // wide | how near and how far it sees, in studs
  step: vec4f,
};
@group(0) @binding(0) var deep_: texture_depth_2d;
@group(0) @binding(1) var from_: texture_2d<f32>;
@group(0) @binding(2) var<uniform> P: Pass;

@vertex fn vs_all(@builtin(vertex_index) i: u32) -> @builtin(position) vec4f {
  return vec4f(f32(i & 1u) * 4.0 - 1.0, 1.0 - f32(i >> 1u) * 4.0, 0.0, 1.0);
}

// Two by two dots of what the sun sees become one.
@fragment fn fs_two(@builtin(position) at: vec4f) -> @location(0) vec4f {
  let step = at.xy / SOFT * vec2f(2.0, -2.0) + vec2f(-1.0, 1.0);
  let level = dot(P.step.xy, step) + P.step.z;
  var sum = vec2f(0.0);
  var low = 1e30;
  for (var i = 0; i < 4; i++) {
    let far = textureLoad(deep_, vec2i(at.xy) * 2 + vec2i(i & 1, i >> 1u), 0);
    let high = select(exp(min(P.step.w * (level - far), HIGHEST)), 0.0, far >= 1.0);
    sum += vec2f(high, high * high);
    low = min(low, high);
  }
  return vec4f(sum / 4.0, low, 0.0);
}

// The same for a lamp: how far what it sees is, and the square of it, in parts of its range.
@fragment fn fs_lamp(@builtin(position) at: vec4f) -> @location(0) vec4f {
  let near = P.step.z / P.step.w;
  var sum = vec2f(0.0);
  for (var i = 0; i < 4; i++) {
    let on = vec2i(at.xy) * 2 + vec2i(i & 1, i >> 1u);
    let way = ((vec2f(on) + 0.5) / P.step.y - 1.0) * P.step.x;
    let far = near / (1.0 - textureLoad(deep_, on, 0) * (1.0 - near)) * length(vec3f(way, 1.0));
    sum += vec2f(far, far * far);
  }
  return vec4f(sum / 4.0, 0.0, 0.0);
}

@fragment fn fs_soft(@builtin(position) at: vec4f) -> @location(0) vec4f {
  let on = vec2i(at.xy);
  let wide = i32(ceil(P.step.z * 2.6));
  var sum = vec2f(0.0);
  var low = 1e30;
  var all = 0.0;
  for (var i = -wide; i <= wide; i++) {
    let k = exp(-0.5 * f32(i * i) / (P.step.z * P.step.z));
    let there = clamp(on + i * vec2i(P.step.xy), vec2i(0), vec2i(i32(P.step.w) - 1));
    let one = textureLoad(from_, there, 0).rgb;
    sum += k * one.rg;
    low = min(low, one.b);
    all += k;
  }
  return vec4f(sum / all, low, 0.0);
}
