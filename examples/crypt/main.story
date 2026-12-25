a friend is down beside you
  ScreenGui  "Crypt"
    UIScale
    Frame  at {0, 28}, {1, -40}  size {0, 260}, {0, 10}
      Frame  size {1, 0}, {1, 0}
    Frame  at {0, 28}, {1, -24}  size {0, 260}, {0, 10}
      Frame  size {1, 0}, {1, 0}
    Frame  at {0, 28}, {1, -80}  size {0, 130}, {0, 10}
      Frame  size {0, 0}, {1, 0}
    Frame  at {0, 28}, {1, -64}  size {0, 130}, {0, 10}
      Frame  size {0.6, 0}, {1, 0}
    Frame  at {0.5, 0}, {0, 0}  size {1, -380}, {0, 0}
      UIListLayout
      Frame  size {1, 0}, {0, 0}
        UIGradient
        TextLabel  text "Find the chest at the end of the crypt"  size {1, 0}, {0, 0}
          UIPadding
      Frame  size {1, 0}, {0, 0}
        UIGradient
        TextLabel  text "You found: Whetted edge. C shows what it does"  size {1, 0}, {0, 0}
          UIPadding
      Frame  size {1, 0}, {0, 0}  hidden
        UIGradient
        TextLabel  text ""  size {1, 0}, {0, 0}
          UIPadding
    Frame  at {0.5, 0}, {0.68, 0}  size {1, -24}, {0, 0}
      Frame  size {1, 0}, {0, 0}
        UIGradient
        TextLabel  text "Hold E to raise them: 40 of 100"  size {1, 0}, {0, 0}
          UIPadding
what felled you
  ScreenGui  "Crypt"
    UIScale
    Frame  at {0, 28}, {1, -40}  size {0, 260}, {0, 10}
      Frame  size {1, 0}, {1, 0}
    Frame  at {0, 28}, {1, -24}  size {0, 260}, {0, 10}
      Frame  size {1, 0}, {1, 0}
    Frame  at {0, 28}, {1, -80}  size {0, 130}, {0, 10}  hidden
      Frame  size {0, 0}, {1, 0}
    Frame  at {0, 28}, {1, -64}  size {0, 130}, {0, 10}  hidden
      Frame  size {0, 0}, {1, 0}
    Frame  at {0.5, 0}, {0, 0}  size {1, -380}, {0, 0}
      UIListLayout
      Frame  size {1, 0}, {0, 0}  hidden
        UIGradient
        TextLabel  text ""  size {1, 0}, {0, 0}
          UIPadding
      Frame  size {1, 0}, {0, 0}  hidden
        UIGradient
        TextLabel  text ""  size {1, 0}, {0, 0}
          UIPadding
      Frame  size {1, 0}, {0, 0}
        UIGradient
        TextLabel  text "What felled you:
  26 the Warden's cut
  34 the Brute's sweep
  90: 60 the Brute's heavy blow, +30 you stood open"  size {1, 0}, {0, 0}
          UIPadding
    Frame  at {0.5, 0}, {0.68, 0}  size {1, -24}, {0, 0}
      Frame  size {1, 0}, {0, 0}  hidden
        UIGradient
        TextLabel  text ""  size {1, 0}, {0, 0}
          UIPadding
a blow from the left
  ScreenGui  "Wound"
    Frame  at {0, 0}, {0.5, 0}  size {0.22, 0}, {1, 0}
      UIGradient
    Frame  at {0.5, 0}, {0, 0}  size {1, 0}, {0.24, 0}
      UIGradient
    Frame  at {1, 0}, {0.5, 0}  size {0.22, 0}, {1, 0}
      UIGradient
    Frame  at {0.5, 0}, {1, 0}  size {1, 0}, {0.24, 0}
      UIGradient
the bag of someone who has everything
  ScreenGui  "Things"
    UIScale
    Frame  at {0.5, 0}, {0.5, 0}  size {1, -24}, {1, -24}
      UISizeConstraint
      UIStroke
      UIPadding
      Frame  size {1, -52}, {0, 44}
        TextLabel  text "What you carry"  size {1, 0}, {0, 0}
      TextButton  text "×"  at {1, 0}, {0, 0}  size {0, 44}, {0, 44}
      ScrollingFrame  at {0, 0}, {0, 52}  size {0.45, -10}, {1, -52}
        UIListLayout
        UIPadding
        TextLabel  text "Found in this visit"  size {1, 0}, {0, 0}
        TextButton  text "Long blade"  size {1, 0}, {0, 34}
          UIPadding
        TextButton  text "Lead pommel"  size {1, 0}, {0, 34}
          UIPadding
        TextButton  text "Whetted edge"  size {1, 0}, {0, 34}
          UIPadding
        TextLabel  text "Yours"  size {1, 0}, {0, 0}
        TextButton  text "Bone grip"  size {1, 0}, {0, 34}
          UIPadding
        TextButton  text "Oak shield, worn"  size {1, 0}, {0, 34}
          UIPadding
        TextButton  text "Buckler"  size {1, 0}, {0, 34}
          UIPadding
        TextButton  text "Padded strap"  size {1, 0}, {0, 34}
          UIPadding
        TextButton  text "Quick ring"  size {1, 0}, {0, 34}
          UIPadding
        TextButton  text "Red ring"  size {1, 0}, {0, 34}
          UIPadding
        TextButton  text "Healer's ring, worn"  size {1, 0}, {0, 34}
          UIPadding
        TextButton  text "Glass ring"  size {1, 0}, {0, 34}
          UIPadding
        TextButton  text "Walker's ring"  size {1, 0}, {0, 34}
          UIPadding
      ScrollingFrame  at {0.45, 10}, {0, 52}  size {0.55, -10}, {1, -52}
        UIListLayout
        UIPadding
        TextLabel  text "Whetted edge"  size {1, 0}, {0, 0}
        TextLabel  text "First blow: 20.0 → 24.0 harm"  size {1, 0}, {0, 0}
        TextLabel  text "      20.0 yours"  size {1, 0}, {0, 0}
        TextLabel  text "      +4.0 Whetted edge"  size {1, 0}, {0, 0}
        TextButton  text "Wear it"  size {1, 0}, {0, 34}
          UIPadding
an empty bag
  ScreenGui  "Things"
    UIScale
    Frame  at {0.5, 0}, {0.5, 0}  size {1, -24}, {1, -24}
      UISizeConstraint
      UIStroke
      UIPadding
      Frame  size {1, -52}, {0, 44}
        TextLabel  text "What you carry"  size {1, 0}, {0, 0}
      TextButton  text "×"  at {1, 0}, {0, 0}  size {0, 44}, {0, 44}
      ScrollingFrame  at {0, 0}, {0, 52}  size {0.45, -10}, {1, -52}
        UIListLayout
        UIPadding
      ScrollingFrame  at {0.45, 10}, {0, 52}  size {0.55, -10}, {1, -52}
        UIListLayout
        UIPadding
        TextLabel  text "You carry nothing yet. A chest at the end of a crypt mends that."  size {1, 0}, {0, 0}
