how one drives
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
        TextButton  text "Driving"  size {1, 0}, {0, 34}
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
            Frame  at {0, 0}, {1, 0}  size {0.259259, 0}, {0, 5}
          TextButton  "Mouse +"  text "+"  size {0, 34}, {0, 34}
            UICorner
            UIPadding
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Field of view"  size {1, -256}, {0, 0}
          TextButton  "Field of view −"  text "−"  size {0, 34}, {0, 34}
            UICorner
            UIPadding
          TextButton  "Field of view bar"  text "66°"  size {0, 170}, {0, 34}
            UICorner
            Frame  at {0, 0}, {1, 0}  size {0.333333, 0}, {0, 5}
          TextButton  "Field of view +"  text "+"  size {0, 34}, {0, 34}
            UICorner
            UIPadding
the race's keys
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
        TextButton  text "Driving"  size {1, 0}, {0, 34}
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
        TextLabel  text "In the car"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          Frame  size {1, -156}, {0, 0}
            UIListLayout
            TextLabel  text "Drive"  size {1, 0}, {0, 0}
          TextButton  "Keys.drive, up"  text ""  size {0, 150}, {0, 42}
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
            TextLabel  text "Steer left"  size {1, 0}, {0, 0}
          TextButton  "Keys.drive, left"  text ""  size {0, 150}, {0, 42}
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
            TextLabel  text "Brake"  size {1, 0}, {0, 0}
          TextButton  "Keys.drive, down"  text ""  size {0, 150}, {0, 42}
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
            TextLabel  text "Steer right"  size {1, 0}, {0, 0}
          TextButton  "Keys.drive, right"  text ""  size {0, 150}, {0, 42}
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
            TextLabel  text "Brake, another key"  size {1, 0}, {0, 0}
          TextButton  "Keys.gas, down"  text ""  size {0, 150}, {0, 42}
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
            TextLabel  text "Drive, another key"  size {1, 0}, {0, 0}
          TextButton  "Keys.gas, up"  text ""  size {0, 150}, {0, 42}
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
            TextLabel  text "Slide"  size {1, 0}, {0, 0}
          TextButton  "Keys.slide"  text ""  size {0, 150}, {0, 42}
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
            TextLabel  text "Jet"  size {1, 0}, {0, 0}
          TextButton  "Keys.jet"  text ""  size {0, 150}, {0, 42}
            UICorner
            UIPadding
            Frame  at {0.5, 0}, {0.5, 0}  size {0, 0}, {0, 0}
              TextLabel  text "Shift"  size {0, 26}, {0, 26}
                UICorner
                UIPadding
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          Frame  size {1, -156}, {0, 0}
            UIListLayout
            TextLabel  text "Jack"  size {1, 0}, {0, 0}
          TextButton  "Keys.jack"  text ""  size {0, 150}, {0, 42}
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
            TextLabel  text "Back on the road"  size {1, 0}, {0, 0}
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
            TextLabel  text "Computer drivers"  size {1, 0}, {0, 0}
          TextButton  "Keys.rivals"  text ""  size {0, 150}, {0, 42}
            UICorner
            UIPadding
            Frame  at {0.5, 0}, {0.5, 0}  size {0, 0}, {0, 0}
              TextLabel  text "C"  size {0, 26}, {0, 26}
                UICorner
                UIPadding
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          Frame  size {1, -156}, {0, 0}
            UIListLayout
            TextLabel  text "The computer drives"  size {1, 0}, {0, 0}
          TextButton  "Keys.watch"  text ""  size {0, 150}, {0, 42}
            UICorner
            UIPadding
            Frame  at {0.5, 0}, {0.5, 0}  size {0, 0}, {0, 0}
              TextLabel  text "P"  size {0, 26}, {0, 26}
                UICorner
                UIPadding
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          Frame  size {1, -156}, {0, 0}
            UIListLayout
            TextLabel  text "Forces as arrows"  size {1, 0}, {0, 0}
          TextButton  "Keys.arrows"  text ""  size {0, 150}, {0, 42}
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
            TextLabel  text "View"  size {1, 0}, {0, 0}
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
            TextLabel  text "A gear down"  size {1, 0}, {0, 0}
          TextButton  "Keys.down"  text ""  size {0, 150}, {0, 42}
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
            TextLabel  text "A gear up"  size {1, 0}, {0, 0}
          TextButton  "Keys.up"  text ""  size {0, 150}, {0, 42}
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
            TextLabel  text "The car changes gears"  size {1, 0}, {0, 0}
          TextButton  "Keys.gears"  text ""  size {0, 150}, {0, 42}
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
            TextLabel  text "All keys on the screen"  size {1, 0}, {0, 0}
          TextButton  "Keys.help"  text ""  size {0, 150}, {0, 42}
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
            TextLabel  text "Hints, or none"  size {1, 0}, {0, 0}
          TextButton  "Keys.leads"  text ""  size {0, 150}, {0, 42}
            UICorner
            UIPadding
            Frame  at {0.5, 0}, {0.5, 0}  size {0, 0}, {0, 0}
              TextLabel  text "N"  size {0, 26}, {0, 26}
                UICorner
                UIPadding
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          Frame  size {1, -156}, {0, 0}
            UIListLayout
            TextLabel  text "Keys or mouse steer"  size {1, 0}, {0, 0}
          TextButton  "Wheel.steers"  text ""  size {0, 150}, {0, 42}
            UICorner
            UIPadding
            Frame  at {0.5, 0}, {0.5, 0}  size {0, 0}, {0, 0}
              TextLabel  text "M"  size {0, 26}, {0, 26}
                UICorner
                UIPadding
what the race's picture can do without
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
        TextButton  text "Driving"  size {1, 0}, {0, 34}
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
        TextButton  text "Driving"  size {1, 0}, {0, 34}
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
          TextLabel  text "Airborne Sound, Bluezone Corporation, Coll Anderson, Digital Rain Lab, Justsoundeffects, Pole Position, Pole Position Production, SoundBits"  size {1, 0}, {0, 0}
          TextLabel  text "The race's sounds, cut and layered from the Sonniss GameAudioGDC bundles, 2015 to 2024. Sonniss GameAudioGDC, free in games"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Fupi"  size {1, 0}, {0, 0}
          TextLabel  text "Elevate, its tracks put together anew as layers. CC0"  size {1, 0}, {0, 0}
