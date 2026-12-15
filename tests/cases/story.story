a lot with no bids
  ScreenGui  "Story"
    Frame  at {0.5, -230}, {0, 12}  size {0, 460}, {0, 132}
      UICorner
      TextLabel  text "Lot 3"  size {1, 0}, {0, 34}
      TextLabel  text "No bids yet"  at {0, 0}, {0, 40}  size {1, 0}, {0, 50}
a lot Ana leads
  ScreenGui  "Story"
    Frame  at {0.5, -230}, {0, 12}  size {0, 460}, {0, 132}
      UICorner
      TextLabel  text "Lot 4"  size {1, 0}, {0, 34}
      TextLabel  text "120 coins, Ana"  at {0, 0}, {0, 40}  size {1, 0}, {0, 50}
the whole screen, between lots
  ScreenGui  "Auction"
    Frame  at {0.5, -230}, {0, 12}  size {0, 460}, {0, 132}
      UICorner
      TextLabel  text "Lot 0"  size {1, 0}, {0, 34}
      TextLabel  text "No bids yet"  at {0, 0}, {0, 40}  size {1, 0}, {0, 50}
    TextButton  "Bid"  text "Bid 10"  size {0, 120}, {0, 40}  hidden
    ImageLabel  image rbxassetid://86471768414552  size {0, 64}, {0, 64}
FAIL  a lot whose leader left
  it stopped: story.rivet:82: `missing` is nil
