whose side you are on
  ScreenGui  "Told"
    UIScale
    TextLabel  text "You wear grey, the enemy wears brown."  at {0.5, 0}, {0.24, 0}  size {0, 0}, {0, 0}
      UICorner
      UIPadding
      UISizeConstraint
the key that shows how you were hit
  ScreenGui  "Again"
    UIScale
    Frame  at {0.5, 0}, {0, 12}  size {0, 1680}, {0, 0}
      UIListLayout
      TextLabel  text ""  size {0, 0}, {0, 0}  hidden
        UICorner
        UIPadding
        UISizeConstraint
    Frame  at {0.5, 0}, {0.32, 0}  size {0, 1680}, {0, 0}
      UIListLayout
      TextLabel  text ""  size {0, 0}, {0, 0}  hidden
        UICorner
        UIPadding
        UISizeConstraint
      TextLabel  text "K: see it again"  size {0, 0}, {0, 0}
        UICorner
        UIPadding
        UISizeConstraint
how you were hit, shown again
  ScreenGui  "Again"
    UIScale
    Frame  at {0.5, 0}, {0, 12}  size {0, 864}, {0, 0}
      UIListLayout
      TextLabel  text "As the one who shot you saw it, at half speed"  size {0, 0}, {0, 0}
        UICorner
        UIPadding
        UISizeConstraint
    Frame  at {0, 216}, {1, -12}  size {0, 864}, {0, 0}
      UIListLayout
      TextLabel  text "Hit in the chest from 84 metres.
  You had been in sight for 1.2 s."  size {0, 0}, {0, 0}
        UICorner
        UIPadding
        UISizeConstraint
      TextLabel  text "K: see it again"  size {0, 0}, {0, 0}
        UICorner
        UIPadding
        UISizeConstraint
the farm's keys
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
        TextLabel  text "On your feet"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          Frame  size {1, -156}, {0, 0}
            UIListLayout
            TextLabel  text "Forward"  size {1, 0}, {0, 0}
          TextButton  "Keys.walk, up"  text ""  size {0, 150}, {0, 42}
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
            TextLabel  text "Left"  size {1, 0}, {0, 0}
          TextButton  "Keys.walk, left"  text ""  size {0, 150}, {0, 42}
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
            TextLabel  text "Back"  size {1, 0}, {0, 0}
          TextButton  "Keys.walk, down"  text ""  size {0, 150}, {0, 42}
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
            TextLabel  text "Right"  size {1, 0}, {0, 0}
          TextButton  "Keys.walk, right"  text ""  size {0, 150}, {0, 42}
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
            TextLabel  text "Lean left"  size {1, 0}, {0, 0}
          TextButton  "Keys.lean, down"  text ""  size {0, 150}, {0, 42}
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
            TextLabel  text "Lean right"  size {1, 0}, {0, 0}
          TextButton  "Keys.lean, up"  text ""  size {0, 150}, {0, 42}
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
            TextLabel  text "Run, and hold your breath"  size {1, 0}, {0, 0}
          TextButton  "Keys.run"  text ""  size {0, 150}, {0, 42}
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
            TextLabel  text "Look closely, or fold the scope in"  size {1, 0}, {0, 0}
          TextButton  "Keys.closely"  text ""  size {0, 150}, {0, 42}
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
            TextLabel  text "Crouch"  size {1, 0}, {0, 0}
          TextButton  "Keys.crouch"  text ""  size {0, 150}, {0, 42}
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
            TextLabel  text "Lie down"  size {1, 0}, {0, 0}
          TextButton  "Keys.prone"  text ""  size {0, 150}, {0, 42}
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
            TextLabel  text "Climb"  size {1, 0}, {0, 0}
          TextButton  "Keys.climb"  text ""  size {0, 150}, {0, 42}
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
            TextLabel  text "Aim"  size {1, 0}, {0, 0}
          TextButton  "Keys.aim"  text ""  size {0, 150}, {0, 42}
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
            TextLabel  text "Reload"  size {1, 0}, {0, 0}
          TextButton  "Keys.reload"  text ""  size {0, 150}, {0, 42}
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
            TextLabel  text "Single shots or bursts"  size {1, 0}, {0, 0}
          TextButton  "Keys.switch"  text ""  size {0, 150}, {0, 42}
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
            TextLabel  text "See your death again"  size {1, 0}, {0, 0}
          TextButton  "Watch.again"  text ""  size {0, 150}, {0, 42}
            UICorner
            UIPadding
            Frame  at {0.5, 0}, {0.5, 0}  size {0, 0}, {0, 0}
              TextLabel  text "K"  size {0, 26}, {0, 26}
                UICorner
                UIPadding
how one looks round in the farm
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
what the farm's picture can do without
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
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Short grass"  size {1, -256}, {0, 0}
          TextButton  "Short grass −"  text "−"  size {0, 34}, {0, 34}
            UICorner
            UIPadding
          TextButton  "Short grass bar"  text "All"  size {0, 170}, {0, 34}
            UICorner
            Frame  at {0, 0}, {1, 0}  size {1, 0}, {0, 5}  hidden
          TextButton  "Short grass +"  text "+"  size {0, 34}, {0, 34}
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
          TextLabel  text "Greg Zaal (photo), Jarod Guest (sky edits)"  size {1, 0}, {0, 0}
          TextLabel  text "kloofendal 38d partly cloudy puresky. CC0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "DJMaesen"  size {1, 0}, {0, 0}
          TextLabel  text "The hands of fps animated carbine; the rifle and all the moves are our own · The hands of fps animated carbine, without their sleeves; the rifle is our own. CC BY 4.0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Coll Anderson, 3maze, Audiobeast, Levan Nadashvili, Pole Position Production, Double Trouble Audio, Gamemaster Audio, Soundrangers, BlueZone,"  size {1, 0}, {0, 0}
          TextLabel  text "Olivier Girardot, SculpTunes, Pole Position, Tovusound, The Sound Pack Tree"  size {1, 0}, {0, 0}
          TextLabel  text "The sounds in it, cut and layered from the Sonniss GameAudioGDC bundles, 2015 to 2020. Sonniss GameAudioGDC, free in games"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "ACCAD, The Ohio State University"  size {1, 0}, {0, 0}
          TextLabel  text "Open Motion Project: eleven steps measured from it, and the middle of many more, changed. CC BY 3.0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Gustavo Eggert Boehs, Milton Luiz Horn Vieira, Flavio Andalo and Wiliam Machado de Andrade, UFSC"  size {1, 0}, {0, 0}
          TextLabel  text "Locomotion Dataset: the middle of many walked and run steps, measured from it. May be included in products that are sold; the recordings themselves may not be resold"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Carnegie Mellon University"  size {1, 0}, {0, 0}
          TextLabel  text "Graphics Lab Motion Capture Database, created with funding from NSF EIA-0196217: steps on stairs measured from it, changed. Free to change and use,"  size {1, 0}, {0, 0}
          TextLabel  text "also in what is sold; the recordings themselves may not be resold"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Versilian Studios (the recordings: Sam Gossner, Simon Dalzell)"  size {1, 0}, {0, 0}
          TextLabel  text "The farm's theme, our own, played with the recordings of VSCO 2 Community Edition 1.1. CC0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Microsoft"  size {1, 0}, {0, 0}
          TextLabel  text "Military Male 04 of Microsoft Rocketbox, changed; the rifle he carries is our own. MIT"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "344 Audio, 3maze, Alexander Kopeikin, Articulated Sounds, Audiobeast, Audionym, BlueZone, Bottle Rocket Fx, Coll Anderson, Detunized, Double Trouble Audio,"  size {1, 0}, {0, 0}
          TextLabel  text "Gamemaster Audio, Hzandbits, Ivo Vicic, Jake Fielding, Joshua Reinhardt, Justsoundeffects, Levan Nadashvili, Matt Script, Mechanical Wave, Mindful Audio,"  size {1, 0}, {0, 0}
          TextLabel  text "Olivier Girardot, PMSFX, Pole Position, Pole Position Production, SculpTunes, SoundBits, SoundMorph, Soundopolis, Soundrangers, The Sound Pack Tree,"  size {1, 0}, {0, 0}
          TextLabel  text "Tovusound"  size {1, 0}, {0, 0}
          TextLabel  text "The sounds, cut and layered from the Sonniss GameAudioGDC bundles, 2015 to 2024. Sonniss GameAudioGDC, free in games"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Ethan Place"  size {1, 0}, {0, 0}
          TextLabel  text "WoodenTable 01. CC0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Kuutti Siitonen"  size {1, 0}, {0, 0}
          TextLabel  text "painted wooden chair 01 · wicker basket 01 · pot enamel 01. CC0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Kirill Sannikov"  size {1, 0}, {0, 0}
          TextLabel  text "painted wooden cabinet. CC0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Rico Cilliers"  size {1, 0}, {0, 0}
          TextLabel  text "vintage cabinet 01 · brass pot 01 · dry branches medium 01 · grass medium 02 · shrub 01. CC0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "MP"  size {1, 0}, {0, 0}
          TextLabel  text "barrel stove · old tyre. CC0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Anzor Lezhava"  size {1, 0}, {0, 0}
          TextLabel  text "metal jug. CC0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "James Ray Cock"  size {1, 0}, {0, 0}
          TextLabel  text "wooden bucket 01 · wooden bucket 02 · wooden lantern 01 · wooden crate 01. CC0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Blemonade"  size {1, 0}, {0, 0}
          TextLabel  text "rusted spade 01. CC0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Ulan Cabanilla"  size {1, 0}, {0, 0}
          TextLabel  text "wooden axe. CC0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Charles Nderitu"  size {1, 0}, {0, 0}
          TextLabel  text "watering can metal 01. CC0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Balen"  size {1, 0}, {0, 0}
          TextLabel  text "wooden broom. CC0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "L"  size {1, 0}, {0, 0}
          TextLabel  text "rubber boots. CC0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Yann Kervran, Rico Cilliers"  size {1, 0}, {0, 0}
          TextLabel  text "mantel clock 01. CC0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Sean Buckley"  size {1, 0}, {0, 0}
          TextLabel  text "metal jerrycan. CC0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Luca B"  size {1, 0}, {0, 0}
          TextLabel  text "old bed frame. CC0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Oliver Harries"  size {1, 0}, {0, 0}
          TextLabel  text "wooden bowl 01. CC0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Rob Tuytel, Rico Cilliers"  size {1, 0}, {0, 0}
          TextLabel  text "celandine 01 · dandelion 01 · fern 02 · grass medium 01 · nettle plant · weed plant 02. CC0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Rob Tuytel"  size {1, 0}, {0, 0}
          TextLabel  text "rock 08 · rough wood · white plaster rough 01 · bark brown 02 · brown mud 03 · forrest ground 01 · grass path 3. CC0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Rob Tuytel, Dimitrios Savva"  size {1, 0}, {0, 0}
          TextLabel  text "wood peeling paint weathered. CC0"  size {1, 0}, {0, 0}
