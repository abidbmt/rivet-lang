# More than a game has

A game of seven tests that pile up one thing each, in steps, until a server breaks: loose crates on a heap, towers, a heavy block on a light one, a long rope, fast shots, people, rays. `rivet test tests/overload --roblox` prints one row for each, from the least to the most. With `--switches` it asks them in eight places, with each of a place's settings on and off, and says which setting moves a number.

On a real server on 2026-12-29 (Roblox 0.751), with `PhysicsSteppingMethod` Adaptive and the new solver on:

| What | How much | What came of it |
|---|---|---|
| Loose crates, 2 studs wide, falling on one heap | 250, 1,000, 2,500, 5,000 | 60, 35, 18, 34 frames a second |
| The same crates once they lie | 250, 1,000, 2,500, 5,000 | 60, 46, 28, 16 frames a second |
| Shots at a wall 1 stud thick, studs a second | 200, 800, 3,200, 12,800 | 20, 20, 0, 0 of 20 stopped |
| A tower of loose boxes, exactly one on the other | 10, 20, 40, 80 | the tenth moves 1.2 studs in 5 seconds, 20 and more fall over |
| A block on one that weighs so many times less | 10, 100, 1,000, 10,000 | sinks 0.06, 0.1, 2, 2 studs: crushed from 1,000 |
| A rope of links with a weight | 10, 50, 200 | as long as before |
| People who walk | 10, 40, 100 | 60 frames a second; 0.3, 0.6, 1.7 ms of physics |
| 20,000 rays into so many parts | 100, 1,000, 10,000 | 5, 10, 17 ms |

So what lies about loose costs a server the most, long before people do.
