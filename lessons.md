# Lessons from the first two attempts

Rivet was started in October 2026 (`rivet-old`), restarted on 12 November (`abidbmt/rivet`), and restarted again on 13 December. Each point is what happened, then what this repository does instead.

**1. The method grew until it was the work.** The 12 November restart began with a 1,700-word method; a month later it was 5,200 words plus the files it pointed to, over two million words of notes, and 301 commits on its last day, almost all pick notes, reviews, pages and queue rows. *Instead:* a short method, and a new rule has to earn its place.

**2. No game was played in Roblox Studio in a month.** Every game ran only in a stand-in for Roblox. *Instead:* a walking skeleton runs on real Roblox in the first two days, and every game is checked there.

**3. Every small choice became a project.** "Where does `end` sit?" got three branches, a review and a pick note. *Instead:* Claude decides, writes one entry in `decisions.md` with the code before and after, and the owner overrules if they want. Two ways only when truly unsure.

**4. The owner was asked things they could not judge.** Pages compared differences so fine the owner could not pick. *Instead:* no pages; a question only when Claude cannot go on, in chat, with code.

**5. Rivet's look changed without the owner seeing it.** `then` was dropped by a pick the owner never saw. *Instead:* every form is in `language.md`, and every change to it shows in the daily note as a before and after.

**6. Mechanisms needed ever finer rules.** Ranked criteria, word caps, readings of the sheet and rotations each called for more rules to work. *Instead:* judgement, written as one line with the code it rests on.

**7. Syntax chosen one feature at a time blocks later features.** Luau shows it: `f<<T>>()` because `<` was taken, a `continue` that is only half a keyword, backtick strings because `f"…"` was taken. *Instead:* the syntax map, kept by parser tests.

**8. Claims from reputation or memory were wrong.** In the planning thread Claude called a networking library the fastest when it is not, said the platform notes stopped at Luau 0.749 when they reach 0.750, and a scan of "every" package registry had missed npm. *Instead:* benchmark it ourselves, read every library that answers a pain, and read Luau and Roblox facts from `platform/` or the live source with their version and date.

**9. Claude leans toward keeping what is there, or, told to be critical, toward changing too much.** The owner, 13 December: "you (the AI) tend to not want to change anything even tho it would be better, but if i tell you to be very critizising then you tend to want to change too often". *Instead:* when the owner pushes back, Claude changes it, or shows once, with both versions of the same code, why the choice was better, then does what the owner says.

**10. Game files were buried under notes.** The old wave round opened with 60 lines of stand-in and branch notes before any code. *Instead:* game files hold game code.

## Facts that cost time

- Luau (0.748) calls a table's `__eq` even to compare the table with itself, so `x ~= x` is not a NaN test that runs nothing.
- A cloud session can push only its own branch: pushing a git tag is refused (HTTP 403, 2026-12-02).
- A Claude.ai artifact or doc link may not be readable from another project, so anything a thread must read lives in the repository.
- The repository's git objects are SHA-256, so commit ids are 64 characters and `actions/checkout` cannot fetch it ("couldn't find remote ref"); CI clones the branch by name instead (2026-12-13).
- In an Open Cloud task no Humanoid dies, anchored or not: `TakeDamage` takes its `Health` below 0, `HealthChanged` tells of it and `Died` never fires (Roblox 0.751, 2026-12-25). So what we wrote of anchored ones on 2026-12-14 was the task's doing, and whether they die in a game is not known. The arena clears its dummies itself when their health reaches 0.
- A ModuleScript that errors while it first runs loses every connection it made: a handler connected before a top-level `error` never runs (checked through Open Cloud on Roblox 0.750, 2026-12-14). A game that stops at its start on purpose does nothing else.
- How bad a stop or a turn looks depends on where in his step a soldier begins it. Two versions compared over 8 stops pointed at the wrong cause; over 40, one from each frame of two steps, the new one was plainly worse (15 over 100 degrees between the thighs, before 2) and could be mended (2026-12-26). Compare ways to walk from every frame of a step.
