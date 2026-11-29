# Combat motion review

Poem’s eight Debug starters were recorded through the actual tactical selection, cut to the arena, weapon action, and return. Both recording passes used seed 309 and Revised models. All eight produced identical final HP before and after the presentation changes.

| Starters | Review and change |
| --- | --- |
| Sword, duelist, and axe | Compared the silhouettes through the approach and contact. Kept the close grounded staging for ordinary sword and axe exchanges. The furnace scene uses soft light on the fighters to separate them from the dark stone. |
| Lance | The original camera left a broad gap around the fighters after they closed in. Foot combat now brings the figures closer on preparation and contact. |
| Bow and spell | The shot starts on the actor’s preparation and shifts toward the target during projectile flight. A wider lane remains for ranged travel. Harbor warehouses now sit farther to the side so the water and quay lights read between the fighters. The observatory uses soft light on the figures. |
| Staff | The shot follows the transfer from the caster to the patient, with the recovery cue and full patient stance in view. |
| Mounted lance | Retains room for the mount while giving the moving fighter a small framing shift. |

The pass keeps the fitted class animations and the existing combat event timing. Further character-specific animation can use the same eight starters as a comparison.

From the project root, run the capture script in graphical Godot. Optional names after the output directory select a subset of the starters.

```sh
godot --path . --script scripts/capture_combat_review.gd -- "$PWD/build/review/combat"
```
