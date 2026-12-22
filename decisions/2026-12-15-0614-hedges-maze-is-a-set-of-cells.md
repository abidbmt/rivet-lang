2026-12-15  Hedge's maze is a set of cells
  before:  pub struct Cell {
               x: int
               y: int
           }

           pub fn index(x: int, y: int) -> int {
               (y - 1) * SIZE + x
           }

           let open: [bool] = []

           for _ in 1..SIZE * SIZE {
               open.push(false)
           }

           open[index(at.x + way.x, at.y + way.y)] = true

           if is_open(open, x + way.x, y + way.y) {
  after:   pub value struct Cell {
               x: int
               y: int

               fn step(self, way: Cell) -> Cell {
                   Cell(x: self.x + way.x, y: self.y + way.y)
               }
           }

           let open = Set([Cell(x: MIDDLE, y: MIDDLE)])

           open.add(at.step(way))

           if open.has(cell.step(way)) {
  why:     docs/style.md since PR 159: a key of several parts is a `value struct`. The maze was a list of
           169 bools read through `index(x, y)`, and every test compared cells field by field; now a cell
           is its two numbers, `way[1] == Cell(x: MIDDLE, y: SIZE)`. `index` and `is_open` are gone.
           The cost: carving a maze is 275 µs interpreted, was 71 (`anvil bench examples/hedge`), since
           each `Cell(...)` is looked up in a pool by a packed string. It runs once a server. The
           gardener's way is 97 µs interpreted, was 70, and 60 native, was 97. "A value struct made for
           less" is under Start now.
  undo:    easy: hedge's rules, garden and gardener
