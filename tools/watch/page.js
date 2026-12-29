// The page that draws (draw.js). Everything here runs in the browser.
const WIDE = 1280, HIGH = 720;

// ---- shapes: each a list of corners, 8 numbers a corner: place, way it faces, place on its picture ----

function face(out, a, b, c, d) {
  const u = b.map((v, i) => v - a[i]), w = c.map((v, i) => v - a[i]);
  let n = [u[1] * w[2] - u[2] * w[1], u[2] * w[0] - u[0] * w[2], u[0] * w[1] - u[1] * w[0]];
  const long = Math.hypot(...n) || 1;
  n = n.map(v => v / long);
  for (const p of d ? [a, b, c, a, c, d] : [a, b, c]) out.push(...p, ...n, 0, 0);
}

function box() {
  const o = [], h = .5;
  face(o, [-h, -h, h], [h, -h, h], [h, h, h], [-h, h, h]); face(o, [h, -h, -h], [-h, -h, -h], [-h, h, -h], [h, h, -h]);
  face(o, [h, -h, h], [h, -h, -h], [h, h, -h], [h, h, h]); face(o, [-h, -h, -h], [-h, -h, h], [-h, h, h], [-h, h, -h]);
  face(o, [-h, h, h], [h, h, h], [h, h, -h], [-h, h, -h]); face(o, [-h, -h, -h], [h, -h, -h], [h, -h, h], [-h, -h, h]);
  return o;
}
// Full height at +Z, none at -Z.
function wedge() {
  const o = [], h = .5;
  face(o, [-h, -h, h], [h, -h, h], [h, h, h], [-h, h, h]); face(o, [-h, -h, -h], [h, -h, -h], [h, -h, h], [-h, -h, h]);
  face(o, [-h, -h, -h], [-h, h, h], [h, h, h], [h, -h, -h]); face(o, [h, -h, -h], [h, h, h], [h, -h, h]); face(o, [-h, -h, -h], [-h, -h, h], [-h, h, h]);
  return o;
}
function corner() {
  const o = [], h = .5, t = [h, h, -h];
  face(o, [-h, -h, -h], [h, -h, -h], [h, -h, h], [-h, -h, h]); face(o, [h, -h, h], [h, -h, -h], t); face(o, [h, -h, -h], [-h, -h, -h], t);
  face(o, [-h, -h, -h], [-h, -h, h], t); face(o, [-h, -h, h], [h, -h, h], t);
  return o;
}
function ball() {
  const o = [], N = 14, M = 8, at = (i, j) => { const a = i / N * 2 * Math.PI, b = j / M * Math.PI; return [Math.sin(b) * Math.cos(a) / 2, Math.cos(b) / 2, Math.sin(b) * Math.sin(a) / 2]; };
  for (let j = 0; j < M; j++) for (let i = 0; i < N; i++)
    for (const [x, y] of [[i, j], [i + 1, j], [i + 1, j + 1], [i, j], [i + 1, j + 1], [i, j + 1]]) { const p = at(x, y); o.push(...p, ...p.map(v => v * 2), 0, 0); }
  return o;
}
// A cylinder lies along X.
function cylinder() {
  const o = [], N = 20;
  for (let i = 0; i < N; i++) {
    const a = i / N * 2 * Math.PI, b = (i + 1) / N * 2 * Math.PI, p = [Math.cos(a), Math.sin(a)], q = [Math.cos(b), Math.sin(b)];
    for (const [x, r] of [[-.5, p], [.5, p], [.5, q], [-.5, p], [.5, q], [-.5, q]]) o.push(x, r[0] / 2, r[1] / 2, 0, r[0], r[1], 0, 0);
    face(o, [.5, 0, 0], [.5, p[0] / 2, p[1] / 2], [.5, q[0] / 2, q[1] / 2]); face(o, [-.5, 0, 0], [-.5, q[0] / 2, q[1] / 2], [-.5, p[0] / 2, p[1] / 2]);
  }
  return o;
}

// ---- the game's .glb files ----

const times = (a, b) => { const o = new Array(16).fill(0); for (let c = 0; c < 4; c++) for (let r = 0; r < 4; r++) for (let k = 0; k < 4; k++) o[c * 4 + r] += a[k * 4 + r] * b[c * 4 + k]; return o; };
const HALF = [-1, 0, 0, 0, 0, 1, 0, 0, 0, 0, -1, 0, 0, 0, 0, 1];

function local(n) {
  if (n.matrix) return n.matrix;
  const [x, y, z, w] = n.rotation || [0, 0, 0, 1], s = n.scale || [1, 1, 1], t = n.translation || [0, 0, 0];
  return [(1 - 2 * (y * y + z * z)) * s[0], 2 * (x * y + z * w) * s[0], 2 * (x * z - y * w) * s[0], 0, 2 * (x * y - z * w) * s[1], (1 - 2 * (x * x + z * z)) * s[1], 2 * (y * z + x * w) * s[1], 0,
    2 * (x * z + y * w) * s[2], 2 * (y * z - x * w) * s[2], (1 - 2 * (x * x + y * y)) * s[2], 0, ...t, 1];
}

// The turn of a place alone, as Roblox has it (compiler/src/assets/model.rs, `rigid`).
function turn(m) {
  const unit = a => { const l = Math.hypot(...a) || 1; return a.map(v => v / l); };
  const x = unit([m[0], m[1], m[2]]), yy = [m[4], m[5], m[6]], d = x[0] * yy[0] + x[1] * yy[1] + x[2] * yy[2];
  const y = unit(yy.map((v, i) => v - x[i] * d));
  return [x, y, [x[1] * y[2] - x[2] * y[1], x[2] * y[0] - x[0] * y[2], x[0] * y[1] - x[1] * y[0]]];
}

// Every mesh part of a file, by the names above it and which of those with the same names it is, as `seen-files.luau`
// marks them. Each is one box wide, high and deep, since a part says how big it is.
async function read_glb(url, model, shapes, pictures) {
  const data = await (await fetch(url)).arrayBuffer(), view = new DataView(data);
  const long = view.getUint32(12, true), j = JSON.parse(new TextDecoder().decode(new Uint8Array(data, 20, long))), at = 28 + long;
  const KINDS = {5120: Int8Array, 5121: Uint8Array, 5122: Int16Array, 5123: Uint16Array, 5125: Uint32Array, 5126: Float32Array};
  const most = {5120: 127, 5121: 255, 5122: 32767, 5123: 65535}, wide = {SCALAR: 1, VEC2: 2, VEC3: 3, VEC4: 4, MAT4: 16};
  const numbers = k => {
    const a = j.accessors[k], v = j.bufferViews[a.bufferView], K = KINDS[a.componentType], n = wide[a.type], size = K.BYTES_PER_ELEMENT;
    const step = v.byteStride || size * n, out = new Float64Array(a.count * n), start = at + (v.byteOffset || 0) + (a.byteOffset || 0);
    const read = {5120: 'getInt8', 5121: 'getUint8', 5122: 'getInt16', 5123: 'getUint16', 5125: 'getUint32', 5126: 'getFloat32'}[a.componentType];
    for (let i = 0; i < a.count; i++) for (let c = 0; c < n; c++) out[i * n + c] = view[read](start + i * step + c * size, true) / (a.normalized ? most[a.componentType] : 1);
    return out;
  };
  const picture_of = k => {
    const m = k === undefined ? null : j.materials[k], p = m && m.pbrMetallicRoughness || {}, t = p.baseColorTexture;
    if (!t) return null;
    const source = j.textures[t.index].source, name = model + '#' + source;
    if (!pictures[name]) {
      const image = j.images[source], v = j.bufferViews[image.bufferView];
      pictures[name] = createImageBitmap(new Blob([new Uint8Array(data, at + (v.byteOffset || 0), v.byteLength)], {type: image.mimeType}));
    }
    return name;
  };
  const shows = i => j.nodes[i].mesh !== undefined || (j.nodes[i].children || []).some(shows);
  const count = {};
  const add = (name, world, prim) => {
    if ((prim.mode ?? 4) !== 4) return;
    count[name] = (count[name] || 0) + 1;
    const place = numbers(prim.attributes.POSITION), facing = prim.attributes.NORMAL !== undefined ? numbers(prim.attributes.NORMAL) : null;
    const uv = prim.attributes.TEXCOORD_0 !== undefined ? numbers(prim.attributes.TEXCOORD_0) : null, own = times(times(HALF, world), HALF), axes = turn(own), all = times(HALF, world);
    const n = place.length / 3, p = new Float32Array(n * 3), f = new Float32Array(n * 3), low = [1e9, 1e9, 1e9], top = [-1e9, -1e9, -1e9];
    const put = (m, from, to, i) => {
      const [x, y, z] = [from[i * 3], from[i * 3 + 1], from[i * 3 + 2]], w = [0, 1, 2].map(r => m[r] * x + m[4 + r] * y + m[8 + r] * z);
      for (let a = 0; a < 3; a++) to[i * 3 + a] = axes[a][0] * w[0] + axes[a][1] * w[1] + axes[a][2] * w[2];
    };
    for (let i = 0; i < n; i++) { put(all, place, p, i); if (facing) put(all, facing, f, i); for (let a = 0; a < 3; a++) { low[a] = Math.min(low[a], p[i * 3 + a]); top[a] = Math.max(top[a], p[i * 3 + a]); } }
    const order = prim.indices !== undefined ? numbers(prim.indices) : Array.from({length: n}, (_, i) => i), out = [], size = low.map((v, a) => Math.max(top[a] - v, 1e-6));
    for (let t = 0; t + 2 < order.length; t += 3) for (const i of [order[t], order[t + 1], order[t + 2]]) {
      const l = Math.hypot(f[i * 3], f[i * 3 + 1], f[i * 3 + 2]) || 1;
      // The page undoes the part's size on the way a corner faces.
      out.push(...[0, 1, 2].map(a => (p[i * 3 + a] - (low[a] + top[a]) / 2) / size[a]), ...(facing ? [0, 1, 2].map(a => f[i * 3 + a] / l * size[a]) : [0, size[1], 0]), uv ? uv[i * 2] : 0, uv ? uv[i * 2 + 1] : 0);
    }
    const m = prim.material === undefined ? {} : j.materials[prim.material], cut = m.alphaMode === 'MASK' || m.alphaMode === 'BLEND';
    shapes[`${model}|${name}|${count[name]}`] = {corners: new Float32Array(out), picture: picture_of(prim.material), cut, two: !!m.doubleSided};
  };
  const walk = (i, above, up) => {
    const node = j.nodes[i], world = times(up, local(node)), name = above + node.name;
    if (node.mesh !== undefined) {
      const prims = j.meshes[node.mesh].primitives;
      if (prims.length === 1) add(name, world, prims[0]);
      else prims.forEach((q, k) => add(name + '/' + (q.material === undefined ? 'Part' + (k + 1) : j.materials[q.material].name), world, q));
    }
    for (const c of node.children || []) walk(c, name + '/', world);
  };
  let tops = j.scenes[j.scene || 0].nodes, world = [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1];
  while (tops.length === 1 && j.nodes[tops[0]].mesh === undefined && shows(tops[0]) && (j.nodes[tops[0]].children || []).length) {
    world = times(world, local(j.nodes[tops[0]]));
    tops = j.nodes[tops[0]].children;
  }
  for (const t of tops) walk(t, '', world);
}

// ---- the drawing ----

const VERTEX = `#version 300 es
in vec3 a; in vec3 n; in vec2 t; in vec3 ix, iy, iz, ip; in vec4 ic;
uniform mat4 view, sun; out vec3 w, at; out vec2 uv; out vec4 c, s;
void main() {
  vec3 p = ix * a.x + iy * a.y + iz * a.z + ip;
  vec3 q = vec3(length(ix), length(iy), length(iz));
  w = ix / q.x * (n.x / q.x) + iy / q.y * (n.y / q.y) + iz / q.z * (n.z / q.z);
  at = p; uv = t; c = ic; s = sun * vec4(p, 1.); gl_Position = view * vec4(p, 1.);
}`;
const PIXEL = `#version 300 es
precision highp float; precision highp sampler2DShadow;
in vec3 w, at; in vec2 uv; in vec4 c, s; uniform sampler2D skin; uniform sampler2DShadow dark; uniform vec3 way, eye, sky, light; uniform float has, cut; out vec4 o;
void main() {
  vec4 k = c; if (has > .5) { vec4 p = texture(skin, uv); if (cut > .5 && p.a < .5) discard; k.rgb *= p.rgb; }
  if (c.a < 0.) { o = vec4(k.rgb, 1. + c.a < .01 ? 1. : 1. + c.a); return; }
  vec3 n = normalize(w); if (dot(n, eye - at) < 0.) n = -n;
  vec3 q = s.xyz / s.w * .5 + .5; float lit = 1.;
  if (q.x > 0. && q.x < 1. && q.y > 0. && q.y < 1. && q.z < 1.) {
    float b = .0016; lit = 0.; for (int i = 0; i < 4; i++) lit += texture(dark, vec3(q.xy + (vec2(i & 1, i >> 1) - .5) / 1536., q.z - b)); lit *= .25; }
  float sunny = max(dot(n, way), 0.) * lit;
  vec3 l = light * sunny + mix(vec3(.30, .30, .32), vec3(.50, .54, .60), n.y * .5 + .5);
  float far = 1. - exp(-pow(distance(at, eye) / 4200., 2.));
  o = vec4(mix(k.rgb * l, sky, far), k.a);
}`;
const DEPTH = `#version 300 es
precision highp float; void main() {}`;

function painter() {
  const canvas = document.createElement('canvas');
  // Drawn a quarter smaller than shown: there is no graphics card here.
  canvas.width = WIDE * .75; canvas.height = HIGH * .75;
  const g = canvas.getContext('webgl2', {antialias: false, preserveDrawingBuffer: true, alpha: false});
  const program = (v, f) => {
    const p = g.createProgram();
    for (const [kind, text] of [[g.VERTEX_SHADER, v], [g.FRAGMENT_SHADER, f]]) {
      const s = g.createShader(kind); g.shaderSource(s, text); g.compileShader(s);
      if (!g.getShaderParameter(s, g.COMPILE_STATUS)) throw new Error(g.getShaderInfoLog(s));
      g.attachShader(p, s);
    }
    ['a', 'n', 't', 'ix', 'iy', 'iz', 'ip', 'ic'].forEach((name, i) => g.bindAttribLocation(p, i, name));
    g.linkProgram(p);
    const at = {};
    for (const u of ['view', 'sun', 'skin', 'dark', 'way', 'eye', 'sky', 'light', 'has', 'cut']) at[u] = g.getUniformLocation(p, u);
    return {p, at};
  };
  const look = program(VERTEX, PIXEL), shade = program(VERTEX, DEPTH);
  const SHADE = 1536, dark = g.createTexture(), frame = g.createFramebuffer();
  g.bindTexture(g.TEXTURE_2D, dark);
  g.texImage2D(g.TEXTURE_2D, 0, g.DEPTH_COMPONENT24, SHADE, SHADE, 0, g.DEPTH_COMPONENT, g.UNSIGNED_INT, null);
  for (const [k, v] of [[g.TEXTURE_COMPARE_MODE, g.COMPARE_REF_TO_TEXTURE], [g.TEXTURE_COMPARE_FUNC, g.LEQUAL], [g.TEXTURE_MIN_FILTER, g.LINEAR], [g.TEXTURE_MAG_FILTER, g.LINEAR]]) g.texParameteri(g.TEXTURE_2D, k, v);
  g.bindFramebuffer(g.FRAMEBUFFER, frame);
  g.framebufferTexture2D(g.FRAMEBUFFER, g.DEPTH_ATTACHMENT, g.TEXTURE_2D, dark, 0);
  g.bindFramebuffer(g.FRAMEBUFFER, null);
  const many = g.createBuffer(), made = {}, skins = {};
  return {canvas, g, look, shade, SHADE, dark, frame, many, made, skins};
}

function shape_of(P, name, shapes) {
  if (P.made[name]) return P.made[name];
  const {g} = P, s = shapes[name], vao = g.createVertexArray(), data = g.createBuffer();
  const corners = s.corners instanceof Float32Array ? s.corners : new Float32Array(s.corners);
  g.bindVertexArray(vao);
  g.bindBuffer(g.ARRAY_BUFFER, data);
  g.bufferData(g.ARRAY_BUFFER, corners, g.STATIC_DRAW);
  [[0, 3, 0], [1, 3, 12], [2, 2, 24]].forEach(([i, n, o]) => { g.enableVertexAttribArray(i); g.vertexAttribPointer(i, n, g.FLOAT, false, 32, o); });
  for (let i = 3; i < 8; i++) { g.enableVertexAttribArray(i); g.vertexAttribDivisor(i, 1); }
  return P.made[name] = {vao, count: corners.length / 8, picture: s.picture, cut: s.cut, two: s.two};
}

function skin_of(P, picture) {
  if (P.skins[picture]) return P.skins[picture];
  const {g} = P, t = g.createTexture();
  g.bindTexture(g.TEXTURE_2D, t);
  g.texImage2D(g.TEXTURE_2D, 0, g.RGBA, g.RGBA, g.UNSIGNED_BYTE, P.pictures[picture]);
  g.generateMipmap(g.TEXTURE_2D);
  return P.skins[picture] = t;
}

const minus = (a, b) => a.map((v, i) => v - b[i]), dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
const cross = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
const unit = a => { const l = Math.hypot(...a) || 1; return a.map(v => v / l); };
const seen_from = (r, u, b, p) => [r[0], u[0], b[0], 0, r[1], u[1], b[1], 0, r[2], u[2], b[2], 0, -dot(r, p), -dot(u, p), -dot(b, p), 1];

// Where the sun is by the clock, or the moon, and what light the hour gives. A guess, and not Roblox's.
function daylight(clock) {
  const a = (clock - 6) / 12 * Math.PI, night = Math.sin(a) < 0.08, up = Math.max(Math.abs(Math.sin(a)), .35);
  const way = unit([Math.cos(a) * .8 * (night ? -1 : 1) + .15, up, .45]);
  return night ? {way, light: [.28, .32, .42], sky: [.10, .12, .17], dim: .45} : {way, light: [.95, .9, .8], sky: [.64, .72, .80], dim: 1};
}

// How near the nearest thing is: the farther, the finer what lies on the ground is told from the ground.
function nearest(W, p) {
  let least = 60;
  for (const q of W.drawn()) {
    const o = minus(p, q.p), far = Math.hypot(...o) - Math.hypot(...q.s) / 2;
    if (far > least) continue;
    const at = [q.r, q.u, cross(q.r, q.u)].map((a, i) => Math.max(Math.abs(dot(o, a)) - q.s[i] / 2, 0));
    least = Math.min(least, Math.hypot(...at));
  }
  return Math.max(least * .6, .1);
}

function draw(P, W, shapes) {
  const {g} = P, C = W.camera, p = C.slice(0, 3), r = C.slice(3, 6), u = C.slice(6, 9), b = cross(r, u), day = daylight(W.clock);
  const f = 1 / Math.tan(C[9] * Math.PI / 360), near = nearest(W, p), far = 9000, ratio = WIDE / HIGH;
  const lens = [f / ratio, 0, 0, 0, 0, f, 0, 0, 0, 0, (far + near) / (near - far), -1, 0, 0, 2 * far * near / (near - far), 0];
  const view = times(lens, seen_from(r, u, b, p));
  // The shadows reach round what one looks at: the ground ahead, or so far as one stands above it.
  const ahead = b.map(v => -v), down = ahead[1] < -.15 ? Math.min(p[1] / -ahead[1], 700) : 60, middle = p.map((v, i) => v + ahead[i] * down), wide = Math.max(60, down * .95);
  const sr = unit(cross([0, 0, 1], day.way)), su = cross(day.way, sr), deep = wide * 2 + 300;
  const step = wide * 2 / P.SHADE, snap = v => Math.round(v / step) * step, mid = sr.map((v, i) => v * snap(dot(middle, sr)) + su[i] * snap(dot(middle, su)) + day.way[i] * dot(middle, day.way));
  const sun = times([1 / wide, 0, 0, 0, 0, 1 / wide, 0, 0, 0, 0, -1 / deep, 0, 0, 0, 0, 1], seen_from(sr, su, day.way, mid));
  const solid = new Map(), dark = new Map(), glass = [];
  for (const q of W.drawn()) {
    const o = [q.p[0] - p[0], q.p[1] - p[1], q.p[2] - p[2]], size = Math.hypot(...q.s) / 2, z = -dot(o, b);
    const hidden = z < -size || Math.abs(dot(o, r)) - size > (z + size) * ratio / f * 1.15 || Math.abs(dot(o, u)) - size > (z + size) / f * 1.15;
    const shades = q.casts !== false && q.clear < .5 && !q.neon && Math.hypot(...minus(q.p, middle)) < wide * 1.5 + size;
    if (hidden && !shades) continue;
    const z3 = cross(q.r, q.u), row = [...q.r.map(v => v * q.s[0]), ...q.u.map(v => v * q.s[1]), ...z3.map(v => v * q.s[2]), ...q.p, ...q.c, q.neon ? -(1 - q.clear) : 1 - q.clear];
    if (q.clear > .02) { if (!hidden) glass.push([z, q.shape, row]); continue; }
    for (const [list, wanted] of [[solid, !hidden], [dark, shades]]) if (wanted) {
      if (!list.has(q.shape)) list.set(q.shape, []);
      const rows = list.get(q.shape);
      for (const v of row) rows.push(v);
    }
  }
  const put = (name, rows) => {
    const s = shape_of(P, name, shapes);
    g.bindVertexArray(s.vao);
    g.bindBuffer(g.ARRAY_BUFFER, P.many);
    g.bufferData(g.ARRAY_BUFFER, new Float32Array(rows), g.STREAM_DRAW);
    [[3, 3, 0], [4, 3, 12], [5, 3, 24], [6, 3, 36], [7, 4, 48]].forEach(([i, n, o]) => g.vertexAttribPointer(i, n, g.FLOAT, false, 64, o));
    return s;
  };
  g.enable(g.DEPTH_TEST);
  g.disable(g.BLEND);
  g.useProgram(P.shade.p);
  g.bindFramebuffer(g.FRAMEBUFFER, P.frame);
  g.viewport(0, 0, P.SHADE, P.SHADE);
  g.clear(g.DEPTH_BUFFER_BIT);
  g.uniformMatrix4fv(P.shade.at.view, false, sun);
  for (const [name, rows] of dark) { const s = put(name, rows); g.drawArraysInstanced(g.TRIANGLES, 0, s.count, rows.length / 16); }
  g.bindFramebuffer(g.FRAMEBUFFER, null);
  g.viewport(0, 0, P.canvas.width, P.canvas.height);
  g.clearColor(...day.sky, 1);
  g.clear(g.COLOR_BUFFER_BIT | g.DEPTH_BUFFER_BIT);
  g.useProgram(P.look.p);
  const at = P.look.at;
  g.uniformMatrix4fv(at.view, false, view); g.uniformMatrix4fv(at.sun, false, sun);
  g.uniform3fv(at.way, day.way); g.uniform3fv(at.eye, p); g.uniform3fv(at.sky, day.sky); g.uniform3fv(at.light, day.light);
  g.uniform1i(at.skin, 0); g.uniform1i(at.dark, 1);
  g.activeTexture(g.TEXTURE1); g.bindTexture(g.TEXTURE_2D, P.dark); g.activeTexture(g.TEXTURE0);
  const show = (name, rows) => {
    const s = put(name, rows);
    g.uniform1f(at.has, s.picture ? 1 : 0); g.uniform1f(at.cut, s.cut ? 1 : 0);
    g.bindTexture(g.TEXTURE_2D, s.picture ? skin_of(P, s.picture) : null);
    // Roblox draws only the front of a mesh's triangles, unless its file asks for both.
    if (s.two === false) g.enable(g.CULL_FACE); else g.disable(g.CULL_FACE);
    g.drawArraysInstanced(g.TRIANGLES, 0, s.count, rows.length / 16);
  };
  for (const [name, rows] of solid) show(name, rows);
  g.enable(g.BLEND);
  g.blendFunc(g.SRC_ALPHA, g.ONE_MINUS_SRC_ALPHA);
  g.depthMask(false);
  for (const [, name, row] of glass.sort((x, y) => y[0] - x[0])) show(name, row);
  g.disable(g.CULL_FACE);
  g.depthMask(true);
}

// ---- the world as the record tells it ----

const USUAL = {Block: 'box', Brick: 'box', Ball: 'ball', Sphere: 'ball', Head: 'ball', Cylinder: 'cylinder', Wedge: 'wedge', WedgePart: 'wedge', CornerWedge: 'corner', CornerWedgePart: 'corner'};

// A shape the game made itself, as the record tells it: a triangle's three corners, and its colour, for which it gets a
// spot on a picture of all its colours. What wears the picture of a file's shape comes as that is kept: 8 numbers a corner.
function made_shape(said, wears) {
  const out = [], spots = new Map(), across = 32, picture = document.createElement('canvas'), h = picture.getContext('2d');
  picture.width = picture.height = across * 4;
  const spot_of = color => {
    const css = `rgb(${color.map(v => Math.round(v * 255)).join()})`;
    if (!spots.has(css) && spots.size < across * across) {
      h.fillStyle = css;
      h.fillRect(spots.size % across * 4, Math.floor(spots.size / across) * 4, 4, 4);
      spots.set(css, spots.size);
    }
    const n = spots.get(css) ?? 0;
    return [(n % across + .5) / across, (Math.floor(n / across) + .5) / across];
  };
  let plain = true;
  if (wears) {
    for (const one of said.split(',')) for (const v of one.split(' ')) out.push(+v);
    return {corners: new Float32Array(out), picture: wears.picture, cut: wears.cut, two: wears.two};
  }
  for (const one of said.split(',')) {
    const v = one.split(' ').map(Number), corners = [v.slice(0, 3), v.slice(3, 6), v.slice(6, 9)];
    if (v.length > 9) plain = false;
    const at = v.length > 9 ? spot_of(v.slice(9)) : [0, 0];
    for (const c of corners) out.push(...c, ...cross(minus(corners[1], corners[0]), minus(corners[2], corners[0])), ...at);
  }
  return {corners: new Float32Array(out), image: plain ? null : picture};
}

function world(shapes, pictures) {
  const parts = new Map(), W = {camera: null, clock: 14, screen: '', signs: [], lines: [], limbs: [], now: 0, stopped: '', wrong: []};
  const nine = (q, t) => { q.p = [t[0], t[1], t[2]]; q.r = [t[3], t[4], t[5]]; q.u = [t[6], t[7], t[8]]; };
  // A bar from one point to another.
  const bar = (a, b, wide, color, clear, shape, neon) => {
    const way = minus(b, a), long = Math.hypot(...way) || .001, r = way.map(v => v / long), u = unit(cross(Math.abs(r[1]) > .9 ? [1, 0, 0] : [0, 1, 0], r));
    return {p: a.map((v, i) => (v + b[i]) / 2), r, u, s: [long, wide, wide], c: color, clear, shape, neon};
  };
  W.read = line => {
    const f = line.split('\t');
    switch (f[0]) {
      case 'T': W.now = +f[1]; W.stopped = f[2] || ''; W.signs = []; W.lines = []; W.limbs = []; break;
      case 'C': W.camera = f[1].split(' ').map(Number); break;
      case 'D': W.clock = +f[1].split(' ')[0]; break;
      case '+': {
        const q = {s: f[3].split(' ').map(v => Math.max(+v, .001)), c: f[4].split(' ').map(Number), clear: +f[5], neon: f[8] === 'Neon' || f[8] === 'ForceField', name: f[9], casts: f[10] !== '0'};
        nine(q, f[2].split(' ').map(Number));
        q.shape = f[7] && shapes[f[7]] ? f[7] : USUAL[f[6]] || 'box';
        // On Roblox a material lies under these colours, and is about so dark.
        if (shapes[q.shape].image) q.c = [.5, .5, .5];
        parts.set(f[1], q);
        break;
      }
      case 'M': {
        const s = shapes[f[1]] = made_shape(f[2], f[3] && shapes[f[3]]);
        if (s.image) pictures[s.picture = f[1]] = s.image;
        break;
      }
      case '@': nine(parts.get(f[1]), f[2].split(' ').map(Number)); break;
      case '-': parts.delete(f[1]); break;
      case 'L': {
        // Its first color, and as clear as where one sees the most of it: a film shows no picture on it.
        const [a, b, wide] = f.slice(1, 4).map(one => one.split(' ').map(Number)), keys = one => one.split(',').map(key => key.split(' ').slice(1).map(Number));
        W.lines.push(bar(a.slice(0, 3), b.slice(0, 3), Math.max(wide[0], wide[1], .05), keys(f[4])[0], Math.min(...keys(f[5]).map(key => key[0]), .9), 'box', true)); break;
      }
      case 'K': {
        const color = f[1].split(' ').map(Number);
        for (const limb of f[2] ? f[2].split(',') : []) { const v = limb.split(' ').map(Number); W.limbs.push(bar(v.slice(0, 3), v.slice(3, 6), v[6] * 2, color, 0, 'cylinder')); W.limbs.push({p: v.slice(3, 6), r: [1, 0, 0], u: [0, 1, 0], s: [v[6] * 2, v[6] * 2, v[6] * 2], c: color, clear: 0, shape: 'ball'}); }
        for (const held of f[3] ? f[3].split(',') : []) { const v = held.split(' ').map(Number), q = {s: v.slice(9), c: [.13, .13, .14], clear: 0, shape: 'box'}; nine(q, v); W.limbs.push(q); }
        break;
      }
      case 'G': W.screen = f[1]; break;
      case 'B': W.signs.push({at: f[1].split(' ').map(Number), svg: f[3]}); break;
    }
  };
  W.drawn = function* () { yield* parts.values(); yield* W.limbs; yield* W.lines; };
  return W;
}

const known = new Map();
async function as_picture(svg) {
  let p = known.get(svg);
  if (!p) {
    const image = new Image();
    image.src = URL.createObjectURL(new Blob([svg], {type: 'image/svg+xml'}));
    p = image.decode().then(() => image, () => null);
    known.set(svg, p);
    if (known.size > 300) { const first = known.keys().next().value; known.get(first).then(i => i && URL.revokeObjectURL(i.src)); known.delete(first); }
  }
  return p;
}

// Draws the frames from `from` to before `to`, or of them those in `only`, and says of each how light it is, how much of
// it changed and, without the screen over it, how far its colours lie apart. The clock in the corner begins at `zero`.
async function film(models, from, to, only, zero = 0) {
  const shapes = {}, pictures = {};
  for (const [name, make] of Object.entries({box, ball, cylinder, wedge, corner})) shapes[name] = {corners: make()};
  for (const [name, url] of Object.entries(models)) await read_glb(url, name, shapes, pictures);
  const P = painter();
  P.pictures = {};
  for (const [name, picture] of Object.entries(pictures)) P.pictures[name] = await picture;
  const W = world(shapes, P.pictures), text = await (await fetch('/record')).text();
  const whole = document.createElement('canvas'), small = document.createElement('canvas');
  whole.width = WIDE; whole.height = HIGH; small.width = 64; small.height = 36;
  const h = whole.getContext('2d'), s = small.getContext('2d', {willReadFrequently: true}), out = [];
  let i = -1, start = 0, before = null;
  const finish = async () => {
    if (i < from || i >= to || only && !only.includes(i) || !W.camera) return;
    draw(P, W, shapes);
    const k = WIDE / W.camera[10], day = daylight(W.clock);
    h.drawImage(P.canvas, 0, 0, WIDE, HIGH);
    s.drawImage(P.canvas, 0, 0, 64, 36);
    const bare = s.getImageData(0, 0, 64, 36).data, mean = [0, 0, 0]; let spread = 0;
    for (let n = 0; n < bare.length; n++) if (n % 4 < 3) mean[n % 4] += bare[n] / 2304;
    for (let n = 0; n < bare.length; n++) if (n % 4 < 3) spread += Math.abs(bare[n] - mean[n % 4]);
    h.save(); h.scale(k, k);
    for (const one of W.signs.sort((a, b) => b.at[4] - a.at[4])) { const p = await as_picture(one.svg); if (p) h.drawImage(p, one.at[0], one.at[1], one.at[2], one.at[3]); }
    const screen = W.screen && await as_picture(W.screen);
    if (screen) h.drawImage(screen, 0, 0, W.camera[10], W.camera[11]);
    h.restore();
    s.drawImage(whole, 0, 0, 64, 36);
    const d = s.getImageData(0, 0, 64, 36).data; let light = 0, moved = 0;
    for (let n = 0; n < d.length; n += 4) { light += d[n] + d[n + 1] + d[n + 2]; if (before) moved += Math.abs(d[n] - before[n]) + Math.abs(d[n + 1] - before[n + 1]) + Math.abs(d[n + 2] - before[n + 2]); }
    out.push({i, t: W.now, light: light / 6912 / 255, spread: spread / 6912 / 255, moved: before ? moved / 6912 / 255 : 1});
    before = d;
    h.font = '600 13px sans-serif'; h.fillStyle = 'rgba(0,0,0,.55)'; h.fillRect(WIDE - 66, 0, 66, 20); h.fillStyle = '#fff'; h.fillText((W.now - zero).toFixed(1) + ' s', WIDE - 58, 15);
    await shot(i, whole.toDataURL('image/jpeg', .86));
  };
  while (start < text.length) {
    let end = text.indexOf('\n', start);
    if (end < 0) end = text.length;
    if (text.charCodeAt(start) === 84) { await finish(); i++; if (i >= to) break; }
    if (end > start) W.read(text.slice(start, end));
    start = end + 1;
  }
  await finish();
  return out;
}
