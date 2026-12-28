//! Each error's code, and `rivet explain`.
//!
//! An error is shown with its code, `error[no-name]: no name `coin` here`,
//! and `rivet explain no-name` prints the code's page: docs/errors.md's
//! section of that name, built into the compiler. A code is a kind of
//! mistake, named so it reads without the page; one page covers every
//! message of its kind. The code comes from the message's words (`PATTERNS`,
//! the first that fits), so the checker's hundreds of places that say a
//! mistake need no change, and `compiler/tests/explain.rs` fails on any
//! error the tests give that no pattern fits, or any code without a page.

/// Every code, with the line `rivet explain` lists it by.
pub const CODES: &[(&str, &str)] = &[
    ("syntax", "the text can't be read as Rivet"),
    ("no-name", "a name that isn't there"),
    (
        "no-member",
        "a field, method, case or child that isn't there",
    ),
    ("order", "a name used before the line that makes it"),
    ("wrong-type", "a value of one type where another is wanted"),
    ("numbers", "an int that would get a fraction"),
    (
        "same",
        "`==` with a list, map, set or struct just made, which is never the same one",
    ),
    (
        "read-only",
        "a `let`, or a property Roblox only lets you read, set",
    ),
    ("needs-type", "a value whose type Rivet can't tell"),
    (
        "maybe-nil",
        "a value that may be nil, used as if it can't be",
    ),
    ("match", "a `match` that misses a case"),
    (
        "goes",
        "a state machine's place set to a case its case doesn't go to",
    ),
    ("result", "a Result left unread, or `try` misplaced"),
    ("values", "a call given the wrong values"),
    ("generic", "type parameters and traits"),
    ("await", "a call that waits, without `await`"),
    ("flow", "`if`, loops, `break` and `return`"),
    ("event", "events and handlers"),
    ("lifetime", "`until`, `defer` and `Lifetime`"),
    ("side", "the server and the client"),
    (
        "again",
        "a function that runs again, which keeps or reads what doesn't go back",
    ),
    ("private", "a field only its own file reads and sets"),
    ("remote", "what a remote sends and takes"),
    ("synced", "a synced var changed where it can't be"),
    ("save", "what a saved struct can keep"),
    ("player", "player structs"),
    ("leaderboard", "a field on the leaderboard"),
    ("product", "a Robux purchase, `@product`"),
    ("instance", "an Instance's block and its children"),
    ("tag", "tag structs and attributes"),
    ("entity", "`entity struct`, which is a plain struct now"),
    ("input", "input structs and their keys"),
    ("asset", "asset structs, and the files they name"),
    ("screen", "a screen that follows values"),
    ("rich", "rich text's tags, and a `Rich` where a string goes"),
    (
        "text",
        "a game's lines in each language, `text Say in Spanish`",
    ),
    (
        "kinds",
        "a type of its own, `type Coins: int`, mixed with another kind",
    ),
    ("test", "tests and benches"),
    (
        "plugin",
        "a Studio plugin's names used in a game, or a game's in a plugin",
    ),
    ("files", "files, `use`, `pub` and packages"),
    ("twice", "a name or key given twice"),
    ("roblox", "Roblox's API used as Roblox says not to"),
    ("limits", "past what a Luau function can hold"),
    ("planned", "a form that is planned, not built yet"),
];

/// Each message's words, by code, the first that fits. `*` stands for any
/// words, a name or a type.
const PATTERNS: &[(&str, &[&str])] = &[
    ("planned", &["*planned, not built yet*", "*is planned*"]),
    (
        "again",
        &[
            "`*` can go back and run this again, and *",
            "`@again` goes before a field *",
            "`@once` goes before a bool",
        ],
    ),
    (
        "private",
        &[
            "`*` of `*` is private: only *",
            "`*` is made in `*` alone: *",
            "*so it can't be `@private`",
        ],
    ),
    (
        "text",
        &[
            "*a game's lines*",
            "the lines `*`*",
            "the line `*`*",
            "the * line `*`*",
            "the * lines `*`*",
            "Rivet has no language *",
            "a line's name *",
            "the value `*` of a declared line*",
            "the value `*` is named twice in `*`",
            "the type of `*` is written where the lines are declared*",
            "* counts with *, so `count` *",
            "*'s plurals aren't the word with `s` added*",
            "CLDR gives * no short ordinal*",
            "in a * line, `match plural(n)`*",
            "no whole count is `*` in *",
            "a count in * can be *",
            "`pub` goes where the lines *",
            "`pub` goes where lines are declared*",
            "a line of `*` is *",
            "`SentAway` is what a player reads *",
            "`*` doesn't go before a `text` block*",
            "a line is shown in *",
        ],
    ),
    (
        "kinds",
        &[
            "`*` on * and *: one would pass for the other",
            "`*` on two *: an amount is scaled by a plain number*",
            "`*` on * and *: a plain number can't be * by *",
            "a type of its own is made of *",
            "`as` makes *",
        ],
    ),
    (
        "rich",
        &["*rich text*", "a `Rich` *", "`*` is given twice in `<*>`"],
    ),
    (
        "plugin",
        &[
            "* is there only in a Studio plugin",
            "only a Studio plugin may use *",
            "a Studio plugin has no *",
        ],
    ),
    // An event used as Luau uses one, before the Luau names below.
    (
        "event",
        &[
            "`on` says whose event it hears*",
            "`*` is an event, not a property*",
            "an event is heard with `on` in Rivet",
            "a Roblox event is heard with `on` in Rivet*",
        ],
    ),
    (
        "values",
        &[
            "`*` with a block is `*` in Rivet",
            "`*` runs the block written after it",
        ],
    ),
    // Roblox's callbacks whose messages say "in Rivet", before the Luau
    // globals that do too.
    (
        "remote",
        &[
            "Roblox's `OnClientInvoke`*",
            "`@sent` *",
            "`@sent(*",
            "a field takes one `@sent`",
            "how fine a field is sent *",
            "`turn` is how fine a CFrame's turn is sent*",
            "the other side fills in `*` with its default*",
            "`*` is never sent*",
            "`*` can't be sent: *",
        ],
    ),
    ("files", &["Roblox's `OnInvoke`*"]),
    // A Luau global Rivet writes another way, before the words its message
    // shares with others.
    (
        "no-name",
        &[
            "* in Rivet",
            "* in Rivet: *",
            "* in Rivet, *",
            "Rivet has no metatables*",
            "Rivet has no `*`: Luau's function does it",
            "`*` runs the block written after it",
        ],
    ),
    // An operator's method, before the words its messages share with
    // others.
    (
        "values",
        &[
            "`*` takes `self` alone, for `-x`*",
            "`*` takes `self` and one value, the one on its right",
            "`*` is called on * `*`, so it takes `self` first",
            "`*` gives back a value, after `->`",
            "`*` takes exactly the value on its right",
            "`fn *` is a struct's or an enum's operator",
            "`*` is a block, given after the call, so it is the last value",
            "`*` takes no block after its call",
            "this call takes no block after it",
            "the block of `*` is given * value*",
        ],
    ),
    (
        "syntax",
        &[
            "rivet fmt would change what this file means*",
            "a `\"\"\"` string starts on the next line",
            "* binds looser than what comes before it*",
            "`??` takes all of `*",
            "`??` takes all that stands before it, so write its brackets: `*",
            "nothing is read by a number after a `.`",
            "expected *, found *",
            "this `*` is never closed",
            "a `*` is missing here",
            "`*` is not part of Rivet",
            "this `*` closes nothing",
            "this `*` comes where the `*` at byte * needs its closer",
            "this number cannot be read",
            "this number is too large for a Luau number",
            "this string has no closing *",
            "a string over several lines *",
            "unknown escape in a string",
            "this line of a `*",
            "*` in a string is never closed",
            "a line that starts with `.` *",
        ],
    ),
    (
        "order",
        &[
            "* is in *, which runs after this file*",
            "`*` is made further down*",
            "`*` is declared further down*",
            "`*` is set when * runs, which is after this file",
            "main.rivet runs last*",
            "this waits as the game starts*",
        ],
    ),
    (
        "maybe-nil",
        &[
            "expected *, and this is *?",
            "* may be nil*",
            "* may give nil*",
            "* is for a value that may be nil*",
            "* is there already: it was tested*",
            "* holds an Instance, which may be gone*",
            "a field read through `?.` can't be set*",
            "`match` it, or give a value with `??`",
            "a list cannot hold nil*",
            "a set cannot hold nil*",
            "a map cannot hold nil*",
            "a map's entry may be missing*",
            "a `nil` in a tuple needs its type*",
        ],
    ),
    (
        "await",
        &[
            "* is read here, then the line waits, so whatever changes it meanwhile is lost",
            "* can wait, and other code runs meanwhile*",
            "* can wait, so it is only called*",
            "`await` goes before *",
            "* can't wait*",
            "an Instance's children are made all at once, so nothing among them can wait",
            "* is read at once: only a field that holds an Instance can be waited for",
            "* is there already: `as?` found it*",
            "`await * as? *` waits for children*",
        ],
    ),
    (
        "synced",
        &[
            "* is synced from the server*",
            "a synced name*",
            "`*` holds a *, which a player may not have*",
            "every client starts with *",
            "`synced` *",
        ],
    ),
    (
        "side",
        &[
            "* lives on *, and this runs on *",
            "* runs on *, and this runs on *",
            "* can't run on the client: *",
            "* is true on the server alone, and this runs on the client",
            "* is heard on *, and this runs on *",
            "* is saved on the server, and this runs on *",
            "* changes a save, which a server asks for*",
            "* is a * remote, which * calls; this runs on *",
            "* lives on the server, and this runs on the client",
            "* lives on the client, and this runs on the server",
            "*s live on *, and this runs on *",
            "* runs on the server, and this runs on the client",
            "* runs on the client, and this runs on the server",
            "* is heard on the *, and this runs on the *",
            "* is saved on the server, and this runs on the client",
            "* is the server's*",
            "* is a client's copy of its own player's*",
            "* is a server remote, which a client calls; this runs on the server",
            "each player's * is the server's*",
            "* runs on one player's client: name the player first",
            "* is about a character's moves*",
            "*'s actions are made on each player's client*",
            "a client's change to *",
            "`client` *",
        ],
    ),
    (
        "save",
        &[
            "a data store can't keep *",
            "* needs a default: a new player starts with it",
            "`@was*",
            "a saved struct takes one `@was`",
            "`*` is the data store of *",
            "`*` is a new saved struct, and none keeps the saves *",
            "no saved struct keeps the saves *",
            "* can't be copied: a saved struct*",
            "a saved struct's handler is *",
            "`*.trade` takes two players*",
            "`*.save` takes the player*",
            "`*.hold` takes a player, or a user id*",
            "a `saved remote fn` *",
            "`*` goes to the server that has the save*",
            "what `*` gives back comes from the server that has the save*",
            "`*` takes whose save it is*",
            "saving a value struct is planned*",
        ],
    ),
    (
        "leaderboard",
        &[
            "write `*`'s type as *, so the leaderboard knows*",
            "`@leaderboard*",
            "the leaderboard *",
            "a method on the leaderboard*",
        ],
    ),
    (
        "product",
        &[
            "two products are named *",
            "* is a product, which can't wait*",
            "a product*",
            "`@product*",
            "a test can't buy a developer product*",
            "* is a developer product*",
            "a developer product is bought*",
            "Roblox's `ProcessReceipt`*",
        ],
    ),
    (
        "remote",
        &[
            "`@*` goes before a `* remote fn`",
            "a client sends *",
            "a client remote *",
            "a remote *",
            "only a test waits for a client*",
            "`*` gives back a value, so a test asks one player for it*",
            "this holds a *, which the player may not have yet*",
            "a server remote's first value*",
            "Roblox's `OnServerInvoke`*",
            "a client calls `*` without the player*",
            "* packs into at least *",
            "`@limit*",
            "`@latest*",
            "* takes a whole number of *, from 1 to 1,000,000*",
            "`per_second` is a number above 0*",
        ],
    ),
    (
        "input",
        &[
            "a `client input struct` sends the server nothing*",
            "`*` sends each change of its state*",
            "an action's `@limit`*",
            "`per_second` is how many presses*",
            "the game never listens to *, so no client sends it",
            "the game never reads *, so no client sends its state",
            "`.*` is not a key, a button, a trigger or a stick",
            "`.*` is Roblox's own: it *, whatever a game binds",
            "`touch:` is *",
            "* has no action `*`",
            "`.*` is pressed, not tilted*",
            "`looped:` is `true` or `false`",
            "`*:` is a number written out, from * to *",
            "* has no gamepad button*",
            "* has no key on a keyboard*",
            "* doesn't say what a player on a phone uses",
            "* is a stick, and *",
            "`*` is a `Vector2`",
            "* is a `number`, from -1 to 1*",
            "an action *",
            "no action has a touch button*",
            "no player sees a button: *",
            "no action is bound to*",
            "no action the game reads*",
            "* is a name the `InputContext` has already*",
            "a `Vector2` has no touch button*",
            "a key is *",
            "`*` says no keys",
            "`*` is a `client input struct`*",
            "`*` is a `*`: only a `bool` is pressed and released",
            "`@keys*",
            "`*` is the only `Aim` in `*`*",
            "`*` has * `Aim`s, and on touch*",
            "`*` is an `Aim`*",
            "`at:` *",
            "`*` doesn't say how far it reaches*",
            "`*` is a `CFrame`, *",
            "`.Floor` is where the play area is*",
            "`@reach` *",
            "`@track` *",
            "a pose *",
            "`vr:` is *",
            "`*` is sent at most 20 times a second already*",
            "`*` tracks `.*` already",
            "`*` is a head or hand*",
            "a head or hand is where the player has it*",
            "no input struct the server hears tracks*",
        ],
    ),
    (
        "asset",
        &[
            "* is not a path inside the game's folder",
            "Roblox can't take * as a *",
            "a model is a file of the game*",
            "there is no file `*` in *",
            "`*.glb` *",
            "`*.rbxm` *",
            "`*.rbxmx` *",
            "* can't be read: *",
            "* is a `*`, and `*` holds a `*`",
            "* has no `*` in `*`",
            "* has no animation `*`",
            "* has no moment `*`",
            "* is an `@id`, so when its moments come *",
            "* is a model, which nothing plays",
            "`animation:` is *",
            "`version:` is the whole number *",
            "a file Roblox ships has no `version:`",
            "Roblox refused *",
            "Roblox no longer has *",
            "a model has no *",
            "nobody says whose * so *",
            "* can't be in the game: *",
            "* changed since it was uploaded, *",
            "* triangles, and a model of this game may have *",
            "the game's pictures take *",
            "`@file` *",
            "* is an image's id*",
            "* doesn't say which * it is",
            "an asset's id goes in `@id`*",
            "* has no animations to give a character",
            "* is a name an asset struct has already*",
            "an asset *",
            "an animation has no *",
            "a sound has no *",
            "* reads one asset*",
            "* is an asset struct*",
            "* isn't one of a character's moves*",
            "a `*` can't play an animation",
            "* doesn't say which sound it is",
            "`priority:` *",
            "* has no asset `*`",
            "`*`'s `@id` has no id",
            "* is `Moves`, a character's moves, and * is *",
            "* gives a character its moves, and * isn't `Moves`",
            "`Moves` is a character's moves*",
            "`Moves` is already named here",
        ],
    ),
    (
        "player",
        &[
            "a `*` is each player's own*",
            "a player struct *",
            "`*.mine` can't hold *",
            "* is each player's own, made as they join*",
            "* needs a default: each player's starts*",
            "a saved field is kept between visits, so `*` can't go back each life",
            "a field that lasts `until life` is a player's*",
            "a player's field lasts `until life`*",
        ],
    ),
    ("entity", &["`entity struct` is gone*"]),
    (
        "tag",
        &[
            "after the Instance, `*.add` takes fields by name*",
            "a tag struct *",
            "`*` is the tag of *",
            "* is a tag struct: *",
            "an attribute holds *",
            "an attribute's name *",
            "a string attribute *",
            "an Instance's attributes hold *",
            "an Instance has at most * attributes*",
            "* needs a default: an Instance tagged in Studio*",
            "`*.add` takes the Instance first*",
            "* has its own `*`, so a field can't take the name",
        ],
    ),
    (
        "event",
        &["an event *", "this event never ends*", "this event gives *"],
    ),
    (
        "lifetime",
        &[
            "`Lifetime` takes *",
            "`until` *",
            "a `defer` *",
            "`defer` *",
            "* can't leave a `defer`*",
            "a `Lifetime` *",
            "a handler, timer or `spawn` block takes `until`*",
            "`*` lasts until its `until`, and these lines can run more than once*",
            "`*` starts nothing that lasts, so it takes no `until`",
            "`*` is what the call's `until` gave*",
        ],
    ),
    (
        "screen",
        &[
            "this block reads *, so it would be made again*",
            "this reads *, so the block would be made again*",
            "* follows *, so it is worked out again*",
            "this block is made again when *",
            "* follows `*`, so it is worked out again*",
        ],
    ),
    (
        "test",
        &[
            "a `story` *",
            "a `measure` block *",
            "a bench *",
            "the game already has a * named*",
            "a `*` goes at the top level of a file",
            "a `*` is given no values",
            "a `*` needs a name that says *",
            "a `*` takes its name, written out",
            "`*` *, and goes in a `test`",
            "a `*` begins with an empty game by `empty: true`*",
            "`*` is a `test fn`, which only a test calls*",
            "`expect` *",
            "a `test` *",
            "the game already has a test named*",
            "`join` plays a test player*",
            "`crash` *",
            "`outage` *",
            "`join` takes the player's name*",
            "* reads a client remote that sends one value*",
            "a test *",
        ],
    ),
    (
        "result",
        &[
            "a Result's arms are *",
            "this `Ok` holds no value*",
            "this gives back a Result, and nothing looks at it*",
            "a Result can't hold a Result*",
            "this fails with *, and this function's errors are *",
            "a Roblox call fails with its message*",
            "`try` *",
            "`catch` *",
            "`Ok()` holds no value*",
        ],
    ),
    (
        "goes",
        &[
            "`*` can't go from * to *: *",
            "`*` can't go to *: no case of `*` goes there",
        ],
    ),
    (
        "same",
        &[
            "this is always false: * makes a new *, and `*` asks *",
            "this is always true: * makes a new *, and `*` asks *",
            "this is always false: the * written here is a new one, and `*` asks *",
            "this is always true: the * written here is a new one, and `*` asks *",
        ],
    ),
    (
        "match",
        &[
            "* is no case of `*`",
            "* is named as a case, and the value is *",
            "the value is *, not *",
            "a pattern names a case alone*",
            "this `match` misses *",
            "`*` asks which case a `*` is: *",
            "`is` asks only which case it is*",
            "the cases of `*` hold nothing, so `*` compares them",
            "`*` holds nothing to take out*",
            "this takes nothing out of `*`*",
            "a Result is `Ok` or `Err`, each with what it holds",
            "this is always *, so no other value is it",
            "two * values are compared with `match`",
            "two tuples are compared value by value",
            "this is *, so `==` can't compare it here",
        ],
    ),
    (
        "flow",
        &[
            "* needs a loop around it",
            "* needs a body",
            "* would hold nothing: this gives no value",
            "* would never get a value",
            "only a `for` goes over the matches *",
            "* gives its block no values",
            "a `client` block *",
            "* goes at the top level of the file",
            "this function gives no value back",
            "this gives no value*",
            "a list holds values, and this gives none",
            "an `if` that gives a value needs an `else`",
            "`break` *",
            "`continue` *",
            "`return` is for functions and handlers*",
            "`for` *",
            "`enumerate()` walks a list in a `for`*",
            "a place is an int*",
            "no loop named * around this *",
            "a loop around this one is named * already",
            "* is a loop outside this function, *",
            "* gives back *, but its last line gives no value",
            "this value is not used",
        ],
    ),
    (
        "instance",
        &[
            "* goes in the Instance whose block*",
            "this goes in the Instance whose block it is in*",
            "a block after * holds the children*",
            "an Instance's block holds its children*",
            "an Instance made here has the type of its class*",
            "a child is an Instance*",
            "a child with children is*",
            "a type with children is*",
            "* is already a child",
            "* has its own `*`, so no child can be reached*",
            "* is a service: use it by its name*",
        ],
    ),
    (
        "files",
        &[
            "* is a Luau package, used whole",
            "* is a package of this game, not used here",
            "* is declared another way in another file",
            "* of Rivet's own * too, which this game uses*",
            "a file can't use itself",
            "no file `*` here",
            "a value a Luau module's function takes has no default here",
            "`use` *",
            "say what the game uses of `*`",
            "* is not `pub` in *",
            "* is already * in *, which * by its name*",
            "`*` is *'s here already, by a `use` above",
            "a Luau module *",
            "a function of a Luau module *",
            "`*` is already a library *",
            "`pub` *",
            "*.rivet has no `*`",
            "the package `*` has no *",
            "the module `*` has no *",
            "`@game/*` is not in the game's place/ folder*",
            "`@game/*` is a *, and only a ModuleScript is used",
            "`*.*` is not read: *",
            "name this module another way*",
        ],
    ),
    (
        "twice",
        &[
            "* is the remote that sends `*`*",
            "`*` is Roblox's own member of `*`",
            "a method an `impl` adds to `*` starts with a lower case letter*",
            "* is set twice",
            "* writes every case of * again: *",
            "* is named twice after `->`",
            "a field takes one `@*`",
            "* is already a field of *",
            "* is already a method of *",
            "* is already a name in this struct*",
            "* is a key twice in this map",
            "* is given twice",
            "* names `*` once",
            "* is already *",
        ],
    ),
    (
        "generic",
        &[
            "`*(...)` is no type: types it takes go in `[ ]`",
            "* is not a trait: *",
            "a trait's method *",
            "* is a * of *, and * names a method *",
            "* is not the method * names",
            "* is a Roblox class, and only a `tag struct` is one",
            "* takes a `*` that is *, and * is not",
            "* is a trait, not a *",
            "*, and * is a type parameter here",
            "* names itself: a type alias is *",
            "* is given its types where it is named*",
            "* takes * type* in `[]`",
            "* takes no types in `[]`",
            "* is already a type; a type parameter*",
            "`*` would be *, and a type parameter *",
            "* is generic, so it is called, not held",
            "`*` is * from an earlier value, and this is *",
            "* has no types to be given",
            "* can't tell what `*` is here",
            "* can't bound a type parameter yet",
            "an enum can't be an `Iterator`",
        ],
    ),
    (
        "limits",
        &[
            "more than * values are alive here*",
            "this needs * registers*",
            "* upvalues*",
            "*Luau's parser*",
            "*a Luau function*",
        ],
    ),
    (
        "numbers",
        &[
            "* holds *, and this change gives *",
            "this holds *, and this change gives *",
            "* is an int, and this change makes it a number",
            "expected int, and this is number",
            "an int `*` by 0 has no answer",
            "a list's places start at 1*",
        ],
    ),
    ("roblox", &["`*` can be off by up to a second*"]),
    (
        "read-only",
        &[
            "`list[a..b]` is a new list, so it can't be set",
            "* is a value struct, so its fields are fixed once it is made",
            "* can't be copied: a value struct*",
            "* cannot be changed",
            "this cannot be changed",
            "* is a `let`, which never changes",
            "* can be read but not set",
            "`*` is a method, and can't be set",
        ],
    ),
    (
        "needs-type",
        &[
            "`.*` needs to know its enum here*",
            "* needs a type here*",
            "* needs a type to hold nil*",
            "a Result names what it holds and what goes wrong*",
            "an empty * needs its type*",
            "* needs a type: *",
            "* needs its type",
            "a set names what it holds*",
            "a set is made from a list*",
            "a set's values are put in with `add`",
            "a list holds one type*",
        ],
    ),
    (
        "values",
        &[
            "`assert` takes *",
            "a `%` in a pattern says *",
            "a `%` in what `string.gsub` puts in *",
            "this pattern *",
            "`%b` takes *",
            "`%f` takes *",
            "`string.gmatch` looks through the whole text*",
            "* takes one `*`",
            "* needs *, which * no default",
            "making `*` here makes another, without end",
            "* holds no values",
            "* holds one value",
            "* takes its fields by name",
            "a struct's fields are given by their names",
            "* needs no `as` to be *",
            "* takes its value without a name",
            "* takes its values in order, without names",
            "name the field: *",
            "name the property: *",
            "`*` needs *",
            "* takes * value*, and is given *",
            "this takes * value*, and is given *",
            "* holds * value*, and this names *",
            "`*` stands where `*` holds `*`: values without names are taken in order*",
            "* holds * value*, and is given *",
            "this tuple holds * values, and the pattern names *",
            "* takes one value*",
            "* takes no values*",
            "* takes nothing",
            "* goes before `*`: named values*",
            "a value after a named one is named too",
            "* takes any number of values, so it goes last",
            "* takes any number of values, given in order, without its name",
            "* takes any number of values, so it is called, not held",
            "`...` gives a list's values *",
            "a function value's values have no names*",
            "`*` needs `*`*",
            "* has no value named `*`",
            "* holds values: *",
            "* holds no values: *",
            "this value of `*` is `*`, not `*`",
            "this is *, and `(a, b)` takes a tuple apart",
            "this is *, and `*(...)` takes a * apart",
            "a struct's pattern names its fields*",
            "a tuple holds values, and `()` is none",
            "* takes the * first*",
        ],
    ),
    (
        "no-member",
        &[
            "* is another name for the type *, not a value",
            "* is a remote: call it",
            "`Enum.*` is an enum; name one of its items",
            "* is a function: call it",
            "`*` is a method: `*` calls it",
            "who is in a part is a call now*",
            "who can play is a call now*",
            "a player's life is a call now*",
            "`*` is the game's own: its methods go inside it",
            "an `impl` adds methods to a Roblox class, and `*` is none",
            "* holds functions and values; use one*",
            "* is a built-in function: call it",
            "* is a class; make one with *",
            "* is a struct; make one with *",
            "* is an enum; name one of its cases*",
            "* is not a method",
            "* is not a property",
            "* has no value `*`",
            "a line that begins with `.` goes on with the line above it",
            "whether an Instance is a `*` is asked with `as?`, not `as`",
            "`*` is a Roblox service, which needs no `use`: every file has it",
            "an enum item cannot be called",
            "a case is written *",
            "a saved struct has `*`*",
            "* cannot be made this way",
            "* has no field `*`*",
            "* has no method `*`",
            "* has no function `*`",
            "* has no case `*`",
            "* has no child `*`*",
            "* takes no field `*`",
            "* is a field, not a method",
            "* is a child, not a method",
            "* is a child, reached by its name",
            "* is a method: call it*",
            "* is a method of a list: call it*",
            "* is written `*`",
            "every struct has `copy()`*",
            "* is Rivet's own: every case of an enum*",
            "* is every case of *, and isn't called",
            "* has no `cases`: *",
            "* has no `self`, so it is called on the struct's name*",
            "* is called on a *",
            "* cannot be indexed",
            "a list has no method *",
            "a set has no method *",
            "a map has no method *",
            "a map has no places*",
            "`self` *",
            "* has no `*`",
        ],
    ),
    (
        "wrong-type",
        &[
            "`least` looks for the item with the least number, and this gives *",
            "`*` of * is *, and this is *",
            "`*` is given *, not *",
            "a value struct holds *",
            "`*` starts a missing entry at 0*",
            "* compares two moments, and these are *",
            "* compares two numbers or two strings; these are *",
            "expected *, and this is *",
            "this is *, and the value is *",
            "* are never equal",
            "* is never *",
            "* does not work on *",
            "* joins two strings or adds two numbers*",
            "a `{value}` in a string is *",
            "* takes a number, a string or a bool*",
            "* takes a bool, *",
            "* makes one string of a list of strings*",
            "this place wants a function of *",
            "* takes an Instance, and this is *",
            "`as?` from `any` gives *",
            "*, and this is *",
        ],
    ),
    (
        "no-name",
        &[
            "no name `*` here",
            "a default can't read `*`, *",
            "a default can't call `*`, a function of this game",
            "no type `*`",
            "Roblox has no enum `*`",
        ],
    ),
];

/// A message's code, if a pattern fits it.
pub fn of(message: &str) -> Option<&'static str> {
    // A message's first line is what it says; a help may follow on others.
    let line = message.lines().next().unwrap_or("");
    PATTERNS
        .iter()
        .find(|(_, ps)| ps.iter().any(|p| fits(p, line)))
        .map(|(c, _)| *c)
}

/// Whether `text` is `pattern`, each `*` standing for any words.
pub(crate) fn fits(pattern: &str, text: &str) -> bool {
    let parts: Vec<&str> = pattern.split('*').collect();
    let (first, rest) = parts.split_first().unwrap();
    let Some(mut left) = text.strip_prefix(first) else {
        return false;
    };
    let Some((last, middle)) = rest.split_last() else {
        return left.is_empty();
    };
    for part in middle {
        match left.find(part) {
            Some(i) => left = &left[i + part.len()..],
            None => return false,
        }
    }
    left.ends_with(last) && left.len() >= last.len()
}

/// docs/errors.md, whose `## ` sections are the codes' pages.
const PAGES: &str = include_str!("../../docs/errors.md");

/// A code's page, as docs/errors.md has it: its `## ` section, without the
/// heading's link marks.
pub fn page(code: &str) -> Option<String> {
    let head = format!("## `{code}`");
    let start = PAGES
        .lines()
        .position(|l| l == head || l.starts_with(&format!("{head}:")))?;
    let lines: Vec<&str> = PAGES.lines().collect();
    let end = lines[start + 1..]
        .iter()
        .position(|l| l.starts_with("## "))
        .map_or(lines.len(), |e| start + 1 + e);
    // Code is indented, as a terminal shows it, in place of the page's
    // fences, whose language and flags are for the docs' test.
    let mut out = String::new();
    let mut fence = false;
    let mut skip_blank = false;
    for l in &lines[start..end] {
        if l.starts_with("```") {
            fence = !fence;
            skip_blank = !fence;
            continue;
        }
        if skip_blank && l.is_empty() && out.ends_with("\n\n") {
            continue;
        }
        skip_blank = false;
        if fence && !l.is_empty() {
            out.push_str("    ");
        }
        out.push_str(l);
        out.push('\n');
    }
    Some(out.trim_end().to_string() + "\n")
}

/// `rivet explain`: with no code, every code and its line; with one, its
/// page.
pub fn explain(code: Option<&str>) -> Result<String, String> {
    match code {
        None => Ok(CODES
            .iter()
            .map(|(c, line)| format!("{c:<12} {line}\n"))
            .collect::<String>()
            + "\nrivet explain <code> shows one: what it means, the code that gives it, and the fix\n"),
        Some(c) => {
            let c = c.trim_start_matches("error[").trim_end_matches(']');
            if !CODES.iter().any(|(x, _)| *x == c) {
                return Err(format!("no error code `{c}`: `rivet explain` lists them"));
            }
            page(c).ok_or_else(|| format!("`{c}` has no page in docs/errors.md"))
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn patterns_fit_as_written() {
        assert!(fits("no name `*` here", "no name `coin` here"));
        assert!(!fits("no name `*` here", "no name `coin` there"));
        assert!(fits("*planned*", "`as` is planned, not built yet"));
        assert!(fits(
            "* takes * value*, and is given *",
            "`heal` takes 1 value, and is given 2"
        ));
        assert_eq!(of("no name `coin` here"), Some("no-name"));
        assert_eq!(of("expected int, and this is string"), Some("wrong-type"));
        assert_eq!(
            of("`x` may be nil (Part?), so it has no `Name`"),
            Some("maybe-nil")
        );
    }

    #[test]
    fn every_pattern_names_a_code() {
        for (c, _) in PATTERNS {
            assert!(CODES.iter().any(|(x, _)| x == c), "{c}");
        }
    }
}
