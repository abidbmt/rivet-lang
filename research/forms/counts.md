# Which forms real code is written in

Written by `research/forms/report.py` from `forms.py` and `forms_ts.py`. What the numbers mean is in [README.md](README.md).

Luau: 2,680,613 lines in 22,505 files of 716 repositories, read by Luau 0.750's parser. Left out: 51,753 lines in 203 files Luau could not parse, and 150,080 lines in 475 files of data. roblox-ts: 318,821 lines in 6,667 files of 255 repositories, read by TypeScript 5.9.3; 12,721 lines of data left out.

Projects with at least 300 lines, which make each column: 20 games (270,031 lines), 367 libraries (1,258,466 lines), 28 frameworks (220,399 lines), 112 tools (898,962 lines), 115 roblox-ts projects.

Each number is how many times the form is written per 1,000 lines. **all** is the mean of the four Luau kinds; **projects** is the share of the Luau projects (all four kinds) that write it at least once.

## Names and values

| Form | Luau | games | libraries | frameworks | tools | all | projects |
|---|---|---:|---:|---:|---:|---:|---:|
| `local` | `local x = v`, a statement | 185 | 159 | 146 | 151 | **160** | 100% |
| `local.names` | a name made by `local` | 192 | 171 | 153 | 163 | **170** | 100% |
| `local.names.assigned_later` | ... that a later line assigns to again | 18.8 | 21.3 | 18.8 | 19.0 | **19.5** | 99% |
| `local.several` | `local a, b = ...` | 5.4 | 8.7 | 5.3 | 8.5 | **7.0** | 89% |
| `local.from_one_call` | `local ok, err = f()`: several names from one call | 3.8 | 5.5 | 3.9 | 6.7 | **5.0** | 85% |
| `local.no_value` | `local x` with no value | 3.9 | 4.1 | 3.3 | 3.9 | **3.8** | 85% |
| `local.typed` | `local x: T = v` | 7.0 | 13.6 | 13.0 | 11.0 | **11.2** | 82% |
| `local.const` | `const x = v` (Luau 0.7xx) | 2.2 | 11.0 | 3.5 | 12.8 | **7.4** | 14% |
| `local.require` | `local M = require(path)` | 24.9 | 20.0 | 15.0 | 20.3 | **20.0** | 90% |
| `local.service` | `local Players = game:GetService("Players")` | 14.7 | 3.3 | 3.4 | 3.1 | **6.1** | 68% |
| `assign` | `target = v`, a statement | 177 | 103 | 86.3 | 87.7 | **113** | 100% |
| `assign.name` | `x = v` | 30.2 | 30.8 | 25.3 | 25.6 | **28.0** | 99% |
| `assign.field` | `a.b = v` | 123 | 52.6 | 37.4 | 49.8 | **65.7** | 97% |
| `assign.field.Capital` | `part.Anchored = true`: a field with a capital, mostly a Roblox property | 94.0 | 32.3 | 14.0 | 35.4 | **43.9** | 80% |
| `assign.field.self` | `self.x = v` | 8.9 | 10.4 | 7.9 | 5.8 | **8.3** | 59% |
| `assign.index` | `t[k] = v` | 23.5 | 19.9 | 23.6 | 12.3 | **19.8** | 98% |
| `assign.several` | `a, b = v, w` | 2.4 | 1.9 | 1.3 | 1.9 | **1.9** | 51% |
| `assign.nil` | `x = nil` | 6.7 | 6.4 | 5.6 | 3.0 | **5.4** | 84% |
| `compound` | `x += v`, every operator | 5.5 | 11.0 | 7.4 | 9.8 | **8.4** | 84% |
| `compound.+` | `x += v` | 4.3 | 8.3 | 4.3 | 6.7 | **5.9** | 82% |
| `compound.-` | `x -= v` | 0.7 | 1.4 | 1.2 | 0.6 | **1.0** | 55% |
| `compound...` | `s ..= v` | 0.1 | 0.5 | 1.8 | 2.1 | **1.1** | 29% |
| `assign.could_be_compound` | `x = x + v`, written long | 4.2 | 1.6 | 0.6 | 1.7 | **2.0** | 36% |
| `assign.x_or_default` | `x = x or v` | 1.1 | 1.3 | 0.6 | 0.7 | **0.9** | 47% |
| `assign.append_hash_plus_1` | `t[#t + 1] = v` | 0.1 | 0.3 | 1.3 | 0.8 | **0.6** | 16% |

## Calls

| Form | Luau | games | libraries | frameworks | tools | all | projects |
|---|---|---:|---:|---:|---:|---:|---:|
| `call` | every call | 429 | 315 | 281 | 349 | **343** | 100% |
| `call_statement` | a call as a statement | 131 | 92.1 | 95.8 | 105 | **106** | 100% |
| `call.method` | `obj:m(...)` | 129 | 61.0 | 55.1 | 60.2 | **76.3** | 97% |
| `call.method.self` | `self:m(...)` | 9.7 | 11.7 | 9.1 | 7.7 | **9.6** | 61% |
| `call.local` | `f(...)`, f a local | 64.9 | 64.5 | 57.5 | 76.6 | **65.9** | 99% |
| `call.global` | `print(...)`, a global | 68.2 | 70.9 | 71.9 | 73.4 | **71.1** | 100% |
| `call.library` | `math.floor(x)`, Luau's libraries | 41.9 | 56.0 | 48.0 | 50.1 | **49.0** | 100% |
| `call.dot` | `Module.f(...)`, a function in a table | 54.2 | 38.4 | 32.6 | 53.4 | **44.6** | 92% |
| `call.datatype` | `Vector3.new(...)`, Roblox's data types | 65.2 | 17.4 | 7.1 | 28.2 | **29.5** | 67% |
| `call.dot_new` | `Class.new(...)`, any other `.new` | 3.3 | 4.2 | 5.5 | 3.3 | **4.1** | 63% |
| `call.no_values` | `f()` | 57.9 | 32.2 | 32.0 | 38.0 | **40.0** | 98% |
| `call.4+_values` | `f(a, b, c, d)`: four values or more | 17.1 | 11.5 | 9.0 | 15.0 | **13.1** | 91% |
| `call.one_record` | `f({a = 1, b = 2})`: values by name, in a table | 3.9 | 3.9 | 3.4 | 5.7 | **4.2** | 62% |
| `call.no_parens` | `f"x"`, `f{...}` | 7.9 | 2.9 | 1.5 | 7.1 | **4.9** | 22% |
| `call.game_GetService` | `game:GetService("X")` | 15.8 | 3.7 | 3.9 | 3.8 | **6.8** | 72% |
| `call.WaitForChild` | `x:WaitForChild("Name")` | 8.9 | 2.3 | 0.8 | 0.6 | **3.1** | 35% |
| `call.FindFirst` | `x:FindFirstChild("Name")` and its kin | 10.0 | 2.0 | 0.8 | 2.0 | **3.7** | 47% |
| `call.chained_find` | `x:FindFirstChild("A"):FindFirstChild("B")` | 1.5 | 0.4 | 0.0 | 0.1 | **0.5** | 12% |
| `call.waits` | a call to a Roblox method that waits (`yields` in the API), or `task.wait` | 15.7 | 4.0 | 1.7 | 2.2 | **5.9** | 59% |
| `call.waits.then_more` | ... whose value goes on in a chain: `x:WaitForChild("A").Value` | 1.6 | 0.4 | 0.0 | 0.1 | **0.5** | 13% |

## Fields and indexes

| Form | Luau | games | libraries | frameworks | tools | all | projects |
|---|---|---:|---:|---:|---:|---:|---:|
| `field` | `a.b`, read | 367 | 245 | 186 | 220 | **255** | 100% |
| `field.Capital` | `part.Position`: a field with a capital | 240 | 135 | 80.3 | 98.5 | **138** | 94% |
| `field.self` | `self.x` | 25.9 | 42.2 | 31.4 | 22.2 | **30.4** | 68% |
| `field.Enum` | `Enum.Material.Neon` | 15.1 | 7.5 | 2.3 | 10.3 | **8.8** | 53% |
| `field.child_by_name` | `workspace.Map.Door`: a child reached by its name, not a Roblox member | 15.8 | 6.9 | 4.3 | 3.2 | **7.5** | 52% |
| `field.game_Service` | `game.Players`: a service as a field | 3.6 | 0.2 | 0.1 | 0.0 | **1.0** | 6% |
| `index` | `t[k]`, read or written | 53.1 | 59.7 | 71.8 | 35.7 | **55.1** | 100% |
| `index.number` | `t[1]` | 14.2 | 8.7 | 6.6 | 5.8 | **8.8** | 76% |
| `index.string` | `t["name"]` | 2.5 | 2.0 | 0.6 | 1.7 | **1.7** | 37% |
| `index.other` | `t[k]`, k a name or more | 36.3 | 48.9 | 64.6 | 28.3 | **44.5** | 99% |

## Functions

| Form | Luau | games | libraries | frameworks | tools | all | projects |
|---|---|---:|---:|---:|---:|---:|---:|
| `function` | every function, named or not | 80.7 | 75.0 | 84.1 | 68.3 | **77.0** | 100% |
| `fn.local` | `local function f()` | 21.0 | 20.4 | 23.0 | 22.1 | **21.6** | 98% |
| `fn.field` | `function M.f()` | 15.6 | 15.4 | 19.1 | 16.2 | **16.6** | 86% |
| `fn.field.new` | `function M.new()` | 1.0 | 1.4 | 2.2 | 0.9 | **1.4** | 56% |
| `fn.method` | `function C:m()` | 7.5 | 11.1 | 7.7 | 3.9 | **7.5** | 50% |
| `fn.global` | `function f()`, a global | 2.7 | 0.7 | 2.4 | 1.2 | **1.7** | 31% |
| `fn.ends_in_return` | a function whose last line is `return v` | 28.0 | 42.4 | 51.6 | 37.5 | **39.9** | 100% |
| `fn.params.0` | no parameters | 33.3 | 18.7 | 20.7 | 20.9 | **23.4** | 96% |
| `fn.params.1` | one parameter | 28.4 | 29.3 | 40.4 | 27.3 | **31.4** | 100% |
| `fn.params.2` | two | 12.4 | 17.2 | 15.2 | 13.4 | **14.5** | 99% |
| `fn.params.3` | three | 4.6 | 6.3 | 5.2 | 4.3 | **5.1** | 93% |
| `fn.params.4+` | four or more | 1.9 | 3.5 | 2.6 | 2.4 | **2.6** | 76% |
| `fn.varargs` | `function f(...)` | 1.3 | 3.8 | 6.5 | 2.2 | **3.5** | 69% |
| `fn.typed_params` | a parameter with a type | 24.7 | 37.2 | 49.7 | 32.1 | **35.9** | 90% |
| `fn.typed_return` | `function f(): T` | 14.4 | 22.7 | 30.0 | 21.7 | **22.2** | 87% |
| `fn.generic` | `function f<T>()` | 1.0 | 4.0 | 7.9 | 1.5 | **3.6** | 49% |
| `closure` | `function(...) ... end` as a value | 33.9 | 27.5 | 31.9 | 25.0 | **29.5** | 98% |
| `closure.one_line` | ... whose body is one line or none | 19.5 | 14.4 | 19.8 | 13.1 | **16.7** | 95% |
| `closure.one_value` | ... whose body is `return v` alone | 4.7 | 6.4 | 13.2 | 5.7 | **7.5** | 80% |
| `closure.connect` | ... given to `:Connect` or `:Once` | 10.0 | 3.3 | 2.6 | 2.6 | **4.6** | 61% |
| `closure.spawn` | ... given to `task.spawn`, `defer`, `delay`, `coroutine.wrap` | 3.3 | 1.0 | 1.6 | 1.1 | **1.7** | 54% |
| `closure.pcall` | ... given to `pcall` | 1.9 | 0.8 | 0.5 | 1.9 | **1.3** | 47% |
| `closure.arg` | ... given to any other call | 4.3 | 7.0 | 8.0 | 8.0 | **6.8** | 73% |
| `closure.table_field` | ... as a table's field: `{ f = function() end }` | 3.1 | 7.7 | 3.8 | 6.0 | **5.1** | 67% |
| `closure.assign_field` | ... set on a field: `M.f = function() end` | 8.6 | 1.8 | 6.3 | 2.3 | **4.8** | 43% |
| `closure.return` | ... returned | 1.4 | 3.8 | 8.0 | 1.7 | **3.7** | 64% |
| `closure.local` | `local f = function() end` | 0.7 | 0.6 | 0.1 | 0.4 | **0.4** | 26% |
| `return` | `return`, every kind | 64.4 | 82.7 | 85.8 | 74.1 | **76.7** | 100% |
| `return.one` | `return v` | 47.6 | 69.5 | 74.7 | 63.1 | **63.7** | 100% |
| `return.several` | `return a, b` | 6.4 | 5.8 | 4.0 | 3.9 | **5.0** | 73% |
| `return.nothing` | `return` alone | 10.3 | 7.4 | 7.1 | 7.0 | **8.0** | 86% |
| `return.table` | `return { ... }` | 2.6 | 4.2 | 3.3 | 6.3 | **4.1** | 84% |
| `varargs` | `...` as a value | 2.3 | 5.2 | 7.9 | 2.5 | **4.5** | 69% |

## Control flow

| Form | Luau | games | libraries | frameworks | tools | all | projects |
|---|---|---:|---:|---:|---:|---:|---:|
| `if` | `if c then` | 81.2 | 72.4 | 68.0 | 67.7 | **72.3** | 100% |
| `if.elseif` | `elseif c then` | 7.8 | 9.6 | 7.2 | 9.9 | **8.6** | 89% |
| `if.else` | `else` | 10.2 | 11.5 | 9.1 | 8.9 | **9.9** | 96% |
| `if.guard_return` | `if c then return v end` | 10.3 | 11.4 | 11.1 | 13.0 | **11.4** | 95% |
| `if.guard_return_nothing` | `if c then return end` | 7.3 | 4.8 | 5.0 | 4.1 | **5.3** | 80% |
| `if.guard_continue` | `if c then continue end` | 0.6 | 1.5 | 5.4 | 1.4 | **2.2** | 56% |
| `if.guard_break` | `if c then break end` | 0.2 | 0.6 | 0.5 | 0.8 | **0.5** | 46% |
| `if.not_x_then_x_=` | `if not x then x = v end` | 0.4 | 0.6 | 0.8 | 0.4 | **0.5** | 41% |
| `cond.compare` | a condition that compares: `a > b`, `a == b` | 28.9 | 31.8 | 26.6 | 29.5 | **29.2** | 99% |
| `cond.truthy` | `if x then`, x a name or field | 20.7 | 17.1 | 18.3 | 14.6 | **17.7** | 95% |
| `cond.and_or` | a condition joined with `and` or `or` | 16.3 | 12.3 | 9.2 | 14.7 | **13.1** | 96% |
| `cond.not_truthy` | `if not x then` | 9.4 | 9.1 | 10.2 | 8.9 | **9.4** | 93% |
| `cond.nil_compare` | `if x ~= nil then`, `== nil` | 5.8 | 7.0 | 5.1 | 4.4 | **5.6** | 82% |
| `cond.call` | `if f(x) then` | 6.2 | 4.2 | 4.8 | 5.1 | **5.1** | 84% |
| `cond.not_call` | `if not f(x) then` | 3.4 | 2.1 | 2.8 | 2.3 | **2.6** | 70% |
| `if_expr` | `if c then a else b` as a value | 4.2 | 6.1 | 5.5 | 8.1 | **6.0** | 73% |
| `for.in` | `for ... in ... do` | 17.8 | 15.5 | 20.3 | 16.2 | **17.4** | 99% |
| `for.in.plain` | `for k, v in t do` | 6.1 | 8.6 | 14.0 | 10.3 | **9.7** | 79% |
| `for.in.pairs` | `for k, v in pairs(t) do` | 5.7 | 2.6 | 1.6 | 1.6 | **2.9** | 42% |
| `for.in.ipairs` | `for i, v in ipairs(t) do` | 4.0 | 2.0 | 1.4 | 1.8 | **2.3** | 39% |
| `for.in.plain_call` | `for _, c in x:GetChildren() do` | 1.2 | 0.5 | 1.3 | 0.9 | **1.0** | 36% |
| `for.in.other_call` | `for ... in f(x) do`, another call | 0.7 | 1.1 | 1.7 | 1.4 | **1.2** | 52% |
| `for.in.next` | `for k, v in next, t do` | 0.1 | 0.5 | 0.3 | 0.1 | **0.2** | 9% |
| `for.in.string_iter` | `for w in string.gmatch(s, p) do` | 0.0 | 0.1 | 0.0 | 0.3 | **0.1** | 16% |
| `for.in.value_only` | two names, and the body reads only the second | 11.9 | 7.9 | 11.9 | 10.3 | **10.5** | 95% |
| `for.in.key_and_value` | two names, and the body reads both | 4.7 | 5.5 | 5.6 | 4.4 | **5.0** | 90% |
| `for.in.key_only` | two names, and the body reads only the first | 0.2 | 0.3 | 0.5 | 0.2 | **0.3** | 25% |
| `for.in.one_name` | one name | 0.9 | 1.6 | 2.0 | 1.3 | **1.5** | 63% |
| `for.in.underscore_key` | the first name is `_` | 10.5 | 7.6 | 12.1 | 9.9 | **10.0** | 94% |
| `for.count` | `for i = a, b do` | 3.3 | 5.6 | 5.0 | 3.6 | **4.4** | 82% |
| `for.count_from_1` | `for i = 1, n do` | 2.1 | 3.4 | 3.2 | 2.2 | **2.7** | 73% |
| `for.count_to_len` | `for i = 1, #t do` | 0.3 | 1.0 | 1.0 | 0.8 | **0.8** | 47% |
| `for.count_step` | `for i = a, b, step do` | 0.3 | 0.8 | 0.8 | 0.4 | **0.6** | 50% |
| `while` | `while c do` | 2.8 | 2.6 | 2.5 | 2.8 | **2.7** | 76% |
| `while.true` | `while true do` | 0.7 | 0.5 | 0.2 | 0.5 | **0.5** | 45% |
| `repeat` | `repeat ... until c` | 0.2 | 0.3 | 0.1 | 0.3 | **0.2** | 26% |
| `break` | `break` | 1.0 | 1.5 | 1.1 | 2.2 | **1.5** | 70% |
| `continue` | `continue` | 0.8 | 2.3 | 6.6 | 2.5 | **3.0** | 63% |
| `do_block` | `do ... end` | 0.4 | 1.2 | 0.7 | 0.8 | **0.8** | 35% |

## Tables

| Form | Luau | games | libraries | frameworks | tools | all | projects |
|---|---|---:|---:|---:|---:|---:|---:|
| `table` | `{ ... }`, every table made | 63.2 | 53.9 | 54.3 | 69.6 | **60.2** | 100% |
| `table.empty` | `{}` | 21.1 | 21.2 | 27.5 | 21.9 | **22.9** | 100% |
| `table.list` | `{a, b, c}` | 10.9 | 7.6 | 5.2 | 10.4 | **8.5** | 87% |
| `table.record` | `{x = 1, y = 2}` | 29.4 | 22.1 | 20.1 | 33.5 | **26.3** | 99% |
| `table.record.fields` | a field in such a table | 94.4 | 79.0 | 66.0 | 110 | **87.2** | 99% |
| `table.record.as_value` | ... given to a call | 15.0 | 9.6 | 9.2 | 16.1 | **12.5** | 89% |
| `table.record.same_name` | `{x = x}`: a field set from a local of its own name | 4.6 | 11.3 | 13.5 | 12.0 | **10.3** | 82% |
| `table.items` | an item in a list | 136 | 116 | 86.5 | 163 | **125** | 100% |
| `table.keyed` | `{[k] = v}` | 0.9 | 2.0 | 0.5 | 1.9 | **1.3** | 57% |
| `table.keyed.strings` | `{["a b"] = v}`, keys all strings | 0.3 | 1.4 | 0.2 | 1.4 | **0.8** | 38% |
| `table.mixed` | items and keys in one table | 0.9 | 1.0 | 1.0 | 1.9 | **1.2** | 29% |

## Operators and small values

| Form | Luau | games | libraries | frameworks | tools | all | projects |
|---|---|---:|---:|---:|---:|---:|---:|
| `string` | a string | 196 | 120 | 97.8 | 196 | **152** | 100% |
| `interp` | `` `x is {x}` `` | 5.6 | 8.2 | 11.9 | 16.4 | **10.5** | 66% |
| `concat_chain` | `a .. b .. c`, one chain | 8.6 | 5.4 | 3.7 | 9.6 | **6.8** | 74% |
| `number.whole` | `3` | 256 | 143 | 77.0 | 168 | **161** | 100% |
| `number.point` | `0.5`, `1e3` | 32.1 | 11.6 | 3.5 | 12.4 | **14.9** | 66% |
| `nil` | `nil` | 23.5 | 27.9 | 26.6 | 24.9 | **25.7** | 98% |
| `bool` | `true`, `false` | 52.1 | 32.3 | 25.4 | 36.3 | **36.5** | 98% |
| `op.==` | `==` | 35.1 | 39.2 | 36.6 | 41.2 | **38.0** | 99% |
| `op.~=` | `~=` | 12.1 | 15.4 | 13.9 | 15.0 | **14.1** | 96% |
| `op.nil_compare` | `x == nil`, `x ~= nil` | 8.8 | 11.7 | 10.9 | 9.9 | **10.3** | 90% |
| `op.type_check` | `typeof(x) == "Instance"`, `type(x) == "table"` | 5.1 | 10.4 | 13.3 | 7.6 | **9.1** | 87% |
| `op.<` | `<` | 4.3 | 5.3 | 2.2 | 3.6 | **3.9** | 81% |
| `op.<=` | `<=` | 2.4 | 2.6 | 2.1 | 2.1 | **2.3** | 68% |
| `op.>` | `>` | 7.0 | 6.6 | 5.7 | 6.3 | **6.4** | 90% |
| `op.>=` | `>=` | 3.5 | 2.8 | 1.5 | 1.7 | **2.4** | 71% |
| `op.and` | `and` | 24.5 | 17.3 | 12.9 | 18.7 | **18.3** | 97% |
| `op.or` | `or` | 25.4 | 19.8 | 12.7 | 21.1 | **19.7** | 98% |
| `or.default` | `x or v`, v a literal, table or function | 8.8 | 5.1 | 2.6 | 5.2 | **5.4** | 83% |
| `or.ternary` | `c and a or b` | 4.9 | 2.9 | 1.5 | 2.7 | **3.0** | 57% |
| `op.not` | `not` | 20.4 | 16.6 | 18.5 | 18.0 | **18.4** | 97% |
| `op.+` | `+` | 21.0 | 24.6 | 10.9 | 15.2 | **17.9** | 89% |
| `op.-` | `-` | 10.7 | 14.9 | 5.5 | 9.6 | **10.2** | 88% |
| `op.*` | `*` | 20.8 | 22.0 | 6.9 | 8.8 | **14.6** | 73% |
| `op./` | `/` | 8.0 | 6.5 | 2.4 | 4.5 | **5.3** | 70% |
| `op.//` | `//` | 0.0 | 0.9 | 0.3 | 0.5 | **0.4** | 25% |
| `op.%` | `%` | 1.7 | 2.1 | 0.6 | 1.4 | **1.5** | 51% |
| `op.^` | `^` | 0.8 | 1.8 | 0.6 | 0.4 | **0.9** | 39% |
| `op.neg` | `-x` | 11.9 | 5.9 | 3.3 | 6.0 | **6.8** | 76% |
| `op...` | `..` | 13.3 | 9.0 | 6.0 | 15.3 | **10.9** | 74% |
| `op.#` | `#t` | 7.5 | 9.3 | 12.4 | 13.1 | **10.6** | 92% |
| `parens` | `(a + b)` | 19.5 | 19.0 | 10.0 | 15.1 | **15.9** | 95% |

## Types

| Form | Luau | games | libraries | frameworks | tools | all | projects |
|---|---|---:|---:|---:|---:|---:|---:|
| `type_alias` | `type T = ...` | 3.8 | 15.6 | 24.0 | 14.5 | **14.5** | 84% |
| `type_alias.export` | `export type T = ...` | 2.6 | 10.6 | 14.3 | 10.2 | **9.4** | 80% |
| `cast` | `x :: T` | 10.3 | 18.3 | 21.1 | 15.2 | **16.2** | 82% |

## Methods called most (`x:Name(...)`)

| Call | games | libraries | frameworks | tools | all |
|---|---:|---:|---:|---:|---:|
| `:GetService` | 15.9 | 3.7 | 4.0 | 4.0 | **6.9** |
| `:Connect` | 10.7 | 4.0 | 3.8 | 3.2 | **5.4** |
| `:WaitForChild` | 8.9 | 2.3 | 0.8 | 0.6 | **3.1** |
| `:FindFirstChild` | 8.6 | 1.6 | 0.6 | 1.3 | **3.0** |
| `:IsA` | 4.5 | 1.8 | 1.9 | 2.4 | **2.6** |
| `:Destroy` | 3.4 | 1.5 | 1.9 | 1.5 | **2.0** |
| `:format` | 0.8 | 1.0 | 0.5 | 2.7 | **1.3** |
| `:connect` | 4.5 | 0.3 | 0.1 | 0.1 | **1.2** |
| `:Fire` | 1.3 | 1.4 | 1.7 | 0.4 | **1.2** |
| `:Disconnect` | 1.4 | 1.3 | 0.8 | 0.9 | **1.1** |
| `:set` | 1.0 | 0.7 | 1.5 | 0.9 | **1.0** |
| `:GetAttribute` | 2.2 | 0.6 | 0.3 | 0.7 | **1.0** |
| `:GetChildren` | 2.0 | 0.4 | 0.7 | 0.7 | **1.0** |
| `:get` | 1.6 | 0.8 | 0.4 | 0.9 | **0.9** |
| `:Play` | 2.9 | 0.3 | 0.1 | 0.1 | **0.9** |
| `:SetAttribute` | 1.8 | 0.3 | 0.3 | 1.0 | **0.8** |
| `:Clone` | 1.9 | 0.3 | 0.2 | 0.4 | **0.7** |
| `:FireClient` | 1.9 | 0.5 | 0.3 | 0.0 | **0.7** |
| `:gsub` | 0.2 | 0.7 | 0.4 | 1.2 | **0.6** |
| `:sub` | 0.3 | 0.4 | 0.4 | 1.2 | **0.6** |
| `:match` | 0.1 | 0.3 | 0.4 | 1.4 | **0.5** |
| `:GetDescendants` | 0.6 | 0.2 | 0.7 | 0.5 | **0.5** |
| `:GetPlayers` | 1.1 | 0.3 | 0.3 | 0.1 | **0.5** |
| `:add` | 0.8 | 0.2 | 0.6 | 0.2 | **0.5** |
| `:GetFullName` | 0.3 | 0.3 | 0.7 | 0.6 | **0.5** |
| `:Add` | 0.1 | 0.3 | 1.0 | 0.4 | **0.5** |
| `:IsServer` | 0.3 | 0.5 | 0.9 | 0.1 | **0.4** |
| `:andThen` | 0.3 | 0.4 | 0.8 | 0.2 | **0.4** |
| `:IsDescendantOf` | 1.0 | 0.2 | 0.1 | 0.3 | **0.4** |
| `:FireServer` | 0.9 | 0.2 | 0.3 | 0.1 | **0.4** |
| `:GetPropertyChangedSignal` | 0.7 | 0.4 | 0.1 | 0.3 | **0.4** |
| `:Create` | 1.1 | 0.2 | 0.0 | 0.1 | **0.4** |
| `:IsClient` | 0.2 | 0.3 | 0.8 | 0.1 | **0.3** |
| `:Wait` | 0.6 | 0.3 | 0.2 | 0.2 | **0.3** |
| `:FindFirstChildOfClass` | 0.7 | 0.1 | 0.2 | 0.2 | **0.3** |
| `:lower` | 0.4 | 0.2 | 0.1 | 0.5 | **0.3** |
| `:extend` | 0.7 | 0.1 | 0.1 | 0.1 | **0.3** |
| `:GiveTask` | 0.1 | 0.1 | 0.5 | 0.3 | **0.3** |
| `:NextNumber` | 0.6 | 0.1 | 0.1 | 0.2 | **0.2** |
| `:findFirstChild` | 1.0 | 0.0 | 0.0 | 0.0 | **0.2** |

## Library and data type calls called most

| Call | games | libraries | frameworks | tools | all |
|---|---:|---:|---:|---:|---:|
| `table.insert` | 5.1 | 6.9 | 8.7 | 11.1 | **8.0** |
| `Instance.new` | 10.7 | 2.7 | 1.8 | 4.7 | **4.9** |
| `Vector3.new` | 10.0 | 1.5 | 0.8 | 2.9 | **3.8** |
| `Color3.fromRGB` | 10.6 | 1.2 | 0.2 | 2.8 | **3.7** |
| `UDim2.new` | 7.3 | 1.8 | 0.6 | 3.5 | **3.3** |
| `UDim2.fromOffset` | 5.1 | 1.2 | 0.2 | 2.1 | **2.2** |
| `Vector2.new` | 3.3 | 2.0 | 0.7 | 1.8 | **2.0** |
| `UDim.new` | 2.2 | 1.3 | 0.6 | 3.6 | **1.9** |
| `string.format` | 0.8 | 2.0 | 0.9 | 3.7 | **1.8** |
| `UDim2.fromScale` | 2.9 | 1.3 | 0.2 | 2.4 | **1.7** |
| `task.spawn` | 2.0 | 1.3 | 2.6 | 0.8 | **1.7** |
| `table.freeze` | 0.9 | 2.0 | 2.5 | 1.3 | **1.7** |
| `Color3.new` | 3.7 | 0.8 | 0.2 | 0.7 | **1.4** |
| `os.clock` | 1.5 | 1.1 | 1.2 | 1.2 | **1.3** |
| `bit32.band` | 2.9 | 1.2 | 0.3 | 0.5 | **1.2** |
| `math.floor` | 2.2 | 0.9 | 0.8 | 1.0 | **1.2** |
| `CFrame.new` | 2.6 | 0.9 | 0.2 | 1.1 | **1.2** |
| `table.concat` | 0.7 | 0.8 | 0.8 | 2.2 | **1.1** |
| `table.create` | 0.9 | 1.6 | 1.5 | 0.4 | **1.1** |
| `table.remove` | 1.0 | 1.3 | 1.0 | 0.7 | **1.0** |
| `math.rad` | 0.6 | 0.8 | 2.2 | 0.3 | **1.0** |
| `task.wait` | 1.7 | 0.7 | 0.4 | 1.1 | **1.0** |
| `math.max` | 1.3 | 1.1 | 0.4 | 1.0 | **0.9** |
| `table.clear` | 0.6 | 1.3 | 1.2 | 0.5 | **0.9** |
| `table.find` | 0.9 | 1.0 | 1.1 | 0.6 | **0.9** |
| `string.sub` | 0.2 | 0.7 | 0.2 | 2.3 | **0.9** |
| `math.random` | 2.0 | 0.5 | 0.2 | 0.3 | **0.8** |
| `buffer.writeu8` | 0.6 | 0.8 | 0.9 | 0.7 | **0.7** |
| `CFrame.Angles` | 1.1 | 0.5 | 1.2 | 0.2 | **0.7** |
| `table.unpack` | 1.1 | 0.7 | 0.9 | 0.3 | **0.7** |
| `math.min` | 0.9 | 0.8 | 0.6 | 0.6 | **0.7** |
| `table.clone` | 0.4 | 1.0 | 0.7 | 0.7 | **0.7** |
| `buffer.readu8` | 0.4 | 1.0 | 0.3 | 1.0 | **0.7** |
| `buffer.create` | 0.6 | 0.9 | 0.4 | 0.5 | **0.6** |
| `math.clamp` | 1.2 | 0.6 | 0.2 | 0.5 | **0.6** |
| `math.abs` | 0.7 | 0.9 | 0.1 | 0.5 | **0.6** |
| `string.gsub` | 0.1 | 0.5 | 0.3 | 1.2 | **0.5** |
| `debug.traceback` | 0.1 | 0.6 | 1.1 | 0.3 | **0.5** |
| `task.defer` | 0.4 | 0.6 | 0.8 | 0.2 | **0.5** |
| `table.sort` | 0.2 | 0.5 | 0.7 | 0.6 | **0.5** |

## Globals called most

| Call | games | libraries | frameworks | tools | all |
|---|---:|---:|---:|---:|---:|
| `require()` | 26.0 | 23.4 | 18.1 | 22.2 | **22.4** |
| `type()` | 1.8 | 6.0 | 9.4 | 5.8 | **5.8** |
| `assert()` | 3.2 | 5.5 | 9.6 | 4.4 | **5.7** |
| `typeof()` | 3.6 | 5.9 | 7.6 | 3.6 | **5.2** |
| `error()` | 2.4 | 6.0 | 4.4 | 5.9 | **4.7** |
| `print()` | 4.4 | 1.5 | 1.7 | 8.0 | **3.9** |
| `tostring()` | 2.5 | 3.1 | 2.6 | 5.4 | **3.4** |
| `pairs()` | 5.7 | 2.6 | 1.6 | 1.6 | **2.9** |
| `setmetatable()` | 1.4 | 3.1 | 3.4 | 1.6 | **2.4** |
| `ipairs()` | 4.0 | 2.0 | 1.4 | 1.8 | **2.3** |
| `pcall()` | 2.2 | 1.6 | 1.6 | 3.6 | **2.2** |
| `warn()` | 2.2 | 1.9 | 1.4 | 1.4 | **1.8** |
| `tonumber()` | 0.9 | 0.7 | 0.2 | 1.6 | **0.9** |
| `getmetatable()` | 0.2 | 0.9 | 1.4 | 0.2 | **0.7** |
| `wait()` | 2.5 | 0.1 | 0.0 | 0.0 | **0.6** |
| `unpack()` | 0.1 | 0.6 | 1.1 | 0.6 | **0.6** |
| `select()` | 0.4 | 0.8 | 0.8 | 0.3 | **0.6** |
| `next()` | 0.3 | 0.6 | 0.9 | 0.4 | **0.5** |
| `rawget()` | 0.0 | 0.6 | 0.4 | 0.5 | **0.4** |
| `tick()` | 0.8 | 0.3 | 0.0 | 0.3 | **0.3** |
| `newproxy()` | 0.2 | 0.2 | 0.7 | 0.0 | **0.3** |
| `xpcall()` | 0.1 | 0.2 | 0.4 | 0.2 | **0.2** |
| `push_args()` | 0.0 | 0.0 | 0.0 | 0.8 | **0.2** |
| `spawn()` | 0.7 | 0.0 | 0.0 | 0.1 | **0.2** |
| `get_args()` | 0.0 | 0.0 | 0.0 | 0.6 | **0.2** |

## roblox-ts

The 115 roblox-ts projects with at least 300 lines, tools left out, per 1,000 lines, and the share of them that write each form.

| Form | TypeScript | roblox-ts | projects |
|---|---|---:|---:|
| `call` | every call | 270 | 100% |
| `call.method` | `obj.m(...)` | 167 | 100% |
| `call.method.this` | `this.m(...)` | 21.1 | 74% |
| `call.plain` | `f(...)` | 89.1 | 97% |
| `call.library` | `math.floor(x)` | 11.1 | 84% |
| `new` | `new X(...)` | 32.3 | 99% |
| `call.one_record` | `f({ a: 1 })` | 4.6 | 63% |
| `call.optional` | `f?.()` | 0.9 | 27% |
| `field` | `a.b` | 250 | 99% |
| `field.this` | `this.x` | 111 | 81% |
| `index` | `t[k]` | 34.9 | 91% |
| `optional_chain` | `a?.b` | 5.7 | 74% |
| `non_null` | `x!` | 6.9 | 64% |
| `cast` | `x as T` | 26.8 | 90% |
| `const` | `const x = v` | 88.3 | 98% |
| `let` | `let x = v` | 11.8 | 96% |
| `local.no_value` | `let x;` | 2.3 | 59% |
| `destructure.array` | `const [a, b] = ...` | 3.8 | 67% |
| `destructure.object` | `const { a, b } = ...` | 2.0 | 47% |
| `assign` | `x = v` | 56.8 | 99% |
| `assign.field` | `a.b = v` | 17.9 | 86% |
| `assign.field.this` | `this.x = v` | 17.5 | 74% |
| `compound` | `x += v` | 4.0 | 63% |
| `op.++` | `i++` | 4.4 | 71% |
| `op.--` | `i--` | 0.4 | 29% |
| `function` | every function | 104 | 100% |
| `fn.declaration` | `function f()` | 22.9 | 88% |
| `fn.method` | a method in a class | 37.8 | 83% |
| `fn.constructor` | `constructor()` | 4.5 | 79% |
| `class` | `class C` | 5.9 | 81% |
| `interface` | `interface I` | 6.2 | 77% |
| `type_alias` | `type T = ...` | 9.4 | 87% |
| `enum` | `enum E` | 1.0 | 40% |
| `decorator` | `@Decorator()` | 0.4 | 8% |
| `closure` | `(x) => ...`, `function () {}` as a value | 38.6 | 99% |
| `closure.one_value` | `(x) => x.y` | 15.8 | 96% |
| `closure.connect` | ... given to `.Connect` | 3.7 | 63% |
| `closure.arg` | ... given to any other call | 21.2 | 97% |
| `fn.generic` | `f<T>()` | 11.7 | 77% |
| `return` | `return` | 75.6 | 100% |
| `if` | `if (c)` | 60.8 | 99% |
| `if.elseif` | `else if` | 5.6 | 67% |
| `if.else` | `else` | 7.3 | 88% |
| `if.guard_return` | `if (c) return v;` | 11.8 | 92% |
| `if.guard_return_nothing` | `if (c) return;` | 7.4 | 83% |
| `if.guard_continue` | `if (c) continue;` | 1.9 | 51% |
| `if_expr` | `c ? a : b` | 10.1 | 88% |
| `switch` | `switch` | 0.3 | 29% |
| `for.of` | `for (const x of xs)` | 10.9 | 86% |
| `for.of.pair` | `for (const [k, v] of m)` | 3.8 | 70% |
| `for.of.one_name` | `for (const x of xs)` | 6.9 | 78% |
| `for.of.pairs` | `for (const [k, v] of pairs(t))` | 1.3 | 41% |
| `for.classic` | `for (let i = 0; i < n; i++)` | 2.4 | 52% |
| `while` | `while (c)` | 2.0 | 57% |
| `while.true` | `while (true)` | 0.3 | 19% |
| `table` | an object or array made | 43.3 | 97% |
| `table.empty` | `{}` | 3.3 | 68% |
| `table.empty_list` | `[]` | 7.1 | 82% |
| `table.list` | `[a, b]` | 12.4 | 83% |
| `table.record` | `{ a: 1 }` | 20.5 | 90% |
| `table.record.shorthand` | `{ a, b }` | 4.0 | 62% |
| `table.record.spread` | `{ ...o }` | 1.6 | 45% |
| `string` | a string | 157 | 100% |
| `interp` | `` `x is ${x}` `` | 9.7 | 81% |
| `concat` | `"a" + b` | 1.4 | 30% |
| `op.===` | `===` | 26.7 | 97% |
| `op.!==` | `!==` | 12.7 | 96% |
| `op.nil_compare` | `x === undefined` | 13.8 | 94% |
| `op.&&` | `&&` | 11.7 | 92% |
| `op.||` | `||` | 7.9 | 83% |
| `op.??` | `??` | 5.7 | 74% |
| `or.default` | `x ?? v`, `x || v`, v a literal | 3.5 | 67% |
| `op.not` | `!x` | 16.9 | 96% |

Methods called most in roblox-ts: `.size` 9.0, `.push` 7.6, `.get` 7.2, `.set` 5.1, `.Connect` 4.5, `.add` 4.1, `.forEach` 3.7, `.has` 2.9, `.delete` 2.6, `.map` 2.4, `.fromRGB` 2.2, `.Fire` 2.1, `.sub` 2.0, `.Destroy` 1.8, `.mul` 1.7, `.IsA` 1.7, `.Disconnect` 1.6, `.clear` 1.5, `.FindFirstChild` 1.2, `.setName` 1.1, `.setLayoutRating` 1.1, `.setColor` 1.1, `.setClass` 1.1, `.join` 1.1, `.setImage` 1.1.
