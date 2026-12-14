# Screens: every UI library in the collection that answers pain 40

Read on 2026-12-14 for game 6, the screens. Pain 40: "Interface code is long chains of `Instance.new` and property sets, or a library such as React or Fusion. Keeping the screen in step with the game's state is done by hand." In games it is the first pain by code (37.7 lines in every 1,000) and by fixes (119 of 1,043, research/pains/ranking.md). Every library in the collected projects (carried/research/real-code/) whose purpose is building screens or holding the state they show is here, at the commit or version read. Libraries that only wrap one of these (typings, component sets, hooks) are named with what they add. The choice it led to is in decisions.md, 2026-12-14, "An Instance's children go in a block after it", "A property follows what its value reads" and the entries after them.

## How each one writes a screen, and keeps it in step

| Library | A tree is written as | State is | A change reaches the screen by | Lists of children |
|---|---|---|---|---|
| react-lua (jsdotlua `df4b407`), Roblox's port of React 17 | `React.createElement("TextLabel", props, children)`, a description rebuilt on each render | `useState`, props, context | re-running the component, diffing the new description against the old, setting what differs | keyed children, diffed |
| Fusion (dphfox `2790f7b`), and forks Dionysusnu `2c6b8ac`, `@rbxts/hotfusion` 0.3.0 | `scope:New "TextLabel" { Text = x, [Children] = {...} }`, made once | `scope:Value(v)`, `scope:Computed(fn)` | a graph: a change marks dependents invalid, and eager observers re-evaluate in creation order; a bound property is set again | `ForValues`, `ForPairs`, `ForKeys`, which reuse items by key |
| Vide (centau `62d6750`) | `create "TextLabel" { Text = fn, ... }`, made once | `source(v)`, `derive(fn)` | a function as a property value is an implicit effect: it re-runs when a source it read changes, and sets the property | `indexes`, `values`, `show`, `switch` |
| Seam (MiaGobble `bc45faa`) | `New "TextLabel" { ... }`, made once | `Value`, `Computed`, springs and tweens | each state's own Changed signal; `Batch` for many at once | `ForValues`-style helpers |
| Iris (SirMallard `1043909`, fork Michael-48 `bcb23d3`) | `Iris.Window({...}) ... Iris.End()`, called every frame | widget state kept by Iris, keyed by the calling line | immediate mode: the whole UI function runs each frame, and Iris keeps or makes widgets by ID | a loop in the frame's code |
| Plasma (Ukendio `f6cf72b`) | widget calls each frame | `useState`, keyed by the calling file and line | immediate mode, as Iris | a loop |
| Charm (littensy `af4eb52`) | — (state only) | `atom(v)`, `computed` | `subscribe` and `effect` callbacks | — |
| Reflex (littensy `935f3e4`) | — (state only) | a producer: one table, changed by actions | `producer:subscribe(selector, listener)` after a flush | — |
| ReactiveTable (Elentium `cd2acdd`) | — (state only) | a proxy table | `Changed` and `New` signals on each key set | — |

Libraries that wrap one of these: OnyxUI (ImAvafe `978b53c`), components for Fusion; `@rbxts/fusion-3.0` (KyleHercegg `c2c2210`), typings for Fusion; `@rbxts/ezui-core` 0.1.0, a small builder over `Instance.new`; and in the npm list, hooks (pretty-react-hooks, rbx-roact-hooks), routers, springs (Flipper, roact-spring, ripple-style motion), and Roact bindings for Rodux and Reflex. ShellUI (zayddd666 `a76d5d1`) is a few TypeScript widgets. `areshaistg/component` is CollectionService tags, not screens. Not libraries for game code: r-interface (Anime-Vanguards `b1412ca`, GPL, so only counted), which renders Roblox UI off Roblox from Vide, React and Fusion stories and so bears on pain 28; and filiptibell/roblox-ui, an editor extension.

What each says, at its source:

- react-lua is React's own code: "ROBLOX upstream: https://github.com/facebook/react/..." heads each file, 47,470 lines of Luau without tests and devtools. Its scheduler yields every `yieldInterval = 5` ms ([SchedulerHostConfig.default.luau#L65](https://github.com/jsdotlua/react-lua/blob/df4b407/modules/scheduler/src/forks/SchedulerHostConfig.default.luau#L65)).
- Fusion re-evaluates eager objects in creation order, "If objects are not executed in order of creations, then dynamic graphs may experience 'glitches'" ([Graph/change.luau#L69](https://github.com/dphfox/Fusion/blob/2790f7b6272bdf7cd0bbfee259a2f9d79ea20810/src/Graph/change.luau#L69)). A property given a state object is bound with an Observer (`bindProperty`, [Instances/applyInstanceProps.luau#L74](https://github.com/dphfox/Fusion/blob/2790f7b6272bdf7cd0bbfee259a2f9d79ea20810/src/Instances/applyInstanceProps.luau#L74)). `[Children]` rescans its value on each change, parenting new instances and unparenting the rest ([Instances/Children.luau#L44](https://github.com/dphfox/Fusion/blob/2790f7b6272bdf7cd0bbfee259a2f9d79ea20810/src/Instances/Children.luau#L44)). Every call takes the scope first, so cleanup is explicit.
- Vide: in `create`'s property table a function is an event handler when the property is an event, and otherwise "create implicit effect for property" ([apply.luau#L92](https://github.com/centau/vide/blob/62d6750b2eb59a9e96c9b2be70fe9059656b123a/src/apply.luau#L92)); the effect sets `instance[property] = source()` ([implicit_effect.luau#L9](https://github.com/centau/vide/blob/62d6750b2eb59a9e96c9b2be70fe9059656b123a/src/implicit_effect.luau#L9)). A number key in the table is a child ([apply.luau#L102](https://github.com/centau/vide/blob/62d6750b2eb59a9e96c9b2be70fe9059656b123a/src/apply.luau#L102)).
- Seam: "states self-sustain and only connect to other states as needed. Internally, this is done through every state's changed signal" (README, "Performance Considerations"), and every state is a metatable.
- Iris keys a widget by the line that called it, read with `debug.info(i, "l")` ([lib/Internal.lua#L807](https://github.com/SirMallard/Iris/blob/1043909/lib/Internal.lua#L807)); Plasma keys state by `file:line` ([src/Runtime.lua#L161](https://github.com/Ukendio/Plasma/blob/f6cf72b/src/Runtime.lua#L161)). Iris is for "visualisation and debugging" tools (README).

## What they agree on, and where they split

All make a screen as a tree written once in code, with children nested inside their parent, where plain Luau is a flat list of `Instance.new` and property sets with `Parent` set by hand. They split on how a change reaches the screen:

- **Re-render and diff** (React): simplest to reason about, a component is a function of its state; the most work per change and the most code (47,000 lines), and every component a closure per render.
- **Fine-grained, at run time** (Fusion, Vide, Seam, Charm): only the properties that read a changed value are set again; each value is an object, each binding a closure or an observer, and the graph is built and torn down at run time with a scope to clean up.
- **Immediate mode** (Iris, Plasma): no state to keep in step, since everything runs every frame; the cost is the whole UI's code each frame, and widgets are found again by line number.

What none can do, being libraries: know at build time which values a property reads. Each finds it at run time, by wrapping the value (Fusion's `Value`, Vide's `source`) or reading it through a function (`use(x)`, `x()`). A compiler can see it in the code.
