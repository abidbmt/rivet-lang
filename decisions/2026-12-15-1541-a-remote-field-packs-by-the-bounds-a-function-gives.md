2026-12-15  A remote's int field packs in the bytes its bounds need when a function gives its value, and an entity's field of the same name no longer hides them
  before:  -- examples/frontier/wire.rivet: x and z went as varints, and act too, since `unit.act = STILL` on the entity Unit made every struct's `act` unknown
           fn quarter(steps: int) -> int {
               math.clamp(steps // 16, 0, 2047)
           }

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

           -- the Luau Rivet wrote for each moving unit
           at = int(at, v11.x)
           at = int(at, v11.z)
           at = int(at, v11.face)
           at = int(at, v11.health)
           at = int(at, v11.act)
  after:   -- the same Rivet; the Luau Rivet writes
           buffer.writeu16(out, at, v11.x)
           buffer.writeu16(out, at + 2, v11.z)
           buffer.writeu8(out, at + 4, v11.face)
           buffer.writeu8(out, at + 5, v11.health)
           buffer.writeu8(out, at + 6, v11.act)
           at += 7
  why:     Frontier's players got 19.0 KB a second each from Rivet against 15.5 by hand; now 17.2, with no change to the game's code (compiler/src/ranges.rs, tests/cases/wire_bounds.rivet)
  undo:    easy: two rules in ranges.rs; nothing a game writes changes
