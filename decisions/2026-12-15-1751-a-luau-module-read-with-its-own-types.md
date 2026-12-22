2026-12-15  A kept Luau module is read with its own types: `use "@game/..." as x` alone
  before:  use "@game/ServerScriptService/RoundHandler" as rounds {
               fn GetRound() -> any
           }
           -- a Participant's methods could not be called from Anvil, so Traitor!'s FallDamage stayed Luau:
           local participant = RoundHandler.Round():GetParticipant(player.Name)
           participant:TryTakeDamage({ Amount = damage, Source = "Fall" })
  after:   use "@game/ServerScriptService/RoundHandler" as rounds
           use "@game/ReplicatedStorage/API/Types" as types

           let participant = rounds.GetRound().GetParticipant(player.Name) ?? return
           participant.TryTakeDamage(Amount: left, Source: "Fall")
           let stomp = types.DamageParams(Amount: damage, Source: "Stomp", Attacker: participant)
  why:     plan.md step 22, Traitor!. Its server is 459 Luau files whose types are `export type`s
           (836 lines in ReplicatedStorage/API/Types.luau); writing them again in a block would be a
           second copy that drifts, and a block can't say a method. The Luau already says every type
           Anvil needs, so the `use` with a name and no block reads them, the way luau-lsp does:
           annotations, what the module returns, the requires it follows (`script.Parent.X`,
           `game:GetService(...)`, `:WaitForChild`), `export type`s. A table type is Anvil's struct
           form, read and built by field name, the same as a package type; a function field whose
           first value is the type is a method, called with a dot like every Roblox method. What
           Anvil can't hold is `any`, never a refusal, so one odd type doesn't stop a game, and
           `anvil doc` says why: all 64 of Traitor!'s `export type`s read, 40 as types with fields and
           methods, 24 as what they stand for. A wrong method or field type is an error naming the
           Luau type. The block stays for a module the game's folder doesn't hold. Traitor! boots on
           a real server with FallDamage in Anvil over the kept RoundHandler.
  undo:    medium: the reader's game mode in packages/luau.rs, `modules::read_typed`, and the
           block form is still there to go back to
