# Whose recordings the crypt's sounds are cut from

All are from the Sonniss GameAudioGDC bundles, taken on 24 December 2026 from their copies on archive.org. [Their license](https://sonniss.com/gameaudiogdc): free in games, sold or not, with no naming needed. It forbids passing the recordings on by themselves and training AI on them, so neither they nor `sheet.ogg`, the one file the game plays, are in this repository.

`python3 fetch.py raw` fetches them by this table, and `python3 cut.py raw out` cuts them into `out/sheet.ogg` and writes [takes.rivet](../takes.rivet). `cut.py` makes the ring of the parry itself. It needs `ffmpeg`, and Python's `numpy`, `scipy` and `soundfile`.

| In cut.py | Maker | Recording | Bundle |
|---|---|---|---|
| dungeondoor | 344 Audio | 344 Audio - Practical Doors/Dungeon Door Open, Close, Locked.flac | 2020 |
| grunt16 | 344 Audio | 344 Audio - British Soldier Voices/Grunts 16.flac | 2020 |
| scrapes | 344 Audio | 344 Audio - Medieval Battle/Sword Scrapes Multiple, Battle, Metal, Slash, Draw.flac | 2020 |
| slidecuts | 344 Audio | 344 Audio - Historical Weapons Vol. 2/WEAPSwrd_Sword Slide Cuts, Metallic, Impact CM4 2_344 Audio_Medieval Weapons Vol 2.flac | 2026 |
| specimen2 | 344 Audio | 344 Audio - Zombie Specimens Vol. 2/CREAHmn_Test Subject 2  12_344 Audio_Zombie Specimens Vol 2.flac | 2023 |
| specimen4 | 344 Audio | 344 Audio - Zombie Specimens Vol. 2/CREAHmn_Test Subject 4 05_344 Audio_Zombie Specimens Vol 2.flac | 2023 |
| stone15 | BluezoneCorp | BluezoneCorp - Stone Impact/Bluezone_BC0297_stone_impact_015.flac | 2024 |
| stone41 | BluezoneCorp | BluezoneCorp - Stone Impact/Bluezone_BC0297_stone_impact_041.flac | 2024 |
| stonebar | BluezoneCorp | BluezoneCorp - Stone Impact/Bluezone_BC0297_stone_impact_steel_bar_01_010.flac | 2024 |
| stonehammer | BluezoneCorp | BluezoneCorp - Stone Impact/Bluezone_BC0297_stone_impact_hammer_015.flac | 2024 |
| drum3 | Bottle Rocket Fx | Bottle Rocket Fx - Impact Collection/Impact_Drum Hit_03.flac | 2016 |
| gruntbb | Bottle Rocket Fx | Bottle Rocket Fx - Scream/Grunt_Pain_Male_BB_10_SCREAM LIBRARY_BRFX-004.flac | 2016 |
| aggz2 | Coll Anderson | Coll Anderson - Monster Zombie Vocal/EFX SD Aggressive Zombie 02 C.flac | 2015 |
| dogchain | Conor Bradley | Conor Bradley - Metal Chains/Dog_Chain-Hits.flac | 2020 |
| jingle | Conor Bradley | Conor Bradley - Metal Chains/Jingle_Chain-Sustained_Foley.flac | 2020 |
| leather | Double Trouble Audio | Double Trouble Audio - Medieval Armor and Impacts/LeatherArmor_Rustle_03.flac | 2017 |
| mailhit | Double Trouble Audio | Double Trouble Audio - Medieval Armor and Impacts/Chainmail_Impact_Hard_03.flac | 2017 |
| platehit | Double Trouble Audio | Double Trouble Audio - Medieval Armor and Impacts/Plate_Impact_Hard_02.flac | 2017 |
| woodbeam | Double Trouble Audio | Double Trouble Audio - Wood Impacts and Debris/Impacts Hard - Short Wobbly Tail 01.flac | 2017 |
| anvil | Eiravaein Works | Eiravaein Works - Ilmarinen/Ilmarinen,blacksmith,forge,hammer,anvil,strike,loose,ringing,splash,iron,thin.M.flac | 2015 |
| foil | Eiravaein Works | Eiravaein Works - Vaeyan II/FencingFoil,swoosh,roomambience,lively,quick,aggressive.M.flac | 2015 |
| orclong | Epic Stock Media | Epic Stock Media - Humanoid Creatures Vol 4 - Monstrous and Undead Creature Vocalization Sound Sets/CREAHmn_Designed Orc Male Attack Long Heavy Hit Charged Up 03_ESM_HC4.flac | 2026 |
| charge | Game Audio Factory | Game Audio Factory - GAFSFX03 - Small Crowds Outdoors/GAF SFX03 - War Unit - Small Crowd Mixed, Shout Charge Attack, Long, Aaah - ORTF.flac | 2016 |
| deathb | Gamemaster Audio | Gamemaster Audio -  Human Vocalizations/voice_male_b_death_low_09.flac | 2017 |
| shout9 | Gamemaster Audio | Gamemaster Audio -  Human Vocalizations/voice_male_b_battle_shout_short_09.flac | 2017 |
| soldiergear | Gamemaster Audio | Gamemaster Audio - Footstep and Foley Sounds/foley_soldier_gear_equipment_metal_cloth_heavy_movement_light_08.flac | 2018 |
| trolldeath | Gamemaster Audio | Gamemaster Audio - Troll Monster Vocalizations/troll_monster_death_01.flac | 2017 |
| trollgrowl | Gamemaster Audio | Gamemaster Audio - Troll Monster Vocalizations/troll_monster_growl_long_05.flac | 2017 |
| trollhurt | Gamemaster Audio | Gamemaster Audio - Troll Monster Vocalizations/troll_monster_hurt_pain_01.flac | 2017 |
| trolltaunt | Gamemaster Audio | Gamemaster Audio - Troll Monster Vocalizations/troll_monster_taunt_03.flac | 2017 |
| zgroan8 | Glitchedtones | Glitchedtones - Zombie/Zombie Subject B Groan (8).flac | 2019 |
| zhiss1 | Glitchedtones | Glitchedtones - Zombie/Zombie Subject B Hiss (1).flac | 2019 |
| windhowl | Hzandbits | Hzandbits - Howling Winds - Interior/Wind,Int,Howl,Tonal,Mumble.flac | 2016 |
| dripdes5 | InMotionAudio | InMotionAudio - Cave Design/WATRDrip_SingleDripDesign05_InMotionAudio_CaveDesign.flac | 2024 |
| whistle12 | InMotionAudio | InMotionAudio - The Death Whistle/CREAEthr_Aztec Death Whistle DryPitch12_IMA_Death Whistle Samples.flac | 2026 |
| puddle | Wav Junction Sound Effects | Wav Junction Sound Effects - Footsteps/0014_Footsteps_water_puddle_single_splashes.flac | 2020 |
| whistledist | InMotionAudio | InMotionAudio - The Death Whistle/CREAEthr_Aztec Death Whistle Distortion_02_IMA_Death Whistle Samples.flac | 2026 |
| chainshort | InspectorJ | InspectorJ - Essentials 04 Chains/CHAINMvmt_InsJ_Chains_Metal_Movement_Distant_Very-Short_03-01.flac | 2023 |
| gate | Jake Fielding | Jake Fielding - Squeaky Gates/DOORGate_Metal Gate Spring Latch Mechanism, Screech_Jake Fielding_Squeaky Gates_01.flac | 2024 |
| talon | Joshua Reinhardt | Joshua Reinhardt - Ultimate Creature Footstep and Movement Library/Tallons_Concrete_Gallop-3-Step.flac | 2020 |
| axeflesh | Justsoundeffects | Justsoundeffects - Melee Weapons/WEAPAxe_Long Two-Handed Axe Flesh Hit_JSE_MW.flac | 2024 |
| celery | Justsoundeffects | Justsoundeffects - Gore Mini Pack/GOREBone_Bone Breaks Celery 01_JSE_GMP.flac | 2024 |
| fleshdrop | Justsoundeffects | Justsoundeffects - Gore Mini Pack/GOREFlsh_Flesh Drops on Floor 03_JSE_GMP.flac | 2024 |
| shieldhit | Justsoundeffects | Justsoundeffects - Melee Weapons/WEAPArmr_Metal Shield Block Hits_JSE_MW.flac | 2024 |
| woodstick | Justsoundeffects | Justsoundeffects - Transition Whooshes Vol. 1/SWSH_Woodstick Swish 03_JSE_TW1.flac | 2023 |
| swordgleam | L.A. Sounds | L.A. Sounds - Transition Movement Pack 002/Sword Ring Scrape Gleam 02.flac | 2019 |
| conc2 | Levan Nadashvili | Levan Nadashvili - Soldier Footsteps/FS Concrete Soldier Crouch N02.flac | 2016 |
| conc5 | Levan Nadashvili | Levan Nadashvili - Soldier Footsteps/FS Concrete Soldier Crouch N05.flac | 2016 |
| bonewood | Matt Script | Matt Script - You Me & Debris/wood_breaking_cracking_snapping_breaking_peeling_bones_break_snap_crack_13.flac | 2019 |
| tailmail | Olivier Girardot | Olivier Girardot - Monsters/Monster Tail Hit on Chainmail.flac | 2018 |
| orcvo4 | Phase 4 Libraries | Phase 4 Libraries - Monster Roars/Orc Attack VO 04.flac | 2020 |
| cry2 | Pole Position Production | Pole Position Production - The Grunts Library/Male 2 - Grunt - Battle Cry - Long - Ehrlund M1.flac | 2023 |
| gasp1 | Pole Position Production | Pole Position Production - The Grunts Library/Male 1 - Breathing - Gasping - Ehrlund M1.flac | 2023 |
| hiss4 | RDGSFX002 | RDGSFX002 - Creatures/Creature Hiss 4.M.flac | 2015 |
| hissdry11 | RDGSFX002 | RDGSFX002 - Creatures/Hisses Dry 11.M.flac | 2015 |
| fallconc | Red Libraries | Red Libraries - Bodyfall/RL_bodyfall_Concrete_Generic_Feet_Mid_Mono_Med_Impact_02.flac | 2019 |
| falldirt | Red Libraries | Red Libraries - Bodyfall/RL_bodyfall_Dirt_M4_Close_Stereo_Hard_Impact_10.flac | 2019 |
| rattle10 | Robert Cordova | Robert Cordova - Base/Wood Rattle 10.flac | 2015 |
| rattle27 | Robert Cordova | Robert Cordova - Base/Wood Rattle 27.flac | 2015 |
| rope | Rock The Speakerbox | Rock The Speakerbox - Melee/MELEE - CK - ROPE WHOOSH Fast Light 01.flac | 2019 |
| tomb | Rock The Speakerbox | Rock The Speakerbox - Hero/HERO - DESIGNED - TOMB Slide Open.flac | 2019 |
| lowthud | Shapeforms | Shapeforms - Hit & Punch/IMPACT_LOW_THUD_10.flac | 2020 |
| heart | ShapingWaves | ShapingWaves -  STETHOSCOPE/SW002_Stethoscope_Chest_Heart_Heartbeat_Blood_Flow_A.flac | 2016 |
| armorfall | SmartSoundFX | SmartSoundFX – Medieval/ARMOR Body Drop Chain Leather Short 02.flac | 2020 |
| beast8 | SmartSoundFX | SmartSoundFX - Monsters/BEAST 01 Attack 08.flac | 2020 |
| swordmetal | SmartSoundFX | SmartSoundFX – Medieval/SWORD Hit Metal 02.flac | 2020 |
| zidle4 | SmartSoundFX | SmartSoundFX - Monsters/ZOMBIE Idle 04.flac | 2020 |
| exhale4 | SoundBits | SoundBits - Vox Bestiae - Source Elements/CREAHmn_Violent Humanoid Creature Exhale Short 4_SNDBTS_VB-SE.flac | 2026 |
| grunt317 | SoundBits | SoundBits -  Screams & Shouts 2 - Humans/Male_Grunt-Shout_317.flac | 2016 |
| leatherfight | SoundBits | SoundBits -  Just Whoosh 3 _ Whoosh Essentials/Whoosh_Cloth_Leather_Fight_174.flac | 2016 |
| mdeath121 | SoundBits | SoundBits -  Screams & Shouts 2 - Monsters/Monster_Pain_Death_121.flac | 2016 |
| mroar9 | SoundBits | SoundBits -  Screams & Shouts 2 - Monsters/Monster_Roar_Growl_009.flac | 2016 |
| pain132 | SoundBits | SoundBits -  Screams & Shouts 2 - Humans/Male_Shout-of-Pain_132.flac | 2016 |
| pole | SoundBits | SoundBits -  Just Whoosh 3 _ Whoosh Essentials/Whoosh_Rod_Pole_022.flac | 2016 |
| chest | SoundFxwizard | SoundFxwizard - Closets Small Doors/CST_Chest_Ancient_Close2_SFXWiz.flac | 2020 |
| hitmulti | Soundopolis | Soundopolis - Blades/Knife_Sword_Hit_Multiple_Fienup_003.flac | 2015 |
| machete | Soundopolis | Soundopolis - Blades/Machete_Hit_Ring_Fienup_001.flac | 2015 |
| shing | Soundopolis | Soundopolis - Blades/Knife_Sword_Shing_Fienup_001.flac | 2015 |
| drips | Soundrangers | Soundrangers - Hydrology Bubbles and Splashes/cave_drips_05_30_loop.flac | 2018 |
| orcatk7 | Sounds Great | Sounds Great - Orc Creature Library/attack_7.flac | 2020 |
| orchurt5 | Sounds Great | Sounds Great - Orc Creature Library/hit_injured_5.flac | 2020 |
| orcpain5 | Sounds Great | Sounds Great - Orc Creature Library/pain_scream_5.flac | 2020 |
| steploop | Studio 23 | Studio 23 - Ultimate Footstep Collection/S23_SFX_Footsteps_Gravel_Loafers_Loops_Walk_Normal.flac | 2019 |
| stick13 | The AudioVille | The AudioVille - Wooden Staffs and Sword Fight/STICK HIT-13 - WILD.M.flac | 2016 |
| stick7 | The AudioVille | The AudioVille - Wooden Staffs and Sword Fight/STICK HIT-07 - DEFEND.M.flac | 2016 |
| woodsword | The AudioVille | The AudioVille - Wooden Staffs and Sword Fight/WOODEN SWORD HIT-11.M.flac | 2016 |
| punchdeep | The Chris Alan | The Chris Alan - Hand-to-Hand Combat - Body Hits & Vocal Excursions/Hand-to-Hand Combat - Body Hits - Deep Punch 02.flac | 2018 |
| slam8 | The Chris Alan | The Chris Alan - Hand-to-Hand Combat - Body Hits & Vocal Excursions/Hand-to-Hand Combat - Body Hits - Body Slam Floor 08.flac | 2018 |
| fire | The Sound Keeper | The Sound Keeper - Small Fire/sm-fire-firewood-small-03-DPAmono.flac | 2018 |
| seaeffort | TheLibrarybyEmptySea | TheLibrarybyEmptySea - SeaMonsters 2/TheLibrarybyMTC_GrowlMonster_Effort_92_96k.flac | 2015 |
| searoar | TheLibrarybyEmptySea | TheLibrarybyEmptySea - SeaMonsters 2/TheLibrarybyMTC_GrowlMonster_Roar_26_96k.flac | 2015 |
| gorebig1 | Timothy McHugh | Timothy McHugh - Gorification [HD]/gore - large metal blade wet stab slash and remove from flesh - hard - 1.flac | 2015 |
| gorebig14 | Timothy McHugh | Timothy McHugh - Gorification [HD]/gore - large metal blade wet stab slash and remove from flesh - medium - 14.flac | 2015 |
| gorebig4 | Timothy McHugh | Timothy McHugh - Gorification [HD]/gore - large metal blade wet stab slash and remove from flesh - hard - 4.flac | 2015 |
| gorering | Timothy McHugh | Timothy McHugh - Gorification [HD]/gore - large metal knife ring - 8.flac | 2015 |
| boot | Tovusound | Tovusound - Edward – Foleyart Collection Add-On Extended Footsteps/015_Foley_Footsteps_Asphalt_Boot_Walk_Fast_Run_Jog_Close.flac | 2017 |
