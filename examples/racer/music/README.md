# The race's music

"Elevate" by Fupi, [CC0](https://opengameart.org/content/elevate-instrument-tracks), 174 beats a minute. [music.rivet](../music.rivet) plays it.

| File | When | What is in it |
|---|---|---|
| pads.ogg | at the line, and slow | the chords |
| bass.ogg | from a quarter of full speed | and the bass |
| drums.ogg | from 0.45 of it | and the drums |
| lead.ogg | from 0.7 of it | and the melody |
| finish.ogg | over the line at the end of a race | the tune's own end |

All but the last are the same 64 bars. On a lap that counts, the last one or the last third of one that is ahead of your best, it is a semitone higher and faster.

`python3 race.py <folder of elevate.zip> <out>` writes the files: it takes the tune's six tracks apart by section and puts them together anew.
