2026-12-15  What is built in Studio is kept as files in `place/`, and Studio's changes are written back
  before:  -- the map lives only in the owner's place; a teammate's copy, a fresh `anvil place` and git never see it
           -- moving the floor in Studio changes nothing in the project
  after:   place/Workspace/Map.rbxmx       -- workspace.Map, put in the place whole by `anvil place` and `anvil dev`

           -- Floor moved to x = 12 in Studio, while `anvil dev` runs:
           Studio changed Workspace.Map: wrote place/Workspace/Map.rbxmx

           -  <CoordinateFrame name="CFrame"><X>4</X><Y>0.5</Y><Z>0</Z>...
           +  <CoordinateFrame name="CFrame"><X>12</X><Y>0.5</Y><Z>0</Z>...

           -- Keep, in Studio's Anvil toolbar, starts keeping the selected instance
  why:     plan step 19, item P32. A file per kept instance, named for where it sits, as Rojo and Argon lay out a place, so
           git holds the map and a diff names what moved. Roblox's XML, written by Anvil with one property a line and the
           properties sorted, so the same instance always gives the same text and a change is one line; Rojo's syncback
           and Argon write the same format, and rbxsync's own JSON would need a reader of its own. The plugin sends what
           Studio holds through Roblox's own `SerializationService:SerializeInstancesAsync`, so every property Studio
           saves comes across, typed by Studio, not by a list Anvil keeps. Only what the game keeps comes back, never all
           of a place (Rojo's syncback writes everything it can): a place holds terrain, lighting and Studio's own
           instances that belong to the owner's place, not the project. The file stays the truth as `.av` files are:
           a change to it is sent whole, and Studio's change is written only when the file has not changed since.
           Checked off Roblox (`tests/sync.rs` `dev_keeps_what_studio_builds`) and on a real server
           (`tests/roblox/sync.py`: Roblox serializes the moved Map, `anvil dev` writes Floor at x = 12, 40 checks).
           Left: Anvil code naming what a kept file holds (`workspace.Map.Floor` checked against the file), and
           terrain, which a model file can't hold.
  undo:    easy: project.rs `kept`, `write_kept`, `put_kept`; sync.rs `/kept`; plugin.luau `watch`, `changes`, Keep; xml.rs `write`
