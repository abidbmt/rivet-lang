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
how one looks round in the crypt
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
          TextButton  "Field of view bar"  text "54°"  size {0, 170}, {0, 34}
            UICorner
            Frame  at {0, 0}, {1, 0}  size {0.5, 0}, {0, 5}
          TextButton  "Field of view +"  text "+"  size {0, 34}, {0, 34}
            UICorner
            UIPadding
the crypt's keys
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
        TextLabel  text "In the crypt"  size {1, 0}, {0, 0}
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
            TextLabel  text "Run"  size {1, 0}, {0, 0}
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
            TextLabel  text "Light blow"  size {1, 0}, {0, 0}
          TextButton  "Keys.cut"  text ""  size {0, 150}, {0, 42}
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
            TextLabel  text "Heavy blow"  size {1, 0}, {0, 0}
          TextButton  "Keys.heavy"  text ""  size {0, 150}, {0, 42}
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
            TextLabel  text "Shield"  size {1, 0}, {0, 0}
          TextButton  "Keys.guard"  text ""  size {0, 150}, {0, 42}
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
            TextLabel  text "Help a friend, open the chest"  size {1, 0}, {0, 0}
          TextButton  "Keys.help"  text ""  size {0, 150}, {0, 42}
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
            TextLabel  text "What you own"  size {1, 0}, {0, 0}
          TextButton  "Menu.things"  text ""  size {0, 150}, {0, 42}
            UICorner
            UIPadding
            Frame  at {0.5, 0}, {0.5, 0}  size {0, 0}, {0, 0}
              TextLabel  text "C"  size {0, 26}, {0, 26}
                UICorner
                UIPadding
what the crypt's picture can do without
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
          TextLabel  text "ACCAD, The Ohio State University"  size {1, 0}, {0, 0}
          TextLabel  text "Open Motion Project: some of its walks, runs and turns, changed. CC BY 3.0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Ian Mason"  size {1, 0}, {0, 0}
          TextLabel  text "The 100STYLE Dataset: some of its walks, runs and turns, changed. CC BY 4.0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "344 Audio, BluezoneCorp, Bottle Rocket Fx, Coll Anderson, Conor Bradley, Double Trouble Audio, Eiravaein Works, Epic Stock Media, Game Audio Factory,"  size {1, 0}, {0, 0}
          TextLabel  text "Gamemaster Audio, Glitchedtones, Hzandbits, InMotionAudio, InspectorJ, Jake Fielding, Joshua Reinhardt, Justsoundeffects, L.A. Sounds, Levan Nadashvili,"  size {1, 0}, {0, 0}
          TextLabel  text "Matt Script, Olivier Girardot, Phase 4 Libraries, Pole Position Production, RDGSFX002, Red Libraries, Robert Cordova, Rock The Speakerbox, Shapeforms,"  size {1, 0}, {0, 0}
          TextLabel  text "ShapingWaves, SmartSoundFX, SoundBits, SoundFxwizard, Soundopolis, Soundrangers, Sounds Great, Studio 23, The AudioVille, The Chris Alan, The Sound Keeper,"  size {1, 0}, {0, 0}
          TextLabel  text "TheLibrarybyEmptySea, Timothy McHugh, Tovusound, Wav Junction Sound Effects"  size {1, 0}, {0, 0}
          TextLabel  text "The sounds, cut and layered from the Sonniss GameAudioGDC bundles, 2015 to 2026. Sonniss GameAudioGDC, free in games"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Rob Tuytel"  size {1, 0}, {0, 0}
          TextLabel  text "rock 08, changed · sandstone cracks, changed · plastered stone wall, changed. CC0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Rico Cilliers"  size {1, 0}, {0, 0}
          TextLabel  text "treasure chest, changed. CC0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Benny Weimer"  size {1, 0}, {0, 0}
          TextLabel  text "gothic statue, changed. CC0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Blueprint Games (Vahil)"  size {1, 0}, {0, 0}
          TextLabel  text "Knight, changed: a coat with a skirt, closed fists and bones. CC BY 4.0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "mykola (fedotov2002nikolai)"  size {1, 0}, {0, 0}
          TextLabel  text "Knight with spear and shield: the shield, changed. CC BY 4.0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "soidev"  size {1, 0}, {0, 0}
          TextLabel  text "Skeleton, changed: thicker bones, closed fists, rags and joints. CC BY 4.0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "DJMaesen (bumstrum)"  size {1, 0}, {0, 0}
          TextLabel  text "Strong Knight, changed: a red robe, closed fists. CC BY 4.0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "CGenesis"  size {1, 0}, {0, 0}
          TextLabel  text "Viking/Medieval Game Character: the round shield, changed. CC BY 4.0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "SJunior3d"  size {1, 0}, {0, 0}
          TextLabel  text "Troll, changed: other colours, closed fists. CC BY 4.0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Quaternius"  size {1, 0}, {0, 0}
          TextLabel  text "Universal Animation Library 2: the cut and the back cut measured from it, changed. CC0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Carnegie Mellon University"  size {1, 0}, {0, 0}
          TextLabel  text "Graphics Lab Motion Capture Database, created with funding from NSF EIA-0196217: two people chopping wood and one with a bat measured from it,"  size {1, 0}, {0, 0}
          TextLabel  text "changed. Free to change and use, also in what is sold; the recordings themselves may not be resold"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Adobe, Mixamo"  size {1, 0}, {0, 0}
          TextLabel  text "Pro Sword And Shield Pack, blows changed for the knight. Mixamo, free in games, not to be handed on as files"  size {1, 0}, {0, 0}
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
        TextLabel  text "First blow: 28.0 → 32.0 harm"  size {1, 0}, {0, 0}
        TextLabel  text "      28.0 yours"  size {1, 0}, {0, 0}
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
