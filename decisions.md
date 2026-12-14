# Decisions

Every choice about Rivet, one entry each, newest last. Claude makes them; the owner overrules any of them at any time. Each says what changed, with the code before and after, why in one line, and how hard it is to undo.

```
2026-12-13  The compiler is written in Rust, with no dependencies
  before:  no compiler
  after:   compiler/: `cargo build` gives the `rivet` command; Rust 1.100.1 in rust-toolchain.toml
  why:     fast, no collector pauses, builds in seconds, and compiles to WebAssembly for game 2's playground.
  undo:    hard after game 1

2026-12-13  Stand-in forms carry the walking skeleton until the syntax map
  before:  no forms
  after:   let coins = 40
           print(coins + 2)
  why:     the pipe needs one program before the map picks forms; these are the fewest that reach every stage.
  undo:    by design, at the syntax map

2026-12-13  A project is a folder with main.rivet, which runs on the server
  before:  nothing
  after:   examples/hello/main.rivet  →  examples/hello/build/place.rbxl
  why:     the least that builds a place; game 1 adds the client and modules.
  undo:    easy

2026-12-13  The program is a ModuleScript, and a Script starts it
  before:  nothing
  after:   ServerScriptService.Rivet.main   ModuleScript, the Luau, ends `return nil`
           ServerScriptService.Rivet.start  Script: require(script.Parent.main)
  why:     Open Cloud tasks start no scripts, so they require the module; Studio and live servers start it through the Script.
  undo:    easy

2026-12-13  Rojo 7.7.1 stands in for building the place
  before:  nothing
  after:   rivet place examples/hello  →  build/standin-rojo.project.json, then rojo build
  why:     Rivet writes no place files yet; 7.7.1 is the first Rojo that saves Content properties (platform/log.md, 2026-11-04).
  undo:    easy: replace compiler/src/standin/rojo.rs

2026-12-13  Two optimization levels, and every case runs at both
  before:  nothing
  after:   rivet run main.rivet -O0    rivet run main.rivet    (-O1, the default)
  why:     hard limit 1 is checked on every case, not trusted: both levels must print the same.
  undo:    easy

2026-12-13  The line map is a JSON file beside each module
  before:  nothing
  after:   build/luau/main.luau.map   {"version":1,"source":"main.rivet","lines":[0,3,0]}
  why:     errors name the Rivet line without the Luau keeping the Rivet's layout, on Roblox and off it.
  undo:    easy

2026-12-13  Real Roblox runs use a saved place version and a Luau execution task
  before:  nothing
  after:   python3 tools/roblox-run.py examples/hello
  why:     saved, not published, so players never meet a test build; the task runs in exactly the version uploaded.
  undo:    easy
2026-12-13  Blocks are braces: family B of the syntax map
  before:  the stand-in forms, which have no blocks
  after:   fn kind_for(roll: int) -> Kind {
               if roll <= 20 { RARE } else { COMMON }
           }
  why:     braces nest the same way in `if`, closures and screens, so a block can sit in an expression; A spends then/do/end and loses ranges and explicit generics, C loses blocks in expressions and mistakes in whitespace (syntax-map/README.md).
  undo:    hard after game 1

2026-12-13  A line is a statement
  before:  the stand-in's one statement a line, which never continues
  after:   let names = players
               .filter(|p| p.Alive)
           let total = base +
               bonus
  why:     no semicolons; a line continues only where it plainly cannot end: after an operator or comma, inside ( ) or [ ], or before a line that starts with . ?. and or ?? else.
  undo:    medium

2026-12-13  Comments start with --
  before:  no comments
  after:   let FIELD = 48   -- in studs
  why:     what Roblox developers write already, and it leaves // for floor division.
  undo:    easy

2026-12-13  let names a value that never changes; var one that can
  before:  let coins = 40
  after:   let speed = 16
           var coins = 0
           coins += 1
  why:     the common case is the shorter word, and changing a `let` is a compile error.
  undo:    easy

2026-12-13  Functions are fn, and a block's last line is its value
  before:  no functions
  after:   fn add(a: int, b: int) -> int {
               a + b
           }
  why:     short to type, and an `if` or `match` gives its value the same way a function does.
  undo:    medium

2026-12-13  Generics take square brackets
  before:  no generics
  after:   fn first[T](items: [T]) -> T? { items[1] }
           let one = first[int]([1, 2])
  why:     `<` is a comparison, which is how Luau ended up with f<<T>>(); `[` after a name never is (lessons.md, 7).
  undo:    medium

2026-12-13  Records and Instances are made like calls, with named values
  before:  local coin = Instance.new("Part")  coin.Name = "Coin"  coin.Parent = workspace
  after:   let coin = Part(Name: "Coin", Anchored: true, Parent: workspace)
           let common = Kind(value: 1, size: 2.5)
  why:     one form for structs, Roblox's types and Instances (pain 40), and `{` stays a block.
  undo:    medium

2026-12-13  Lists and maps are in square brackets
  before:  {1, 2}   {Ana = 9}   {}
  after:   [1, 2]   ["Ana": 9]   [:]
  why:     a list and a map look different (pain 6), and `{` stays a block.
  undo:    medium

2026-12-13  Methods are called with a dot
  before:  part:Destroy()   Players:GetPlayers()
  after:   part.Destroy()   Players.GetPlayers()
  why:     the compiler knows which is a method, so `:` against `.` stops being a bug (pain 5).
  undo:    easy

2026-12-13  Optional values are T?, with ?. ?? and !
  before:  local head = character and character:FindFirstChild("Head")
  after:   let head = character?.FindFirstChild("Head")
           let player = Players.GetPlayerFromCharacter(model) ?? return
  why:     every nil is in a type and handled where it appears (pains 1 and 19); `?? return` ends a nil chain in one line.
  undo:    medium

2026-12-13  Every string can hold {values}, and + joins strings
  before:  `coins: {coins}` (Luau's backticks)   "a" .. b
  after:   "coins: {coins}"   "a" + b
  why:     one kind of string; `\{` writes a brace, and `..` is free for ranges.
  undo:    easy

2026-12-13  Words for logic, != for unequal, ^ for powers, // for floor division
  before:  a ~= b
  after:   a != b and not c   x ^ 2   7 // 2
  why:     `~=` reads as "about equal" to everyone who did not learn Lua first; the rest is Luau's.
  undo:    easy

2026-12-13  Ranges are a..b, with both ends in
  before:  for i = 1, 10 do
  after:   for i in 1..10 { }
  why:     Roblox counts from 1, so 1..n covers a list; one loop, `for x in`, walks lists, maps and ranges.
  undo:    easy

2026-12-13  A case is Goal.Walking, or .Walking where its type is known; a pattern names it alone
  before:  "Walking" as a string   Enum.Material.Neon
  after:   enemy.goal = .Walking
           Material: .Neon
           match goal { Walking => walk(enemy) }
  why:     short where the type already says which enum, and a pattern always knows it (pain 4).
  undo:    easy

2026-12-13  Events, timers and tests are a call followed by a block
  before:  coin.Touched:Connect(function(hit) ... end)   task.delay(5, function() ... end)
  after:   on coin.Touched |hit| { ... }   after(5) { ... }   test("...") { ... }
  why:     the commonest nesting in game code reads as a block, and the compiler can tie each handler's cleanup to its owner (pain 18).
  undo:    medium

2026-12-13  Game forms are words before a declaration; their options are @attributes
  before:  no game forms
  after:   server fn on_join(player: Player) { ... }
           @limit(per_second: 4)
           server remote fn buy(player: Player, item: Item) -> bool { ... }
           saved struct Progress { ... }   entity struct Enemy { ... }   tag struct Spinner: BasePart { ... }
  why:     each new game form reuses fn, struct or let, so none takes a word away from names: `remote` and `entity` stay usable as names.
  undo:    medium

2026-12-13  Rivet's grammar is bison's, with no conflict, and the parser must read exactly it
  before:  a hand-written parser, checked only by its own tests
  after:   compiler/grammar/rivet.y   bison -Wall -Werror (%expect 0)
           cargo test: bison's recognizer and the parser agree on 235,300 token lists
  why:     an LR grammar with no conflict has no ambiguity, and the check found three; every form inside every other prints and reads back the same.
  undo:    easy

2026-12-13  A block alone is a statement, not a value
  before:  let x = { let t = 5
               t * 2 }
           while queue.pop() ?? return { ... }   (return a block, or loop over one?)
  after:   {
               let temp = 5
               print(temp)
           }
           let x = if ready { 1 } else { 2 }
  why:     with blocks as values, `?? return {` read two ways; values come from if, match and functions.
  undo:    easy

2026-12-13  A function value's parameters have no defaults
  before:  let f = |x = 1| x + 1
  after:   let f = |x| x + 1
           fn f(x: int = 1) -> int { x + 1 }
  why:     `|x = a ?? return| ...` read two ways; a named fn keeps defaults, where they matter.
  undo:    easy

2026-12-13  fn() -> T? returns an optional; (fn() -> T)? is an optional function
  before:  let on_hit: fn() -> int? = nil   (read two ways)
  after:   let pick: fn() -> int? = first_free
           let on_hit: (fn(Part) -> ())? = nil
  why:     a return type reads to its end, like every other type; parentheses group a type.
  undo:    easy

2026-12-13  Real Roblox runs put Rivet's scripts into the test place as it is
  before:  roblox-run.py uploads build/place.rbxl as a new saved version, then runs it
  after:   roblox-run.py sends build/rivet.rbxm inside a Luau execution task, which
           puts the folder Rivet into ServerScriptService and requires main
  why:     an uploaded place replaces every setting the owner made in Studio; Rivet owns only its folder.
  undo:    easy

2026-12-14  Roblox's names and types come from Roblox's own API dump and docs
  before:  no Roblox names; any field read compiled
  after:   compiler/roblox/api.txt, written by tools/roblox-api.py from Studio 0.750's API dump and Creator Hub docs
           Part(Anchord: true)   error: Part has no `Anchord`, help: did you mean `Anchored`?
  why:     the same source Studio uses, regenerated each release; pains 2 and 3 go away for every Roblox name.
  undo:    easy

2026-12-14  An Instance read from a property or a method may be nil
  before:  local character = hit.Parent            -- Luau: an Instance, nil at run time
  after:   let character = hit.Parent as? Model ?? return
           let player = Players.GetPlayerFromCharacter(character) ?? return
  why:     Parent, FindFirstChild and GetPlayerFromCharacter all give nil in real games (pain 1); GetService never does, so it is not optional.
  undo:    medium: games add or drop their ?? lines

2026-12-14  A number written whole is an int, and an int goes wherever a number does
  before:  let coins = 40        -- number
  after:   let coins = 40        -- int; coins // 2 and coins % 2 are ints
           let speed = 2.5       -- number; coins / 2 and coins ^ 2 are numbers
           var n = 3
           n /= 2                error: this holds int, and this change gives number
  why:     counts, scores and indexes are whole, and the type keeps them whole; at run time both are Luau's one number, at no cost.
  undo:    medium

2026-12-14  and, or, not and if take a bool
  before:  if player then ... end                  -- Luau: nil and false both fail
  after:   if taken { return }
           let counter = counters[player] ?? return
           if 0 { }              error: expected bool, and this is int
  why:     a value that may be nil is handled with ?? or as?, where the compiler sees it; truthiness hid pain 1.
  undo:    easy

2026-12-14  The top level runs in order, so a line there calls only functions above it
  before:  print(ten())          -- Luau: ten is nil until its line runs
           fn ten() -> int { 10 }
  after:   error: `ten` is declared further down, and the top level runs in order
  why:     the game starts the way it reads; functions still call each other in any order.
  undo:    easy

2026-12-14  An Instance is made, then its properties are set in the order written, Parent last
  before:  local coin = Instance.new("Part")
           coin.Name = "Coin"
           coin.Parent = workspace
  after:   let coin = Part(Name: "Coin", Anchored: true, Parent: workspace)
  why:     Roblox's docs advise Parent last so a new object replicates once (Instance.yaml, creator-docs f1ece7c, 2026-12-12); written order keeps effects in order.
  undo:    easy

2026-12-14  as? checks an Instance's class, through IsA
  before:  if character and character:IsA("Model") then ... end
  after:   let character = hit.Parent as? Model ?? return
           base as? Model        error: Part is never Model
  why:     the commonest check in a Touched handler is one line, and a check that can never pass does not compile.
  undo:    easy

2026-12-14  A map named with let can still change its entries
  before:  (planned)
  after:   let counters: [Player: IntValue] = [:]
           counters[player] = counter
           counters.remove(player)
  why:     let fixes what the name holds, the same map; copying a map on each change would cost every write.
  undo:    medium

2026-12-14  Roblox methods take their values in order, without names
  before:  (none built)
  after:   workspace.FindFirstChild("Coin")
           workspace.FindFirstChild(name: "Coin")   error: `Workspace.FindFirstChild` takes its values in order, without names
  why:     Roblox's parameter names are not part of its API, and change without notice; Rivet's own functions keep named values for later.
  undo:    easy

2026-12-14  on is :Connect, after(n) is task.delay, and a struct is a Luau table
  before:  (none built)
  after:   on coin.Touched |hit| { ... }    →  coin.Touched:Connect(function(hit) ... end)
           after(5) { ... }                 →  task.delay(5, function() ... end)
           Kind(value: 1, color: c)         →  {value = 1, color = c, size = 2.5}
  why:     what careful hand-written Luau does; a field's default is filled where the struct is made, so reading it costs nothing.
  undo:    easy

2026-12-14  The Luau reads like careful hand-written Luau
  before:  score = score + 1
           local _1 = ages["Ana"]  if _1 == nil then _1 = 0 end
  after:   score += 1
           print(ages["Ana"] or 0)
           return if x == 0 then 0 else 1
  why:     x += v and a or b are used only where Luau gives the same result in the same order: or never where the value may be false, a local's += never when v can change it (Luau 0.750, Compiler.cpp compileStatCompoundAssign).
  undo:    easy

2026-12-14  Case tests compile a Roblox program with luau-compile, and real Roblox runs it
  before:  every case ran off Roblox
  after:   tests/cases/roblox-forms.rivet  →  .luau checked, and luau-compile --null passes at -O0 and -O1; no .out
  why:     off Roblox there is no workspace or Players; runs on real Roblox go through Open Cloud, once per game.
  undo:    easy
```
