a lot with no bids
  ScreenGui  "Story"
    Frame  at {0.5, 0}, {0, 12}  size {0, 320}, {0, 132}
      UICorner
      TextLabel  text "Lot 3"  size {1, 0}, {0, 34}
      TextLabel  text "No bids yet"  at {0, 0}, {0, 40}  size {1, 0}, {0, 50}

  small  every device: "Lot 3" is 12 high, too small to read there (1 more like it)

a lot Ana leads
  ScreenGui  "Story"
    Frame  at {0.5, 0}, {0, 12}  size {0, 320}, {0, 132}
      UICorner
      TextLabel  text "Lot 4"  size {1, 0}, {0, 34}
      TextLabel  text "120 coins, Ana"  at {0, 0}, {0, 40}  size {1, 0}, {0, 50}

  small  every device: "Lot 4" is 12 high, too small to read there (1 more like it)

the whole screen, between lots
  ScreenGui  "Auction"
    Frame  at {0.5, 0}, {0, 12}  size {0, 320}, {0, 132}
      UICorner
      TextLabel  text "Lot 0"  size {1, 0}, {0, 34}
      TextLabel  text "No bids yet"  at {0, 0}, {0, 40}  size {1, 0}, {0, 50}
    TextButton  "Bid"  text "Bid 10"  size {0, 120}, {0, 40}  hidden
    ImageLabel  image rbxassetid://86471768414552  size {0, 64}, {0, 64}

  small  every device: "Lot 0" is 12 high, too small to read there (1 more like it)

FAIL  a lot whose leader left
  it stopped: story.rivet:83: `missing` is nil
