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

2026-12-14  Lists: [a, b], counted from 1, and a read past either end stops
  before:  (planned)
  after:   let primes = [2, 3, 5, 7]
           let spots: [Vector3] = []
           print(primes[5])      error: no place 5 in a list of 4
           primes.push(11)  primes.len()  primes.clear()  primes.retain(|p| p > 2)
  why:     a game reads lists in its hottest loops, so a read gives T, not T?; the check is `list[i] or rivet_past_end(list, i)`, one test that never fires in a working game.
  undo:    medium

2026-12-14  A list cannot hold nil, and list[i] = v writes only a place that holds a value
  before:  (planned)
  after:   let parts: [Part?] = []     error: a list cannot hold nil, and this holds Part?
           primes[9] = 1               error at run time: no place 9 in a list of 4
  why:     a Luau table with a nil inside is no longer a list: # and ipairs stop early, the bug pain 6 names.
  undo:    medium

2026-12-14  Map literals: ["a": 1]
  before:  let prices: [string: int] = [:]
           prices["wall"] = 5
  after:   let prices = ["wall": 5, "turret": 20]
  why:     the same brackets as a map's type; [:] stays the empty map.
  undo:    easy

2026-12-14  A struct's fields can change, and a struct is shared
  before:  enemy.health -= 5     error: (planned)
  after:   let same = rare
           same.size += 1        rare.size changes too
  why:     a game's state is records that change every step; copying them would cost every write, and Luau tables are shared already.
  undo:    hard after game 2

2026-12-14  Enums, whose cases may hold values
  before:  (planned)
  after:   enum Goal {
               Walking
               Hitting(building: Building, next_swing: number)
               Stunned(until: number)
           }
           enemy.goal = .Hitting(building, next_swing: now + SWING)
           Goal.Stunned(until: 2)    Goal.Stunned(2)
  why:     an enemy is in one state at a time, and its data belongs to that state (pain 4); values go in order, names optional and checked.
  undo:    hard after game 2

2026-12-14  An enum is a string, or a table when any case holds values
  before:  (none)
  after:   enum Kind { Turret Wall }     →  "Turret"
           Goal.Hitting(b, 3)            →  {"Hitting", b, 3}
           Goal.Walking                  →  Goal_Walking, one frozen {"Walking"} for the file
  why:     strings compare in one step and read well in Studio; a case with values needs a table, and a case without shares one.
  undo:    easy: only the Luau changes

2026-12-14  == on an enum with values only compares with a case that holds none
  before:  (none)
  after:   if goal == .Walking { ... }
           if goal == other { ... }       error: two Goal values are compared with `match`
  why:     == on two cases with values would compare tables, never their values; a case without values is one shared table, so == on it is exact.
  undo:    easy

2026-12-14  match: every case covered, with bindings, guards and |
  before:  (planned)
  after:   match enemy.goal {
               Walking => walk(enemy)
               Hitting(building, next_swing) if now >= next_swing => hit(building)
               Hitting(_, _) => {}
               Stunned(until) => wait(until)
           }
           let reach = match tool { Sword => 4  Bow => 30 }
  why:     a missed case is an error at compile time ("this `match` misses `Hitting`, `Stunned`"); the Luau is an if chain on goal[1], and reads only the values an arm uses.
  undo:    medium

2026-12-14  if let
  before:  let age = ages["Ana"] ?? 0
  after:   if let building = grid[key_of(enemy.position)] {
               enemy.goal = .Hitting(building, next_swing: now + SWING)
           }
  why:     the common read-then-test on a map without a name left over outside; Luau: local building = grid[...] if building ~= nil then.
  undo:    easy

2026-12-14  Closures |x| x > 0, built first for retain
  before:  (planned)
  after:   enemies.retain(|enemy| enemy.health > 0)
  why:     game 2 removes dead enemies every step; retain with a literal closure is written as one loop in place, no function made.
  undo:    easy

2026-12-14  Strings hold values: "Wave {wave}"
  before:  "Wave " + wave       error: `+` joins two strings or adds two numbers, and these are string and int
  after:   show("Wave {wave} of {WAVES.len()}, base {base_health}")
           "\{literally}"
  why:     Luau's own `{}` strings, which Roblox developers write already; ints, numbers, strings and bools only, so a table never prints as its address.
  undo:    easy

2026-12-14  The top level is the server's; client { } and client let are each player's
  before:  every line ran on the server
  after:   client let message = TextLabel(Text: "Click to build")
           client {
               let player = Players.LocalPlayer ?? return
               ...
           }
           server fn reset() { ... }    client fn draw() { ... }
  why:     one file holds both sides, and the compiler says when a line uses a name from the other side (pains 14 and 15); a let of a plain value is on both.
  undo:    hard after game 2

2026-12-14  server remote fn and client remote fn
  before:  (planned)
  after:   server remote fn build(player: Player, kind: Kind, at: Vector3) { ... }
           build(.Turret, mouse.Hit.Position)        on a client
           say(player, "You can't build there")      on the server
           say.all("The base held!")
  why:     a remote is a function call on both sides, and the server checks every value's type before the body runs, and a remote's name is checked like any function's (pains 11 and 12); RemoteEvents in ReplicatedStorage.RivetRemotes, made by the server.
  undo:    medium

2026-12-14  saved struct: a player's data, loaded on join, saved on leave, every minute and on shutdown
  before:  (planned)
  after:   saved struct Progress {
               coins: int = 40
               best_wave: int = 0
           }
           let progress = Progress.of(player) ?? return
           on Progress.loaded |player, progress| { ... }
  why:     the DataStore code every game gets wrong (pain 21): three tries on load, fields checked against their types, a record that failed to load is never saved over. No session lock yet: two servers at once can lose a minute of coins.
  undo:    medium

2026-12-14  The client's part is a second module, in StarterPlayerScripts
  before:  ServerScriptService.Rivet.main and .start
  after:   + StarterPlayer.StarterPlayerScripts.Rivet.client   ModuleScript
           + StarterPlayer.StarterPlayerScripts.Rivet.start    LocalScript: require(script.Parent.client)
  why:     the same shape as the server's, so tests and Open Cloud runs require it the same way.
  undo:    easy

2026-12-14  A Vector3's Magnitude and Unit are written with Luau's vector library
  before:  offset.Magnitude              offset.Unit
  after:   vector.magnitude(offset)      vector.normalize(offset)
  why:     on Roblox 0.750 they give the same result for every value tried, zero, NaN and infinity included, and run 2.8 and 2.2 times faster (bench/wave-step/README.md).
  undo:    easy

2026-12-14  A function nothing above names is a local function
  before:  local step, fire
           function step(now, dt) ... end
  after:   local function step(now, dt) ... end
  why:     Luau inlines only local functions; the 50,000-enemy step went from 6.5 to 5.6 ms interpreted.
  undo:    easy

2026-12-14  Every module starts with --!optimize 2
  before:  -- Written by Rivet from main.rivet at -O1. ...
  after:   --!optimize 2
           -- Written by Rivet from main.rivet at -O1. ...
  why:     live games run at level 2 already, Studio's tests at 1 (platform/luau.md); this makes Studio inline and unroll as live games do. A helper that stops with an error takes `...`, so it is never inlined and the error still names the caller's line, on Roblox too.
  undo:    easy

2026-12-14  Game 2's speed bar is bench/wave-step/bar.luau
  before:  carried/bench/wave-step/bar.luau, the old Rivet's meaning
  after:   bench/wave-step: main.rivet, bar.luau (one list per field), bar-tables.luau (a table per enemy), one output
  why:     the bar has to do exactly what the game's step does; it does, since all three print the same world after 60 steps.
  undo:    easy

2026-12-14  A place is built into the owner's test place, as a template
  before:  rivet place examples/wave-defense       a plain baseplate from Rojo
  after:   python3 tools/roblox-template.py ~/.cache/rivet/template.rbxl
           rivet place examples/wave-defense --template ~/.cache/rivet/template.rbxl
  why:     the owner asked: the place keeps every setting saved in the test place, and Rivet replaces only its own two Rivet folders. Lune 0.11.2 stands in for reading and writing place files.
  undo:    easy: leave out --template

2026-12-14  At -O1, a list of structs is kept one list per field
  before:  local enemies = {}
           table.insert(enemies, {position = p, next = 1, health = 20, goal = Goal_Walking})
           for _, enemy in enemies do enemy.health -= 5 end
  after:   local enemies = {position = {}, next = {}, health = {}, goal = {}, goal_1 = {}, goal_2 = {}}
           local _n = #enemies.position + 1
           enemies.position[_n] = p   ...
           local enemies_health = enemies.health
           for enemy = 1, #enemies.position do enemies_health[enemy] -= 5 end
  why:     the hand-written bar's layout, and most of game 2's speed gap. Only a top-level `let` list whose items never leave it: used in `for`, `push` of a new struct, `retain`, `clear` and `len()`. A list whose items are passed, kept or indexed stays a list of tables, so sharing a struct still means the same table.
  undo:    easy: compiler/src/storage.rs

2026-12-14  At -O1, an enum with values is kept in its struct's own fields
  before:  enemy.goal = {"Hitting", building, now + 1}
           local _1 = enemy.goal[1]
  after:   enemy.goal, enemy.goal_1, enemy.goal_2 = "Hitting", building, now + 1
           local _1 = enemy.goal
  why:     no table made on every change, and `match` reads the case in place. A case with fewer values sets the rest to false, so nothing is held on to. Where the whole value is needed, as a function's argument, it is made then. Saved structs keep the table, as the save's shape.
  undo:    easy: compiler/src/storage.rs

2026-12-14  At -O1, a read is shared while nothing can change it, and lifted out of a loop that cannot
  before:  if enemy.next > #PATH then ... end
           local offset = PATH[enemy.next] - enemy.position
           enemy.position = PATH[enemy.next]
  after:   local PATH_len = #PATH                        (before the loop)
           local enemy_next = enemy.next
           if enemy_next > PATH_len then ... end
           local PATH_item = PATH[enemy_next] or rivet_past_end(PATH, enemy_next)
           local offset = PATH_item - enemy_position
  why:     the "locals cached by hand" of pain 36. What can change a read comes from each function's effects: the fields it sets, the lists it resizes, the functions it calls; a Roblox call counts every handler that can run inside it. A list's place is shared only where it is read first, so a past-end error comes at the same line after the same effects (hard limit 1).
  undo:    easy: compiler/src/share.rs, compiler/src/effects.rs

2026-12-14  A function's loop reads a top-level name once, before it
  before:  local function step(now, dt)
               for ... do ... grid[key_of(p)] ... PATH[n] ... end
  after:   local function step(now, dt)
               local PATH = PATH
               local grid = grid
               for ... do ... end
  why:     a top-level name is an upvalue inside a function, a slower read than a local; the bar caches them by hand. Only names that never change, and only for a loop that cannot yield, the one way the top level could run meanwhile.
  undo:    easy

2026-12-14  The Roblox API marks a method that can yield
  before:  fn WaitForChild(childName: string, timeOut: number) -> Instance?
  after:   fn WaitForChild(childName: string, timeOut: number) -> Instance? yields
  why:     other code can run before such a call returns, so no read is shared across it. From the API dump's Yields and CanYield tags, 317 methods.
  undo:    easy

2026-12-14  The speed check's runs take turns between the forms
  before:  rivet ×5, tables ×5, bar ×5
  after:   (rivet, tables, bar) ×9
  why:     the machine is shared, and a busy spell slowed whichever form ran in it; taking turns spreads it over all three.
  undo:    easy

2026-12-14  @limit(per_second: n) before a server remote
  before:  (planned)
  after:   @limit(per_second: 6)
           server remote fn cast(player: Player, ability: Ability, at: Vector3) { ... }
           -- Luau: if not remote_cast_limit(player) then return end, before the checks
  why:     the rate limit every game writes by hand (pain 16). Each player gets a bucket of n calls, at least one, that refills at n a second; a call when it is empty is dropped silently, before the values are checked, and the bucket goes when the player leaves. `per_second` is a number written out, so `0.5` is one call every two seconds.
  undo:    easy
```

2026-12-14  `await` before every call that can wait
  before:  let gui = player.WaitForChild("PlayerGui", 10) as? PlayerGui ?? return
           play(Players.GetPlayers())
  after:   let gui = await player.WaitForChild("PlayerGui", 10) as? PlayerGui ?? return
           await play(Players.GetPlayers())
           -- Luau: the call alone; `await` is only a mark
  why:     pain 17: while a call waits, other code runs, and the player may have left when it returns. Every call that can wait says so where it is made: a Roblox method or library function that yields, or a Rivet function whose own lines wait (worked out, not declared). Missing it is an error, and so is `await` before a call that never waits, so the mark always means something. The rivals (research/cleanup-and-waits.md) make a wait visible by turning the code into a Promise chain, with tables and closures each step; no library marks a plain yielding call. A function value cannot wait, since it may run where Luau cannot yield. The planned sample `await sleep(10)` is `await task.wait(10)`: Roblox's own name, as `math.random` is.
  undo:    easy: compiler/src/waits.rs

2026-12-14  `spawn { }` runs a block on its own thread
  before:  (planned)
  after:   spawn {
               loop {
                   await wait_in_lobby()
                   await play(Players.GetPlayers())
               }
           }
           -- Luau: task.spawn(function() ... end)
  why:     a lobby's clock is lines that wait, one after the other; `spawn` lets them wait without holding up the rest of the file. It starts at once, so at the top level it may use only what is declared above it, like any line there.
  undo:    easy

2026-12-14  `until owner` ends a handler, timer or thread when an Instance is destroyed
  before:  local trove = Trove.new()
           trove:AttachToInstance(arena)
           trove:Connect(RunService.Heartbeat, function(dt) ... end)
           trove:Add(task.delay(0.5, function() ... end))
  after:   on RunService.Heartbeat until arena |dt| { ... }
           after(0.5) until arena { ... }
           spawn until arena { ... }
           -- Luau: rivet_until(RunService.Heartbeat:Connect(function(dt) ... end), arena)
  why:     pain 18. Every cleanup library in the collection is a bag that things are added to by hand; Janitor, better-maid and Trove can end the bag when an Instance is destroyed, which is what game code wants most (research/cleanup-and-waits.md). Roblox already ends an Instance's children and the handlers on its own events, so only what outlives them needs a lifetime: handlers on services, timers, threads. `until` names it where the thing is made, with no bag to carry. One bag and one `Destroying` handler per owner; threads are held weakly, so ended ones go at once. Checked on real Roblox: after `arena.Destroy()`, 0 more Heartbeat steps, the timer never ran and the thread stopped.
  undo:    easy: compiler/src/runtime.rs UNTIL

2026-12-14  A handler on a service's event inside a function needs `until`
  before:  fn play() {
               on RunService.Heartbeat |dt| { ... }     -- a new handler every match, never removed
           }
  after:   error: this event never ends, and these lines can run more than once: each run adds a handler, and none is ever removed
           help: say when it ends, as in `on RunService.Heartbeat until arena |dt| { }`, or move it to the top level
  why:     the leak every cleanup library exists for, caught at compile time. Only events of services, `workspace` and saved structs, which never end; a part's or player's events end with it. The top level and a `client` block run once, so they need none.
  undo:    easy

2026-12-14  `until` is a reserved word
  before:  Stunned(until: number)      ball.until
  after:   Stunned(ends: number)       ball.ends
  why:     a soft word clashes with the words before a declaration (`server remote fn`): bison finds a conflict after `NAME NAME`. Luau reserves `until` too, so Roblox programmers never name anything that. Games 2 and 3, the tests and the speed check are renamed.
  undo:    easy

2026-12-14  Session locks, retries and staggered saves for every saved struct
  before:  saved struct Progress { coins: int = 40 }   -- the same; Luau: GetAsync on join, UpdateAsync that overwrites
  after:   saved struct Progress { coins: int = 40 }   -- no change to the Rivet
           -- Luau: one UpdateAsync on join reads the save and puts this server's lock in the key's metadata;
           --       every save checks the lock is still its own in the same UpdateAsync, and the last one lets it go
  why:     pain 21: two servers holding one player's save lose progress and dupe items. Every library in the collection and Roblox's own guide agree on the shape (research/saving.md): lock and read in one UpdateAsync, check the lock on every write, keep it fresh with the autosave, take over a lock nobody keeps. The lock lives in the key's metadata, as in Roblox's guide, so the value stays the player's plain fields and every save games 1 to 4 made still loads. A join waits for another server to let go and takes over after 30 s (ProfileStore's 40 s, Roblox's guide has no number); a lock no save has touched for 180 s, three missed autosaves, is taken at once. Retries back off 1, 2 and 4 s with up to a second at random, stop on codes no retry mends, and one player's saves run one at a time, in order. Each player's first autosave comes at a random time in the minute, as Roblox's guide asks. Budgets are not polled: since April 2026 limits are per experience and overages are billed rather than failed (platform/roblox.md). Checked on real Roblox with two servers in one task (tests/roblox/run.py saving): the second waits, loads once the first lets go, takes over after 31 s, and the first's late save is refused.
  undo:    easy: compiler/src/runtime.rs SAVED

2026-12-14  A saved field holds lists, maps, enums, Vector3, CFrame, Color3 and structs of these
  before:  error: a saved field holds an int, a number, a string or a bool, and `plants` is [Plant]
  after:   struct Plant {
               seed: Seed
               spot: Vector3
               planted: int
           }
           saved struct Garden {
               seeds: [Seed: int] = [.Carrot: 5]
               plants: [Plant] = []
               color: Color3 = Color3.fromRGB(110, 75, 45)
           }
           -- saved as JSON: {"seeds": {"Carrot": 5}, "plants": [{"seed": "Carrot", "spot": [4, 0, 4], "planted": 1797221000}], "color": [0.43, 0.29, 0.18]}
  why:     pain 23. Four libraries in the collection convert a Vector3 (geode, silo, Scribe and Praxis's DataStore, research/saving.md), each through a schema or declared field the game writes beside its type, or by the value's type at run time; DocumentService only refuses one. The compiler knows every field's type, so it writes each struct's shape once and the runtime turns values to JSON and back by it: a Vector3 or Color3 is three numbers, a CFrame twelve, an enum's case its name (so reordering cases breaks nothing), an int-keyed map's keys strings. A load checks every value against its shape: a list item or map entry that doesn't fit is left out, a field that doesn't fit takes its default. A save leaves out a NaN, an infinity or a string that is not UTF-8 and keeps what was saved before, with a warning. An Instance is a compile error that says to save what makes it. `SerializationService:SerializeValue` would do part of this, but it is Pending for game scripts in release 750.
  undo:    easy

2026-12-14  `@was(old)` loads a renamed saved field from its old name
  before:  saved struct Progress { coins: int = 0 }      -- renamed from `gold`: every player's gold is lost, silently
  after:   saved struct Progress {
               @was(gold)
               coins: int = 0
           }
  why:     pain 22. A field that is added takes its default and one that is removed is kept in the save, so only a rename or a change of type loses data; a rename is one line. Lapis and DocumentService number versions and run migration functions on untyped tables; the rest fill missing keys from a template (research/saving.md). `@was` names the old field where the new one is, with no version to bump, and the save is cleaned up on the next write. Keys the struct doesn't know are kept, so an older server running beside a newer one during an update never erases what the newer one added. A change of type, `@was(gold, |old: number| old // 1)`, is planned.
  undo:    easy

2026-12-14  An Instance's children go in a block after it
  before:  client let message = TextLabel(Text: "Loading your garden")
           client {
               let screen = ScreenGui(Name: "Garden", ResetOnSpawn: false, Parent: gui)
               message.Parent = screen
           }
  after:   ScreenGui(Name: "Workshop", ResetOnSpawn: false, Parent: gui) {
               TextLabel(Text: "Loading your workshop")
               let buy = TextButton(Text: "Buy") {
                   UICorner(CornerRadius: UDim(0, 6))
               }
               on buy.Activated {
                   hire(.Apprentice)
               }
           }
           -- Luau: the ScreenGui and its properties; each child made, its properties set, Parent set to the ScreenGui;
           --       then the ScreenGui's own Parent, last, so the whole tree goes in at once
  why:     pain 40. Every library in the collection nests children inside their parent (research/screens.md); plain Luau, and Rivet until now, is a flat list with `Parent` set by hand. The block is Rivet's passed block, as after `on` and `spawn`, so it uses no new symbol. In it, a line or `let` whose value is an Instance made there, or one a Rivet function gives, goes in the Instance; anything else (`on`, a `let` of a number, a `for`) runs as it would anywhere, in a scope of its own. `let buy = TextButton(...) { }` names it. A function whose last line is `Frame(...) { }` gives the Frame, so a piece of a screen is a plain `fn` (game 6's `shop_row`). `Parent` inside the block is an error, and so are `|values|` and `until` on it. The planned `ScreenGui(...) { TextLabel(...) }` sample is this, now built.
  undo:    easy: compiler/src/check.rs with_children; the `let` with a block in rivet.y

2026-12-14  A property follows what its value reads
  before:  client let coins_shown = State(0)                         -- planned
           TextLabel(Text: "Coins: {coins_shown}")
           -- by hand: label.Text = ...; again after every change, in every place that changes it
  after:   client var tab = Tab.Shop
           TextButton(Text: "Shop", BackgroundColor3: tab_color(tab == .Shop))
           on shop_tab.Activated {
               tab = .Shop
           }
           -- Luau: rivet_follow(shop_tab, "BackgroundColor3", function() return tab_color(tab == "Shop") end, rivet_shows[1])
           --       tab = "Shop"
           --       rivet_show(rivet_shows[1])
  why:     pain 40's second half, and what no library can do: know before the game runs what a property reads (research/screens.md). React re-runs whole components and diffs them; Fusion, Vide, Seam and Charm wrap each value in an object and find the reads at run time, with a scope to clean up; Iris and Plasma redraw everything each frame. The compiler sees the reads, through every function called, so a `var` stays a plain Luau local and nothing is wrapped. Only the lines that change a followed `var` (`tab = .Shop`, `board.push(x)`, `stats.coins += 1`) call `rivet_show`, which sets again just the properties that read it; a property that reads nothing that changes is set once, as before. The planned `State(0)` goes: any `var` is followed, so there is no second kind of value to learn, and a `let` is a snapshot. A function's own names are new on each call, so a property that calls it follows only the top level's. What a property follows is removed when its Instance is destroyed. Tried two ways: following every struct's fields by type made the wave-defense step's shot parts follow `Enemy.position` in the hot loop, so fields are followed through a `var` (`stats.coins`), and by type only in `.mine` (next entries).
  undo:    medium: compiler/src/follow.rs; Follow and Show in the Luau writer; runtime.rs FOLLOW

2026-12-14  `for`, `if` and `match` among children are made again when their head changes
  before:  for _, row in list:GetChildren() do row:Destroy() end      -- by hand, after every change to board
           for i, entry in board do ... end
  after:   Frame() {
               for i in 1..board.len() {
                   TextLabel(Text: "{i}. {board[i].name}", LayoutOrder: i)
               }
               if board.len() == 0 {
                   TextLabel(Text: "Nobody has made a gear yet")
               }
           }
           -- Luau: rivet_remake(frame, function() for i = 1, #board do ... end end, rivet_shows[2])
  why:     the lists in pain 40. When what the head reads changes, what the block made goes, with what the blocks inside it made, and it runs again. Fusion's `ForValues` and React's keyed children keep rows by key; that saves work on long lists, at the cost of a key and an object per row. Making a block again is the simplest that is always right, and the lists on a game's screen are short; keeping rows by key can come later without changing a line of Rivet. A head that reads nothing that changes runs once, as plain Luau. Checked on real Roblox: rows are never made twice, and a block inside one that goes goes with it.
  undo:    easy: runtime.rs FOLLOW rivet_remake

2026-12-14  `Workshop.mine`: a client's copy of its own player's saved struct
  before:  client remote fn show_gears(gears: int) { label.Text = "{gears} gears" }
           show_gears(player, workshop.gears)            -- after every change, in every place
  after:   TextLabel(Text: "{short(Workshop.mine.gears)} gears")     -- on a client
           -- server: each change to a player's saved struct marks it, and once the code that changed it is done
           --         (task.defer) it is sent to that player, through ReplicatedStorage.RivetSaved.Workshop
           -- client: checked by the same shapes as a load, copied into the same tables, then what follows it is set again
  why:     pains 40 and 14. What a game's screen shows most is the player's own progress, and sending it is the hand-written step pain 40 names. The server already knows every change to a saved struct, so it sends it, once per batch of changes. On a client `.mine` is never `nil`: it holds the defaults until the first send. It is read-only there: a change would be lost on the next send, so it is an error, as `.mine` on the server is (the server reads `Workshop.of(player)`). What `.mine` holds is followed by type: a property that reads any Workshop's `gears` follows `.mine.gears`, on the server too (game 6's leaderboard `IntValue(Value: workshop.made)`), which sets a few properties more often than needed and never misses one. Checked on real Roblox: nothing is sent while the code that changes it runs, then one send; a client copy takes it into the same tables, drops entries the server no longer has, and ignores a value that does not fit.
  undo:    medium: runtime.rs MIRROR and MINE

2026-12-14  A client remote sends lists, structs and maps
  before:  error: a remote sends an int, number, string, bool, Roblox value or Instance, or an enum whose cases hold no values; `entries` is [Entry]
  after:   struct Entry {
               name: string
               made: int
           }
           client remote fn show_board(entries: [Entry]) {
               board = entries
           }
           show_board.all(ranking())
  why:     the server is trusted, so what it sends needs no checks on the client, and Roblox copies lists and string-keyed tables as they are. Maps keyed by an int are left out: Roblox's guide asks for a table that is wholly a list or wholly string keys, and turns other keys into strings (Creator Docs, scripting/events/remote.md, "Argument limitations", main, read 2026-12-14). A server remote, which a client calls with anything, still takes only values the server can check.
  undo:    easy

2026-12-14  What a screen follows can't change while it is worked out
  before:  -- Fusion: a Computed that sets a Value loops at run time; a yield inside it errors at run time
  after:   error: `Text` follows `shown`, so it is worked out again each time that changes, and working it out must change nothing
           error: this block is made again each time `names` changes, so nothing in it can leave the lines around it
           error: this block is made again each time `names` changes, and it changes that itself
           error: an Instance's children are made all at once, so nothing among them can wait
           error: `Progress` is the server's, sent to this client: a change here would be lost
  why:     a property that changed what it follows would run itself in circles, and one that waited would be set late, out of order with the rest. A block made again runs at any later change, so a `return` or `break` in it has no lines around it to leave. Children made at once mean a screen never shows half-made. Each is found from the code, through the functions called, before the game runs.
  undo:    easy: compiler/src/follow.rs, waits.rs

2026-12-14  A game is a folder of files, and `use file.{names}` brings in what another file marks `pub`
  before:  error: a project has one file, main.rivet, until Rivet has modules; found also shop.rivet
  after:   -- hero.rivet
           pub saved struct Hero {
               coins: int = 0
           }
           pub fn price(power: Power, level: int) -> int { ... }
           fn helper() -> int { 1 }                 -- only hero.rivet sees it
           -- screen.rivet
           use hero.{Hero, Power, price}
           use shared.look.{GOLD}                   -- shared/look.rivet
  why:     pains 24 and 15. Game 7 is 900 lines; in one file every name is everyone's, and in Luau a split means `require` paths and a start order written by hand. Each file is a module with names of its own, so two files can each have a private `helper`; `pub` marks what others may use, and `use` names it, so a reader sees where every name comes from. Braces after the path are the planned sample's form, and `use` and `pub` were already reserved by the grammar, so nothing new is spent. A name another file has gets "`price` is in hero.rivet: `use hero.{price}`"; a name it keeps private, "mark it `pub` there". The whole game compiles as one program into one Luau module per side, so the optimizer, `await`, following and the checks see across files, and nothing is `require`d at run time.
  undo:    medium: compiler/src/project.rs load, check.rs Modules

2026-12-14  A file runs after the files it uses; main.rivet runs last; every file is part of the game
  before:  -- Luau: require order decides what runs first, by hand; a circle of requires errors at run time (pain 25)
  after:   -- round.rivet uses monsters.rivet, which uses hero.rivet: hero, then monsters, then round, then main
           error: `size` is in waves.rivet, which runs after this file, and this line runs as the game starts
           error: `WAVES` is set when waves.rivet runs, which is after this file
  why:     pains 24 and 25. The compiler orders the files from their `use`s, depth first, alphabetically where nothing says, `main.rivet` last; nobody writes an order. Functions, structs and enums are known everywhere, so two files can use each other's; only a value, or a top-level line that calls into a file that has not run, is an error, found before the game runs. Every `.rivet` file in the folder is part of the game, so a screen file nothing names still runs: a rule that each must be used would make a game write `use screen.{}` for nothing. `main.rivet` can't be used, since it runs last.
  undo:    easy

2026-12-14  Structs, enums and remotes have one name in the whole game
  before:  -- two files each with `struct Entry`: both would be "Entry" to saved data and to RivetRemotes
  after:   error: `Bag` is already a struct in shop.rivet, and a game names each struct, enum and remote once
  why:     Roblox and saved data know them by name: a saved struct's data store, a remote's RemoteEvent and the shape of a struct inside a save. Functions and values may repeat between files, renamed in the Luau.
  undo:    easy, by putting the file's name into those names

2026-12-14  `use shop` alone, with `shop.price` after it, stays planned
  before:  use shared.coins                         -- planned sample
  after:   use shared.coins.{coin_value}           -- built; `use shared.coins` says "planned, not built yet"
  why:     the braces cover game 7, and the qualified form needs a file's name to be a value-like name in every expression and type. It stays a planned sample, so nothing takes its spot.
  undo:    easy

2026-12-14  Errors and line maps name the file
  before:  main.rivet:12: no place 3 in a list of 2
  after:   shop.rivet:39: no place 3 in a list of 2
  why:     the files are one text inside the compiler, in the order they run; an error and the line map turn a place in it back into the file and its line. A map for several files lists where each starts: {"files":[["look.rivet",0],["main.rivet",12]], ...}.
  undo:    easy

2026-12-14  A `for x in list` among children keeps each row while its item stays the same
  before:  -- game 6: every row destroyed and made again on each change to the list
  after:   for line in board {
               board_row(line)
           }
           -- Luau: rivet_rows(frame, function() for _, line in board do rivet_row(line, function() ... end) end end, rivet_shows[5])
  why:     left from game 6, and Fusion's and React's keyed lists (research/screens.md) without a key to write: the item itself is the key. The compiler keeps rows only where it can tell they would come out the same: the row reads nothing that changes besides its item, since a property that follows and a handler update themselves. Each row keeps a copy of its item, so a change inside the item makes a new row. Rows read from a list's places (`for i in 1..board.len()`) are still made again. Checked on real Roblox: the board's unchanged row is the same Instance after a send; the changed one is new and the old one is gone.
  undo:    easy: runtime.rs ROWS; follow.rs Made_

2026-12-14  `.mine` sends only the fields that changed
  before:  -- every send held every field of the saved struct
  after:   -- the first send holds every field; after that, only fields whose saved form differs from the last one sent,
           -- and the names of optional fields now nil under "-nil"; nothing goes when nothing differs
  why:     left from game 6, and the sheet's "bytes sent". Game 7's hero is sent after every kill; the levels map and the rest stay home. Comparing what would be sent, rather than marking fields where they change, is always right, whatever path a change took. An optional field set to nil now reaches the client, which it never did. Checked on real Roblox: after a kill only coins and kills go.
  undo:    easy: runtime.rs MIRROR

2026-12-14  Past 180 top-level names, those used least live in one table
  before:  -- Luau: "Out of local registers" past 200 locals in a function, the top of a module included (pain 9)
  after:   local rivet_top = {}
           rivet_top.k98 = 98
           function rivet_top.f80(x) ... end
  why:     pain 9. Game 7's server module has 158 top-level locals; a game half as big again would stop compiling, in Studio, far from the Rivet line that tipped it. The writer counts the top-level locals it wrote and, past 180, puts the least-read `let`s, `var`s and functions in `rivet_top`, so names in hot code stay locals. tests/cases/many-names.rivet has 211 at -O0.
  undo:    easy: luau.rs Spill

2026-12-14  Game 8 is Beacons, and it brings tests written in Rivet
  before:  plan.md step 6: "... the screens, then one whole game" — games 3 to 7 built all five; nothing named after
  after:   examples/beacons: two sides, Red and Blue, break each other's beacon; 9 tests in rules.rivet, run by `rivet test`
  why:     with the plan's list done, the next game is the one that removes the most-ranked pains no game has touched (research/pains/ranking.md): 35, no build, test or CI command (1st overall); 28, testing means opening Studio (12th); 31, no runtime off Roblox (17th). A two-side round has logic worth testing: who joins which side, damage over distance, who won, prices.
  undo:    easy: it is one example

2026-12-14  `test("what it checks") { ... }` and `expect(ok)`
  before:  test("one coin in five is rare") {      -- planned sample
               expect(kind_for(20) == RARE)
           }
  after:   test("a newcomer joins the smaller side") {
               expect(pick_side(3, 2) == .Blue)
           }
           $ rivet test examples/beacons
           ok    a newcomer joins the smaller side
           9 tests: 9 passed, 0 failed
  why:     pains 28, 31 and 35. The planned sample's form, kept: a test sits beside the code it checks, in the same file, with a sentence for a name, and `expect` is one call that takes a bool, so nothing new is learned to write one. No `describe` nesting, `beforeEach` or matchers as TestEZ has: each test starts fresh (below), and a comparison already says what it expects. A test goes at a file's top level, with its name written out and different from every other test's; `expect` outside a test is an error that points to `error(...)`. The game never runs its tests: they are left out of both sides' Luau.
  undo:    easy: check.rs test, tests.rs

2026-12-14  Tests run off Roblox, and a test that reaches Roblox is a compile error
  before:  -- Luau: TestEZ, Jest-Lua or a hand-made runner inside Studio, with Roblox's services stood in by hand (pain 28)
  after:   error: this test reaches a new `Part` at arena.rivet:1, by way of `paint` and `sign`: tests run off Roblox, without its services, Instances or waits
  why:     pains 31 and 35: `rivet test` runs on Luau's own command line, in CI and on any machine, in milliseconds, with no place open. The compiler knows everything a test can reach, so it checks it rather than letting a test stop at run time on a missing `workspace`: functions and top-level names reached, through every call, may not use a service, `workspace`, an Instance or its properties, a remote, a player's saved struct, Roblox's enums or a wait. Plain values, structs, enums, lists, maps, `math`, `string` and Vector3 (Luau's vector, as on Roblox) are there. Stand-ins for Roblox's services are the other answer; they are left for when a game needs a test of something only Roblox has, since a stand-in that differs from Roblox makes a test pass that the game fails.
  undo:    medium: tests.rs, runtime.rs TESTS

2026-12-14  Each test runs in a fresh copy of the program
  before:  -- TestEZ: every test in one module state, so one test's changes reach the next
  after:   test("a point goes to its team") { point(.Red); expect(red_points == 1) }
           test("each test starts from the declared values") { expect(red_points == 0) }    -- passes in any order
  why:     a test that passes only after another is a bug that shows up later. The tests' module holds the tests and only what they reach; `rivet test` lists them, then runs each in a Luau process of its own, so every top-level `let` and `var` starts as declared. A Luau start costs a few milliseconds; Beacons' nine tests run in about 0.1 s. The game's other top-level lines never run in tests, so the order of the game's start can't decide a result.
  undo:    easy: tests.rs run

2026-12-14  A failed comparison shows both sides, as Rivet writes them
  before:  -- Luau: assert(pick(3, 2) == "Blue") fails with "assertion failed!"
  after:   FAIL  a newcomer joins the smaller side
                 rules.rivet:91: expect(pick_side(3, 2) == .Red)
                   left:  .Blue
                   right: .Red
  why:     the first thing anyone wants after a failure is what the value was. `expect(a == b)`, and `!=`, `<`, `<=`, `>`, `>=`, on numbers, strings, bools, enum cases with no values and Vector3s, keeps both sides and prints them on failure: a case as `.Blue`, a string in quotes, a Vector3 as `Vector3(2, 4, 6)`. Anything else prints the line and the expect's text. The comparison is kept apart from the optimizer's folding, so the report is the same at every level (hard limit 1, checked by cargo test). A test that stops with an error, such as a list's place past its end, names its Rivet line through the line map; what a failed test printed is shown under it.
  undo:    easy: luau.rs Expect, runtime.rs TESTS

2026-12-14  Game 9 is Lanterns, and it brings Results, `try`, `?.`, `!` and `rivet fmt`
  before:  -- games 1 to 8 touch no pain on errors, nil chains or the tool kit
  after:   examples/lanterns: wishes released as lanterns over a lake, lit by other players; rules give back Results
  why:     the highest-ranked pains no game has touched (research/pains/ranking.md): 30, tooling is a kit put together by hand (3rd overall); 8, errors are plain text and pcall loses them (9th); 19, nil checks at every step of a FindFirstChild chain (16th). 33 (8th, syncing with Studio), 34 (10th, packages) and 32 (13th, the editor) rank between them but need Studio, a registry or an editor, which no game exercises; they wait for the tools step. A wish game has real failures to carry: Roblox's text filter fails, a wish is too long, a color is locked.
  undo:    easy: it is one example

2026-12-14  `Result[T, E]`, `Ok(v)`, `Err(e)`, and `match`, `??` and `==` on them
  before:  -- Luau: local ok, err = pcall(buy, coins, price); if not ok then ... err is a string, or anything
           fn buy(coins: int, price: int) -> int?    -- Rivet before: nil says no, not why
  after:   fn buy(coins: int, price: int) -> Result[int, BuyError] {
               if price > coins { return Err(.TooPoor) }
               Ok(coins - price)
           }
           match buy(25, 10) {
               Ok(left) => print(left)
               Err(TooPoor) => print("too poor")
               Err(Locked) => print("locked")
           }
           let left = buy(5, 10) ?? 0
  why:     pain 8. The error has a type, usually an enum, so `match` checks every case is handled and the screen turns each into words. The names are Rust's and Swift's, which most readers already know. `??` gives a value for an error as it does for a nil, so there is one operator to learn. `==` works when both sides could be printed by a test. No `.unwrap()`: `??` and `match` say what happens instead.
  undo:    medium: check.rs result_type, luau.rs MakeOk/MakeErr

2026-12-14  `Ok(v)` is `v` itself in Luau; `Err(e)` is a table
  before:  -- a Result as a table, every time: { ok = true, value = v }
  after:   -- Luau: Ok(v) is v; Ok() is nil; Err(e) is { rivet_err, e }
           if type(r) == "table" then return r end           -- try, when T can't be a table
           if type(r) == "table" and r[1] == rivet_err then  -- when it can
  why:     the sheet's speed and Luau a person can read. The good path makes nothing: a Result costs nothing until something fails, and a function that gives back `Result[int, E]` gives back a number in Luau. `rivet_err` is a frozen table made once, so no value of the game can pass for an error. A Result can't hold a Result, which keeps this one test enough.
  undo:    easy: luau.rs is_err, runtime.rs RESULT

2026-12-14  `try` passes an error up; before a Roblox call, it catches the call's error
  before:  local ok, result = pcall(TextService.FilterStringAsync, TextService, wish, id)
           if not ok then warn(result) return end
  after:   let filtered = try await TextService.FilterStringAsync(wish, player.UserId) ?? return Err("no filter result")
           -- Luau: local ok, v = pcall(TextService.FilterStringAsync, TextService, wish, id)
           --       if not ok then return { rivet_err, tostring(v) } end
  why:     pain 8. One word, in front, as in Swift and Zig: Rust's `?` at the end hides among `?.` and `??`. On a Rivet Result, `try` gives back its error. On a Roblox method, where errors are thrown, `try` is the pcall, and the error is its message as a `string`, so the function's error type must be `string`. A Roblox call without `try` still stops the handler, as Luau does. `try` is only allowed in a function that gives back a Result.
  undo:    easy: check.rs try_, luau.rs try_call

2026-12-14  A Result nobody looks at is a compile error
  before:  buy(coins, 10)      -- the failure goes unseen
  after:   error: this gives back a Result, and nothing looks at it
           let _ = buy(coins, 10)   -- dropped on purpose
  why:     pain 8: "a failure is easy to ignore". Rust warns; Rivet has no warnings, so it is an error, with `let _ =` written where dropping it is meant.
  undo:    easy: check.rs unused

2026-12-14  `?.` reads through a nil; `!` says the value is there
  before:  local character = player.Character
           local head = character and character:FindFirstChild("Head")
           if not head or not head:IsA("BasePart") then head = nil end
           local player = Players.LocalPlayer :: Player     -- or assert(...)
  after:   let head = player.Character?.FindFirstChild("Head") as? BasePart
           head?.Destroy()
           let player = Players.LocalPlayer!
           -- `!` on nil: error: `Players.LocalPlayer` is nil
  why:     pain 19. The forms of Swift, Kotlin and TypeScript. `?.` stops at the nil it meets; the rest of the chain is checked as usual, so `head?.Position.Y` is an error that asks for `?.` again (Kotlin's rule), and each nil step shows. `!` stops with the expression's own text, which `assert` leaves to the writer. Luau: `if x ~= nil then x.f else nil`, and `x or error(...)`; a call through `?.` is held in a local once.
  undo:    easy: check.rs opt_field, Unwrap

2026-12-14  `rivet fmt`: one layout, keeping the line breaks as written
  before:  -- StyLua, set up by hand, with a stylua.toml of choices (pain 30)
  after:   $ rivet fmt examples/lanterns           -- writes the files in the layout
           $ rivet fmt --check examples/lanterns   -- says which files are not, and changes nothing
  why:     pain 30. As gofmt: one layout, no settings, inside the one command. It sets the spacing and the indent (four spaces, one level per open bracket, one more on a line that continues), keeps where lines break, keeps one blank line at most, and keeps a comment's column where the code fits. It reads the file's tokens again after and changes nothing if they differ, so it can't change what a program means. Breaking long lines is left out: where a line breaks says something, and a layout that moves code about makes diffs hard to read. Every Rivet file in the repository and every sample in language.md is in the layout, and cargo test keeps it so.
  undo:    easy: syntax/format.rs

2026-12-14  Game 10 is Harbor, and it brings ints that stay whole, generic functions, and stops that name their Rivet lines
  before:  -- games 1 to 9 touch no pain on whole numbers, generic code or errors in threads
  after:   examples/harbor: a fishing pier at dusk; fish sold at a market that moves, a tenth of each sale to a chest shared among anglers
  why:     the highest-ranked pains no game has touched (research/pains/ranking.md): 7, one number type (14th overall); 10, generic code is awkward (15th); 20, an error in a spawned thread is lost (19th). 33 (8th), 34 (10th) and 32 (13th) rank above them, but need Studio, a registry or an editor, which no game exercises, as game 9 found; they wait for the tools step. A harbor has all three in its plain work: coins split among players and cut by a tax, weights rounded to prices, one weighted pick for fish and for the market's wanted fish, the heaviest catch and a bucket's worth, and two market threads that run for as long as the server does.
  undo:    easy: it is one example

2026-12-14  An int is always whole: `//` and `%` by 0 stop, and a number becomes an int only through floor, ceil or round
  before:  let each = chest // people         -- Luau: inf when people is 0, and inf is no int
           let price = math.round(w * 5)      -- a number: `coins += price` was an error
           let left: int = math.max(0, coins - price)   -- a number too: an error
  after:   let each = chest // people         -- people 0: stops, "rules.rivet:129: an int // by 0"
           let price: int = math.round(w * 5) -- an int; stops if w * 5 is inf or NaN
           let left: int = math.max(0, coins - price)   -- an int, since both are
           let x = 7 // 0                     -- error: an int `//` by 0 has no answer
  why:     pain 7. Luau's integer type was withdrawn in 0.747 (platform/luau.md), so Rivet's `int` is a float the checker keeps whole; the holes were the two operators that give inf or NaN on whole values, and the functions that turn a number into an int. A stop at the line beats a NaN found in a save weeks later (the save leaves NaN out, so the coins quietly fall back). A divisor written as a number other than 0 costs nothing; a local or field is tested in place, `(if b == 0 then rivet_nonzero(0, "//") else b)`, and anything else goes through `rivet_nonzero`, which takes `...` so Luau never inlines it and the stop names the caller's line. A floor, ceil or round is tested once per sum it is in, not per call: inf or NaN anywhere in `+ - * // %` leaves the sum inf or NaN, so `math.floor(x) * 1000 + math.floor(z)` is held and tested once. A test per call cost the 50,000-enemy step a third (4.46 against the bar's 3.25 ms) by keeping Luau from inlining `key_of`; once per sum, it runs 3.47 and 3.46 ms against the bar's 3.50 and 3.37 on Roblox. `math.max`, `min`, `abs`, `clamp` and `sign` on ints, and `math.round` always, give an int, which removes the `math.floor` people write only to get the type back (pain 7's detector counts exactly those). Not checked: `+`, `-` and `*` past 2^53, which would cost every add in the hot loops; that is 9 quadrillion coins.
  undo:    easy: check.rs whole_math, luau.rs checked_division, whole_chain

2026-12-14  Generic functions: `fn best[T](items: [T], score: fn(T) -> number) -> T?`, learned at each call
  before:  fn heaviest(bucket: [Catch]) -> Catch? { ... }       -- one copy per type, or Luau's `best<T>` and
           fn priciest(fish: [Fish]) -> Fish? { ... }          -- `best<<T>>(...)` where it can't tell
  after:   fn best[T](items: [T], score: fn(T) -> number) -> T? { ... }
           let top = best(angler.bucket, |c| c.weight)
           let wanted = pick(fishes(), |f| if f == wanted { 0 } else { 1 }, math.random())
           let nothing: [string] = none()                      -- learned from where the value goes
  why:     pain 10. The planned form, built: `[ ]` after the name, as for `Result[T, E]` and the syntax map's generics, so `<` stays a comparison (Luau's `f<<T>>()` is the warning). Each call learns its types from the values given, in order, then from calls of other generic functions, then from function values, so `|c| c.weight` knows `c` without a type written; then from the type the call must have. The same parameter met twice takes the type both fit (`pair(1, 2.5)` is `[number]`). A type parameter stands for a type that is never nil and never a Result, which keeps `T?` and a list of `T` sound. Inside, a `T` is passed, kept and compared with `==`; anything more needs bounds, `T: Priced`, which stay planned with traits. Luau has one function for all types, as it would by hand. `first[int](...)`, types written at the call, stays planned: no game needed it.
  undo:    medium: types.rs learn/subst, check.rs generic_call

2026-12-14  A function value given to a named function is counted where it is given
  before:  error: `Text` follows `Catch.weight`, so it is worked out again each time that changes, and working it out must change nothing
           -- any call of a function value counted as "anything may change"
  after:   TextLabel(Text: "heaviest {best(Angler.mine.bucket, |c| c.weight)?.weight ?? 0} kg")   -- follows the bucket
  why:     with generic functions, screens call helpers that take functions. A call through a named function's parameter changes only what the values given to it change, and those are written at each call (a `|x| ...`, or a function named there), so the screen check reads them there. A call through anything else, such as a struct's field, still counts as anything. The optimizer's effects stay as careful as before.
  undo:    easy: follow.rs is_fn_param

2026-12-14  A stop in a thread names its Rivet lines and where the thread started, on Roblox itself
  before:  ServerScriptService.Rivet.main:1129: attempt to perform arithmetic (div) on nil
           -- in Studio's output; only tools/roblox-run.py turned Luau lines into Rivet's
  after:   rules.rivet:129: an int // by 0
             at rules.rivet:129, in share
             at market.rivet:27, in share_chest
             in the `spawn` at market.rivet:73
  why:     pain 20: "easy to lose, and hard to trace". Every thread Rivet starts, a handler, a timer, a `spawn` block or a remote, runs through `rivet_thread`, an `xpcall` whose handler reads the Luau stack and turns each of the module's lines into its Rivet line through a copy of the line map the module carries (one string, the Luau line where each Rivet line starts), then raises the stop again, so Roblox still shows it as the thread's error, red, in Studio and in the game's error report. The thread's start is a string written at compile time. Nothing new to write: the game code is the same. The cost is one `xpcall` per handler call and a few KB per module; the 50,000-enemy step runs in one handler call a frame. Roblox's own trace beside it still names the Luau line, where Rivet raises it again. Tried and dropped: `ScriptContext.Error`, which sees every error with no per-call cost, but prints each stop twice and cannot know where a thread started. `let job = spawn { ... }` with `await job` giving the stop back to whoever waits stays unbuilt: no game has needed to wait for a thread it started.
  undo:    easy: runtime.rs THREADS, luau.rs started

2026-12-14  Game 11 is Quarry, and it brings typed tags and attributes, remote calls named in stops, and slow threads reported
  before:  -- games 1 to 10 touch no pain on attributes and tags, reproducing multiplayer bugs, or slow code
  after:   examples/quarry: a quarry of rocks, carts and gates; rocks hold their ore as attributes, and the server's players open gates together
  why:     the highest-ranked pains still open that a game exercises (research/pains/ranking.md): 29, multiplayer bugs are hard to reproduce (26th overall); 26, attributes, names and tags are untyped strings (27th); 39, slow code is invisible (29th); 27 in part. 33, 34 and 32 rank above them but need Studio, a registry or an editor, so they stay with the tools track (plan step 8). A quarry has all of them in its plain work: rocks, gates and carts are parts whose values every client must see, a rock's last strike is contested by two players, and a stop in a remote must say whose call it was.
  undo:    easy: it is one example

2026-12-14  `tag struct`: a CollectionService tag and its attributes, as one typed struct
  before:  CollectionService:AddTag(part, "Rock")
           part:SetAttribute("hits", 3)
           local hits = part:GetAttribute("hits") :: number    -- "hist" or a string is found by playing
           for _, rock in CollectionService:GetTagged("Rock") do ... end
           CollectionService:GetInstanceAddedSignal("Rock"):Connect(paint)   -- misses the ones already there
  after:   tag struct Rock: BasePart {
               ore: Ore = .Stone
               hits: int = 3
           }
           let rock = Rock.add(part, hits: 3)
           rock.hits -= 1
           for rock in Rock { ... }
           on Rock.added |rock| { paint(rock) }                -- the ones there already, then each new one
           let rock = target as? Rock ?? return                -- the class and the tag
  why:     pain 26. The struct's name is the tag; its fields are attributes, so Roblox copies them to every client and Studio shows and edits them, which a ModuleScript table cannot do. Each field's type is one Roblox can store (int, number, string, bool, Vector3, Vector2, CFrame, Color3, UDim, UDim2, an enum without data, or optional), and each has a default, which a read gives when the attribute is missing or holds another type: a part tagged by hand in Studio with no attributes is a valid `Rock`. A read is `rivet_Rock_hits(part)`, a type check and a fallback; a write is `SetAttribute`. Flamework's components are the nearest answer in the collection (research/flamework.md, pain 26: "Mostly"): attributes typed through a generated guard per component, which throws on an invalid one unless the config gives a default, while the tag stays a string in a decorator. Rivet's struct names the tag too, falls back to the default instead of throwing, and checks names and types at compile time. A wider read of every tag library waits for the research thread on that pain. `Rock.added` fires for those already tagged first, since GetInstanceAddedSignal alone misses them. CollectionService's new Collections (CreateCollection) are not used: no game needed more than tags.
  undo:    medium: check.rs tag_fields, tag_call; luau.rs attr_reader; runtime.rs TAGS

2026-12-14  Only the server changes a tag struct's fields or tags
  before:  part:SetAttribute("hits", 0)   -- in a LocalScript: only this client sees it
  after:   error: a client's change to a `Rock`'s tag or fields stays on that client: the server and the other players never see it
             help: change it on the server, from a server remote
  why:     pain 26 and pain 11. A client's SetAttribute does not replicate, so the client and server disagree and nothing says so. Rivet knows which side each line runs on, so the mismatch is a compile error. A client reads them freely.
  undo:    easy: check.rs side check

2026-12-14  A property that reads a tag struct's field follows the attribute
  before:  label.Text = rock_text(rock)
           rock:GetAttributeChangedSignal("hits"):Connect(function() label.Text = rock_text(rock) end)
           rock:GetAttributeChangedSignal("ore"):Connect(function() label.Text = rock_text(rock) end)
  after:   TextLabel(Text: rock_text(rock))   -- set again when `hits` or `ore` changes, on the client too
  why:     pain 40, as for `var`s and saved structs: the screen check already knows what a property reads, through the functions it calls. An attribute read is one more thing it follows, through GetAttributeChangedSignal on that Instance; a `for x in Rock` follows the tag's added and removed signals. The connections end with the label.
  undo:    easy: follow.rs Attr, Tagged; runtime.rs TAG_WATCH

2026-12-14  A stop on the server names the remote's sender and values, and the last calls the server heard
  before:  digging.rivet:7: the body is gone
             in the remote `strike`
  after:   digging.rivet:7: the body is gone
             in the remote `strike`, sent by Cy (9943): strike(Workspace.Quarry.Rock)
             the last calls the server heard, oldest first:
               Bo (9942): pay(Workspace.Quarry.Iron Gate), 3.1 s before
               Cy (9943): strike(Workspace.Quarry.Rock), 0.0 s before
  why:     pain 29. A multiplayer bug needs the order of the calls to be played again, and Roblox's error report gives only the trace. Each server remote writes its call into a ring of twelve (the player, the name, the time and the values as text, made only when a stop prints), so a call costs one table write. Twelve covers a few seconds of play with @limit on; more grows the stop without helping. Values print as Rivet shows them: an Instance by its full name, a struct by its fields. A recording of whole sessions to replay is left for the tools track: it needs a plugin.
  undo:    easy: runtime.rs THREADS heard; luau.rs said_how

2026-12-14  A thread that can't wait is timed: past 4 ms it warns, and it shows in the MicroProfiler by its name
  before:  -- a slow remote is found by opening the MicroProfiler and reading "Script/main" frames
  after:   slow: the remote `crunch` ran 17.6 ms in one go (a frame has 16.7 ms)
           -- and debug.profilebegin("the remote `crunch`") around it
  why:     pain 39. Most handlers can't wait (the compiler knows: waits.rs), so they run in one go, and one that runs long holds the frame. Those are timed with os.clock, two calls per run, and labelled for the MicroProfiler with the same name the stops use. 4 ms is a quarter of a frame at 60 fps: past it, one handler is a visible share of the frame. Once in 30 seconds per thread, so a slow handler on Heartbeat doesn't flood the output. A thread that may wait is not timed, since its time includes the wait; it is still labelled where it starts. The 50,000-enemy step's Luau is byte-for-byte the same as before: it runs its loop in a handler that was already counted.
  undo:    easy: runtime.rs THREADS slow; luau.rs can_wait

2026-12-14  rivet place reads and writes Roblox Archives
  before:  python3 tools/roblox-template.py ~/.cache/rivet/template.rbxl   -- fails once Roblox sends an archive
           rivet place examples/wave-defense --template ~/.cache/rivet/template.rbxl
  after:   python3 tools/roblox-template.py ~/.cache/rivet/template        -- template.rbxl, or template.rbx after mid-January
           rivet place examples/wave-defense --template ~/.cache/rivet/template            -- either one
           rivet place examples/wave-defense --template ~/.cache/rivet/template --archive  -- build/place.rbx
  why:     from mid-January 2027 Roblox saves places to the cloud as archives (platform/roblox.md), so the template download breaks without this. An archive is read and written by Rivet itself (compiler/src/archive.rs: ZIP STORE, CRC-32, SHA-256, BLAKE3 and the manifest, no dependencies), checked as the spec asks, and against the owner's test place saved from Studio. Built from an archive, the place goes back into that archive, every other record and object kept, so the template's scripts kept outside its place file stay. A new archive uses Studio's `blake3-128`. Since step 8, Rivet reads the place file itself and puts such a source (type 0x82) back into the place as text, from the object it names (`project::inline_sources`), since a property's values are one column of one type and Rivet's own scripts are text; before that, the Lune stand-in read it as empty, and such an archive was refused. Proof on real Roblox, 2026-12-14: wave-defense built into an archive, saved as version 16 of the test place, ran there through Open Cloud (Roblox 0.750.0.7502040; after 10 s the workspace held Base 1, Path 5), and the place was saved back unchanged as version 17.
  undo:    easy: archive.rs, project.rs place

2026-12-14  Rivet reads and writes place files itself: Rojo and Lune are gone
  before:  $ cargo install rojo --version 7.7.1 --locked && cargo install lune --version 0.11.2 --locked
           $ rivet place examples/harbor --template template.rbxl
           -- build/standin-rojo.*.project.json, `rojo build`, then a Lune script fills the template
  after:   $ rivet place examples/harbor --template template.rbxl
           built examples/harbor/build/place.rbxl
           built examples/harbor/build/rivet.rbxm
           -- written by compiler/src/place/; nothing else to install
  why:     step 8 and pains 30 and 35: one command, from source, with no tool to install. The binary format, its LZ4 both ways and Zstandard reading (Studio saves every chunk with it) are written from their specifications, about 2,200 lines with no dependency. Every type the format has is read and written back bit for bit. Checked, 2026-12-14: the owner's test place (84 instances, 1,547 property columns, all Zstandard) read and written back reads the same in Rivet and in rbx-dom (Lune 0.11.2 printing every property of every instance); harbor's place and model read in rbx-dom exactly as Rojo's did, and filled into the test place exactly as Lune filled it, but for a UniqueId Lune makes at random; 574 frames written by zstd 1.5.6, from level -5 to 22, decode exactly; all 11 games built with it ran on real Roblox from rivet.rbxm (Roblox 0.750.0.7502040, SerializationService reading the model). An instance that leaves out a property others of its class set gets Roblox's default, which differs from the plain value only for SourceAssetId (-1), as rbx-dom's database has it.
  undo:    medium: place/, project.rs place; the stand-ins are in git history

2026-12-14  `rivet dev`: build and test on every save, shown in Studio by Studio's own Script Sync
  before:  $ rivet place examples/beacons && reopen build/place.rbxl in Studio   -- or Rojo's plugin and `rojo serve`
           $ rivet test examples/beacons                                         -- by hand, each time
  after:   $ rivet dev examples/beacons
           built beacons in 64 ms: 4 scripts changed
           tests: all 9 passed
           In Studio, sync each Rivet folder once: right-click it in the Explorer, then
           Script Sync > Sync with Directory, and pick its folder ("Keep Disk" if asked):
             ServerScriptService.Rivet                 .../beacons/build/studio/server
             StarterPlayer.StarterPlayerScripts.Rivet  .../beacons/build/studio/client
           watching examples/beacons (Ctrl+C stops)

           built beacons in 45 ms: studio/server/main.luau changed
           tests: all 9 passed
  why:     step 8 and pains 30, 33 and 35. Of the ways into an open Studio, Script Sync (Roblox's own, released 2026-06-17) is the only one with nothing to install: every sync tool in research/tooling.md needs a plugin, the Open Cloud instances API writes the cloud place under Team Create rather than the open session, and Studio's MCP server needs a client running beside it. Script Sync carries only scripts and folders, pain 33's complaint, but that is all Rivet puts in a place: a Rivet game makes its world in code, and the owner's world stays in the template. So the build writes each Rivet folder as Script Sync names files (`main.luau` a ModuleScript, `start.legacy.luau` a Script with the Legacy run context as before, `start.local.luau` a LocalScript), writes only the files whose text changed, and leaves them alone on a mistake, so Studio keeps the last good build. Setup is once per place, since Studio remembers a sync. `tests/place.rs` runs `rivet dev` as the owner would, edit, mistake and fix, and checks that the synced files hold exactly the scripts `rivet place` puts in the place; Studio itself can't run here, so the owner tries it. This replaces research/tooling.md's "sync stays the owner's choice": no plugin is needed, and the build folder is no longer a Rojo project.
  undo:    easy: dev.rs, project.rs write_folder

2026-12-14  Step 7 grows Beacons in place, in examples/beacons
  before:  examples/beacons: game 8, about 1,000 lines in eight files: one blaster, a dash, one beacon a side
  after:   examples/beacons: the whole game, about 2,450 lines in eleven files: four weapons, four abilities, relays, turrets, a lobby with picks and ready, a board, results, a shop and a Robux coin pack
  why:     the plan says "game 8, Beacons, grown into" the team game, and step 13 rewrites every game on Rivet's framework: one game grown is one game to rewrite, where a copy beside it would be two. Game 8's forms are all still used here, and its tests and real-Roblox checks grew with it.
  undo:    easy: game 8 is in git history (PR 22)

2026-12-14  `@product(id)`: a developer product is a server remote, given exactly once in the player's save
  before:  MarketplaceService.ProcessReceipt = function(info)
               local player = Players:GetPlayerByUserId(info.PlayerId)
               if not player then return Enum.ProductPurchaseDecision.NotProcessedYet end
               local profile = waitForProfile(player)                      -- by hand, or ProfileStore
               if profile.Data.receipts[info.PurchaseId] then ... end      -- by hand
               profile.Data.coins += 250
               profile.Data.receipts[info.PurchaseId] = true
               if not saveNow(profile) then return Enum.ProductPurchaseDecision.NotProcessedYet end
               return Enum.ProductPurchaseDecision.PurchaseGranted
           end
           MarketplaceService:PromptProductPurchase(Players.LocalPlayer, 3485522871)
  after:   @product(3485522871)
           pub server remote fn coin_pack(player: Player, fighter: Fighter) {
               fighter.coins += PACK_COINS
           }
           coin_pack()        -- on a client: Roblox's purchase prompt
  why:     plan step 7's "a test purchase gives its item exactly once", and pain 21's "a mistake loses progress". Roblox's own guide (create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing, read 2026-12-14) lists the steps: wait for the player's data, check the purchase id, grant, record the id, save, and say PurchaseGranted only after the save. Every one is something a game can forget. Rivet already holds a session-locked save for each player, so the runtime does all of them: the last 100 purchase ids live in the save beside the fields (`rivet_receipts`), a purchase found there is not given again, and the save is written at once, with `PurchaseGranted` only once it went through. A purchase made outside the game (possible since 22 September 2026) waits up to 60 s for the player's save to load. The form is a `server remote fn` because the client calls it and the server runs it, as any remote, with Robux paid between; its second value is the saved struct that records it, so the checker knows which save to write. Its lines can't wait, so nothing happens between the grant and the save. `@limit` is an error on it. Not built: game passes (no game has needed one), and creating the product from the id-less form: the Open Cloud key has no developer-product scope, so the id is written by hand. A refund reaches only an Open Cloud webhook, never the game.
  undo:    medium: check.rs product, product_signature; runtime.rs SAVED ProcessReceipt; luau.rs products

2026-12-14  A map has `clear()`
  before:  for player in Players.GetPlayers() {
               picks.remove(player)
           }
  after:   picks.clear()
  why:     the whole game starts each match afresh: sides, picks, ready, tallies, shields, cooldowns. A list had `clear()`; a map didn't. Luau's `table.clear`.
  undo:    easy: check.rs map methods

2026-12-14  Every shot is the server's; each client draws its own copy from two lists a frame
  before:  -- game 8: each orb a server Part, moved every frame, its CFrame sent to every client by Roblox
  after:   shots_flew.all(flew)      -- once a frame: the shots that left, id, weapon, side, where and how fast
           shots_landed.all(landed)  -- and those that landed
  why:     plan step 7's "many projectiles". A server Part per shot costs a replicated property change per shot per frame. A list of structs on the server, which Rivet keeps one list per field, decides every hit; clients move their own Parts with the same `fly` and `fall` the server uses (rules.rivet), so they agree without sending positions. On real Roblox, twenty players firing every weapon sent 509 shots in ten seconds, up to 64 in flight, with the server at 60 frames a second and no handler past 4 ms. This is game code, not a language form: no new form was needed.
  undo:    easy: shots.rivet

2026-12-14  A function that makes Instances from a list it is given doesn't follow that list
  before:  client fn side_list(list: [Row], side: Side) -> Frame { Frame { for row in rows_of(list, side) { ... } } }
           side_list(results.rows, .Red)     -- the rows stayed as they were when the screen was made
  after:   client fn result_list(side: Side) -> Frame { Frame { for row in rows_of(results.rows, side) { ... } } }
  why:     found by the whole game's check: a `for` in a function's block follows what it reads, and a parameter is read once, when the function is called. Following a value passed in would mean following every caller's value, which the screen check doesn't do yet. Written down here so a later game decides it with code; the game reads the `client var` inside the function.
  undo:    nothing to undo: no form changed

2026-12-14  Every module starts with --!nocheck and --!nolint
  before:  --!optimize 2
           -- Written by Rivet from main.rivet at -O1. ...
  after:   --!nocheck
           --!nolint
           --!optimize 2
           -- Written by Rivet from main.rivet at -O1. ...
  why:     Studio checks every script with no `--!` line in nonstrict mode with the new solver (live for everyone since 2025-11-20, platform/sweep/luau-language.md), and lints it. On Rivet's output `luau-analyze` 0.750 gave one false type error (tests/cases/results.luau, `string.len(text)` after `if text == "" then return ... end`) and 73 lint warnings, all about Luau the owner never wrote. Rivet's checker has already checked the program; Studio's red lines on its output only mislead. Writing Luau types that pass instead would also feed native code, but is a larger job for later, with a speed number. `--!optimize 2` still applies when third. `tests/cases.rs` runs `luau-analyze` over every Luau written, at every level, and it must print nothing.
  undo:    easy: luau.rs, two lines

2026-12-14  A test can wait: it runs on a clock of its own, which its waits move
  before:  test("a round ends when its time runs out") {
               start_round(60)
               await task.wait(30)
           }
           -- error: this test reaches `task.wait` ...: tests run off Roblox, without its services, Instances or waits
  after:   test("a round ends when its time runs out") {
               start_round(60)
               await task.wait(30.5)
               expect(seconds_left == 30)
               await task.wait(30)
               expect(phase == .Over)
           }
           ok    a round ends when its time runs out        -- 60 s of game time, 53 ms for all 7 tests of the case
  why:     pains 28 and 31. Round timers, cooldowns and `after` are game logic, and were the part tests couldn't reach. The tests' module gets a scheduler (runtime.rs TESTS, about 80 lines of Luau): frames of 1/60 s, `task.wait`/`delay`/`spawn`/`defer`/`cancel` on it, `os.clock` and `os.time` reading it; a wait jumps the clock to the next thread due, so a test waits no real time and runs the same every time. Lute 1.0 also has `task`, but its `task.wait` is a libuv timer on the wall clock (lute/task/src/task.cpp at 6de7175, 2026-12-13), so a test of a 60-second round would take 60 seconds, and it would be a second runtime to install beside Luau. A wait resumes on the first frame at or past its time and never on the frame it began, as Roblox's does; threads due on one frame run in the order they began to wait. A stop in any thread fails the test, naming the thread as stops on Roblox do; a wait nothing can end, or past a day of game time, fails it too. `on` handlers stay out: their events are Roblox's.
  undo:    easy: runtime.rs TESTS, TEST_RUNNER; tests.rs OFF_ROBLOX, Walk

2026-12-14  `rivet test --coverage` lists the Rivet lines no test ran
  before:  $ rivet test examples/beacons
           17 tests: 17 passed, 0 failed
  after:   $ rivet test examples/beacons --coverage
           17 tests: 17 passed, 0 failed
           coverage: 105 of 166 lines ran
             rules.rivet:57-59  match side {
             shots.rivet:60     if shot.turret { TURRET_DAMAGE } else { damage(shot.weapon, shot.level, shot.flown) }
             shots.rivet:195    shots.len()
  why:     pain 28: a passing run says nothing about what it left untested. Luau's own `luau --coverage` (since 0.507) counts each Luau line; the line map turns them into Rivet lines, and a Rivet line ran when any Luau written for it did. The count is over every function a test could call, not only those tests do call, so a function nobody tests shows as not run rather than vanishing: with coverage on, the tests' module also holds each function that needs nothing from Roblox and takes no Instance. The tests' own lines are left out. Lines in a row are one entry, shown with the first one's text. The count is at the level given: at -O0 the lines the optimizer folds away, such as a constant `let`, count too (beacons: 110 of 171 at -O0, 105 of 166 at -O1), and the lines listed as not run are the same at both for all four games with tests.
  undo:    easy: tests.rs run_counting, testable, coverage_report

2026-12-14  `rivet profile` names a profile's functions and threads in Rivet
  before:  the Script Profiler's export names the Luau:
             {"Source":"ServerScriptService.Rivet.main","Line":1019,"TotalDuration":10000}
             {"Source":"ServerScriptService.Rivet.main","Name":"step","Line":773,"TotalDuration":8000}
  after:   $ rivet profile examples/wave-defense wave-defense.json
              all   self
            83.3%  16.7%  the `on` at main.rivet:356
            66.7%  66.7%  step, main.rivet:182
            8.3%   8.3%  the remote `build`
  why:     pain 39, with 38. Roblox's profilers sample Luau, and a Rivet game's Luau has the handler as an anonymous function at a Luau line. The writer now notes where each function and thread starts (`Luau::functions`), and `rivet profile` reads Studio's Script Profiler export (JSON, read from Roblox's docs, 2026-12-14) or `luau --profile`'s dump and prints each in Rivet's names, with its time in all and by itself, Luau's collector on a line of its own. With no dump, it runs the program off Roblox under `luau --profile`: the 50,000-enemy step shows `step, main.rivet:65` at 94%. The MicroProfiler already shows each thread that can't wait by the same name (2026-12-14, game 11); on Roblox 0.750.0.7502040 a `profilebegin`/`profileend` pair costs 0.045 µs (middle of 9 runs of 200,000, through Open Cloud), a millionth of game 2's 3.4 ms step, so the labels stay in every build. A profile on real Roblox can't be taken here: `ScriptProfilerService:ServerStart` in an Open Cloud task stops with "lacking capability Plugin", so the owner's export from Studio is the check on Roblox; the reader is tested on the export's documented form with game 2's Luau. Not labelled: functions, since one called in a loop of 50,000 would pay 2 ms a frame and the Script Profiler already samples them by name and line; threads that may wait, since a label can't stay open across a wait; memory categories (`debug.setmemorycategory`), left until a game needs LuauHeap to split its memory.
  undo:    easy: profile.rs; luau.rs named, name_thread; main.rs profile

2026-12-14  A tag struct's field may hold an Instance, read as optional, and `await` waits for it
  before:  pub tag struct Rock: BasePart { ...  zone: int = 1 }
           pub tag struct Gate: BasePart { ...  zone: int = 2 }
           pub fn open(zone: int) -> bool {        -- every gate looked at, matched by a number kept equal by hand
               for gate in Gate {
                   if gate.zone == zone and gate.paid < gate.cost {
                       return false
                   }
               }
               true
           }
  after:   pub tag struct Rock: BasePart { ...  zone: int = 1  behind: Gate? }
           Rock.add(part, ore: ore, hits: toughness(ore), zone: zone, behind: iron)
           pub fn shut_by(rock: Rock) -> Gate? {
               let gate = rock.behind ?? return nil
               if gate.paid < gate.cost { gate } else { nil }
           }
           let vein = await rock.vein ?? return   -- on a client, waits until it has streamed in
  why:     pains 26 and 19. Attributes hold Instances since 2026-07-23, as an InstanceHandle that every client gets and Studio's attribute pane picks (platform/roblox.md), so two tagged things link directly instead of through a name or a number. The field must be optional, since the Instance may be destroyed or not streamed in yet, and the checker then makes every read deal with `nil` (pain 1); `owner: Player` is an error that says `owner: Player?`. A read is `GetAttribute`, `Get()`, then the class (and the tag, for a tag struct) and `Parent ~= nil`. That last test is there because, seen on Roblox, a destroyed Instance stays in the handle on the server with its Parent nil: without it the server would read a destroyed gate as there while a client reads nothing. `await rock.vein` is `Wait()`: a read that can wait is marked as a call that can wait is, and `await` on a field that holds no Instance is an error. Checked on real Roblox, 2026-12-14 (tests/roblox/run.py quarry, 44 checks): every rock past a gate holds it, the server names it when it turns a strike away, the client's label names it, and once the Crystal Gate is destroyed both sides read nil. The read of every tag library for pain 26 still waits for the research thread, as for tag structs themselves.
           Left out: a property that reads such a field follows the field, not the Instance being destroyed or streaming in, since Roblox's attribute signal fires for neither; and `await` waits as `Wait()` does, which on a client may not end for an Instance the server destroyed (Open Cloud runs no client to check it).
  undo:    easy: check.rs tag_fields, attributable; luau.rs attr_reader; waits.rs AttrWait

2026-12-14  Tag structs stay on tag signals and GetTagged: Collections are twice as slow where a tag comes or goes, and late
  before:  rivet_tag_signal("Rock", "BasePart", true):Connect(f)      -- GetInstanceAddedSignal, those tagged already first
           rivet_tagged("Rock", "BasePart")                           -- GetTagged, each tested with IsA
  after:   -- the same: CollectionService:CreateCollection("BasePart.Rock", game) was timed and left out
  why:     pains 26 and 18; the brief was to move `on Rock.added`, `Rock.removed` and `for rock in Rock` onto Collections if that is no slower on Roblox and the runtime gets shorter. On Roblox 0.750, 10,000 parts, middle of nine (bench/tags): adding takes 17.3 ms on tag signals and 37.7 on a Collection, starting with all of them tagged 26.5 and 36.8, removing 13.8 and 29.8, and a loop's Collection alone makes every AddTag twice as slow (7.7 and 17.0). A loop is faster on a Collection (3.3 and 1.4; 7.2 and 2.6 reading a field each), but a Collection takes in a tagged Instance only at the next resumption point, so `Rock.add(part)` then `for rock in Rock` would miss it, and `on Rock.added` runs for those tagged already a resumption point later: game 11 on Collections passed 42 of its 44 checks on real Roblox, the two that failed being labels not yet there. Loops alone on Collections would need a list of Rivet's own additions beside each to stay right, and still slow every tag change, so the runtime would grow, not shrink.
  undo:    easy: runtime.rs TAGS; bench/tags times both ways

2026-12-14  A string a client sends is valid UTF-8 of at most 200 characters, unless `@limit` names it
  before:  @limit(per_second: 2)
           server remote fn release(player: Player, text: string) { ... }
           -- Luau: if not (type(text) == "string") then return end
  after:   @limit(per_second: 2)
           server remote fn release(player: Player, text: string) { ... }
           -- Luau: if not (type(text) == "string" and #text <= 800 and (utf8.len(text) or 201) <= 200) then return end
           @limit(per_second: 1, text: 500)
           server remote fn shout(player: Player, text: string) { ... }
  why:     pain 16. Roblox's security guide (client-server-boundary.md, changed 2026-07-28) warns of strings sent very long to make the server work, and asks for strings a client sends to be valid UTF-8, since a data store turns away anything else: a wish written into a save would then lose the save (pain 21). Characters, not bytes, since a game's limits are in letters and an emoji is 4 bytes; `#text <= 4 * n` first, so `utf8.len` never walks a megabyte. 200 is a judgement: above any string a Rivet game sends (Lanterns' wish, 60 letters, whose own rule still tells the player), small enough that the work a string makes stays small. The cap goes in `@limit` beside `per_second` rather than an option of its own: one option holds what each player may send, and a later `@limit(items: 20)` on a list fits it. A dropped call is silent, as a failed type check is, and spends the player's `per_second` turn, since the rate limit runs first. Checked on real Roblox (tests/roblox/run.py limit): 20 é's (40 bytes) pass a cap of 20 and 21 don't; 200 and 1,000 pass and 201 and 1,001 don't; an invalid byte, a surrogate's encoding and a megabyte are dropped.
  undo:    easy: check.rs limit, luau.rs sent_check

2026-12-14  A run on real Roblox sends the game's model beside the task, not inside it
  before:  tools/roblox-run.py pastes build/rivet.rbxm into the task's script as base64
           -- a script holds at most 4 MB, so a model past 3 MB can't run
  after:   tools/roblox-run.py uploads build/rivet.rbxm as the task's binary input
           local MODEL: buffer = ({...})[1].BinaryInput   -- tools/roblox-task.luau
  why:     Open Cloud takes up to 100 MiB beside a task (Luau execution reference, stable, read 2026-12-14), and SerializationService reads the buffer as it comes. Tasks and binary inputs are 5 a minute per key owner, shared by every thread's runs, so a 429 is now waited out 15 s at a time, up to nine times, where before it gave up after 15 s. Checked on Roblox 0.750.0.7502040, 2026-12-14: all 12 projects in examples/ ran as before; a program of 80,000 numbers (a 468 KB model, 20 times harbor's 23.5 KB) and one of 700,000 (4.09 MB, past what the old script could hold) ran and printed the right totals; the tests/roblox checks, which send Luau files as the script and no model, pass as before.
  undo:    easy: roblox-run.py binary_input, roblox-task.luau

2026-12-14  `rivet publish`: the game built into the place as it is on Roblox, and uploaded through Open Cloud
  before:  $ python3 tools/roblox-template.py ~/.cache/rivet/template
           $ rivet place examples/keep --template ~/.cache/rivet/template
           -- then open build/place.rbxl in Studio and publish it by hand
  after:   $ rivet publish examples/keep 126266032320624
           saved version 3 of place 126266032320624 (game 10787179085)
           $ rivet publish examples/keep 126266032320624 --live --restart
           published version 4 of place 126266032320624 (game 10787179085)
           restarting 0 servers on older versions, with 0 players
  why:     the plan's own example of an Open Cloud API the rivet command should use (pains 30, 35). It downloads the place as it is now (Asset Delivery), puts Rivet's folders in as `rivet place --template` does, so the owner's world and settings stay, and uploads it through Update Asset, which the place-publishing guide now names (read 2026-12-14). A saved version is the default: no live server runs it until it is published, in Studio or with `--live`. `--restart` restarts only the servers on older versions of that place (`excludeCurrentVersion`). After the upload it downloads the version back and checks Roblox kept this build's `ServerScriptService.Rivet.main`, so "saved" means saved. Each upload keeps its line maps in `build/published/<place>-<version>/`, which builds leave alone, for `rivet errors`. Rust's standard library has no HTTPS and the compiler has no dependencies, so requests go through the system's `curl` (Windows 10 1803 on, macOS, Linux), with the key from `$ROBLOX_API_KEY` passed on curl's standard input, never its command line. Checked, 2026-12-14, on "Rivet publish check" (place 126266032320624), a place made for it in the test game, never the owner's test place: hello saved as version 2 (a Luau execution task on that version required Rivet's scripts and printed 42), coin-field as version 3 (Asset Delivery gave it back with this build's scripts), then tests/roblox/oops published as version 4 and played on a live server; Update Asset gives back the same version when the place is unchanged. `tests/cloud.rs` checks the requests in order against a stand-in server.
  undo:    easy: publish.rs, cloud.rs; the key needs universe-places:write to save, universe:publish to publish, universe:write to restart, legacy-asset:manage to download

2026-12-14  `rivet errors`: a live game's errors, named by the Rivet lines of the version that ran
  before:  -- Creator Hub's server logs, for a stop outside a thread:
           ServerScriptService.Rivet.main:153: the server's first run stops on purpose
  after:   $ rivet errors tests/roblox/oops
           place 126266032320624, version 4: 2 errors on 1 server, 0 play sessions

           main.rivet:24: the server's first run stops on purpose
             1 time on the server, last at 2026-12-14T15:34:18.066Z
             stack:
               main.rivet:24
  why:     pains 20 and 39. For each of the last versions published from the project (3 unless given), it lists the servers that ran it, reads their logs and the client logs of each play session on them (Observability API, read 2026-12-14; severity 3 is an error, checked on Roblox), keeps the errors, counts repeats, and names every Luau line of Rivet's modules, server or client, through the line map kept when that version was published, so a later build can't shift them. A stop in a thread already names its Rivet lines on Roblox (game 10); this covers the rest: the top level, and the stack. Server logs, not the Error Report: they come per server with the full message and stack, and the report needs each error's hash from an analytics query first. Checked on Roblox 0.750.0.7502040, 2026-12-14: tests/roblox/oops published live to the check place, a server started there, and its stop came back as `main.rivet:24`, the right line, about 3 minutes later, as Roblox's post says logs take. With the owner joined (direct joins on for the check place, 17:51 UTC), a client's stop came back from its play session's log as `main.rivet:20`, with the `after` it started in. A stop on a server's first run disconnects every handler that run made (checked with a Luau execution task: a handler connected before a module's top-level `error` never runs), so tests/roblox/oops now stops at the start in its second file, `rules.rivet`, for the line map of several files: with the owner joined again (18:08 UTC), version 6's server stop came back as `rules.rivet:2: an int // by 0` (Roblox wrote `ServerScriptService.Rivet.main:13`) and the client's as `main.rivet:13`.
           Structured logs stay unused: `LogService:Error` in Roblox's server logs carries no stack trace ("a known issue", Roblox's server-logs post, read 2026-12-14) and was reported to still print inside `pcall` (platform/roblox.md). Stops keep `error()`; see "Stops grouped in the Error Report" under Start now.
  undo:    easy: publish.rs errors; the key needs universe:read

2026-12-14  Rivet's editor support is its own language server, `rivet lsp`, inside the compiler
  before:  -- Luau: install luau-lsp, point it at Roblox's definitions, run Rojo for a sourcemap so it knows
           -- the place's tree, and set its flags; its types are checked in the editor only (pain 3)
  after:   -- install rivet-vscode-win32-x64.vsix (it carries rivet.exe), open a game's folder
           let past = math.min(1, (flown - FULL_REACH) / (ORB_REACH - FULL_RACH))
                                                                    ~~~~~~~~~ no name `FULL_RACH` here
                                                                              help: did you mean `FULL_REACH`?
  why:     step 9 and pain 32. The editor asks the compiler itself: the same lexer, the same checker and the same errors `rivet build` gives, on the unsaved text of every file of the game, so the editor and the build never disagree, which is pain 3's other half. Written in the compiler with no dependency (Language Server Protocol 3.17 over stdin and stdout, JSON by hand, `compiler/src/editor/`); a change checks the whole game again, so there is nothing to keep in step and no cache to go stale but each file's `use`s, kept by the hash of its text. Measured on the release build, 2026-12-14: Beacons' 2,445 lines show a typed error in 8 ms, answer a hover in 0.1 ms and complete in 10 ms, in 12 MB; a made-up game of 55,951 lines shows the error in 105 ms and completes in 105 ms, in 100 MB, against the research bar of under 100 ms on 49,000 lines (research/editors-packages-runtimes.md). Past that size the next step is checking only the files that changed. The checker notes what each name means as it resolves it (`names.rs`); completion, go to definition, references, rename and hover read that. The VS Code extension only starts the server: vscode-languageclient 12.0.0 bundled by esbuild, and `rivet.exe` inside the package, as the three language servers in the collection's pain 32 list ship theirs (luau-lsp af698a2, Instar 45bc679, lunaut 12c5c96, each on vscode-languageclient with its binary in a per-platform package); the other seven projects on that list are a grammar, editor plugins for Neovim, Zed and JetBrains, and Studio plugins. Proved in VS Code 1.150.0 itself, run headless on a small game of five files made for the tests (`compiler/tests/editor/game`, `editors/vscode/test`): a typed mistake shows its error before the file is saved, and the colours, completion, definition, rename, hover and format all answer. The owner tries it in their own editor.
  undo:    easy: compiler/src/editor/, names.rs, editors/vscode/

2026-12-14  A name's colour is what the checker says it is
  before:  -- a TextMate grammar guesses from the text: `Side` capitalised looks like a type, `level` like any name
  after:   pub fn other(side: Side) -> Side {      -- side: parameter, Side: enum
               match side { Red => .Blue ... }     -- Red, Blue: enum cases
           math.floor(full * 0.5)                  -- math: library, floor: function, full: a `let`
           fighter.coins += KILL_COINS             -- coins: field, KILL_COINS: a `let` from rules.rivet
  why:     the plan asks that the colours come from how the compiler reads the code, so they always match the language. Every name gets its colour from the checker's own resolution (semantic tokens), with standard token types so every theme colours them: a field, a case, a parameter, a `let` (read only) or `var`, a function, a struct, an enum, a type parameter, a Roblox class, property, method or event, a library. A test reads every case and every game and finds no name left uncoloured. While a line doesn't read yet, names keep the colours they had. The TextMate grammar the extension ships is written by the compiler from the lexer's words (`editor/grammar.rs`, checked by a test), and colours only what the lexer alone knows: words, strings, numbers, comments, operators, so it can never say something the checker doesn't. It also colours ```rivet blocks in Markdown, such as language.md.
  undo:    easy: editor/analysis.rs colours, editor/grammar.rs

2026-12-14  Renaming a saved field keeps old saves: the rename writes `@was`
  before:  saved struct Fighter {
               coins: int = 0
           }
           fighter.coins += KILL_COINS
  after:   saved struct Fighter {            -- F2 on `coins`, `gold`
               @was(coins)
               gold: int = 0
           }
           fighter.gold += KILL_COINS        -- and every other use, in every file
  why:     pain 27, renaming a field means finding every use by hand, and pain 22, a renamed save field loses progress. A rename changes every use the checker resolved to that thing, across files, and then checks the renamed game: a name that would hide, or be hidden by, a name already there is refused. A field whose name is outside the code, in a save (a saved struct, or a struct a saved field holds) or as an attribute (a tag struct), gets `@was(old)`, so old saves and Studio's attributes still load. What can't keep its old name is refused with why: a saved struct's name (it names the data store), a tag struct's name (it is the tag on Instances in the place), a case of an enum a save holds, and a field that already has a `@was`. Roblox's and Luau's names are not renamed.
  undo:    easy: editor/server.rs rename

2026-12-14  Saved structs are saved at Roblox's restart notice; a game hears it through Roblox's own event
  before:  -- a restart scheduled for an update or Roblox's maintenance, usually 30 minutes ahead:
           -- nothing happens until BindToClose, which has 30 seconds for every player's save
  after:   -- Rivet's saving writes every player's save at once, keeping each lock, as the notice comes
           on game.ServerRestartScheduled |at, source, attributes| {
               let left = at.UnixTimestamp - DateTime.now().UnixTimestamp
               if source == Enum.CloseReason.RobloxMaintenance {
                   print("Roblox restarts this server in {left} s")
               }
           }
  why:     pain 21. `DataModel.ServerRestartScheduled` (Roblox, 2026-06-18) fires on the server when a delayed restart is scheduled, and for Roblox's maintenance since 2026-07-24, usually 30 minutes ahead; delivery is best effort, so the minute timer and BindToClose stay. Every save is written at the notice rather than spread out: it is the same burst BindToClose already makes, minutes earlier and with no deadline. The lock is kept, since the players are still playing; leaving or shutting down lets go as before. No Rivet form for the notice: `on game.ServerRestartScheduled` is already typed from Roblox's API (`at: DateTime`, `source: Enum.CloseReason`), as games already hear `Players.PlayerAdded`, and a Rivet name for it would only rename one event. The runtime connects after the game's own `on`s, so a handler that changes a saved field before it waits is in that save. Checked on real Roblox (`python3 tests/roblox/run.py restart`, two test players, real data store): at the notice both saves were written within 0.5 s, with the handler's change, still locked. The notice there is stood in: no script can fire it, and Roblox sends it only to game servers of the published version. On 2026-12-14 a delayed restart of the test place through Open Cloud (`POST /server-management/v1/universes/{id}/restarts`, beta) restarted the one live server, of published version 13 with one player, while a Luau execution task of version 17 running at the same time never heard the notice, and the restart forecast lists no execution server; so the real notice needs a played server.
  undo:    easy: runtime.rs SAVED, the ServerRestartScheduled connection

2026-12-14  Structs and enums take type parameters, as functions do (planned)
  before:  struct Request {
               done: fn(Outcome)        -- one struct per type a queue holds, or none checked
           }
  after:   struct Request[T] {
               done: fn(Outcome[T])
           }
           enum Outcome[T] {
               Done(value: T?)
               Failed(error: StoreError)
           }
           let clicks: Signal[int] = Signal()
  why:     the syntax on real code (research/real-code.md): 3 of 6 files need a type that holds another, Lapis's request queue, UpsideEngine's listeners, luau_scheduler's Set[Node]. `[T]` after the name, as for functions and Result, so one form; the parser already read it and the checker already called it planned, but language.md showed no sample. Built when a game needs it.
  undo:    easy: language.md's sample

2026-12-14  `catch` before a Roblox call gives its error as a value (planned)
  before:  fn get_once[T](store: DataStore, key: string) -> Result[(T?, DataStoreKeyInfo?), string] {
               Ok(try await store.GetAsync(key))
           }
           match await get_once(request.store, request.key) {
               Ok((value, info)) => request.done(.Done(value, info))
               Err(message) => await self.retry(request, StoreError.roblox(message))
           }
  after:   match catch await request.store.GetAsync(request.key) {
               Ok((value, info)) => request.done(.Done(value, info))
               Err(message) => await self.retry(request, StoreError.roblox(message))
           }
           let name = catch await Players.GetNameFromUserIdAsync(id) ?? "someone"
  why:     real code mostly handles a failed call where it happens: `pcall` 2.2 times per 1,000 lines and a function given to it 1.3 (research/forms/counts.md), while `try` only passes the error up, so Lapis's queue needed three functions that existed only to turn a failure into a value. A word in front, as `try` and `await` are, giving the Result that `match` and `??` already take apart: one error value, no new form after it. Zig's `f() catch |e| { }` puts a block form after the call that nothing else uses; Swift's `try?` loses the message. `catch` is now reserved: it was a plain name only in tests/cases/luau-soft-words, which now says `implements`, and `x.catch(...)` on a Luau library still reads.
  undo:    easy: lexer.rs, parser.rs, tree.rs, rivet.y

2026-12-14  A function that makes an Instance takes a block of children (planned)
  before:  let list = scroll_area(theme: theme, size: props.size)
           Frame(Name: "VirtualHost", Parent: list) { ... }   -- outside the tree, after it is made
  after:   scroll_area(theme: theme, size: props.size) {
               Frame(Name: "VirtualHost") { ... }
           }
  why:     Pantheon's VirtualList gives its rows to a ScrollArea component, as React, yaruil and make-jsx pass children to a component function (research/screens.md); Rivet's block after a call made only a constructor's children. The rule screens already have, "an Instance's children go in a block after it", now reaches the function that makes it: the block's Instances go into what it gives, after its own children, and the tree goes into its parent at once as before. A block after a function that gives nothing stays a passed block (`after(5) { }`), so the two read apart by what the call gives, and the parser already read both.
  undo:    easy: language.md's sample

2026-12-14  Game 12 is Starfall: stars fall, break into motes, and players gather the dust
  before:  -- open pains after game 11, by rank: 13 (21st, taken by the thread making remotes unreliable, packed and capped), 36 (24th), 38 (34th)
  after:   examples/starfall: 630 lines in seven files, answering 36 and 38 with `entity struct`
  why:     Track 1 picks the highest-ranked open pain that no running thread holds. 36 (fast code means awkward rewrites: one list per field by hand) and 38 (many small tables mean collector pauses) have one answer: a form whose things are kept by field, so the fast layout is what the code says. A game with thousands of short-lived things shows both: motes come and go by the hundred each second.
  undo:    easy: examples/starfall

2026-12-14  `entity struct`: a column per field, and a handle per thing
  before:  struct Orb { at: Vector3, flown: number = 0, done: bool = false }
           let orbs: [Orb] = []
           orbs.push(Orb(at: from))
           for orb in orbs { if hits(orb) { orb.done = true } }   -- passing `orb` keeps a table per orb
           orbs.retain(|orb| not orb.done)
  after:   entity struct Mote { at: Vector3, age: number = 0 }
           let mote = Mote.add(at: from)        -- a handle: a whole number
           for mote in Mote { if hits(mote) { Mote.remove(mote) } }
           Mote.has(mote)   Mote.len()          -- `Mote(...)`, saving one and sending one are errors
  why:     pains 36 and 38. The list of structs is kept by field only while no item leaves the list (storage.rs), and real games pass items to functions, as Beacons does, so they get a table each, made and dropped by the hundred each second. An entity struct is kept by field always: a handle is a number, so passing one costs nothing, and things are removed by name, not by a flag and a `retain`. Its things live on one side (`client entity struct` for each client's own), can't be saved or sent, and a loop over them can't wait, since others may be removed meanwhile. This was language.md's planned form, written there as `enemy.remove()`; `Mote.remove(x)` matches `Spinner.remove(x)` of tag structs. A tag struct stays the form for Instances that Roblox copies to clients.
  undo:    medium: check.rs entity_call, luau.rs entity_table, runtime.rs ENTITIES, entities.rs

2026-12-14  A thing keeps its slot; a handle is the slot and how many things the slot has held
  before:  local Mote = rivet_entity(...)        -- rows packed on Heartbeat; a handle maps to its row
           Mote.at[Mote[6][mote] or rivet_gone(Mote)]
  after:   local Mote_at, Mote_speed = Mote.at, Mote.speed
           Mote_at[rivet_slot(Mote, mote)]      -- slot = mote % 2^24, checked against the slot's handle
  why:     measured on the 50,000-mote step (bench/mote-step): handles mapped to rows that were packed between frames ran 10.6 ms a step against the hand-written bar's 4.1, with steps up to 41 ms, since the map from handle to row is a hash that grows with every handle ever given; and off Roblox, with no frames, rows were never packed. With fixed slots the column read needs no map, nothing waits for a frame, and a freed slot is used again, so the columns never grow past the most things at once. A handle is never given twice (the count in it goes up), so an old handle never reads a new thing. The cost: one added during a loop may take a removed one's slot and be visited, as in most ECS libraries; the language says so.
  undo:    medium: runtime.rs ENTITIES, luau.rs entity_table

2026-12-14  A read in a loop over things, or in a function given one, uses the slot in hand
  before:  local function drift(mote, dt)
               local speed = Mote_speed[rivet_slot(Mote, mote)] - ...
               Mote_at[rivet_slot(Mote, mote)] = Mote_at[rivet_slot(Mote, mote)] + speed * dt
  after:   local function drift(mote, dt, mote_slot)       -- the loop calls drift(mote, dt, _19)
               if not mote_slot then mote_slot = mote % 16777216 ... end
               local speed = Mote_speed[mote_slot or rivet_slot(Mote, mote)] - ...   -- the first read checks
               Mote_at[mote_slot] = Mote_at[mote_slot] + speed * dt
  why:     hard limit 2. At -O1 (entities.rs), a read where nothing since the iteration or call began can have removed one, or waited, uses the slot: a loop's slot holds a thing, and a function's, given by the caller or found once, is checked at the first read on each way through, so a removed one still stops at the line that reads it (hard limit 1: -O0 reads every field through `rivet_slot`, and both print the same). Steps on the 50,000-mote step, off Roblox, middle of nine: every read through the handle 10.6 ms; the slot found once per call, 6.8; given by the loop, 4.8; checked once, 4.50 interpreted and 2.70 native, against the hand-written bar's 4.00 and 2.68, and a table per mote's 4.60 and 3.67. The gap left interpreted is the handle check itself, which the bar doesn't make.
  undo:    easy: luau.rs slot_params, find_slots; entities.rs

2026-12-14  A test may read `math.pi`
  before:  test("a burst throws its motes around a ring") { ... math.pi ... }
           -- error: this test reaches Roblox (math.pi)
  after:   -- runs off Roblox, as math.floor does
  why:     tests.rs took every global a test reaches for Roblox's; Luau's own libraries are there off Roblox too.
  undo:    easy: tests.rs

2026-12-14  The Luau Rivet writes carries each local's type, so native code takes the fast path
  before:  local function hurt(body, amount, by)
           for _, g in goals do
               local e_health = enemies_health[e]
  after:   local function hurt(body: {any}, amount: number, by)
           for _, g: {any} in goals do
               local e_health: number = enemies_health[e]
  why:     step 12 and hard limit 2. Luau's native code reads a local's annotation and drops the checks it makes redundant (platform/luau.md, 0.703; Roblox 701: property reads "up to 20x faster when locals are properly type-annotated"). Off Roblox, Luau 0.750: the swarm's move loop takes 0.77 ms native untyped and 0.17 to 0.20 typed; the towers went from 4.13 to 2.44 ms native, ahead of the target's 2.84. Interpreted Luau ignores the types. Rivet writes a type only where it knows it: `number`, `boolean`, `string`, `vector`, a Roblox class by name, `{any}` for a list, map or struct, `T?` for an optional; a function or an unknown Roblox value stays bare. A wrong annotation in Luau only costs speed, never changes a result.
  undo:    easy: luau.rs luau_type, typed_name

2026-12-14  An optional field in a list of structs holds `false` for nothing, so its column has no holes
  before:  mobs.burning[_5] = burning                -- nil leaves a hole: the column turns into a hash table
           local ends = mobs_burning[mob]
           if ends ~= nil then
               mobs_burning[mob] = nil
  after:   mobs.burning[_5] = burning or false
           local ends: number? = mobs_burning[mob]
           if ends then
               mobs_burning[mob] = false
  why:     step 12. A Luau array with a nil in it moves the rest into its hash part, and every read and write after pays for it: the swarm's `burning` column cost most of its step (10.1 ms to 3.5 interpreted, 8.2 to 1.7 native, off Roblox). Only optionals of a value that is never `false` are stored this way (not `bool?`, not `any?`); `if let`, `== nil` and `~= nil` test against `false` directly, and any other read gives back nil (`col[i] or nil`). A struct alone, or a map, still holds nil: no array to keep.
  undo:    easy: storage.rs nil_as_false, luau.rs false_column

2026-12-14  `math.floor(a / b)` is written as Luau's `a // b`; `x // y` of two constants is folded
  before:  local _1 = math.floor((x + 500) / 30) + 1
  after:   local _1 = (x + 500) // 30 + 1
  why:     step 12. Luau defines `//` as `floor(a / b)` (VM/src/lnumutils.h `luai_numidiv`, 0.750), so the result is the same bit for bit, without a global read and a call. The towers' cell lookup ran in every inner loop.
  undo:    easy: luau.rs floor division, optimize.rs FloorDiv

2026-12-14  A field set and read again in the same block is read from a local
  before:  enemies_health[e] = e_health + 1
           local _9 = pick(enemies_health[e] % 4)
  after:   local e_health_: number = e_health + 1
           enemies_health[e] = e_health_
           local _9 = pick(e_health_ % 4)
  why:     step 12. The read was a table read the write had just made. The value goes in a local first, the field takes it, and later reads in the block take the local, until anything in between could change the field (a call, a wait, a write through another name), as the existing sharing of reads already decides. Same at -O0 and -O1 by the case tests.
  undo:    easy: share.rs forward

2026-12-14  `@native` on functions with a loop, the functions they call in it, and every-frame handlers
  before:  local function step_dummies(now: number, dt: number)
           RunService.Heartbeat:Connect(rivet_thread("`on` at main.rivet:379", function(dt: number)
  after:   @native local function step_dummies(now: number, dt: number)
           RunService.Heartbeat:Connect(rivet_thread("`on` at main.rivet:379", @native function(dt: number)
  why:     step 12. Roblox runs native code only where it is asked for, on servers, Android and Studio (platform/luau.md, "manually placed `--!native` comments are currently required"). Rivet asks for it where the time goes: a function or closure with a loop of its own, the functions called inside those loops, `on` handlers of Heartbeat, Stepped, RenderStepped, PreSimulation, PostSimulation, PreAnimation or PreRender, and `after` and `spawn` bodies with a loop. Not the whole script (`--!native`): code that runs once would spend the native budget for nothing (platform/luau.md, 0.602: past the limits a function runs as bytecode). Luau execution tasks through Open Cloud run no native code (`--!native` changed nothing there, 1.08 against 1.06 ms, 2026-12-14), so native is measured off Roblox.
  undo:    easy: luau.rs native_fns, native_head

2026-12-14  Vector3 methods that give the same result on Roblox are written as `vector` calls
  before:  if vector.magnitude(offset) <= 8 and vector.normalize(offset):Dot(front) > 0.3 then
  after:   if vector.magnitude(offset) <= 8 and vector.dot(vector.normalize(offset), front) > 0.3 then
  why:     step 12. `vector.dot` and its kin are fast calls; `:Dot` goes through Roblox's method lookup. Checked on Roblox 0.750.0.7502040 (bench/vector-twins, 2026-12-14) over 78,400 pairs of vectors with zeros, negatives, infinities and NaN: Abs, Ceil, Floor, Sign, Cross and Dot give the same bits as `vector.abs`, `ceil`, `floor`, `sign`, `cross` and `dot`, in 18 to 20 ns against 29 to 38. Angle, Lerp, Max and Min differ on some pairs (Angle by rounding, Lerp at 1 with an infinity, Max and Min with NaN), so they stay methods.
  undo:    easy: luau.rs VECTOR_TWINS

2026-12-14  A child found by its name: a `type` names what an Instance holds
  before:  let models = assets.FindFirstChild("chests") ?? return
           let template = models.FindFirstChild(root.model) as? Model ?? models.FindFirstChild("defaultChest") as? Model ?? return
           let controller = await model.WaitForChild("AnimationController", 10) ?? return
           let animator = controller.FindFirstChildOfClass("Animator") as? Animator ?? return
           let open_animation = await model.WaitForChild("chestOpen", 10) as? Animation ?? return
           if let glow = model.FindFirstChild("Glow") as? BasePart { ... }
  after:   type ChestModel = Model {
               AnimationController: AnimationController { Animator: Animator }
               chestOpen: Animation, chestOpenLoop: Animation
               Glow: BasePart? { ParticleEmitter: ParticleEmitter? }
           }
           type Assets = Folder { chests: Folder { defaultChest: ChestModel } }
           let template = assets.chests.FindFirstChild(root.model) as? ChestModel ?? assets.chests.defaultChest
           let animator = model.AnimationController.Animator
           let open_track = animator.LoadAnimation(model.chestOpen) ?? return
           if let glow = model.Glow { ... }
  why:     pains 19 and 26, and Rivet's longest common form (research/forms: a child by name is 34.7 per 1,000 game lines). One check, `as?`, for the whole tree, then reads with no string, no class and no `?? return`; a misspelt child is a compile error with "did you mean". Read beside every library in the collection that types an Instance's children: Validark's validate-tree, promise-tree and promise-character (a tree table checked at run time, the promise ones waiting for it), t's `t.children` (the same, refusing two children of one name), Flamework's guards from `Model & { Glow: BasePart }` and flamework-instance-parser, @rbxts/atomic-binding, the .d.ts files roblox-ts games write for their place (zombie-strike, Blackout, eatventure: `interface ReplicatedStorage { Assets: Folder & {...} }`), and luau-lsp's sourcemaps from Rojo, Argon, Azul and rbxsync, which type children from the place itself. Loom only finds a child by class and Alloy has none; strict-instances types classes, not children. Rivet takes the declared tree that t, Flamework and the .d.ts files share, since it types what a place can't: a parameter, a clone, a character, a model picked by an attribute's string (the chest is one), and it needs no place downloaded to build. The declaration is a `type` with a block of children, the same braces as a struct's fields, so it reads as what it is: a class and what it holds. A child named like a member of its class (`Name`) is an error, since `x.Name` must mean one thing. The first child of a name is taken, as `FindFirstChild` takes it. Tried on the same code: treasure-chests.rivet 4,811 characters to 4,616, 22 child names in strings to 6, one line longer for the 9 lines that declare it; Beacons 596 lines to 592, its `humanoid_of` and `root_of` one `body_of`; Keep and Lobby the same. Checked on real Roblox 2026-12-14: Beacons (tests/roblox/run.py beacons, a match by twenty players) and Keep pass; a model with a child of the wrong class is not a chest, a missing optional child reads nil, and a required child taken away after the check stops with "Full has no Controller" at main.rivet:22.
           Speed, on real Roblox, 100,000 calls each: finding a player's root through `body_of` costs 0.81 µs against the old helper's 0.44 and hand-written Luau's 0.30-0.34, which checks no class. The rest is `as?` looking at each child's class, which stays, and each read finding the child again. `as?` skips the class it already knows (`player.Character` is a Model), and a required child's read does not look at its class again.
           Left out: `as?` looks once and does not wait for children to stream in (the original chest code waited up to 10 seconds; `await x.WaitForChild("A", 10) as? T` still does); a type with children over a remote; the children Roblox makes itself, such as a Player's Backpack, which are still found by name; `type X = int` without children.
  undo:    medium: parser.rs children, check.rs kid_fields, luau.rs kids_table, runtime.rs AS_KIDS, CHILD, CHILD_SURE

2026-12-14  "Did you mean" counts two swapped letters as one slip
  before:  chest.Glwo   -- error: `Chest` has no child `Glwo`, and Model has no `Glwo`
  after:   chest.Glwo   -- the same, and: help: did you mean `Glow`?
  why:     the distance behind every suggestion counted a swap as two changes, too far for a four-letter name. Optimal string alignment counts it once; tag-errors gained a suggestion it lacked.
  undo:    easy: check.rs edit_distance

2026-12-14  `rivet add`: one command puts a package in a game, from Wally's registry, a folder or git
  before:  # wally.toml
           [dependencies]
           AStar = "daemon6109/astar-pathfinding@1.1.8"
           $ wally install                 -- then a Rojo project that maps Packages into the place
  after:   $ rivet add examples/hedge daemon6109/astar-pathfinding as astar
           fetching daemon6109/astar-pathfinding@1.1.8
           added astar = "daemon6109/astar-pathfinding@1.1.8" to rivet.toml
           daemon6109/astar-pathfinding@1.1.8: `use astar`, then astar.AStar(), astar.Grid(), ...
           $ rivet add examples/hedge ../shapes          -- a Rivet package: a folder with lib.rivet
           $ rivet remove examples/hedge shapes
  why:     step 10 and pain 34. Wally's registry, not a new one: it is where the packages are, and the research (research/editors-packages-runtimes.md, packages) found it the only one of three managers that installed the four real projects' dependencies here (photobooth's only with its lockfile). Rivet reads its index repository and its API itself (`Wally-Version: 0.3.2`, its newest stable release on 2026-12-14), through the system's `curl` like `rivet publish`, so the machine's certificates and proxy work, where ember failed on this proxy. `rivet.toml` names each package by the name the code gives it; `rivet.lock` holds each exact version and a BLAKE3 hash of its ZIP file, which a later download must match; `packages/` holds the files, and a game commits them, so a build or `rivet test` never needs the network (game 13 does). The place gets `Packages` beside the game's modules, laid out as Wally lays it out, so a package's own requires, Roblox's or string ones, find its dependencies unchanged; tests off Roblox get the same tree as files. A Rivet package is copied from a folder, or fetched with git at a commit the lock keeps. Checked against the real registry, 2026-12-14: daemon6109/astar-pathfinding 1.1.8 (game 13) and sleitnick/component 2.4.10 with its four dependencies; `tests/packages.rs` covers the rest against a stand-in registry. pesde's registry, Rivet packages that use packages, and two versions of one Rivet package are left for later (state.md, Start now).
  undo:    medium: compiler/src/packages/, project.rs build, main.rs add/remove

2026-12-14  Versions: one per line of versions, side by side across lines, and the lock's version stays while it fits
  before:  -- Wally, photobooth: trove `1.5.1` and `=1.5.1`
           All possible candidates for package sleitnick/trove@=1.5.1 (Shared) conflicted with other packages
           -- ember, avalog: Squash `^2.5.0` and `>=4.1.0`
           Dependency conflict in the roblox tree
  after:   -- trove 1.5.1 meets `1.5.1` and `=1.5.1`: one copy
           -- Squash 2.5.0 for avalog, 4.1.0 for model-squash: two copies, each package finds its own
  why:     the research's two failures, at their source. Requirements are grouped by the line of versions they fall in (`1.x`, `0.2.x`, `0.0.3`: what a caret takes); one line gets the newest version that meets every requirement on it, and requirements on two lines get one version each, in `packages/_Index/scope_name@version`, which is how Wally keeps two. A requirement that no version meets beside the others in its line gets its own version too, rather than failing. A version in the lock is kept while it still meets its line, so `rivet add` of one package never moves another. `semver.rs` and its unit tests (two lines side by side, one version that fits both, a locked version stays), and `tests/packages.rs` (vec 0.1.4 beside 1.2.0, a newer release doesn't move a locked game).
  undo:    easy: packages/mod.rs resolve

2026-12-14  A Luau package is used whole, typed from its own annotations, and read like Rivet
  before:  local AStar = require(ReplicatedStorage.Packages.AStar)
           local grid = AStar.Grid({ width = 13, height = 13, blockProbability = 0 })
           local node = grid:getNode(x, y)
           if node then node.walkable = false end
           local path = AStar.AStar({ grid = grid }):findPath(1, 1, 13, 13)
  after:   use astar
           let grid = astar.Grid(width: 13, height: 13, blockProbability: 0)
           let node = grid.getNode(x, y) ?? continue
           node.walkable = false
           let path = astar.AStar(grid: grid).findPath(1, 1, 13, 13) ?? return cells
  why:     `use astar` alone, then `astar.name`, as a library such as `math` is: a package's names never mix with the game's, and each file says what it uses (`use astar.{Grid}` is an error that says so). Its types are read from the package's own Luau type annotations, through its requires, so a wrong call is a compile error, hard limit 3, where Luau would find it at run time: a function, its values and what it gives, a table type with methods (a first value named `self`) is a type with methods, a field can be set, `T?` and `{T}` and `{[K]: V}` are Rivet's optional, list and map. A value with no annotation is `any`; what Rivet can't read yet (a generic function, an intersection, a table of its own) is left out, and `rivet add` lists it with why, as Signal's `new` is (Start now: generic package functions). A function whose one value is a table of fields takes them named, as Rivet makes a struct, and a type of fields alone is made the same way (`vec.Vec(x: 1, y: 2)`): the Luau convention of a props table reads as Rivet's own form. A method is called with `.`, as Roblox's are. The optimizer treats every package call as able to change anything, and never shares a read of a package's field.
  undo:    medium: packages/luau.rs, check.rs import and fields_call, roblox.rs with

2026-12-14  A package's table is typed `{any}` in the Luau
  before:  local grid: astar.Grid = astar.Grid({["width"] = 13, ["height"] = 13, ["blockProbability"] = 0})
  after:   local grid: {any} = astar.Grid({["width"] = 13, ["height"] = 13, ["blockProbability"] = 0})
  why:     the typed locals of step 12 wrote a Roblox data type's name; a package's type has a name only Rivet knows (`astar` is a value in the Luau), and `{any}` still tells native code it holds a table.
  undo:    easy: luau.rs luau_type

2026-12-14  Game 14 is Orchard: players pick fruit, bake pies at the stall, and trade with each other
  before:  -- open pains after games 12 and 13, by rank: 28 (12th: testing means opening Studio), 29 (26th: multiplayer bugs are hard to reproduce), 34 (answered by game 13, Hedge, with `rivet add`), 13 (held by the remotes thread)
  after:   examples/orchard: 708 lines in eight files, answering 28 and 29 with tests that run on real Roblox, with players
  why:     Track 1 picks the highest-ranked open pain that no running thread holds: 28. research/testing.md found every stand-in for data stores wrong on Roblox's own checks, and Rivet refused any test that reached Roblox, so each game's play on Roblox was a Luau file written by hand (tests/roblox, 2,678 lines). A game where players trade with each other shows 29 too: a trade is two players, a remote each, and a player who leaves halfway.
  undo:    easy: examples/orchard

2026-12-14  A test that reaches Roblox runs on Roblox, and plays players there
  before:  test("the stall pays for a basket") {
               let stall = the_stall()!     -- error: this test reaches the tag struct `Stall`, by way of `the_stall`
           }
           -- tests/roblox/orchard.luau, by hand: a stand-in Players, a fake player table, FireServer on the remote,
           -- the data store read back by key, and the Luau line numbers to find the Rivet line
  after:   test("the stall bakes pies and sells the rest, and the coins are there next visit") {
               let stall = the_stall()!
               let cy = await join("Cy", at: stall.Position + Vector3(0, 0, 6))
               Grower.of(cy)!.basket = [.Apple: 4, .Pear: 2, .Plum: 2]
               sell(cy, stall)                                  -- the remote, with its checks and @limit
               expect(tell.last(cy) == "Baked 1 pies and sold the rest: +47 coins")
               await leave(cy)                                  -- the save is written
               expect(Grower.of(await join("Cy"))!.coins == 47) -- and loads back
           }
           $ rivet test examples/orchard            -- runs the 5 off Roblox, lists the 7 others as skip, with why
           $ rivet test examples/orchard --roblox   -- 12 passed, 7 on a real server each, in 1 min 24 s
  why:     pain 28: no stand-in acts like Roblox (research/testing.md: the best data store stand-in gets 11 of 16 checks), so a test on Roblox is the one that tells the truth, and Open Cloud runs one without Studio. Each test gets a fresh server (a Luau execution task), so tests can't leak into each other; Roblox allows 5 tasks a minute per key owner, so 5 run at once and a 429 waits. Roblox can't make a Player from a script ("lacking capability WritePlayer"), so a test player is a table the program's Players, remotes and saves accept, with a Folder for its children; values given to Roblox are swapped for it. Which tests run there is inferred from what they reach, the path the old error named, so nothing marks them: attributes can't stand before a `test`, and a mark would only repeat what the compiler knows. `join`, `leave` and `.last` exist only in tests, so the game's forms don't change. A stop anywhere on that server fails the test with its Rivet line. Not built: one task for all tests, each given a fresh copy of the program inside it. It would start one server instead of seven, but the server's Players, workspace and data stores are shared, so one test's handlers and parts would meet the next's.
  undo:    medium: tests.rs run_on_roblox, runtime.rs PLAY, luau.rs write_roblox_tests, check.rs play

2026-12-14  `defer { }` runs its block when the block it is in ends, however it ends
  before:  spawn until arena {
               let bubble = ForceField(Parent: character)
               await task.wait(10)
               bubble.Destroy()          -- never runs when the arena goes first, or a line above stops
           }
           -- Luau: a Trove made in the thread, `trove:Add(bubble)`, `trove:Destroy()` at the end, and a
           -- second bag for `until`, since task.cancel runs nothing of the thread's
  after:   spawn until arena {
               let bubble = ForceField(Parent: character)
               defer {
                   bubble.Destroy()
               }
               await task.wait(10)
           }
           -- Luau: local _1 = rivet_defer(function() bubble:Destroy() end) ... rivet_done(_1)
  why:     pains 18 and 20. `until` ends a thread from outside, and Roblox's task.cancel runs nothing of it, so what the thread made before its wait stayed; a stop left it too. The cleanup now sits where the thing is made, as with `until`, and runs at the block's end, at a `return`, `break`, `continue`, `?? return` or `try` that leaves it, at a stop, or when `until` ends the thread; several run last first, Fusion's and Scythe's order and the one things are made in (research/cleanup-and-waits.md). The block, not the function, as in Swift and Zig: in Go and Alloy (research/alloy.md: "The scope is the function, not the block") a `defer` in a loop runs only when the function ends, and a thread that loops forever (`spawn { loop { ... } }`, game 4's lobby) would pile them up and never run one. A value given back is worked out before the cleanup, and the cleanup reads names as they are when it runs, as in Swift. The bags (Maid, Janitor, Trove) need an object passed around and say nothing at the line; Alloy's `defer` and `using` are scoped to the function and tie nothing to an owner. The syntax map's game forms already wrote it this way (syntax-map/b-braces/game-forms.rivet, `shield`).
  undo:    easy: check.rs defer, luau.rs Frame, runtime.rs DEFER

2026-12-14  A `defer` can't wait, nothing in it leaves it, and it is never straight in the top level
  before:  -- (planned)
  after:   error: a `defer` can't wait: it may run as `until` ends its thread, and that cleanup can't be held up
             help: wait before the `defer`, or start a `spawn { }` in it for what has to wait
           error: `return` can't leave a `defer`: it runs every line, so all of it cleans up
           error: a `defer` here runs as soon as the file's top level has run, while the game goes on
  why:     it catches mistakes early. A cleanup that waits would hold up the thread that ends it, `until`'s `Destroying` handler, and every cleanup after it; one that leaves skips its own rest. The top level and a `client` block end at start-up while the game goes on, so a `defer` there would clean up at once. Among an Instance's children it would run each time they are made again: an error too.
  undo:    easy: check.rs defer, leaves_defer; waits.rs DEFER_WAITS

2026-12-14  Rivet runs a thread's `defer`s itself, at a stop and at `until`; coroutine.finally is not used
  before:  -- a stop: rivet_thread's xpcall reports it, then raises it again; `until`: task.cancel, nothing more
  after:   -- each thread's list of what it deferred (rivet_pending); rivet_thread runs what is left
           -- before it raises the stop, `rivet_end` before task.cancel; an owner's threads end last
           -- started, first ended
           defer-threads.rivet:68: the round broke
             at defer-threads.rivet:68
             in the `spawn` at defer-threads.rivet:60
           then, cleaning up: defer-threads.rivet:4: no place 4 in a list of 2
             at defer-threads.rivet:4                      -- a `defer` that stops too
  why:     the brief asked for coroutine.finally where it is smaller or faster than the wrapper; it is neither. On Roblox 0.750.0.7502040 (checked 2026-12-14 through Open Cloud, bench/threads/), a thread with a finally callback that stops has its stop printed twice, once with an empty stack, and an error a callback raises is printed beside the thread's, never instead of it, so a report through finally would always print twice; reading the dead thread's stack from the callback works. Off Roblox, Luau 0.750's command line runs no callback for its script's thread. A callback costs a closure and a call each run: bench/threads/wrap.luau, µs a handler run on its own thread, on Roblox 0.750.0.7502040 (wrap.roblox.out): bare 1.83, xpcall 1.92, finally 4.33, one `defer` 2.52; off Roblox, interpreted and native (wrap.out): bare 0.32 and 0.18, xpcall 0.40 and 0.22, finally 0.70 and 0.38, one `defer` 0.77 and 0.41. And Rivet ends a waiting thread only through `until`, which can run its cleanup itself. So xpcall stays, and a `defer` costs only where it is written. Threads `until` ends together end in a fixed order, the last started first, as `defer`s do: the bag was a weak table walked in hash order, which no effect could see until a thread ran cleanup (hard limit 1). Not covered: a stop in the lines that start the game, outside any thread, which ends the game.
  undo:    medium: runtime.rs DEFER, threads, until; luau.rs uses_defer

2026-12-14  A Roblox case test that needs only a clock, `task` and Instances runs off Roblox on a stand-in
  before:  tests/cases/threads.rivet beside threads.luau: compiled only; its threads run only through tests/roblox/run.py
  after:   tests/cases/defer-threads.rivet beside .luau and .out: run on tests/stand-in.luau at -O0 and -O1, in CI
  why:     hard limit 1 for what a thread does when it stops or `until` ends it: every level must print the same, and only a run shows it. The stand-in is 113 lines of Luau, `task` on a clock it moves and Instances with `Destroying`, and the program sits on its own lines inside it, so the line map holds. It is not Roblox: each such case runs on real Roblox too (`python3 tests/roblox/run.py threads`). It is for case tests only; `rivet test` and its waits are the brief "Tests off Roblox".
  undo:    easy: tests/stand-in.luau, compiler/tests/cases.rs

2026-12-14  Roblox's methods typed as its docs describe them: `NextInteger` an int, `LoadAnimation` never nil, `Clone` its class
  before:  let pad = list[random.NextInteger(1, list.len())]   -- error: a list's place is an int, and this is number
           let open_track = animator.LoadAnimation(model.chestOpen) ?? return
           let copy = template.Clone() as? Model ?? return
           on parent.GetPropertyChangedSignal("CFrame") until parent { }   -- error: `on` needs an event
  after:   let pad = list[random.NextInteger(1, list.len())]
           let open_track = animator.LoadAnimation(model.chestOpen)
           let copy = template.Clone() ?? return              -- a Model?, since the template is a Model
           on parent.GetPropertyChangedSignal("CFrame") until parent { }
  why:     research/real-code.md, items 5 and 6: real files met these in their first lines. Each comes from the sentence in Roblox's docs (creator-docs f1ece7cb, the same Studio build as api.txt), written beside it in tools/roblox-api.py: NextInteger "Returns a pseudorandom integer"; LoadAnimation returns "A new AnimationTrack" and throws where it can't; Clone returns "The copy of the root instance", nil when it isn't Archivable; the event GetPropertyChangedSignal gives "will not pass any arguments". The API file says the last two with two new types, `Self` and `event()`, so the facts stay in the tool. GetAttributeChangedSignal and the other methods that give a signal stay refused by `on`: their docs don't say what they fire with. Checked on real Roblox 2026-12-14: NextInteger(1, 3) gave 1 a third of 1,000 times, a clone's two moves ran the handler twice, an unarchivable part's Clone gave nil, LoadAnimation gave an AnimationTrack. treasure-chests.rivet loses three `?? return`.
  undo:    easy: tools/roblox-api.py OVERRIDES, NEVER_NIL; roblox.rs `Self`, `event()`

2026-12-14  `list.remove(i)`, `list.join(sep)` and `map.len()`
  before:  local removed = table.remove(list, index)            -- Luau; Rivet had no form
           local names = table.concat(stuck, ", ")
  after:   let pad = list.remove(index)                         -- the rest move down; past either end it stops as list[i] does
           let names = stuck(children, in_degree).join(", ")    -- a list of strings only
           print(ages.len())                                    -- counts the keys one by one
  why:     `table.remove` is 1.0 and `table.concat` 1.1 per 1,000 lines of real code (research/forms/counts.md), and Miner's Haven and luau_scheduler use both. They are list methods beside `push` and `retain`, by the names Luau's and Rust's own use (`remove`, `join`, `len`). `remove(i)` stops past either end with the message a read gives ("no place 5 in a list of 2"), where `table.remove` would quietly give nil at the end plus one. `join` of anything but strings is an error that says to make each a string, since Luau's would write numbers its own way. A map's count walks it: Luau keeps none, and the language says so. A list that is `remove`d is not kept one list per field.
  undo:    easy: check.rs list methods, luau.rs, runtime.rs LIST_REMOVE, MAP_LEN

2026-12-14  Every place Rivet builds runs under Server Authority
  before:  -- each game checks movement itself, on the server (pain 16):
           RunService.Heartbeat:Connect(function(dt)
               for _, player in Players:GetPlayers() do
                   local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
                   if root and last[player] and (root.Position - last[player]).Magnitude > MAX_SPEED * dt * 1.5 then
                       root.CFrame = CFrame.new(last[player])   -- put back
                   end
                   last[player] = root and root.Position
               end
           end)
  after:   -- nothing: `rivet place` saves Workspace.AuthorityMode = Server, and the server runs every character
  why:     pain 16. Under Server Authority the server simulates the characters and a client only predicts its own, so a client that moves faster or further than the server lets it is rolled back by Roblox itself (create.roblox.com/docs/projects/server-authority, full release 2026-07-09: "Not for games using default avatars and simple physics", which is what Rivet's games are; Backpacks and Tools "fully supported"). It needs NextGenerationReplication, PlayerScriptsUseInputActionSystem, deferred signals, streaming and fixed simulation; the owner's test place has all five on already (version 17), so only AuthorityMode changes, and `rivet place` writes all six so a place without a template gets them too. On by default, with no form to turn it off, because no game yet needs client-owned physics; a vehicle game that does gets a form then. `rivet dev` syncs scripts only, so a place open in Studio keeps its own setting. What it asks of Rivet: (1) deferred signals, which every check on real Roblox has run under already, since the test place is saved Deferred (a BindableEvent fired in a task runs its handler later; quarry's two-player check passed so). Checked on Roblox 0.750 how `until` behaves: Destroy disconnects nothing at once, and the `Destroying` handler that ends the owner's handlers runs at the end of that moment, so a handler due in the same moment runs once more (written in language.md); a thread is cancelled before it resumes. Tags, followers and saving keep their order of events, only later. (2) Next Generation Replication copies 64 attributes an Instance, names and strings of up to 50 characters: a tag struct past that is now a compile error; a longer string set at run time stays on the server (language.md). Proof on real Roblox, 2026-12-14, Roblox 0.750.0.7502040: the test place with `rivet place`'s settings saved as version 18, quarry's two-player check run there printed `AuthorityMode Server, signals Deferred` and all passed, and the place was saved back as version 19 (`tests/roblox/run.py quarry --server-authority`, which the owner allowed once). A client that moves too fast being put back needs a real client, which no Open Cloud run has; that rests on Roblox's own claim until the owner plays a place.
  undo:    easy: project.rs server_authority; check.rs tag_fields

2026-12-14  A remote's values go packed into one buffer when that sends fewer bytes
  before:  client remote fn show_round(round: RoundView) { view = round }   -- Rivet: the same after
           -- Luau, the server: the table goes as it is, its keys with every call (92 bytes)
           remote_show_round:FireAllClients(round)
           -- Luau, the server hearing a client's buy: the case comes as its name
           remote_buy.OnServerEvent:Connect(rivet_thread("remote `buy`", function(player, power)
               if not (power == "Bolt" or power == "Nova" or power == "Haste") then return end
  after:   remote_show_round:FireAllClients(rivet_pack.show_round(round))   -- 17 bytes
           function rivet_pack.show_round(a1)
               local at = 0
               buffer.writeu8(out, at, cases_Stage[a1.stage])
               at += 1
               at = int(at, a1.wave)        -- zigzag, 7 bits a byte
               at = int(at, a1.heart)
               at = int(at, a1.left)
               at = int(at, a1.seconds)
               return taken(at)
           end
           remote_buy.OnServerEvent:Connect(rivet_thread("remote `buy`", function(player, ...)
               local rivet_ok, power = rivet_unpack.buy(...)   -- one byte, its case checked
               if not rivet_ok then return end
  why:     pain 13. Roblox sends a table's keys and each value's type with every call, an int as an 8-byte number and an enum's case by its name (RemotePacketSizeCounter's model, and Squash's notes on the format, docs/RemoteEvents/binary.md at 6ce4f1e); a buffer goes as its bytes, and Roblox compresses big ones (UnreliableRemoteEvent.yaml, read 2026-12-14). Read beside all 53 libraries for pain 13 (research/packing.md, PR 57): by hand with varints was the fastest way to few bytes, and the format is that one, laid out in compiler/src/luau/wire.rs: ints zigzag varints, past 2^52 eight 0x80 bytes and the f64; numbers f64; bools and cases a byte; strings a count and bytes; Vector3, Vector2, Color3 and CFrame as f32, which is what Roblox keeps them in (checked on Roblox 2026-12-14: `Vector3.new(0.1).X ~= 0.1`, and 100,000 f32 round trips came back the same); optionals a tag byte; lists and maps a count; structs their fields in order; Instances and Roblox's own enums and values in a table beside the buffer, as Roblox sends them. Values whose size never varies go straight into a buffer of that size, which the server checks once by its length.
           Only a remote whose values hold an int, an enum of Rivet's, a struct, a list or a map is packed. One of only numbers, strings, bools, vectors, colors, CFrames, Instances or Roblox's enums goes as it is: Roblox sends those as tightly, and a lone Vector3 is 28 bytes in a buffer against 27 as it is.
           The server's checks stay, in the reading: every read is bounded, every value is checked as Rivet's types say (a number, vector, color or CFrame finite, a string valid UTF-8 within its cap, a case one the enum has, a bool 0 or 1, an Instance of its class and tag), and the buffer must end where the values do. A misfit drops the call and never errors: `tests/roblox/run.py wire` (39 checks on Roblox) sends every kind of value and back, cuts the buffer at every length, changes each kind of byte, and sends 20,000 random buffers and 20,000 changed ones. Every other check on Roblox passes with the checks packing what they send by the program's own code (tests/roblox/servers.luau); a check that cheats sends raw values (`fire_raw`). A test on Roblox (game 14's `rivet test --roblox`) packs what its players send and reads what they hear with the program's own packing too: all 12 of Orchard's pass.
           Measured on Roblox: game 7's round 92 bytes a call before, 17 after; its board of eight 505, 89; a buy 21, 17 (bench/wire). Step 11's snapshot, 100 entities (bench/targets/snapshot/packed.out, middle of three, the same hour): 7,011 bytes before, 1,737 after (1,207 once Roblox packs them; by hand 1,612 and 1,055), 93.9 µs a snapshot before and 72.6 after (by hand 24.0); a cast 2.26 µs before and 2.98 after (by hand 1.98), 32 bytes before and 29 after. The rest is step 12's: reading takes 32 µs of the snapshot on Roblox, 7 of it making the 100 structs the handler is given, where the target reads the buffer in its loop.
  undo:    easy: luau/wire.rs (`packs` false sends every remote as it is), runtime.rs WIRE

2026-12-14  An entity struct whose things never leave their loop is kept in groups by its flags
  before:  for _2 = 1, Mob[1] do
               local mob = _1[_2]
               if mob then
                   if not Mob_frozen_[_2] then
                       Mob_position_[_2] += Mob_velocity_[_2] * dt
                   ...
                   local ends: number? = Mob_burning_[_2]
                   if ends ~= nil then
                       Mob_health_[_2] -= 1
                       if Mob_health_[_2] <= 0 then
                           rivet_remove(Mob, mob)
  after:   local Mob = {rest = {n = 0, position = {}, ...}, burning = {...}, frozen = {...}, burning_frozen = {...}}
           -- the burning group: no test of `frozen` or `burning`, which it knows
           for mob = _12, 1, -1 do
               local mob_velocity: vector = Mob_velocity[mob]
               local mob_position_: vector = Mob_position[mob] + mob_velocity * dt
               ...
               local mob_health: number = Mob_health[mob] - 1
               Mob_health[mob] = mob_health
               if mob_health <= 0 then
                   dead += 1
                   local rivet_last = _8.n
                   Mob_position[mob], ... = Mob_position[rivet_last], ...
           -- the frozen group: nothing in the body touches it, so no loop
  why:     step 12, the swarm. The step-11 target keeps mobs in four groups by what they are, as jecs keeps an archetype, so moving walks only what moves and burning only what burns; Rivet's slots walked every slot, tested each one's handle, and tested `frozen` and `burning` per mob. When no handle leaves the loop that found it (no `let` of one, no argument, no `has`, an `add` only as a statement, every `remove` of the loop's own thing the last that touches it in its turn, `continue` included), nothing can see where a thing sits, so the compiler keeps the struct as groups by its first three `bool` and optional fields and writes the loop's body once per group, with those known. A remove swaps with the group's last; setting a key moves the thing to its group; both at the end of the turn, where nothing reads it again. The loop walks each group backward with its count taken at the start, so a thing added meanwhile is not visited, which "may be visited" allows. A grouped thing's fields are shared and set from locals like a struct's. Starfall's motes are passed to `drift(mote, dt)`, so they keep slots; so does a struct walked by a loop with a `defer` in it. The swarm's Rivet is now `entity struct Mob` and `for mob in Mob` in place of a list and `retain`. Off Roblox, nine runs in turns: 1.157 ms a step interpreted against the target's 1.198, 0.230 native against 0.284 (it was 10.1 and 8.2 before step 12). `tests/cases/entity-groups.rivet` prints the same grouped and with slots, at both levels.
  undo:    medium: entities.rs grouped, luau/entities.rs, the hooks in luau.rs (`self.p.grouped`)

2026-12-14  A list kept by field has its columns typed
  before:  local enemies_position: {any}, enemies_next: {any}, enemies_health: {any} = enemies.position, enemies.next, enemies.health
  after:   local enemies_position: {vector}, enemies_next: {number}, enemies_health: {number} = enemies.position, enemies.next, enemies.health
  why:     step 12. Native code reads a value's type from where it came from; a read from a `{any}` column is any, and every use of it is guarded. Typing the grouped swarm's columns took it from 0.54 to 0.25 ms a step native, off Roblox. A column whose field holds an enum's case, a struct or an Instance stays `{any}`. Interpreted Luau ignores the annotations.
  undo:    easy: luau.rs column_type

2026-12-14  `math.abs(x) > 500` in an `if` is two compares
  before:  if math.abs(mob_position_.X) > 500 then
  after:   local _3: number = mob_position_.X
           if -500 > _3 or _3 > 500 then
  why:     step 12. Interpreted, a builtin call through FASTCALL costs more than two compares: the swarm's step went from 1.265 to 1.140 ms off Roblox (middle of nine, in turns). Native, `math.abs` is one instruction and the compares cost a little: 0.240 to 0.256, still ahead of the target's 0.283; the low side first is the faster order native (0.268 the other way). Luau execution tasks on Roblox and most clients run interpreted. The same for NaN, which every compare calls false, and for `-0`. Only a compare with a number written out, and only as an `if`'s whole test, where a line can go before it; `>=`, `<`, `<=` and the number on the left too. `tests/cases/abs-compare.rivet`.
  undo:    easy: luau.rs abs_test

2026-12-14  A function giving back a sum of floors leaves its test to the caller's sum
  before:  local function cell(x: number)
               local _1 = (x + 500) // 30 + 1
               if _1 * 0 ~= 0 then rivet_whole("math.floor") end
               return _1
           end
           local _2 = cell(p_X) * 36 + cell(p_Z) + 1
  after:   local function cell(x: number)
               return (x + 500) // 30 + 1
           end
           local _2 = cell(p_X) * 36 + cell(p_Z) + 1
           if _2 * 0 ~= 0 then rivet_whole("math.floor") end   -- named at cell's line
  why:     step 12, the towers. A sum of floors is tested once (2026-12-14, "An int is always whole"), but a function's own sum was tested inside it, once per call. When every int a function gives back is such a sum on one line, and it is called by name inside a larger sum or as a list's index, its sum goes back untested and is one more part of the caller's: one test for both cells. The stop still names the line in the function (`tests/cases/whole-calls.rivet`, and whole-inf.rivet unchanged). A function called elsewhere keeps its test, since moving it would only copy it into each caller. Called for nothing, its sum is still tested.
  undo:    easy: luau.rs whole_fns

2026-12-14  A sum used as a list's index has no infinity test of its own
  before:  local _7 = cell(p_X) * 36 + cell(p_Z) + 1
           if _7 * 0 ~= 0 then rivet_whole("math.floor") end
           for _, t: number in reach[_7] or rivet_past_end(reach, _7) do
  after:   local _7 = cell(p_X) * 36 + cell(p_Z) + 1
           for _, t: number in reach[_7] or rivet_past_end(reach, _7) do
  why:     step 12. An infinity or NaN is no place in any list, so the index test stops on it anyway, at the same line, with the value: `no place nan in a list of 3` in place of `math.floor of an infinity or NaN` (`tests/cases/whole-index.rivet`). Only a read; a set works its value out between the two.
  undo:    easy: luau.rs ListIndex, the `covered` chain

2026-12-14  A place of a list that never gets shorter is tested once; lists pushed together share the test
  before:  local towers_item: vector = towers[t] or rivet_past_end(towers, t)
           ...
           local nearest_item: number = nearest[t] or rivet_past_end(nearest, t)
           if d < nearest_item or d == nearest_item and (best[t] or rivet_past_end(best, t)) == 0 then
               if nearest[t] == nil then rivet_past_end(nearest, t) end
               nearest[t] = d
               if best[t] == nil then rivet_past_end(best, t) end
               best[t] = k
  after:   local towers_item: vector = towers[t] or rivet_past_end(towers, t)
           ...
           local nearest_item: number = nearest[t]
           if d < nearest_item or d == nearest_item and best[t] == 0 then
               nearest[t] = d
               best[t] = k
  why:     step 12, the towers: the step-11 note named the tests in the inner loop. A list named by a `let` with a list written out, whose name is only ever indexed, set at an index, counted, pushed onto or walked, never gets shorter: once `towers[t]` passed, it passes again while `t` is the same. `towers`, `best` and `nearest` are pushed onto one after another, once each, with values that call nothing, by the same lines that made them: they always have the same length when other code runs, so one test stands for all three. A test counts from the end of the statement that ran it, never one behind `and`, `or`, `??` or a branch. A list passed anywhere, emptied, taken from by `remove`, kept by `retain` or made again counts as one that may get shorter (`tests/cases/list-tested.rivet`). Towers off Roblox, nine runs in turns, with the two entries above and the compares: 5.754 ms a step interpreted against the target's 6.061, 1.947 native against 2.877 (6.28 and 2.16 before).
  undo:    easy: lists.rs, luau.rs tested_place

2026-12-14  A client sends structs, lists, maps and enums with values, and the server checks all of it by its type
  before:  server remote fn launch(player: Player, design: Design) { ... }
           -- error: a remote sends an int, number, string, bool, Roblox value or Instance, or an enum whose
           --        cases hold no values; `design` is Design
           -- help:  other values over remotes are planned
           -- so a game split a design into many values by hand, or, in Luau, checked the table itself:
           if type(design) ~= "table" or (design.name ~= nil and (type(design.name) ~= "string" or not utf8.len(design.name)))
               or not HULLS[design.hull] or type(design.fittings) ~= "table" or #design.fittings > 7 then return end
           for i, f in design.fittings do
               if type(i) ~= "number" or type(f) ~= "table" or not FITTINGS[f[1]] then return end
               if f[1] == "Sail" and (type(f[2]) ~= "number" or f[2] % 1 ~= 0) then return end
               if f[1] == "Flag" and (typeof(f[2]) ~= "Color3" or f[2].R ~= f[2].R) then return end
               -- ... a line for each case, and nothing stops a field nobody reads, a hole or a NaN
           end
  after:   enum Fitting {
               Sail(height: int)
               Oars(pairs: int)
               Flag(color: Color3)
               Lantern
           }
           struct Design {
               name: string?
               hull: Hull
               fittings: [Fitting]
           }
           @limit(per_second: 1)
           pub server remote fn launch(player: Player, design: Design) {
               match check(design, captain.coins) { ... }   -- the game's own rules; the shape is checked already
           }
           @limit(per_second: 2, marks: 500)                 -- a list or map value may hold 500 items, not 200
           server remote fn mark(player: Player, marks: [Mark]) { ... }
  why:     pains 3, 4 and 11, the highest-ranked with work left that no thread holds: types are checked only in Studio, never in the running game; cases with data; a client can send anything. research/types-and-checks.md ran 18 runtime checkers on a remote's payload and asked for this: walk the declared fields, not the value's keys; refuse holes and NaN; refuse what the type doesn't name. PR 64's packing does all of that by construction: the client's values go as one buffer laid out by the type, and the server's checked reading (luau/wire.rs) bounds every read, checks every value, and drops a buffer that doesn't end where the values do, so a field nobody declared can't even be sent. This change lets that reading take what it already could (structs, lists, maps, optionals) and adds enums with values, both ways: a case's byte, then its values in order; a case with no values comes back as the side's one table for it, so `==` with `.Lantern` holds. A list or map from a client holds at most 200 items, as a string 200 characters (decisions.md 2026-12-14, the string cap, which named `@limit(items: 20)` as the form a list would take): one knob, `@limit(name: n)`, for whatever a value may hold. What a struct or list holds keeps the usual caps; nothing names it. A saved struct is the server's, so a client can't send one; a map is keyed by strings or enums without values, as a client remote's is. Checked on real Roblox (tests/roblox/run.py sends, 21 checks): a design and every case come back; 200 fittings pass and 201 don't; `@limit(marks: 500)` lets 500 in and not 501; a case past the last, a hull past the last, a NaN color, a bad tag, a count past the bytes, a case changed to a longer one, every cut-off buffer, a byte too many and 40,000 random or changed buffers are dropped without an error; through the program a good call runs every arm of the `match` and a cheat's doesn't. Game 15's design is 25 bytes.
  undo:    easy: check.rs unsendable_from_client, luau/wire.rs Cases and the caps

2026-12-14  Game 15 is Regatta: players draw a boat on their screen, the dock checks it, and it races
  before:  -- open pains after game 14, by rank: 3 (5th) and 4 (7th) in part, since a server remote took only
           -- single values; 11 (35th) the same; every pain ranked above them answered, held by a running
           -- thread (13, 16, 37) or by plan step 13 (24)
  after:   examples/regatta: 719 lines in seven files; a `Design` with a list of `Fitting`s, cases with values,
           goes from each player's screen to the server in one call, and three tests on real Roblox play it
  why:     Track 1 picks the highest-ranked open pain no running thread holds. Drawing a boat is the plainest game where a client must send a whole value, not a few numbers: a hull, a list of parts, each part a case with its own values, and a name that may be missing. The wind changes each race, so a design's speed is a real choice (sails in a gale, oars in a calm), which the tests off Roblox pin down.
  undo:    easy: examples/regatta

2026-12-14  Server Authority is a game's choice, in its rivet.toml, not every place's default
  before:  $ rivet place examples/harbor --template ~/.cache/rivet/template
           -- every place: Workspace.AuthorityMode = Server, streaming, deferred signals, fixed simulation
  after:   # examples/quarry/rivet.toml
           [place]
           authority = "server"
           -- only a game that says so; any other place keeps the template's AuthorityMode
  why:     the owner, 2026-12-14: Server Authority "forces you to handle it accordingly". Streaming, prediction and rollback, and deferred signals change how a game must be written, so turning it on is the game's choice, not Rivet's. rivet.toml already holds what the game asks of its build (its packages since step 10), so the setting sits beside them, where `rivet place` reads it; a line in the Rivet code would make a place setting look like game code. `authority = "automatic"` or no `[place]` leaves the template as it is; anything else under `[place]` is an error naming what it has. Quarry keeps it on, since its check passed under it on real Roblox; `tests/roblox/run.py --server-authority` now builds the saved version as Quarry's place. The tag struct limits (64 fields, 50-character names and string defaults) stay for every game: the owner's template has Next Generation Replication on whatever the authority mode.
  undo:    easy: project.rs place_settings; packages/mod.rs read_manifest

2026-12-14  Methods: a struct's functions go inside it, `self` first, and are plain local functions in the Luau
  before:  fn worth(coin: Coin, bonus: int) -> int {          -- beside the struct, named for it by hand
               if coin.spent { 0 } else { coin.value + bonus }
           }
           print(worth(token, 2))
  after:   struct Token {
               value: int
               spent: bool = false

               fn worth(self, bonus: int) -> int {
                   if self.spent { 0 } else { self.value + bonus }
               }

               fn gold() -> Token {                          -- no `self`: called on the name, `Token.gold()`
                   Token(value: 10)
               }
           }
           print(token.worth(2))
           -- Luau: local function Token_worth(self: {any}, bonus: number) ... end
           --       print(Token_worth(token, 2))
  why:     `function C:m()` is 7.5 per 1,000 lines of Luau and 37.8 in roblox-ts, in half and four fifths of projects (research/forms/counts.md), and three of the six real files met it first (research/real-code.md). A method is a local function named `Struct_method`, called directly: no metatable, no `:`, no lookup through `__index`. Luau inlines only local functions, at -O2 (platform/luau.md, "Only local functions … can be inlined"), and a struct stays a plain table, so saved structs and the storage passes see what they saw before. A function with no `self` is called on the struct's name, as `Instance.new` is in Roblox. `self` is the method's first value, untyped, and nowhere else. A method and a field can't share a name; a field that holds a function is called the same way, `door.opened("back")`. Not built: methods of enums, tag and entity structs, generic methods, and a method's attributes (`@native`); each says it is planned.
  undo:    easy: check.rs method_signature, struct_method, struct_fn; luau.rs names `.` as `_`

2026-12-14  Generic structs and enums: `Signal[T]`, `Outcome[T]`, one Luau shape for every type
  before:  struct IntSignal { listeners: [fn(int)] = [] }    -- one struct per type it holds
           struct StringSignal { listeners: [fn(string)] = [] }
  after:   struct Signal[T] {
               listeners: [fn(T)] = []
               fn fire(self, value: T) { for listener in self.listeners { listener(value) } }
           }
           let clicks: Signal[int] = Signal()               -- the type it should have says T
           let saved = Outcome.Done(5)                        -- or its values do: Outcome[int]
           let lost: Outcome[string] = .Failed("busy")
  why:     three of the six real files need one (Lapis's Throttle, UpsideEngine's EventEmitter, luau_scheduler's group), and `f<T>` is 3.6 per 1,000 lines of Luau and 11.7 of roblox-ts. The types are erased: every `Signal[...]` is the same table and its methods the same function, as generic functions already are, so nothing is copied per type and the Luau is what a person writes. A struct's types come from the type the place wants (`let x: Box[int] = ...`, a list's item, a function's value) or from its values; when neither says, the error names where to write it. A type parameter is never optional or a Result, the rule generic functions keep, since a list of them would have holes. `Box` named without its types is an error that writes `Box[int]`. `Set[T]` stays planned and says so.
  undo:    easy: types.rs Struct and OwnEnum args; check.rs ty, new_struct, new_case, of_args

2026-12-14  `for (key, value) in map`, over the map as it was when the loop began
  before:  for (_, info) in chests { }                       -- error: `for` over a map is planned
           for (id, call) in event.listeners.clone() { }     -- a copy by hand, so a listener removed meanwhile can't upset the loop
  after:   for (name, age) in ages {
               print("{name}: {age}")
           }
           -- Luau: for name: string, age: number in ages do
           for (id, score) in scores {
               scores[id + 10] = score * 2                     -- a key set in the loop
           }
           -- Luau: for id: number, score: number in table.clone(scores) do
           for (id, call) in event.listeners { }
  why:     a loop reading key and value is 5.0 per 1,000 lines (research/forms/counts.md), and two of the six real files met it. Luau iterates a table as Lua 5.1's `next` does, and Lua 5.1's manual says "The behavior of `next` is undefined if, during the traversal, you assign any value to a non-existent field in the table" (lua.org/manual/5.1, `next`, read 2026-12-14); Luau's iteration RFC adds only that the order is unspecified. So Rivet's loop goes over the map as it was when it began. That is Luau's own loop when nothing in it may set or remove a key of a map of that type (the effects pass), and `table.clone` of it when something may, so a loop that counts pays nothing and a loop that changes the map can't skip or repeat. The names are a pair, `(key, value)`, `_` for either; `for x in map` is an error that writes the pair. No set order, as in Luau. event-emitter.rivet loses its `.clone()`.
  undo:    easy: check.rs for_map; luau.rs TStmt::Each with a key

2026-12-14  A change to one item's field sets only the properties of its row that read it
  before:  set_price: (items[i] or rivet_past_end(items, i)).price = price
                      rivet_show(rivet_shows[1])        -- walks all 50 rows, compares each item, makes the changed row again
  after:   row:       local function _6(item: {any})
                          return `{item.price} coins`
                      end
                      rivet_field(_5, "Text", _6, item, "price")
           set_price: (items[i] or rivet_past_end(items, i)).price = price
                      rivet_show_item(items[i], "price", rivet_shows[1])   -- sets that one label; the row stays
  why:     step 12, the screens' price job (research/screens.md, "Rivet's own screens"): 74 µs on Roblox against 2.6 by hand, since every change to `items` walked the list. The compiler sees which fields of the item a row reads and where. A field read only in the row's own properties (not in an `if`'s head, a `for`, a handler, a function value or a function call given the item whole) can be set again by itself, so those properties are recorded per row and `list[i].field = v` hands the changed item to the rows. Everything else still runs the whole list, as before: a field read elsewhere, an item replaced, added or removed, a change through anything but a named list and a name or number for the index. A list made again with equal items keeps its rows, and the next field change reaches them. On Roblox, one Luau execution task each, three runs: 6.9, 5.9, 5.6 µs a price change against 3.9, 4.7, 3.4 by hand (it was 74); building the shop 1.3 to 1.4 times by hand, as before. `tests/roblox/run.py screens` checks the label is the same Instance after the change, and that a field read in an `if` makes the row again. Rivet code doesn't change.
  undo:    medium: follow.rs RowReads and one_item, luau.rs RowField and ShowItem, runtime.rs rows(fields)

2026-12-14  `@latest` sends a client remote unreliably, and the newest call still arrives
  before:  client remote fn show_round(round: RoundView) { view = round }
           -- Luau, the server: a RemoteEvent, four calls a second, each kept and sent in order
           remote_show_round:FireAllClients(rivet_pack.show_round(round))
  after:   @latest
           client remote fn show_round(round: RoundView) { view = round }
           -- Luau, the server: an UnreliableRemoteEvent "show_round" and a RemoteEvent "show_round!"
           remote_show_round_latest(false, rivet_pack.show_round(round))   -- 19 bytes: a u16 call number, then the round
           -- Luau, the client: a call runs only when it is newer than the last that ran
           local remote_show_round_heard = rivet_thread("remote `show_round`", rivet_newest(function(...)
               show_round(rivet_unpack.show_round(...))
           end))
           remote_show_round.OnClientEvent:Connect(remote_show_round_heard)
           remote_show_round_sure.OnClientEvent:Connect(remote_show_round_heard)
           -- a remote that always packs past 997 bytes stops the build
           @latest
           client remote fn too_big(a: Line, b: Line, ...)
           -- error: `too_big` packs into at least 1,010 bytes a call, past the 997 an unreliable message holds
  why:     the platform sweep's first open item (platform/sweep/networking-data-services.md): an UnreliableRemoteEvent may drop or reorder a message and never resends it, for state sent many times a second, where a lost value is replaced by the next; every Rivet remote was a reliable RemoteEvent, and game 7 sends its round four times a second through one. Read beside every library in research/packing.md that sends unreliably. Zap's `OrderedUnreliable` and Lync's `newest` number each call with a u16 and drop one not newer, within half the range; Rivet does the same, in the two bytes before the values. Lync, Zap and Blink resend nothing, so a lost last value is lost for good: a clock stops on 3 when 0 was dropped. satset heals that with a whole keyframe every 5 seconds; Rivet sends the newest call again, reliably, 2 seconds after the first call that went unreliably since the last resend, so a lost value is mended within 2 seconds and steady sending costs one reliable call per 2 seconds. Mirror sends reliably what a player hasn't had yet and what is over 900 bytes; Rivet sends a player's first call reliably, and a player who joins gets the last `.all` call reliably, since Roblox drops an unreliable message no handler listens for yet (release 614). The cap is 997 bytes: Roblox's page and release 656 say 1,000 bytes, "997 characters for a single string" (platform/roblox.md); Zap stops a build over 998, netweave over 908, Lync takes 1,000 at its word. The compiler stops one whose fewest bytes are over it (an enum with values counting its byte and its smallest case), as Zap and netweave do, and one that may be over it (a string, a list) sends that call reliably, counting 16 bytes for each Instance or Roblox value beside the buffer. An `@latest` remote is always packed, since the number rides in its buffer.
           Checked: `tests/roblox/run.py latest`, on Roblox, two clients over a network that drops half the unreliable calls and delays each by up to half a second: 60 calls sent, 35 lost, 21 arrived after a newer one and were dropped, and the client ends on 60; the newest is sent again once; a player who joins hears 60; numbers that go round at 65,535 still count as newer, and one half way round counts as older; a first call and one over 997 bytes go reliably. Game 7's round goes `@latest`, and `tests/roblox/run.py keep` passes, with a player who joins hearing the round on "show_round!". A Rivet test reads `.last` of an `@latest` remote as the newer of the last call each way: `rivet test tests/cases/test-roblox.rivet --roblox` passes, with a first call that went reliably and two after it that did not.
           Not built: an `@latest` server remote. A client's calls are what the server checks and limits, and none of the games sends a client's state many times a second.
  undo:    easy: check.rs `latest`, runtime.rs LATEST and NEWEST, luau.rs (the two remotes), wire.rs `start`

2026-12-14  Tuples: `(int, string)`, `let (a, b) = f()`, given back as Luau's several values
  before:  fn low_high(items: [int]) -> (int, int) { }       -- error: a tuple type is planned
           let (_, size) = model.GetBoundingBox()           -- error: a Roblox function that gives back more than one value is planned
  after:   fn low_high(items: [int]) -> (int, int) {
               (low, high)                                  -- Luau: return low, high
           }
           let (low, high) = low_high([4, 9, 2])            -- Luau: local low: number, high: number = low_high({4, 9, 2})
           let (_, size) = model.GetBoundingBox()           -- Luau: local _, size: vector = model:GetBoundingBox()
           let pair: (int, string) = (1, "one")             -- any other tuple is a table, {1, "one"}
           match parse(text) {
               Ok((name, n)) => print("{name} {n}")
           }
           for (who, points) in [("Ana", 3), ("Bo", 5)] { }
  why:     several values given back are 5.0 per 1,000 lines of Luau, and as many taken from one call (research/forms/README.md); throttle meets them in a Result, and 21 Roblox functions give two or three (`GetBoundingBox`, `ToOrientation`, `string.find`). A call that gives a tuple gives Luau's several values, so `let (a, b) = f()` makes no table, as Luau by hand; a tuple held whole, put in a list or a Result, or read from a call in any other place is a table `{a, b}`, which `{f()}` makes from a call. The checker writes `let (a, b) = e` as the tuple in a name and a `let` for each part, so every pass sees plain `let`s, and the writer puts them back on one line when nothing else reads the tuple. Because the convention is the call's, a type parameter can't stand for a tuple (a generic body can't know to take several values), and research/forms' "`Signal[T]` with a tuple `T`" is not taken: a struct names what it holds. Tuples are told apart by their values, so `==` on them is an error, and a tuple can't be saved or sent in a remote yet. Not built: `t.0`, a tuple pattern of literals in `match`, an `if` on an arm that takes a tuple apart.
  undo:    medium: check.rs let_parts, take_apart, tuple_in_pattern; luau.rs is_many, spread, parts_let

2026-12-14  A parameter's default, and values named in a call: `spread(8, radius: 20)`
  before:  fn teleport(ore: BasePart, code: string, tycoon: Instance, quiet: bool?) {
               let quiet = quiet ?? false                    -- Luau by hand: quiet = quiet or false
           }
           teleport(ore, code, tycoon, nil)
           teleport(ore, code, tycoon, true)                -- which value is `true`?
  after:   fn teleport(ore: BasePart, code: string, tycoon: Instance, quiet: bool = false) { }
           teleport(ore, code, tycoon)                      -- Luau: teleport(ore, code, tycoon, false)
           teleport(ore, code, tycoon, quiet: true)         -- Luau: teleport(ore, code, tycoon, true)
           coin.paid(times: 4)                              -- a method's too: Coin_paid(coin, 0, 4)
  why:     `x = x or v` at the top of a function is 0.9 per 1,000 lines of Luau, in 47% of projects (research/forms/counts.md), and wrong when `false` is given; physics.rivet met both forms. The caller writes the default in, so the function takes every value and Luau sees a plain call with nothing to test, and a default is worked out at each call, so `[]` is a new list every time (Python's shared default list can't happen). Because it is written where the call is, a default can't read a `let`, the rule a field's default already keeps. Values without names come first; named values follow in the order the function names them, as Swift does, so they run as written and a reader finds each where the function has it. A remote's parameters have no defaults yet (the client and server would both have to write it), and a function value's values have no names, since its type has none. Generic calls now learn `T` from every other value before an empty `[]` or `{}`, so `first([], fallback: "none")` knows the list.
  undo:    easy: check.rs param_default, arrange, fn_call; typed.rs Function.defaults

2026-12-14  A function inside a function: `fn` in a block is Luau's `local function`
  before:  pub client fn virtual_list(props: VirtualListProps) -> ScrollingFrame {
               var first = 1
               let update_window = || { ... }                -- error: a function inside a block is planned
           }
  after:   fn window(size: int) -> string {
               var first = 1
               fn update(top: int) -> bool {                 -- Luau: local function update(top: number)
                   first = top                               -- sets the name above it
                   true
               }
               let changed = update(4)
           }
           fn count_down(from: int) {
               fn step(n: int) { if n > 0 { step(n - 1) } }  -- its own body calls it
           }
           let add = |k: int| { total += k }                 -- Luau now: local function add(k: number), not local _1 = ...; local add = _1
  why:     `local function f()` is 21.6 per 1,000 lines of Luau, in 98% of projects (research/forms/counts.md), and virtual-list.rivet keeps two inside its screen function to share its state. It is a function value in a name, made where it is written, so it reads and sets the names above it as a closure does and every pass already knows what such a call may change; its types come from its line, so its own body can call it. A line above it can't call it, as in Luau, and the error says it is made further down: letting it be called earlier would let it read names not made yet. Top-level functions still call each other in any order. A `let` of a function value is now written `local function name` too, which reads as a person writes it. Generic ones and defaults inside a block stay planned and say so.
  undo:    easy: check.rs inner_fn, below; luau.rs local_function

2026-12-14  `x is T`: whether `x as? T` would give one, as a bool
  before:  let old_style = (root.PrimaryPart as? Interact) != nil   -- `is` was planned
           if found.IsA("Part") { }                             -- found: Instance?, an error until checked for nil
  after:   let old_style = root.PrimaryPart is Interact          -- a tag struct: rivet_as_tag(...) ~= nil
           if found is Part { }                                 -- Luau: if found ~= nil and found:IsA("Part") then
           print(thing is Lamp)                                 -- a type with children: its class and children, looked at once
  why:     `:IsA` is 2.6 per 1,000 lines of Luau and 1.7 of roblox-ts (research/forms/counts.md), and treasure-chests met `is` first. It takes every type `as?` takes, with the same checks and the same errors ("Part is never Model"), since it is `(x as? T) != nil`; a class is tested in place, with the `nil` test only when `x` may be `nil`, which is what a person writes. `is` on values other than Instances stays planned and says so.
  undo:    easy: check.rs as_opt, ExprKind::Is; luau.rs the `AsClass ~= nil` arm

2026-12-14  A server remote can give back a value, which its client waits for
  before:  server remote fn open_chest(player: Player, root: Instance) -> Opening { }   -- error: planned
           -- by hand: a second remote back to the client, and a table of waiting threads keyed by a number
  after:   server remote fn open_chest(player: Player, root: Instance) -> Opening {
               Opening.Rewarded
           }
           let opening = await open_chest(root)              -- on a client; stops, naming the line, if the server dropped the call or stopped in it
           -- Luau, the client: rivet_ask(remote_open_chest, "open_chest", root)
           -- Luau, the server: rivet_answer(player, rivet_n, true, open_chest(player, root))
  why:     treasure-chests met it first: its Luau asks the server with `network:invokeServer("playerRequest_openTreasureChest", treasureChest)` and waits. Roblox's RemoteFunction is not used: its docs say "Roblox doesn't guarantee the relative order of RemoteFunction invocations and RemoteEvent messages", while RemoteEvents "arrive in the order you fire them, including across different RemoteEvent instances" (creator-docs, scripting/events/remote.md, read 2026-12-14). So the call is the remote's own RemoteEvent with a number first, and the server answers on one more, `rivet reply`, with that number: what it sent the player before the answer is heard first, and a call keeps its place among the player's other calls. Every check a server remote makes still runs first; a call that fails one, or is past its `@limit`, is answered with nothing, and a stop in the remote with `false`, so the client's call stops instead of waiting forever. The server's error text stays on the server. A call without a number is dropped unanswered, and a player who left is not answered. The answer goes as Roblox sends it, not packed: what a server sends a client, which now includes an enum whose cases hold values (a list, its case first) while none is optional, since a `nil` would cut the list short. A `client remote fn` can't give back a value: Roblox's docs on InvokeClient say "If the client doesn't return a value, the server yields forever". In a test, `await open_chest(ana, root)` plays Ana's call and gives the answer. Checked on Roblox: `tests/roblox/run.py answers`, 16 checks.
  undo:    medium: luau.rs asks, connect_remote, the call; runtime.rs ASK, ANSWER, rivet_play.ask, rivet_thread's `stopped`

2026-12-14  `catch` built, and `warn`
  before:  let found = catch workspace.FindFirstChild("Box")   -- error: `catch` is planned
           warn("not saved")                                   -- error: no name `warn` here
  after:   let found = catch workspace.FindFirstChild("Box")   -- Result[Instance?, string]
           -- Luau: local ok, found = pcall(workspace.FindFirstChild, workspace, "Box")
           --       if not ok then found = {rivet_err, tostring(found)} end
           let size = catch model.GetBoundingBox()              -- several values: Result[(CFrame, Vector3), string]
           -- Luau: local ok, a, b = pcall(model.GetBoundingBox, model)
           --       local size = if ok then {a, b} else {rivet_err, tostring(a)}
           warn("not saved: {message}")                         -- Luau's warn; off Roblox it prints "warning:"
  why:     the form was chosen above (`catch` ... (planned)); this builds it on `try`'s pcall, so the two write the same call. It goes before a Roblox method or library call only: before a Result it is an error that says the Result already holds its error. A `catch` nobody looks at is an error, as any Result is. `warn` takes what `print` takes; throttle.rivet's retries use it. Checked on Roblox: tests/cases/roblox-catch.rivet (a JSON error, a failed user lookup, GetBoundingBox's two values, a DataStore read).
  undo:    easy: check.rs catch_; luau.rs catch_call, pcall_of; typed.rs Builtin::Warn

2026-12-14  `Set[T]`: each value once, `{[value] = true}` in the Luau
  before:  dependencies: Set[Node] = Set([])           -- error: a set, `Set[T]` is planned
           dependencies: [Node: bool] = [:]            -- so a map of bools, whose value says nothing
           for (dependency, _) in child.dependencies { }
           if child.dependencies[node] ?? false { }
  after:   dependencies: Set[Node] = Set([])
           for dependency in child.dependencies { }      -- Luau: for dependency: {any}, _ in child.dependencies do
           if child.dependencies.has(node) { }           -- Luau: if child.dependencies[node] ~= nil then
           child.dependencies.add(node)                  -- Luau: child.dependencies[node] = true
           let colours = Set(["red", "blue", "red"])     -- Luau: {["red"] = true, ["blue"] = true, ["red"] = true}
           let unique = Set(words)                       -- Luau: rivet_set(words)
  why:     scheduler-group, the last of the six real files to stop at a planned form, keeps a node's dependencies and dependents as sets: luau_scheduler goes over `child._dependencies` by key alone (syntax-map/real/original/group.luau:41). roblox-ts writes `.add` 4.1, `.has` 2.9 and `.delete` 2.6 per 1,000 lines (research/forms/counts.md), Sets and Maps together. A map of bools reads worse: its `true` is noise, `false` is a value it can hold that means nothing, and its loop names a value nobody reads. `add` and `has` are the words JavaScript and roblox-ts use; `remove`, `len` and `clear` are a map's, so a set has no second word for any of them. No literal: `{a, b}` would take braces, which are blocks, and `Set([a, b])` is one call on the list form there is. The Luau is the table people write, so it costs nothing; `len` counts, as a map's does. A set is gone over as it was when its loop began (a copy when the loop adds or removes), as a map is. A saved or sent set is left for when a game needs one.
  undo:    easy: types.rs Ty::Set; check.rs new_set, set_method, for_set; luau.rs NewSet, SetAdd; runtime.rs SET_OF

2026-12-14  A function that gives an Instance takes a block of children (built)
  before:  let list = scroll_area(theme: theme, size: props.size) {   -- error: a block after `let x = ...` holds an Instance's children
               Frame(Name: "VirtualHost") { ... }
           }
  after:   let list = scroll_area(theme: theme, size: props.size) {
               Frame(Name: "VirtualHost") { ... }
           }
           -- Luau: local list = scroll_area(theme, props.size)
           --       do local frame = Instance.new("Frame") ... frame.Parent = list end
           count() { Frame() }      -- error: a block after a call holds the children of the Instance it gives, and `count` gives int
           maybe() { Frame() }      -- error: `maybe` may give nil (Frame?), so a block after it has nothing to hold its children
  why:     the form chosen above ("A function that makes an Instance takes a block of children (planned)"), built as it says: virtual-list.rivet, Pantheon's VirtualList, gives its rows to its ScrollArea this way, and now builds. A Rivet function counts when it gives an Instance, never nil; a generic one does not, since its type is known only per call. A block after a function that gives nothing stays planned, for passing a block.
  undo:    easy: check.rs makes_instance, not_component

2026-12-14  An Instance a function value gives goes among the children too
  before:  let row = props.render_item(index)    -- among children: made, and never put in the frame
           row.Parent = host                     -- so a line by hand
  after:   let row = props.render_item(index)    -- Luau: local row = props.render_item(index)
                                                 --       row.Parent = frame
  why:     language.md already said "given by a function", and `render_item: fn(int) -> GuiObject` is one: Pantheon's VirtualList parents what renderItem gives. A named function's Instance went in and a function value's did not, which read the same and acted apart.
  undo:    easy: check.rs made_here

2026-12-14  A `var` in a function is followed per call, and ends with what that call made
  before:  local rivet_shows = { rivet_set(), -- first  rivet_set(), -- last }   -- one set for every call
           ...
           first = top
           rivet_show(rivet_shows[1])        -- remakes the rows of every list virtual_list made
  after:   local function virtual_list(props)
               local first = 1
               local first_shows = rivet_set()   -- this call's own
               ...
               first = top
               last = bottom
               rivet_show(first_shows, last_shows)
  why:     the brief "A screen function's own state" (pain 40). Each library in research/screens.md keeps a component's state per use and drops it with it: react-lua's useState per component, Fusion 0.3's `scope:Value` in the scope the component makes, Vide's `source` made by the call. A function's `var` already was a Luau local per call; what follows it was shared by every call, so scrolling one list remade every list's rows. Now the set is a local beside the `var`: a call's screen follows its own `var`, and when its Instances go, what follows them leaves and the set goes with the closures. The top level keeps `rivet_shows`, made once. Checked on real Roblox: two lists, the second scrolled, the first's rows untouched.
  undo:    easy: luau.rs own_shows, show_set

2026-12-14  `for i in a..b` among children keeps each row whose `i` stays in the range
  before:  rivet_remake(frame, function() for index = first, last do ... end end, ...)   -- every row made again
  after:   rivet_rows(frame, function()
               for index = first, last do
                   rivet_row(index, function() ... end)    -- kept while `index` is still in the range
               end
           end, first_shows, last_shows)
  why:     the brief's proof: "scrolling makes only the rows that come into view". A `for x in list` already kept each row whose item stayed (rivet_rows); a range is the same with the number as the item, as Vide's `indexes` keeps one source per index. Same rule as a list: only when the row reads nothing else that changes. On real Roblox, virtual-list.rivet with 1,000 items of 20 px: 18 rows made; scrolled to 400, rows 15 to 38 shown and 20 made; back to 0, 14 made; another list scrolled, the first's rows untouched.
  undo:    easy: follow.rs keyed, luau.rs TStmt::Range with row_each

2026-12-14  Changes one after another run what follows them once
  before:  first = top
           rivet_show(first_shows)     -- rows made for top..old last
           last = bottom
           rivet_show(last_shows)      -- and again for top..bottom
  after:   first = top
           last = bottom
           rivet_show(first_shows, last_shows)   -- and a follower in both sets runs once
  why:     made with one new value and one old, a list jumping from rows 1,000 to 1 would make a thousand rows and drop them. The two shows are one when the second change sets a name to a value that can't see the screen (no call, no Roblox read), so what follows sees both or neither, as by hand; react-lua's setter schedules one render for both, and fluid waits for its step, but Rivet keeps a change shown at once. `rivet_show` with several sets ran a follower in two of them twice; now once.
  undo:    easy: follow.rs Mark::block; runtime.rs rivet_show

2026-12-14  Game 16 is Cove: a beach where players find buried treasure with a metal detector
  before:  -- open pains after game 15, by rank: 19 (16th overall, 4th in games: WaitForChild waits forever,
           -- FindFirstChild chains) in part, since `as?` looks once and never waits, and the children Roblox
           -- makes itself (a character's parts, PlayerGui, Backpack) were still found by name in every game;
           -- every pain ranked above it is answered (5 and 10 by PR 68's methods and generic structs, 8 by
           -- PR 75's `catch`) or held by a running thread (40 by step 12, 24 by step 13)
  after:   examples/cove: about 640 lines in eight files; a detector Tool given to each new character's new
           Backpack, a chest a client sees before its parts arrive, and the character read in every dig
  why:     Track 1 picks the highest-ranked open pain no running thread holds. A metal detector is the plainest game made of what pain 19 is about: the Tool lives in a Backpack that Roblox makes again for every life (create.roblox.com Backpack: "When the character dies, the client destroys the Backpack and replaces it with a new one"), every dig reads the character's root, and a chest raised on the server reaches a client as a model whose parts come after it.
  undo:    easy: examples/cove

2026-12-14  Roblox's own children are typed: `player.Character` is a `Character`, a player has `PlayerGui` and `Backpack`
  before:  let root = player.Character?.FindFirstChild("HumanoidRootPart") as? BasePart ?? return
           type Body = Model {
               Humanoid: Humanoid
               HumanoidRootPart: BasePart
           }
           let body = player.Character as? Body ?? return nil
           let gui = await player.WaitForChild("PlayerGui", 10) as? PlayerGui ?? return
  after:   let root = player.Character?.HumanoidRootPart ?? return
           let body = player.Character ?? return nil      -- a Character: body.Humanoid, body.HumanoidRootPart, body.Head?
           let gui = await player.PlayerGui ?? return
  why:     pain 19, and the lines every game wrote: the PlayerGui line in 14 of 15 games, the root by name 10 times, and three games declaring the same `type Body`. Roblox says what a character holds (Humanoid docs: the root "is expected to be named HumanoidRootPart", and a `Head`; Player.Character: "a Model containing a Humanoid, body parts..."), so Rivet declares it once as Roblox's own `type Character = Model { Humanoid: Humanoid, HumanoidRootPart: BasePart, Head: BasePart? }`; `Head` is `?` because a custom rig may leave it out. `player.Character` is read through it, so it is `nil` while the character is missing or not whole (a fallen root, a client still waiting for parts), the same as the `as? Body` the games wrote; setting it is unchanged. `PlayerGui` and `Backpack` are children marked `?` of every `Player`: PlayerGui is inserted when the player joins, and a Backpack is replaced with each character (create.roblox.com, PlayerGui and Backpack, read 2026-12-14), so a read may find none. A game's own `type Character` still wins over Roblox's. A read of `player.Character` costs the `as?` look (PR 62: 0.81 µs against 0.30 by hand on Roblox); no step reads it in a hot loop. Rewritten: 39 lines in 15 games and 3 cases; test players in `rivet test --roblox` and the Roblox checks now get whole characters, with a Humanoid and a Head.
  undo:    easy: check.rs roblox_kids, the Player arm in `field`

2026-12-14  `await x as? T` and `await x.Child` wait for what an Instance holds, and end when it is destroyed
  before:  on player.CharacterAdded |body| {
               let humanoid = await body.WaitForChild("Humanoid", 10) as? Humanoid ?? return
           }
           let chest = model as? Chest ?? return        -- looks once: on a client the parts may not be there yet
  after:   on player.CharacterAdded |body| {
               let character = await body as? Character ?? return
           }
           let chest = await model as? Chest ?? return  -- waits until every child `Chest` names is there
           let glow = await chest.Glow ?? return        -- a child marked `?`, waited for
           -- Luau: rivet_wait_kids(model, nil, rivet_kids_Chest, "treasure.rivet:122")
  why:     pain 19, and 17. research/cleanup-and-waits.md read every library that waits for children: WaitFor (a 60 s timeout and a watch that rejects once the parent is unparented), promise-child, find-up, validate-tree and promise-tree (a whole tree at once), Streamable and the Observers (run while the thing exists). Rivet takes the whole declared tree from validate-tree, which PR 62 already has as `type` with children, and the guard against waiting forever from WaitFor's parent watch, as a destroy: the wait gives `nil` once `x` is destroyed, so it never outlives what it waits on. Not a parent of `nil`: a character is not parented yet when CharacterAdded fires (Player docs), and a part streamed out is parented to nil and comes back (streaming docs: "it is parented to nil so that any existing Luau state will reconnect"). No timeout to pick: a slow phone waits as long as it must, the wait ends with its owner, and one past 5 seconds warns with its Rivet line and the first thing missing, as Roblox's own WaitForChild warns at 5 s (Instance docs, read 2026-12-14). The form is `await` before what may not be there yet, as `await spinner.hub` already is for a tag field: `await x as? T` when `x` is not a call (`await x.WaitForChild("A", 10) as? T` still waits for the call, then looks once), and `await` before a child marked `?`; before a child not marked `?`, or `as?` a class or a tag, it is an error, so the mark always waits. The runtime looks again only when something is added under `x` (DescendantAdded), not each frame. Checked on real Roblox, 2026-12-14 (tests/cases/children-wait.rivet run through Open Cloud on 0.750): a model filled 0.2 and 0.4 s later is found whole, a child marked `?` added later is found, a model destroyed while waited on gives nil, one filled after 6 s warns "main.rivet:55: still waiting after 5 s: Workspace.Slow has no Base" and is then found, and a body becomes a Character once its Humanoid and root are added.
           Left out: a wait cancelled by `until` keeps its two connections until `x` is destroyed; a child renamed into place is not seen until something else is added.
  undo:    easy: check.rs (AsOpt over await, Await over Child), runtime.rs WAIT_KIDS

2026-12-14  Data store calls typed as Roblox's docs say: the key's value and its `DataStoreKeyInfo?`, and `UpdateAsync`'s function
  before:  let call = catch await request.store.UpdateAsync(request.key, |value, info| { ... })
               -- error: `value` needs a type here: `|value: int| ...`
           Ok((value, info)) => request.done(.Done(value, info))   -- error: this is any, and `(a, b)` takes a tuple apart
  after:   let (coins, info) = await store.UpdateAsync(key, |old, info| {   -- old: any, info: DataStoreKeyInfo?
               let had: int = old ?? 0
               (had + 10, info?.GetUserIds() ?? [], info?.GetMetadata() ?? [:])   -- or nil, to leave the key
           })                                                   -- coins: any, info: DataStoreKeyInfo?
           -- Luau: local function _1(old, info) ... return had + 10, ..., ... end
           --       local coins, info = store:UpdateAsync(key, _1)
           had + 10                                 -- error: expected (any, [int], [string: any])?, and this is int
           (old, ["x"], [:])                        -- error: expected int, and this is string
           info.GetUserIds()                        -- error: this may be nil (DataStoreKeyInfo?)
  why:     the brief "Data store calls typed as their docs say" (pain 1): throttle.rivet, Lapis's queue, stopped here, and now builds beside its stubs, kept by compiler/tests/real.rs. Each type comes from the docs' sentence, written beside it in tools/roblox-api.py (creator-docs f1ece7cb, the build api.txt is of), and was checked on real Roblox 0.750 on 2026-12-14 (tests/cases/roblox-data-stores.rivet, at -O0 and -O1): GetAsync, UpdateAsync, RemoveAsync, IncrementAsync, GetVersionAsync and GetVersionAtTimeAsync give the value and a DataStoreKeyInfo, nothing for a missing key, and no info in an OrderedDataStore; SetAsync gives the version, a string, and nothing in an OrderedDataStore; GetUserIds gives ints, GetMetadata a map of strings to values. UpdateAsync's function is given `(any, DataStoreKeyInfo?)`: a new key's info is nil, so the guide's own sample, `keyInfo:GetUserIds()`, stops there. The docs say it gives back "up to three values"; Rivet asks for all three or `nil`, since one value alone cleared the key's user ids and metadata on Roblox, as the docs warn ("you must always update metadata definitions with a value ... If you don't, you lose the current value", data-stores/index.md) and geode's code says it saw live. Of 17 saving libraries in the collection, ProfileStore, ProfileService, Lapis, geode and spaceship give three, dataforge two, skilift, DocumentService, Scribe, KeepBlox and Mailroom one, and the rest hand Roblox the game's own function; `[], [:]` is what one value meant for those, and an OrderedDataStore took them (checked). Kept `any`: the value, which is whatever was saved, so `let had: int = old ?? 0` reads it unchecked until `as?` works on plain types (planned). A map Roblox takes holds `any`, which Rivet code can't write, so a map literal there checks that no value given may be nil; throttle's `Decision` no longer carries metadata and gives the key's own, as every Lapis caller does. Memory stores' `UpdateAsync` stays `any`.
  undo:    easy: tools/roblox-api.py OVERRIDES; roblox.rs ty_of (`fn(...) -> R`, `[K: V]`); check.rs map literal of `any` values

2026-12-14  A function that gives an optional tuple gives Luau's several values, or one `nil`
  before:  fn seat(row: int) -> (int, string)? { ... }   -- Luau: return {row, label}, a table, or nil
           store.UpdateAsync(key, |old, info| ...)       -- its tuple would be one table, saved as the key's value
  after:   fn seat(row: int) -> (int, string)? {
               if row < 1 {
                   return nil                            -- Luau: return nil
               }
               (row, "row {row}")                        -- Luau: return row, `row {row}`
           }
           let (at, label) = seat(3) ?? (0, "none")      -- Luau: local _1 = rivet_tuple(2, seat(3)) or {0, "none"}
  why:     UpdateAsync's function gives Roblox three values or nil, as Lapis writes `return transformed, userIds, metadata` and `return nil`; a table there would be saved as the key's value, with no error. A tuple a function gives was already Luau's several values; now an optional one is too, everywhere, so one rule holds and a function value can go to Roblox or to Rivet alike. A caller that keeps it tells `nil` from a tuple by how many values came (`rivet_tuple`, written only where such a call is held), so `(nil, 1)` stays a tuple; Roblox reads a first value of nil as nil, which is its own rule. A held optional tuple given back is `if t == nil then return nil end return t[1], t[2]`. Nothing used optional tuples before: `if let (a, b) =` and `== nil` on one are still planned, so `??` takes one apart. Checked at both levels: tests/cases/optional-tuples.rivet.
  undo:    easy: luau.rs gives_many, optional_tuple, returned, returned_held; runtime.rs TUPLE

2026-12-14  An int field whose every value the program bounds goes over the wire in 1, 2 or 4 bytes
  before:  struct Snap { id: int, position: Vector3, health: int, state: State }
           Snap(id: k * 613 % 65536, ...)                    -- and `e.health = (k * 7 + s) % 101`
           -- Luau: at = int(at, v3.id)                      -- a zigzag varint, 1 to 3 bytes, read back byte by byte
           --       at = int(at, v3.health)
  after:   -- the same Rivet
           -- Luau: buffer.writeu16(out, at, v4.id)          -- every value is 0 to 65,535
           --       buffer.writeu8(out, at + 14, v4.health)  -- 0 to 100
           --       ... at += 16                              -- each Snap 16 bytes, as the target's
  why:     step 12, networking: the packed snapshot was 61.7 µs off Roblox against 17.4 by hand, and 72.6 on Roblox against 21.4. The target, and every fast library in research/packing.md (Zap, Blink, ByteNet, Squash), write an int field at a fixed width the person names in a schema; Rivet has no schema, so the compiler finds the width from every value the program puts in the field (`ranges.rs`): written numbers, `%` by a positive bound, `+`, `-`, `*`, `//`, unary `-`, `math.clamp`, a `for` range's name, and a `let`'s value, through its sets. The first of u8, i8, u16, i16, u32 and i32 that holds them is used. A field with any value it can't bound (a parameter, a field read, `+=`, which reads the field) stays a varint, and so do fields of saved structs (their values may come from a save an older program wrote), entity, tag and children structs, and a field set through a value whose type isn't its struct. Fixed widths put every field at a known offset, so an item is read and written at `at + 2`, `at + 14`, with one `at += 16`. A field the server reads from a client holds whatever fits its bytes, so it packs again the same way; the guarded reader checks a list's whole size once (`n * 27 > len - at`) instead of each read. `tests/cases/wire.rivet` has a field at each width, and `tests/roblox/run.py wire` sends both ends of each, cut and long buffers and random bytes.
  undo:    easy: ranges.rs; wire.rs `int_widths` and `Shape::Fixed`

2026-12-14  A client remote whose list of structs is read field by field reads its buffer itself
  before:  client remote fn show(snaps: [Snap]) {
               for e in snaps { seen += e.id + e.health; ... }
           }
           -- Luau: remote_show.OnClientEvent:Connect(rivet_thread("remote `show`", function(...)
           --           show(rivet_unpack.show(...))     -- a table for the list and one for each Snap
           --       end, true))
           --       @native local function show(snaps: {any})
           --           for _, e: {any} in snaps do seen = seen + (e.id + e.health) ...
  after:   -- the same Rivet
           -- Luau: @native local function show(rivet_b: buffer, rivet_x)
           --           local rivet_len, rivet_at = buffer.len(rivet_b), 0
           --           local rivet_n
           --           rivet_n, rivet_at = rivet_readuint(rivet_b, rivet_at, rivet_len)
           --           for rivet_at = rivet_at, rivet_at + (rivet_n - 1) * 16, 16 do
           --               local e_id = buffer.readu16(rivet_b, rivet_at)
           --               local e_position_X = buffer.readf32(rivet_b, rivet_at + 2)
           --               ...
           --               seen = seen + (e_id + e_health)
           --       remote_show.OnClientEvent:Connect(rivet_thread("remote `show`", show, true))
  why:     reading the snapshot took 32 µs of the 72.6 on Roblox, 7 of it making the tables the handler is given and then walked once (bench/targets/README.md). The target reads each field as it adds up, and so does the remote's function now: when the last value is a list of structs, the body has one `for` over it at its top level and names the list nowhere else, and the item is only read field by field (directly, or a vector field through `let`s that are only read by their parts), each field the body reads goes into a local, a vector read only by its parts as three numbers, and no table is made. Fields of a fixed size are read at the item's offset, and the `for` steps by the item's size. Anything else (the item kept, passed or compared whole, the list read twice, a server remote, an `@latest` one, a test) gets the tables, as before. The client keeps `rivet_unpack.<remote>` beside it, which the checks read what the server sent with. Off Roblox, middle of nine: 28.8 µs a snapshot to 20.3 interpreted, 10.6 to 5.0 native. `tests/roblox/run.py wire` runs the client's function on what the server sends, at each int width, with 200 cells and none.
  undo:    easy: wire.rs `Fuse` and `plan_fuses`; luau.rs `fused_fn` and `fused_each`

2026-12-14  A remote's packing writes into a buffer of the size its values take, at fixed offsets
  before:  -- Luau: function rivet_pack.show(a1)
           --           local at = 0
           --           at = uint(at, #l1)
           --           for i2 = 1, #l1 do
           --               if at + 45 > room then grow(at + 45) end      -- the shared buffer, checked each item
           --               ...
           --               buffer.writeu8(out, at, cases_State[v3.state])
           --           return taken(at)                                    -- copied out
  after:   -- Luau: @native function rivet_pack.show(a1)
           --           local n1 = #a1
           --           local out, at = buffer.create(uintsize(n1) + n1 * 16), 0
           --           ...
           --               local c6 = v4.state
           --               buffer.writeu8(out, at + 15, if c6 == "Idle" then 0 elseif c6 == "Running" then 1 elseif c6 == "Attacking" then 2 else 3)
           --               at += 16
           --           return out
  why:     with fixed widths, a remote whose values' sizes are known once its lists' counts are makes a buffer of exactly that size and gives it as it is: no room check per item and no copy. Other values still go through the shared buffer, with one room check per list when its items have a largest size. An enum of four cases or fewer is written by an `if` chain on its name, which was faster than the `cases_<Enum>` table off Roblox (packing 100 Snaps, the best of 25: 1.42 µs against 1.75 native, 7.0 against 7.2 interpreted); a longer one keeps the table. A pack or read that loops is `@native`, as are the wire's helpers (`uint`, `int`, `str`, `readuint`, `readint`), and a Vector3 is read with `vector.create`. A value read twice (`v4.position`) goes into a local first. Off Roblox, middle of nine: the widths, offsets and this, 61.7 µs a snapshot to 28.8 interpreted, 54.4 to 10.6 native.
  undo:    easy: wire.rs `Gen` (`pend`, `here`, `flush`, the sized path) and `write_case`

2026-12-14  Game 17 is Gavel: an auction hall where every screen shows the same lot, bids and board
  before:  -- open pains after game 16, by rank: 40 (4th overall, 1st in games) in part: screens follow what
           -- a client holds since game 6, but what the server holds still goes by a remote written for it
           -- (decisions: game 7 sends the round four times a second by hand; compiler/README "Left over
           -- from game 7")
  after:   examples/gavel: about 830 lines in seven files; the lot on sale, the last six sales and the
           board are `synced var`s, and no remote is written for any of them
  why:     Track 1 picks the highest-ranked open pain. An auction is the plainest game made of state every player must see the same, at once: the bid, the leader and the clock change every second, a late bid puts the clock back, and a player who walks in mid-lot must see the lot as it is. Played on real Roblox by two test players (tests/roblox/run.py gavel, 33 checks).
  undo:    easy: examples/gavel

2026-12-14  `synced var`: server state every client reads, with no remote written for it
  before:  pub client var view = RoundView()
           @latest
           client remote fn show_round(round: RoundView) {
               view = round
           }
           var sent = RoundView()
           spawn {
               loop {
                   await task.wait(0.25)
                   let round = now_view()
                   if not same(round, sent) {
                       sent = round
                       show_round.all(round)
                   }
               }
           }
           on Players.PlayerAdded |player| {
               show_round(player, now_view())
           }
  after:   pub synced var lot = Lot()
           fn place(name: string, price: int) {
               lot.bid = price           -- the server changes it as any var
               lot.leader = name
           }
           -- every client: TextLabel(Text: "{lot.bid} coins, {lot.leader ?? ""}") follows it
  why:     pain 40, with 12 and 14. research/synced.md reads all 34 state replication projects in the collection, with charm-sync and Reflex's broadcaster. They agree on a snapshot for a joiner, batching, sending only what changed, and a name both sides spell; Rivet takes the first three and leaves the string out. The send goes when the code that changed it is done (`task.defer`, as Replion and DataStream), not once a frame, so it leaves with its change and nothing runs when nothing changed; the whole value, packed by its type (PR 64), and only when it differs from the copy last sent (`rivet_same`), so a race of five fields went in 8 bytes on real Roblox. A joiner gets each name at once unless it still holds what it was declared with, which every client starts with: so the declared value may use only what both sides have (plain values and literals). A client write is a compile error, since the next send would undo it. Every client gets the same value: state for one player stays a client remote or `.mine`. Checked on real Roblox (tests/roblox/run.py synced, 13 checks): five changes in one remote send once per name, a change through another name or a function is sent, a change to the same value sends nothing, a late joiner gets each name once and holds what everyone else does.
           Left out: state for one player or a few, a long list sent as a patch, and a send rate cap for a value that changes every frame (none of our games has one).
  undo:    easy: check.rs `synced`, follow.rs (synced keys, client writes), luau.rs Synced, runtime.rs SYNC

2026-12-14  A block's rows stop at once when it is made again
  before:  rivet_rows(frame, body, shows)     -- joined after its rows, so a change ran row 2's Text first
           -- board shrinks to 1 row: "screen.rivet:66: no place 2 in a list of 1"
           -- and a row's property left its set only at Destroying, which Deferred signals fire later
  after:   rivet_join(sets, run)
           run()                              -- the block runs first and stops the rows it takes away
  why:     found by game 17 on real Roblox: a board read by index (`for i in 1..board.len()`, `board[i]`) stopped with a past-end error each time a player left. With Deferred signals (Roblox's default) Destroying fires after the change has run every follower, so a follower inside a remade block now also leaves when the block clears it, and the block joins before its body so it runs first. No change to how Rivet looks; every program's runtime changes by these lines.
  undo:    easy: runtime.rs FOLLOW rivet_follow, rivet_remake; ROWS

2026-12-14  One JSON module in the compiler, not three
  before:  // compiler/src/json.rs      Json::Num(String), get -> Option<&Json>   (archives, Open Cloud)
           // compiler/src/editor/json.rs  Json::Num(f64), get -> &Json, obj!    (the language server)
           // compiler/src/profile.rs   its own Json and JsonReader               (Script Profiler exports)
  after:   // compiler/src/json.rs, used by all:
           let line = m.at("params.position.line").num();           // Null where a key is missing
           let id = json.get("universe");                            // Option<&Json>
           send(obj![("code", -32601), ("kind", 3u32), ("message", msg)]);
  why:     the brief named two readers; profile.rs had a third. The one kept is the archive's: a number keeps its text, so a manifest written back reads as it was, and it checks numbers, nesting (64 deep) and repeated keys strictly. The editor's `at`, `str`, `num`, `arr`, `obj!` and `From` moved into it, and `get` stayed `Option`, with `at("k")` for the editor's chains. A lone `\ud800` now reads as U+FFFD instead of failing, as the editor's reader did, so half an emoji in a document can't stop the server. Rivet's look doesn't change.
  undo:    easy: compiler/src/json.rs

2026-12-14  The owner sees Rivet in one page: a playground, and each game beside Luau with its slips
  before:  -- language.md and the games, read only on GitHub
  after:   https://claude.ai/artifact/CqYVsvD4rKMn2W1DHUDQG5#playground   -- type Rivet, see its Luau as you type
           https://claude.ai/artifact/CqYVsvD4rKMn2W1DHUDQG5#keep         -- key lines: Rivet | Luau Rivet writes | Luau by hand; 3 slips, each with the error
           https://claude.ai/artifact/CXCDFCKsL4fKLHNR8fPXNq              -- language.md as a doc, a comment on any line
           -- site/games/keep.md
           ## beside: A purchase, in a file of its own
           rivet: hero.rivet "@limit(per_second: 6)"
           ## slip: A name another file doesn't have
           main.rivet: `use monsters.{GATES, HEART_MAX, heart}` → `use monsters.{GATES, HEART_MAX, hearts}`
  why:     plan.md's "Seeing Rivet and saying what you think". The compiler itself runs in the page, as WebAssembly (site/playground, 1.9 MB, a game of seven files in about 100 ms), so the playground is the real compiler at -O0 or -O1, and a click on a Rivet line lights the Luau it wrote, through the line map. A game's page is cut from the game by its spec, so `cargo test --test site` compiles every game, checks each slip fails, and keeps site/pages.json true: a compiler change that moves a page shows in its pull request. The hand-written Luau is what a careful Roblox programmer writes, with ProfileStore read at 45c9847 for saves. One artifact holds the playground and every game, so a new game adds a spec, not a page. The doc mirrors language.md by section, so a change replaces only its sections and the owner's comments on the rest stay.
  undo:    easy: site/, compiler/tests/site.rs, project.rs `load_files`

2026-12-14  A saved struct's setup maps to the struct's line
  before:  saved struct Garden { coins: int = 40 }
           -- Luau: local Garden = rivet_saved("Garden", ...)   -- mapped to no Rivet line
  after:   -- the same Rivet and Luau; the map gives the `local Garden` line the struct's line
  why:     the game pages cut a struct's Luau through the line map, and the playground lights it when the struct's line is picked; a stop there names the struct too. Only the map strings of the games' Luau changed.
  undo:    easy: luau.rs `saved` and `mine`, two lines each

2026-12-14  `string.match` and `string.find` are typed by their pattern
  before:  let wish = string.match(text, "^%s*(.-)%s*$")          -- a `string`, though Luau gives nil when nothing matches
           let parts = string.match(text, "^(%d+)%.(%d*)$")       -- a `string`: the second capture lost
  after:   let wish = string.match(text, "^%s*(.-)%s*$")          -- a `string`: every piece may be left out, so it always matches
           let (whole, fraction) = string.match(text, "^(%d+)%.(%d*)$") ?? return fail("invalid")
           let (first, last) = string.find(text, "%d+") ?? (0, 0)
  why:     decimal's parse reads four captures; Roblox's API dump types `match` as one `string`, which is wrong both ways. A written pattern says how many captures it has, each a `string` (`()` an `int`), so the result is a tuple of them, or the whole match where there are none, optional. A pattern every piece of which may be left out (`*`, `-`, `?`, with a `.*` or `.-` where it is held at both ends) always matches when no start is given, so it is not optional, and game 9's `string.match(text, "^%s*(.-)%s*$")` reads as before. A pattern that isn't written gives `string?`.
  undo:    easy: check.rs `pattern_result`; tools/roblox-api.py OVERRIDES

2026-12-14  `buffer` is a type, and `bit32` calls and `buffer`'s integer reads give an int
  before:  -- no way to name a buffer; bit32.band(a, b, c) refused: "takes 1 value"; buffer.readu8 gives a number
  after:   fn compress(words: buffer, state: buffer) { ... }
           let w = bit32.bxor(bit32.rrotate(x, 7), bit32.rrotate(x, 18), bit32.rshift(x, 3))   -- an int
           buffer.fill(b, 0, 0)                                       -- the count may be left out, as Luau's docs say
  why:     SHA-256 keeps its state in buffers and is all `bit32`. Luau's `bit32` takes any count of values (the dump wrote one), and every call but `btest` gives a whole number from 0 to 2^32, as do `buffer.len`, `readbits` and `readi8` to `readu32`. A parameter the dump types `T?` may be left out. Regenerating api.txt from the same dump with no change to the tool gives the same file.
  undo:    easy: types.rs `Ty::Buffer`; tools/roblox-api.py WHOLE_RESULTS and OVERRIDES

2026-12-14  `if let (a, b) = ...` and `while let` are built
  before:  loop {                                                     -- `while let` planned, and `if let` took one name
               let (e, p, v) = moving.next() ?? break
               set(world, e, position, p + v * DT)
           }
  after:   while let (e, p, v) = moving.next() {
               set(world, e, position, p + v * DT)
           }
           if let (step_up, pos, vel) = self.do_step_up(state.pos, state.vel, dt) { ... }
           -- Luau: local e: number?, p: vector?, v: vector? = Query2_next(moving)
           --       if e ~= nil then ... else break end
  why:     jecs's query is walked once per step, and Chickynoid's step-up gives three values or nil. An optional tuple is Luau's several values or one nil, so the parts are taken straight into locals and the first tested, with no table, when the tuple is read only by them and its first part is never nil. `while let` is a `while true` whose `if let` breaks on nil. With it the jecs port's step is level with jecs interpreted.
  undo:    easy: check.rs `if_` (PatKind::Tuple) and the While arm; luau.rs `parts_if`

2026-12-14  The carried ports run beside their originals in `cargo test`
  before:  carried/ports/: decimal, jecs, rbx-cryptography, Chickynoid in the old Rivet, which this compiler doesn't read
  after:   ports/decimal, ports/sha256, ports/chickynoid, ports/jecs: the original unchanged, `expected.out`, the port in this Rivet
           cargo test                        -- compiler/tests/ports.rs: each original's drive.luau and each port, at every level
           python3 ports/run.py chickynoid   -- both on real Roblox
  why:     the ports are code the compiler must run, and a test keeps them running. Each is real code by others, under its license, so it shows where Rivet hurts on code nobody wrote for it (each port's README).
  undo:    easy: delete ports/ and compiler/tests/ports.rs

2026-12-14  Tests that reach Roblox run off Roblox, on a stand-in server Rivet writes
  before:  $ rivet test examples/orchard
           skip  a trade moves the fruit and the coins once, however often it is accepted
                 runs on Roblox, with --roblox: it reaches `join` at trading.rivet:107
           12 tests: 5 passed, 0 failed, 7 on Roblox not run      -- and CI ran only those five
  after:   $ rivet test examples/orchard
           ok    a trade moves the fruit and the coins once, however often it is accepted
           12 tests: 12 passed, 0 failed                           -- 0.15 s; cargo test and CI run all twelve
           $ rivet test examples/orchard --roblox                  -- the seven on real servers too; both must agree
  why:     pains 31 and 35 (the part still open: CI ran no test with players), with 29. The test's task, the same Luau a Luau execution task runs on Roblox with `runtime::PLAY`, runs on `compiler/src/standin/server.luau`: Instances as Roblox's API names their members (read from api.txt for the classes the program names), deferred events as the test place has them, tags, attributes, data stores, CFrames and Color3s in 32-bit floats, and a clock of 16,667 µs frames that a wait jumps. Its rule: Roblox's answer or none. What it can't give as Roblox would (a property read before it is set with no default known, a method not written, an event Roblox fires on its own such as Touched or Died, where an unanchored part is) stops the test as a gap, set aside for `--roblox` with its line, never a different answer. Its facts were read on Roblox 0.750 through Open Cloud: `tests/standin/probe.luau` asks both 116 questions and all 116 answers agree; `cargo test` holds the stand-in to Roblox's saved answers, and `check.py` asks Roblox again. With `--roblox` a test runs on both and fails if they disagree: Orchard, Gavel, Cove, Regatta, Cinder and test-roblox.rivet's 26 tests agreed. r-engine 0.28.0 (research/editors-packages-runtimes.md) runs whole places off Roblox too, but is GPL, so it could only run beside Rivet as a separate program, and a test needs PLAY's players and remotes inside the server; the stand-in is Rivet's own, about 2,000 lines of Luau. Random numbers start from one seed, so a run repeats. No change to how Rivet looks.
           Left out: the test place's own contents (the stand-in's place starts empty), physics, touches, deaths, raycasts, tweens, text filtering, packages' `require`; each is a gap today.
  undo:    easy: main.rs `test`, tests/cases.rs; standin.rs and standin/server.luau go

2026-12-14  `as?` asks an `any` what it holds
  before:  let (saved, _) = await coin_store.GetAsync(key)
           let coins: int = saved ?? 0                   -- unchecked: a table saved by a newer game reads as a number
  after:   if let old = saved as? int {
               coins.Value = old
           } else if let new = saved as? [string: any] {
               coins.Value = new["coins"] as? int ?? 0
           }
           -- Luau: local old: number? = saved
           --       if not (type(old) == "number" and old % 1 == 0) then old = nil end
  why:     simple-game's server reads a save that is a number in old games and a table in new ones, as many games do after a change; a value of Roblox's or a data store's had no way to be asked. `as?` already asks an Instance its class; from `any` it asks Luau's type: `int` (a whole number), `number`, `string`, `bool`, `[any]` or `[string: any]` (a table), and a table's values are `any` again. `any` is a type that can be written, for those two. Anything else from `any` is an error that lists what it gives.
  undo:    easy: check.rs `as_opt`; luau.rs `class_test`, `class_test_fails`

2026-12-14  Of a Roblox function's several forms, the one its written values fit
  before:  Coin(color: BrickColor.new("Really red"))      -- error: expected number, and this is string (the first form)
  after:   Coin(color: BrickColor.new("Really red"))      -- the form that takes a name
           Size: NumberSequence.new([NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0)])
  why:     the checker took the first form that takes as many values, so half of Roblox's constructors could not be called the common way. Among the forms that fit by count, the first whose types the values fit, as far as their text shows (a written string, number, bool or list, or a local of a known type); anything else fits any form. No value is checked twice. With it, `OrderedDataStore.GetSortedAsync`'s `minValue` and `maxValue` may be left out, as its docs say ("Optional parameter"), and an ordered store's bounds are ints.
  undo:    easy: check.rs `sig_args`, `written_fits`; tools/roblox-api.py OVERRIDES

2026-12-14  A port's harness includes its files, so the original runs unchanged beside a stand-in world
  before:  python3 carried/ports/simple-game/assemble.py > /tmp/original.luau   -- a script per port glued the files together
  after:   -- ports/simple-game/drive.luau
           --#include roblox.luau
           module(Modules, "CoinManager", function(script)
           --#include original/CoinManager.lua
           end)
           -- ports/simple-game/stand-in.luau: the world, then --#program where the port runs, then the play
  why:     an original that needs Roblox's instances, signals and data stores runs off Roblox only inside a stand-in world, and its files must stay as their authors wrote them. `compiler/tests/ports.rs` reads `--#include path` in a drive or a stand-in as that file, and `--#program` as where the port runs. The stand-in's Instances are userdata, as Roblox's are, since a `Result` tells an `Err` from an Instance by `type`.
  undo:    easy: compiler/tests/ports.rs `expand`

2026-12-14  An error says the fix that fits where the slip is, and says it once
  before:  lobby.rivet:204: this may be nil (BasePart?), so it has no `Position` yet
             help: handle the nil first: `let x = value ?? return`
           sky.rivet:176 and 180: the same, twice, inside a `for`
           arena.rivet:336: no name `feed` here                    -- a `client let` further down
           workshop.rivet:300: no name `helpr` here  help: did you mean `Helper`?   -- the enum, not the value
           fighter.rivet:97: the product `coin_pack` waits, and a product can't     -- at the name, not the wait
           garden.rivet:183: this holds int, and this change gives number
             help: a number written whole is an int: give it a type, as in `var x: number = 3`
           arena.rivet:348: this takes 3 values, and is given 2, then two type errors
  after:   lobby.rivet:204: `root` may be nil (BasePart?), so it has no `Position`
             help: handle the nil where `root` is made: `let root = root_of(player) ?? return false`
           sky.rivet:176: ... help: handle the nil where `part` is made: `let part = mote.part ?? continue`
           picking.rivet:100 (a test): ... help: handle the nil where `grower` is made: `let grower = Grower.of(cy)!`
           lanterns.rivet:63: ... help: read through the nil with `?.`: `player.Character?.Head`
           round.rivet:355 (a test): ... help: a test stops on a nil with `!`: `Keeper.of(ana)!.singed`
           arena.rivet:336: `feed` lives on the client, and this runs on the server
           workshop.rivet:300: no name `helpr` here  help: did you mean `helper`?
           fighter.rivet:99: `coin_pack` is a product, which can't wait: ...    -- at `await task.wait(1)`
           garden.rivet:183: `garden.coins` is an int, and this change makes it a number
             help: make the change whole: `garden.coins += math.round(worth(plant.seed) * 1.5)`
           arena.rivet:348: `cooled` runs on one player's client: name the player first
             help: `cooled(player, ability, cooldown(ability))`, or `cooled.all(ability, cooldown(ability))` for every player
  why:     the brief from the game pages (PR 86): five slips got a help that didn't fit. A nil is handled best where the `let` made it, so the help names that line's own code with the leave that fits there: `?? continue` in a loop, `?? return` with the value the function gives back (`false`, `nil`, `0`, `""`), `!` in a test, inline for a chain, `if let` where nothing can leave, `?.` when the read is a `let`'s whole value or a line's call, and a name for a chain that is set. Each name is told once, where it is first read, since the fix is in one place (orchard's slip went from 4 errors to 1, starfall's and quarry's from 2). A top-level name a function reads from further down says so, or says it lives on the other side when the function runs there, since moving it up wouldn't mend that. `did you mean` weighs case only between names equally close, and a lowercase name that is a type's says the type needs a value. Slips found on the same pages got the same treatment: `/` where an int goes offers `//`, a fraction `math.round`, a CFrame where a Vector3 goes `.Position`, a string that names an enum case `.Iron`, `"47"` compared with an int `47`, a client remote called without its player or a server remote with one names the call written right, and a misspelt field, a mistaken `use` or a product's missing saved struct no longer adds an error for each read after it. `??` with `continue` and `break` was built and is now in language.md. No change to how Rivet looks.
  undo:    easy: check.rs `nil_note`, `fit_help`, `below_sides`, `remote_call`; waits.rs `first_wait`

2026-12-14  A stop on Roblox is its first line as the error, and the rest a structured warning just before it
  before:  -- Luau, every stop in a thread:
           error(`{message}\n  in the {started}, sent by Ana (1): share(0)\n  the last calls the server heard, ...`, 0)
           -- Error Report: one error per stop, since its text holds who sent what and "3.1 s before"
  after:   -- Luau, on Roblox (LogService:Warn there); off Roblox unchanged:
           logs:Warn("{stop}\n{more}", { stop = first, more = rest })   -- the whole stop, counted by its template
           error(first, 0)                                               -- "main.rivet:9: an int // by 0", counted by its text
           logs:Warn("slow: the " .. started .. " ran {ms} ms in one go (a frame has 16.7 ms)", { ms = ms })
           -- $ rivet errors tests/roblox/stops
           -- main.rivet:9: an int // by 0
           --   2 times on the server, last at ...
           --   in the remote `share`, sent by Ana (1): share(0)
           --   the last calls the server heard, oldest first: ...
  why:     pains 39 and 20. The Error Report counts an error by a hash of its message (Error Reporting guide, read 2026-12-14: "Each distinct error is identified by a message hash"; groups are regex rules on the message), so a stop whose text names players, values and seconds is a new error every time. Checked on the test game's Error Report through Open Cloud (`ErrorCount` by `MessageHash`, `log-details`): warnings are counted too, and Roblox already writes `<Player>` for a player's name in a client's error, but not the rest. Structured logs are counted by template, and on Roblox 0.750 (Luau execution task, 2026-12-14) `LogService:Warn(template, context)` prints the filled-in text, through MessageOut too. So the error a thread raises is its first line, its Rivet place and message, and the rest goes just before it as one structured warning whose template never changes. Roblox's own stack stays on the error. Not `LogService:Error`: its server logs have no stack trace (a known issue, server-logs post), and `error` keeps it. The slow-thread warning is structured too, so its milliseconds don't split it. `rivet errors` joins each stop with the warning before it that has the same first line, from the rendered text or from a `stop`/`more` context, counts repeats by the error and its stack, and shows the last stop's rest. Off Roblox there is no `LogService:Warn`, so stops in `rivet run` and the case tests are whole, and no expected output changed. Checked: `tests/roblox/run.py threads` and `quarry` on real Roblox, which now read the whole stop from the warning and check the error is the first line alone; `tests/cloud.rs` with two stops of different calls and a template with its context. Checked live, 2026-12-14, Roblox 0.750: Luau execution tasks never reached the Error Report in 30 minutes, so `tests/roblox/stops`, whose remote stops twice with different calls heard, was published live to the check place and the owner joined it once. The Error Report (`ErrorCount` by `MessageHash`, then `log-details`) shows `main.rivet:9: an int // by 0` as one error counted 2, and the warning as one entry, `{stop}\n{more}`, counted 2. The server log gives the warning's text filled in, with `messageTemplate` and `context` (JSON text) beside it, and `rivet errors tests/roblox/stops` printed the stop once, "2 times on the server", with the last stop's three calls.
           Rivet's stand-in server (`compiler/src/standin/`, from main since) gets `LogService:Warn`, filling in the template as Roblox does, so tests that reach Roblox still run off it.
  undo:    easy: runtime.rs THREADS (`logs`), publish.rs (`stop_rests`, `take_rest`)

2026-12-14  An attribute's Roblox enum item, and its change, read from Rivet
  before:  let key = instance.GetAttribute("ActivationKeyCode") as? Enum.KeyCode
           -- error: `as?` from `any` gives an int, a number, a string, a bool, an `[any]` or a `[string: any]`, not Enum.KeyCode
           on instance.GetAttributeChangedSignal("Activatable") until instance { ... }
           -- error: `on` needs an event, such as `part.Touched`, and this is RBXScriptSignal
  after:   let key = instance.GetAttribute("ActivationKeyCode") as? Enum.KeyCode
           -- Luau: if not (typeof(key) == "EnumItem" and key.EnumType == Enum.KeyCode) then key = nil end
           on instance.GetAttributeChangedSignal("Activatable") until instance { ... }
  why:     WTH's activation (ports/wth-activation) keeps a part's key in an attribute and switches a part on and off when its `Activatable` attribute changes. An attribute holds an EnumItem as well as the values `as?` already asked for, so `as?` asks its enum too. GetAttributeChangedSignal fires with no values, as GetPropertyChangedSignal does (its docs: "similar to GetPropertyChangedSignal() but for attributes"), so tools/roblox-api.py types it `event()` and `on` takes it. Both were what the port needed and small.
  undo:    easy: check.rs `as_opt`; luau.rs `class_test`, `class_test_fails`; the override in tools/roblox-api.py

2026-12-14  A port that can't print what its original prints says what it prints instead
  before:  every port prints expected.out
  after:   ports/wth-activation/port.out: expected.out with KeyPad pressed, five lines more
           -- original:  if not gameProcessed and inputObject == activation.ActivationKeyCode(instance) then
           -- Rivet:     error: InputObject and Enum.KeyCode? are never equal
           -- port:      if not processed and input.KeyCode == activation_key_code(instance) {
  why:     the original compares an `InputObject` with an `Enum.KeyCode`, which are never equal, so its KeyCode way of switching on never works. Rivet refuses the line, so the port must write what it means. `compiler/tests/ports.rs` checks a port against `port.out` where there is one, the original still against `expected.out`, and fails if the two are the same; the port's README names each line that differs. The old harness had the same, `apart:`.
  undo:    easy: compiler/tests/ports.rs `port_out`

2026-12-14  Rivet beside a game's Luau: Roblox's calls of any count, `as?` an Instance from `any`, a game's own characters
  before:  network.log.Fire("monster hit", manifest, health)     -- error: `BindableEvent.Fire` takes 1 values, and is given 3
           on remote.OnServerEvent |player, hitbox, at| { }      -- error: this event gives 1 value
           let part = hitbox as? BasePart                        -- error: `as?` from `any` gives an int, a number, ...
           let body = player.Character as? Model                 -- nil in Vesteria: its characters have no Humanoid
  after:   network.log.Fire("monster hit", manifest, health)
           on network.playerRequest_damageEntity.OnServerEvent |player, hitbox, position, sourceType, sourceId, sourceTag, guid| {
               let target = (hitbox as? BasePart) as? Hitbox ?? return
               let at = position as? Vector3 ?? return
           }
           let body = player.Character as? Model ?? return nil
           -- Luau: if not (typeof(part) == "Instance" and part:IsA("BasePart")) then part = nil end
           --       if typeof(at) ~= "Vector3" then at = nil end
           --       local body = player.Character  if body ~= nil and not body:IsA("Model") then body = nil end
  why:     Vesteria's damage manager is one module of a Luau game: its hits come in on a RemoteEvent and BindableEvents that Vesteria's network module made, with six values, and it sends on others. Roblox's API dump types those values `Tuple`, which tools/roblox-api.py wrote as one `any`; now a last `Tuple` is `...: any`, so `Fire`, `FireAllClients`, `Invoke` take values as written and `Event`, `OnServerEvent` give each name an `any`. What arrives is asked with `as?`, which from `any` now gives an Instance of a class (`typeof` "Instance", then `IsA`) or a Roblox data type (`typeof`). `player.Character` stays Roblox's rig, but `player.Character as? Model` reads the model as it is, since a game with its own characters has no `Humanoid`; children.rivet's `as? Body` loses a check it made twice. A Rivet game's own remotes stay `server remote fn`, checked whole; these are for the edge with Luau.
  undo:    easy: tools/roblox-api.py `params` (then api.txt again); roblox.rs `event`; types.rs `Signal`; check.rs `on`, `as_opt`; luau.rs `class_test`

2026-12-14  Parts stand apart: `rivet fmt` puts a blank line around every block and every statement that takes more than one line
  before:  fn play_match() {
               won = nil
               let fight = Folder(Name: "Fight", Parent: workspace)
               on RunService.Heartbeat until fight |dt| {
                   step_shots(dt)
               }
               while not over(beacon_hp(.Red), beacon_hp(.Blue), seconds) {
                   let dt = await task.wait(0.1)
                   left -= dt
               }
               finish()
               TextLabel(Text: "Draw your boat", Position: UDim2(0, 12, 0, 8), Size: UDim2(1, -24, 0, 26), TextScaled: true)
           }
  after:   fn play_match() {
               won = nil
               let fight = Folder(Name: "Fight", Parent: workspace)
           
               on RunService.Heartbeat until fight |dt| {
                   step_shots(dt)
               }
           
               while not over(beacon_hp(.Red), beacon_hp(.Blue), seconds) {
                   let dt = await task.wait(0.1)
                   left -= dt
               }
           
               finish()
           
               TextLabel(
                   Text: "Draw your boat",
                   Position: UDim2(0, 12, 0, 8),
                   Size: UDim2(1, -24, 0, 26),
                   TextScaled: true,
               )
           }
           -- the Luau Rivet writes is spaced the same way: a blank line around each `function`, `if`, `for` and `do`
  why:     the owner, 14 December: the code is "bunched together with no empty lines in between, making it harder to read". The formatter kept the author's blank lines but added none, and every game was written with few. Now, among the statements of a block or the file, and the members of a struct, an enum or an `impl`, one that takes more than one line has a blank line before and after it, and so does a comment of its own after code; one-line statements stay together, so a run of settings still reads as one group. Line breaks are still kept as written; only blank lines are added. A `match`'s arms stay as written, since an arm is one case, not a step. Every game, case, check and language.md sample is reformatted, and every Instance line past 100 columns takes one property a line; `cargo test` fails on a file or sample out of the layout. `-(a + b)` no longer gets a space after its sign.
  undo:    easy: compiler/src/syntax/format.rs `apart`, compiler/src/luau.rs `space_luau`

2026-12-14  An enum without values is its case's number in Luau; saves, attributes, stops and checks still show its name
  before:  enum Seed { Carrot, Pumpkin, Sunflower }
           server remote fn pick(player: Player, seed: Seed) { garden.chosen = seed }
           -- Luau: local function pick(player, seed: string)           -- "Carrot", "Pumpkin" or "Sunflower"
           --       return {coins = 10, seeds = {["Carrot"] = 5}, chosen = "Carrot", ...}
           --       buffer.writeu8(out, at, if a1 == "Fire" then 0 elseif a1 == "Ice" then 1 else 2)
           --       local e_state = rivet_names_State[buffer.readu8(rivet_b, rivet_at + 15) + 1]
           --       if e_state == "Attacking" then
  after:   -- the same Rivet
           -- Luau: local seed = buffer.readu8(rivet_b, rivet_at)        -- 0, 1 or 2, kept as it is
           --       return {coins = 10, seeds = {[0] = 5}, chosen = 0, ...}
           --       buffer.writeu8(out, at, a1)
           --       local e_state = buffer.readu8(rivet_b, rivet_at + 15)
           --       if e_state == 2 then
           -- saved as before: {"seeds": {"Carrot": 5}, "chosen": "Carrot"}
           -- a stop: cast(.Heal, Vector3(1, 2, 3)); expect(seed == .Pumpkin) fails with .Carrot
  why:     step 12, networking (the brief "Enums as case numbers in Luau"): the server picked each case's byte by comparing names and the client looked each name up, which hand-written Luau never does. A case is its place from 0, so the wire carries it as it is and a `match` compares numbers. Everything a person or an older program reads keeps the name: a save and the `.mine` mirror (`rivet_encode` and `rivet_decode` turn numbers into names and back through `{cases = {...}}`, so every save already written loads, and cases can be reordered or added in any place without touching saves), an attribute or a tag (Studio shows them, a person sets them; `attr_value` and `rivet_names_<Enum>`), a stop's values, an `expect` that fails and a test's report (`shows_as`). An attribute a person set to a name that is no case reads as the default, as before. A check of a value sent from outside is `type(v) == "number" and v // 1 == v and v >= 0 and v < 3`. Enums with values keep their tables, whose first item is the case's name. `tests/roblox/run.py saving`, `garden`, `workshop`, `keep`, `beacons`, `lanterns`, `harbor`, `quarry`, `regatta`, `wire` and `sends` pass on real Roblox, their checks now reading numbers where the server holds them and names in saves, attributes and mirrors.
  undo:    medium: luau.rs `case_names`, `plain_enum`, `attr_value`, NewCase and `pat_cond`; runtime.rs `rivet_encode`, `rivet_decode`; wire.rs `Shape::Case`

2026-12-14  The calls a server heard are rows of a ring, read only when a stop shows them
  before:  -- Luau: rivet_heard(player, "cast", "ev", spell, at)
           --       function rivet_heard(player, name, how, ...)
           --           local call = { os.clock(), player, name, how, table.pack(...) }   -- two tables a call
           --           at = at % 12 + 1
           --           heard[at] = call
           --           hearing[coroutine.running()] = call
  after:   -- Luau: local rivet_r = rivet_ring
           --       rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 1, rivet_b
           --       rivet_said[1] = {"cast", rivet_unpack.cast, {"Fire", "Ice", "Heal"}, "v"}
           -- a stop, as before:
           --   in the remote `strike`, sent by Cy (9943): strike(Workspace.Quarry.Rock)
           --   the last calls the server heard, oldest first:
           --     Bo (9942): pay(Workspace.Quarry.Iron Gate), 3.1 s before
  why:     the brief "A remote call that costs less to hear": the record made two tables and called `os.clock` and `coroutine.running` on every call, which put a cast at 2.6 times the target off Roblox. Now twelve rows are made once, linked in a ring by their first slot, and a call fills the next: the player, one number for the time and the remote (the frame's clock in ms, kept by a Heartbeat handler, times 4096, plus the remote's number), and its values as they came, a buffer unread. Only a stop reads them back, through `rivet_said[n]`: the name, the reader of a packed remote, and how to show each value. A stop in a remote names its own call from the values its thread was given (`rivet_thread`'s fifth value is the remote's number) instead of `coroutine.running`. What a stop shows is the same, but the time is the frame's, so calls in one frame show the same "s before". On Roblox the row costs a cast about 10 ns (157 against 148 ns, a probe of the cast's own Luau). `tests/roblox/run.py quarry` and `threads` pass on real Roblox, naming the calls as before.
  undo:    easy: runtime.rs `HEARD`, `SENT`, `LAST` and `threads`; luau.rs `heard_row_line`, `said_line`, `said_how`

2026-12-14  A server remote that can neither stop nor run long is connected as it is, with no thread around it
  before:  server remote fn cast(player: Player, spell: Spell, at: Vector3) {
               casts += 1
               aim += math.floor(at.X * 4) + math.floor(at.Z * 4)
           }
           -- Luau: remote_cast.OnServerEvent:Connect(rivet_thread("remote `cast`", function(player, ...)
           --           ...
           --       end, true))
           --       local _2 = aim + (math.floor(at.X * 4) + math.floor(at.Z * 4))
           --       if _2 * 0 ~= 0 then rivet_whole("math.floor") end
  after:   -- the same Rivet
           -- Luau: remote_cast.OnServerEvent:Connect(cast)
           --       aim = aim + (math.floor(at_X * 4) + math.floor(at_Z * 4))
  why:     `rivet_thread` names a stop's Rivet lines and times a run for the slow warning and the MicroProfiler: `xpcall`, two `os.clock`s, `profilebegin` and `profileend`, 150 ns a call on Roblox's fast machines and 290 on its slow ones, against 13 and 26 for the call alone (a probe, 200,000 calls). A server remote whose body has no loop, no call but `math`'s and `Vector3.new`, and nothing of Roblox's (`plain_remote`) can't stop and can't run near 4 ms, so the thread did nothing for it. Its sum of `math.floor` calls is tested for NaN only when a value in it could be one: here every value is a number the remote's reading checked finite, times a written number (`finite_bound`), which the check `whole_chain` adds no longer writes. The call is still a row of the ring. A remote with a loop, a call or a Roblox value keeps its thread, and its slow warning (`tests/roblox/run.py threads`, `crunch`).
  undo:    easy: luau.rs `plain_remote`, `plain_luau`, `finite_bound`

2026-12-14  A server remote whose values all have fixed sizes reads its buffer itself
  before:  -- Luau: remote_cast.OnServerEvent:Connect(rivet_thread("remote `cast`", function(player, ...)
           --           local rivet_ok, spell, at = rivet_unpack.cast(...)       -- a call, and a Vector3 made
           --           if not rivet_ok then return end
           --           rivet_heard(player, "cast", "ev", spell, at)
           --           cast(player, spell, at)
  after:   -- Luau: @native local function cast(player, rivet_b)
           --           if type(rivet_b) ~= "buffer" then return end
           --           if buffer.len(rivet_b) ~= 13 then return end
           --           local spell = buffer.readu8(rivet_b, 0)
           --           if spell > 2 then return end
           --           local at_X, at_Y, at_Z = buffer.readf32(rivet_b, 1), buffer.readf32(rivet_b, 5), buffer.readf32(rivet_b, 9)
           --           if (at_X + at_Y + at_Z) * 0 ~= 0 then return end
           --           ...
  why:     as the client's `show` already did (`Fuse`), the server's `cast` takes the buffer, with its checked reading as its first lines: the same checks, in the same order, and a misfit still drops the call. A Vector3 the body reads only by its parts is three locals, checked finite together, and no Vector3 is made. It holds for a server remote with no `@latest`, no answer, outside a test, whose values all have fixed sizes (`plan_hears`); the rest keep `rivet_unpack`. A remote whose name is the function's is named "the remote `cast`" in a profile, as in a stop.
  undo:    easy: wire.rs `Hear`, `plan_hears`, `hear_head`; luau.rs `heard_fn`

2026-12-14  A client's call of a server remote whose values have fixed sizes writes them into the buffer where it is
  before:  cast(spells[c % 3 + 1], Vector3(c % 200 * 0.5 - 50, 2, c % 300 * 0.25))
           -- Luau: remote_cast:FireServer(rivet_pack.cast(spells[_2] or rivet_past_end(spells, _2), Vector3.new(c % 200 * 0.5 - 50, 2, c % 300 * 0.25)))
  after:   -- the same Rivet
           -- Luau: local _3 = buffer.create(13)
           --       buffer.writeu8(_3, 0, spells[_2] or rivet_past_end(spells, _2))
           --       buffer.writef32(_3, 1, c % 200 * 0.5 - 50)
           --       buffer.writef32(_3, 5, 2)
           --       buffer.writef32(_3, 9, c % 300 * 0.25)
           --       remote_cast:FireServer(_3)
  why:     the target makes a Vector3 and calls its packing function; Rivet now does neither: a call of a remote whose values all have fixed sizes (`in_place`) writes each where the call is, and a `Vector3(...)` written in the call goes in as its three numbers. A value given as a name is read once into a local. `rivet_pack.cast` stays, for the checks and the tests.
  undo:    easy: wire.rs `in_place`; luau.rs `pack_in_place`

2026-12-14  A remote of one list of fixed-size items sends no count: the buffer's length is the count
  before:  -- Luau: local out, at = buffer.create(uintsize(n1) + n1 * 16), 0
           --       at = uint(out, at, n1)                                    -- 1,613 bytes a snapshot
           --       rivet_n, rivet_at = rivet_readuint(rivet_b, rivet_at, rivet_len)
  after:   -- Luau: local out, at = buffer.create(n1 * 16), 0                 -- 1,612, as the target
           --       local rivet_n = rivet_len // 16
           --       if rivet_len % 16 ~= 0 or rivet_n > 200 then return end  -- on the server, which can't trust it
  why:     the target sends the snapshot with no count, as its length says it; so does Rivet now when a remote's one value is a list of items of one size (`lone_list`), and a list of none is an empty buffer. The server still drops a buffer whose length is not a whole number of items, or more than 200 of them (`tests/roblox/run.py wire`: every cut that is not whole, a byte past the end, 201 cells).
  undo:    easy: wire.rs `lone_list`

2026-12-14  A function's loop keeps the top-level vars it changes in locals, and writes them back after, and before any stop
  before:  client var seen = 0
           client remote fn show(snaps: [Snap]) {
               for e in snaps {
                   seen += e.id + e.health
                   spot += math.floor(e.position.X * 4) + ...
               }
           }
           -- Luau: seen = seen + (e_id + e_health)                          -- an upvalue, read and set each item
           --       local _1 = spot + (...)
           --       if _1 * 0 ~= 0 then rivet_whole("math.floor") end
  after:   -- the same Rivet
           -- Luau: local seen_ = seen
           --       local spot_ = spot
           --       for ... do
           --           seen_ = seen_ + (e_id + e_health)
           --           local _1 = spot_ + (...)
           --           if _1 * 0 ~= 0 then seen = seen_; spot = spot_; rivet_whole("math.floor") end
           --           spot_ = _1
           --       end
           --       seen = seen_
           --       spot = spot_
  why:     a top-level `var` is an upvalue of every function that names it, which Luau reads and sets slower than a local; the target keeps its sums in the same upvalues, so this is a step past it. A loop in a function whose body calls nothing, waits for nothing and touches nothing of Roblox's (so nothing else can read the var meanwhile) holds each top-level int, number or bool it sets in a local, and writes them back after the loop and before any stop inside it, so a stop shows the values it had. The body may hold `let`, sets, `if`, loops, `break`, `continue`, arithmetic, cases without values and `math.floor`, `ceil`, `round`, `abs` and `sqrt` (`promote`); an int `//` or `%` that may stop on 0 keeps the var where it is. A var a screen follows, a column of a list of structs and a spilled top-level name are left as they are. `tests/cases/loop-vars.rivet` stops part way through such a loop and prints the vars after.
  undo:    easy: luau.rs `promote`, `unpromote`, `write_back`

2026-12-14  The speed check runs the stand-ins native with the form, and on Roblox runs the forms in turns in one task
  before:  -- run.py: on Roblox, each form in tasks of its own; the middle of nine tasks
           -- off Roblox, --codegen compiled the stand-ins natively only for a form with no @native function
  after:   -- run.py: each task runs Rivet and the target seven times each, in turns (A B B A A B ...),
           --         a task's time for a form is the middle of its seven, and the middle of nine tasks is reported
           --         with each form's time over the target's, task by task
           -- a form with @native functions gets @native stand-ins too
  why:     Roblox lands a task on one of two speeds of machine, so the middle of nine separate tasks said mostly which kind each form drew: Rivet ran 15.7 to 16.8 µs a snapshot on the fast ones and 27.1 to 32.5 on the slow. Run in one task, both forms get the same machine. Seven turns, not three, since one turn on a slow machine moved by a tenth; the report's task-by-task line says how often each form was faster. Off Roblox, Luau compiles natively only the `@native` functions of a module that has any: the target has none, so all of its module was native, stand-ins included, and Rivet's stand-ins were interpreted beside its native code.
  undo:    easy: bench/targets/run.py `together`, `native`, `paired_with_target`

2026-12-14  `var (a, b) = ...` takes a tuple apart into names that can change
  before:  let (moved_pos, moved_vel, hit_something) = self.project_velocity(state.pos, flat_vel, delta)
           var walk_vel = moved_vel                       -- Chickynoid's port, to change one part
  after:   var (walk_pos, walk_vel, hit_something) = self.project_velocity(state.pos, flat_vel, delta)
           -- Luau: local walk_pos: vector, walk_vel: vector, hit_something: boolean = Simulation_project_velocity(...)
  why:     the brief from the ports (PR 88 and 91). Luau's `local a, b = f()` names parts that can all change; Rivet had only `let`, so a part to be changed was named twice. `var` before the pattern, as `var` before a name; every part it names can change, `_` still skips one. Setting a part of a `let (c, d)` now says how: "declare them with `var` to change them: `var (c, d) = ...`". The grammar takes `var (` as a pattern, since `var` alone is always followed by a name.
  undo:    easy: parser.rs `var_decl`, tree.rs `DeclKind::Let.mutable`; check.rs `let_parts`

2026-12-14  `for` walks a struct through its `fn next(self) -> T?`
  before:  let moving = query2(world, position, velocity)
           while let (e, p, v) = moving.next() {          -- jecs's port
               set(world, e, position, p + v * DT)
           }
  after:   for (e, p, v) in query2(world, position, velocity) {
               set(world, e, position, p + v * DT)
           }
           -- Luau, as `while let` writes it:
           --   local walk: {any} = query2(world, position, velocity)
           --   while true do
           --       local e: number?, p: vector?, v: vector? = Query2_next(walk)
           --       if e ~= nil then ... else break end
           --   end
  why:     jecs's query is an iterator (`for e, p, v in world:query(A, B)`), and every walk over a struct that hands out values one by one, a query, a path, a queue, is a `for` to whoever reads it. Of the ways other languages let a type be walked: Luau's `__iter` needs a metatable, which Rivet's structs don't have and which native code calls through; Rust's `Iterator` and Swift's `Sequence` are traits, and Rivet has none yet; Python's `__next__` and Lua's generic `for` call a function until it gives nil. The last fits Rivet as it is: a method named `next` that takes only `self` and gives an optional value, a tuple for several names. The `for` calls it directly, so the walk is a plain call in a `while`, as fast as the `while let` it replaces. A struct is walked from where it is, so a second `for` over a finished walk gives nothing; a fresh walk is a fresh struct. A struct with no such `next` says what it needs.
  undo:    easy: check.rs `for_next`; the ports go back to `while let`

2026-12-14  Every struct, list, map and set has `copy()`
  before:  fn copy(self) -> State {                       -- Chickynoid's port, a hand copy naming every field
               State(pos: self.pos, vel: self.vel, ...)   -- 11 fields; Constants has another, of 16
           }
  after:   let saved = state.copy()
           -- Luau: local saved: {any} = table.clone(state)
  why:     Chickynoid calls `DeepCopy` on its state and constants to keep a step's snapshot; a hand copy must name each field, and goes stale when one is added. A copy is one level deep, as Luau's `table.clone`, Python's `copy.copy` and JavaScript's spread are: a list in a field is still the one both share. A deep copy would have to decide for each Instance, closure and shared struct inside, so it is left to code that knows. `table.clone` is the fastest copy Luau has: 92 ns for an 11-field struct off Roblox, Luau 0.750, where a written-out table of its fields takes 111 to 163. A saved struct can't be copied, since the copy would be saved nowhere, and a struct can't declare its own `copy`.
  undo:    easy: check.rs `copy_of`; Chickynoid's port gets its two `copy` methods back

2026-12-14  A default reads a `let` whose value is written out
  before:  max_id: int = 256                              -- jecs's port; jecs writes HI_COMPONENT_ID
  after:   let HI_COMPONENT_ID = 256
           struct World {
               max_id: int = HI_COMPONENT_ID
           }
           -- Luau: {..., max_id = 256, ...}
  why:     a default is worked out where the struct is made or the function called, which may be in another file or before the top-level line that makes the `let` runs, so it could read no `let`, and a game's named constants had to be written again by hand. A `let` of the same file whose value is written out, a number, string or bool, or an operator or another such `let` over those, has its value before anything runs, so a default may read it, and the Luau holds the value itself. A `let` made by a call, a list, or a `var` still can't be read, and the error now says which `let` would do.
  undo:    easy: check.rs `constant_let`

2026-12-14  `int.parse(text)` and `number.parse(text)` read a number from text
  before:  fn digits(text: string) -> int? {              -- simple-game's port and decimal's, by hand
               var n = 0
               for i in 1..string.len(text) { ... string.byte(text, i) - 48 ... }
               n
           }
  after:   let user_id = int.parse(entry["key"] as? string ?? "") ?? 0
           -- Luau: local user_id: number = rivet_int_parse(...) or 0
           --       rivet_int_parse: tonumber, then nil unless whole and within 9,007,199,254,740,991
  why:     pains 1 and 7. Luau's `tonumber` gives `nil` for text that isn't a number, which Rivet's type has to say, and it reads "inf" and "nan" as numbers, which a client can send to break a sum (a NaN price passes every `<` check). `int.parse` gives an `int?`, nil unless the number is whole and within JavaScript's safe integers, past which ints stop being exact; `number.parse` a `number?`, nil for an infinity or NaN. Both read what `tonumber` reads, so " 42 ", "0x1F" and "1e3" are numbers, and "1_000" and "0b101" are not (Luau 0.750, measured). On the type's name, as Rust's `str::parse`, Swift's `Int(text)` and C#'s `int.Parse`, since a free `parse` couldn't say which.
  undo:    easy: check.rs `parse`; runtime.rs INT_PARSE, NUMBER_PARSE

2026-12-14  A Luau module of the place: `use "@game/…" as shop { … }`
  before:  -- simple-game's port: outside.rivet, a Rivet file standing in for its two Luau modules
           pub fn init_shop() { ... }
  after:   use "@game/ServerScriptService/Modules/ShopManager" as shop {
               fn init()
               fn applyUpgrades(player: Player, character: Model)
           }
           shop.init()
           -- Luau: local shop = rivet_luau_module(require("@game/ServerScriptService/Modules/ShopManager"),
           --           "@game/ServerScriptService/Modules/ShopManager", "init", "applyUpgrades")
  why:     pains 24 and 34, and step 5's games, which live beside Luau their owners already have. A game's own Luau module has no package and often no type annotations, so the game writes what it uses of it, as Rust's `extern` block and TypeScript's `declare module` do, and Rivet checks every call against that. Roblox's `require` takes `@game/` paths since release 700 (platform/roblox.md); a path is the module's place in the DataModel, so a rename shows in one line. The module is checked once, when the game starts: a function named that it doesn't have stops the game there, naming the module and function, instead of at the first call. Only Luau's own values cross, as a Luau package's do. A test that calls one is set aside for `--roblox`, since the stand-in server has no place to require from. Not yet run on real Roblox: the test place has no module of its own to require.
  undo:    easy: parser.rs `use_decl`, check.rs `luau_module`, modules.rs; simple-game's port gets outside.rivet back

2026-12-14  A list that keeps its length is read with no test where the index stays within it
  before:  local t1: number = h + s1 + choice + (ROUNDS[t] or rivet_past_end(ROUNDS, t)) + ...
  after:   local t1: number = h + s1 + choice + ROUNDS[t] + ...     -- in `for t in 1..64`, ROUNDS 64 long
  why:     hard limit 2. SHA-256's port reads its 64 round constants from a list, and each read was tested against the end; the original writes the 64 rounds out by hand. A list named by a `let` with its items written out, never pushed onto or made shorter and never passed on (crate::lists, as for lists that only grow), keeps its length, and an index whose bounds are known (crate::ranges: a `for i in a..b`'s `i`, a sum of such) within 1 and that length needs no test. Off Roblox, Luau 0.750, 8 hashes of 64 KB, middle of 7: native 15.0 to 11.5 ms (4,000 of 40 bytes: 9.3 to 6.7), interpreted 116 to 111. The original takes 2.2 native and 93 interpreted. The rest of the gap is the written-out rounds: by hand, writing the 64 rounds out took the port to 8.1 ms, and writing the 48 schedule rounds out too took it to 98.8, as native code gave up on the function. Rivet doesn't write loops out, since how big a function native code takes is not documented and the fall is 12 times. A `{number}` type on the list's local took 11.9 to 11.4, too little for now.
  undo:    easy: lists.rs `lengths`, ranges.rs `Ranges`; luau.rs `within`

2026-12-14  Reads moved out of a `while` run only when the loop does
  before:  local self_a_columns: {any} = self_a.columns      -- jecs's query: every `next()`, even when the loop runs no turn
           while self.row == 0 do ... end
  after:   if self.row == 0 then
               local self_a_columns: {any} = self_a.columns
               while self.row == 0 do ... end
           end
  why:     hard limit 2. A read a loop can't change is read once before the loop (share.rs), which is a gain for a loop that runs, and a loss for one that runs no turn. A `for` over a list or range nearly always runs; a `while` often doesn't, as in jecs's query, whose loop runs once per archetype while `next()` runs once per entity. When the `while`'s test reads only what can't fail or change anything, compared, the reads moved out go under an `if` of the same test, which costs one more test when the loop runs. jecs's port, 50,000 entities for 20 steps, middle of 5, Luau 0.750: interpreted 158 to 140 ms, native 119 to 109; jecs itself takes 127 and 78.
  undo:    easy: share.rs `guardable`, `copy_test`

2026-12-14  A Luau package's generic function or type is a Rivet generic one; a type pack is one type
  before:  $ rivet add game sleitnick/signal
           sleitnick/signal@2.0.3: `use signal`, then signal.Is()
             types: signal.Connection
             left out: signal.new: a generic function, which Rivet can't call yet
             left out: signal.Wrap: a generic function, which Rivet can't call yet
  after:   sleitnick/signal@2.0.3: `use signal`, then signal.Is(), signal.Wrap(), signal.new()
             types: signal.Signal[T], signal.Connection
           let hits: signal.Signal[int] = signal.new()    -- Luau: local hits = signal.new()
           let c = hits.Connect(|n| heard.push(n))        -- n is int
           hits.Fire("two")                               -- error: expected int, and this is string
  why:     pain 34. `function Signal.new<T...>(): Signal<T...>` and `export type Signal<T...> = {...}` (Signal 2.0.3, the version Wally serves) read as `fn new[T]() -> signal.Signal[T]` and a type with one parameter; its methods' `T...` are that parameter. Rivet's type parameters hold one type each, so a pack is one value: `Signal[int]` fires one int. A package call learns its types as a Rivet generic call does: from its values, then from the type it is wanted as, else "can't tell what `T` is here". `signal.Signal` with no types asks for them, as a generic struct does. A generic alias that isn't a table (`type Callback<T> = (T) -> ()`) stands for its type with the given types put in; a table written in place inside a generic function names none of the function's parameters, so its field is left out and named. A package type's value carries its types (`Ty::Data(d, [int])`). Two packages' Signals are two types, as their two copies are. Proved off Roblox by tests/packages.rs (a stand-in generic package) and tests/cases/kits, and on a real server by `rivet test tests/cases/kits --roblox`.
  undo:    easy: packages/luau.rs `generic_names`, `scope`, `LT::Pack`; roblox.rs `ApiType::Param`, `Generic`; check.rs `generic_sig_args`, `data_env`

2026-12-14  `rivet add pesde:scope/name` takes a Luau package from pesde's registry
  before:  $ rivet add game dancodesrbx/math
           error: Wally's registry has no package `dancodesrbx/math`
  after:   $ rivet add game pesde:dancodesrbx/math as numbers
           fetching pesde:dancodesrbx/math@0.1.1
           added numbers = "pesde:dancodesrbx/math@0.1.1" to rivet.toml
           -- rivet.lock: name = "pesde:dancodesrbx/math", with its blake3 as a Wally package's
  why:     pain 34: 437 Roblox packages are on pesde, some on no other registry (dancodesrbx/math is one; Wally answers 404). pesde 0.7.6 (tag v0.7.6+registry.0.2.4) reads its index from the git repository github.com/pesde-pkg/index, a TOML file per package, and downloads from the registry its config.toml names (registry.pesde.daimond113.com, `/v1/packages/{name}/{version}/{target}/archive`, a redirect to a .tar.gz). Rivet reads the same file raw over HTTPS, so no git is needed, and its own TOML reader now reads whole documents (all 895 index files read). A `roblox` target is used, else `roblox_server`; a Wally dependency in a pesde package installs from Wally, a pesde one from pesde; dev dependencies are left out. The package's `lib` and `build_files` say what goes in; its dependencies go in its own `roblox_packages` folder, as pesde puts them. The prefix keeps Wally the default, as the community's larger registry. pesde 0.8's new registry (registry.pesde.dev) is still a beta, so it isn't used.
  undo:    easy: packages/pesde.rs; `Source::Registry` in packages/mod.rs

2026-12-14  A package's data and model files go in as Rojo makes them
  before:  packages/_Index/acme_kit@1.0.0/data.json      -- left out of the place; require("@self/data") stopped
  after:   data.json, limits.toml  -> ModuleScripts giving the table: return { ["speed"] = 16, ... }
           notes.txt               -> a StringValue holding the text
           lamp.rbxm, sign.rbxmx   -> the model's one instance, named for the file
           strings.csv             -> left out: strings.csv: a localization table
  why:     pain 34: packages ship JSON config, text and models beside their Luau, and Rojo 7.7.1's default sync rules (master 1b7c43d, read 2026-12-14) are what every Wally and pesde package was built against. `.rbxmx` is read by a new XML reader (place/xml.rs); a property type it doesn't read is left out and named. `.csv`, `.yaml`, `.model.json`, `.project.json` and `.plugin.luau` are left out and named, since nothing reads them yet. Script Sync (`rivet dev`) syncs scripts only, so a StringValue or model reaches Studio through `rivet place`.
  undo:    easy: packages/tree.rs `file_item`; project.rs `item`

2026-12-14  A Rivet package names packages of its own, which install beside the game's
  before:  $ rivet add game ../tally
           error: ../tally: a Rivet package that uses packages of its own isn't built yet
  after:   # tally/rivet.toml
           [packages]
           numbers = "pesde:dancodesrbx/math@0.1.1"
           events = "sleitnick/signal@2.0.3"
           # the game's rivet.lock
           [[rivet]]
           name = "tally"
           source = "../../packages/tally"
           uses = ["numbers = pesde:dancodesrbx/math@0.1.1", "events = sleitnick/signal@2.0.3"]
  why:     pain 34. Each owner's packages resolve together, one version per line as the game's do, so a package that needs vec 0.1 beside a game on vec 1.2 gets its own. One the game names the same way, at the same version, is one module; any other is `Packages/tally_vec`. Names are per file: inside tally, `vec` is tally's; in the game, a name only the package gave is "a package of `tally`, not of this game". A Rivet package another names by folder is copied once, by its real path or git commit. Proved by tests/packages.rs and tests/cases/kits.
  undo:    easy: packages/mod.rs `install_rivet`, `Installed::libraries`, `scopes`; check.rs `pkg_lib`

2026-12-14  Tests with packages run on real Roblox, and off Roblox a package sees the tests' Roblox
  before:  $ rivet test tests/cases/kits --roblox
           FAIL  every package on a real server: the game stopped as it started: attempt to index nil with 'Parent'
           $ rivet test game                              -- a package calling task.spawn or Random.new
           stopped with an error: .../signal/init.luau:334: attempt to index nil with 'spawn'
  after:   ok    every package on a real server, on Roblox
           ok    a generic package function and type
  why:     a test on Roblox is a Luau execution task with no `script`, so the game's server `Packages` folder is sent as the tasks' binary input (one upload, as tests/roblox/run.py does for hedge) and the module requires from it. Off Roblox, each package file gets the tests' own `task`, `warn`, `os` and `Vector3`, on its first line so its lines keep their numbers, through a module the tests fill in, found by an alias in a `.luaurc` beside them; `Random` is a Park-Miller generator of its own, since dancodesrbx/math makes one as it loads. On the stand-in server (game 18), a test's packages are that same copy, required with Luau's own `require` kept as `rivet_require`, since the stand-in's `require` is a gap for a script's ModuleScript; so `tests/cases/kits` passes all four off Roblox.
  undo:    easy: tests.rs `binary_input`, `task_script`; packages/mod.rs `STAND_INS`

2026-12-14  An int division by a value proven never 0, and a list's place proven in range, are written without their test
  before:  pub fn share(chest: int, people: int) -> Share {
               if people == 0 {
                   return Share(each: 0, left: chest)
               }

               Share(each: chest // people, left: chest % people)
           }
           -- Luau: return {each = chest // (if people == 0 then rivet_nonzero(0, "//") else people), left = chest % (if people == 0 then rivet_nonzero(0, "%") else people)}
           for i in 2..names.len() - 1 {
               text = "{text}, {names[i]}"
           }
           -- Luau: text = `{text}, {names_[i] or rivet_past_end(names_, i)}`
  after:   -- the same Rivet
           -- Luau: return {each = chest // people, left = chest % people}
           -- Luau: text = `{text}, {names_[i]}`
  why:     hard limit 2: a check that cannot fire costs a compare and a branch, and says nothing. A pass after the shared reads (`proofs.rs`) walks each body in the order it runs and keeps, for each int it reads, its least and most, whether it is never 0, whether it is surely a number, and at most which list's length plus how much. It learns from numbers, lengths, `for i in a..b`, tests (`if n == 0 { return }`, `if xs.len() > 0 { ... }`), `+ - * %`, `math.min` and `math.max`, and a function whose every value given back is known (Orchard's `needs` gives 3, 2 or 1). What it knows dies where a shared read would. A false test says nothing of a NaN, which a product too big for an int can give, so an index must surely be a number. 20 tests are gone from 10 games; a loop that shortens its list keeps its test and stops (`tests/cases/proofs.rivet`), as does a `//` by a var changed after its test (`proofs-zero.rivet`).
  undo:    easy: proofs.rs; luau.rs `checked_division` and `ListIndex` read `p.proven`

2026-12-14  A child or a tag field is read once while nothing could change it, as a struct's field is
  before:  for step in 1..12 {
               whole.Lid.CFrame = hinge * CFrame.Angles(math.rad(step * 9), 0, 0) * CFrame(0, 0.3, -1)
               whole.Prize.CFrame = whole.Prize.CFrame * CFrame(0, 0.12, 0)
               await task.wait(0.03)
           }
           -- Luau: rivet_child_sure(whole, "Prize").CFrame = rivet_child_sure(whole, "Prize").CFrame * CFrame.new(0, 0.12, 0)
           rock.Material = if rock.ore == .Crystal { .Neon } else if rock.ore == .Stone { .Slate } else { .Pebble }
           -- Luau: rock_.Material = if rivet_Rock_ore(rock_) == 5 then ... else if rivet_Rock_ore(rock_) == 0 then ...
  after:   -- the same Rivet
           -- Luau: local whole_Prize = rivet_child_sure(whole, "Prize")
           --       whole_Prize.CFrame = whole_Prize.CFrame * CFrame.new(0, 0.12, 0)
           -- Luau: local rock_ore: number = rivet_Rock_ore(rock_)
           --       rock_.Material = if rock_ore == 5 then ... else if rock_ore == 0 then ...
  why:     each read is a `FindFirstChild` or a `GetAttribute` and a test. Children and attributes are the engine's, and any script in the place may change them: under Immediate signals, still Roblox's default outside Server Authority (platform/roblox.md), a property set, a Roblox method, a new Instance, an attribute set or a print runs every script's handlers before it returns. So a child or tag field is shared only between two reads with none of those, nor a wait, between them (`effects.rs` `engine`): Cove's `Prize` once a turn, not twice, but its `Lid` set still ends the `Prize` read before it. Reading a child, an attribute or a tag fires nothing, so those reads no longer count as Roblox calls, and a struct's field is shared across them too (Orchard's `grower.basket`). A child that stops when gone is read first in its line, so the stop names the same line.
  undo:    easy: share.rs `Key::Child`, `Key::Attr`; effects.rs `engine`

2026-12-14  `time()` and `require(module)` are called; `tick()` is an error
  before:  if workspace.DistributedGameTime - arrowData.timestamp >= ARROW_DATA_MAX_LIFETIME {   -- Vesteria's port, 14 lines
           -- require: the stand-in handed over the ids a weapon's module gives
  after:   if time() - arrowData.timestamp >= ARROW_DATA_MAX_LIFETIME {
           let weaponAnimationData = require(weaponAnimationModule) as? [string: any] ?? continue
           -- Luau: time() - arrowData.timestamp; require(weaponAnimationModule)
  why:     pains 24 and 61. Vesteria's original calls `tick()`, `time()` and `require`, and none of Roblox's global functions could be called. `time()` is "the time in seconds since the current game instance started running", typed `() -> number` (creator-docs `f1ece7cb`, 2026-12-12). `tick()` is an error that names what to use instead: the docs say it "isn't officially deprecated" but "can be off by up to one second and returns inconsistent results across time zones and operating systems". `require` takes a `ModuleScript`, checked, and gives `any`, since a module gives whatever it gives; `as?` reads it. A Luau module named by its path is still `use "@game/…"`, which checks its functions, so `require("…")` points there. `tonumber` is `int.parse`, from the gaps the ports found.
  undo:    easy: check.rs `global_call`

2026-12-14  A data type's method takes every form Roblox gives it
  before:  if crit > 0 and crit >= critChanceRandom.NextNumber(0, 1) {      -- `NextNumber()` was refused: "takes 2 values"
  after:   if crit > 0 and crit >= critChanceRandom.NextNumber() {
           -- Luau: critChanceRandom:NextNumber()
  why:     Roblox's API lists `Random:NextNumber()` and `Random:NextNumber(min, max)` as two forms, and Rivet kept the last. A data type's method now keeps each form in order and takes the one the written values fit, as constructors and Instance methods already did. The editor shows every form.
  undo:    easy: roblox.rs `DataType.methods`

2026-12-14  `?.` skips the rest of its chain
  before:  let noPerks: [string: bool] = [:]
           for (perkName, active) in attackerData?.stats?.activePerks ?? noPerks {     -- `?.stats.activePerks` was refused
  after:   for (perkName, active) in attackerData?.stats.activePerks ?? [:] {
           -- Luau: (if attackerData ~= nil then attackerData.stats.activePerks else nil) or {}
  why:     pains 1 and 19. `a?.b.c` gives `nil` when `a` is `nil` and reads `b.c` otherwise, as in Swift, C# and TypeScript: the `.` after a `?.` reads a value that is there, so it needs no `?` of its own, and one written where the value can't be `nil` is an error saying to write `.`. A `?.` on a `b` that may itself be `nil` is still needed, so nothing is hidden. With the left side typed, `?? [:]` needs no named empty map.
  undo:    easy: check.rs `opt_below`, `opt_chain`

2026-12-14  `x?.Character as? Model` is the character as it is
  before:  let cy = Players.FindFirstChild("Cy") as? Player ?? return false     -- Vesteria's port: `cy?.Character as? Model` checked Roblox's rig
           hitbox.Parent != cy.Character as? Model
  after:   let cy = Players.FindFirstChild("Cy") as? Player
           hitbox.Parent != cy?.Character as? Model
  why:     `player.Character as? Model` reads the character as it is, for games whose characters have no `Humanoid`; through a `?.` it went to Roblox's rig first, and was always `nil` in Vesteria. The `as?` now looks at the `Character` it is written on, however it is reached.
  undo:    easy: check.rs `as_is`

2026-12-14  `error` gives no value, so `x ?? error("…")` is `x`
  before:  pub let network = (ReplicatedStorage.FindFirstChild("network") as? Network)!     -- `?? error(…)`: "`??` gives Network or ()"
  after:   pub let network = ReplicatedStorage.FindFirstChild("network") as? Network ?? error("ReplicatedStorage has no network folder")
           -- Luau: local network = ... or error("ReplicatedStorage has no network folder")
  why:     pains 1 and 8. `!` names the expression; a game often knows better what is missing. `error` never gives a value, so it is typed as no value at all, as `return` and `break` are after `??`, and fits wherever a value goes, as Rust's `panic!` and Swift's `fatalError` do. The Luau is Luau's own `x or error(...)`.
  undo:    easy: check.rs `builtin`; luau.rs `stops`

2026-12-14  Two Instances of different classes meet at the nearest class both are
  before:  let holder = manifest.Parent as? Model             -- Vesteria's port: `?? manifest` was refused (Model or BasePart)
           "guid-{holder?.Name ?? manifest.Name}"
  after:   let holder = manifest.Parent as? Model ?? manifest
           "guid-{holder.Name}"
  why:     a `??`, an `if` or a list whose values are a `Model` and a `BasePart` is a `PVInstance`, the nearest class in Roblox's API both are, as the original's `holder` is either. The class is the nearest, so what the code can read stays the most it can be. Classes that share only `Instance` meet there.
  undo:    easy: types.rs `join`

2026-12-14  `Lifetime`: what code ends, as an Instance's destroy ends `until`
  before:  var scope = Folder(Name: "Activation")      -- WTH's port: a Folder never parented, made to be destroyed
           implement(scope, instance, when_activated)  -- `on prompt.Triggered until scope |player| { ... }`, and the rest

           on instance.GetAttributeChangedSignal("Activatable") until instance {
               scope.Destroy()
               scope = Folder(Name: "Activation")
               implement(scope, instance, when_activated)
           }

           on instance.Destroying {
               scope.Destroy()
           }
  after:   var activation = Lifetime(within: instance)
           implement(activation, instance, when_activated)

           on instance.GetAttributeChangedSignal("Activatable") until instance {
               activation.end()
               activation = Lifetime(within: instance)
               implement(activation, instance, when_activated)
           }
           -- Luau: local activation = rivet_life(instance)
           --       rivet_tie(prompt.Triggered:Connect(...), life); rivet_life_end(activation)
  why:     pains 18 and 45. `until owner` ended a handler only with an Instance, so a round or a turn that ends in code made a Folder to destroy, and the destroy reaches handlers at the end of the moment, not when the code says. `Lifetime()` is a bag of handlers, timers and threads, as Maid, Janitor, Trove and Fusion's scopes are (research/cleanup-and-waits.md); `within:` ties it to an Instance or another lifetime, as Trove's `extend()` and `AttachToInstance` and Janitor's `LinkToInstance` do. It ends last tied first, as Fusion's scopes ("since objects are added in order of construction") and Rivet's own `defer` do; Trove says its order is "not guaranteed", Maid ends connections first, and Janitor ends in `next()` order. So WTH's port, whose original is @rbxts/trove 1.3.0, which ends in the order added, prints two lines in another order (its README). A thread is cancelled, running its `defer`s; something tied after the end ends at once, so a `spawn` never starts; ending twice does nothing. An Instance's lifetime holds one `Destroying` connection of its own, let go when it ends, so a lifetime made again and again leaves nothing behind.
  undo:    medium: check.rs `new_life`, `life_field`, `life_method`; runtime.rs LIFE; WTH's port back to Folders

2026-12-15  Game 19 is Fireflies: catch fireflies in a meadow at night, with any device in hand
  before:  -- pain 41, the top open pain from the 27 found on 14 December (plan.md): every game wrote its
           -- controls by hand for the keyboard, and some for touch; none for the gamepad
           on UserInputService.InputBegan |input, typing| {     -- examples/cinder/screen.rivet
               if not typing and input.KeyCode == .E and holding() {
                   pass()
               }
           }
  after:   examples/fireflies: about 620 lines in seven files; three controls, each on a keyboard or
           mouse, a gamepad and a touch button, written once; hints in each device's own pictures; a
           screen that grows on a TV and shrinks on a phone
  why:     Track 1 picks the highest-ranked open pain. Catching fireflies needs two buttons and a menu, few enough that the game is about the controls working everywhere, and every swing is checked by the server, so input reaches it as a game's would. Tests press every control as each device does, off Roblox; played on real Roblox through Roblox's own input actions (tests/roblox/run.py fireflies, 30 checks). Pain 42 in part: walking, jumping and the camera stay Roblox's own scripts.
  undo:    easy: examples/fireflies

2026-12-15  `input struct`: a player's controls, once for every device, made into Roblox's input actions
  before:  -- on the client: a key, a button and a touch button, each by hand, then a remote
           on UserInputService.InputBegan |input, typing| {
               if not typing and (input.KeyCode == .Q or input.KeyCode == .ButtonY) {
                   next_jar_remote()
               }
           }
           let jar = TextButton(Text: "Jar", Visible: UserInputService.TouchEnabled)
           on jar.Activated {
               next_jar_remote()
           }
           -- on the server
           remote fn next_jar_remote(player: Player) {
               ...
           }
  after:   pub input struct Net {
               @keys(.MouseLeftButton, .ButtonR2, touch: "Swing")
               swing: bool

               @keys(.Q, .ButtonY, touch: "Jar")
               jar: bool
           }

           on Net.jar.Pressed |player| {
               ...
           }

           -- a client: InputActionLabel(InputAction: Net.jar); Net.jar.GetState()
           -- a test:   press(ana, .ButtonY); press(ana, "Jar"); hold, release, tilt
           -- Luau, client: rivet_input("Net", { { "jar", "Bool", { { KeyCode = Enum.KeyCode.Q }, ... }, "Jar" } }, remote)
           -- Luau, server: rivet_heard(remote_input_Net, {"swing", "jar"}, {"Bool", "Bool"})
  why:     pain 41. Read first: the 19 input projects in the collection (research/pains/new/projects.tsv) beside Roblox's Input Action System (create.roblox.com, read 2026-12-14; out of beta 2026-06-11). The libraries that bind by device key their bindings by device (Velover/input-actions, hephaistic/iasy, OmrezKeyBind: keyboard, gamepad, touch for each action), and the newest wrap Roblox's input actions rather than UserInputService (iasy, input-actions, InputContextHandler). So Rivet does the same with no new vocabulary: a struct's fields are InputActions, their types the action's Type (`bool` Bool, `number` Direction1D, `Vector2` Direction2D), `@keys` their InputBindings, and `Net`, `Net.swing`, `.Pressed`, `GetState()` are Roblox's own, so InputActionLabel, `Enabled` and Roblox's docs work as they are. Rivet adds three things none of them has together: a compile error for an action a device can't do, the server hearing it as each player's (it can't see input, so each client sends each change, checked: a bool, a number in -1 to 1, at most 60 a second, directions at most 20 a second, newest last), and tests that press it, since a test runs no client. Touch buttons are Rivet's, a column above Roblox's jump button, because Roblox's input actions make none of their own (a binding takes a button the game makes, `UIButton`), and pankiikust/input_src writes its own for the same reason. A `client input struct` stays on the client, for screens. Left out: VR's own bindings, ViewportPosition and CFrame actions, Direction3D, and players rebinding keys (Roblox's bindings can be changed at run time; no game here needs it).
  undo:    medium: check.rs `action`, `keys`, `input_field`, `play_input`; luau.rs `inputs`; runtime.rs INPUT_HEARD, INPUT_CLIENT; examples/fireflies back to InputBegan

2026-12-15  A screen follows a Roblox service's properties
  before:  client var display = GuiService.ViewportDisplaySize
           client {
               GuiService.GetPropertyChangedSignal("ViewportDisplaySize").Connect(|| {
                   display = GuiService.ViewportDisplaySize
               })
           }
           UIScale(Scale: if display == .Large { 1.6 } else { 1 })
  after:   UIScale(Scale: if GuiService.ViewportDisplaySize == .Large { 1.6 } else { 1 })
           -- Luau: game:GetService("GuiService"):GetPropertyChangedSignal("ViewportDisplaySize"):Connect(...)
  why:     pain 41: what device a player holds (`UserInputService.PreferredInput`) and how big their screen is (`GuiService.ViewportDisplaySize`) change while they play, and a screen must change with them. A property follows what it reads (Screens); now that covers a service's properties, which Roblox says it changes through `GetPropertyChangedSignal`, and an input action's state, through `StateChanged`. A property that holds an Instance, such as `Players.LocalPlayer`, is left out: it never changes for a script, and following it put a signal into every screen that names it.
  undo:    easy: follow.rs `read_key`, `changes`; luau.rs Prop and Input watches

2026-12-15  A following property's function sets the property itself, and a set with one function calls it at once
  before:  TextLabel(Text: "Coins: {coins}", Parent: holder)
           -- Luau: local function _8()
           --           return `Coins: {coins}`
           --       end
           --
           --       rivet_follow(_7, "Text", _8, rivet_shows[2])
           --
           --       -- a change: rivet_show walks the set; its function sets (instance :: any)[property] = value()
  after:   -- the same Rivet
           -- Luau: local function _10()
           --           _9.Text = `Coins: {coins}`
           --       end
           --
           --       rivet_follow(_9, _10, rivet_shows[2])
           --
           --       -- a change: rivet_show(set) calls set.one, the set's only function, which sets Text
  why:     step 12, the screens' label job (bench/targets/screens): by hand a change is `coins_text.Text = ...`; Rivet's was a call of `rivet_show`, a walk of the set, a closure, the value's function and a property set by name through `any`. Now the function Rivet writes sets the property by its own name (`setter`), as by hand; a set keeps its function apart when it holds one (`one`), and `rivet_show` is two lines that call it or walk the rest (`rivet_show_each`), small enough that Luau writes it in place at -O2. A change that tells several sets calls `rivet_show_sets`, which runs a function in two of them once. A set is compacted once half of it has left, not after 16. Off Roblox a label change is 1.062 times by hand interpreted and 1.112 native (was 1.180 and 1.309); on Roblox 1.007, faster in 4 of 9 tasks (was 1.057). It can be no less: by hand sets the same Text, and Rivet must also call what follows `coins`. Rivet code doesn't change.
  undo:    easy: luau.rs `setter`, `show`; runtime.rs `FOLLOW`

2026-12-15  A kept row is made by one function, names what it puts in its owner, and sets a changed field through its own setters
  before:  for item in items {
               Frame() {
                   TextLabel(Text: item.name)
                   TextLabel(Text: "{item.price} coins")
               }
           }
           -- Luau: for _, item in items do
           --           rivet_row(item, function()
           --               ...
           --               rivet_field(_5, "Text", _6, item, "price")
           --               ...
           --               frame_.Parent = frame
           --           end)
           --       end
           --
           --       -- each row: a new closure, a pcall, three tables, a deep copy, the shop's children read after it
           --       -- set_price: rivet_show_item(items[i], "price", rivet_shows[1])
  after:   -- the same Rivet
           -- Luau: local function _3(item: {any}, _4)
           --           ...
           --           local function _8(item: {any})
           --               _7.Text = `{item.price} coins`
           --           end
           --
           --           _8(item)
           --           rivet_field(_4, _8, "price")
           --           ...
           --           frame_.Parent = frame
           --           rivet_made(_4, frame_)
           --       end
           --
           --       for _, item: {any} in items do
           --           rivet_row(item, _3)
           --       end
           --
           --       rivet_rows(frame, _2, true, "flat", { id = true, name = true, price = true }, rivet_shows[1])
           --
           --       -- set_price: rivet_show(rivet_shows[1], items[i], "price")
  why:     step 12, the screens' shop and price jobs (bench/targets/screens). A row is now made by one function written before the `for` (`row_maker`), given the item and the row's own table, which holds the stops of what follows inside the row, what it put in the owner and its setters by field; no closure, `pcall` or table is made per row but that one. The owner's children were read after every row to learn what it made, which grows with the square of the list; now, when the row's own lines are all that can put anything in the owner, each such line names its Instance (`rivet_made`). That holds when the owner is named in the row only as a `Parent` its lines set as they run, every other `Parent` the row or a function it calls sets is an Instance made there or nil, and it calls no function value (`rows_listed`); every row in the games and cases does. Any other row has the owner's children read as before. An item whose fields hold no tables is copied with one `table.clone` (`"flat"`), else table by table. A property that reads an item's field only is the row's own setter, recorded by field; a change to one item's field (`rivet_show` with the item and the field) calls that row's setters and copies the field. A row that leaves with `break` or `continue` is no keyed row now: its block is made again whole (that `continue` was written inside the row's function, which Luau refuses). Off Roblox a shop is 1.087 times by hand interpreted, 1.064 native (was 1.254, 1.240), a price 1.366 and 1.533 (was 1.737, 1.923); on Roblox a shop 1.03 to 1.13 (was 1.165), a price 1.12 (was 1.184). Neither can be ahead: by hand makes the same Instances and sets the same Text, and keeps nothing else. The rows print what they did before on add, remove, reorder, duplicates, a deep field and a range scrolled (checked against main off Roblox), and `tests/roblox/run.py` screens, workshop, gavel, keep, garden, lanterns and beacons pass on real Roblox. Rivet code doesn't change.
  undo:    medium: luau.rs `row_maker`, `rows_listed`, `own_parents`, `parents_made_here`, `flat_row_item`, the `Parent` assignment's `rivet_made`; runtime.rs `ROWS`; follow.rs's `jump_out` check for keyed rows

2026-12-15  The screens' three jobs are a job of bench/targets, timed by one harness for every form
  before:  research/bench/screens.luau timed by hand and Rivet beside the libraries; bench/targets/README.md's screens row quoted PR 33
  after:   bench/targets/screens/main.rivet       -- research/bench/screens.rivet
           bench/targets/screens/target.luau      -- by hand, keeping the game's items and coins as Rivet's version does
           bench/targets/screens/harness.luau     -- --!form shop, coins_label, set_coins, set_price
           bench/targets/screens/stand-in.luau    -- --!use research/bench/stand-in.luau
           python3 bench/targets/run.py screens --roblox 9
  why:     so the screens are timed as the other targets are: nine runs off Roblox in turns, and on Roblox Rivet and the target seven times each in one task, reported run by run. A job's `harness.luau` times every form alike, each form a module that hands it the functions its `--!form` line names; a stand-in that is the one line `--!use path` is that file. The shop is timed last, since the research stand-in never frees a destroyed Instance and the heap it leaves slowed what came after.
  undo:    easy: delete bench/targets/screens; run.py `with_harness`, `stand_in_text`

2026-12-15  Rivet counts Luau's limits on the Luau it writes, and writes around them
  before:  fn big(n: int) -> int {
               let v0 = n + 0
               ...
               let v249 = n + 249

               v0 + v1 + ... + v249
           }
           -- Studio: "Out of local registers when trying to allocate v200: exceeded limit 200"
  after:   local function big(n: number)
               local rivet_big = {}
               local v0: number = n + 0
               ...
               rivet_big.v249 = n + 249
               local _1 = v0 + v1 + ... + v31
               _1 = _1 + v32 + ... + v63
               ...
               return _1 + ... + rivet_big.v249
           end
  why:     pain 9. Research (research/limits-and-native.md) found five shapes Roblox refuses and only Alloy, of six tools, catching them before the game runs. Rivet never names a register, so it can do better than catch them: compiler/src/luau/limits.rs reads the Luau it wrote and counts as Luau 0.750's compiler counts at `--!optimize 2` (a local stops counting after its last use, a local holding a constant never counts), held to luau-compile at each limit by tests/limits.rs. Where a function passes 190 locals, 245 registers or 190 upvalues, the `let`s read least move into one table of that function's, `rivet_<function>`, and it writes again; a `let` made new each time round a loop that a closure keeps stays, since a table would share it. A sum, product or joined string of more than 32 terms, and a string with more than 32 values, is built in a local 32 at a time, in the order written. A `match` of more than 200 arms goes on in another chain after the first, which runs when none of the first's arms fit, since Luau reads each `elseif` a level deeper and stops at 1,000. Code that stays under the limits is written as before: no case's Luau changed. All five shapes compile and print the same on Roblox 0.751 as off it (tests/cases/limits-*.rivet).
  undo:    medium: luau.rs Spill::grow, long_chain, interp_in_pieces, match_stmt runs; luau/limits.rs

2026-12-15  What can't be written around is a compile error at its Rivet line
  before:  fn sum(
               a0: int,
               ...
               a259: int,
           ) -> int {
               a0 + a259
           }
           -- Studio: "Out of local registers when trying to allocate a200: exceeded limit 200", at the Luau line
  after:   limits-call.rivet:1:1: error: more than 200 values are alive here at once, and a Luau function keeps 200
             1 | fn sum(
               | ^^^^^^^
              help: Rivet moves `let`s past that into a table, but not parameters, loop names or a `match`'s names: take fewer, or split the function
  why:     pain 9: the error comes from `rivet build`, not from Studio when the place runs. Parameters, loop names and a match's names can't move into a table without changing what the code means, and a call with more than 255 values has nowhere else to put them. The Luau is counted against Luau's own limits after writing around them, and each place still past one names its Rivet line through the line map. The editor shows only what the checker finds, so these show on build.
  undo:    easy: luau.rs past_limits, lib.rs past_limits

2026-12-15  The compiler runs with 256 MB of stack
  before:  $ rivet build big        -- a sum of 5,000 terms
           thread 'main' has overflowed its stack
  after:   $ rivet build big
           built big/build
  why:     Rivet reads, checks and writes an expression by recursion, so a sum of 5,000 terms is 5,000 calls deep: past the 8 MB of a main thread on Linux, and Windows gives 1 MB. `rivet::deep` runs the command, and each compile and test plan the library makes, on a thread with 256 MB; the memory is only reserved, not used, until code nests that deep.
  undo:    easy: lib.rs deep

2026-12-15  Game 20 is Timber: fell trees, carry the logs to the mill, and walk heavily under them
  before:  -- pain 48, the top open pain after 41 (plan.md's ranking): no game played an animation,
           -- and the one sound in all nineteen was made by hand, its id a string
           Sound(Name: "Beep", SoundId: "rbxasset://sounds/electronicpingshort.wav", Volume: 0.35)   -- examples/cove
  after:   examples/timber: about 800 lines in seven files; a chop, a hold and a heavy walk, run and idle,
           seven sounds from Roblox's library, all named once in assets.rivet and played by name
  why:     Track 1 picks the highest-ranked open pain. A woodcutter swings (an animation and two sounds from two places, the body and the tree), carries (a looped animation that must stop, and Roblox's own walk, run and idle swapped for heavy ones, then given back), and sells (a sound at the mill, a ding on the client), so every way a game loads, layers and stops animations and sounds happens in two minutes of play. Pain 42's open part, changing a character's walk without forking Roblox's Animate script, comes with it. Tests play it off Roblox; played on real Roblox with a real R15 character as Roblox makes one (tests/roblox/run.py timber). The sounds are ProSoundEffects' and Roblox's, which Roblox licenses for every game; each was checked loading on a real server first.
  undo:    easy: examples/timber

2026-12-15  `asset struct`: a game's animations and sounds, each named once by its id, loaded where it plays
  before:  local animation = Instance.new("Animation")
           animation.AnimationId = "rbxassetid://522635514"
           local animator = body.Humanoid:FindFirstChildOfClass("Animator")
           local track = animator:LoadAnimation(animation)   -- again on every swing, unless cached by hand
           track.Priority = Enum.AnimationPriority.Action
           track:Play()
           local thunk = Instance.new("Sound")
           thunk.SoundId = "rbxassetid://9120811299"
           thunk.Volume = 0.9
           thunk.RollOffMaxDistance = 90
           thunk.Parent = tree                               -- and destroyed with it, or left behind
           thunk:Play()
  after:   pub asset struct Axe {
               @id(522635514, priority: .Action)
               chop: Animation
           }

           pub asset struct Wood {
               @id(9120811299, volume: 0.9, range: 90)
               thunk: Sound
           }

           Axe.of(body).chop.Play()
           Wood.of(tree).thunk.Play()
           -- Luau: rivet_asset(asset_Axe.chop, body):Play(); rivet_asset(asset_Wood.thunk, tree):Play()
  why:     pains 48 and 49. Read first, beside each other: wrello/Animations, athar-adv/SimpleAnimate, EgoMoose/character-animate, Quenty's Nevermore (AnimationUtils, AnimationSlotPlayer, SoundUtils, LoopedSoundPlayer), cmumme/rbxts-gameutil, Whiteoak-Studios/Echo, crunchyroll/reel and NotBlackrus/PlayerAnimator, with SoundtrackController counted (no license). The ones games use keep the same three things: ids declared once by name (wrello's `Animations` per rig type, rbxts-gameutil), a track loaded once per rig and found again (Nevermore's getOrCreateAnimationTrack, wrello's cache), and an Animator found or made (Nevermore's getOrCreateAnimator, rbxts-gameutil's GetAnimator). The bugs games report are the same few: an animator missing on a fresh character, a track loaded again on every play, sounds left playing in a body that died, sounds that never replay. So an asset struct is the declaration, `X.of(x).f` the load, cached per Instance and let go when it is destroyed, and a sound lives inside what it plays from, so it goes with it. Ids are numbers, so `"rbxassetid://..."` written by hand is an error that shows the number; a typo in a name is an error at compile time, not a silent nil. Options are Roblox's own properties, checked against Roblox's ranges (Volume 0–10, PlaybackSpeed 0.01–20): an animation takes no `speed:`, since `Play()` sets the track's speed back to 1 (checked on Roblox). Two ways weren't needed: Echo's declarative sounds are client-only and React-shaped, and Rivet's screens already follow their values. Left out: images and meshes (pain 49's rest), preloading (ContentProvider), and checking at compile time that an id exists, which needs Roblox's asset API.
  undo:    medium: check.rs `asset_item`, `asset_of`, `asset_call`; luau.rs `assets`; runtime.rs ASSETS; typed.rs AssetDef

2026-12-15  `Heavy.animate(body) until log`: a character's walk, run and idle, given and taken back
  before:  -- by hand, as Roblox's docs show: edit the Animate script's values, and remember the old ones
           local animate = body:FindFirstChild("Animate")
           local old = animate.walk.WalkAnim.AnimationId
           animate.walk.WalkAnim.AnimationId = "rbxassetid://616168032"
           log.Destroying:Connect(function()
               animate.walk.WalkAnim.AnimationId = old           -- unless something else changed it since
           end)
  after:   pub asset struct Heavy {
               @id(616168032)
               walk: Animation

               @id(616163682)
               run: Animation

               @id(616158929)
               idle: Animation
           }

           Heavy.animate(body) until log
           -- Luau: rivet_until(rivet_animate(asset_Heavy, body), log)
  why:     pains 48 and 42. A heavier walk is the most common change to Roblox's character scripts, and every library that does it either forks Animate (SimpleAnimate, character-animate) or edits its values and forces a state change so Animate notices (wrello's `ApplyCustomRBXAnimationIds`, with `ChangeState(Landed)`). Roblox's own Animate already listens for its values' children coming and going (`config.ChildAdded`, `ChildRemoved`), and switches when the Animation it would play is another instance (`anim ~= currentAnimInstance`), at the next move (Roblox's R15 Animate as NotBlackrus/PlayerAnimator copies it, read 2026-12-15); a changed `AnimationId` on the same instance waits for a state change, which is why wrello's needs `ChangeState`, so Rivet swaps the Animation children and nothing else: no fork, no state hack, Roblox's fixes still arrive. The character's own are kept the first time and put back; several sets stack, newest first, so a tired walk given while carrying and taken off later leaves the heavy one. `until` after a call is new: `until log` was already how a handler ends with an Instance or a Lifetime, so the same words say when a set comes off. Server only, since Animate is in the character and every client sees it.
  undo:    medium: tree.rs StmtKind::Lasts; parser `simple`; check.rs `Lasts`; runtime.rs MOVES

2026-12-15  Rivet warns of code that checks but is likely a slip; `rivet check` fails on a warning, for CI
  before:  -- examples/beacons/weapons.rivet
           use rules.{Side, Weapon, Ability, DASH, MEND, MEND_REACH, SHIELD_SECONDS, TURRET_HEALTH, TURRET_REACH, TURRET_SECONDS, TURRET_WAIT, gun, lob, pellet, cooldown, other, ability_name}

           fn shield(player: Player, root: BasePart, side: Side) {
               shields[player] = os.clock() + SHIELD_SECONDS
               ...
           }

           $ rivet build examples/beacons
           built examples/beacons/build
  after:   $ rivet check examples/beacons
           weapons.rivet:1:168: warning: `ability_name` is brought in, and this file never uses it
              help: take `ability_name` out of the `use`
           weapons.rivet:164:43: warning: `side` is never read
              help: take it out of `shield` and its calls, or call it `_side` if `shield` must take it
           ...
           6 warnings

           -- fixed, as every game now is
           use rules.{Side, Weapon, Ability, DASH, MEND, MEND_REACH, SHIELD_SECONDS, TURRET_HEALTH, TURRET_REACH, TURRET_SECONDS, TURRET_WAIT, gun, lob, pellet, cooldown, other}

           fn shield(player: Player, root: BasePart) {
  why:     pains 30 and 35: the linter was the kit's last piece Rivet didn't have (Selene, or luau-lsp's), and CI had no check short of a build. The lints are the checker's own warnings, not a tool of their own: they read the typed program and the checker's record of every name's uses (`Names`), which no outside linter has, so `uses` across files, a `var` a screen follows and a remote's own player are known, not guessed. They run on a program that checks, before any optimization level, so every level gives the same (hard limit 1). A warning never stops a build, a test, `dev` or the editor, where it shows faded on code that does nothing; `rivet check` lists them and exits 1 on any. Nothing turns one off: Selene and larvae have per-line comments for that, and Rivet keeps one way instead, a name starting with `_`, and a handler may leave out its values. 15 lints, picked from the 8 linters read (research/lints.md: Luau's, Selene, larvae, instar, lute, coconut-crew's, Alloy's and biome-plugin-roblox-ts) by what Rivet doesn't already make an error: of their slips, a misspelt global, a wrong type, a wrong count of values, a dropped Result and a field given twice already don't compile. Shadowing, a test with no `expect`, `x == true` and a two-number `UDim2.new` were tried on every game and port and left out: Rivet's `if let coins = coins` shadows on purpose, every test has an `expect`, `x == true` is how a `bool?` is read, and every real `UDim2.new` has four numbers. Run on the games, they found 19 slips in 10 of 20: dead `use`s, `shots_flying`, `title_of`, `motes_lying` and `fly_count` never called, `shield`'s `side` and `lift`'s `player`, an unread `NIGHT`, two `if let`s whose name nobody read, and handlers' unread `dt`, `player` and `collector`; all fixed, and `cargo test` holds every game to no warnings. Vesteria's port keeps its original's 19 (ports/vesteria-damage/warnings.out).
  undo:    easy: lints.rs; lib.rs `checked`; Diagnostic.lint

2026-12-15  A key written twice in one map is an error
  before:  let prices = ["sword": 10, "shield": 8, "sword": 12]
           -- compiled; "sword" is 12, and nothing says the 10 is lost
  after:   map-key-errors.rivet:1:41: error: `"sword"` is a key twice in this map
              help: a map keeps one value for each key: take one of them out
  why:     a struct's field given twice was already an error, and every Luau linter read flags a table key given twice (Luau's TableLiteral, Selene's and larvae's duplicate_keys). A map written out with one key twice always loses a value, so it is an error, not a warning: written numbers, strings, bools and enum cases.
  undo:    easy: check.rs `map`
2026-12-15  rivet.exe, Luau and the VS Code extension are built on every merge, and `rivet setup` installs them
  before:  rivet/tools/rivet.exe and rivet-vscode-win32-x64.vsix built by hand by a thread, once (PR 40, PR 54)
           -- install the .vsix by hand, keep rivet.exe somewhere, get luau.exe yourself for tests,
           -- copy examples/hello to start a game
  after:   .github/workflows/windows.yml
           -- on Windows, from every merge to main: rivet.exe, luau.exe, the extension 0.1.<run>,
           -- one by one and in rivet-windows.zip, on https://github.com/abidbmt/rivet-lang/releases/tag/latest

           rivet setup          -- rivet and luau into %LOCALAPPDATA%\Rivet\bin, on the PATH, the extension installed
           rivet new my-game    -- my-game/main.rivet, a pad and one test
           rivet dev my-game
  why:     the owner tries `rivet dev` and the editor on Windows, and a build made by hand goes stale with the next merge. The job builds on Windows itself, so rivet.exe is checked where it runs: it builds a place, leaves examples/beacons as `rivet fmt` found it, makes a new game and runs its test with the Luau it ships, and `rivet setup` from the zip must put both on the user's Path. Luau is Luau's own Windows release at tools/luau-version, found beside rivet when $RIVET_LUAU isn't set, so `rivet dev` runs tests with nothing else installed. A pull request builds all of it and keeps it with the run; only main publishes. The extension's version rises with each run, so VS Code takes the newer one over the old. Studio's Script Sync is still turned on in Studio, once per place: Roblox has no command for it.
  undo:    easy: delete .github/workflows/windows.yml, compiler/src/setup.rs and the release

2026-12-15  `player struct`: what a player has while they are here, made as they join and gone as they leave
  before:  -- examples/beacons/weapons.rivet; 21 maps keyed by Player in the twenty games, with 22 PlayerRemoving handlers
           let ready: [Player: Ready] = [:]

           on Players.PlayerRemoving |player| {
               ready.remove(player)
           }

           fn ready_of(player: Player) -> Ready {
               if let r = ready[player] {
                   return r
               }

               let r = Ready()
               ready[player] = r
               r
           }

           ready.clear()   -- a new match
  after:   pub player struct Soldier {
               side: Side? = nil
               fire: number = 0
           }

           let soldier = Soldier.of(player) ?? return
           Soldier.reset()   -- a new match
  why:     plan step 13. What every game wrote again around players was a map from Player to a struct, a get-or-make function, a PlayerRemoving handler to forget it, and a `clear()` per round. A saved struct already had `X.of(player)` and `on X.loaded`, so the same words make it a player's without a save: `X.of`, `on X.added`, and `X.reset()` for a new round. It is the server's alone and can't be sent, made or copied, so the compiler knows every `X` lives exactly as long as its player. Its Luau is the map and the handlers a careful hand writes (runtime.rs PER_PLAYER). After: 3 maps keyed by Player and 9 PlayerRemoving handlers are left, each doing more than forgetting (a plot to destroy, a line's parts, an arena's own players).
  undo:    medium: check.rs `per_player`; typed.rs PlayerOf, PlayerAdded, PlayerReset; luau.rs `per_player`; runtime.rs PER_PLAYER

2026-12-15  `@leaderboard`: a saved or player field on Roblox's leaderboard
  before:  -- examples/beacons/fighter.rivet; the games built `leaderstats` by hand 21 times
           on Fighter.loaded |player, fighter| {
               Folder(Name: "leaderstats", Parent: player) {
                   IntValue(Name: "Wins", Value: fighter.wins)
                   IntValue(Name: "Kills", Value: fighter.kills)
               }
           }
  after:   pub saved struct Fighter {
               @leaderboard
               wins: int = 0

               @leaderboard
               kills: int = 0
           }
  why:     plan step 13. A leaderboard column is a field shown, so the compiler writes the folder once, on `loaded` or `added`, with a value that follows the field as screens follow it (follow.rs now follows saved and player fields on the server too). The name comes from the field, `best_wave` as "Best wave", or `@leaderboard("Fish")`. A method of `self` alone is a column worked out from fields (game 17's collection worth). Only int, number, string and bool fit Roblox's value objects, so anything else is an error that names them.
  undo:    easy: board.rs; check.rs `leaderboard_attr`

2026-12-15  `list.sort(|a, b| a before b)`: a list put in order, stable
  before:  -- examples/gavel/auction.rivet; workshop and keep wrote the same
           for i in 2..rows.len() {
               var j = i

               while j > 1 and rows[j - 1].worth < rows[j].worth {
                   let held = rows[j]
                   rows[j] = rows[j - 1]
                   rows[j - 1] = held
                   j -= 1
               }
           }
  after:   rows.sort(|a, b| a.worth > b.worth)
  why:     three games sorted a board by hand, each an insertion sort. Luau's `table.sort` is a quicksort that falls back to a heapsort, so ties don't keep their order, and an order that says yes both ways stops with "invalid order function for sorting" (VM/src/ltablib.cpp, Luau 0.750): a board of ties would jump between sends. Rivet's sort keeps ties in their order: insertion runs of 16, then merges (runtime.rs SORT). A function that says yes both ways can't break it.
  undo:    easy: typed.rs Sort; runtime.rs SORT

2026-12-15  Rivet's own framework: `use rivet.note` and `use rivet.round`, written in Rivet, built into the compiler
  before:  -- 17 games: the same 13 lines, a note on the screen for 4 seconds
           pub client var note = ""
           client var notes = 0

           pub client remote fn tell(text: string) {
               note = text
               notes += 1
               let this_note = notes

               after(4) {
                   if notes == this_note {
                       note = ""
                   }
               }
           }
  after:   use rivet.note.{tell, note}
           use rivet.round.{count_down, wait_for_players}

           await wait_for_players(1)
           await count_down(20, |left| { round.seconds = left })
  why:     plan step 13. What every game wrote and that is plain Rivet goes in framework/, read as a game's own file is, and only what a game uses is in its Luau. What the compiler can check or make faster went into the language instead (player structs, `@leaderboard`, `synced var` for what games sent to every client and again to each joiner). Rounds and teams stay in the games: each game's stages differ (keep has waves and rests, beacons a lobby with sides, cinder a hot cinder passed on), and only beacons uses Roblox's teams, so a framework for them would be one game's code with a new name. A game's own file or folder named `rivet` is an error, so the name is the framework's alone.
  undo:    easy: framework/, framework.rs, project.rs's two `framework::add`s

2026-12-15  What was left of pain 24: a wait as the game starts is an error outside main.rivet, and a value used before its file runs is said once
  before:  -- alpha.rivet: every file after it starts a second later, and nothing says so
           print("init alpha")
           await task.wait(1)

           -- a circle of values: three errors for one cause
           bravo.rivet:1:12: error: `ALPHA` is set when alpha.rivet runs, which is after this file
           bravo.rivet:4:5: error: no name `ALPHA` here
           bravo.rivet:7:20: error: no name `ALPHA` here
  after:   slow.rivet:4:1: error: this waits as the game starts, and every file that runs after slow.rivet waits with it
             4 | await task.wait(1)
              help: wait inside `spawn { }`, which runs on its own, or in main.rivet, which runs last

           bravo.rivet:1:12: error: `ALPHA` is set when alpha.rivet runs, which is after this file
  why:     research/frameworks.md left four things for step 13. Quill, Chief and ServiceBag stop on a yield in init, Leaf throws and Loren warns; Rivet held every later file without a word. No game waits at a file's start, so it is an error with the way out, and main.rivet, which runs last, holds nobody. One file that fails still stops the files after it, as 20 of the 30 frameworks do: a file that runs after it may use what it never set, and the stop names the Rivet line. Nothing new runs after every file: main.rivet's own lines are that place, and a file already runs after what it uses.
  undo:    easy: check.rs `top_level_waits` and the `use_near` line in `use_names`

2026-12-15  Step 13 done: the twenty games rewritten on the framework, every one shorter, their tests the same
  before:  15,944 lines of Rivet in the twenty games
  after:   15,415 lines: coin-field 85 → 71, wave-defense 436 → 426, arena 491 → 471, lobby 311 → 290, garden 346 → 334,
           workshop 543 → 516, keep 1,006 → 913, beacons 2,761 → 2,634, lanterns 719 → 704, harbor 963 → 951,
           quarry 756 → 741, starfall 695 → 679, hedge 640 → 626, orchard 847 → 834, regatta 938 → 922, cove 928 → 910,
           gavel 1,057 → 1,035, cinder 994 → 962, fireflies 625 → 605, timber 803 → 791
  why:     plan step 13's bar. Lobby, workshop, keep and beacons moved their hand-sent round and board to `synced var`s: their 0.25 s loops that compared a view by hand, and the `PlayerAdded` that sent it to each joiner, are gone. Every game's tests pass unchanged; the Roblox checks that named a remote now name its synced one (`show_board` is `synced_board`). Games 13 to 20's Rivet tests that play players pass off Roblox and on Roblox.
  undo:    hard: each game's own diff

2026-12-15  docs/style.md: for each job a game does, the one form to write, and the Luau habit it replaces
  before:  fn give(ability: Ability, handle: Color3) {          -- arena: Rivet written as Luau is
               let tool = Tool(Name: label(ability), CanBeDropped: false)
               Part(Name: "Handle", Color: handle, Parent: tool)
               tool.Parent = StarterPack
           }

           let mouse = player.GetMouse() ?? return

           on mouse.Button1Down { ... }
  after:   fn give(ability: Ability, handle: Color3) {
               Tool(Name: label(ability), CanBeDropped: false, Parent: StarterPack) {
                   Part(Name: "Handle", Color: handle)
               }
           }

           client input struct Casting {
               @keys(.MouseLeftButton, .ButtonR2, touch: "Cast")
               cast: bool
           }

           on Casting.cast.Pressed { ... }
  why:     the owner, 2026-12-15: the games, ports and code Claude writes aren't ideal Rivet. Each form Rivet added after a game was written (typed children, `until`, `Lifetime`, `defer`, `synced var`, `input struct`, `asset struct`, `player struct`) left the games before it in the older way, and nothing said which form is the one. The guide names one form per job, judged on the sheet's "one idea, one form", with the habit to leave beside it; its code compiles as one program in `cargo test` (compiler/tests/style.rs) and gives no warning. Two calls it makes: `Players.LocalPlayer!` on a client, since Roblox always sets it there and `?? return` reads as if it might not be; `os.clock()` for time spans, which tests' clock reads, and `os.time()` for the wall clock a save keeps.
  undo:    easy: docs/style.md

2026-12-15  `rivet dev` syncs with Studio through Rivet's own plugin, which connects by itself; Script Sync is gone
  before:  rivet dev my-game
           -- writes my-game/build/studio/server and build/studio/client
           -- then in Studio, in every place: sync ServerScriptService.Rivet with build/studio/server,
           -- and StarterPlayer.StarterPlayerScripts.Rivet with build/studio/client, by hand
           -- scripts and folders only: a package's text and models came only with a new `rivet place`
  after:   rivet setup         -- also puts Rivet.rbxm in Studio's plugins folder (rivet dev does too)
           rivet dev my-game   -- makes build/place.rbxl the first time
           -- syncing with Studio on 127.0.0.1:34890: open build/place.rbxl in Studio, and Rivet's plugin syncs it by itself

           -- in Studio's output, with nothing pressed:
           [Rivet] syncing my-game with rivet dev in C:\Users\me\my-game
           [Rivet] build 2: 1 script changed (0 ms)
  why:     pain 33, and the owner on 2026-12-15: Script Sync is "too limited and a hassle to setup and connect to". Every way in was weighed (research/sync.md): Studio's MCP server is a door for AI assistants into every place the owner can open, Open Cloud's Instances API changes the saved place, not the open one, scripts only, and a WebSocket needs "Allow HTTP Requests" in each place by two tools' account. A plugin on HTTP needs nothing per place, as Roblox's own MCP plugin and Argon show; of the 16 sync tools, only rojohub knows by itself which server is this place's, by its PlaceId, which needs a published place and `rojohub add --place` for each project; the rest need a press, a typed port or a picker. Rivet's knows from the place file itself, so `build/place.rbxl`, never published, syncs too: `rivet place` and `rivet dev` mark the Rivet folder with the game's name (`RivetGame`), and the plugin syncs a place only with the `rivet dev` of that game, on ports 34890 to 34894. A place holding another game, or none, gets one line and a Sync button. Each build is the model `rivet place` writes, read by Roblox's own `DeserializeInstancesAsync`, so packages' text and models arrive too; scripts keep their instances, so an open script stays open, and a build is one undo step. The build is the truth: a script changed in Studio is put back and named, in Studio and in `rivet dev`. `rivet dev` sends each build before its tests and looks at files ten times a second: a save reached a waiting plugin in 92 to 223 ms across Kits, Hello and Beacons, and on a real server the plugin's code put Beacons' 110 KB build in, all new, in 7 ms (`python3 tests/roblox/sync.py`, 28 checks). Not tried in Studio itself, which threads can't open. Left: a game's own models as files, which Rivet has no form for yet; Studio's changes back to files; Server Authority's settings, which no plugin can set (the plugin says when a place lacks them).
  undo:    medium: sync.rs and sync/plugin.luau; dev.rs `send`; project.rs `mark`, and `studio/` back in `build`

2026-12-15  The part after the first version: what every language ships, steps 15 to 21
  before:  plan.md ends at step 14; `rivet setup`, `rivet new` and `rivet update` were each built only after the owner asked
  after:   plan.md steps 15 to 21, from research/product: 33 product items and 16 language features, each ranked on what
           ten toolchains or eight languages ship, what Roblox code and our own games do by hand, and what DevForum asks for
  why:     the owner, 2026-12-15: "We need to address these items that are missing from our language the just like we did
           with the pain points". Ranked as the pains are, measured, never guessed. The owner's three asks come first in their
           steps whatever their rank. The steps are grouped by the files they touch, so threads run side by side. Our own
           code, before (examples/quarry/rules.rivet), one of 77 functions that take an enum and match on it:

               pub fn worth(ore: Ore) -> int {
                   match ore {
                       Stone => 1
                       Copper => 3
                       Iron => 7
                       Silver => 15
                       Gold => 32
                       Crystal => 80
                   }
               }

           and one of 19 find loops (examples/fireflies/round.rivet):

               fn row_of(player: Player) -> Row? {
                   for row in board {
                       if row.name == player.Name {
                           return row
                       }
                   }

                   nil
               }

           How each is written instead is step 20's choice, one entry each.
  undo:    easy: plan.md's section "The part after"

2026-12-15  Game 21 is Apiary: bees gather nectar, fill the hive together, and split each jar of honey
  before:  no game had parts that talk to each other but through calls written into each other
  after:   examples/apiary: about 660 lines in eleven files; a meadow of flowers, a hive, quests, a purse,
           each in its own file, which share nothing but the five events in events.rivet
  why:     Track 1 picks the highest-ranked open pain: 59, events between parts of a game (rank 28; 41, 42, 48 and 49 were answered by games 19 and 20). A bee's sip wilts a flower, counts for its quest and fills its pouch; its trip to the hive fills the hive, which makes honey, which pays every bee that brought to it, blooms the meadow and counts for the jar quest. Each of those is heard in another file, and a quest hears an event only while it lasts, so a game needs every way an event is fired, heard, heard for a while and waited for. Tests fire the events themselves, so each file is tested without the others' setup. Played off Roblox and on a real server (`rivet test examples/apiary --roblox`, 7 of 7).
  undo:    easy: examples/apiary

2026-12-15  `event fn`: a game's own event, fired by calling it, heard with `on`, waited for with `await`
  before:  -- sleitnick/signal (GoodSignal), or a Signal struct written by hand, in a module every part requires
           local Signal = require(ReplicatedStorage.Packages.Signal)
           local Events = {}
           Events.brought = Signal.new()
           return Events

           -- in the hive's module
           Events.brought:Connect(function(player, nectar)
               hive.nectar += nectar
           end)

           -- in a quest, which must be let go of by hand
           local connection = Events.brought:Connect(function(who, nectar) ... end)
           table.insert(cleanup, connection)

           Events.brought:Fire(player, 12)          -- newest handler runs first; no types on either side
           local who, nectar = Events.brought:Wait()
  after:   pub event fn brought(player: Player, nectar: int)

           on brought |player, nectar| {
               hive.nectar += nectar
           }

           on brought until life |who, nectar| {
               count(nectar)
           }

           brought(player, 12)
           let (who, nectar) = await brought
           -- Luau: local brought = rivet_event(); brought:Connect("`on` at hive.rivet:15", function(player, nectar) ... end)
           -- rivet_fire(brought, player, 12)
  why:     pain 59. Read beside each other in the collection: sleitnick/signal 2.0.3 (GoodSignal), LuauSignal, LimeSignal, LastTalon's signal, Javelin, object-event, Beacon, ping, eventemitter, emitter and BetterSignal-ts, SignalsTooling and signal-plus (which re-export one), with Wire and AcidSignal counted (no license). They differ on the three things games trip on: order (GoodSignal, LimeSignal and LuauSignal call the newest handler first, LuauSignal despite its documentation saying oldest), a stop in a handler (GoodSignal's reused thread loses it to the next handler's; Javelin and AcidSignal pcall and warn; the BindableEvent wrappers and object-event start a thread per handler, which costs most of their time), and a handler that waits (only the thread-per-handler ones let the fire go on). Rivet calls them oldest first, in place, each in its own xpcall, so a stop ends that handler alone and is reported with its Rivet lines and the `on` it began at, as every other handler's is; the compiler knows which handlers can wait (waits.rs) and only those get a thread. The list is copied when it changes, not when it fires, so a handler that starts during a call hears the next one and one that ends is skipped. The values are typed both ways: a fire with a wrong value, or an `on` that names one too many, is an error, which no Luau library can give. `event fn` is a function with no body, so `brought(player, 12)` reads as the call it is, `use events.{brought}` imports it as any function, and the effects of every handler count as the call's effects, so the optimizer keeps no read across a fire. Speed (bench/targets/events, Luau 0.750, middle of nine): a fire to three handlers 0.147 µs interpreted, against 0.117 by hand, LuauSignal 0.250 and GoodSignal 0.336; connecting, firing once and ending 0.88 µs against 0.31 by hand and LuauSignal's 0.43, of which 0.45 is the `Lifetime` itself (an `on ... until life` without one runs 0.43). A struct with a list of functions (language.md, "Structs") still works for events on a value; an event of a struct's own is left for a game that needs one.
  undo:    medium: typed.rs Function `event`, TExprKind::EventWait; check.rs `event_signature`; luau.rs events in write_side and On; runtime.rs EVENTS; effects.rs Entry `event`
2026-12-15  `rivet update` installs the newest build from the release "latest"
  before:  -- download rivet-windows.zip from GitHub, unzip it, run rivet.exe setup in it
  after:   rivet update         -- the same, in one command; "already the newest build" when it is
           rivet --version      -- rivet, built from main at d39aef020f15
  why:     the owner asked for one command. The repository is private, so the release needs a GitHub login: `$GITHUB_TOKEN` or `$GH_TOKEN`, then the GitHub CLI's, then the one git keeps for github.com, which Git for Windows' Credential Manager holds once the owner has cloned or pushed. The login goes to curl on its standard input, never its command line, and curl does not send it on to the host GitHub redirects the file to. The download is installed by the new rivet's own `setup`, not the old one's, so a later setup step (the Studio plugin) comes with the update that brings it. CI writes the commit into each build, so an update to the build already installed does nothing. Checked against a stand-in for GitHub in `cargo test`, and for real on Windows in the windows workflow, from the release as it is.
  undo:    easy: delete compiler/src/update.rs and its lines in main.rs and the workflow


2026-12-15  Rivet warns where code takes the Luau way to a job Rivet has a form for, and names the form
  before:  on UserInputService.InputBegan |input, typing| {        -- 10 games: controls for a keyboard and mouse alone
               if typing {
                   return
               }

               if input.UserInputType == .MouseButton1 {
                   build(.Turret, mouse.Hit.Position)
               } else if input.KeyCode == .R {
                   build(.Wall, mouse.Hit.Position)
               }
           }

           if row.caught > 0 and (top == nil or row.caught > top!.caught) {
  after:   client input struct Placing {
               @keys(.MouseLeftButton, .ButtonR2, touch: "Turret")
               turret: bool

               @keys(.R, .ButtonL2, touch: "Wall")
               wall: bool
           }

           on Placing.turret.Pressed {
               build(.Turret, mouse.Hit.Position)
           }

           on Placing.wall.Pressed {
               build(.Wall, mouse.Hit.Position)
           }

           if row.caught > (top?.caught ?? 0) {
  why:     the owner, 2026-12-15: the games weren't written in the forms Rivet has. A guide alone lets the next game slip back, and a game gives no warnings, so a warning keeps every game in the form. Twelve, each where the older way is certain from the code and the form fits every case of it: `x = x + v` (a name or field; a list's place can't take `+=` yet), text joined with `+`, `math.floor(a / b)` of two ints, a bool (not `bool?`) compared with `true` or `false`, an `if` chain comparing one value with a written one in three or more branches, `x!` after testing `x != nil` in the same `if`, a file's `[Player: T]` map (one inside a function, for one match, is left alone), a `leaderstats` Folder the code makes, a `SoundId` or `AnimationId` written by hand, `on UserInputService.InputBegan`/`InputEnded` and a Mouse's `Button1Down`/`Up`, `WaitForChild`, and `task.spawn`/`delay`/`defer`. Left out, since the form can't say every case yet: `FindFirstChild` (a name the game doesn't own, such as the template's Baseplate), `x.Parent = ...` after making `x` (a child block's names aren't seen after it, so code that keeps its parts sets Parent last by hand), and `[T: bool]` (a saved struct can't hold a `Set`). Fixed in the games: controls in arena, beacons, cinder, garden, harbor, keep, orchard, quarry, wave-defense and workshop are `client input struct`s, each with a gamepad button and a touch button; garden's plots and harbor's lines are player structs, garden's plot goes with a `Lifetime(within: player)`; cove's beep is an `asset struct`; apiary's shares since the last jar are a player struct; four bests are `x > (top?.y ?? 0)`. Cases that test the form itself (`+` on strings, a leaderstats folder, `WaitForChild`, an Animation by id) keep their `.warn`; ports list what is left in warnings.out until they are rewritten.
  undo:    easy: compiler/src/lints/older.rs

2026-12-15  `bench` blocks: a game's own benchmarks, written like tests, timed by `rivet bench`
  before:  -- a timing written by hand in a script, read off Studio's output, and lost:
           local started = os.clock()

           for i = 1, 1000 do
               carve(i)
           end

           print((os.clock() - started) / 1000)
  after:   bench("carving a maze") {
               var seed = 1

               measure {
                   expect(carve(seed).len() == SIZE * SIZE)
                   seed += 1
               }
           }

           $ rivet bench examples/hedge
           carving a maze
                 interpreted   49.6 µs a run   ±0.4%   20,223 runs
                 native        29.6 µs a run   ±0.4%   33,919 runs
  why:     item P18 of research/product. Of the ten toolchains read, Rust, Go and Deno write a bench beside the tests and
           run it with one command (research/product/ranking.md); Go's `for b.Loop() { ... }` and Rust's `b.iter(|| ...)`
           both keep setup out of the timing, which is what a game's bench needs most: making 1,000 enemies is not the
           step being timed. `measure { ... }` is that loop as a block, the shape `spawn`, `defer` and `client` already
           have, so it takes no new syntax; a bench without one times its whole block, the common short case. It is
           checked as `while rivet_measuring() { ... }`, so the optimizer and every pass see an ordinary loop: the timed
           lines are optimized exactly as the game's are, and hard limit 1 holds. `rivet test` runs each bench once, as
           Rust's `cargo test` does, so a bench that stops working fails in CI. Each bench is timed interpreted and
           native, since a Roblox server runs `@native` functions natively and a client doesn't; the clock is read once
           a batch, not once a run, so a 300 ns body still times true. The value the timed lines give must be used (a
           call whose value nothing keeps is a warning), so no bench times work the optimizer could drop.
           Left: timing a bench on a real server (`--roblox`), as `rivet test --roblox` runs tests there.
  undo:    easy: check.rs `test` and `measure`, runtime.rs BENCH, tests.rs `bench`, main.rs `bench`

2026-12-15  docs/: the documentation, every sample checked by cargo test
  before:  language.md, every form as short code, and each game's page; nothing that teaches,
           nothing that says what an error means, and samples that nobody runs
  after:   docs/start.md            install, `rivet setup`, `rivet new`, `rivet dev`, updating
           docs/tour/               15 chapters, a first script to a whole game, each sample built on the last
           docs/guides/             13 jobs: players, remotes, synced, saving, screens, input, assets, tags,
                                    lifetimes, entities, testing, packages, shipping
           docs/reference/          every command and rivet.toml
           docs/from-luau.md        each Luau habit beside its Rivet
           docs/errors.md           each error, warning and stop, the code that gives it and the fix

           ```rivet                       -- appends to the page's program, which must build at -O0 and -O1
           ```rivet,new / ,fails / ,warns -- starts again / must give exactly the errors or warnings below
           ```text  $ rivet test my-game  -- run, and must print exactly this
  why:     the owner, 2026-12-15: Rivet needs excellent documentation. The shape is taken from what makes the best ones good: the Rust Book's one project grown chapter by chapter, Go's and Gleam's tours of short runnable steps, rustc's error index, Elm's errors that teach, and Diátaxis's split of tutorial, guide, reference and explanation. Docs that go stale teach wrong code, so every sample is part of a program the test builds, every printed output is the test's own run, and every command has its section (the test reads `rivet`'s usage). Samples follow docs/style.md. The site shows the same pages, each sample opened in the playground.
  undo:    easy: docs/ but style.md, compiler/tests/docs.rs

2026-12-15  Type aliases: `type PlayerId = int`, the same type under a second name
  before:  let arrowsShotByPlayers: [Player: [Arrow]] = [:]      -- ports/vesteria-damage
           let magicBallsByPlayer: [Player: [Arrow]] = [:]

           type PlayerId = int
           planned-form.rivet:1:1: error: `type` is planned, not built yet
  after:   type Shots = [Player: [Arrow]]

           let arrowsShotByPlayers: Shots = [:]
           let magicBallsByPlayer: Shots = [:]

           type Pair[T] = (T, T)
           let span: Pair[number] = (0.5, 2)
  why:     plan step 20, rank 1 (L6): all eight languages read have them, and 84% of the collected Roblox projects write Luau's `type X = ...`, 14.5 a thousand lines. An alias is the type itself, not a new one, as in Luau, TypeScript, Go's `type A = B`, Rust and Gleam: a `PlayerId` fits where an `int` goes and back. A new type that doesn't mix (Rust's newtype, Go's `type A B`) would be a second form for what a struct of one field already does. It takes type parameters, as a struct does, since Luau's and every other language's do. It is declared at a file's top level and named in any order; `pub type` shares it; one that names itself, at any distance, is an error at its name. `type X = Model { ... }` stays the form for an Instance with children. Messages name the type itself, `int`, as Luau's do. Hover in the editor shows `type PlayerId = int`.
  undo:    easy: check.rs `alias_type`, `alias_use`, `Binding::Alias`

2026-12-15  `print` and `{}` show any value, as Rivet writes it
  before:  print(spot)
           error: `print` takes a number, a string or a bool, and this is [int]

           print("{spot.X}, {spot.Y}, {spot.Z}")
  after:   print(board)
           [Row(name: "Ana", points: 3, goal: Walking), Row(name: "Bo", points: 9, goal: Hitting(wall: Wall(health: 40), next_swing: 2.5))]

           print(["Cy": 4, "Ana": 9])
           ["Ana": 9, "Cy": 4]

           print("marks: {Set([3, 1])}")
           marks: Set([1, 3])
  why:     plan step 20, rank 2 (L3): seven of eight languages print any value (Rust's `{:?}`, Go's `%v`, Gleam's `inspect`, Swift's and Kotlin's `print`), and Luau prints a table as `table: 0x...`. The text is Rivet's own way of writing the value, as Swift and Gleam do, so what a test or the output shows can be pasted back as code: a struct by its fields named, a case as its `match` arm names it, a string inside in quotes with Rivet's escapes. A map's keys and a set's values come in order (by number, else by text), as Go's `fmt` does since 1.12, so the same value prints the same at every optimization level and in every `.out`. Each type shown gets one function, `rivet_show_Row`, made by the checker from the program's own parts (check/show.rs), so a case kept in a struct's fields or an enum that is its case's number is read as anywhere else, and the optimizer and writer need nothing new. An Instance shows its name and a Roblox value as Roblox writes it, as `print` always did. `{}` in a string still refuses a value that may be `nil`, with the same help: a string usually goes on a screen, and `nil` there is a slip; `print(x)` of an optional shows `nil`. A generic function's `T` is shown where it is called, since Luau has one function for every `T`. A struct that holds itself in a loop prints until Luau's stack runs out, as Rust's `{:?}` and Kotlin's `toString` do; none of our code makes one.
  undo:    easy: check/show.rs, `builtin` and the `{}` arm in check.rs, runtime.rs `QUOTE`

2026-12-15  Lists: `find`, `contains`, `filter`, `map` and `pop`
  before:  fn row_of(player: Player) -> Row? {        -- examples/fireflies/round.rivet
               for row in board {
                   if row.name == player.Name {
                       return row
                   }
               }

               nil
           }

           fn names(list: [Player]) -> [string] {     -- examples/cinder/round.rivet
               let out: [string] = []

               for p in list {
                   out.push(p.DisplayName)
               }

               out
           }
  after:   fn row_of(player: Player) -> Row? {
               board.find(|row| row.name == player.Name)
           }

           fn names(list: [Player]) -> [string] {
               list.map(|p| p.DisplayName)
           }

           let has_bo = names.contains("Bo")
           let busy = board.filter(|row| row.caught > 0)
           let newest = scores.pop() ?? 0
  why:     plan step 20, rank 3 (L2): 19 loops in our games find an item by hand, and 54% of Roblox projects call `table.find` (1.28 a thousand lines). Rust, Gleam, TypeScript, Swift and Kotlin all name these five; Go's `slices` has `Index`, `Contains` and `IndexFunc`. Each is a method, as `retain` and `sort` are: `filter` makes a new list where `retain` changes the one it is called on, and both stay, since a game does both. A function written in place runs in place: `find` is the loop a game writes by hand, `for _, row in board do if row.name == name then found = row break end end`, with no function made or called (luau.rs `list_fn`), so it is as fast as the loop it replaces; another function value is called once an item. `map` makes its list at its length, `table.create(#list)`. `contains` is Luau's own `table.find(list, x) ~= nil`, which compares as `==` does. `pop` is `table.remove(list)`, `nil` on an empty list as `list[1]` never is. Left out: `any`, `all`, `index_of`, `first`, `last`, `sum`: none of the 19 loops needs one, and each can come when a game does.
  undo:    easy: typed.rs `ListFn`, `Contains`, `Pop`, and their arms in each pass

2026-12-15  `assert(ok)` and `assert(ok, "why")`
  before:  if players <= 0 {
               error("a pot is shared by someone")
           }

           assert(players > 0)
           error: no name `assert` here
  after:   assert(players > 0, "a pot is shared by someone")
           assert(coins >= 0)

           main.rivet:12: `coins >= 0` is false
  why:     plan step 20, rank 5 (L12): 55% of Roblox projects call Luau's `assert` (4.85 a thousand lines), and six of eight languages have one. It gives no value, unlike Luau's, which gives back what it checked: what may be `nil` is taken out with `!` or `?? error(...)`, which say so where it is read. With no message it stops with the check as written, as Rust's `assert!` does, so the stop names the line and what was false. It is written `if not (ok) then error(...) end`, not Luau's `assert`, whose stop names no line and whose message is made even when the check holds. In a test, `expect` stays the form: it reports and shows both sides of a comparison, where `assert` stops.
  undo:    easy: check.rs `assert`

2026-12-15  A case named among a case's values matches that case: `Err(TooPoor)`
  before:  match buy(25) {
               Ok(left) => print("left: {left}")
               Err(TooPoor) => print("too poor")
               Err(SoldOut) => print("sold out")
           }

           -- `TooPoor` was a new name, so every error printed "too poor", and the lint said:
           warning: this arm never runs: `` is taken by the arm on line 3
  after:   match buy(25) {
               Ok(left) => print("left: {left}")
               Err(TooPoor) => print("too poor")
               Err(SoldOut) => print("sold out")
           }

           -- Luau: elseif type(r) == "table" and r[2] == 1 then ... else ... end
  why:     the docs thread found it in language.md's own Errors sample. The form was the Result entry's (2026-12-14) from the start, but the checker read any name among a case's values as a new name, at -O0 and -O1 alike. A name alone already names a case at an arm's start (`Walking =>`), so among values it does too, in every case's values (`Hitting(Sword, swing)`) and a Roblox enum's items (`Ok(Neon)`): one form, as Rust reads a variant in scope and OCaml and Haskell read a capital letter. Swift's `.tooPoor` would be a second spelling of the same case, so `Err(.TooPoor)` stays an error that now says a pattern names a case alone. A capitalised name that is no case is an error with the nearest case, since taking it as a name would match every value without a word, the bug's own shape. The arm's guard tests the value where it is (`r[2] == 1`, nothing made), arms that name every case cover the case, and the last one runs untested; `match` says what is left, `misses Err(Locked)`. The lint named no case for a Result; it says `Err` now, and finds an arm whose case an arm above named. Not built: a case's values named inside another case's (`Err(Roblox(message))`), and `|` between `Ok(_)` and `Err(TooPoor)`.
  undo:    easy: check.rs value_pattern, case_in_value, inner_test, join_inner; typed.rs Within; luau.rs `covers`; lints.rs dead_arms

2026-12-15  The games in the guide's forms: a round is a loop that waits, a handler that runs once ends its own Lifetime
  before:  enum Round {                                        -- wave-defense: a round stepped every frame, a sign set by hand
               Lobby(starts: number)
               Fighting(wave: int)
               Resting(wave: int, ends: number)
               Over(again: number)
           }

           fn step_round(now: number) {
               match round {
                   Lobby(starts) => {
                       show("Wave 1 in {math.ceil(starts - now)}")

                       if now >= starts {
                           round = .Fighting(wave: 1)
                           spawn_wave(1)
                       }
                   }
                   ...
               }
           }

           var taken = false                                   -- coin-field: a flag tested on every touch

           on coin.Touched |hit| {
               if taken { return }
               ...
               taken = true
           }
  after:   spawn {
               loop {
                   base_health = BASE_HEALTH
                   await count_down(LOBBY, |seconds| { stage = .Lobby(seconds) })
                   let held = await play_waves()
                   end_round(held)
                   await task.wait(10)
               }
           }

           TextLabel(Text: sign_text(), ...)                   -- the sign follows `stage` and `base_health`

           let untaken = Lifetime(within: coin)

           on coin.Touched until untaken |hit| {
               ...
               untaken.end()
               coin.Destroy()
           }
  why:     the owner, 2026-12-15: the games aren't ideal Rivet. The second pass, over what the warnings can't see: wave-defense's round reads in the order it is played, as keep's does; lobby's arena is one tree, its tiles fall once through a `Lifetime`, and `defer` takes it away however the match ends; coin-field's coin pays once the same way; arena names `by:` and `size:` at the call and lets `by` default; fireflies' meadow, timber's trees and apiary's flowers go in as one tree; fifteen games' clients read `Players.LocalPlayer!`, named `me`; five Instances written on one line take a line a property. docs/style.md gains the two forms. Left as they are, for forms being built (step 20): 19 loops that find one item, and 74 functions that match one enum, which become `find` and enum methods.
  undo:    easy: each game's own diff


2026-12-15  Game 22 is Clocktower: climb a tower whose steps keep time, ring its bell, beat the fastest
  before:  eleven games timed rounds with an int counted down once a second, sent each time
           (`await task.wait(1)` then `left -= 1`), and three formatted it with their own `fn clock`
  after:   examples/clocktower: about 860 lines in eleven files; a round, each climber's start, a wind's end and a
           saved gift are moments, sent once; beat steps, pistons and the tower's face move on every client from the
           shared clock with nothing sent
  why:     Track 1 picks the highest-ranked open pain: 61, clocks between server and client (rank 30). Clocktower needs
           every kind of time a game has: a round that ends at a moment, a stopwatch per player shown to everyone,
           a cooldown the client shows, a time kept in a save across servers, and things that move in step on every
           client. Played off Roblox (`rivet test examples/clocktower`, 11 of 11, six with players on the stand-in)
           and on a real server.
  undo:    easy: examples/clocktower

2026-12-15  `Moment`: a point on the clock every side shares
  before:  -- the server tells each client how long is left, every second
           local left = 180
           while left > 0 do
               task.wait(1)
               left -= 1
               timeLeft:FireAllClients(left)
           end

           -- or sends a time, read on the client against its own clock
           roundEnds.Value = os.time() + 180           -- whole seconds; a client's os.time() may differ
           label.Text = roundEnds.Value - os.time()

           -- or the right clock, and a number that mixes with every other number
           local ends = workspace:GetServerTimeNow() + 180
           local took = os.clock() - started            -- started was server time: wrong, and no error
  after:   synced var ends = Moment.now()

           ends = Moment.now() + 180
           let took = Moment.now() - started          -- seconds, a number
           let wrong = os.clock() - started           -- error: a moment and a number don't mix

           -- Luau: ends = workspace:GetServerTimeNow() + 180
  why:     pain 61. Roblox has one clock both sides share, `workspace:GetServerTimeNow()`, and its page says nothing of
           it; staff on the DevForum say it is a Unix timestamp from the server's clock for clients to sync to
           (devforum.roblox.com/t/1909687). Measured on a real server (Roblox 0.751, 2026-12-15, tools/roblox-run.py):
           it is Unix time, matching DateTime to the millisecond; it moves within a frame (two reads in a row differ
           by about 1 µs, so tests on Roblox compare with a tolerance); it never went back in 200,000 reads; a read
           costs 0.26 µs against 0.06 for `os.clock()`. No project in the collection is for this (research/census.tsv files none under pain 61), so there is no library to read beside it. So a moment is that number, with its own type: a moment and
           seconds make a moment, two moments the seconds between them, and a moment beside a plain number,
           `os.clock()`, another moment's `+`, or `*` is a compile error with help. It is sent, synced and saved as
           the number it is, so a gift saved by one server is due at the same time in the next. It is never shown
           as its number (`"{ends}"` is an error that names `clock_to`). In tests it reads the test's own clock. Because it moves within a frame, `Moment.now() < (gift ?? Moment.now())` is true on Roblox and false off it: the first real-server run caught this in the game's gift, now read once into a `let`; language.md says so.
  undo:    medium: types.rs MOMENT; check.rs `moment_call` and the arithmetic and comparison rules; luau.rs `rivet_now`

2026-12-15  A screen that reads the clock is worked out every frame, and set only when it changed
  before:  local label = Instance.new("TextLabel")
           RunService.RenderStepped:Connect(function()
               local left = math.max(0, math.ceil(ends - workspace:GetServerTimeNow()))
               label.Text = string.format("%d:%02d left", left // 60, left % 60)
           end)
  after:   TextLabel(Text: "{clock_to(ends)} left")

           -- Luau: on PreRender, rivet_clock = workspace:GetServerTimeNow(); each property reading the clock is
           -- worked out, and `if text ~= last then last = text; label.Text = text end`
  why:     pain 61, and pain 45 in part: a screen follows what it reads (language.md, "Screens"), and the clock is
           something it reads. The compiler finds `Moment.now()` through the functions a property calls, as it
           finds a `var`. Setting `.Text` every frame would cost Roblox a layout each frame, so a property is set
           only when its value changed: a countdown in whole seconds is set once a second. All of a side's clock
           properties read one `GetServerTimeNow()` a frame. A `for`, `if` or `match` whose head reads the clock is
           an error, since it would be made again every frame; the help says to read it in a property. Speed
           (bench/targets/clocks, 20 stopwatches and a countdown, Luau 0.750, middle of nine): 13.8 µs a frame
           interpreted against 12.5 by hand (1.12x), 14.2 against 11.5 native (1.25x). The gap is a closure and a
           pcall per property, where the hand version runs one loop; left to step 12.
  undo:    medium: typed.rs ShowKey::Clock; follow.rs read_key; luau.rs clock watcher and `setter`'s `last`

2026-12-15  `rivet.time`: `clock`, `clock_to`, `clock_since`
  before:  -- examples/beacons/rules.rivet, fireflies and timber each wrote this again
           pub fn clock(seconds: int) -> string {
               string.format("%d:%02d", seconds // 60, seconds % 60)
           }
  after:   use rivet.time.{clock, clock_to, clock_since}

           clock(125)                        -- "2:05"; "1:02:05" past an hour
           clock(41.37, places: 2)           -- "0:41.37"
           clock_to(ends)                    -- counts down to a moment, rounding up: "0:00" only once it's here
           clock_since(started, places: 1)   -- counts up from one
  why:     pain 61's second half, timers formatted by hand. Three games had their own `fn clock`; Roblox has no
           formatter for a span of time (DateTime formats a date). `clock_to` rounds up, so a countdown shows 0:01
           for its last second and 0:00 only at the end, as every game's own did. Written in Rivet, in the framework.
           The three games' own `fn clock` are left to the thread rewriting code in ideal Rivet.
  undo:    easy: framework/time.rivet

2026-12-15  An error's own fix is a quick fix, and the editor shows calls, types and an outline
  before:  round.rivet:44:9: error: no name `lft` here
             help: did you mean `left`?
           -- fixed by hand; no signature help, type hints or outline
  after:   the same error, with a light bulb: "Change to `left`", one click or Ctrl+.

               let full: int = 10 + level * 3        -- `: int` shown by the editor, not written

               orb_damage(level, |                    -- orb_damage(level: int, flown: number) -> int,
                                                      -- `flown` marked
  why:     plan step 18, items P13 and part of P19's "from the editor". A fix is part of the diagnostic (`Fix` in diag.rs),
           set where the help is, so the help and the edit can't drift apart: `did_you_mean` sets both at all 27 places that
           said it. Fixes are only offered where the help names one edit: a mistyped name, a `match` missing cases (each arm
           added as `Case => error("not written yet")`, since `error` fits any type, as rust-analyzer's `todo!()` does), a
           package not brought in, and six lint warnings (a name never read: its line out, or `_`, or `_name` for a value;
           `var` to `let`; a `use` name for nothing; `x = x`). A fix whose text isn't as expected, such as a statement over
           several lines, is not offered rather than offered wrong. Type hints leave out names whose value says the type
           (`let shop = Shop(...)`), as rust-analyzer does. Signature help and the outline read tokens, so they work while a
           call is half typed; for the game's own functions the last check that parsed names it. Checked in VS Code itself
           headless (`editor.action.autoFix` makes the fix) and in `tests/lsp.rs`.
  undo:    easy: editor/fixes.rs, outline.rs, signature.rs; `Fix` in diag.rs

2026-12-15  Neovim is the second editor; GitHub colours .rivet as Luau
  before:  only VS Code runs `rivet lsp`; .rivet is plain text on GitHub
  after:   `rivet setup` puts editors/nvim in Neovim's packages: errors, quick fixes, hover, signature help, type hints,
           outline, rename, format and the compiler's colours, from the same server; .gitattributes:

               *.rivet linguist-language=Luau
  why:     plan step 18, item P14. Neovim 0.11 has an LSP client with semantic tokens and inlay hints built in, so the plugin
           is 30 lines and nothing to install beside it, and it runs headless in CI (`editors/nvim/test/run.sh`, on 0.13.0 and
           0.11.6). Helix and Zed colour only through a tree-sitter grammar, which would be a second parser of Rivet to keep
           in step; Sublime's LSP client is a package someone installs. Neovim's syntax file is written by the compiler from
           the lexer's words, as the TextMate grammar is. GitHub: Linguist adds a language at 2,000 files in the last year
           across many repositories (its CONTRIBUTING.md), which a private Rivet can't reach; `linguist-language` colours a
           file as another language (docs/overrides.md). Luau's `--` comments, strings and numbers are Rivet's, so a file
           reads right; Rust's would colour every comment as code. A game's own repository needs the same line; that is
           `rivet new`'s to write (step 16).
  undo:    easy: editors/nvim, setup.rs `install_neovim`, .gitattributes

2026-12-15  The ports, the cases and the bench harnesses in the guide's forms; a port keeps what its original prints
  before:  pub fn getPlayerEquipmentDataByEquipmentPosition(player: Player, position: int) -> Slot? {
               for e in playerData[player]?.equipment ?? [] {
                   if e.position == position {
                       return e
                   }
               }

               nil
           }

           manifest.health.Value = manifest.health.Value - damageData.damage

           if animationName == "strike1" { ... } else if animationName == "strike2" { ... } else if ...

           fn middle(times: [number]) -> number {                -- every bench: an insertion sort by hand
               for i in 2..times.len() {
                   ...
               }

               times[(times.len() + 1) // 2]
           }
  after:   pub fn getPlayerEquipmentDataByEquipmentPosition(player: Player, position: int) -> Slot? {
               playerData[player]?.equipment.find(|e| e.position == position)
           }

           manifest.health.Value -= damageData.damage

           match animationName {
               "strike1" => { ... }
               "strike2" => { ... }
               _ => {}
           }

           fn middle(times: [number]) -> number {
               times.sort(|a, b| a < b)

               times[(times.len() + 1) // 2]
           }
  why:     the owner, 2026-12-15: the ports and the code Claude wrote aren't ideal Rivet. Vesteria's and WTH's ports take
           `+=`, `find` and `match`; seven cases read `Players.LocalPlayer!` once as `me`, build a model as one tree and
           take `pop()`; the benches' set-up and timing lines take `sort`, `_` and `match`, and the timed lines are
           unchanged, so every bench's world is the same as before. A port still prints exactly what its original prints,
           so it keeps the original's shape where that shows: simple-game's hand-made leaderstats and Sound, Vesteria's
           per-player maps and animation ids, WTH's `InputBegan`. Their warnings stay in each `warnings.out`, as the
           record of what Rivet would write instead. The screens bench's four functions are called by its Luau harness,
           so they stay.
  undo:    easy: each file's own diff
2026-12-15  Numbered releases for Windows, macOS and Linux, and the Rivet a game needs in its rivet.toml
  before:  # one release, "latest", Windows only, no number; rivet --version names a commit
           rivet update        -- moves to whatever "latest" holds
  after:   # every merge to main is Rivet 0.2.<run>, with notes from its pull requests,
           # and rivet-windows.zip, rivet-macos.zip and rivet-linux.zip
           rivet --version     -- rivet 0.2.31, main at 7a935885bcd3
           rivet update        -- moves to a newer number only

           # rivet.toml
           rivet = "0.2.31"
  why:     plan step 15. Every toolchain research/product read ships numbered releases with notes and `--version` (P3, P4), and Cargo, npm and rokit let a project name the tool it needs (P5). The number is the release workflow's run, so it only grows and needs no commit to bump it; its notes are GitHub's list of the pull requests merged since the last release, so nobody writes them. The check sits where a game is read (`project::load_using`), before any code, so every command and the editor give the same one line, with what to run; a newer Rivet is taken as fine, since Rivet keeps old forms working or `rivet fmt` moves them. A rivet built by hand has no number and is taken as new enough, so working on the compiler never trips it. Each system's build runs `cargo test` on that system first (Windows needs LF checkouts and msys2's bison for the grammar test, macOS Homebrew's), then builds, checks the build, zips it with Luau's own release for that system and the extension packaged for it, and runs `setup` from the zip and `update` from the newest release.
  undo:    medium: delete .github/workflows/release.yml and compiler/src/version.rs, and the version check in project.rs

2026-12-15  One line installs Rivet, through the GitHub CLI while Rivet is private
  before:  # download rivet-windows.zip from the release, unzip it, run rivet.exe setup in it
  after:   # Windows, PowerShell
           gh api -H "Accept: application/vnd.github.raw" repos/abidbmt/rivet-lang/contents/install.ps1 | Out-String | Invoke-Expression

           # macOS and Linux
           gh api -H "Accept: application/vnd.github.raw" repos/abidbmt/rivet-lang/contents/install.sh | sh
  why:     plan step 15 and research/product P1: rokit, Instar and the rest install in one line. A private repository's files and releases need a sign-in, and the GitHub CLI is the one sign-in that reads both from one line on every system; `rivet update` takes over after it, with git's sign-in too. `install.ps1` and `install.sh` download `rivet-<os>.zip` with `gh release download` and run `rivet setup` from it, so the one line installs what the zip does: rivet, luau, the extension and the Studio plugin. Without gh they download from the public release address, so the same scripts serve once Rivet is public, behind `irm …/install.ps1 | iex` and `curl … | sh`. The release workflow runs the exact line on each system.
  undo:    easy: delete install.ps1 and install.sh

2026-12-15  A Studio plugin is a Rivet folder with `[plugin]` in its rivet.toml
  before:  -- Tidy.server.lua, Luau by hand, saved into Studio's plugins folder by hand
           local Selection = game:GetService("Selection")
           local toolbar = plugin:CreateToolbar("Tidy")
           local snap = toolbar:CreateButton("TidySnap", "Move each selected part onto the grid", "", "Snap")

           snap.Click:Connect(function()
               for _, picked in Selection:Get() do
                   if picked:IsA("BasePart") then
                       picked.Position = snapped(picked.Position, plugin.GridSize)
                   end
               end
           end)
  after:   # rivet.toml
           [plugin]

           -- main.rivet
           let toolbar = plugin.CreateToolbar("Tidy")!
           let snap = toolbar.CreateButton("TidySnap", "Move each selected part onto the grid", "", "Snap")!

           on snap.Click {
               for picked in Selection.Get() {
                   if let part = picked as? BasePart {
                       part.Position = snapped(part.Position, plugin.GridSize)
                   }
               }
           }

           rivet dev tidy     -- builds, tests, and puts tidy.rbxm in Studio's plugins folder on every save
  why:     plan step 19, item P7: 74 of the 1,046 collected projects are plugins, and every one is Luau, unchecked. A plugin is a program of its own, so it is a folder of its own, as a game is, with the same `rivet test`, `rivet fmt`, `rivet check` and `rivet dev`; marking it in rivet.toml, where Server Authority and packages already are, uses no word or symbol in the language. Roblox's API for plugins is the game's plus 422 members marked PluginSecurity (`Selection.Get`, `ChangeHistoryService`, `plugin`), which api.txt now keeps, marked `plugin`: a game that uses one is told that only a plugin may, rather than "Selection has no `Get`". What a plugin can't do is an error at its line: it runs in Studio's editor, with no players, client, remotes or saves. It builds into one Script, `main`, holding the whole program, since Studio passes `plugin` to a plugin's Scripts and not its ModuleScripts. Checked on a real server (`python3 tests/roblox/run.py tidy`, 6 checks), with Selection, ChangeHistoryService and `plugin` stood in for, since a server lacks the Plugin capability ("The current thread cannot call 'Get' (lacking capability Plugin)", 2026-12-15); not yet in Studio itself, which threads can't open.
  undo:    easy: plugin.rs, `is_plugin`, and api.txt's `plugin` marks (tools/roblox-api.py `usable`)

2026-12-15  What is built in Studio is kept as files in `place/`, and Studio's changes are written back
  before:  -- the map lives only in the owner's place; a teammate's copy, a fresh `rivet place` and git never see it
           -- moving the floor in Studio changes nothing in the project
  after:   place/Workspace/Map.rbxmx       -- workspace.Map, put in the place whole by `rivet place` and `rivet dev`

           -- Floor moved to x = 12 in Studio, while `rivet dev` runs:
           Studio changed Workspace.Map: wrote place/Workspace/Map.rbxmx

           -  <CoordinateFrame name="CFrame"><X>4</X><Y>0.5</Y><Z>0</Z>...
           +  <CoordinateFrame name="CFrame"><X>12</X><Y>0.5</Y><Z>0</Z>...

           -- Keep, in Studio's Rivet toolbar, starts keeping the selected instance
  why:     plan step 19, item P32. A file per kept instance, named for where it sits, as Rojo and Argon lay out a place, so
           git holds the map and a diff names what moved. Roblox's XML, written by Rivet with one property a line and the
           properties sorted, so the same instance always gives the same text and a change is one line; Rojo's syncback
           and Argon write the same format, and rbxsync's own JSON would need a reader of its own. The plugin sends what
           Studio holds through Roblox's own `SerializationService:SerializeInstancesAsync`, so every property Studio
           saves comes across, typed by Studio, not by a list Rivet keeps. Only what the game keeps comes back, never all
           of a place (Rojo's syncback writes everything it can): a place holds terrain, lighting and Studio's own
           instances that belong to the owner's place, not the project. The file stays the truth as `.rivet` files are:
           a change to it is sent whole, and Studio's change is written only when the file has not changed since.
           Checked off Roblox (`tests/sync.rs` `dev_keeps_what_studio_builds`) and on a real server
           (`tests/roblox/sync.py`: Roblox serializes the moved Map, `rivet dev` writes Floor at x = 12, 40 checks).
           Left: Rivet code naming what a kept file holds (`workspace.Map.Floor` checked against the file), and
           terrain, which a model file can't hold.
  undo:    easy: project.rs `kept`, `write_kept`, `put_kept`; sync.rs `/kept`; plugin.luau `watch`, `changes`, Keep; xml.rs `write`

2026-12-15  `rivet data` reads and changes a player's save from the command line
  before:  -- a Luau script pasted into Studio's command bar, in a place of the game
           local store = game:GetService("DataStoreService"):GetDataStore("Garden")
           local save = store:GetAsync("player_9101")
           print(game:GetService("HttpService"):JSONEncode(save))

           save.coins = 12
           store:SetAsync("player_9101", save)   -- written under a server that saves over it
  after:   $ rivet data examples/garden 126266032320624 Garden 9101
           -- player 9101's Garden, saved 2026-12-15 03:49:27 UTC
           Garden(
               coins: 7
               seeds: [.Pumpkin: 0, .Carrot: 5]
               plants: [Plant(seed: .Pumpkin, spot: Vector3(-8, 0, 0), planted: 1797306545)]
           )

           $ rivet data examples/garden 126266032320624 Garden 9101 coins = 12
  why:     plan step 19, item P30. The save is read and written by a Luau execution task on a server of the game,
           not by Open Cloud's data store API: the task's `UpdateAsync` reads the lock a server holds on a player in
           the game and writes nothing under it, in the same call, as every save of the game's own does, so the
           change can't be lost to a server saving over it. It needs only the Luau execution permission
           `rivet test --roblox` already needs; the data store API needs two more scopes the key doesn't have
           ("The required scope <universe-datastores.objects:read> is missing", 2026-12-15). The save is shown and
           changed in Rivet, by the struct's own types: a value that doesn't fit is refused before any request,
           and a field the save lacks or holds wrongly is marked, as the game would give its default.
           Checked on real Roblox (`python3 tests/roblox/data.py`, 13 checks): the save game 5 wrote read back,
           changed, a held save left alone.
           Left: changing a value inside a field (`plants[0].seed = .Carrot`), and listing every player's save.
  undo:    easy: data.rs, main.rs `data`, cloud.rs `luau_task`

2026-12-15  Sounds and images from the game's files: `@file`, uploaded by `rivet assets`, ids kept in assets.lock
  before:  -- upload chime.wav on Creator Hub, wait, copy the number it gives
           asset struct Bell {
               @id(75946704103621, volume: 0.8)
               chime: Sound
           }

           local sign = Instance.new("Decal")
           sign.Texture = "rbxassetid://86471768414552"   -- the image, copied by hand
  after:   asset struct Bell {
               @file("sounds/chime.wav", volume: 0.8)
               chime: Sound

               @file("images/coin.png")
               coin: Image
           }

           let sign = Decal(Texture: Bell.coin, Parent: workspace)
           Bell.of(sign).chime.Play()

           $ rivet assets tests/roblox/assets 126266032320624
           uploaded sounds/chime.wav: 75946704103621
           uploaded images/coin.png: 86471768414552
  why:     plan step 19, item P28. The file is the asset's name in the code, as asphalt and tungsten have it, so
           nobody copies a number; the id is kept in a lock file beside rivet.toml, keyed by the file's BLAKE3 hash, as
           asphalt.lock.toml is, so a file goes up once and again only when its bytes change, and git holds every id.
           An `Image` is the id itself, a string, since Roblox's image properties take a content id and no Instance.
           Uploads go through Open Cloud's Assets API as the owner of the place's game, so the game plays them;
           `rivet publish` uploads first, and `rivet check` warns about a file not up yet, which plays nothing.
           Not meshes: Open Cloud makes an .fbx into a Model package with fixed import settings, and asphalt's own
           docs advise against it; Studio's 3D Importer, then Keep into `place/`, keeps what was imported. Not
           animations: they are made in Studio and keep `@id`. Checked on real Roblox (`python3 tests/roblox/run.py
           assets`, 11 checks): Roblox loads both, and the sound, 0.6 s, plays by name, once Roblox had reviewed it
           (a few minutes after the upload: "Asset has not been reviewed" before).
  undo:    easy: assets.rs, check.rs `asset_file`, lints.rs `not_uploaded`, cloud.rs `Part::Typed`
