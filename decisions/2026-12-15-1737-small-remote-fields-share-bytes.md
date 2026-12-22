2026-12-15  Small fields next to each other in a remote's struct share bytes, as digits of one number
  before:  -- examples/frontier/wire.rivet, unchanged by this
           fn unit_move(unit: Unit) -> UnitMove {
               UnitMove(
                   id: unit.id,
                   x: quarter(unit.x),
                   z: quarter(unit.z),
                   face: unit.face % 16,
                   health: health_of(unit),
                   act: unit.act % 8,
               )
           }

           -- the Luau Rivet wrote for each moving unit: 7 bytes past the id
           buffer.writeu16(out, at, v12.x)
           buffer.writeu16(out, at + 2, v12.z)
           buffer.writeu8(out, at + 4, v12.face)
           buffer.writeu8(out, at + 5, v12.health)
           buffer.writeu8(out, at + 6, v12.act)
           at += 7
  after:   -- the same Rivet; the Luau Rivet writes: 5 bytes past the id
           local p14 = v12.x + v12.z * 2048 + v12.face * 4194304 + v12.health * 67108864 + v12.act * 6777995264
           buffer.writeu32(out, at, p14 % 4294967296)
           buffer.writeu8(out, at + 4, p14 // 4294967296)
           at += 5

           -- and what the server reads from a client, in tests/cases/wire.rivet
           local w13 = buffer.readu16(b, at + 15)

           if w13 >= 51712 then
               return false
           end

           local v8 = w13 % 16
           local v9 = w13 // 16 % 2 == 1
           local v11 = w13 // 64 % 101 - 50
  why:     limit 3: Frontier's players got 17.2 KB a second each against 15.4 by hand, which packs `face * 8 + act` in a byte; now 13.4. A run of bounded int fields, bools and enums without values is cut where the fewest bytes need, 1 to 6 (under 2^53, so every sum is exact): x and z share 3 bytes, Keep's round its stage and wave 1, Beacons' and Fray's lists a byte an item less. Bounds multiply rather than add bits: Lync's `bitfield` packs bools a bit each where its schema names one, and the bit buffers any width by hand, but three fields of 0 to 5 take one byte multiplied (216 values) and two in bits (9). A client's number must be below its digits' count, and a lone bounded field within its bounds, so a field the server reads holds only what the program puts there; before, a cheat's 200 in a field of 0 to 15 was taken. Checked on real Roblox: `python3 tests/roblox/run.py wire` sends each pack at its largest, one past it and random bytes.
  undo:    easy: wire.rs `field_shapes`, `Pack` and the bounds check of `Shape::Fixed`; nothing a game writes changes
