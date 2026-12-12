# aura Seas ii

A small Godot 4 prototype for an original 2D pirate-fantasy Metroidvania. It includes player movement, a 100-level campaign, ten scheduled bosses, and the three AURA paths:

- **Vision AURA** reveals more enemy information at levels 1, 2, 3, and 4.
- **Shield AURA** boosts attack damage while active and absorbs one hit per level for five seconds.
- **Silencing AURA** compares the player's Mental Points (100 per level) with the target's resistance. Stronger enemies have higher resistance. Sufficient power slows, freezes, or stuns; a stun also deals bonus damage.

Each AURA upgrade costs `1,000 × (current level + 1)` XP. Defeating enemies awards XP based on their difficulty rank.

## Boss campaign

A boss appears every ten levels. Levels 10–60 introduce original sea-raiders and oceanic threats; the final stretch is Hard Light Master (70), Rust God (80), Clock King (90), and the separate final boss, The Maw of the Last Tide (100). Rust God slows the player and launches a spread of spike-like rust blasts. Clock King slows movement and fires clock shards; Hard Light Master attacks with piercing light lances. Boss Mental Points and health scale with their campaign level.

## Run

Open this folder in Godot 4 and run `scenes/main.tscn` (also configured as the project main scene).

Defeat each level's enemies to advance automatically. The prototype uses a compact test arena for the full campaign loop; distinct level maps and boss art can be added as the world is built out.

## Controls

- Move: **A/D** or arrow keys
- Jump: **Z**
- Melee attack: **X**
- Activate Vision / Shield / Silencing AURA: **C / V / B**
- Upgrade Vision / Shield / Silencing AURA: **U / I / O**

Each AURA activation has a 10-second cooldown. Vision reads enemy stats, Shield creates a visible hand aura for five seconds (boosting attacks and absorbing hits), and Silencing applies control effects based on Mental Points. The player has five hearts; each unblocked enemy or projectile hit removes one heart.

The sample uses simple geometric shapes so the mechanics can be tested before adding original art, sound, and level content.
