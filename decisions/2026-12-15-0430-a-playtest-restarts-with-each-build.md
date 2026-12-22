2026-12-15  A playtest restarts with each build `anvil dev` makes, players kept
  before:  -- change COME_BACK = 5 to 2 and save: Studio's place has the change, the playtest doesn't
           -- stop the playtest, press Play, walk back to the coins
  after:   -- change COME_BACK = 5 to 2 and save, while the playtest runs
           [Anvil] build 3: the game restarted, players kept (1 ms)
  why:     item P20 of research/product. Studio's own reload of a changed script in a playtest ("Live Script
           reload", in release 721's notes) is documented nowhere else, in release notes 560 to 752 or on the
           DevForum, and a Feature Request of 2026-08-05 still asks for one, so Anvil does it with its own plugin,
           which Studio runs in a playtest's DataModels too. Swapping only the functions that changed, keeping
           every value, was weighed and not built: the game's top-level values are Luau locals that new code
           can't reach, a handler already connected keeps its old body, and a ModuleScript's connections outlive
           it (Roblox, on the DevForum, by design), so a swap would leave old and new code running side by side.
           A restart is always the new code alone: the plugin makes Anvil's folders again, which stops the old
           run's scripts, and the start script `anvil dev` sends takes out what the old run made before the game
           starts again. Players stay where they are, with their characters, and the runtime's join runs for
           each as for a player already there. Checked on a real server (tests/roblox/live.py): three coins,
           then five and none of the first three, remotes made once, the place's own parts kept. A server task
           can't play a player, so the client's restart is checked only in Studio.
           Left: a player's data kept across a restart rather than loaded again from its save; what the game
           changed in the place's own instances, which stays.
  undo:    easy: plugin.luau `Sync.restart`, `live`, `Sync.follow`; sync/start.*.luau; sync.rs `model`
