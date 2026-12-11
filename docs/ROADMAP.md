# Roadmap

## In the slice

- Four-direction combat: light, heavy, block, parry, feint, dodge, two specials and eight abilities per hero
- Warrior, Scout, Mage and Ranger: pick any two, one driven by you, one by AI, swappable at any time
- Melee / ranged stances for Mage and Ranger
- Goblin Cutter, Goblin Gutter, Orc Raider, Orc Gatewarden
- Three stitched tiles, a camp room, four nodes per map, deeper maps after the gate
- Casing phase, traps anyone can disarm, light and noise stealth
- Retreat through the entrance door; nodes remember what you did
- Tension meter and its effects
- Parley wheel, two languages, disposition and standing
- Full controller support

## Placeholder or missing

- **Art, animation, sound.** Bodies are posed boxes. `Rig` is the one class to replace.
- **Friendly fire.** Wired up, off: `FRIENDLY_FIRE` in `fighter.gd`.
- **Inventory, gear, levelling.** Loot is coin and relics only, and they don't buy anything yet.
- **Light economy.** Lanterns never run out.

## Next, roughly in order

1. Combat feel pass, from playtesting
2. Online co-op: one `PlayerController` per player, host runs the level, clients send `Intent`
3. Parties larger than two
4. Ranger: beasts, treats and bonding (beasts don't speak, so they need their own approach)
5. More tiles, elevation, secret doors
6. Tension reshaping cleared ground between visits
7. Support crew: porters, guards, engineers, scribes, morale and supply lines
