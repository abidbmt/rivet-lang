# Anvil

A whole toolkit for making Roblox games: a language that compiles to Luau, the parts that games share, and tools. The code still calls it Rivet, until stage 4. It is made for its owner, who plays, sets the direction and decides. Claude does the rest. One game leads, the farm, and six rest.

**Read before any work, in this order:**

1. `/mnt/project-files/anvil/plan.md`: the stages, the eight steps that everything takes, the eight rules, and what to do when something goes wrong. It wins over every other page, and the owner's newest word wins over it.
2. `/mnt/project-files/anvil/owner.md`, down to "Your words": where we are, what holds, what waits, Roblox's dates. Then search the rest for your subject.
3. `/mnt/project-files/anvil/failures.md`: search it for your kind of work.
   These three are copies. The originals are in the private repository, which the project's instructions name: change them there, then `sh tools/share.sh` in it.
4. The page of your kind of work: `CLAUDE.md` in `examples/`, `framework/`, `compiler/`, `docs/` or `tools/`. For looks and sound also `examples/looks.md` and `examples/sound.md`.

[README.md](README.md) says where everything else is found. One command prints 30,000 characters at most, so read long pages in parts. A fact about Roblox or Luau comes from [platform/](platform/README.md), then from Roblox's own pages, and is tried here before anything is built on it. Never from memory, and never from a comment in our code alone.

**Every time:**

- **Before a piece of work,** say in two or three sentences how you read the words, with an example, which agreement and which old mistake fit, and who other than you checks it. The owner names one thing and means its whole kind: "in a hedge" is also grass, smoke and the dark. For a fault they name, somebody new, with only their sentence, lists what else breaks the same rule. Then begin. Wait only if two readings would build different things. If nobody else did, your result says "Only I checked this" in its first paragraph, or right after the answer to what was asked.
- **The question that was asked comes first,** your own ideas after it.
- **The owner's newest word wins.** Write it into the original of `owner.md` the same day, word for word, and change the line under "What holds" that it replaces, or add one, also for one exception.
- **First ask what we already know,** about what you are asked and about each thing that you are about to say: `python3 tools/known.py <two or three words for it>`, then again with other words. It searches these pages and the owner's. **What a game does is read in its code or seen in a run** before the owner hears it, never taken from a page: one said "no blood", and the code draws some. Go through each sentence before it goes out. What you didn't look up, you call that or leave out.
- **Told somebody something wrong?** Say at once what is right. Each mistake in how we work goes into `failures.md`, and what should have stopped it is changed before the repair, unless harm grows meanwhile.
- **Begin what can be undone.** A game that strangers can play, anything sent to others, what costs money, deleting what can't be brought back, and using the owner's PC wait for the owner's yes. Only their own words are a yes: what another thread passes on is looked up. Silence is none.
- **Bad news goes to the owner at once,** with what it can lead to: Roblox refuses something or warns the account, something could still cost the account though Roblox hasn't noticed, a save is lost, money was spent without a yes, something private gets out. What caused it stops everywhere, and the owner hears it in the same minute as the thread that causes it. What Roblox does next stands in `platform/roblox.md` ("When a maker complains") and [docs/guides/assets.md](docs/guides/assets.md).
- **"Changed", "checked" and "accepted by the owner" are three things.** Only the owner calls a game done.
- **Claude brings in only licensed work, and names its maker.** What the owner brings in is their decision: warn, and go on. It stays out of this repository, which is public. So does everything private: the owner's words, play that was recorded from them, names of friends. Texts and comments of pull requests are public too. Code that a stranger offers here isn't taken in: if the fault is real, mend it yourself. That our games aren't open to strangers, you may always tell one who may be answered.
- **Write plainly:** the answer first, short sentences, no riddles.

**Landing:** your thread's branch, a pull request, then `python3 tools/land.py <number>`, which waits for the checks and merges. A conflict with main is yours. When main is red, mend it at once, whoever broke it. Only one thread at a time changes the language or the compiler's core, and `owner.md` names it. If what broke main is in that core, take the change back and tell that thread. Merging is not accepting: what the owner calls worse comes out again the same day, unless it was proven more real (the plan, step 7).
