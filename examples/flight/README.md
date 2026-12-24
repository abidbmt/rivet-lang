# The F-16

One F-16 that flies by published figures, and a grey one to hunt. The goal is an aircraft as real as DCS's that one can fly on the first day: a turn costs speed, height is money, and how hard it pulls is in the hand. The aircraft, the cockpit and the world are grey models until they have better ones.

The aircraft is a thing of [rivet.act](../../framework/act.md): one step flies it, 60 times a second, on the server and at once on the pilot's own machine. After each step every number is rounded as it is sent, so both go on from the very same ones.

| File | What it holds |
|---|---|
| [flight.rivet](flight.rivet) | One step in the air: the forces, the turning, and the control computer |
| [tunnel.rivet](tunnel.rivet) | What the wind tunnel measured, as tables |
| [engine.rivet](engine.rivet) | The engine: its push by height and speed, and how long it takes to follow the throttle |
| [units.rivet](units.rivet) | Feet, knots and studs, and how thick the air is |
| [plane.rivet](plane.rivet) | An aircraft as a thing of `rivet.act`, and where one starts |
| [pilot.rivet](pilot.rivet) | The helper that flies to where the mouse points, and the pilot of the grey aircraft |
| [air.rivet](air.rivet) | The air, which is never quite still |
| [sense.rivet](sense.rivet) | What the pilot feels: the trembling wing, a long pull, another's wake |
| [chase.rivet](chase.rivet) | Another's aircraft, flown on to this moment |
| [main.rivet](main.rivet) | The keys, the camera, and each frame |
| [dials.rivet](dials.rivet) | The green lines and numbers on the glass, and the frames round the others |
| [jet.rivet](jet.rivet) | How an F-16 looks from outside |
| [cockpit.rivet](cockpit.rivet) | What the pilot has around |
| [world.rivet](world.rivet) | The sea, the islands and the specks in the air, kept near the player |
| [hear.rivet](hear.rivet) | The wind and the engine |
| [boxes.rivet](boxes.rivet) | What the grey models are made of |
| [envelope.rivet](envelope.rivet) | The model against published figures |

Move the mouse, and the aircraft flies to the white circle: the farther it is from the nose, the harder it pulls, and at 10 to 15 degrees that is all it has. M makes the mouse the stick itself: back pulls and stays pulled, sideways rolls and springs back. S pulls, W pushes, A and D roll, Q and E are the rudder. Left Shift gives power and Z takes it away, since Ctrl with A, S or W is a command of Studio's. Space is the brake, C turns the head to the other aircraft until C again or until it is behind the seat, the right mouse button brings it nearer, V goes behind the aircraft, R starts anew behind the grey one, and T beside another player.

The grey one flies wide turns before somebody new until they steer. Then it turns hard, and comes back when it gets too far from everybody.

## What it tells the pilot

| What | When | From |
|---|---|---|
| The aircraft trembles | from 6° between wing and air, plain at 15°, and more to 36° | NASA TP-1538, figure 67 |
| The sight goes, the rim first | over 5 g: black after 43 s at 7 g, 20 s at 8 g, 10 s at 9 g | NASA TP-1538, appendix C |
| The pilot faints | 15% longer than that | [FAA AC 91-61](https://www.faa.gov/documentLibrary/media/Advisory_Circular/AC%2091-61.pdf): 4.7 g for the sight, 5.4 for the mind |
| The air moves | always a little, and on a tenth of the way ten times as much | [NASA TM-4511](https://ntrs.nasa.gov/citations/19940010351), table 2-79b, light and moderate |
| Another's wake shakes | within some 10 m of where it flew in the last 20 s | a pair of rolls as in [NASA 20140003974](https://ntrs.nasa.gov/citations/20140003974) |

Ours, from no source: one wakes after 5 seconds, where the centrifuge took 15, the sight comes back in 8, and how far the picture shakes for each g. The wake shakes the head but doesn't roll the aircraft yet.

## Whose numbers

| What | Ours | Published |
|---|---|---|
| Top speed at 40,000 ft | Mach 2.07 | [2.05](https://www.f-16.net/) |
| Top speed at sea level | Mach 1.39 | 1.2, probably what the airframe may do |
| Best climb at sea level | 56,000 ft/min | 50,000 to 62,000 |
| The turn it can keep at 15,000 ft | 14.3 to 14.8°/s | [about 14](https://www.f-16.net/forum/viewtopic.php?p=295883) |
| The hardest turn at 15,000 ft | 17 to 20°/s | 18 to 20 |
| Deep stall | 56 to 60° | [about 60°](https://ntrs.nasa.gov/citations/19800005879) |

- **NASA TP-1538**, Nguyen and others, 1979, [ntrs.nasa.gov](https://ntrs.nasa.gov/citations/19800005879), a work of the US government: the forces (table III), the push (table VI), mass and inertia (table I), the control computer (figures 62 to 65) and the engine's lag (figure 66). Typed in from the scan.
- **Introduction to Aeronautics**, Brandt, Stiles, Bertin and Whitford, table 4.4: the drag from Mach 0.3 to 2, read through pages that quote it.
- **Ours, from no source:** how far the lift moves back above Mach 1, how the push grows there, the fuel it burns, and how much less the tail does above 43.4 kN/m², where NASA's figures stop. So the top speeds are a weak check.
- **Left out of NASA's model:** what the tail does to roll and yaw, what flying sideways does to lift and drag, and most of what the leading flap does sideways. NASA's roll at the limit slips 25° sideways, this one 11°.

The published turns are pilots' readings of their own charts, on f-16.net's forum. No table comes from another simulator.

## Whose work is in it

The sound is Roblox's own `action_falling`, slowed down. Nothing else is anybody's.
