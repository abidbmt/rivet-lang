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
    Frame  at {1, -16}, {0.36, 60}  size {0.34, 0}, {0, 0}
      UIPadding
      UIListLayout
      TextLabel  text "Driver, gunner and commander out. We can't drive or fire."  size {1, 0}, {0, 0}
      TextLabel  text "We were hit: solid shell, 154 m, front right corner, 12 mm at 47°, stayed inside."  size {1, 0}, {0, 0}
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
how one looks round on the road
  ScreenGui  "Settings"
    UIScale
    Frame  at {0.5, 0}, {0.5, 0}  size {1, -24}, {1, -24}
      UISizeConstraint
      UICorner
      UIPadding
      TextLabel  text "The game goes on meanwhile."  size {1, -56}, {0, 0}
      TextButton  "Close"  text "×"  at {1, 0}, {0, 0}  size {0, 44}, {0, 44}
      Frame  at {0, 0}, {0, 52}  size {0, 150}, {0, 0}
        UIListLayout
        TextButton  text "Look"  size {1, 0}, {0, 34}
          UICorner
          UIPadding
        TextButton  text "Sound"  size {1, 0}, {0, 34}
          UICorner
          UIPadding
        TextButton  text "Picture"  size {1, 0}, {0, 34}
          UICorner
          UIPadding
        TextButton  text "Keys"  size {1, 0}, {0, 34}
          UICorner
          UIPadding
        TextButton  text "Credits"  size {1, 0}, {0, 34}
          UICorner
          UIPadding
      ScrollingFrame  at {0, 166}, {0, 52}  size {1, -166}, {1, -52}
        UIListLayout
        UIPadding
        TextButton  text "As the game had it"  size {1, 0}, {0, 34}
          UICorner
          UIPadding
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Mouse"  size {1, -256}, {0, 0}
          TextButton  "Mouse −"  text "−"  size {0, 34}, {0, 34}
            UICorner
            UIPadding
          TextButton  "Mouse bar"  text "1.00"  size {0, 170}, {0, 34}
            UICorner
            Frame  at {0, 0}, {1, 0}  size {0.230769, 0}, {0, 5}
          TextButton  "Mouse +"  text "+"  size {0, 34}, {0, 34}
            UICorner
            UIPadding
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Through the sight"  size {1, -256}, {0, 0}
          TextButton  "Through the sight −"  text "−"  size {0, 34}, {0, 34}
            UICorner
            UIPadding
          TextButton  "Through the sight bar"  text "1.00"  size {0, 170}, {0, 34}
            UICorner
            Frame  at {0, 0}, {1, 0}  size {0.473684, 0}, {0, 5}
          TextButton  "Through the sight +"  text "+"  size {0, 34}, {0, 34}
            UICorner
            UIPadding
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Up and down turned over"  size {1, -256}, {0, 0}
          TextButton  "Up and down turned over −"  text "−"  size {0, 34}, {0, 34}
            UICorner
            UIPadding
          TextButton  "Up and down turned over bar"  text "No"  size {0, 170}, {0, 34}
            UICorner
            Frame  at {0, 0}, {1, 0}  size {0, 0}, {0, 5}  hidden
          TextButton  "Up and down turned over +"  text "+"  size {0, 34}, {0, 34}
            UICorner
            UIPadding
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Field of view"  size {1, -256}, {0, 0}
          TextButton  "Field of view −"  text "−"  size {0, 34}, {0, 34}
            UICorner
            UIPadding
          TextButton  "Field of view bar"  text "70°"  size {0, 170}, {0, 34}
            UICorner
            Frame  at {0, 0}, {1, 0}  size {0.333333, 0}, {0, 5}
          TextButton  "Field of view +"  text "+"  size {0, 34}, {0, 34}
            UICorner
            UIPadding
the road's keys
  ScreenGui  "Settings"
    UIScale
    Frame  at {0.5, 0}, {0.5, 0}  size {1, -24}, {1, -24}
      UISizeConstraint
      UICorner
      UIPadding
      TextLabel  text "The game goes on meanwhile."  size {1, -56}, {0, 0}
      TextButton  "Close"  text "×"  at {1, 0}, {0, 0}  size {0, 44}, {0, 44}
      Frame  at {0, 0}, {0, 52}  size {0, 150}, {0, 0}
        UIListLayout
        TextButton  text "Look"  size {1, 0}, {0, 34}
          UICorner
          UIPadding
        TextButton  text "Sound"  size {1, 0}, {0, 34}
          UICorner
          UIPadding
        TextButton  text "Picture"  size {1, 0}, {0, 34}
          UICorner
          UIPadding
        TextButton  text "Keys"  size {1, 0}, {0, 34}
          UICorner
          UIPadding
        TextButton  text "Credits"  size {1, 0}, {0, 34}
          UICorner
          UIPadding
      ScrollingFrame  at {0, 166}, {0, 52}  size {1, -166}, {1, -52}
        UIListLayout
        UIPadding
        TextButton  text "As the game had it"  size {1, 0}, {0, 34}
          UICorner
          UIPadding
        TextLabel  text "In the car and on foot"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          Frame  size {1, -156}, {0, 0}
            UIListLayout
            TextLabel  text "Brake, back"  size {1, 0}, {0, 0}
          TextButton  "Keys.gas, down"  text ""  size {0, 150}, {0, 42}
            UICorner
            UIPadding
            Frame  at {0.5, 0}, {0.5, 0}  size {0, 0}, {0, 0}
              TextLabel  text "S"  size {0, 26}, {0, 26}
                UICorner
                UIPadding
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          Frame  size {1, -156}, {0, 0}
            UIListLayout
            TextLabel  text "Gas"  size {1, 0}, {0, 0}
          TextButton  "Keys.gas, up"  text ""  size {0, 150}, {0, 42}
            UICorner
            UIPadding
            Frame  at {0.5, 0}, {0.5, 0}  size {0, 0}, {0, 0}
              TextLabel  text "W"  size {0, 26}, {0, 26}
                UICorner
                UIPadding
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          Frame  size {1, -156}, {0, 0}
            UIListLayout
            TextLabel  text "Forward on foot"  size {1, 0}, {0, 0}
          TextButton  "Keys.stick, up"  text ""  size {0, 150}, {0, 42}
            UICorner
            UIPadding
            Frame  at {0.5, 0}, {0.5, 0}  size {0, 0}, {0, 0}
              TextLabel  text "↑"  size {0, 26}, {0, 26}
                UICorner
                UIPadding
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          Frame  size {1, -156}, {0, 0}
            UIListLayout
            TextLabel  text "Left"  size {1, 0}, {0, 0}
          TextButton  "Keys.stick, left"  text ""  size {0, 150}, {0, 42}
            UICorner
            UIPadding
            Frame  at {0.5, 0}, {0.5, 0}  size {0, 0}, {0, 0}
              TextLabel  text "A"  size {0, 26}, {0, 26}
                UICorner
                UIPadding
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          Frame  size {1, -156}, {0, 0}
            UIListLayout
            TextLabel  text "Back on foot"  size {1, 0}, {0, 0}
          TextButton  "Keys.stick, down"  text ""  size {0, 150}, {0, 42}
            UICorner
            UIPadding
            Frame  at {0.5, 0}, {0.5, 0}  size {0, 0}, {0, 0}
              TextLabel  text "↓"  size {0, 26}, {0, 26}
                UICorner
                UIPadding
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          Frame  size {1, -156}, {0, 0}
            UIListLayout
            TextLabel  text "Right"  size {1, 0}, {0, 0}
          TextButton  "Keys.stick, right"  text ""  size {0, 150}, {0, 42}
            UICorner
            UIPadding
            Frame  at {0.5, 0}, {0.5, 0}  size {0, 0}, {0, 0}
              TextLabel  text "D"  size {0, 26}, {0, 26}
                UICorner
                UIPadding
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          Frame  size {1, -156}, {0, 0}
            UIListLayout
            TextLabel  text "Brake"  size {1, 0}, {0, 0}
          TextButton  "Keys.brake"  text ""  size {0, 150}, {0, 42}
            UICorner
            UIPadding
            Frame  at {0.5, 0}, {0.5, 0}  size {0, 0}, {0, 0}
              TextLabel  text "Space"  size {0, 26}, {0, 26}
                UICorner
                UIPadding
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          Frame  size {1, -156}, {0, 0}
            UIListLayout
            TextLabel  text "Fire"  size {1, 0}, {0, 0}
          TextButton  "Keys.fire"  text ""  size {0, 150}, {0, 42}
            UICorner
            UIPadding
            Frame  at {0.5, 0}, {0.5, 0}  size {0, 0}, {0, 0}
              Frame  size {0, 21}, {0, 29}
                UICorner
                UIStroke
                Frame  at {0, 2}, {0, 2}  size {0.5, -4}, {0.42, 0}
                  UICorner
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          Frame  size {1, -156}, {0, 0}
            UIListLayout
            TextLabel  text "The other shell"  size {1, 0}, {0, 0}
          TextButton  "Keys.swap"  text ""  size {0, 150}, {0, 42}
            UICorner
            UIPadding
            Frame  at {0.5, 0}, {0.5, 0}  size {0, 0}, {0, 0}
              TextLabel  text "F"  size {0, 26}, {0, 26}
                UICorner
                UIPadding
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          Frame  size {1, -156}, {0, 0}
            UIListLayout
            TextLabel  text "Point at something"  size {1, 0}, {0, 0}
          TextButton  "Keys.point"  text ""  size {0, 150}, {0, 42}
            UICorner
            UIPadding
            Frame  at {0.5, 0}, {0.5, 0}  size {0, 0}, {0, 0}
              TextLabel  text "Q"  size {0, 26}, {0, 26}
                UICorner
                UIPadding
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          Frame  size {1, -156}, {0, 0}
            UIListLayout
            TextLabel  text "Back onto the road"  size {1, 0}, {0, 0}
          TextButton  "Keys.back"  text ""  size {0, 150}, {0, 42}
            UICorner
            UIPadding
            Frame  at {0.5, 0}, {0.5, 0}  size {0, 0}, {0, 0}
              TextLabel  text "R"  size {0, 26}, {0, 26}
                UICorner
                UIPadding
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          Frame  size {1, -156}, {0, 0}
            UIListLayout
            TextLabel  text "From behind"  size {1, 0}, {0, 0}
          TextButton  "Keys.view"  text ""  size {0, 150}, {0, 42}
            UICorner
            UIPadding
            Frame  at {0.5, 0}, {0.5, 0}  size {0, 0}, {0, 0}
              TextLabel  text "V"  size {0, 26}, {0, 26}
                UICorner
                UIPadding
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          Frame  size {1, -156}, {0, 0}
            UIListLayout
            TextLabel  text "In or out"  size {1, 0}, {0, 0}
          TextButton  "Keys.seat"  text ""  size {0, 150}, {0, 42}
            UICorner
            UIPadding
            Frame  at {0.5, 0}, {0.5, 0}  size {0, 0}, {0, 0}
              TextLabel  text "E"  size {0, 26}, {0, 26}
                UICorner
                UIPadding
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          Frame  size {1, -156}, {0, 0}
            UIListLayout
            TextLabel  text "The first seat"  size {1, 0}, {0, 0}
          TextButton  "Keys.first"  text ""  size {0, 150}, {0, 42}
            UICorner
            UIPadding
            Frame  at {0.5, 0}, {0.5, 0}  size {0, 0}, {0, 0}
              TextLabel  text "One"  size {0, 26}, {0, 26}
                UICorner
                UIPadding
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          Frame  size {1, -156}, {0, 0}
            UIListLayout
            TextLabel  text "The second seat"  size {1, 0}, {0, 0}
          TextButton  "Keys.second"  text ""  size {0, 150}, {0, 42}
            UICorner
            UIPadding
            Frame  at {0.5, 0}, {0.5, 0}  size {0, 0}, {0, 0}
              TextLabel  text "Two"  size {0, 26}, {0, 26}
                UICorner
                UIPadding
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          Frame  size {1, -156}, {0, 0}
            UIListLayout
            TextLabel  text "The third seat"  size {1, 0}, {0, 0}
          TextButton  "Keys.third"  text ""  size {0, 150}, {0, 42}
            UICorner
            UIPadding
            Frame  at {0.5, 0}, {0.5, 0}  size {0, 0}, {0, 0}
              TextLabel  text "Three"  size {0, 26}, {0, 26}
                UICorner
                UIPadding
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          Frame  size {1, -156}, {0, 0}
            UIListLayout
            TextLabel  text "Sight"  size {1, 0}, {0, 0}
          TextButton  "Keys.sight"  text ""  size {0, 150}, {0, 42}
            UICorner
            UIPadding
            Frame  at {0.5, 0}, {0.5, 0}  size {0, 0}, {0, 0}
              Frame  size {0, 21}, {0, 29}
                UICorner
                UIStroke
                Frame  at {0.5, 2}, {0, 2}  size {0.5, -4}, {0.42, 0}
                  UICorner
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          Frame  size {1, -156}, {0, 0}
            UIListLayout
            TextLabel  text "Help, with your hands"  size {1, 0}, {0, 0}
          TextButton  "Aid.help"  text ""  size {0, 150}, {0, 42}
            UICorner
            UIPadding
            Frame  at {0.5, 0}, {0.5, 0}  size {0, 0}, {0, 0}
              TextLabel  text "H"  size {0, 26}, {0, 26}
                UICorner
                UIPadding
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          Frame  size {1, -156}, {0, 0}
            UIListLayout
            TextLabel  text "The other thing to do"  size {1, 0}, {0, 0}
          TextButton  "Aid.other"  text ""  size {0, 150}, {0, 42}
            UICorner
            UIPadding
            Frame  at {0.5, 0}, {0.5, 0}  size {0, 0}, {0, 0}
              TextLabel  text "G"  size {0, 26}, {0, 26}
                UICorner
                UIPadding
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          Frame  size {1, -156}, {0, 0}
            UIListLayout
            TextLabel  text "A gear up"  size {1, 0}, {0, 0}
          TextButton  "Lever.up"  text ""  size {0, 150}, {0, 42}
            UICorner
            UIPadding
            Frame  at {0.5, 0}, {0.5, 0}  size {0, 0}, {0, 0}
              TextLabel  text "X"  size {0, 26}, {0, 26}
                UICorner
                UIPadding
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          Frame  size {1, -156}, {0, 0}
            UIListLayout
            TextLabel  text "A gear down"  size {1, 0}, {0, 0}
          TextButton  "Lever.down"  text ""  size {0, 150}, {0, 42}
            UICorner
            UIPadding
            Frame  at {0.5, 0}, {0.5, 0}  size {0, 0}, {0, 0}
              TextLabel  text "Z"  size {0, 26}, {0, 26}
                UICorner
                UIPadding
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          Frame  size {1, -156}, {0, 0}
            UIListLayout
            TextLabel  text "The car changes gears"  size {1, 0}, {0, 0}
          TextButton  "Lever.itself"  text ""  size {0, 150}, {0, 42}
            UICorner
            UIPadding
            Frame  at {0.5, 0}, {0.5, 0}  size {0, 0}, {0, 0}
              TextLabel  text "C"  size {0, 26}, {0, 26}
                UICorner
                UIPadding
what the road's picture can do without
  ScreenGui  "Settings"
    UIScale
    Frame  at {0.5, 0}, {0.5, 0}  size {1, -24}, {1, -24}
      UISizeConstraint
      UICorner
      UIPadding
      TextLabel  text "The game goes on meanwhile."  size {1, -56}, {0, 0}
      TextButton  "Close"  text "×"  at {1, 0}, {0, 0}  size {0, 44}, {0, 44}
      Frame  at {0, 0}, {0, 52}  size {0, 150}, {0, 0}
        UIListLayout
        TextButton  text "Look"  size {1, 0}, {0, 34}
          UICorner
          UIPadding
        TextButton  text "Sound"  size {1, 0}, {0, 34}
          UICorner
          UIPadding
        TextButton  text "Picture"  size {1, 0}, {0, 34}
          UICorner
          UIPadding
        TextButton  text "Keys"  size {1, 0}, {0, 34}
          UICorner
          UIPadding
        TextButton  text "Credits"  size {1, 0}, {0, 34}
          UICorner
          UIPadding
      ScrollingFrame  at {0, 166}, {0, 52}  size {1, -166}, {1, -52}
        UIListLayout
        UIPadding
        TextButton  text "As the game had it"  size {1, 0}, {0, 34}
          UICorner
          UIPadding
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Whole trees"  size {1, -256}, {0, 0}
          TextButton  "Whole trees −"  text "−"  size {0, 34}, {0, 34}
            UICorner
            UIPadding
          TextButton  "Whole trees bar"  text "Far"  size {0, 170}, {0, 34}
            UICorner
            Frame  at {0, 0}, {1, 0}  size {1, 0}, {0, 5}  hidden
          TextButton  "Whole trees +"  text "+"  size {0, 34}, {0, 34}
            UICorner
            UIPadding
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Shadows"  size {1, -256}, {0, 0}
          TextButton  "Shadows −"  text "−"  size {0, 34}, {0, 34}
            UICorner
            UIPadding
          TextButton  "Shadows bar"  text "All"  size {0, 170}, {0, 34}
            UICorner
            Frame  at {0, 0}, {1, 0}  size {1, 0}, {0, 5}  hidden
          TextButton  "Shadows +"  text "+"  size {0, 34}, {0, 34}
            UICorner
            UIPadding
whose work is in the game
  ScreenGui  "Settings"
    UIScale
    Frame  at {0.5, 0}, {0.5, 0}  size {1, -24}, {1, -24}
      UISizeConstraint
      UICorner
      UIPadding
      TextLabel  text "The game goes on meanwhile."  size {1, -56}, {0, 0}
      TextButton  "Close"  text "×"  at {1, 0}, {0, 0}  size {0, 44}, {0, 44}
      Frame  at {0, 0}, {0, 52}  size {0, 150}, {0, 0}
        UIListLayout
        TextButton  text "Look"  size {1, 0}, {0, 34}
          UICorner
          UIPadding
        TextButton  text "Sound"  size {1, 0}, {0, 34}
          UICorner
          UIPadding
        TextButton  text "Picture"  size {1, 0}, {0, 34}
          UICorner
          UIPadding
        TextButton  text "Keys"  size {1, 0}, {0, 34}
          UICorner
          UIPadding
        TextButton  text "Credits"  size {1, 0}, {0, 34}
          UICorner
          UIPadding
      ScrollingFrame  at {0, 166}, {0, 52}  size {1, -166}, {1, -52}
        UIListLayout
        UIPadding
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "3maze, BlueZone, Charlie Atanasyan, DavidDumais, Digital Rain Lab, Eneas Mentzel, FLYSOUND, Fascinated Sound, Gamemaster Audio, Hzandbits, Ivo Vicic,"  size {1, 0}, {0, 0}
          TextLabel  text "Justsoundeffects, Pole Position, Pole Position Production, RZ Post, Raconteur Sound, Sound Spark, SoundHolder, Soundrangers"  size {1, 0}, {0, 0}
          TextLabel  text "The road's sounds, cut and layered from the Sonniss GameAudioGDC bundles, 2016 to 2024. Sonniss GameAudioGDC, free in games"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "hexgrad"  size {1, 0}, {0, 0}
          TextLabel  text "The crew's words, said by Kokoro-82M with its stock voices: a program's, and no real person's. Apache 2.0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Microsoft"  size {1, 0}, {0, 0}
          TextLabel  text "Military Male 04 of Microsoft Rocketbox, changed. MIT"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "DJMaesen"  size {1, 0}, {0, 0}
          TextLabel  text "The rifle on it: fps animated carbine, changed. CC BY 4.0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Rob Tuytel"  size {1, 0}, {0, 0}
          TextLabel  text "rock 08, cut into stones · broken wall, changed · grey roof 01, changed · forrest ground 01, changed · brown mud 03, changed · grass path 3,"  size {1, 0}, {0, 0}
          TextLabel  text "changed · brown mud 02, changed. CC0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Dario Barresi, Dimitrios Savva"  size {1, 0}, {0, 0}
          TextLabel  text "weathered planks, changed. CC0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Charlotte Baglioni"  size {1, 0}, {0, 0}
          TextLabel  text "jolcham oak bark 01, changed · withered grass, changed. CC0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Jenelle van Heerden, Sergej Majboroda"  size {1, 0}, {0, 0}
          TextLabel  text "corrugated iron 02, changed. CC0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "colormass, Rico Cilliers"  size {1, 0}, {0, 0}
          TextLabel  text "hessian 230, changed. CC0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Rob Tuytel, Dimitrios Savva"  size {1, 0}, {0, 0}
          TextLabel  text "forest leaves 03, changed. CC0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Rob Tuytel, Rico Cilliers"  size {1, 0}, {0, 0}
          TextLabel  text "river small rocks, changed · nettle plant, changed · fern 02, changed · dandelion 01, changed · weed plant 02, changed. CC0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Amal Kumar"  size {1, 0}, {0, 0}
          TextLabel  text "worn asphalt, changed. CC0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Rico Cilliers"  size {1, 0}, {0, 0}
          TextLabel  text "shrub 01, its leaves put together into sprays and trees. CC0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Jack Mavar, Prabhjinder Singh, Ulan Cabanilla, Jorge Camacho, MP and James Ray Cock"  size {1, 0}, {0, 0}
          TextLabel  text "old military crate, wooden military crate, metal jerrycan green, Barrel 01, old tyre and wine barrel 01, with fewer triangles. CC0"  size {1, 0}, {0, 0}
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
