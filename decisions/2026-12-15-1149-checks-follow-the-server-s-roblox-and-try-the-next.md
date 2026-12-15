2026-12-15  Checks on Roblox name the server's build, `api.txt` follows it, and `--next` tries the coming switches
  before:  $ rivet test examples/orchard --roblox
           12 tests: 12 passed, 0 failed

           -- compiler/roblox/api.txt: Studio 0.750.0.7502041, while servers run 0.751
           let avatar = PlaceSettings.GetAvatarType()   -- compiles; raises "not a valid member" on a server
  after:   $ rivet test examples/orchard --roblox
           12 tests: 12 passed, 0 failed, 7 on Roblox 0.751.0.7511587

           -- compiler/roblox/api.txt: Roblox 0.751.0.7511587, the server's build
           let avatar = PlaceSettings.GetAvatarType()   -- error[no-member]: PlaceSettings has no `GetAvatarType`

           $ rivet test tests/roblox/next --roblox --next
           FAIL  sounds are made the old way, on Roblox
                 it fails with SoundService.AudioApiByDefault turned on alone
                 main.rivet:16: expect(not new_audio_by_default())
           2 tests: 1 passed, 1 failed, 2 on Roblox 0.751.0.7511587 with 5 switches turned on early
  why:     pain 67 (research/roblox-changes.md, asks 1 to 4). A new Roblox meets a game on its servers
           first, a build ahead of Studio, so the server is what checks run on and name, and what
           api.txt is of: from the Roblox-Client-Tracker's dump, which had 0.751 an hour after the upload
           while Roblox's CDN and docs still named 0.750. The watch runs every game's checks on that
           server each day (tools/roblox-watch.py), so a check that starts failing names both builds.
           `--next` does what one project in the collection does by hand in six places: Roblox's
           opt-in switches (22 of type RolloutState that a place file holds, compiler/roblox/rollouts.txt)
           turned on where the test place leaves them at Default, then each alone to name the one a
           failure needs. Its versions go to a scratch place (`scratch` in tools/roblox-test-place.json,
           here "Rivet publish check"), so the owner's test place is only read; without one, the test
           place is saved back as it was.
  undo:    easy: the summary's tail in tests::report_on, the header line in tools/roblox-api.py, and
           compiler/src/next.rs with its flag; api.txt can be written again from any build
