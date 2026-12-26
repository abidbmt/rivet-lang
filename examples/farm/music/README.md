# The farm's music

One theme of eight bars in D minor, 63 beats a minute, written for this game. Each moment has a part of it. [music.rivet](../music.rivet) plays them.

| File | When | What is in it |
|---|---|---|
| before.ogg | from the walls to the first shot | the theme twice: a piano, then clarinet and cellos |
| after.ogg | 25 seconds after the last shot of a fight | its second half: a violin over the strings |
| death.ogg | 0.6 seconds after you fall, until you live again | its first five notes, low |
| won.ogg, lost.ogg | the end of a round | the first half with horns; the second half slow, on the piano |
| low.ogg, middle.ogg, high.ogg | the last 40 seconds before a side wins | one chord sequence of four bars, with more in it each time |

While they shoot there is none. Before that nothing in it sounds like a step: it is bowed, blown, or a soft piano.

`python3 get.py <folder>` fetches the recorded notes, and `VSCO=<folder> python3 farm.py <out>` writes the files. The notes are from [Versilian Studios Chamber Orchestra 2, Community Edition](https://github.com/sgossner/VSCO-2-CE), CC0.

How far off a step is heard, in metres, worked out from the energy in bands of a third of an octave, not by ear:

| | walk on grass | run on grass | walk on stone | run on stone |
|---|---|---|---|---|
| wind alone | 48 | 48 | 44 | 48 |
| before.ogg | 48 | 48 | 42 | 42 |
| high.ogg | 48 | 48 | 41 | 42 |

Both play while somebody is always near, so they are as quiet as that all the time, and don't go and come.
