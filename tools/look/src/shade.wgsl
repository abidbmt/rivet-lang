// The sun's shadows as Roblox draws them. Each dot keeps e to the height of what stands nearest to the sun, and the square
// of it, softened over the dots around. A place then guesses from the two how much of what lies over it stands before the
// sun. Where nothing throws a shadow it keeps 0: so a thin thing close before a wall that throws none loses its own.
// The guess alone leaves bright lines where something high and something low both stand over a place, such as a cable high over
// the shadow of a shed. So two more numbers are kept, e to less the height and its square. In them what is high weighs next to
// nothing, and the darker of the two guesses holds. Read off the evening's ground beside the truck: 0.848 to 0.804 % off.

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
  var under = vec2f(0.0);
  for (var i = 0; i < 4; i++) {
    let far = textureLoad(deep_, vec2i(at.xy) * 2 + vec2i(i & 1, i >> 1u), 0);
    let high = select(exp(min(P.step.w * (level - far), HIGHEST)), 0.0, far >= 1.0);
    sum += vec2f(high, high * high);
    let less = -exp(-clamp(select(P.step.w * (level - far), -40.0, far >= 1.0), -40.0, 40.0));
    under += vec2f(less, less * less);
  }
  return vec4f(sum / 4.0, under / 4.0);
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
  var sum = vec4f(0.0);
  var all = 0.0;
  for (var i = -wide; i <= wide; i++) {
    let k = exp(-0.5 * f32(i * i) / (P.step.z * P.step.z));
    let there = clamp(on + i * vec2i(P.step.xy), vec2i(0), vec2i(i32(P.step.w) - 1));
    let one = textureLoad(from_, there, 0);
    sum += k * one;
    all += k;
  }
  return sum / all;
}

// What stands close before or beside a place takes light of the sky from it: a soft dark line where two things touch, and a faint
// rim around each on what is behind it. Read off two views of the racer in Studio: where nothing but the sky lights a plain wall,
// Roblox's own darkness can be taken out of its picture dot by dot. Right in the six other games too. From each dot it looks
// around in the picture, as far as a 38th of its height, however far away the place lies, and counts what stands steeply over
// the place: all of it up to FULL studs away, and hardly any from HARDLY on. Beyond 340 studs there is none: read off the racer
// from above. How deep things lie is all it knows, so leaves and grass darken and are darkened like all else.
// `step` here: how many dots the picture is wide and high | how high it sees to one side, a stud before the eye.
const WAYS = 10;
const STEPS = 6;
const AROUND = 0.052; // of half the picture's height
const STEEP = 0.389;
const FULL = 1.5;
const HARDLY = vec2f(4.8, 0.05); // from so many studs on | so much
const DARKENS = 1.77;

// Where that lies which the eye sees in a dot: aside, up and ahead.
fn seen_in(i: vec2i) -> vec3f {
  let j = clamp(i, vec2i(0), vec2i(P.step.xy) - 1);
  let ahead = 0.1 / (textureLoad(deep_, j, 0) + 1e-6);
  let to = ((vec2f(j) + 0.5) - 0.5 * P.step.xy) * vec2f(2.0, -2.0) / P.step.y;
  return vec3f(to * P.step.z * ahead, ahead);
}
@fragment fn fs_touched(@builtin(position) at: vec4f) -> @location(0) vec4f {
  let on = vec2i(at.xy);
  let here = seen_in(on);
  let near = 1.0 - smoothstep(180.0, 340.0, length(here));
  if (near <= 0.0) { return vec4f(1.0); }
  let right = seen_in(on + vec2i(1, 0)) - here; let left = here - seen_in(on - vec2i(1, 0));
  let down = seen_in(on + vec2i(0, 1)) - here; let up = here - seen_in(on - vec2i(0, 1));
  var n = normalize(cross(select(left, right, abs(right.z) < abs(left.z)), select(up, down, abs(down.z) < abs(up.z))));
  if (dot(n, here) > 0.0) { n = -n; }
  let deep = 0.0015 * dot(here, here) / max(abs(dot(here, n)), 0.001);
  var hidden = 0.0;
  for (var i = 0; i < WAYS; i++) {
    // Each of two by two dots looks other ways, as the fine pattern in Roblox's own shows.
    let a = (f32(i) + 0.5 + 0.25 * f32((on.x & 1) + 2 * (on.y & 1))) / f32(WAYS) * 6.2831853;
    let way = vec2f(cos(a), sin(a)) * P.step.y * 0.5;
    for (var k = 0; k < STEPS; k++) {
      let to = on + vec2i(round(way * (pow((f32(k) + fract(f32(i) * 0.618)) / f32(STEPS), 0.7) * AROUND + 0.0014)));
      if (any(to != clamp(to, vec2i(0), vec2i(P.step.xy) - 1))) { break; }
      let gone = seen_in(to) - here;
      let far = length(gone);
      let steep = dot(gone, n) / max(far, 1e-5) - STEEP;
      if (steep > 0.0 && dot(gone, n) > deep) {
        hidden += pow(steep, 0.45) * mix(HARDLY.y, 1.0, clamp((HARDLY.x - far) / (HARDLY.x - FULL), 0.0, 1.0));
      }
    }
  }
  return vec4f(1.0 - near * min(DARKENS * hidden / f32(WAYS * STEPS), 0.9));
}
// That darkness smoothed over the dots around, also over the edges of things: kept apart by how deep they lie, grass and hedges
// were speckled. `step`: the dot beside this one | how wide, in dots.
@fragment fn fs_even(@builtin(position) at: vec4f) -> @location(0) vec4f {
  let on = vec2i(at.xy);
  let last = vec2i(textureDimensions(from_)) - 1;
  let wide = i32(ceil(P.step.z * 2.4));
  var sum = vec2f(0.0);
  for (var i = -wide; i <= wide; i++) {
    let one = textureLoad(from_, clamp(on + i * vec2i(P.step.xy), vec2i(0), last), 0).r;
    sum += vec2f(one, 1.0) * exp(-0.5 * f32(i * i) / (P.step.z * P.step.z));
  }
  return vec4f(sum.x / sum.y);
}
