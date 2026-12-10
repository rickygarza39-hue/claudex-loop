# Models made in Forge Studios

These models were generated in **Forge Studios** (the local AI text/image-to-3D app),
2026-11-26, on its free Hugging Face backend:

1. **Concept**: Forge's concept board painted two pictures per brief with FLUX.1-schnell.
   The best of the two was picked by eye.
2. **3D**: the picked picture was built with **TRELLIS** (textured).
3. **Rig** (characters only): Forge's auto-rig (Make-It-Animatable) added a 22-bone
   Mixamo-style skeleton and one run-cycle clip.

The art direction came from a private mood board of commercial horror games. Only its
qualities were used (silhouette first, wrong anatomy, the face as the horror, wet raw
materials against dull cloth, one strong amber light); no picture from it went into Forge
and none of its characters are copied.

## How the game uses them

- Every file replaces the built-in model of the same slot name (see `README.md`).
- Forge models face **+Z**; `Models.YAW` turns each one to face -Z.
- `watchtower_top` stands on the tower building's roof (`Models.LIFT`).
- Survivors: `survivor_engineer`, `survivor_medic` and `survivor_trapper` are used for
  those roles instead of `survivor`.
- The rigs bring a single run clip. `Actor` plays it for every state: at running speed
  when moving, slowed right down (a sway) when standing.
- `scripts/tests/forge_models_test.gd` checks every killer loads at its height and that
  its clip moves the skeleton.

## Briefs

| Slot | Brief (text sent to the concept board) |
|---|---|
| killer_tracker | a gaunt starved humanoid with backward-bending digitigrade legs, hunched forward, wet grey-brown skin, a stranger's face stitched on as a sagging mask over a rusted respirator, six small glowing amber eyes, ragged black coat strips, very long hooked metal finger-blades, glowing amber veins |
| killer_brute | a huge bloated slaughterhouse giant, grey skin over raw meat, flesh hump with bone spikes, face sewn shut behind a welded iron cage, one burning amber eye, blood-soaked butcher apron, massive cleaver and a meat hook on a chain |
| killer_lurker | an extremely tall emaciated humanoid, skeleton in pale grey skin, very long neck, unhinged jaw of needle teeth, long tongue, glowing red eye pits, too-long fingers, bone spurs |
| killer_foreman | an infected mine boss, hard hat and gas mask fused to the skull by amber crust, cracked lenses glowing amber, blood-stained canvas work coat, tool belt, a bloody pickaxe |
| killer_hollow | a pale emaciated miner on all fours, no face but a vertical toothed slit, chest split open with ribs bent out like a jaw around a glowing amber cavity, bone blades from the forearms |
| killer_furnace | a smelter worker burning from inside, charred black skin with glowing lava cracks, welding helmet melted on with a glowing slit, scorched leather apron, red-hot poker |
| killer_tally | a very tall thin figure in a yellowed hazmat quarantine suit, pitch-black empty visor, tally marks scratched in dark red all over, too-long pale fingers, a stub of chalk |
| killer_choir | three bodies fused into one, three screaming heads with pale glowing eyes, four arms, tattered dark red choir robes, glowing amber veins |
| survivor_engineer | a tired mine engineer, mustard work jacket, yellow hard hat with headlamp, goggles, tool belt, backpack, flashlight |
| survivor_medic | a field medic with a ponytail, off-white canvas jacket with red cross armband, medical satchel, backpack, flashlight |
| survivor_trapper | a rugged trapper, fur cap with ear flaps, blue flannel under an olive vest, rope coil, backpack, flashlight |
| elite | a miner turned by the amber infection, torn work clothes, glowing amber crystal growths from shoulder and head, glowing eyes |
| husk | a grey withered stooped human shell overgrown with dull amber crust and roots, ragged clothes, empty eyes |
| mine_frame | an old timber mine entrance frame with braces, a hanging lantern and a warning sign |
| watchtower_top | a small weathered wooden watchtower cabin on timber stilts, tin roof, ladder, searchlight |
| telegraph_pole | an old leaning wooden telegraph pole with two crossarms, glass insulators, cut wires |
| wall_lantern | a rusty iron wall-mounted oil lantern on a bracket, warm amber glass |
| helicopter | an old olive-drab military rescue helicopter, chipped, skids, two-blade rotor |
| nest | a hive of glowing amber crystal over roots, bones and a broken mine cart |
| shop_terminal | an old 1950s company supply vending terminal, rusty green cabinet, glowing green screen, keypad, hatch |
| station_antenna | a tall thin rusty lattice radio mast with guy wires and a red light |
| station_transmitter | an old 1950s field radio transmitter on a stand with a small dish, dials, cables, glowing valve |
| station_base | a battered wooden workbench with an old radio set, tools, cables and a lamp |

Every brief ended with the framing Forge needs: full body (or "game asset"), front view,
isolated on plain white background, realistic gritty game art, high detail 3D render.
Characters also asked for an A-pose so the auto-rig could find the limbs.
