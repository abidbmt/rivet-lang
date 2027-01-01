// How the world is lit and drawn. What Roblox writes nothing about, how strong its light is and how its air thickens,
// stands in `tune` and was fitted to pictures from Studio: `tune.rs`.

struct World {
  view: mat4x4f, back: mat4x4f, suns: array<mat4x4f, 3>, levels: array<vec4f, 3>,
  eye: vec4f,      // w: how many lamps
  way: vec4f,      // to the sun
  sun: vec4f,
  inside: vec4f,   // Ambient
  outside: vec4f,  // OutdoorAmbient
  air: vec4f,      // Atmosphere: its color, density
  decay: vec4f,    // its other color, haze
  more: vec4f,     // its offset, glare | how much of the sky things take, matt and mirrored
  fog: vec4f,
  reach: vec4f,    // where the fog begins and ends | has a sky | the softness of shadows
  tune: array<vec4f, 6>,
  around: array<vec4f, 9>, // the light that the sky throws on a side that looks some way
  size: vec4f,     // of the picture, in dots | how many a row of `first` holds
};
struct Lamp { at: vec4f, way: vec4f, color: vec4f, more: vec4f }; // range | cosine of the edge | brightness | first shadow or -1
struct One { x: vec4f, y: vec4f, z: vec4f, p: vec4f, color: vec4f, mat: vec4f, begins: vec4f }; // axes and size | kind, layer, studs, rough

@group(0) @binding(0) var<uniform> W: World;
@group(0) @binding(1) var<storage, read> lamps: array<Lamp>;
@group(0) @binding(2) var<storage, read> ones: array<One>;
@group(0) @binding(3) var<storage, read> views: array<mat4x4f>;
@group(0) @binding(4) var smooth_: sampler;
@group(0) @binding(5) var colors: texture_2d_array<f32>;
@group(0) @binding(6) var bumps: texture_2d_array<f32>;
@group(0) @binding(7) var roughs: texture_2d_array<f32>;
@group(0) @binding(8) var worn: texture_2d_array<f32>;
@group(0) @binding(9) var sky: texture_cube<f32>;
@group(0) @binding(10) var felt: texture_2d_array<f32>; // of what is worn: bumps, how rough, how much of a metal
@group(0) @binding(11) var<storage, read> thrown: array<vec2f>; // `mirror.rs`
@group(0) @binding(12) var worn_large: texture_2d_array<f32>;
@group(0) @binding(13) var felt_large: texture_2d_array<f32>;
@group(0) @binding(14) var worn_huge: texture_2d_array<f32>;
@group(0) @binding(15) var<storage, read> field: array<f32>; // 32 x 32 dice, which the bands of a material follow

const SOFT = 1024.0;
@group(1) @binding(0) var sun_dark: texture_2d_array<f32>;
@group(1) @binding(1) var lamp_dark: texture_2d_array<f32>;
@group(1) @binding(2) var aired: texture_cube<f32>; // the sky with its haze, more and more washed out (`skies.rs`)
@group(1) @binding(3) var held_: sampler;
@group(1) @binding(4) var<storage, read> first: array<f32>; // how far off what one sees is

struct V { @location(0) p: vec3f, @location(1) n: vec3f, @location(2) uv: vec2f, @location(3) c: vec4f };
// Taken where a thing covers the picture's point, so that no color runs out over its edge.
struct F {
  @builtin(position) at: vec4f, @location(0) @interpolate(perspective, centroid) w: vec3f, @location(1) @interpolate(perspective, centroid) n: vec3f, @location(2) @interpolate(perspective, centroid) uv: vec2f, @location(3) @interpolate(perspective, centroid) c: vec4f,
  @location(4) @interpolate(perspective, centroid) own: vec3f, @location(5) @interpolate(flat) i: u32, @location(6) @interpolate(perspective, centroid) on: vec3f,
  @location(7) @interpolate(perspective, centroid) shine: f32, // of the sun, at the corners of what is far away (`corner_shine`), or -1
};

// The light of a color as it is written, for one that comes in as its square.
fn exact(squared: vec3f) -> vec3f {
  let c = sqrt(squared);
  return select(pow((c + 0.055) / 1.055, vec3f(2.4)), c / 12.92, c <= vec3f(0.04045));
}

fn place(p: vec3f, q: One) -> vec3f {
  let l = p * vec3f(q.x.w, q.y.w, q.z.w);
  return q.x.xyz * l.x + q.y.xyz * l.y + q.z.xyz * l.z + q.p.xyz;
}
// The light of what a thing is colored, at one place on it.
fn hue(f: F) -> vec3f { return f.c.rgb * f.c.rgb; }

@vertex fn vs(v: V, @builtin(instance_index) i: u32) -> F {
  let q = ones[i];
  var o: F;
  o.w = place(v.p, q);
  o.at = W.view * vec4f(o.w, 1.0);
  // What is pressed flat faces another way: the crypt's vaults are made 46 studs deep and stand 19 deep.
  let n = normalize(v.n / max(vec3f(q.x.w, q.y.w, q.z.w), vec3f(1e-6)));
  o.on = n;
  o.n = q.x.xyz * n.x + q.y.xyz * n.y + q.z.xyz * n.z;
  o.uv = v.uv;
  // Where a picture lies over it, a corner's color counts for nothing: read off oaks, bushes and grass, whose corners are darker
  // inside. The part's own color is turned into light the exact way there, and by its square on a material.
  let pictured = q.mat.x == 2.0 || q.mat.x == 6.0 || q.mat.x == 7.0;
  // Between two corners the color is mixed as it is written, and only then turned into light (`hue`): read off the joints of the
  // farm's walls and of the crypt's, dark corners between light ones, which were a tenth too bright when light was mixed.
  o.c = vec4f(sqrt(select(v.c.rgb * q.color.rgb, exact(q.color.rgb), pictured)), v.c.a * q.color.a);
  o.own = v.p * vec3f(q.x.w, q.y.w, q.z.w);
  o.i = i;
  o.shine = -1.0;
  // What flies tells here how large it is.
  if (q.mat.x == 5.0) { o.shine = length(v.n) * q.begins.x; }
  if (q.mat.x != 5.0 && dulled(q, o.w)) { o.shine = corner_shine(q, normalize(o.n), normalize(W.eye.xyz - o.w)); }
  return o;
}

// Large pictures lie apart, and are told by their number (`stack.rs`).
const LARGES = 10000;
const HUGES = 20000;
const TWICE = 100000;
// Where that is on a picture that lies below itself, since it is wider than high.
fn shaped(uv: vec2f, number: i32) -> vec2f { return uv * vec2f(1.0, exp2(-f32(number / TWICE))); }
fn worn_at(uv: vec2f, number: i32, bias: f32) -> vec4f {
  let layer = number % TWICE;
  if (layer >= HUGES) { return textureSampleBias(worn_huge, smooth_, uv, layer - HUGES, bias); }
  if (layer >= LARGES) { return textureSampleBias(worn_large, smooth_, uv, layer - LARGES, bias); }
  return textureSampleBias(worn, smooth_, uv, layer, bias);
}

// The same with one step for both sides of a dot.
fn coarse_at(uv: vec2f, number: i32, step: f32) -> vec4f {
  let layer = number % TWICE;
  let x = vec2f(step, 0.0); let y = vec2f(0.0, step);
  if (layer >= HUGES) { return textureSampleGrad(worn_huge, smooth_, uv, layer - HUGES, x, y); }
  if (layer >= LARGES) { return textureSampleGrad(worn_large, smooth_, uv, layer - LARGES, x, y); }
  return textureSampleGrad(worn, smooth_, uv, layer, x, y);
}
// How long a dot's longer side is on a picture.
fn longer(x: vec2f, y: vec2f) -> f32 {
  let a = dot(x, x); let c = dot(y, y); let b = dot(x, y);
  return sqrt(0.5 * (a + c + sqrt((a - c) * (a - c) + 4.0 * b * b)));
}

// Shadows: only where something is, and leaves where their picture shows any.
@group(1) @binding(0) var<uniform> only: mat4x4f;
struct D { @builtin(position) at: vec4f, @location(0) uv: vec2f, @location(1) @interpolate(flat) layer: i32, @location(2) @interpolate(flat) least: f32 };
@vertex fn vs_dark(@location(0) p: vec3f, @builtin(instance_index) i: u32) -> @builtin(position) vec4f {
  return only * vec4f(place(p, ones[i]), 1.0);
}
@vertex fn vs_leaf(@location(0) p: vec3f, @location(2) uv: vec2f, @builtin(instance_index) i: u32) -> D {
  let q = ones[i];
  // The near picture is for `fs_leaf`. In the farther ones a plain limit is nearer to Roblox: read off the farm's far hedges and the
  // road's far tufts. What the eye sees (`touched`) isn't wide at all, and there only what is whole hides the sky: read
  // off card 52 and the farm's grass.
  let wide = 1.0 / length(vec3f(only[0].x, only[1].x, only[2].x));
  let least = select(select(0.0, 0.2, wide > 50.0), 0.97, wide < 3.0);
  return D(only * vec4f(place(p, q), 1.0), shaped(uv, i32(q.mat.y)), i32(q.mat.y), least);
}
// The sun's shadow of a leaf is coarse: a block of 4 x 4 dots takes the leaf at its middle, in the size that fits the block, and
// it holds back as much of the sun as the leaf is solid there, and nearly twice that. Here a die for each dot does that, which the
// softening makes even. Read off the shadow of grass on the evening's walls, where single stalks throw a half shadow, thick
// and pale, and the farm's hedges, whose leaves behind each other hide no more than the most solid of them: so all
// of them share one die. A plain limit fits none of the two, or makes the far tufts solid.
const BLOCK = 4.0;
const HOLDS = 0.55;
@fragment fn fs_leaf(d: D) {
  let x = dpdx(d.uv); let y = dpdy(d.uv);
  if (d.least > 0.0) {
    if (worn_at(d.uv, d.layer, 0.0).a < d.least) { discard; }
    return;
  }
  let to = (floor(d.at.xy / BLOCK) + 0.5) * BLOCK - d.at.xy;
  let die = fract(52.9829189 * fract(dot(floor(d.at.xy), vec2f(0.06711056, 0.00583715))));
  if (coarse_at(d.uv + x * to.x + y * to.y, d.layer, longer(x, y) * BLOCK).a < HOLDS * die) { discard; }
}
// Only how near the ground is, a little farther off than it lies, and only where it covers a dot wholly: what it hides of
// itself then is never colored, and what one sees stays the same.
@vertex fn vs_near(@location(0) p: vec3f) -> @builtin(position) vec4f { return W.view * vec4f(p, 1.0); }
@vertex fn vs_hides(@location(0) p: vec3f, @builtin(instance_index) i: u32) -> @builtin(position) vec4f {
  return W.view * vec4f(place(p, ones[i]), 1.0);
}
struct Near { @location(0) c: vec4f, @builtin(sample_mask) whole: u32 }
@fragment fn fs_near(@builtin(sample_mask) has: u32) -> Near { return Near(vec4f(0.0), select(0u, 15u, (has & 15u) == 15u)); }
@vertex fn vs_soil(@location(0) p: vec3f) -> @builtin(position) vec4f { return only * vec4f(p, 1.0); }

// How a light shines on a thing, beside what a matt thing gives back. How wide the shine is goes by the square of how rough it
// is. How strong: read off black cards and balls in the sun, right to 1.3 % for a smooth one. Rough things shine more than
// that: off three games' grounds and walls, and cards of our own materials.
// Leaves and grass shine as much more as one looks along them, and as the sun stands low over them: read off 26,000 spots of the
// farm's grass, from every side, and right for its hedges and the road's bushes and slopes too.
// Roblox's own concrete is a little rougher than its picture says (0.04), and mirrors a little more of its sky (0.01). Read off the depot's
// floor and the racer's track in Studio, right for the app's too, and nobody knows why.
var<private> banded_: bool = false;
var<private> by_sun: bool = false;
var<private> ground_: bool = false;
fn sparkle(n: vec3f, v: vec3f, l: vec3f, rough: f32, f0: vec3f) -> vec3f {
  let h = normalize(v + l);
  let r = abs(rough);
  var a = max(r * r, 0.02);
  // Under a lamp what wears pictures shines wider than its picture says, our materials and what a thing wears alike: read off the
  // crypt's tiles and flags (rough 0.38), its walls (0.59) and its knights and shields in three views. What is plain doesn't,
  // nor do Roblox's own slate and metal.
  if (!by_sun && rough > 0.0) { a = sqrt(a * a + 0.02); }
  let nh = max(dot(n, h), 0.0);
  let d = nh * nh * (a * a - 1.0) + 1.0;
  // Where a lamp hangs at the eye the two are one, and a hair more than 1 when they are rounded.
  let away = clamp(1.0 - dot(h, v), 0.0, 1.0);
  let f = f0 + (1.0 - f0) * pow(away, 5.0);
  // The sun on a material of our own, on a thing or on the ground, and on leaves: one rule for all of them, read off half a million dots of card
  // 51, where grass, mud, track, stone and wood lie as in Roblox. Its shine is wider than the picture says (the 0.108). Read off
  // the card alone it was right for the road's yard to a tenth. Then it was fitted to both and to the farm's walls, and it held on
  // the evening and on four views of the road that no number comes from. How it grows toward the sun (0.3) is off the farm's ground.
  if ((of_ours || leafy) && by_sun && !banded_) {
    let wide = min(r * r * r * r + 0.108, 1.0);
    let e = nh * nh * (wide - 1.0) + 1.0;
    let leans = 0.5 * (max(dot(n, l), 0.0) + max(dot(n, v), 0.0)) + 0.01;
    return f * (0.337 + 0.277 * pow(r, 5.48)) * wide / (e * e) * pow(leans, -0.569) * (1.0 + 0.3 * away);
  }
  // Matter that is plain, below 0, begins to shine more sooner than what has a picture of how rough it is: cards 108 and 109, and
  // the mud of card 51. Under a lamp all things do: the crypt's bones, knights, slate and banners wanted a fifth more shine.
  var more = max(pow(r, 8.0), select(0.0, min(1.28 * pow(r, 6.0), 1.0), rough < 0.0 || !by_sun));
  if (banded_) { more = pow(r, 6.0); }
  let strong = mix(0.95 + 3.5 * away * away, select(2.4 + 1.6 * away, 3.1 / (max(dot(n, l), 0.0) + max(dot(n, v), 0.0) + 0.02), leafy), more);
  return f * a * a / (3.1416 * d * d) * strong;
}

// Far away Roblox works out the sun's shine only at the corners of a shape, and lays it evenly between them. Read off 890 corners of
// the F-16's islands, right to 0.8 of 100, and it held on the plates of card 103, right to 0.1, with a hundredth less. Both are
// smooth plastic, which is taken for every plain material. Leaves have a wider and weaker one: read off the road's far hedges and
// oaks. What wears pictures of its own on its sides has none: read off the road's far hills, and a chapel's wall right in the glint.
fn corner_shine(q: One, n: vec3f, v: vec3f) -> f32 {
  let nh = max(dot(n, normalize(v + W.way.xyz)), 0.0);
  if (q.mat.x == 1.0 || q.mat.x == 4.0 || q.mat.x == 7.0 || q.mat.x == 9.0) { return 0.0; }
  if (q.mat.x == 6.0) { return 0.085 * pow(nh, 5.5); }
  return 0.54 * pow(nh, 33.7);
}

// How much of what is around it a thing mirrors: the first number times its color seen straight on, and the second on top.
fn thrown_back(rough: f32, facing: f32) -> vec2f {
  let at = clamp(vec2f(facing, rough), vec2f(0.0), vec2f(1.0)) * 31.0;
  let low = min(vec2u(at), vec2u(30));
  let part = at - vec2f(low);
  let i = low.y * 32 + low.x;
  return mix(mix(thrown[i], thrown[i + 1], part.x), mix(thrown[i + 32], thrown[i + 33], part.x), part.y);
}

fn face_of(d: vec3f) -> i32 {
  let a = abs(d);
  if (a.x >= a.y && a.x >= a.z) { return select(1, 0, d.x > 0.0); }
  if (a.y >= a.z) { return select(3, 2, d.y > 0.0); }
  return select(5, 4, d.z > 0.0);
}

// How much of a lamp a place sees: guessed from how far what stands around the way to it lies from the lamp, in the mean, and
// how far that spreads (`fs_lamp` in `shade.wgsl`). Distances are parts of the lamp's range.
const LAMP = 256.0;
fn lamp_seen(l: Lamp, w: vec3f) -> f32 {
  if (l.more.x < 0.0) { return 1.0; }
  let gone = w - l.at.xyz;
  let layer = i32(l.more.x) + select(face_of(gone), 0, l.way.w > 0.7072); // `SPOT`
  let c = views[layer] * vec4f(gone + l.at.xyz, 1.0);
  let at = (c.xy / c.w * vec2f(0.5, -0.5) + 0.5) * LAMP - 0.5;
  let i = vec2i(floor(at));
  let f = fract(at);
  let far = mix(
    mix(textureLoad(lamp_dark, i, layer, 0).rg, textureLoad(lamp_dark, i + vec2i(1, 0), layer, 0).rg, f.x),
    mix(textureLoad(lamp_dark, i + vec2i(0, 1), layer, 0).rg, textureLoad(lamp_dark, i + vec2i(1, 1), layer, 0).rg, f.x), f.y);
  let over = length(gone) / l.at.w - far.x;
  if (over <= 0.0) { return 1.0; }
  let spread = max(far.y - far.x * far.x, 1e-6);
  // A quarter of the guess counts for nothing, or light leaks in where two things stand one behind the other: read off the
  // floor under the crypt's stairs, where Roblox's light goes down to nothing in a straight line over the rest.
  return 1.0 - min(over * over / (spread + over * over) / 0.75, 1.0);
}

// What is low throws a fainter shadow, most of all in the farthest of the three pictures: read off the depot from above, where
// a gun's shadow is nearly gone and a house's is whole. The depot alone wants 0.03 there, the racer and the road 0.01.
// The harder a game's shadows are, the less so (`tune[2].y`, `faint` in `draw.rs`).
const LOW = array<f32, 3>(0.01, 0.01, 0.016);

// Farther from the eye no shadow of the sun falls: read off the racer's pier, whose shadow on the sea ends in a circle.
fn unshaded(w: vec3f) -> f32 { return smoothstep(572.0, 612.0, length(W.eye.xyz - w)); }
// What lies farther off as a whole gets a part of the sun's light on the side that is turned away from it, too, in the square of its
// color: read off the racer's piers, sails and islands from 620 to 3,000 studs off, right within a fiftieth at each slant. An
// island whose box begins 594 studs from the eye has none, one that begins at 614 has it. Nor has the depot, which takes all
// from its sky: that it is the less, the more a game takes, is a guess.
const BEHIND = 0.19;
var<private> behind: f32 = 0.0;
var<private> cornered: f32 = -1.0; // the sun's shine of what lies farther off than `DULL`, or -1

// How much of the sun a place sees. `shade.wgsl` says what is known of what stands over it.
fn sun_seen(w: vec3f) -> f32 {
  let ends = unshaded(w);
  if (ends >= 1.0) { return 1.0; }
  for (var k = 0; k < 3; k++) {
    let c = W.suns[k] * vec4f(w, 1.0);
    let uv = c.xy * vec2f(0.5, -0.5) + 0.5;
    // Also what lies deeper than the picture reaches, such as the sea far below an aircraft: it was dark in a square.
    if (any(uv != clamp(uv, vec2f(0.01), vec2f(0.99))) || c.z >= 1.0) { continue; }
    let at = uv * SOFT - 0.5;
    let i = vec2i(floor(at));
    let f = fract(at);
    let high = mix(
      mix(textureLoad(sun_dark, i, k, 0).rgb, textureLoad(sun_dark, i + vec2i(1, 0), k, 0).rgb, f.x),
      mix(textureLoad(sun_dark, i + vec2i(0, 1), k, 0).rgb, textureLoad(sun_dark, i + vec2i(1, 1), k, 0).rgb, f.x), f.y);
    // From about 90 studs on Roblox's shadow is coarser, and what stands close over a place hides only part of the sun.
    let coarse_ = select(0.0, smoothstep(75.0, 105.0, length(W.eye.xyz - w)), k == 1 && !leafy);
    let own = exp(W.reach.w * (dot(W.levels[k].xy, c.xy) + W.levels[k].z - c.z));
    // In parts of itself, or the squares grow too large to count with.
    let mean = high.x / own;
    let over = mean - 1.0;
    if (over <= 0.0) { return 1.0; }
    let spread = max(high.y / own / own - mean * mean, mix(LOW[k] * W.tune[2].y, 0.04, coarse_));
    // How much of the guess counts was read off the same four cards (45 to 48) and holds in the farm and the evening.
    let guess = 1.0 - min(over * over / (spread + over * over) / 0.72, 1.0);
    return mix(guess * (1.0 - smoothstep(1.0 + 0.2 * coarse_, 1.04 + 0.31 * coarse_, high.z / own)), 1.0, ends);
  }
  return 1.0;
}

// Where things touch, less light of the sky comes in between. A place looks about in 12 ways, for what the eye sees standing
// there, and what stands in a way takes light from it: all where it touches the way, and the less the farther before it, so that a
// soft dark rim lies around each thing on what is behind it. Read off the farm, the racer and the evening, and right for the crypt's,
// the road's and the depot's, and for the cards. Without it field walls, hedges and grass were too light in the shade. How far it looks goes by the picture, not by the world: a 40th of
// the picture's height, however far away the place lies, so it is a narrow dark band along each foot and edge. Read off crates in
// a corner (card 102), where ours is within 3 of 100 of Roblox's along each edge. Beyond 30 studs it fades: read off the racer.
const BAND = 0.05; // of half the picture's height
// How much of its light a deep gap loses, and how soon: the more there is before a place, the less each further bit takes. Read off
// two views each of the farm and the racer, and the evening, the crypt, the road and the cards are a little nearer with it, too.
const MOST = vec2f(0.42, 0.3);
fn touched(w: vec3f, smooth_up: vec3f) -> f32 {
  // A round thing is made of flat pieces, and each would shade its neighbour for a way that lies between them.
  let piece = cross(dpdx(w), dpdy(w));
  let up = select(smooth_up, normalize(piece) * sign(dot(piece, smooth_up)), dot(piece, piece) > 0.0);
  // How deep one dot of the picture reaches into what it shows, more so where one looks along it.
  let toward = W.eye.xyz - w;
  let deep = 0.001 * dot(toward, toward) / max(abs(dot(toward, up)), 0.001);
  let fades = (1.0 - smoothstep(0.15, 0.6, deep)) * (1.0 - smoothstep(30.0, 100.0, length(toward)));
  if (fades <= 0.0) { return 1.0; }
  let side = normalize(cross(up, select(vec3f(0.0, 1.0, 0.0), vec3f(1.0, 0.0, 0.0), abs(up.y) > 0.7)));
  let over = cross(up, side);
  // Off the thing itself: 14,000 studs from the middle of the world a place is known to a few hundredths only.
  // And no farther off than a little of the way it looks, or the grooves of a rifle before one's face are missed.
  let tall = length(vec3f(W.view[0].y, W.view[1].y, W.view[2].y));
  let reach = BAND * (W.view * vec4f(w, 1.0)).w / tall;
  let from_ = W.view * vec4f(w + up * (min(0.02, 0.03 * reach) + 6e-6 * length(W.eye.xyz)), 1.0);
  var hidden = 0.0;
  for (var i = 0; i < 12; i++) {
    let t = (f32(i) + 0.5) / 12.0;
    let a = f32(i) * 2.39996;
    let way = (side * cos(a) + over * sin(a)) * sqrt(t) + up * sqrt(1.0 - t);
    let on = W.view * vec4f(way, 0.0);
    let shift = fract(f32(i) * 0.618);
    var most = 0.0;
    for (var k = 0; k < 4; k++) {
      let far = reach * pow((f32(k) + shift + 0.2) / 4.0, 2.0);
      let c = from_ + on * far;
      let uv = c.xy / c.w * vec2f(0.5, -0.5) + 0.5;
      if (c.w < 0.1 || any(uv != clamp(uv, vec2f(0.0), vec2f(1.0)))) { break; }
      let there = 0.1 / max(1.0 - first[u32(uv.y * W.size.y) * u32(W.size.z) + u32(uv.x * W.size.x)] * (1.0 - 1e-6), 1e-9);
      let before = c.w - there - 1.5 * deep;
      if (before > 0.0) { most = max(most, reach / (reach + 1.4 * before)); }
    }
    hidden += most;
  }
  return 1.0 - fades * MOST.x * (1.0 - exp(-hidden / 12.0 / MOST.y));
}

// Roblox takes a color for its square, in what a game writes as in pictures: measured with 170 cards.
fn light_of(c: vec3f) -> vec3f { return c * c; }
// How a light is written that a picture's own reading gave: what flies is squared like the sky.
fn written(c: vec3f) -> vec3f {
  return select(1.055 * pow(c, vec3f(1.0 / 2.4)) - 0.055, c * 12.92, c <= vec3f(0.0031308));
}

fn sky_at(way: vec3f, blur: f32) -> vec3f {
  return W.tune[4].x * light_of(textureSampleLevel(sky, smooth_, vec3f(-way.x, way.y, way.z), blur).rgb);
}

// How many times the sky is halved before something so rough mirrors it. A rough thing mirrors a wide piece of it, and 10
// times halved each of its six sides is one dot. Read off eight balls that mirror nothing but the sky. What is rougher still
// mirrors as wide a piece as a matt thing takes its light from: the depot's floors were too blue without it.
fn washed(rough: f32) -> f32 { return max(10.0 + log2(1.6 * rough * rough), 0.0); }

// The sky's matt light. Roblox keeps six colors of it, one for each way along the axes, and mixes them by the squares of `n`: a
// white ball in it has hardly another color from side to side than six colors give, right to 1 in 100 (card 19).
fn sky_on(n: vec3f) -> vec3f {
  let a = &W.around;
  let m = n * abs(n);
  return max(a[0].rgb + a[1].rgb * m.y + a[2].rgb * m.z + a[3].rgb * m.x + a[6].rgb * (3.0 * n.z * n.z - 1.0)
    + a[8].rgb * (n.x * n.x - n.y * n.y), vec3f(0.0));
}

// What the picture keeps is the root of the light, and things one sees through are mixed there: measured on cards with a
// `Transparency`. `last.wgsl` squares it again.
fn kept(c: vec3f) -> vec3f {
  if (W.tune[4].w > 0.0) { return c; }
  return sqrt(max(c, vec3f(0.0)));
}

// How much of the sky the haze covers, by how high one looks: read off cards with a haze of 0.9, 1, 2 and 5.
fn hazy(high: f32) -> f32 {
  let haze = W.decay.w;
  if (haze <= 0.0 || W.air.w <= 0.0) { return 0.0; }
  let strong = W.tune[2].z * min(haze / 0.9, 1.0) * exp(1.8 * max(haze - 2.0, 0.0));
  return 1.0 - exp(-strong * pow(max(high, 0.0001), -(0.6 + 0.5 * haze)));
}
// The haze's color to one side: white where the sun stands, `Color` beside it, and more and more `Decay` away from it. Read off
// the racer's horizon, whose `Glare` is 0.3, at nine places between 15 and 98 degrees from the sun, right to 3 %. Without any
// `Glare` it is `Color` all around (card 33). At 0.05, the farm's, there is nothing of
// it to be seen, and how it grows from there is a guess. `lay_air` in draw.rs has the same.
fn air_to(way: vec3f, there: f32) -> vec3f {
  let all = clamp((W.more.y - 0.05) / 0.25, 0.0, 1.0) * there;
  let near = dot(way, W.way.xyz);
  let white = max(0.94 * (near - 0.45) / 0.55, 0.0);
  let gone = 0.5 * max(0.4 - max(near, -0.1), 0.0);
  let own = mix(1.0, 1.1 * (1.0 - white) - 0.7 * gone, all);
  return pow(max(W.air.rgb, vec3f(0.0001)), vec3f(own)) * pow(max(W.decay.rgb, vec3f(0.0001)), vec3f(gone * all));
}
// How much brighter `Glare` makes the haze: measured at 0.05, 0.3 and 5 only.
fn glare(way: vec3f, there: f32) -> f32 {
  let g = W.more.y;
  return exp(0.5 * g * sqrt(there)) * (1.0 + GLARE * there * clamp((dot(way, W.way.xyz) + 0.9) / 1.3, 0.0, 1.0) * clamp(min((g - 0.05) / 0.25, (5.0 - g) / 4.7), 0.0, 1.0));
}
const GLARE = 0.37;
// The sky that one sees: its pictures, and before them the haze, in the light of all that lies to that side.
fn sky_seen(way: vec3f, blur: f32) -> vec3f {
  let bare = sky_at(way, blur) * W.tune[1].x;
  let there = hazy(way.y);
  return mix(bare, sky_at(way, 10.0) * air_to(way, there) * W.tune[2].w * glare(way, there), there);
}

// The air before a thing has the color of the sky behind it: rather sharp where the air hides all, and the more washed out
// the more one still sees of the thing. Near a thing it is all but the mean of the whole sky, and with an `Offset` of 1 everywhere:
// a smaller `Offset` takes as much of that change away, and a share of the washing always stays. Read off cards 26 to 38, and off
// the depot's concrete and dark plain, the farm's hills and the racer's land, whose steps lie on one curve to a quarter of a step.
// Where no haze lies over the sky, the far air also has less of the darkening that its color brings (`lay_air`): on the depot's
// plain it is 1.05 times as light. Where haze does, what is very far takes the color of the sky behind it, as one sees it: read off
// the farm's farthest hills, which were 8 of 100 too dark, and off card 33, whose last plates can't be told from what is behind them.
const WASH = vec4f(5.45, 2.2, 5.65, 0.74);
const PALER = 0.09;
const LOST = 8.0;
fn air_light(way: vec3f, left: f32) -> vec3f {
  let offset = W.more.x;
  let washed = max(WASH.x + WASH.y * (1.0 - offset) * log2(max(left, 0.0001)), WASH.z * pow(offset, WASH.w));
  let hazed = W.decay.w > 0.0;
  let paler = select(PALER * (1.0 - left), 0.0, hazed);
  let light = textureSampleLevel(aired, held_, vec3f(-way.x, way.y, way.z), washed).rgb * pow(max(W.air.rgb, vec3f(0.0001)), vec3f(-paler));
  // With `Haze`, what the air takes from the sky is 2 to 3 of 100 less blue than the sky itself: read off the farm's hills, and right
  // for its far trees, the racer and card 30. Without, as in the depot, it is as blue.
  return mix(light * select(vec3f(1.0), vec3f(1.006, 1.007, 0.972), hazed), sky_seen(way, washed + 2.0), select(0.0, pow(1.0 - left, LOST), hazed));
}

// How much of a thing one still sees through the air.
fn left_of(far: f32) -> f32 {
  let d = W.air.w * W.air.w;
  return exp(-W.tune[2].x * d * d * far);
}

// How much of a metal's shine a light gives beside what `EnvironmentSpecularScale` lets through: the more, the farther the thing
// leans from the middle between light and eye, and next to none in the glint itself. Read off the road's gravel, which has some metal
// in its picture, in six pictures toward the sun and away from it. By how the ground lies, not by its bumps. Matter that is no metal
// doesn't have it: the depot got worse. A lamp gives about twice as much of it as the sun, read off the crypt's people and shields.
fn beside_glint(up: vec3f, v: vec3f, l: vec3f) -> f32 {
  return pow(1.0 - clamp(dot(up, normalize(v + l)), 0.0, 1.0), 2.9);
}

// Things very far away get plainer light than the sky's: about a third of its matt light and a fifth more of the game's own. They
// mirror its even light and a little of a pale one, as the roughest things do, and none of the sky's picture. Fitted to the
// F-16's sea and islands, 7,000 studs and more away, by drawing them over and over with other numbers, once their fog was right:
// 0.547 to 0.417 %. Where it begins nobody has measured: the road's hills, up to 3,000 studs off, still have the sky's.
const PLAIN = vec2f(3000.0, 6000.0);
const PLAINER = vec3f(1.225, 0.35, 1.05); // how much of the game's even light, of the sky's and of the sun's
const PALE = vec3f(0.027, 0.175, 1.4); // how much of the sky it mirrors, of the pale light where one looks along it, and how light that is

var<private> cut: bool = false; // whether this dot belongs to leaves, whose rims have five steps (`fs_leafy`)
var<private> leafy: bool = false; // whether this dot wears a picture with holes, such as leaves, grass and stains
var<private> of_ours: bool = false; // whether this dot is of a material of our own, not of Roblox's or of a picture that a thing wears
// In the sun leaves are like a material of our own that is part metal: they shine by the same rule, which 168,000 pieces of four
// pictures of the road and the farm came to by themselves. What is their own is how fast their matt light goes as the game lets
// things mirror more of the sky (`EnvironmentSpecularScale` s): metal takes 0.6 s + 1.15 s * s of it, 0.3 on the road (0.31), 0.59 on
// the farm (0.5) and all of it in the evening (0.82), where firm metal takes s. It held in nine views that it wasn't read off.
const LEAF = vec2f(0.6, 1.15);
const LEAF_SHINE = 1.03;
// What air lies before leaves takes less of their sunlight than of everything else: read off 7,500 pieces of the farm's far trees
// between 350 and 2,500 studs, whichever way they face, and seen in its hedges and its near trees too. A game's own fog seems to do
// the same: with it the road's far trees are nearer to Roblox's (0.964 to 0.960 %). Nobody knows why it is so.
const LEAF_FAR = 0.55;
const FLAT = 0.11; // how flat one can look along a thing until it mirrors no more sky for it
const LEAF_SKY = 0.7; // how much of a metal a leaf is in what it mirrors of the sky: read off the evening's oak, and a little better in the farm and on the road
const WITH_SKY = vec3f(0.984, 0.984, 0.973); // how much of its light the sun keeps where things mirror the whole sky
fn lit(w: vec3f, up: vec3f, n: vec3f, v: vec3f, base: vec3f, shine: f32, metals: f32) -> vec3f {
  let rough = abs(shine);
  // A metal gives back its color in place of a matt thing's light only as far as the game lets things mirror the sky. The
  // sky itself it mirrors as a whole metal does: measured on a road's gravel at 0.4.
  let metal = metals * W.more.w;
  let f0 = mix(vec3f(0.04), base, metal);
  // Leaves are metal by their picture (`shapes.rs`), and lose less of their matt light by it than what is firm: read off the farm
  // and the road, whose skies count for 0.5 and 0.31, and off card 54 at 1.
  let matt = base * (1.0 - metal * select(1.0, 0.3, leafy));
  // What is very rough gives a little less of the sun back than a plain part does, whatever it wears (platform/roblox.md): our own
  // materials, leaves, the road's gravel and the farm's hills, but not the F-16 (0.55), the islands or the soldiers.
  let in_sun = base * select(1.0 - metal, max(1.0 - metal * (LEAF.x + LEAF.y * W.more.w), 0.0), leafy) * select(1.0, 0.968, leafy || ((of_ours || shine > 0.7) && !banded_));
  // Beside a wall, under a tree and under a long roof with open sides it is as bright as in the open: read off the racer's crowd.
  // What a closed room does to it no picture of Roblox's has shown us yet. Under the open sky each of the three colors is the larger one of the two.
  var light = max(W.inside.rgb, W.outside.rgb) * W.tune[0].z;
  let off = smoothstep(PLAIN.x, PLAIN.y, length(W.eye.xyz - w));
  // The game's own even light falls on metal as on all else. Of the sky's it loses what it mirrors: read off the road's gravel in the
  // shade of a car, which was a fifth too dark and too blue while it lost both.
  // Leaves and grass keep all of the game's even light and lose 0.3 of the sky's, whatever its `EnvironmentSpecularScale` is: read off
  // the evening's grass in the shade (0.82), and right for the farm's (0.5).
  let kept_ = select(1.0 - metal, 1.0 - 0.3 * metals, leafy);
  let pale = light * PALE.z;
  light = light * mix(1.0, PLAINER.x, off * W.more.z)
    + kept_ * sky_on(n) * W.tune[0].w * W.more.z * W.reach.z * mix(1.0, PLAINER.y, off);
  let near = touched(w, up);
  light *= near;

  let nv = max(dot(n, v), 0.0);
  let turned = reflect(-v, n);
  // The ground mirrors its sky as if it were half as far from the roughest: read off the evening's mud and tracks.
  let dull = select(rough, 0.5 + 0.5 * rough, ground_);
  // What one looks along mirrors more of the sky, and stops to at about 6 degrees: read off the evening's ground and grass, which
  // turned too blue toward the distance. It held on the farm and the road, and changes nothing where the sky counts for little.
  let share = thrown_back(dull, max(nv, FLAT));
  // And it mirrors a hundredth of the sky more than the table says: grass, mud and track alike, read off two views of the evening,
  // and it holds in a third and in the farm's. So does a material of the game's own, if it is very rough: read off the evening's
  // rubble (0.92) and bark (0.98), while the farm's stone (0.86) doesn't.
  let rougher = 0.012 * smoothstep(0.84, 0.92, rough);
  let more = select(select(select(0.0, 0.01, banded_), rougher, of_ours && !banded_), 0.012, ground_);
  let mirrored = mix(vec3f(0.04), base, select(metals, metal * LEAF_SKY, leafy)) * share.x + share.y + more;
  // What a thing mirrors of its sky it can't give back as matt light as well. No card has both, but the games do: read off the
  // racer's hull in the shade, 0.68 to 0.61 %, and the depot's walls. What stands beside it takes only the matt light away.
  var c = base * light * (1.0 - min(mirrored, vec3f(1.0)) * W.more.w * (1.0 - off));
  let in_it = mirrored * mix(sky_at(turned, washed(dull)), sky_on(turned), smoothstep(0.6, 0.9, dull)) * W.tune[1].z * W.reach.z;
  c += mix(in_it, PALE.x * sky_on(turned) + PALE.y * pow(1.0 - nv, 5.0) * pale, off) * W.more.w;

  let nl = max(dot(n, W.way.xyz), 0.0);
  let part = i32(W.tune[4].w);
  if (part > 0) { // one part of the light alone, for whoever looks for what is wrong with the whole
    let sunny = nl * sun_seen(w);
    if (part == 1) { return matt; }
    if (part == 2) { return n; }
    if (part == 3) { return mirrored; }
    if (part == 4) { return vec3f(sunny, 1.0, rough); }
    if (part == 5) { return sparkle(n, v, W.way.xyz, shine, f0) * sunny; }
    if (part == 6) { return sky_on(n); }
    if (part == 7) { return sky_at(turned, washed(rough)); }
    if (part == 8) { return vec3f(length(W.eye.xyz - w), dot(-v, vec3f(0.0, 1.0, 0.0)), dot(-v, W.way.xyz)); }
    if (part == 9) { return sky_seen(-v, 0.0); }
    if (part == 11) { return vec3f(near); }
    if (part == 10) { return vec3f(nv, nl, dot(v, W.way.xyz)); }
    return up;
  }
  if (nl <= 0.0 && W.sun.w > 0.0) {
    c -= matt * W.sun.rgb * W.sun.rgb / W.sun.w * dot(n, W.way.xyz) * behind * (1.0 - W.more.z);
  }
  if (nl > 0.0 && W.sun.w > 0.0) {
    // The more light a game takes from its sky, the whiter its sun is: `ColorShift_Top` does nothing at an
    // `EnvironmentDiffuseScale` of 1. A matt thing gives a little less of it back where it mirrors the sky. The one was read off
    // matt white cards, the other off the depot's floor and the road's.
    let white = vec3f(dot(W.sun.rgb, vec3f(1.0 / 3.0)));
    let shines = mix(W.sun.rgb, white, W.more.z);
    let away_ = length(W.eye.xyz - w);
    let hazed = select(0.0, select(fogged(away_), 1.0 - left_of(away_), W.air.w > 0.0), leafy);
    let got = W.tune[0].x * nl * sun_seen(w) * (1.0 + LEAF_FAR * hazed) * mix(1.0, PLAINER.z, off);
    by_sun = true;
    let own = select(metals * mix(W.more.w, 1.0, 0.8 * beside_glint(up, v, W.way.xyz)), metal, leafy);
    let mirrors = mix(vec3f(0.04), base, own);
    let leaf_shines = select(1.0, LEAF_SHINE, leafy);
    c += got * (shines * mix(vec3f(1.0), WITH_SKY, W.more.w) * in_sun
      + shines * select(sparkle(n, v, W.way.xyz, shine, mirrors), vec3f(cornered), cornered >= 0.0) * W.tune[1].w * leaf_shines);
  }
  by_sun = false;
  // A lamp shines up to 2.6 times as strong on a very rough material of our own as the sun does. Read off the earthen floor of the
  // crypt, right to 4 % from every side. That floor is the only one so rough under a lamp. Fabric and what wears a picture don't
  // have it.
  let by_lamp = select(1.0, 1.0 + 0.8 * pow(rough, 16.0), of_ours && !ground_);
  for (var i = 0; i < i32(W.eye.w); i++) {
    let l = lamps[i];
    let d = l.at.xyz - w;
    let r = length(d);
    if (r >= l.at.w) { continue; }
    let way = d / r;
    let facing = max(dot(n, way), 0.0);
    if (facing <= 0.0) { continue; }
    let share = r / l.at.w;
    // Full up to seven tenths of its `Range`, and gone at its end.
    var fall = 1.0 - smoothstep(0.709, 0.9916, share);
    if (l.way.w > -1.0) { let t = max((dot(-way, l.way.xyz) - l.way.w) / (1.0 - l.way.w), 0.0); fall *= t * t; }
    if (fall <= 0.001) { continue; }
    let got = l.color.rgb * l.color.w * W.tune[3].y * fall * facing * lamp_seen(l, w);
    // What a metal shines goes by the same rule as in the sun.
    let own = select(metals * mix(W.more.w, 1.0, min(1.5 * beside_glint(up, v, way) + 0.06, 1.0)), metal, leafy);
    c += got * (matt + sparkle(n, v, way, shine, mix(vec3f(0.04), base, own)) * by_lamp * W.tune[1].w * W.tune[3].w);
  }
  return c;
}

fn through_air(c: vec3f, far: f32, way: vec3f) -> vec3f {
  if (W.tune[4].w > 0.0) { return c; }
  if (W.air.w > 0.0) {
    let left = left_of(far);
    return mix(air_light(way, left), c, left);
  }
  return mix(c, 0.975 * W.fog.rgb, fogged(far));
}

// How much of what lies so far is hidden in a game's own fog, which there is only without an `Atmosphere`. Read off card 39, and the
// F-16's sea wants the same. From 100,000 studs on all is hidden, though that game's `FogEnd` is 121,429. Its color comes out 2.5 of
// 100 darker than `FogColor`, on the card as over the sea.
fn fogged(far: f32) -> f32 {
  let deep = clamp((far - W.reach.x) / max(min(W.reach.y, 1e5) - W.reach.x, 1.0), 0.0, 1.0);
  return deep / (0.784 + 0.216 * deep);
}

struct Grain { color: vec3f, bump: vec3f, rough: f32 };

// A material's pictures at a place.
// How much of its light a picture that a thing wears gives: the same for five materials, dark and bright ones.
const WORN = 0.982;
// Of a picture on glossy matter, such as `SmoothPlastic`, there is more, and the more the darker it is: 1.07 times as much where it
// is nearly white, 1.2 where it is dark. Read off the log ends of the farm, and it holds on its sacks and on the F-16's clouds and
// islands. What lies over a part's own color has less of it: read off the depot's soldiers and guns.
fn glossed(base: vec3f) -> vec3f { return base * 1.06 * pow(max(base, vec3f(0.001)), vec3f(-0.05)); }
const GLOSSED = 1.05;

// How a picture is read that lies slanted: at several spots along the way in which it is squeezed. The driver does it only where
// it finds out itself how far apart two dots lie, and smeared slanted floors sideways here.
const ALONG = 8.0;
struct Slant { way: vec2f, many: i32, level: f32 };
fn slant(dx: vec2f, dy: vec2f, most: f32) -> Slant {
  let long = select(dy, dx, length(dx) > length(dy));
  let much = max(length(long), 0.0000001);
  let wide = abs(dx.x * dy.y - dx.y * dy.x) / much;
  let many = clamp(ceil(much / max(wide, 0.0000001) - 0.1), 1.0, most);
  return Slant(long / many, i32(many), log2(max(much / many, wide) * 1024.0));
}
fn read(from_: texture_2d_array<f32>, uv: vec2f, layer: i32, s: Slant) -> vec4f {
  var sum = vec4f(0.0);
  for (var i = 0; i < s.many; i++) {
    sum += textureSampleLevel(from_, smooth_, uv + s.way * (f32(i) + 0.5 - 0.5 * f32(s.many)), layer, s.level);
  }
  return sum / f32(s.many);
}

fn grain(uv: vec2f, dx: vec2f, dy: vec2f, layer: i32) -> Grain {
  let s = slant(dx, dy, ALONG);
  let soft = Slant(s.way, s.many, s.level + BIAS * clamp(s.level - 0.5, 0.0, 1.0));
  return Grain(
    WORN * read(colors, uv, layer, soft).rgb,
    read(bumps, uv, layer, s).xyz * 2.0 - 1.0,
    read(roughs, uv, layer, s).r,
  );
}

// Roblox's own concrete and slate, and a game's own material that nobody shall see repeat (`MaterialPattern.Organic`), lie in
// bands: Inigo Quilez's way (his article "Texture Repetition", the third of its ways, with his numbers). A small picture of
// dice, stretched over 33 times the width of the material's own and smooth between its dots, says in which of eight bands a
// spot lies. Each band shows the picture shifted by the sine of 3 and 7 times its number, and one fades evenly into the next.
// Read off four floors (cards 118 and 119): the bands' edges lie within a tenth of a band where the dice have them. A game's
// own material begins at 0 and 0: read off the crypt's earthen floor, and it held on nine blocks of cards 50 and 51.
fn dice_at(uv: vec2f) -> f32 {
  let on = uv * 0.03 * 32.0 - 0.5;
  let low = floor(on);
  let f = on - low;
  let a = vec2i(low) & vec2i(31);
  let b = (a + 1) & vec2i(31);
  return mix(
    mix(field[a.y * 32 + a.x], field[a.y * 32 + b.x], f.x),
    mix(field[b.y * 32 + a.x], field[b.y * 32 + b.x], f.x),
    f.y,
  );
}
fn banded(uv: vec2f, dx: vec2f, dy: vec2f, layer: i32) -> Grain {
  let band = 8.0 * dice_at(uv);
  let one = floor(band);
  let a = grain(uv + sin(vec2f(3.0, 7.0) * one), dx, dy, layer);
  let b = grain(uv + sin(vec2f(3.0, 7.0) * (one + 1.0)), dx, dy, layer);
  let f = band - one;
  return Grain(mix(a.color, b.color, f), mix(a.bump, b.bump, f), mix(a.rough, b.rough, f));
}

// How a face leans at a bump. Roblox keeps two of a bump's three numbers, so that from far away, where many bumps are one
// dot, a face gets flat.
fn leaned(up: vec3f, t: vec3f, b: vec3f, bump: vec2f) -> vec3f {
  let to = bump * W.tune[5].x;
  return normalize(t * to.x + b * to.y + up * sqrt(max(1.0 - dot(to, to), 0.05)));
}

// Which way a picture's bumps lean, at a place whose picture runs to the right and down: Schueler's way, which needs no
// more than how both change from one point of the screen to the next.
fn bumped(up: vec3f, w: vec3f, uv: vec2f, bump: vec2f) -> vec3f {
  let wx = dpdx(w); let wy = dpdy(w);
  let ux = dpdx(uv); let uy = dpdy(uv);
  let a = cross(wy, up); let b = cross(up, wx);
  let t = a * ux.x + b * uy.x;
  let s = a * ux.y + b * uy.y;
  let long = max(dot(t, t), dot(s, s));
  if (long <= 0.0) { return up; }
  let k = sign(dot(wx, a)) / sqrt(long);
  return leaned(up, t * k, -s * k, bump);
}

// What is worn is read from a slightly smaller picture than its size on the screen asks for: far leaves grow dense as in
// the app. So is a material's color, or stone looks dirty: the farm's house had a fifth more contrast from dot to dot than in
// Roblox, the crypt's floor a quarter. So close that its picture is seen at full size nothing is off, read off the evening's
// walls, and its bumps and its gloss aren't read so: with them the crypt got worse.
const BIAS = 0.4;

@fragment fn fs(f: F, @builtin(front_facing) front: bool) -> @location(0) vec4f { return shown(f, front, 0.01, 1.01); }
// Leaves hide what is behind them, also at their rims: each of the four parts of a dot is there or isn't, so that a rim has five
// steps, with their borders at an eighth, three, five and seven of how solid the picture is. Read off card 167, a wedge from nothing
// to solid. Two rims one behind the other have the same parts, or a hedge would be too dense.
struct Leaf { @location(0) c: vec4f, @builtin(sample_mask) there: u32 }
const RIMS = array<u32, 5>(0u, 1u, 9u, 11u, 15u);
@fragment fn fs_leafy(f: F, @builtin(front_facing) front: bool) -> Leaf {
  cut = true;
  let c = shown(f, front, 0.01, 1.01);
  let k = u32(clamp(c.a * 4.0 + 0.5, 0.0, 4.0));
  if (k == 0u) { discard; }
  return Leaf(vec4f(c.rgb, 1.0), RIMS[k]);
}

// What is farther away than this gets the sun's shine at its corners alone (`corner_shine`, `dulled`): the plate that begins 762 studs
// off doesn't (card 103), and the one that begins at 1,224 does. The racer's sea shows the edge between two pieces as a line.
// Metal is plain matter there, as well: read off the roofs of the F-16's hangars, and the road's far gravel.
const DULL = 1245.0;
// So far away, what wears a picture has lost the ones of its bumps and its gloss: read off the road's hedges and gravel, in one step
// between 1,150 and 1,250 studs. How rough it is for what it mirrors.
const DULLED = 0.8;
// How far off the box lies that a thing takes along the world's axes. Read off card 170: a hedge and a tree whose boxes along their
// own axes begin 694 and 739 studs off have none of the sun's light on their back and some, and along the world's 565 and 615.
fn off_whole(q: One) -> f32 {
  let half = 0.5 * (abs(q.x.xyz) * q.x.w + abs(q.y.xyz) * q.y.w + abs(q.z.xyz) * q.z.w);
  return length(max(abs(W.eye.xyz - q.p.xyz) - half, vec3f(0.0)));
}
// Whether all of a thing lies farther off than that. The corners of a skin are laid out beforehand and its box stays at the middle
// of the world, so a place on the thing is asked, too: the rifle in one's own hands was a far thing without.
fn whole_beyond(q: One, w: vec3f, studs: f32) -> bool { return off_whole(q) > studs && length(W.eye.xyz - w) > studs; }
// Where Roblox changes to the simpler light of far things (`DULL`): by a place a fifth of the way from the edge of a thing's box to
// its middle. Read off 2,145 trees and hedges of the road, and right for the racer's islands and for cards 103 and 170.
fn dulled(q: One, w: vec3f) -> bool {
  return mix(off_whole(q), length(W.eye.xyz - q.p.xyz), 0.2) > DULL && length(W.eye.xyz - w) > 0.5 * DULL;
}

// Which kind of thing alone is drawn, or -1 for any (`Pipes::seen` in `draw.rs`). It changes no dot, only how much the driver
// has to work out for each: leaves took half again as long while their dots could have been anything.
override KIND: i32 = -1;

fn shown(f: F, front: bool, least: f32, most: f32) -> vec4f {
  let q = ones[f.i];
  let to_eye = W.eye.xyz - f.w;
  cornered = f.shine;
  let far = length(to_eye);
  let v = to_eye / far;
  var up = normalize(f.n);
  var base = hue(f);
  var rough = -q.mat.w; // below 0 for a plain material
  var metal = 0.0;
  let kind = select(i32(q.mat.x), KIND, KIND >= 0);
  behind = select(0.0, BEHIND, whole_beyond(q, f.w, 604.0));
  var side = 1.0;
  var there = f.c.a;
  if (dot(up, v) < 0.0 && !front) { side = -1.0; }
  var n = up;
  if (kind == 1 || kind == 4 || kind == 9) { // a material of our own, laid on from the side that each face looks to
    // From outside no side shows it mirrored. Its upper edge lies toward `y`, and on top and below toward `z`.
    let a = abs(f.on);
    var uv: vec2f; var t: vec3f; var b: vec3f;
    if (a.x >= a.y && a.x >= a.z) { uv = f.own.zy; t = q.z.xyz; b = q.y.xyz; if (f.on.x > 0.0) { uv.x = -uv.x; t = -t; } }
    else if (a.y >= a.z) { uv = f.own.xz; t = q.x.xyz; b = q.z.xyz; if (f.on.y > 0.0) { uv.x = -uv.x; t = -t; } }
    else { uv = f.own.xy; t = q.x.xyz; b = q.y.xyz; if (f.on.z < 0.0) { uv.x = -uv.x; t = -t; } }
    uv *= vec2f(1.0, -1.0);
    // On a block a picture's upper left corner lies at the side's: read off eight plates. On a mesh its lies in the middle.
    if (q.mat.z < 0.0) {
      let size = vec3f(q.x.w, q.y.w, q.z.w);
      if (a.x >= a.y && a.x >= a.z) { uv += 0.5 * size.zy; } else if (a.y >= a.z) { uv += 0.5 * size.xz; } else { uv += 0.5 * size.xy; }
    }
    uv /= abs(q.mat.z);
    var g: Grain;
    if (kind == 1) { g = grain(uv, dpdx(uv), dpdy(uv), i32(q.mat.y)); }
    else { g = banded(uv + q.begins.xy, dpdx(uv), dpdy(uv), i32(q.mat.y)); }
    base *= g.color;
    rough = g.rough;
    of_ours = true;
    if (kind == 9) { banded_ = true; rough += 0.04; }
    // Along the face itself, also where it lies slanted to that side.
    t = normalize(t - up * dot(t, up));
    let over = cross(up, t);
    n = leaned(up, t, over * sign(dot(over, b)), g.bump.xy);
  } else if (kind == 2 || kind == 6 || kind == 7) {
    // Leaves are read from one picture for both ways, however flat one looks along them: read off cards 168 and 169.
    // How much smaller that picture is was read off the farm's grass, and holds in the evening, the road and card 168.
    let layer = i32(q.mat.y);
    let uv = shaped(f.uv, layer);
    let x = dpdx(uv); let y = dpdy(uv);
    var t: vec4f;
    if (cut) {
      t = coarse_at(uv, layer, max(length(x), length(y)) * exp2(0.14));
    } else {
      // What isn't leaves, along the way it is squeezed and as fine as across it. Read off the road's gravel: what the card
      // does by itself is coarser.
      let s = slant(x, y, ALONG);
      for (var i = 0; i < s.many; i++) {
        t += coarse_at(uv + s.way * (f32(i) + 0.5 - 0.5 * f32(s.many)), layer, exp2(s.level - 10.0 + 0.15)) / f32(s.many);
      }
    }
    if (kind == 7) { // over the part's own color, which shows where the picture is clear
      base = mix(ones[f.i + 1u].color.rgb, base * WORN * t.rgb, t.a);
    } else {
      if (t.a < least || t.a >= most) { discard; }
      there *= t.a;
      base *= WORN * t.rgb;
    }
    // Without a picture of its own for how rough it is, it keeps the gloss of its material.
    if (rough > -1.0 && q.mat.z <= 0.5) { base = select(glossed(base), base * GLOSSED, kind == 7); }
    rough = -rough;
    if (q.mat.z > 0.5 && cornered >= 0.0) {
      rough = -DULLED;
    } else if (q.mat.z > 0.5) {
      let layer = i32(q.mat.z) - 1;
      var g: vec4f;
      if (layer >= LARGES) {
        g = textureSample(felt_large, smooth_, f.uv, layer - LARGES);
      } else {
        g = textureSample(felt, smooth_, f.uv, layer);
      }
      rough = g.b;
      metal = g.a;
      n = bumped(up, f.w, f.uv, g.rg * 2.0 - 1.0);
    }
  } else if (kind == 0) {
    metal = select(q.mat.y, 0.0, cornered >= 0.0);
  } else if (kind == 8) { // a screen on a thing: its own light, or as much of the world's as it lets count
    let t = worn_at(shaped(f.uv, i32(q.mat.y)), i32(q.mat.y), 0.0);
    there *= t.a;
    if (there < 0.004) { discard; }
    base = t.rgb;
    rough = 1.0;
    let own = kept(through_air(base * q.mat.w, far, -v));
    if (q.mat.z <= 0.0) { return vec4f(own, there); }
    let shone = kept(through_air(lit(f.w, up, n, v, base, rough, 0.0), far, -v));
    return vec4f(mix(own, shone, q.mat.z), there);
  } else if (kind == 3) {
    return vec4f(kept(through_air(hue(f) * hue(f) * W.tune[3].z, far, -v)), f.c.a);
  }
  up *= side;
  n *= side;
  // What mirrors wears the sky in place of its own color, and is lit like it.
  if (q.p.w > 0.0) { base = mix(base, sky_at(reflect(-v, n), 0.0) * W.reach.z, q.p.w); }
  leafy = kind == 6;
  var c = lit(f.w, up, n, v, base, rough, metal);
  return vec4f(kept(through_air(c, far, -v)), there);
}

// `Glass` colors what is behind it, and has little light of its own but the sky that it mirrors. Read off the panes of the farm's
// house and the road's brook: 47 to 476 studs off, in sun and in shade, over dark rooms and light grass, and right for the
// evening's panes too. Their `Transparency` is 0.3 and 0.35. Nobody has measured it elsewhere: here it goes straight to a solid thing at 0, and to nothing at 1.
const COLORED = 0.5;
const OWN = 0.09;
const MIRRORED = 1.2;
fn as_glass(solid: f32) -> vec2f { return vec2f(clamp((1.0 - solid) / 0.3, 0.0, 1.0), clamp(solid / 0.65, 0.0, 1.0)); }
@fragment fn fs_through(f: F) -> @location(0) vec4f {
  let is = as_glass(f.c.a);
  return vec4f(is.x * mix(vec3f(1.0), COLORED * kept(hue(f)), is.y), 0.0);
}
@fragment fn fs_glass(f: F, @builtin(front_facing) front: bool) -> @location(0) vec4f {
  let q = ones[f.i];
  let to_eye = W.eye.xyz - f.w;
  cornered = f.shine;
  let far = length(to_eye);
  let v = to_eye / far;
  let n = normalize(f.n);
  let rough = q.mat.w;
  let is = as_glass(f.c.a);
  let base = mix(hue(f), sky_at(reflect(-v, n), 0.0) * W.reach.z, q.p.w);
  let share = thrown_back(rough, max(dot(n, v), 0.0));
  let sky_ = (0.04 * share.x + share.y) * sky_at(reflect(-v, n), washed(rough)) * W.tune[1].z * W.more.w * W.reach.z;
  let solid = lit(f.w, n, n, v, base, -rough, 0.0);
  let c = mix(solid, OWN * solid + MIRRORED * sky_, is.x);
  return vec4f(is.y * kept(through_air(c, far, -v)), 0.0);
}

// What flies. No shadow falls on it, on Roblox either: the sun lights smoke in a barn too. What it adds to the picture and
// what it hides are apart, since a flash only adds.
// What light the sky gives in the mean, from all sides. That is what a puff gets: read off card 61, five puffs in the light of a
// blue sky over green ground, right to 2 of 255.
fn sky_around() -> vec3f {
  let to = vec2f(1.0, 0.0);
  let four = sky_at(to.xyy, 8.0) + sky_at(-to.xyy, 8.0) + sky_at(to.yxy, 8.0) + sky_at(-to.yxy, 8.0);
  return (four + sky_at(to.yyx, 8.0) + sky_at(-to.yyx, 8.0)) / 6.0;
}

@fragment fn fs_flying(f: F) -> @location(0) vec4f {
  let q = ones[f.i];
  let to_eye = W.eye.xyz - f.w;
  let far = length(to_eye);
  // Its picture is taken as coarse as its longer way on the screen asks for: read off the waves on the F-16's sea, which are
  // beams that one sees flat. Leaves and what is worn are sharper than that.
  let at = shaped(f.uv, i32(q.mat.y));
  let t = coarse_at(at, i32(q.mat.y), longer(dpdx(at), dpdy(at)));
  var shown = t.a * f.c.a;
  if (shown < 0.002) { discard; }
  // A puff fades out before what is less than its `Size` behind it.
  if (f.shine > 0.0) {
    let dot = first[u32(f.at.y) * u32(W.size.z) + u32(f.at.x)];
    let there = 0.1 / max(1.0 - dot * (1.0 - 1e-6), 1e-9);
    shown *= clamp((there - (W.view * vec4f(f.w, 1.0)).w) / f.shine, 0.0, 1.0);
  }
  var light = 0.93 * W.outside.rgb * W.tune[0].z + sky_around() * W.tune[0].w * W.more.z * W.reach.z;
  light += W.sun.rgb * W.tune[0].x * 0.95;
  for (var i = 0; i < i32(W.eye.w); i++) {
    let l = lamps[i];
    let share = length(l.at.xyz - f.w) / l.at.w;
    if (share < 1.0) { light += l.color.rgb * l.color.w * W.tune[3].y * (1.0 - smoothstep(0.709, 0.9916, share)); }
  }
  // A `LightInfluence` of a quarter counts for a half, and of a half for seven tenths: its root. Read off five puffs of card 59.
  let c = light_of(written(t.rgb)) * hue(f) * mix(vec3f(q.p.w), light, sqrt(q.mat.w));
  let hides = 1.0 - q.mat.z;
  // The haze is mixed in after the roots are taken, unlike on solid things: read off the clouds' shadows on the F-16's sea.
  var seen = kept(c);
  if (W.air.w > 0.0) {
    let left = left_of(far);
    seen = mix(kept(air_light(-to_eye / far, left)) * hides, seen, left);
  } else {
    // What hides, by the plain share of the way, not bent as before solid things: read off the clouds' shadows, 9,900 to 15,000
    // studs away. What only adds fades faster, and not yet at 10,000: read off the sun on the same sea, 10,000 to 85,000 studs away.
    let deep = clamp((far - W.reach.x) / max(W.reach.y - W.reach.x, 1.0), 0.0, 1.0);
    seen = mix(seen * min(1.28 * exp(-3.04 * deep), 1.0), mix(seen, kept(W.fog.rgb), deep), hides);
  }
  // What only adds is added to the picture's roots, as much as its picture hides: read off the sun on the F-16's sea.
  return vec4f(seen * shown, shown * hides);
}

// How sharp the ground's borders are, and how many steps the usual height of a spot has (`height.rs`).
const NEARER = 8.0;
const STEPS = 32.0;
// The ground's pictures are never seen finer than 512 dots for a tile, which is their first smaller step.
const COARSE = 1.0;
// Where one looks along the ground, its pictures are read at up to four spots, like a floor's at eight, and a little softer. Read
// off the evening's turf, which lies in the same places here and there: 120 studs away it was 0.71 alike and is 0.85, and its
// finest grain was 0.59 as strong as Roblox's and is 0.98. The driver's own way smeared it sideways.
const GROUND = 4;
const SOFTER = 0.8;
// The ground, whose corners are each of a material of their own.
struct G {
  @builtin(position) at: vec4f, @location(0) @interpolate(perspective, centroid) w: vec3f, @location(1) @interpolate(perspective, centroid) n: vec3f, @location(2) @interpolate(perspective, centroid) share: vec3f,
  @location(3) @interpolate(flat) layer: vec3i, @location(4) @interpolate(flat) studs: vec3f, @location(5) @interpolate(flat) a: vec3f, @location(6) @interpolate(flat) b: vec3f, @location(7) @interpolate(flat) c: vec3f,
  @location(8) @interpolate(flat) spots: vec4f, @location(9) @interpolate(flat) spot: vec2f, @location(10) @interpolate(flat) rises: vec4f, @location(11) @interpolate(flat) rise: vec2f,
};
@vertex fn vs_ground(@location(0) p: vec3f, @location(1) n: vec3f, @location(2) share: vec3f, @location(3) layer: vec3i, @location(4) studs: vec3f, @location(5) a: vec3f, @location(6) b: vec3f, @location(7) c: vec3f,
  @location(8) spot_a: vec2f, @location(9) spot_b: vec2f, @location(10) spot_c: vec2f, @location(11) rise_a: vec2f, @location(12) rise_b: vec2f, @location(13) rise_c: vec2f) -> G {
  return G(W.view * vec4f(p, 1.0), p, n, share, layer, studs, a, b, c, vec4f(spot_a, spot_b), spot_c, vec4f(rise_a, rise_b), rise_c);
}
@fragment fn fs_ground(f: G) -> @location(0) vec4f {
  let to_eye = W.eye.xyz - f.w;
  let far = length(to_eye);
  let v = to_eye / far;
  let up = normalize(f.n);
  let a = abs(up);
  // Seen from above, a picture's right is where x falls, and its lower side is where z falls.
  var uv = -f.w.xz; var t = vec3f(-1.0, 0.0, 0.0); var b = vec3f(0.0, 0.0, 1.0);
  let dx = dpdx(f.w); let dy = dpdy(f.w);
  var ux = -dx.xz; var uy = -dy.xz;
  if (a.y < 0.6) {
    b = vec3f(0.0, 1.0, 0.0);
    if (a.x > a.z) { uv = -f.w.zy; ux = -dx.zy; uy = -dy.zy; t = vec3f(0.0, 0.0, -1.0); }
    else { uv = -f.w.xy; ux = -dx.xy; uy = -dy.xy; }
  }
  // Each corner's material holds up to where another corner is nearer, so a border runs in teeth from triangle to
  // triangle. There the higher spot wins: `height.rs`. Measured on eight kinds beside each other.
  let tints = array(f.a, f.b, f.c);
  let spots = array(f.spots.xy, f.spots.zw, f.spot);
  let rises = array(f.rises.xy, f.rises.zw, f.rise);
  let most = max(f.share.x, max(f.share.y, f.share.z));
  // Within one material the three only fade into each other.
  let alike = all(f.layer == f.layer.xxx) && all(f.a == f.b) && all(f.a == f.c);
  var g = Grain(vec3f(0.0), vec3f(0.0), 0.0);
  var sum = 0.0;
  let along = slant(ux, uy, f32(GROUND));
  // So many spots each time: a number that differs from dot to dot stops the driver here.
  let apart = along.way * f32(along.many - 1) / f32(GROUND - 1);
  for (var k = 0; k < 3; k++) {
    let near = NEARER * log(max(f.share[k], 0.0001) / most);
    if (near < -12.0 && !alike) { continue; }
    let s = 1.0 / f.studs[k];
    let at = uv * s - spots[k];
    let layer = f.layer[k] - 1;
    let level = max(along.level + log2(s) + SOFTER, COARSE);
    var bump = vec4f(0.0);
    var color = vec3f(0.0);
    var rough = 0.0;
    for (var i = 0; i < GROUND; i++) {
      let on = at + apart * s * (f32(i) - 0.5 * f32(GROUND - 1));
      bump += textureSampleLevel(bumps, smooth_, on, layer, level) / f32(GROUND);
      color += textureSampleLevel(colors, smooth_, on, layer, level).rgb / f32(GROUND);
      rough += textureSampleLevel(roughs, smooth_, on, layer, level).r / f32(GROUND);
    }
    let high = (bump.w * 255.0 - 128.0) / STEPS;
    let share = select(exp(near + rises[k].x * high + rises[k].y), f.share[k], alike);
    g.color += share * WORN * color * tints[k];
    // Right before the eye the ground's bumps are an eighth stronger, and from the second smaller picture on they are as they are
    // (platform/roblox.md). Walls and floors of stone have theirs as they are everywhere.
    let near_ = mix(1.12, 1.0, clamp(level - 1.0, 0.0, 1.0));
    g.bump += share * (bump.xyz * 2.0 - 1.0) * vec3f(near_, near_, 1.0);
    g.rough += share * rough;
    sum += share;
  }
  let base = g.color / sum * W.tune[1].y;
  let bump = g.bump / sum;
  let n = leaned(up, t, b, bump.xy);
  of_ours = true;
  ground_ = true;
  let rough = g.rough / sum;
  return vec4f(kept(through_air(lit(f.w, up, n, v, base, rough, 0.0), far, -v)), 1.0);
}

// Whose a dot is: the thing's number, or for the ground its strongest layer's.
@fragment fn fs_whose(f: F) -> @location(0) u32 {
  let q = ones[f.i];
  let there = worn_at(shaped(f.uv, i32(q.mat.y)), i32(q.mat.y), 0.0).a;
  if (f.c.a < 0.5 || ((i32(q.mat.x) == 2 || i32(q.mat.x) == 6) && there < 0.3)) { discard; }
  return f.i + 1u;
}
@fragment fn fs_whose_ground(f: G) -> @location(0) u32 {
  var k = 0;
  if (f.share.y > f.share.x) { k = 1; }
  if (f.share.z > f.share[k]) { k = 2; }
  return (1u << 30u) + u32(f.layer[k]);
}

struct S { @builtin(position) at: vec4f, @location(0) on: vec2f };
@vertex fn vs_all(@builtin(vertex_index) i: u32) -> S {
  let p = vec2f(f32(i & 1u) * 4.0 - 1.0, f32(i >> 1u) * 4.0 - 1.0);
  return S(vec4f(p, 0.0, 1.0), p);
}
fn way_of(on: vec2f) -> vec3f {
  // A point some 1,000 studs away, where the nearest is 0.1.
  let p = W.back * vec4f(on, 0.0001, 1.0);
  return normalize(p.xyz / p.w - W.eye.xyz);
}
@fragment fn fs_sky(s: S) -> @location(0) vec4f {
  if (W.reach.z == 0.0) { return vec4f(kept(W.fog.rgb), 1.0); }
  return vec4f(kept(sky_seen(way_of(s.on), 0.0)), 1.0);
}
