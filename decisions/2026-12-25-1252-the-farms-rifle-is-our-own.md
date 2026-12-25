2026-12-25  The farm's rifle and what the hands do with it are our own, and the hands' shape and the sounds stay
  before:  take_up(carbine, Clips(idle: IDLE, raise: RAISE, reload: RELOAD, reload_empty: RELOAD_EMPTY), SOUNDS)
           -- the pack's rifle and clips, with moves laid over them by code
  after:   take_up(carbine, Clips(idle: IDLE, raise: RAISE, reload: RELOAD, reload_empty: RELOAD_EMPTY, look: LOOK), SOUNDS)
           -- our own rifle, each move in one clip, a look at the magazine too
           -- the other soldiers carry it too, in `art/soldier.rbxm`: 3,495 triangles, with the fine one's look baked on
  why:     On the sight ours covers 7.5% of the picture, not 9.4%, and in a reload one sees the magazine go in, where the pack's
           stock fills the screen. Critics who didn't know which was which chose ours in each part. The farm's sounds were
           recorded anew after that trial, so they stay.
  undo:    easy: `art/carbine.rbxm`, `clips.rivet` and the numbers of `Gun` go back together
