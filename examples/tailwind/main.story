the instruments, parked
  ScreenGui  "Story"
    Frame  size {1, 0}, {1, 0}
      Frame  at {0.5, 0}, {0.5, 0}  size {0, 220}, {0, 220}
        UICorner
        Frame  at {0.5, 0}, {0.5, 0}  size {0, 700}, {0, 700}
          Frame  at {0, 0}, {0.5, 0}  size {1, 0}, {0.5, 0}
          Frame  at {0, 0}, {0.5, -1}  size {1, 0}, {0, 2}
        Frame  at {0.5, 0}, {0.5, 0}  size {0, 90}, {0, 4}
        Frame  at {0.5, 0}, {0.5, 0}  size {0, 8}, {0, 8}
      Frame  at {0.5, -270}, {0.5, -70}  size {0, 130}, {0, 140}
        UICorner
        UIPadding
        TextLabel  text "SPD kt"  size {1, 0}, {0.2, 0}
        TextLabel  text "0"  at {0, 0}, {0.2, 0}  size {1, 0}, {0.45, 0}
        TextLabel  text "AOA 0°  1 g"  at {0, 0}, {0.7, 0}  size {1, 0}, {0.25, 0}
      Frame  at {0.5, 140}, {0.5, -70}  size {0, 150}, {0, 140}
        UICorner
        UIPadding
        TextLabel  text "ALT ft"  size {1, 0}, {0.2, 0}
        TextLabel  text "0"  at {0, 0}, {0.2, 0}  size {1, 0}, {0.45, 0}
        TextLabel  text "VS 0"  at {0, 0}, {0.7, 0}  size {1, 0}, {0.25, 0}
      Frame  at {0.5, -70}, {0, 12}  size {0, 140}, {0, 46}
        UICorner
        UIPadding
        TextLabel  text "HDG 0°"  size {1, 0}, {1, 0}
      Frame  at {0.5, -380}, {1, -96}  size {0, 760}, {0, 40}
        UICorner
        UIPadding
        TextLabel  text "  PWR 0%  FLAPS 0%  GEAR DOWN  FUEL 100%  TRIM 0  PARK"  size {1, 0}, {1, 0}
      Frame  at {0.5, -300}, {1, -140}  size {0, 600}, {0, 40}
        UICorner
        UIPadding
        TextLabel  text " RWY   0°  0 km"  size {1, 0}, {1, 0}
      Frame  at {0.5, 0}, {0, 90}  size {0, 220}, {0, 200}
        UIListLayout

  small  TV: "SPD kt" is 25 high, too small to read there (1 more like it)
  small  TV: "ALT ft" is 25 high, too small to read there

the instruments, once the plane climbs out
  ScreenGui  "Story"
    Frame  size {1, 0}, {1, 0}
      Frame  at {0.5, 0}, {0.5, 0}  size {0, 220}, {0, 220}
        UICorner
        Frame  at {0.5, 0}, {0.5, 0}  size {0, 700}, {0, 700}
          Frame  at {0, 0}, {0.5, 0}  size {1, 0}, {0.5, 0}
          Frame  at {0, 0}, {0.5, -1}  size {1, 0}, {0, 2}
        Frame  at {0.5, 0}, {0.5, 0}  size {0, 90}, {0, 4}
        Frame  at {0.5, 0}, {0.5, 0}  size {0, 8}, {0, 8}
      Frame  at {0.5, -270}, {0.5, -70}  size {0, 130}, {0, 140}
        UICorner
        UIPadding
        TextLabel  text "SPD kt"  size {1, 0}, {0.2, 0}
        TextLabel  text "96"  at {0, 0}, {0.2, 0}  size {1, 0}, {0.45, 0}
        TextLabel  text "AOA 0°  1 g"  at {0, 0}, {0.7, 0}  size {1, 0}, {0.25, 0}
      Frame  at {0.5, 140}, {0.5, -70}  size {0, 150}, {0, 140}
        UICorner
        UIPadding
        TextLabel  text "ALT ft"  size {1, 0}, {0.2, 0}
        TextLabel  text "1,200"  at {0, 0}, {0.2, 0}  size {1, 0}, {0.45, 0}
        TextLabel  text "VS 0"  at {0, 0}, {0.7, 0}  size {1, 0}, {0.25, 0}
      Frame  at {0.5, -70}, {0, 12}  size {0, 140}, {0, 46}
        UICorner
        UIPadding
        TextLabel  text "HDG 270°"  size {1, 0}, {1, 0}
      Frame  at {0.5, -380}, {1, -96}  size {0, 760}, {0, 40}
        UICorner
        UIPadding
        TextLabel  text "Trainer  PWR 85%  FLAPS 25%  GEAR UP  FUEL 90%  TRIM 0"  size {1, 0}, {1, 0}
      Frame  at {0.5, -300}, {1, -140}  size {0, 600}, {0, 40}
        UICorner
        UIPadding
        TextLabel  text " RWY   0°  0 km"  size {1, 0}, {1, 0}
      Frame  at {0.5, 0}, {0, 90}  size {0, 220}, {0, 200}
        UIListLayout

  small  TV: "SPD kt" is 25 high, too small to read there (1 more like it)
  small  TV: "ALT ft" is 25 high, too small to read there

