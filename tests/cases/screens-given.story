the hud as made
  ScreenGui  "Story"
    Frame  "Hud"  size {0, 0}, {0, 0}
      TextLabel  text "Round 1"  size {1, 0}, {0, 30}
      TextLabel  text "Money: 300"  size {1, 0}, {0, 30}
      Frame  "Jet"  size {0, 0}, {0, 0}
        TextButton  text "Buy"  size {0, 100}, {0, 44}

  small  every device: "R o u n d 1" is 1 high, too small to read there (1 more like it)
  small  every device: "Buy" is 12 high, too small to read there

the hud after a round and a purchase
  ScreenGui  "Story"
    Frame  "Hud"  size {0, 0}, {0, 0}
      TextLabel  text "Round 2"  size {1, 0}, {0, 30}
      TextLabel  text "Money: 50"  size {1, 0}, {0, 30}
      Frame  "Jet"  size {0, 0}, {0, 0}
        TextLabel  text "Fly"  size {0, 100}, {0, 44}

  small  every device: "R o u n d 2" is 1 high, too small to read there (1 more like it)

pairs that follow a number
  ScreenGui  "Story"
    Frame  "Dials"  size {1, 0}, {1, 0}
      UIListLayout
      TextLabel  text "rpm x1, x2: red from 2 to 9"  size {0.9, 0}, {0, 40}
      TextLabel  text "km/h x3, x6: red from 2 to 8"  size {0.9, 0}, {0, 40}
      TextLabel  text "turns x20"  size {0.9, 0}, {0, 40}
