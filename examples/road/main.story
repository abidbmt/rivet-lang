what is wrong after a hit
  ScreenGui  "Ailing"
    UIScale
    Frame  at {0, 16}, {0, 72}  size {0, 320}, {0, 0}
      UIListLayout
      TextLabel  text "Fire"  size {1, 0}, {0, 0}
      TextLabel  text "The gunner: arm, 85 s to live"  size {1, 0}, {0, 0}
      TextLabel  text "Driving home to mend it"  size {1, 0}, {0, 0}
      TextLabel  text "Water 35%     131°"  size {1, 0}, {0, 0}
      TextLabel  text "The front left wheel is flat"  size {1, 0}, {0, 0}
      TextLabel  text ""  size {1, 0}, {0, 0}  hidden
    Frame  at {0.5, 0}, {0.8, 0}  size {0, 420}, {0, 0}
      UIListLayout
      TextLabel  text "Hold H: put the fire out     G: something else"  size {1, 0}, {0, 0}
      Frame  size {0, 220}, {0, 6}
        Frame  size {0.4, 0}, {1, 0}
where a shell went in
  ScreenGui  "Picture"
    UIScale
    Frame  "Hit"  at {1, -16}, {0, 60}  size {0.34, 0}, {0.36, 0}
      Frame  at {0, 0}, {1, 0}  size {1, 0}, {0, 0}
        UIPadding
        UIListLayout
        TextLabel  text "Driver, gunner and commander out. We can't drive or fire."  size {1, 0}, {0, 70}
        TextLabel  text "We were hit: solid shell, 154 m, front right corner, 12 mm at 47°, stayed inside."  size {1, 0}, {0, 44}
the driver's dials, and an engine that boils
  ScreenGui  "Dashboard"
    UIScale
    Frame  at {0.5, 0}, {1, -100}  size {0, 0}, {0, 0}
      UIListLayout
      Frame  "km/h"  size {0, 128}, {0, 128}
        UICorner
        UIStroke
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.028, 0}, {0.12, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.016, 0}, {0.07, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.028, 0}, {0.12, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.016, 0}, {0.07, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.028, 0}, {0.12, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.016, 0}, {0.07, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.028, 0}, {0.12, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.016, 0}, {0.07, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.028, 0}, {0.12, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.016, 0}, {0.07, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.028, 0}, {0.12, 0}
        TextLabel  text "12"  at {0.5, 0}, {0.68, 0}  size {0.6, 0}, {0.2, 0}
        TextLabel  text "km/h"  at {0.5, 0}, {0.86, 0}  size {0.56, 0}, {0.17, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.57, 0}  size {0.03, 0}, {0.46, 0}
        Frame  at {0.5, 0}, {0.5, 0}  size {0.11, 0}, {0.11, 0}
          UICorner
      Frame  "turns"  size {0, 128}, {0, 128}
        UICorner
        UIStroke
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.028, 0}, {0.12, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.016, 0}, {0.07, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.028, 0}, {0.12, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.016, 0}, {0.07, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.028, 0}, {0.12, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.016, 0}, {0.07, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.028, 0}, {0.12, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.016, 0}, {0.07, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.028, 0}, {0.12, 0}
        TextLabel  text "1"  at {0.5, 0}, {0.68, 0}  size {0.6, 0}, {0.2, 0}
        TextLabel  text "turns"  at {0.5, 0}, {0.86, 0}  size {0.56, 0}, {0.17, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.57, 0}  size {0.03, 0}, {0.46, 0}
        Frame  at {0.5, 0}, {0.5, 0}  size {0.11, 0}, {0.11, 0}
          UICorner
      Frame  "water"  size {0, 112}, {0, 112}
        UICorner
        UIStroke
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.028, 0}, {0.12, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.016, 0}, {0.07, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.028, 0}, {0.12, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.016, 0}, {0.07, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.028, 0}, {0.12, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.016, 0}, {0.07, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.028, 0}, {0.12, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.016, 0}, {0.07, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.028, 0}, {0.12, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.016, 0}, {0.07, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.028, 0}, {0.12, 0}
        TextLabel  text ""  at {0.5, 0}, {0.68, 0}  size {0.6, 0}, {0.2, 0}
        TextLabel  text "water"  at {0.5, 0}, {0.86, 0}  size {0.56, 0}, {0.17, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.57, 0}  size {0.03, 0}, {0.46, 0}
        Frame  at {0.5, 0}, {0.5, 0}  size {0.11, 0}, {0.11, 0}
          UICorner
      Frame  "oil"  size {0, 112}, {0, 112}
        UICorner
        UIStroke
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.028, 0}, {0.12, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.016, 0}, {0.07, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.028, 0}, {0.12, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.016, 0}, {0.07, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.028, 0}, {0.12, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.016, 0}, {0.07, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.028, 0}, {0.12, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.016, 0}, {0.07, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.028, 0}, {0.12, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.016, 0}, {0.07, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.028, 0}, {0.12, 0}
        TextLabel  text ""  at {0.5, 0}, {0.68, 0}  size {0.6, 0}, {0.2, 0}
        TextLabel  text "oil"  at {0.5, 0}, {0.86, 0}  size {0.56, 0}, {0.17, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.57, 0}  size {0.03, 0}, {0.46, 0}
        Frame  at {0.5, 0}, {0.5, 0}  size {0.11, 0}, {0.11, 0}
          UICorner
      Frame  "fuel"  size {0, 112}, {0, 112}
        UICorner
        UIStroke
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.028, 0}, {0.12, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.016, 0}, {0.07, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.028, 0}, {0.12, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.016, 0}, {0.07, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.028, 0}, {0.12, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.016, 0}, {0.07, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.028, 0}, {0.12, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.016, 0}, {0.07, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.05, 0}  size {0.028, 0}, {0.12, 0}
        TextLabel  text ""  at {0.5, 0}, {0.68, 0}  size {0.6, 0}, {0.2, 0}
        TextLabel  text "fuel"  at {0.5, 0}, {0.86, 0}  size {0.56, 0}, {0.17, 0}
        Frame  size {1, 0}, {1, 0}
          Frame  at {0.5, 0}, {0.57, 0}  size {0.03, 0}, {0.46, 0}
        Frame  at {0.5, 0}, {0.5, 0}  size {0.11, 0}, {0.11, 0}
          UICorner
      Frame  "Lamp"  size {0, 26}, {0, 26}
        UICorner
        UIStroke
        Frame  at {0.5, 0}, {0.5, 0}  size {1.8, 0}, {1.8, 0}
          UICorner
a gunner's sight
  ScreenGui  "Told"
    UIScale
    Frame  at {0.5, 0}, {0.5, 0}  size {0.84, 0}, {0.84, 0}
      UIAspectRatioConstraint
      UICorner
      UIStroke
    Frame  size {1, 0}, {1, 0}
    Frame  at {0.5, 0}, {0, 20}  size {1, -300}, {0, 0}
      UIListLayout
      TextLabel  text ""  size {1, 0}, {0, 0}  hidden
      TextLabel  text "We have the bend. Now the ford."  size {1, 0}, {0, 0}
    Frame  at {0.0125, 0}, {0.5, 0}  size {0.3275, 0}, {0, 0}
      TextLabel  text "The driver is out.     1: take the wheel"  size {1, 0}, {0, 0}
    Frame  at {0.5, 0}, {1, -16}  size {1, -300}, {0, 0}
      UIListLayout
      TextLabel  text ""  size {1, 0}, {0, 0}  hidden
      TextLabel  text "turret 34 right     loading: armour piercing, 4 s     38 km/h"  size {1, 0}, {0, 0}
      TextLabel  text "1 Driver: program     2 Gunner: you     3 Loader: Rasmus Zeller     4 Commander: free"  size {1, 0}, {0, 0}
    Frame  at {0.5, 0}, {0.5, 0}  size {0, 4}, {0, 4}
    Frame  at {0.5, 0}, {0.52, 0}  size {0, 60}, {0, 1}
      Frame  size {0, 16}, {1, 0}
      Frame  at {1, 0}, {0, 0}  size {0, 16}, {1, 0}
    TextLabel  text "400"  at {0.5, -36}, {0.52, 0}  size {0, 0}, {0, 0}
    Frame  at {0.5, 0}, {0.54, 0}  size {0, 60}, {0, 1}
      Frame  size {0, 16}, {1, 0}
      Frame  at {1, 0}, {0, 0}  size {0, 16}, {1, 0}
    TextLabel  text "600"  at {0.5, 36}, {0.54, 0}  size {0, 0}, {0, 0}
    Frame  at {0.5, 0}, {0.57, 0}  size {0, 60}, {0, 1}
      Frame  size {0, 16}, {1, 0}
      Frame  at {1, 0}, {0, 0}  size {0, 16}, {1, 0}
    TextLabel  text "800"  at {0.5, -84}, {0.57, 0}  size {0, 0}, {0, 0}
    Frame  at {0.5, 0}, {0.61, 0}  size {0, 60}, {0, 1}
      Frame  size {0, 16}, {1, 0}
      Frame  at {1, 0}, {0, 0}  size {0, 16}, {1, 0}
    TextLabel  text "1000"  at {0.5, 84}, {0.61, 0}  size {0, 0}, {0, 0}
    TextLabel  text ""  at {0.5, 0}, {0.5, 0}  size {0, 0}, {0, 0}  hidden
    TextLabel  text "1200 m ►"  at {0.9, 0}, {0.5, 0}  size {0, 0}, {0, 0}
    Frame  at {0.5, 0}, {0.5, 0}  size {0, 18}, {0, 18}  hidden
      UICorner
      UIStroke
