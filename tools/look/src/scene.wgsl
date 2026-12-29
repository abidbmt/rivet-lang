// How the world is lit and drawn. What Roblox writes nothing about, how strong its light is and how its air thickens,
// stands in `tune` and was fitted to pictures from Studio: `tune.rs`.

struct World {
  view: mat4x4f, back: mat4x4f, suns: array<mat4x4f, 3>, above: mat4x4f,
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
};
struct Lamp { at: vec4f, way: vec4f, color: vec4f, more: vec4f }; // range | cosine of the edge | brightness | first shadow or -1
struct One { x: vec4f, y: vec4f, z: vec4f, p: vec4f, color: vec4f, mat: vec4f }; // axes and size | kind, layer, studs, rough

@group(0) @binding(0) var<uniform> W: World;
@group(0) @binding(1) var<storage, read> lamps: array<Lamp>;
@group(0) @binding(2) var<storage, read> ones: array<One>;
@group(0) @binding(3) var<storage, read> views: array<mat4x4f>;
@group(0) @binding(4) var smooth_: sampler;
@group(0) @binding(5) var shade: sampler_comparison;
@group(0) @binding(6) var colors: texture_2d_array<f32>;
@group(0) @binding(7) var bumps: texture_2d_array<f32>;
@group(0) @binding(8) var roughs: texture_2d_array<f32>;
@group(0) @binding(9) var worn: texture_2d_array<f32>;
@group(0) @binding(10) var sky: texture_cube<f32>;
@group(0) @binding(11) var felt: texture_2d_array<f32>; // of what is worn: bumps, how rough, how much of a metal

@group(1) @binding(0) var sun_dark: texture_depth_2d_array;
@group(1) @binding(1) var lamp_dark: texture_depth_2d_array;
@group(1) @binding(2) var roof: texture_depth_2d;

struct V { @location(0) p: vec3f, @location(1) n: vec3f, @location(2) uv: vec2f, @location(3) c: vec4f };
// Taken where a thing covers the picture's point, so that no color runs out over its edge.
struct F {
  @builtin(position) at: vec4f, @location(0) @interpolate(perspective, centroid) w: vec3f, @location(1) @interpolate(perspective, centroid) n: vec3f, @location(2) @interpolate(perspective, centroid) uv: vec2f, @location(3) @interpolate(perspective, centroid) c: vec4f,
  @location(4) @interpolate(perspective, centroid) own: vec3f, @location(5) @interpolate(flat) i: u32, @location(6) @interpolate(perspective, centroid) on: vec3f,
};

fn place(p: vec3f, q: One) -> vec3f {
  let l = p * vec3f(q.x.w, q.y.w, q.z.w);
  return q.x.xyz * l.x + q.y.xyz * l.y + q.z.xyz * l.z + q.p.xyz;
}
@vertex fn vs(v: V, @builtin(instance_index) i: u32) -> F {
  let q = ones[i];
  var o: F;
  o.w = place(v.p, q);
  o.at = W.view * vec4f(o.w, 1.0);
  o.on = v.n;
  o.n = q.x.xyz * v.n.x + q.y.xyz * v.n.y + q.z.xyz * v.n.z;
  o.uv = v.uv;
  o.c = v.c * q.color;
  o.own = v.p * vec3f(q.x.w, q.y.w, q.z.w);
  o.i = i;
  return o;
}

// Shadows: only where something is, and leaves where their picture shows any.
@group(1) @binding(0) var<uniform> only: mat4x4f;
struct D { @builtin(position) at: vec4f, @location(0) uv: vec2f, @location(1) @interpolate(flat) layer: i32 };
@vertex fn vs_dark(@location(0) p: vec3f, @builtin(instance_index) i: u32) -> @builtin(position) vec4f {
  return only * vec4f(place(p, ones[i]), 1.0);
}
@vertex fn vs_leaf(@location(0) p: vec3f, @location(2) uv: vec2f, @builtin(instance_index) i: u32) -> D {
  let q = ones[i];
  return D(only * vec4f(place(p, q), 1.0), uv, i32(q.mat.y));
}
@fragment fn fs_leaf(d: D) {
  if (textureSample(worn, smooth_, d.uv, d.layer).a < 0.4) { discard; }
}
@vertex fn vs_soil(@location(0) p: vec3f) -> @builtin(position) vec4f { return only * vec4f(p, 1.0); }

fn sparkle(n: vec3f, v: vec3f, l: vec3f, rough: f32, f0: vec3f) -> vec3f {
  let h = normalize(v + l);
  let a = max(rough * rough, 0.02);
  let nh = max(dot(n, h), 0.0);
  let d = nh * nh * (a * a - 1.0) + 1.0;
  let k = a * 0.5;
  let nv = max(dot(n, v), 0.02);
  let nl = max(dot(n, l), 0.0);
  // Where a lamp hangs at the eye the two are one, and a hair more than 1 when they are rounded.
  let f = f0 + (1.0 - f0) * pow(clamp(1.0 - dot(h, v), 0.0, 1.0), 5.0);
  return f * a * a / (3.1416 * d * d) / (4.0 * (nv * (1.0 - k) + k) * (nl * (1.0 - k) + k));
}

fn face_of(d: vec3f) -> i32 {
  let a = abs(d);
  if (a.x >= a.y && a.x >= a.z) { return select(1, 0, d.x > 0.0); }
  if (a.y >= a.z) { return select(3, 2, d.y > 0.0); }
  return select(5, 4, d.z > 0.0);
}

fn lamp_seen(l: Lamp, w: vec3f, n: vec3f) -> f32 {
  if (l.more.x < 0.0) { return 1.0; }
  let gone = w + n * 0.12 - l.at.xyz;
  let layer = i32(l.more.x) + face_of(gone);
  let c = views[layer] * vec4f(gone + l.at.xyz, 1.0);
  let uv = c.xy / c.w * vec2f(0.5, -0.5) + 0.5;
  var s = 0.0;
  for (var x = -1; x <= 1; x++) { for (var y = -1; y <= 1; y++) {
    s += textureSampleCompareLevel(lamp_dark, shade, uv + vec2f(f32(x), f32(y)) * 0.0016, layer, c.z / c.w - 0.0002);
  } }
  return s / 9.0;
}

fn sun_seen(w: vec3f, n: vec3f) -> f32 {
  for (var k = 0; k < 3; k++) {
    let c = W.suns[k] * vec4f(w + n * (0.06 + 0.10 * f32(k * k)), 1.0);
    let uv = c.xy * vec2f(0.5, -0.5) + 0.5;
    if (any(uv != clamp(uv, vec2f(0.01), vec2f(0.99)))) { continue; }
    var s = 0.0;
    for (var x = -1; x <= 1; x++) { for (var y = -1; y <= 1; y++) {
      s += textureSampleCompareLevel(sun_dark, shade, uv + vec2f(f32(x), f32(y)) * W.reach.w, k, c.z - 0.0002);
    } }
    return s / 9.0;
  }
  return 1.0;
}

// How much of the sky a place sees, by what stands higher around it. Asking a picture for its size here stops the
// driver that draws without a graphics card (Mesa 25.2), so the size of `roof` stands in the text.
fn open(w: vec3f, n: vec3f) -> f32 {
  var hidden = 0.0;
  for (var i = 0; i < 16; i++) {
    let r = 0.4 + 0.85 * f32(i);
    let a = f32(i) * 2.39996;
    let q = w + n * 0.3 + vec3f(cos(a) * r, 0.0, sin(a) * r);
    let c = W.above * vec4f(q, 1.0);
    let uv = c.xy * vec2f(0.5, -0.5) + 0.5;
    if (any(uv != clamp(uv, vec2f(0.0), vec2f(1.0)))) { continue; }
    let top = textureLoad(roof, vec2i(uv * 1023.0), 0);
    let over = (c.z - top) * 600.0; // studs, as `above` reaches that deep
    hidden += clamp((over - 0.3) / (0.5 + r * 0.6), 0.0, 1.0);
  }
  return 1.0 - hidden / 16.0;
}

fn sky_at(way: vec3f, blur: f32) -> vec3f {
  return textureSampleLevel(sky, smooth_, vec3f(-way.x, way.y, way.z), blur).rgb;
}

// The air shines as bright as the sky behind it, in its own color.
fn air_light(way: vec3f) -> vec3f {
  let level = normalize(vec3f(way.x, max(way.y, 0.0) * 0.5 + 0.12, way.z));
  let bright = dot(sky_at(level, 7.0), vec3f(0.3, 0.59, 0.11));
  return W.air.rgb * W.tune[2].z * mix(0.35, bright, W.reach.z);
}

fn thick(far: f32) -> f32 {
  if (W.air.w <= 0.0) { return 0.0; }
  return 1.0 - exp(-pow(max(far * W.air.w * W.tune[2].x * 0.001, 0.0), W.tune[2].y));
}

fn lit(w: vec3f, up: vec3f, n: vec3f, v: vec3f, base: vec3f, rough: f32, metal: f32) -> vec3f {
  let f0 = mix(vec3f(0.04), base, metal);
  let matt = base * (1.0 - metal);
  let free = open(w, up);
  let held = mix(1.0, free, W.tune[3].x);
  var light = mix(W.inside.rgb * W.tune[0].y, W.outside.rgb * W.tune[0].z, held);
  light += sky_at(n, 8.0) * W.tune[0].w * W.more.z * held * W.reach.z;
  var c = matt * light;

  // How much of what is around it a rough thing mirrors: Karis's public fit.
  let nv = max(dot(n, v), 0.0);
  let turned = reflect(-v, n);
  let r = rough * vec4f(-1.0, -0.0275, -0.572, 0.022) + vec4f(1.0, 0.0425, 1.04, -0.04);
  let k = min(r.x * r.x, exp2(-9.28 * nv)) * r.x + r.y;
  let mirrored = max(f0 * (-1.04 * k + r.z) + 1.04 * k + r.w, vec3f(0.0));
  c += mirrored * sky_at(turned, rough * 8.0) * W.tune[1].z * W.more.w * held * W.reach.z;

  let nl = max(dot(n, W.way.xyz), 0.0);
  let part = i32(W.tune[4].w);
  if (part > 0) { // one part of the light alone, for whoever looks for what is wrong with the whole
    let sunny = nl * sun_seen(w, up);
    if (part == 1) { return matt; }
    if (part == 2) { return n; }
    if (part == 3) { return mirrored; }
    if (part == 4) { return vec3f(sunny, free, rough); }
    if (part == 5) { return sparkle(n, v, W.way.xyz, rough, f0) * sunny; }
    if (part == 6) { return sky_at(n, 8.0); }
    if (part == 7) { return sky_at(turned, rough * 8.0); }
    if (part == 8) { return vec3f(length(W.eye.xyz - w), dot(-v, vec3f(0.0, 1.0, 0.0)), dot(-v, W.way.xyz)); }
    if (part == 9) { return air_light(-v) / W.tune[2].z; }
    return up;
  }
  if (nl > 0.0 && W.sun.w > 0.0) {
    let got = W.sun.rgb * W.tune[0].x * nl * sun_seen(w, up);
    c += got * (matt + sparkle(n, v, W.way.xyz, rough, f0) * W.tune[1].w);
  }
  for (var i = 0; i < i32(W.eye.w); i++) {
    let l = lamps[i];
    let d = l.at.xyz - w;
    let r = length(d);
    if (r >= l.at.w) { continue; }
    let way = d / r;
    let facing = max(dot(n, way), 0.0);
    if (facing <= 0.0) { continue; }
    let share = r / l.at.w;
    var fall = pow(1.0 - share * share, 2.0) / (1.0 + 6.0 * share * share);
    if (l.way.w > -1.0) { fall *= smoothstep(l.way.w, mix(l.way.w, 1.0, 0.25), dot(-way, l.way.xyz)); }
    if (fall <= 0.001) { continue; }
    let got = l.color.rgb * l.color.w * W.tune[3].y * fall * facing * lamp_seen(l, w, up);
    c += got * (matt + sparkle(n, v, way, rough, f0));
  }
  return c;
}

fn through_air(c: vec3f, far: f32, way: vec3f) -> vec3f {
  if (W.tune[4].w > 0.0) { return c; }
  let seen = mix(c, air_light(way), thick(far));
  return mix(seen, W.fog.rgb, clamp((far - W.reach.x) / max(W.reach.y - W.reach.x, 1.0), 0.0, 1.0) * select(0.0, 1.0, W.air.w <= 0.0));
}

fn dice(p: vec2f) -> vec2f {
  return fract(sin(vec2f(dot(p, vec2f(127.1, 311.7)), dot(p, vec2f(269.5, 183.3)))) * 43758.5453);
}

struct Grain { color: vec3f, bump: vec3f, rough: f32 };

// A material's pictures at a place. One that may not be seen to repeat is laid in pieces, each of them shifted.
fn grain(uv: vec2f, dx: vec2f, dy: vec2f, layer: i32, pieces: bool) -> Grain {
  if (!pieces) {
    return Grain(
      textureSampleGrad(colors, smooth_, uv, layer, dx, dy).rgb,
      textureSampleGrad(bumps, smooth_, uv, layer, dx, dy).xyz * 2.0 - 1.0,
      textureSampleGrad(roughs, smooth_, uv, layer, dx, dy).r,
    );
  }
  let on = uv * 1.6;
  let slanted = vec2f(on.x - 0.57735 * on.y, 1.1547 * on.y);
  let cell = floor(slanted);
  let f = fract(slanted);
  var spots: array<vec2f, 3>;
  var share: vec3f;
  if (f.x + f.y < 1.0) {
    spots = array(cell, cell + vec2f(1.0, 0.0), cell + vec2f(0.0, 1.0));
    share = vec3f(1.0 - f.x - f.y, f.x, f.y);
  } else {
    spots = array(cell + 1.0, cell + vec2f(0.0, 1.0), cell + vec2f(1.0, 0.0));
    share = vec3f(f.x + f.y - 1.0, 1.0 - f.x, 1.0 - f.y);
  }
  share = pow(share, vec3f(6.0));
  share /= share.x + share.y + share.z;
  var g = Grain(vec3f(0.0), vec3f(0.0), 0.0);
  for (var k = 0; k < 3; k++) {
    if (share[k] < 0.02) { continue; }
    let at = uv + dice(spots[k]);
    g.color += share[k] * textureSampleGrad(colors, smooth_, at, layer, dx, dy).rgb;
    g.bump += share[k] * (textureSampleGrad(bumps, smooth_, at, layer, dx, dy).xyz * 2.0 - 1.0);
    g.rough += share[k] * textureSampleGrad(roughs, smooth_, at, layer, dx, dy).r;
  }
  return g;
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

@fragment fn fs(f: F, @builtin(front_facing) front: bool) -> @location(0) vec4f {
  let q = ones[f.i];
  let to_eye = W.eye.xyz - f.w;
  let far = length(to_eye);
  let v = to_eye / far;
  var up = normalize(f.n);
  var base = f.c.rgb;
  var rough = q.mat.w;
  var metal = 0.0;
  let kind = i32(q.mat.x);
  var side = 1.0;
  var shown = f.c.a;
  if (dot(up, v) < 0.0 && !front) { side = -1.0; }
  var n = up;
  if (kind == 1 || kind == 4) { // a material of our own, laid on from the side that each face looks to
    let a = abs(f.on);
    var uv: vec2f; var t: vec3f; var b: vec3f;
    if (a.x >= a.y && a.x >= a.z) { uv = f.own.zy; t = q.z.xyz; b = q.y.xyz; }
    else if (a.y >= a.z) { uv = f.own.xz; t = q.x.xyz; b = q.z.xyz; }
    else { uv = f.own.xy; t = q.x.xyz; b = q.y.xyz; }
    uv = uv / q.mat.z * vec2f(1.0, -1.0);
    let g = grain(uv, dpdx(uv), dpdy(uv), i32(q.mat.y), kind == 4);
    base *= g.color;
    rough = g.rough;
    n = leaned(up, t, b, g.bump.xy);
  } else if (kind == 2) {
    let t = textureSample(worn, smooth_, f.uv, i32(q.mat.y));
    // The smaller a picture is shown, the thinner its leaves would get.
    let small = log2(max(max(length(dpdx(f.uv)), length(dpdy(f.uv))) * 1024.0, 1.0));
    let there = smoothstep(0.15, 0.6, t.a * (1.0 + 0.25 * small));
    if (there < 0.05) { discard; }
    shown *= there;
    base *= t.rgb;
    if (q.mat.z > 0.5) {
      let g = textureSample(felt, smooth_, f.uv, i32(q.mat.z) - 1);
      rough = g.b;
      metal = g.a;
      n = bumped(up, f.w, f.uv, g.rg * 2.0 - 1.0);
    }
  } else if (kind == 3) {
    return vec4f(through_air(f.c.rgb * W.tune[3].z, far, -v), f.c.a);
  }
  up *= side;
  n *= side;
  var c = lit(f.w, up, n, v, base, rough, metal);
  c = mix(c, sky_at(reflect(-v, n), 2.0) * W.reach.z, q.p.w);
  return vec4f(through_air(c, far, -v), shown);
}

// What flies. No shadow falls on it, on Roblox either: the sun lights smoke in a barn too. What it adds to the picture and
// what it hides are apart, since a flash only adds.
@fragment fn fs_flying(f: F) -> @location(0) vec4f {
  let q = ones[f.i];
  let to_eye = W.eye.xyz - f.w;
  let far = length(to_eye);
  let t = textureSample(worn, smooth_, f.uv, i32(q.mat.y));
  let shown = t.a * f.c.a;
  if (shown < 0.002) { discard; }
  var light = W.outside.rgb * W.tune[0].z + sky_at(vec3f(0.0, 1.0, 0.0), 8.0) * W.tune[0].w * W.more.z * W.reach.z;
  light += W.sun.rgb * W.tune[0].x * 0.5;
  for (var i = 0; i < i32(W.eye.w); i++) {
    let l = lamps[i];
    let share = length(l.at.xyz - f.w) / l.at.w;
    if (share < 1.0) { light += l.color.rgb * l.color.w * W.tune[3].y * pow(1.0 - share * share, 2.0) / (1.0 + 6.0 * share * share); }
  }
  let c = t.rgb * f.c.rgb * mix(vec3f(q.p.w), light, q.mat.w);
  let hides = 1.0 - q.mat.z;
  return vec4f(mix(c, air_light(-to_eye / far) * hides, thick(far)) * shown, shown * hides);
}

// The ground, whose corners are each of a material of their own.
struct G {
  @builtin(position) at: vec4f, @location(0) @interpolate(perspective, centroid) w: vec3f, @location(1) @interpolate(perspective, centroid) n: vec3f, @location(2) @interpolate(perspective, centroid) share: vec3f,
  @location(3) @interpolate(flat) layer: vec3i, @location(4) @interpolate(flat) studs: vec3f, @location(5) @interpolate(flat) a: vec3f, @location(6) @interpolate(flat) b: vec3f, @location(7) @interpolate(flat) c: vec3f,
};
@vertex fn vs_ground(@location(0) p: vec3f, @location(1) n: vec3f, @location(2) share: vec3f, @location(3) layer: vec3i, @location(4) studs: vec3f, @location(5) a: vec3f, @location(6) b: vec3f, @location(7) c: vec3f) -> G {
  return G(W.view * vec4f(p, 1.0), p, n, share, layer, studs, a, b, c);
}
@fragment fn fs_ground(f: G) -> @location(0) vec4f {
  let to_eye = W.eye.xyz - f.w;
  let far = length(to_eye);
  let v = to_eye / far;
  let up = normalize(f.n);
  let a = abs(up);
  var uv = f.w.xz; var t = vec3f(1.0, 0.0, 0.0); var b = vec3f(0.0, 0.0, 1.0);
  let dx = dpdx(f.w); let dy = dpdy(f.w);
  var ux = dx.xz; var uy = dy.xz;
  if (a.y < 0.6) {
    if (a.x > a.z) { uv = f.w.zy; ux = dx.zy; uy = dy.zy; t = vec3f(0.0, 0.0, 1.0); b = vec3f(0.0, 1.0, 0.0); }
    else { uv = f.w.xy; ux = dx.xy; uy = dy.xy; b = vec3f(0.0, 1.0, 0.0); }
  }
  var g = Grain(vec3f(0.0), vec3f(0.0), 0.0);
  var sum = 0.0;
  // Each material wears its own color up to the border, which is a sharp one on Roblox.
  let colors = array(f.a, f.b, f.c);
  for (var k = 0; k < 3; k++) {
    var share = f.share[k];
    var tint = f.share[k] * colors[k];
    for (var j = 0; j < 3; j++) {
      if (j == k || f.layer[j] != f.layer[k]) { continue; }
      if (j < k) { share = 0.0; break; }
      share += f.share[j]; tint += f.share[j] * colors[j];
    }
    if (share < 0.01) { continue; }
    tint /= share;
    let s = 1.0 / f.studs[k];
    let one = grain(uv * s, ux * s * W.tune[4].z, uy * s * W.tune[4].z, abs(f.layer[k]) - 1, f.layer[k] < 0);
    share = pow(share, W.tune[4].x) * (W.tune[4].y + dot(one.color, vec3f(0.6)));
    g.color += share * one.color * tint; g.bump += share * one.bump; g.rough += share * one.rough; sum += share;
  }
  let base = g.color / sum * W.tune[1].y;
  let bump = g.bump / sum;
  let n = leaned(up, t, b, bump.xy);
  return vec4f(through_air(lit(f.w, up, n, v, base, g.rough / sum, 0.0), far, -v), 1.0);
}

// Whose a dot is: the thing's number, or for the ground its strongest layer's.
@fragment fn fs_whose(f: F) -> @location(0) u32 {
  let q = ones[f.i];
  let there = textureSample(worn, smooth_, f.uv, i32(q.mat.y)).a;
  if (f.c.a < 0.5 || (i32(q.mat.x) == 2 && there < 0.3)) { discard; }
  return f.i + 1u;
}
@fragment fn fs_whose_ground(f: G) -> @location(0) u32 {
  var k = 0;
  if (f.share.y > f.share.x) { k = 1; }
  if (f.share.z > f.share[k]) { k = 2; }
  return (1u << 30u) + u32(abs(f.layer[k]));
}

struct S { @builtin(position) at: vec4f, @location(0) on: vec2f };
@vertex fn vs_all(@builtin(vertex_index) i: u32) -> S {
  let p = vec2f(f32(i & 1u) * 4.0 - 1.0, f32(i >> 1u) * 4.0 - 1.0);
  return S(vec4f(p, 1.0, 1.0), p);
}
@fragment fn fs_sky(s: S) -> @location(0) vec4f {
  let p = W.back * vec4f(s.on, 1.0, 1.0);
  let way = normalize(p.xyz / p.w - W.eye.xyz);
  if (W.reach.z == 0.0) { return vec4f(W.fog.rgb, 1.0); }
  var c = sky_at(way, 0.0) * W.tune[1].x;
  if (W.air.w > 0.0) {
    let low = exp(-max(way.y, 0.0) * W.tune[2].w / max(W.decay.w, 0.01));
    c = mix(c, air_light(way), low * (1.0 - W.more.x * W.tune[3].w));
  }
  return vec4f(c, 1.0);
}
