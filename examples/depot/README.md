# Depot: hundreds of units that do as they are told

The grey boxes of a war game: two sides of 600 units, the orders one gives them, and the factory that
feeds the guns. Built in parts, each played before the next (plan step 7). Built so far: the crowd.

A crowd of men sent to a place walks one way, worked out once for all of them. Near its end each takes
a place of their own, the first to come the farthest, so that nobody stands in the way of the next.
Nobody ever waits: whoever is too near is pushed apart, a little softly, so a crowd flows through a gap
like sand.

| File | What it holds |
|---|---|
| [ground.rivet](ground.rivet) | The squares of the map, open and closed, and whether a straight line is clear |
| [ways.rivet](ways.rivet) | The way from anywhere to one place: blocks of squares, the doors between them, and headings filled in as somebody comes by |
| [units.rivet](units.rivet) | A unit, its kinds, and a march |
| [crowd.rivet](crowd.rivet) | A step of everybody: heading, pushing apart, changing places, standing |
| [orders.rivet](orders.rivet) | An order to walk: the way, and a place for each |
| [courses.rivet](courses.rivet) | The tests: gaps, corners, crowds that cross, one in the way |

## How well they walk

`rivet test` runs 12 random maps with a gap four men wide; `MAPS` in courses.rivet makes it more. On
1,000 maps (24 December 2026, off Roblox) nobody of the 200 was ever left behind. The last one stood
after 0.99 times the ideal time on average, and on two maps later than 1.5 times it: 1.55 and 1.71. The
ideal is four abreast, straight there, at full pace. All stood within 0.8 seconds of the last one's coming.

They squeeze in a gap: there, two men may come within half a man's width of each other.
