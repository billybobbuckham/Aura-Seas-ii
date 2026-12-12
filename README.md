# aura Seas ii

A small Godot 4 prototype for an original 2D pirate-fantasy Metroidvania. It includes player movement, a 150-level campaign, fifteen scheduled bosses, and the three AURA paths:

- **Vision AURA** reveals more enemy information at levels 1, 2, 3, and 4.
- **Shield AURA** boosts attack damage while active and absorbs one hit per level for five seconds.
- **Silencing AURA** compares the player's Mental Points (100 per level) with the target's resistance. Stronger enemies have higher resistance. Sufficient power slows, freezes, or stuns; a stun also deals bonus damage.

Each AURA upgrade costs `1,000 × (current level + 1)` XP. Defeating enemies awards XP based on their difficulty rank.

## Boss campaign

A boss appears every ten levels, and each ten-level region uses its boss's theme, colors, and background motif. The original sea-raiders and oceanic threats lead into Hard Light Master (70), Rust God (80), Clock King (90), and The Maw of the Last Tide (100). Your five final bosses arrive at levels 110–150: Captain DreadKlaus uses a hook and advanced Shield AURA; Mysterioso Von Hope has no AURA and attacks with illusions; MF DINO becomes a fast raptor for ten seconds; KunoKuri Plasma masters all three AURAs; Julian Loki wields dragon powers and the God of All Crown. Their health and Mental Points scale with campaign level, and the boss test scene checks their core mechanics.

## Run

Open this folder in Godot 4 and run `scenes/menu.tscn` (configured as the project main scene). Choose **Begin Voyage** to play three separate AURA training stages before the 150-level campaign.

The tutorial teaches movement and jumping, basic attacks, then AURA upgrades and activation. Defeat each level's enemies, then travel to the glowing exit gate on the right to advance; enemies no longer advance the campaign automatically. Each ten-level region has boss-themed colors and background motifs.

## Play in a browser

The Web export is in `docs/`. To publish it with GitHub Pages, open this repository's **Settings → Pages**, choose **Deploy from a branch**, select branch `main` and folder `/docs`, then save. Once Pages finishes deploying, open `https://billybobbuckham.github.io/Aura-Seas-ii/`.

## Controls

- Move: **A/D** or arrow keys
- Jump: **Z**
- Melee attack: **X**
- Activate Vision / Shield / Silencing AURA: **C / V / B**
- Upgrade Vision / Shield / Silencing AURA: **U / I / O**

Each AURA activation has a 10-second cooldown. Vision reads enemy stats, Shield creates a visible hand aura for five seconds (boosting attacks and absorbing hits), and Silencing applies control effects based on Mental Points. The player has five hearts; each unblocked enemy or projectile hit removes one heart. Original vector character sprites and animated attack poses are in `assets/`.

The player and raiders use original vector sprite sheets with running and attack poses. The gameplay still uses a compact side-scrolling test arena, with boss-themed palettes and a visible exit gate on each stage.
