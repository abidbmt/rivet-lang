whose side you are on
  ScreenGui  "Told"
    UIScale
    TextLabel  text "Your side wears blue. Shoot who wears sand."  at {0.5, 0}, {0.82, 0}  size {1, -300}, {0, 0}
the key that shows how you were hit
  ScreenGui  "Again"
    UIScale
    Frame  at {0.5, 0}, {0, 12}  size {1, -240}, {0, 0}
      TextLabel  text ""  size {1, 0}, {0, 0}
    Frame  at {0.5, 0}, {1, -12}  size {1, -240}, {0, 0}
      UIListLayout
      TextLabel  text ""  size {1, 0}, {0, 0}
      TextLabel  text "K: see it again"  size {1, 0}, {0, 0}
how you were hit, shown again
  ScreenGui  "Again"
    UIScale
    Frame  at {0.5, 0}, {0, 12}  size {1, -240}, {0, 0}
      TextLabel  text "As the one who shot you saw it, at half speed"  size {1, 0}, {0, 0}
    Frame  at {0.03, 0}, {1, -12}  size {0.45, 0}, {0, 0}
      UIListLayout
      TextLabel  text "Hit in the chest from 84 metres.
  You had been in sight for 1.2 s."  size {1, 0}, {0, 0}
      TextLabel  text "K: see it again"  size {1, 0}, {0, 0}
