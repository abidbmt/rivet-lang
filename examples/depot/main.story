a place that is being taken
  ScreenGui  "Story"
    Frame  at {0.5, 0}, {0.25, 0}  size {0, 0}, {0, 0}
      UIStroke
      UIPadding
      UIListLayout
      TextLabel  text "Ore field"  size {0, 0}, {0, 0}
      TextLabel  text "ore for cars"  size {0, 0}, {0, 0}
      Frame  size {0, 90}, {0, 6}
        Frame  size {0.6, 0}, {1, 0}

  small  TV: "Ore field" is 24 high, too small to read there (1 more like it)

their base from high up
  ScreenGui  "Story"
    Frame  at {0.5, 0}, {0.25, 0}  size {0, 0}, {0, 0}
      UIStroke
      UIPadding
      UIListLayout
      TextLabel  text "Their base"  size {0, 0}, {0, 0}

  small  TV: "Their base" is 24 high, too small to read there

the war from above
  ScreenGui  "War"
    UIScale
    Frame  at {0, 0}, {0, 62}  size {1, -0}, {0, 0}
      UISizeConstraint
      UIPadding
      UIListLayout
      Frame  size {1, 0}, {0, 0}
        UIListLayout
        Frame  size {0, 0}, {0, 0}
          UIPadding
          TextLabel  text "Lookout"  size {0, 0}, {0, 0}
        Frame  size {0, 0}, {0, 0}
          UIPadding
          TextLabel  text "Crossroads"  size {0, 0}, {0, 0}
        Frame  size {0, 0}, {0, 0}
          UIPadding
          TextLabel  text "Ore field"  size {0, 0}, {0, 0}
      TextLabel  text "Hold on, and push at their base"  size {0, 0}, {0, 0}
        UIPadding
      TextLabel  text "Men a minute: 30 to us, 15 to them.  Fallen: 0 of ours, 0 of theirs"  size {0, 0}, {0, 0}
        UIPadding
      TextLabel  text "We hold the Crossroads"  size {0, 0}, {0, 0}
        UIPadding
      Frame  size {1, 0}, {0, 0}
        UISizeConstraint
        UIPadding
        UIListLayout
        TextLabel  text "Machine gunners under fire by the Crossroads. Look:"  size {1, -76}, {0, 0}
        Frame  size {0, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Space"  size {0, 24}, {0, 24}
            UICorner
            UIPadding
    TextButton  "Map"  text ""  at {1, -10}, {1, -48}  size {0, 210}, {0, 210}

  small  computer: "Lookout" is 17 high, too small to read there
  small  computer: "Crossroads" is 17 high, too small to read there
  small  computer: "Ore field" is 17 high, too small to read there
  small  TV: "Lookout" is 25 high, too small to read there
  small  TV: "Crossroads" is 25 high, too small to read there
  small  TV: "Ore field" is 25 high, too small to read there

a click that can't be walked to
  ScreenGui  "Hand"
    UIScale
    TextLabel  text "Can't get there"  at {0, 200}, {0, 226}  size {0, 0}, {0, 0}
    Frame  at {0, 100}, {0, 100}  size {0, 100}, {0, 100}
    Frame  at {0, 0}, {1, 0}  size {1, 0}, {0, 0}
      UIListLayout
      TextLabel  text "3 picked"  size {0, 0}, {0, 34}
        UIPadding
      Frame  at {0, 0}, {1, 0}  size {1, 0}, {0, 0}
        UIPadding
        UIListLayout
        Frame  size {0, 0}, {0, 0}
          UIListLayout
          Frame  size {0, 0}, {0, 0}
            UIListLayout
            Frame  size {0, 19}, {0, 27}
              UICorner
              UIStroke
              Frame  at {0, 2}, {0, 2}  size {0.5, -4}, {0.42, 0}
                UICorner
          TextLabel  text "pick"  size {0, 0}, {0, 0}
        Frame  size {0, 0}, {0, 0}
          UIListLayout
          Frame  size {0, 0}, {0, 0}
            UIListLayout
            TextLabel  text "G"  size {0, 24}, {0, 24}
              UICorner
              UIPadding
          TextLabel  text "all"  size {0, 0}, {0, 0}
        Frame  size {0, 0}, {0, 0}
          UIListLayout
          Frame  size {0, 0}, {0, 0}
            UIListLayout
            TextLabel  text "F"  size {0, 24}, {0, 24}
              UICorner
              UIPadding
          TextLabel  text "guns: fire at a place"  size {0, 0}, {0, 0}
        Frame  size {0, 0}, {0, 0}
          UIListLayout
          Frame  size {0, 0}, {0, 0}
            UIListLayout
            Frame  size {0, 19}, {0, 27}
              UICorner
              UIStroke
              Frame  at {0.5, 2}, {0, 2}  size {0.5, -4}, {0.42, 0}
                UICorner
          TextLabel  text "send, drag for a front"  size {0, 0}, {0, 0}
        Frame  size {0, 0}, {0, 0}
          UIListLayout
          Frame  size {0, 0}, {0, 0}
            UIListLayout
            TextLabel  text "R"  size {0, 24}, {0, 24}
              UICorner
              UIPadding
          TextLabel  text "run there"  size {0, 0}, {0, 0}
        Frame  size {0, 0}, {0, 0}
          UIListLayout
          Frame  size {0, 0}, {0, 0}
            UIListLayout
            TextLabel  text "H"  size {0, 24}, {0, 24}
              UICorner
              UIPadding
          TextLabel  text "hold to the last"  size {0, 0}, {0, 0}
        Frame  size {0, 0}, {0, 0}
          UIListLayout
          Frame  size {0, 0}, {0, 0}
            UIListLayout
            TextLabel  text "X"  size {0, 24}, {0, 24}
              UICorner
              UIPadding
          TextLabel  text "stop"  size {0, 0}, {0, 0}
        Frame  size {0, 0}, {0, 0}
          UIListLayout
          Frame  size {0, 0}, {0, 0}
            UIListLayout
            TextLabel  text "Shift"  size {0, 24}, {0, 24}
              UICorner
              UIPadding
          TextLabel  text "one after another"  size {0, 0}, {0, 0}
how one looks over the depot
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
          TextLabel  text "How fast the view moves"  size {1, -256}, {0, 0}
          TextButton  "How fast the view moves −"  text "−"  size {0, 34}, {0, 34}
            UICorner
            UIPadding
          TextButton  "How fast the view moves bar"  text "1.00"  size {0, 170}, {0, 34}
            UICorner
            Frame  at {0, 0}, {1, 0}  size {0.272727, 0}, {0, 5}
          TextButton  "How fast the view moves +"  text "+"  size {0, 34}, {0, 34}
            UICorner
            UIPadding
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "The screen's edge moves it"  size {1, -256}, {0, 0}
          TextButton  "The screen's edge moves it −"  text "−"  size {0, 34}, {0, 34}
            UICorner
            UIPadding
          TextButton  "The screen's edge moves it bar"  text "Yes"  size {0, 170}, {0, 34}
            UICorner
            Frame  at {0, 0}, {1, 0}  size {1, 0}, {0, 5}  hidden
          TextButton  "The screen's edge moves it +"  text "+"  size {0, 34}, {0, 34}
            UICorner
            UIPadding
the depot's keys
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
        TextLabel  text "Over the field"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          Frame  size {1, -156}, {0, 0}
            UIListLayout
            TextLabel  text "Up"  size {1, 0}, {0, 0}
          TextButton  "Camera.pan, up"  text ""  size {0, 150}, {0, 42}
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
          TextButton  "Camera.pan, left"  text ""  size {0, 150}, {0, 42}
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
            TextLabel  text "Down"  size {1, 0}, {0, 0}
          TextButton  "Camera.pan, down"  text ""  size {0, 150}, {0, 42}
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
          TextButton  "Camera.pan, right"  text ""  size {0, 150}, {0, 42}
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
            TextLabel  text "Pick a squad"  size {1, 0}, {0, 0}
          TextButton  "Hand.pick"  text ""  size {0, 150}, {0, 42}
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
            TextLabel  text "Send it"  size {1, 0}, {0, 0}
          TextButton  "Hand.send"  text ""  size {0, 150}, {0, 42}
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
            TextLabel  text "Run there"  size {1, 0}, {0, 0}
          TextButton  "Hand.run"  text ""  size {0, 150}, {0, 42}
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
            TextLabel  text "Shell a place"  size {1, 0}, {0, 0}
          TextButton  "Hand.shell"  text ""  size {0, 150}, {0, 42}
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
            TextLabel  text "Hold"  size {1, 0}, {0, 0}
          TextButton  "Hand.hold"  text ""  size {0, 150}, {0, 42}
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
            TextLabel  text "Stop"  size {1, 0}, {0, 0}
          TextButton  "Hand.stop"  text ""  size {0, 150}, {0, 42}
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
            TextLabel  text "Pick all"  size {1, 0}, {0, 0}
          TextButton  "Hand.all"  text ""  size {0, 150}, {0, 42}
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
            TextLabel  text "Pick another as well"  size {1, 0}, {0, 0}
          TextButton  "Hand.also"  text ""  size {0, 150}, {0, 42}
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
            TextLabel  text "Look where they call"  size {1, 0}, {0, 0}
          TextButton  "Call.look"  text ""  size {0, 150}, {0, 42}
            UICorner
            UIPadding
            Frame  at {0.5, 0}, {0.5, 0}  size {0, 0}, {0, 0}
              TextLabel  text "Space"  size {0, 26}, {0, 26}
                UICorner
                UIPadding
what the depot's picture can do without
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
          TextLabel  text "Airborne Sound, BlueZone, DavidDumais, Double Trouble Audio, Eiravaein Works, Fascinated Sound, Kpow Sounds, Pole Position, Sergey Eybog, Soundopolis"  size {1, 0}, {0, 0}
          TextLabel  text "Guns, shells, blasts, the factory and the radio's noise, cut and layered from the Sonniss GameAudioGDC bundles, 2015 to 2024. Sonniss GameAudioGDC,"  size {1, 0}, {0, 0}
          TextLabel  text "free in games"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "hexgrad"  size {1, 0}, {0, 0}
          TextLabel  text "The radio's words, said by Kokoro-82M with its stock voices: a program's, and no real person's. Apache 2.0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "344 Audio, 3maze, Alexander Kopeikin, Articulated Sounds, Audiobeast, Audionym, BlueZone, Bottle Rocket Fx, Coll Anderson, Detunized, Double Trouble Audio,"  size {1, 0}, {0, 0}
          TextLabel  text "Gamemaster Audio, Hzandbits, Ivo Vicic, Jake Fielding, Joshua Reinhardt, Justsoundeffects, Levan Nadashvili, Matt Script, Mechanical Wave, Mindful Audio,"  size {1, 0}, {0, 0}
          TextLabel  text "Olivier Girardot, PMSFX, Pole Position, Pole Position Production, SculpTunes, SoundBits, SoundMorph, Soundopolis, Soundrangers, The Sound Pack Tree,"  size {1, 0}, {0, 0}
          TextLabel  text "Tovusound"  size {1, 0}, {0, 0}
          TextLabel  text "Rifles, cries and the wind: the farm's, cut and layered from the Sonniss GameAudioGDC bundles, 2015 to 2024. Sonniss GameAudioGDC, free in games"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "3maze, BlueZone, Charlie Atanasyan, DavidDumais, Digital Rain Lab, Eneas Mentzel, FLYSOUND, Fascinated Sound, Gamemaster Audio, Hzandbits, Ivo Vicic,"  size {1, 0}, {0, 0}
          TextLabel  text "Justsoundeffects, Pole Position, Pole Position Production, RZ Post, Raconteur Sound, Sound Spark, SoundHolder, Soundrangers"  size {1, 0}, {0, 0}
          TextLabel  text "A car's engine and its end, and birds: the road's, cut and layered from the Sonniss GameAudioGDC bundles, 2016 to 2024. Sonniss GameAudioGDC,"  size {1, 0}, {0, 0}
          TextLabel  text "free in games"  size {1, 0}, {0, 0}
