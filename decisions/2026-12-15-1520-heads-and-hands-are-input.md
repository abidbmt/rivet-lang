2026-12-15  Heads and hands are input: a `CFrame` with `@track` and `@reach`, checked on the server; `vr:` binds a headset's button
  before:  -- a VR game read VRService itself and sent it through its own remote
           client {
               on RunService.RenderStepped {
                   let hand = VRService.GetUserCFrame(.RightHand)
                   send_hand(workspace.CurrentCamera!.CFrame * hand)
               }
           }
  after:   input struct Body {
               @track(.RightHand)
               @reach(4)
               right: CFrame

               @keys(.MouseLeftButton, .ButtonR2, vr: .ButtonR1, touch: "Grab")
               grab: bool

               @keys(.R, .ButtonX, vr: nil, touch: "Reload")
               reload: bool
           }

           on Body.grab.Pressed |player| {
               let hand = Body.of(player).right    -- where it was at the press, within 4 studs of the head
           }

           test("a grab") {
               pose(ana, .RightHand, CFrame(1, 4, -2))
           }
  why:     Foundry, the VR game (research/large-games/vr.md). Both rivals were read: Nexus VR Character
           Model (MIT, c6e3ad0) sends CFrames at 30 Hz and its server checks only that they are a table;
           VRLib (MIT, b6c74d0) leaves sending to the game. Neither keeps a press with the hand it
           happened at, nor plays without a headset. So a pose is an input action: the server drops
           one that isn't a finite CFrame and pulls one past its reach back; each press sends the poses
           the server reads first, reliably, and between presses they stream unreliably at 20 a second,
           numbered so an old one never wins; without a headset Rivet stands in (camera, aim). A
           headset's controllers report as a gamepad, so `vr:` swaps the gamepad bindings while
           VREnabled. Roblox's `InputActionType.CFrame` is in the API dump but not documented, so the
           poses ride on Rivet's own remotes.
  undo:    medium: `ActionKind::Pose`, check.rs's pose, `vr:` and play_pose, runtime.rs's INPUT_POSES and
           the `@pose`/`@vr` lines, luau.rs's pose remotes, tests/cases/poses*
