# Lyra’s combat art study

[Lyra.blend](Lyra.blend) holds the editable sculpt, clothing, hair and skin
weights. The mesh was made for Poem from Lyra’s dialogue portrait. The shared
CC0 combat skeleton supplies bone names and animation compatibility. [Model credits](../../quaternius/provenance.json)

[Face albedo](face-albedo.png) was generated with the built-in ImageGen tool
using the first cell of [Lyra’s dialogue portrait sheet](../../../portraits/dialogue-a-v1.png).
The prompt requested a symmetric orthographic face texture of the same adult
woman, a tapered face, chestnut brows, flat even light, and amber-brown almond
eyes. The eyes, lips and cheek paint are projected onto the three-dimensional
head and blended at the temples. Clothing and hair colors were authored in Blender.

The Godot scene adds the new skinned geometry to the shared sword rig. The
[passing cut](../sword_motion.gd) keeps the rear foot planted, carries the lead
foot through the cut and finishes with a separate follow-through. The duel
camera moves with the approach, favors Lyra during the windup and changes
angle for the counter while staying on the same side of the fighters.

The review runner selects the study inside a disposable first-chapter game,
records the original map sprite and the live exchange, then returns to the
tactical map. Add `--production` after the output directory to use the ordinary
campaign selector. With Revised models, the campaign uses this Blender
costume for Lyra until promotion.

From the repository root, import assets in Godot 4.5.1, then run a graphical
Godot build with this script and an absolute local output directory.

```sh
godot --path . --script "$PWD/assets/models/lyra/source/capture_fight.gd" -- "$PWD/build/review/lyra-fight"
```

To regenerate the editable scene and GLB in Blender 4.5 LTS, run the exporter
with the project root and the face atlas.

```sh
blender --background --factory-startup --disable-autoexec --python-exit-code 1 \
  --python assets/models/lyra/source/model.py -- "$PWD" "$PWD/assets/models/lyra/source/face-albedo.png"
```
