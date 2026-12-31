told who you are
  ScreenGui  "Told"
    UIScale
    TextLabel  text "You are Rasmus Zeller, squad leader of Third Squad. All you know is that."  at {0.5, 0}, {0.13, 0}  size {1, -352}, {0, 0}
the evening is over
  ScreenGui  "Over"
    UIScale
    Frame  size {1, 0}, {1, 0}
      ScrollingFrame  at {0.5, 0}, {0, 72}  size {1, -48}, {1, -120}
        UIListLayout
        TextLabel  text "It is late. The front stays where it is."  size {1, 0}, {0, 0}
        TextLabel  text "41 of ours are dead, and 37 of theirs."  size {1, 0}, {0, 0}
        TextLabel  text "You were"  size {1, 0}, {0, 0}
        TextLabel  text "Rasmus Zeller, Third Squad: dead at 19:10 of a shot in the chest"  size {1, 0}, {0, 0}
        TextLabel  text "Rasmus Zeller, Third Squad: dead at 19:20 of a shot in the chest"  size {1, 0}, {0, 0}
        TextLabel  text "Rasmus Zeller, Third Squad: dead at 19:30 of a shot in the chest"  size {1, 0}, {0, 0}
        TextLabel  text "Rasmus Zeller, Third Squad: dead at 19:40 of a shot in the chest"  size {1, 0}, {0, 0}
        TextLabel  text "Rasmus Zeller, Third Squad: alive"  size {1, 0}, {0, 0}
the first words of a rifleman
  ScreenGui  "First"
    UIScale
    Frame  at {0.5, 0}, {0.24, 0}  size {1, -352}, {0, 0}
      UIListLayout
      TextLabel  text "You are Rasmus Zeller, rifleman of Heron. The valley has to be ours before 20:30."  size {1, 0}, {0, 0}
      TextLabel  text "Go with Wolfgang Petersen, who leads you. Your squad leaves in 30 seconds."  size {1, 0}, {0, 0}
the end of somebody
  ScreenGui  "End"
    UIScale
    Frame  size {1, 0}, {1, 0}
      UIPadding
      UIListLayout
      TextLabel  text "You died, Rasmus Zeller."  size {1, 0}, {0, 0}
      TextLabel  text "Third Squad. 21:47, at the mill by the stream. Dead of a shot in the chest."  size {1, 0}, {0, 0}
      TextLabel  text "The shot came from your left, from 140 metres."  size {1, 0}, {0, 0}
      TextLabel  text "A recruit is on the way: you."  size {1, 0}, {0, 0}
where to and what for
  ScreenGui  "GoalLine"
    UIScale
    Frame  at {0.5, 0}, {0, 6}  size {0, 654}, {0, 0}
      UIListLayout
      TextLabel  text "Take the farm"  size {1, 0}, {0, 0}
      TextLabel  text "Go with Wolfgang Petersen, who leads you."  size {1, 0}, {0, 0}
the map of an officer
  ScreenGui  "Map"
    UIScale
    Frame  at {0, 12}, {0, 6}  size {1, -24}, {1, -18}
      UIPadding
      TextButton  text "Fold it"  at {1, 0}, {0, 0}  size {0, 0}, {0, 34}
        UICorner
        UIPadding
        UISizeConstraint
      Frame  size {1, -140}, {0, 66}
        TextLabel  text "Rasmus Zeller, officer, Heron. It is 19:00. By what you see, you stand at the mill by the stream."  size {1, 0}, {0, 0}
      Frame  at {0.5, 0}, {0, 72}  size {1, 0}, {1, -270}
        UIAspectRatioConstraint
        Frame  "Ground"  size {1, 0}, {1, 0}
          Frame  at {0.218667, 0}, {0.108333, 0}  size {0.0935284, 0}, {0.015, 0}
          Frame  at {0.232, 0}, {0.341667, 0}  size {0.103636, 0}, {0.015, 0}
          Frame  at {0.223333, 0}, {0.591667, 0}  size {0.10558, 0}, {0.015, 0}
          Frame  at {0.216667, 0}, {0.858333, 0}  size {0.117129, 0}, {0.015, 0}
          Frame  at {0.0466667, 0}, {0.555, 0}  size {0.0554831, 0}, {0.00833333, 0}
          Frame  at {0.106667, 0}, {0.516667, 0}  size {0.0738022, 0}, {0.00833333, 0}
          Frame  at {0.163333, 0}, {0.448333, 0}  size {0.0564222, 0}, {0.00833333, 0}
          Frame  at {0.21, 0}, {0.413333, 0}  size {0.0486667, 0}, {0.00833333, 0}
          and 1546 more like it
          TextLabel  text "CAMP"  at {0.04, 0}, {0.451667, 0}  size {0, 0}, {0, 0}
          TextLabel  text "FORD"  at {0.233333, 0}, {0.31, 0}  size {0, 0}, {0, 0}
          TextLabel  text "FARM"  at {0.413333, 0}, {0.485, 0}  size {0, 0}, {0, 0}
          TextLabel  text "SAWMILL"  at {0.573333, 0}, {0.26, 0}  size {0, 0}, {0, 0}
          TextLabel  text "HAMLET"  at {0.74, 0}, {0.493333, 0}  size {0, 0}, {0, 0}
          TextLabel  text "DEPOT"  at {0.913333, 0}, {0.326667, 0}  size {0, 0}, {0, 0}
        Frame  "Way"  size {1, 0}, {1, 0}
          Frame  "Stroke"  at {0.53, 0}, {0.741667, 0}  size {0.152315, 3}, {0, 3}
          Frame  "End"  at {0.6, 0}, {0.816667, 0}  size {0, 12}, {0, 12}
          TextLabel  text "Heron: there by 19:20 ?"  at {0.6, 0}, {0.816667, -18}  size {0, 0}, {0, 0}
        TextLabel  text "× enemy"  at {0.166667, 0}, {0.833333, 0}  size {0, 0}, {0, 0}
        Frame  "Way"  size {1, 0}, {1, 0}
      ScrollingFrame  at {0, 0}, {1, -190}  size {1, 0}, {0, 190}
        UIListLayout
        UIPadding
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          Frame  size {1, 0}, {0, 0}
            UIListLayout
            TextButton  text "Fox"  size {0, 0}, {0, 34}
              UICorner
              UIPadding
              UISizeConstraint
            TextButton  text "Heron"  size {0, 0}, {0, 34}
              UICorner
              UIPadding
              UISizeConstraint
            TextButton  text "Badger"  size {0, 0}, {0, 34}
              UICorner
              UIPadding
              UISizeConstraint
            TextButton  text "Owl"  size {0, 0}, {0, 34}
              UICorner
              UIPadding
              UISizeConstraint
          Frame  size {1, 0}, {0, 0}
            UIListLayout
            TextButton  text "Go there"  size {0, 0}, {0, 34}
              UICorner
              UIPadding
              UISizeConstraint
            TextButton  text "Hold this"  size {0, 0}, {0, 34}
              UICorner
              UIPadding
              UISizeConstraint
            TextButton  text "5 min"  size {0, 0}, {0, 34}
              UICorner
              UIPadding
              UISizeConstraint
            TextButton  text "10 min"  size {0, 0}, {0, 34}
              UICorner
              UIPadding
              UISizeConstraint
            TextButton  text "15 min"  size {0, 0}, {0, 34}
              UICorner
              UIPadding
              UISizeConstraint
            TextButton  text "30 min"  size {0, 0}, {0, 34}
              UICorner
              UIPadding
              UISizeConstraint
            TextButton  text "Send"  size {0, 0}, {0, 34}
              UICorner
              UIPadding
              UISizeConstraint
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextButton  text "Mark enemy"  size {0, 0}, {0, 34}
            UICorner
            UIPadding
            UISizeConstraint
          TextButton  text "Mark meeting"  size {0, 0}, {0, 34}
            UICorner
            UIPadding
            UISizeConstraint
          TextButton  text "Mark danger"  size {0, 0}, {0, 34}
            UICorner
            UIPadding
            UISizeConstraint
          TextButton  text "Rub out"  size {0, 0}, {0, 34}
            UICorner
            UIPadding
            UISizeConstraint
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextButton  text "Be officer"  size {0, 0}, {0, 34}
            UICorner
            UIPadding
            UISizeConstraint
          TextButton  text "Be squad leader"  size {0, 0}, {0, 34}
            UICorner
            UIPadding
            UISizeConstraint
          TextButton  text "Be medic"  size {0, 0}, {0, 34}
            UICorner
            UIPadding
            UISizeConstraint
          TextButton  text "Be rifleman"  size {0, 0}, {0, 34}
            UICorner
            UIPadding
            UISizeConstraint

  small  computer: "Heron: there by 19:20 ?" is 17 high, too small to read there
  small  computer: "× enemy" is 16 high, too small to read there
  small  phone: "Heron: there by 19:20 ?" is 13 high, too small to read there
  small  phone: "× enemy" is 12 high, too small to read there
  small  phone upright: "CAMP" is 12 high, too small to read there (5 more like it)
  small  phone upright: "Heron: there by 19:20 ?" is 11 high, too small to read there
  small  phone upright: "× enemy" is 10 high, too small to read there
  small  TV: "Heron: there by 19:20 ?" is 25 high, too small to read there
  small  TV: "× enemy" is 24 high, too small to read there

the map of a leader
  ScreenGui  "Map"
    UIScale
    Frame  at {0, 12}, {0, 6}  size {1, -24}, {1, -18}
      UIPadding
      TextButton  text "Fold it"  at {1, 0}, {0, 0}  size {0, 0}, {0, 34}
        UICorner
        UIPadding
        UISizeConstraint
      Frame  size {1, -140}, {0, 66}
        TextLabel  text "Rasmus Zeller, squad leader, Heron. It is 19:00. By what you see, you stand at the mill by the stream."  size {1, 0}, {0, 0}
      Frame  at {0.5, 0}, {0, 72}  size {1, 0}, {1, -270}
        UIAspectRatioConstraint
        Frame  "Ground"  size {1, 0}, {1, 0}
          Frame  at {0.218667, 0}, {0.108333, 0}  size {0.0935284, 0}, {0.015, 0}
          Frame  at {0.232, 0}, {0.341667, 0}  size {0.103636, 0}, {0.015, 0}
          Frame  at {0.223333, 0}, {0.591667, 0}  size {0.10558, 0}, {0.015, 0}
          Frame  at {0.216667, 0}, {0.858333, 0}  size {0.117129, 0}, {0.015, 0}
          Frame  at {0.0466667, 0}, {0.555, 0}  size {0.0554831, 0}, {0.00833333, 0}
          Frame  at {0.106667, 0}, {0.516667, 0}  size {0.0738022, 0}, {0.00833333, 0}
          Frame  at {0.163333, 0}, {0.448333, 0}  size {0.0564222, 0}, {0.00833333, 0}
          Frame  at {0.21, 0}, {0.413333, 0}  size {0.0486667, 0}, {0.00833333, 0}
          and 1546 more like it
          TextLabel  text "CAMP"  at {0.04, 0}, {0.451667, 0}  size {0, 0}, {0, 0}
          TextLabel  text "FORD"  at {0.233333, 0}, {0.31, 0}  size {0, 0}, {0, 0}
          TextLabel  text "FARM"  at {0.413333, 0}, {0.485, 0}  size {0, 0}, {0, 0}
          TextLabel  text "SAWMILL"  at {0.573333, 0}, {0.26, 0}  size {0, 0}, {0, 0}
          TextLabel  text "HAMLET"  at {0.74, 0}, {0.493333, 0}  size {0, 0}, {0, 0}
          TextLabel  text "DEPOT"  at {0.913333, 0}, {0.326667, 0}  size {0, 0}, {0, 0}
        Frame  "Way"  size {1, 0}, {1, 0}
          Frame  "Stroke"  at {0.53, 0}, {0.741667, 0}  size {0.152315, 3}, {0, 3}
          Frame  "End"  at {0.6, 0}, {0.816667, 0}  size {0, 12}, {0, 12}
          TextLabel  text "Heron: there by 19:20 ?"  at {0.6, 0}, {0.816667, -18}  size {0, 0}, {0, 0}
        TextLabel  text "× enemy"  at {0.166667, 0}, {0.833333, 0}  size {0, 0}, {0, 0}
        Frame  "Way"  size {1, 0}, {1, 0}
      ScrollingFrame  at {0, 0}, {1, -190}  size {1, 0}, {0, 190}
        UIListLayout
        UIPadding
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextButton  text "Understood"  size {0, 0}, {0, 34}
            UICorner
            UIPadding
            UISizeConstraint
          TextButton  text "Radio: we are here"  size {0, 0}, {0, 34}
            UICorner
            UIPadding
            UISizeConstraint
          TextButton  text "Radio: enemy here"  size {0, 0}, {0, 34}
            UICorner
            UIPadding
            UISizeConstraint
          TextButton  text "Radio: this is ours"  size {0, 0}, {0, 34}
            UICorner
            UIPadding
            UISizeConstraint
          TextButton  text "Radio: we need a medic here"  size {0, 0}, {0, 34}
            UICorner
            UIPadding
            UISizeConstraint
          TextButton  text "Radio: our leader is down, what do we do?"  size {0, 0}, {0, 34}
            UICorner
            UIPadding
            UISizeConstraint
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextButton  text "Mark enemy"  size {0, 0}, {0, 34}
            UICorner
            UIPadding
            UISizeConstraint
          TextButton  text "Mark meeting"  size {0, 0}, {0, 34}
            UICorner
            UIPadding
            UISizeConstraint
          TextButton  text "Mark danger"  size {0, 0}, {0, 34}
            UICorner
            UIPadding
            UISizeConstraint
          TextButton  text "Rub out"  size {0, 0}, {0, 34}
            UICorner
            UIPadding
            UISizeConstraint
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextButton  text "Be officer"  size {0, 0}, {0, 34}
            UICorner
            UIPadding
            UISizeConstraint
          TextButton  text "Be squad leader"  size {0, 0}, {0, 34}
            UICorner
            UIPadding
            UISizeConstraint
          TextButton  text "Be medic"  size {0, 0}, {0, 34}
            UICorner
            UIPadding
            UISizeConstraint
          TextButton  text "Be rifleman"  size {0, 0}, {0, 34}
            UICorner
            UIPadding
            UISizeConstraint

  small  computer: "Heron: there by 19:20 ?" is 17 high, too small to read there
  small  computer: "× enemy" is 16 high, too small to read there
  small  phone: "Heron: there by 19:20 ?" is 13 high, too small to read there
  small  phone: "× enemy" is 12 high, too small to read there
  small  phone upright: "CAMP" is 12 high, too small to read there (5 more like it)
  small  phone upright: "Heron: there by 19:20 ?" is 11 high, too small to read there
  small  phone upright: "× enemy" is 10 high, too small to read there
  small  TV: "Heron: there by 19:20 ?" is 25 high, too small to read there
  small  TV: "× enemy" is 24 high, too small to read there

the map of a rifleman
  ScreenGui  "Map"
    UIScale
    Frame  at {0, 12}, {0, 6}  size {1, -24}, {1, -18}
      UIPadding
      TextButton  text "Fold it"  at {1, 0}, {0, 0}  size {0, 0}, {0, 34}
        UICorner
        UIPadding
        UISizeConstraint
      Frame  size {1, -140}, {0, 66}
        TextLabel  text "Rasmus Zeller, rifleman, Heron. It is 19:00. By what you see, you stand at the mill by the stream."  size {1, 0}, {0, 0}
      Frame  at {0.5, 0}, {0, 72}  size {1, 0}, {1, -270}
        UIAspectRatioConstraint
        Frame  "Ground"  size {1, 0}, {1, 0}
          Frame  at {0.218667, 0}, {0.108333, 0}  size {0.0935284, 0}, {0.015, 0}
          Frame  at {0.232, 0}, {0.341667, 0}  size {0.103636, 0}, {0.015, 0}
          Frame  at {0.223333, 0}, {0.591667, 0}  size {0.10558, 0}, {0.015, 0}
          Frame  at {0.216667, 0}, {0.858333, 0}  size {0.117129, 0}, {0.015, 0}
          Frame  at {0.0466667, 0}, {0.555, 0}  size {0.0554831, 0}, {0.00833333, 0}
          Frame  at {0.106667, 0}, {0.516667, 0}  size {0.0738022, 0}, {0.00833333, 0}
          Frame  at {0.163333, 0}, {0.448333, 0}  size {0.0564222, 0}, {0.00833333, 0}
          Frame  at {0.21, 0}, {0.413333, 0}  size {0.0486667, 0}, {0.00833333, 0}
          and 1546 more like it
          TextLabel  text "CAMP"  at {0.04, 0}, {0.451667, 0}  size {0, 0}, {0, 0}
          TextLabel  text "FORD"  at {0.233333, 0}, {0.31, 0}  size {0, 0}, {0, 0}
          TextLabel  text "FARM"  at {0.413333, 0}, {0.485, 0}  size {0, 0}, {0, 0}
          TextLabel  text "SAWMILL"  at {0.573333, 0}, {0.26, 0}  size {0, 0}, {0, 0}
          TextLabel  text "HAMLET"  at {0.74, 0}, {0.493333, 0}  size {0, 0}, {0, 0}
          TextLabel  text "DEPOT"  at {0.913333, 0}, {0.326667, 0}  size {0, 0}, {0, 0}
        Frame  "Way"  size {1, 0}, {1, 0}
          Frame  "Stroke"  at {0.53, 0}, {0.741667, 0}  size {0.152315, 3}, {0, 3}
          Frame  "End"  at {0.6, 0}, {0.816667, 0}  size {0, 12}, {0, 12}
          TextLabel  text "Heron: there by 19:20 ?"  at {0.6, 0}, {0.816667, -18}  size {0, 0}, {0, 0}
        TextLabel  text "× enemy"  at {0.166667, 0}, {0.833333, 0}  size {0, 0}, {0, 0}
        Frame  "Way"  size {1, 0}, {1, 0}
      ScrollingFrame  at {0, 0}, {1, -190}  size {1, 0}, {0, 190}
        UIListLayout
        UIPadding
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextButton  text "Mark enemy"  size {0, 0}, {0, 34}
            UICorner
            UIPadding
            UISizeConstraint
          TextButton  text "Mark meeting"  size {0, 0}, {0, 34}
            UICorner
            UIPadding
            UISizeConstraint
          TextButton  text "Mark danger"  size {0, 0}, {0, 34}
            UICorner
            UIPadding
            UISizeConstraint
          TextButton  text "Rub out"  size {0, 0}, {0, 34}
            UICorner
            UIPadding
            UISizeConstraint
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextButton  text "Be officer"  size {0, 0}, {0, 34}
            UICorner
            UIPadding
            UISizeConstraint
          TextButton  text "Be squad leader"  size {0, 0}, {0, 34}
            UICorner
            UIPadding
            UISizeConstraint
          TextButton  text "Be medic"  size {0, 0}, {0, 34}
            UICorner
            UIPadding
            UISizeConstraint
          TextButton  text "Be rifleman"  size {0, 0}, {0, 34}
            UICorner
            UIPadding
            UISizeConstraint

  small  computer: "Heron: there by 19:20 ?" is 17 high, too small to read there
  small  computer: "× enemy" is 16 high, too small to read there
  small  phone: "Heron: there by 19:20 ?" is 13 high, too small to read there
  small  phone: "× enemy" is 12 high, too small to read there
  small  phone upright: "CAMP" is 12 high, too small to read there (5 more like it)
  small  phone upright: "Heron: there by 19:20 ?" is 11 high, too small to read there
  small  phone upright: "× enemy" is 10 high, too small to read there
  small  TV: "Heron: there by 19:20 ?" is 25 high, too small to read there
  small  TV: "× enemy" is 24 high, too small to read there

a wounded medic beside somebody who lies
  ScreenGui  "Near"
    UIScale
    TextLabel  text "You are wounded, and limp. You have 12 minutes. Find a medic."  at {0.5, 0}, {0.27, 0}  size {1, -352}, {0, 0}
    TextLabel  text "F  treat them      G  carry them"  at {0.5, 0}, {0.36, 0}  size {1, -352}, {0, 0}
how one looks round in the evening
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
the evening's keys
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
            TextLabel  text "Help, get on the truck"  size {1, 0}, {0, 0}
          TextButton  "Keys.hand"  text ""  size {0, 150}, {0, 42}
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
            TextLabel  text "Carry somebody"  size {1, 0}, {0, 0}
          TextButton  "Keys.shoulder"  text ""  size {0, 150}, {0, 42}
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
            TextLabel  text "Lay sandbags"  size {1, 0}, {0, 0}
          TextButton  "Keys.bags"  text ""  size {0, 150}, {0, 42}
            UICorner
            UIPadding
            Frame  at {0.5, 0}, {0.5, 0}  size {0, 0}, {0, 0}
              TextLabel  text "B"  size {0, 26}, {0, 26}
                UICorner
                UIPadding
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          Frame  size {1, -156}, {0, 0}
            UIListLayout
            TextLabel  text "Radio"  size {1, 0}, {0, 0}
          TextButton  "Keys.radio"  text ""  size {0, 150}, {0, 42}
            UICorner
            UIPadding
            Frame  at {0.5, 0}, {0.5, 0}  size {0, 0}, {0, 0}
              TextLabel  text "T"  size {0, 26}, {0, 26}
                UICorner
                UIPadding
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          Frame  size {1, -156}, {0, 0}
            UIListLayout
            TextLabel  text "Map"  size {1, 0}, {0, 0}
          TextButton  "Keys.map"  text ""  size {0, 150}, {0, 42}
            UICorner
            UIPadding
            Frame  at {0.5, 0}, {0.5, 0}  size {0, 0}, {0, 0}
              TextLabel  text "M"  size {0, 26}, {0, 26}
                UICorner
                UIPadding
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          Frame  size {1, -156}, {0, 0}
            UIListLayout
            TextLabel  text "Lie down"  size {1, 0}, {0, 0}
          TextButton  "Low.prone"  text ""  size {0, 150}, {0, 42}
            UICorner
            UIPadding
            Frame  at {0.5, 0}, {0.5, 0}  size {0, 0}, {0, 0}
              TextLabel  text "X"  size {0, 26}, {0, 26}
                UICorner
                UIPadding
what the evening's picture can do without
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
          TextLabel  text "hexgrad"  size {1, 0}, {0, 0}
          TextLabel  text "The soldiers' words, said by Kokoro-82M with its stock voices: a program's, and no real person's. Apache 2.0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Rob Tuytel"  size {1, 0}, {0, 0}
          TextLabel  text "rock 08, cut into stones · broken wall, changed · grey roof 01, changed · forrest ground 01, changed · brown mud 03, changed · grass path 3,"  size {1, 0}, {0, 0}
          TextLabel  text "changed · brown mud 02, changed · rock 08 · rough wood · white plaster rough 01 · bark brown 02 · brown mud 03 · forrest ground 01 · grass path 3. CC0"  size {1, 0}, {0, 0}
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
          TextLabel  text "forest leaves 03, changed · wood peeling paint weathered. CC0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Rob Tuytel, Rico Cilliers"  size {1, 0}, {0, 0}
          TextLabel  text "river small rocks, changed · nettle plant, changed · fern 02, changed · dandelion 01, changed · weed plant 02, changed · celandine 01 ·"  size {1, 0}, {0, 0}
          TextLabel  text "dandelion 01 · fern 02 · grass medium 01 · nettle plant · weed plant 02. CC0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Amal Kumar"  size {1, 0}, {0, 0}
          TextLabel  text "worn asphalt, changed. CC0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Rico Cilliers"  size {1, 0}, {0, 0}
          TextLabel  text "shrub 01, its leaves put together into sprays and trees · vintage cabinet 01 · brass pot 01 · dry branches medium 01 · grass medium 02 ·"  size {1, 0}, {0, 0}
          TextLabel  text "shrub 01. CC0"  size {1, 0}, {0, 0}
        Frame  size {1, 0}, {0, 0}
          UIListLayout
          TextLabel  text "Jack Mavar, Prabhjinder Singh, Ulan Cabanilla, Jorge Camacho, MP and James Ray Cock"  size {1, 0}, {0, 0}
          TextLabel  text "old military crate, wooden military crate, metal jerrycan green, Barrel 01, old tyre and wine barrel 01, with fewer triangles. CC0"  size {1, 0}, {0, 0}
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
