// Bends skins round their bones on the graphics card, as `bend` in bent.rs does on the processor: for a window, where sending
// each bent corner over took longer than all else of a picture.
struct Skin {
    lies: mat4x4f,
    turned: mat4x4f,
    first: u32, // its first corner among `made`
    count: u32,
    to: u32, // and among `bent`
    bone: u32, // its first bone
}
@group(0) @binding(0) var<uniform> skin: Skin;
@group(0) @binding(1) var<storage, read> made: array<u32>; // 18 numbers for each corner: where, facing, uv, color, bones, shares
@group(0) @binding(2) var<storage, read> bones: array<mat4x4f>;
@group(0) @binding(3) var<storage, read_write> bent: array<u32>; // 12 numbers for each corner, as `Corner` has them

fn three(at: u32) -> vec3f {
    return bitcast<vec3f>(vec3u(made[at], made[at + 1], made[at + 2]));
}

@compute @workgroup_size(64)
fn bend(@builtin(global_invocation_id) id: vec3u) {
    if id.x >= skin.count {
        return;
    }
    let start = (skin.first + id.x) * 18;
    let at = skin.lies * vec4f(three(start), 1.0);
    let up = skin.turned * vec4f(three(start + 3), 0.0);
    var to = vec3f(0.0);
    var faces = vec3f(0.0);
    var sum = 0.0;
    for (var k = 0u; k < 4; k++) {
        let share = bitcast<f32>(made[start + 14 + k]);
        if share > 0.0 {
            let by = (made[start + 12 + k / 2] >> (16 * (k % 2))) & 0xffff;
            let bone = bones[skin.bone + by];
            to += (bone * at).xyz * share;
            faces += (bone * up).xyz * share;
            sum += share;
        }
    }
    to /= max(sum, 1e-6);
    let long = length(faces);
    let way = select(vec3f(0.0, 1.0, 0.0), faces / long, long > 0.0);
    let out = (skin.to + id.x) * 12;
    for (var k = 0u; k < 3; k++) {
        bent[out + k] = bitcast<u32>(to[k]);
        bent[out + 3 + k] = bitcast<u32>(way[k]);
    }
    for (var k = 6u; k < 12; k++) {
        bent[out + k] = made[start + k];
    }
}
