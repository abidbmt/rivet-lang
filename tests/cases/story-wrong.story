FAIL  too wide for a phone
  ScreenGui  "Story"
    TextLabel  text "Everybody waits for the last two players"  at {0.5, -400}, {0, 100}  size {0, 800}, {0, 40}

  wrong  phone upright: "Everybody waits for the last two players" is cut off by the screen's left edge: 77 of its 513 pixels
  wrong  phone with the largest text and longer words: "Eeveeryybody waaiits foor thhee laast tw..." is cut off by the screen's left edge: 86 of its 908 pixels
  wrong  phone with the largest text and longer words: "Eeveeryybody waaiits foor thhee laast tw..." is under the touch button "Uuse"

FAIL  words out of their box, and one on the other
  ScreenGui  "Story"
    Frame  size {1, 0}, {1, 0}
      TextLabel  text "A long name"  at {0, 20}, {0, 80}  size {0, 60}, {0, 40}
      TextLabel  text "beside it"  at {0, 40}, {0, 100}  size {0, 260}, {0, 40}

  wrong  every device: "A long name" is cut off by the screen's left edge: 33 of its 165 pixels
  wrong  every device: "beside it" lies on "A long name"

FAIL  a small button that only a mouse explains
  ScreenGui  "Story"
    TextButton  text "Buy"  at {0.5, 0}, {0.5, 0}  size {0, 80}, {0, 30}

  wrong  phone, phone upright, tablet: "Buy" is 80 by 30: a finger needs 44
  wrong  TV: "Buy" shows something only while a mouse is over it (`MouseEnter`): a gamepad needs `SelectionGained` too
  wrong  every device with the largest text and longer words: "Buuy" runs out of its box: it is 118 wide, and the box 80
  wrong  phone upright with the largest text and longer words: "Buuy" is under the touch button "Uuse"

FAIL  a list whose end is out of the screen
  ScreenGui  "Story"
    Frame  at {0, 20}, {0, 80}  size {0, 200}, {0, 900}
      UIListLayout
      TextLabel  text "Row 1"  size {1, 0}, {0, 90}
      TextLabel  text "Row 2"  size {1, 0}, {0, 90}
      TextLabel  text "Row 3"  size {1, 0}, {0, 90}
      TextLabel  text "Row 4"  size {1, 0}, {0, 90}
      TextLabel  text "Row 5"  size {1, 0}, {0, 90}
      TextLabel  text "Row 6"  size {1, 0}, {0, 90}
      TextLabel  text "Row 7"  size {1, 0}, {0, 90}
      TextLabel  text "Row 8"  size {1, 0}, {0, 90}

  wrong  phone: "Row 3" is past the screen's bottom edge (5 more like it)
  wrong  phone upright, tablet: "Row 8" is past the screen's bottom edge

the same list, which scrolls
  ScreenGui  "Story"
    ScrollingFrame  at {0, 20}, {0, 80}  size {0, 200}, {1, -100}
      UIListLayout
      TextLabel  text "Row 1"  size {1, 0}, {0, 90}
      TextLabel  text "Row 2"  size {1, 0}, {0, 90}
      TextLabel  text "Row 3"  size {1, 0}, {0, 90}
      TextLabel  text "Row 4"  size {1, 0}, {0, 90}
      TextLabel  text "Row 5"  size {1, 0}, {0, 90}
      TextLabel  text "Row 6"  size {1, 0}, {0, 90}
      TextLabel  text "Row 7"  size {1, 0}, {0, 90}
      TextLabel  text "Row 8"  size {1, 0}, {0, 90}
a list that scrolls, of rows that cut what is in them
  ScreenGui  "Story"
    ScrollingFrame  at {0, 20}, {0, 80}  size {0, 200}, {1, -100}
      UIListLayout
      Frame  size {1, 0}, {0, 90}
        TextLabel  text "Row 1"  size {1, 0}, {1, 0}
      Frame  size {1, 0}, {0, 90}
        TextLabel  text "Row 2"  size {1, 0}, {1, 0}
      Frame  size {1, 0}, {0, 90}
        TextLabel  text "Row 3"  size {1, 0}, {1, 0}
      Frame  size {1, 0}, {0, 90}
        TextLabel  text "Row 4"  size {1, 0}, {1, 0}
      Frame  size {1, 0}, {0, 90}
        TextLabel  text "Row 5"  size {1, 0}, {1, 0}
      Frame  size {1, 0}, {0, 90}
        TextLabel  text "Row 6"  size {1, 0}, {1, 0}
      Frame  size {1, 0}, {0, 90}
        TextLabel  text "Row 7"  size {1, 0}, {1, 0}
      Frame  size {1, 0}, {0, 90}
        TextLabel  text "Row 8"  size {1, 0}, {1, 0}
      Frame  size {1, 0}, {0, 90}
        TextLabel  text "Row 9"  size {1, 0}, {1, 0}
      Frame  size {1, 0}, {0, 90}
        TextLabel  text "Row 10"  size {1, 0}, {1, 0}
      Frame  size {1, 0}, {0, 90}
        TextLabel  text "Row 11"  size {1, 0}, {1, 0}
      Frame  size {1, 0}, {0, 90}
        TextLabel  text "Row 12"  size {1, 0}, {1, 0}
FAIL  under a touch button
  ScreenGui  "Story"
    TextLabel  text "80 m"  at {1, -100}, {0.6, -60}  size {0, 90}, {0, 40}

  wrong  phone, phone upright, tablet: "80 m" is under the touch button "Use"

FAIL  a sign Roblox has, and one it lacks
  ScreenGui  "Story"
    Frame  at {0, 60}, {0, 80}  size {0, 240}, {0, 100}
      TextLabel  text "60 × 20 ✓"  size {1, 0}, {0, 40}
      TextLabel  text "Close ✕"  at {0, 0}, {0, 50}  size {1, 0}, {0, 40}

  wrong  every device: "Close □" shows an empty box for ✕, which Roblox's fonts don't have

FAIL  a button that stops
  as "The last" was pressed, it stopped: story-wrong.rivet:82: no place 0 in a list of 0
