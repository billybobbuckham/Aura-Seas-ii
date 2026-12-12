# aura Seas ii

A small Godot 4 starter prototype for an original 2D pirate-fantasy Metroidvania. It includes player movement, a test area with enemies of increasing difficulty, and the three AURA paths:

- **Vision AURA** reveals more enemy information at levels 1, 2, 3, and 4.
- **Shield AURA** increases attack damage by 5% per level and reduces incoming damage by 5% per level, down to a 40% damage floor.
- **Silencing AURA** compares the player's Mental Points (100 per level) with the target's resistance. Stronger enemies have higher resistance. Sufficient power slows, freezes, or stuns; a stun also deals bonus damage.

Each AURA upgrade costs `1,000 × (current level + 1)` XP. Defeating enemies awards XP based on their difficulty rank.

## Run

Open this folder in Godot 4 and run `scenes/main.tscn` (also configured as the project main scene).

## Controls

- Move: **A/D** or arrow keys
- Jump: **Space**
- Melee attack: **J**
- Silencing AURA: **K**
- Read enemy stats: **E**
- Upgrade Vision / Shield / Silencing AURA: **U / I / O**

The sample uses simple geometric shapes so the mechanics can be tested before adding original art, sound, and level content.
