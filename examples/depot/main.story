a place that is being taken
  ScreenGui  "Story"
    Frame  size {1, 0}, {0, 0}
      UIListLayout
      TextLabel  text "Ore field"  size {1, 0}, {0, 0}
      TextLabel  text "ore for cars"  size {1, 0}, {0, 0}
      Frame  size {0, 90}, {0, 6}
        Frame  size {0.6, 0}, {1, 0}

  small  computer: "ore for cars" is 14 high, too small to read there
  small  TV: "Ore field" is 18 high, too small to read there (1 more like it)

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
      TextLabel  text "Hold on, and push at their base"  size {1, 0}, {0, 0}
      TextLabel  text "Men a minute: 30 to us, 15 to them.  Fallen: 0 of ours, 0 of theirs"  size {1, 0}, {0, 0}
      TextLabel  text "We hold the Crossroads"  size {1, 0}, {0, 0}
      Frame  size {1, 0}, {0, 0}
        UISizeConstraint
        UIPadding
        UIListLayout
        TextLabel  text "Machine gunners under fire by the Crossroads. Look:"  size {1, -32}, {0, 0}
        InputActionLabel  size {0, 26}, {0, 26}
    TextButton  "Map"  text ""  at {1, -10}, {1, -48}  size {0, 210}, {0, 210}

  small  computer: "Lookout" is 17 high, too small to read there
  small  computer: "Crossroads" is 17 high, too small to read there
  small  computer: "Ore field" is 17 high, too small to read there
  small  computer: "Men a minute: 30 to us, 15 to them. Fall..." is 14 high, too small to read there
  small  TV: "Lookout" is 25 high, too small to read there
  small  TV: "Crossroads" is 25 high, too small to read there
  small  TV: "Ore field" is 25 high, too small to read there
  small  TV: "Men a minute: 30 to us, 15 to them. Fall..." is 21 high, too small to read there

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
          InputActionLabel  size {0, 26}, {0, 26}
          TextLabel  text "pick"  size {0, 0}, {0, 0}
        Frame  size {0, 0}, {0, 0}
          UIListLayout
          InputActionLabel  size {0, 26}, {0, 26}
          TextLabel  text "all"  size {0, 0}, {0, 0}
        Frame  size {0, 0}, {0, 0}
          UIListLayout
          InputActionLabel  size {0, 26}, {0, 26}
          TextLabel  text "guns: fire at a place"  size {0, 0}, {0, 0}
        Frame  size {0, 0}, {0, 0}
          UIListLayout
          InputActionLabel  size {0, 26}, {0, 26}
          TextLabel  text "send, drag for a front"  size {0, 0}, {0, 0}
        Frame  size {0, 0}, {0, 0}
          UIListLayout
          InputActionLabel  size {0, 26}, {0, 26}
          TextLabel  text "run there"  size {0, 0}, {0, 0}
        Frame  size {0, 0}, {0, 0}
          UIListLayout
          InputActionLabel  size {0, 26}, {0, 26}
          TextLabel  text "hold to the last"  size {0, 0}, {0, 0}
        Frame  size {0, 0}, {0, 0}
          UIListLayout
          InputActionLabel  size {0, 26}, {0, 26}
          TextLabel  text "stop"  size {0, 0}, {0, 0}
        Frame  size {0, 0}, {0, 0}
          UIListLayout
          InputActionLabel  size {0, 26}, {0, 26}
          TextLabel  text "one after another"  size {0, 0}, {0, 0}
