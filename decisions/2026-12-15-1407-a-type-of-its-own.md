2026-12-15  A type of its own, `type Coins: int`: it goes where an int goes, and no other int passes for it
  before:  type Coins = int                 -- another name: any int passes for it
           type Tickets = int

           purse.tickets += SWING           -- Coins into Tickets, nothing said
  after:   type Coins: int
           type Tickets: int

           purse.tickets += SWING           -- error[kinds]: `+` on Tickets and Coins: one would pass for the other
           purse.tickets += won             -- Tickets and Tickets
           let lots = coins // FARE         -- two Coins divide into a plain int
           let (tickets, cost) = (LOT * lots, FARE * lots)
           let back = math.round(flew / 3) as Tickets
  why:     pain 66. Every rival was read: Luau's RFCs 123 (`distinct type`, open) and 173 (`type
           UserId: number`, open; 172 closed as its copy), @rbxts/brand 0.0.3 (MIT) and @rbxts/timespan
           1.0.2 (ISC). All agree a kind goes to its base without a word and back only with one; the
           spelling is RFC 173's, which reads like Rivet's `struct Ware: Priced`. timespan's arithmetic
           is taken: a kind adds to its own kind, is scaled by a plain number, and two of it divide into
           a plain ratio; a kind times a kind, or a kind beside another kind or a plain int in a name,
           is an error, code `kinds`. A number written out takes the kind it meets, so `FARE: Coins = 5`
           and `coins - 3` need no `as`. `math.max`, `min`, `abs` and `clamp` keep the kind. Only int,
           number and string bases: a struct is already its own type. It is erased to its base once
           checked, so it is kept, sent, saved, shown and written to Luau as its base, at no cost.
           `type X = int`, which looks like this and protects nothing, now warns (`bare_alias`).
  undo:    medium: `Ty::Distinct`, check.rs's distinct_arith, as_kind and kept_kind, the `kinds` code,
           the `bare_alias` lint, examples/fairground's four types back to `int` and `number`
