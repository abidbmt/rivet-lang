what is wrong after a hit
  ScreenGui  "Ailing"
    UIScale
    Frame  at {0, 16}, {0, 72}  size {0, 320}, {0, 0}
      UIListLayout
      TextLabel  text "Fire"  size {1, 0}, {0, 0}
      TextLabel  text "The gunner: arm, 85 s to live"  size {1, 0}, {0, 0}
      TextLabel  text "Water 35%     engine 131°"  size {1, 0}, {0, 0}
      TextLabel  text "The front left wheel is flat"  size {1, 0}, {0, 0}
    Frame  at {0.5, 0}, {0.8, 0}  size {0, 420}, {0, 0}
      UIListLayout
      TextLabel  text "Hold H: put the fire out     G: something else"  size {1, 0}, {0, 0}
      Frame  size {0, 220}, {0, 6}
        Frame  size {0.4, 0}, {1, 0}
FAIL  where a shell went in
  ScreenGui  "Picture"
    UIScale
    Frame  "Hit"  at {1, -16}, {0, 60}  size {0.34, 0}, {0.36, 0}
      TextLabel  text "We were hit. The solid shell from 63 m went through the driver's plate, 16 mm at 58°, and came out through the back. Knocked out: driver and radiator. Damaged: gunner and fuel tank. Fuel runs out: 85 s. Water runs out: 10 s. It can't drive."  at {0, 0}, {1, 0}  size {1, 0}, {0, 68}

  wrong  phone with the largest text and longer words: "We weeree hiit. Thee sooliid sheelll fro..." is cut off by the screen's bottom edge: 244 of its 432 pixels

a gunner's sight
  ScreenGui  "Told"
    UIScale
    Frame  at {0.5, 0}, {0.5, 0}  size {0.94, 0}, {0.94, 0}
      UIAspectRatioConstraint
      UICorner
      UIStroke
    Frame  size {1, 0}, {1, 0}
    Frame  at {0.5, 0}, {0, 20}  size {1, -300}, {0, 0}
      UIListLayout
      TextLabel  text "Take the ford: 1 left"  size {1, 0}, {0, 0}
      TextLabel  text "We have the bend. Now the ford."  size {1, 0}, {0, 0}
    Frame  at {0.5, 0}, {1, -16}  size {1, -300}, {0, 0}
      UIListLayout
      TextLabel  text "The driver is out.     1: take the wheel"  size {1, 0}, {0, 0}
      TextLabel  text "turret 34 right     loading: armour piercing, 4 s     38 km/h"  size {1, 0}, {0, 0}
      TextLabel  text "1 Driver: program     2 Gunner: you     3 Loader: Rasmus Zeller     4 Commander: free"  size {1, 0}, {0, 0}
    Frame  at {0.5, 0}, {0.5, 0}  size {0, 4}, {0, 4}
    Frame  at {0.5, 0}, {0.52, 0}  size {0, 60}, {0, 1}
    TextLabel  text "400"  at {0.5, -36}, {0.52, 0}  size {0, 0}, {0, 0}
    Frame  at {0.5, 0}, {0.54, 0}  size {0, 60}, {0, 1}
    TextLabel  text "600"  at {0.5, 36}, {0.54, 0}  size {0, 0}, {0, 0}
    Frame  at {0.5, 0}, {0.57, 0}  size {0, 60}, {0, 1}
    TextLabel  text "800"  at {0.5, -84}, {0.57, 0}  size {0, 0}, {0, 0}
    Frame  at {0.5, 0}, {0.61, 0}  size {0, 60}, {0, 1}
    TextLabel  text "1000"  at {0.5, 84}, {0.61, 0}  size {0, 0}, {0, 0}
    TextLabel  text ""  at {0.5, 0}, {0.5, 0}  size {0, 0}, {0, 0}  hidden
    TextLabel  text "1200 m ►"  at {0.9, 0}, {0.5, 0}  size {0, 0}, {0, 0}
    Frame  at {0.5, 0}, {0.5, 0}  size {0, 18}, {0, 18}  hidden
      UICorner
      UIStroke
