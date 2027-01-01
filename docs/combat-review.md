# Combat motion review

Poem’s eight Debug starters were recorded through the actual tactical selection, cut to the arena, weapon action, and return. Both recording passes used seed 309 and Revised models. All eight produced identical final HP before and after the presentation changes.

| Starters | Review and change |
| --- | --- |
| Sword, duelist, and axe | Compared the silhouettes through the approach and contact. Kept the close grounded staging for ordinary sword and axe exchanges. The furnace scene uses soft light on the fighters to separate them from the dark stone. |
| Lance | The original camera left a broad gap around the fighters after they closed in. Foot combat now brings the figures closer on preparation and contact. |
| Bow and spell | The shot starts on the actor’s preparation and shifts toward the target during projectile flight. A wider lane remains for ranged travel. Harbor warehouses now sit farther to the side so the water and quay lights read between the fighters. The observatory uses soft light on the figures. |
| Staff | The shot follows the transfer from the caster to the patient, with the recovery cue and full patient stance in view. |
| Mounted lance | Retains room for the mount while giving the moving fighter a small framing shift. |

The roster pass keeps the fitted contact poses and adds separate class movement for preparation, release, recovery and reactions. Individual fighters and promotions vary their stance and commitment. The motion follows animation progress while stepping and pauses with the fighters during hit-stop.

The revised sword approach now reserves up to the last forty-four centimetres of travel for a fitted planting step. The rear foot lands and holds its world position while the lead foot steps into the ready pose. A recorded mirrored approach previously moved a foot 39 cm in one frame during the transition into windup. The new step reaches the same fitted strike spacing, and the sampled rear position stayed fixed through the remaining root travel in 72 base and promoted approach samples. The full browser exchange includes the map push, the company sword dealing eight damage, the Crown scout dealing four, and the return to the same tactical view. [Watch Lyra plant and strike](../build/review/sword-approach-plant/lyra-plants-and-strikes.mp4). The clip uses the recorded game audio with increased capture gain.

Arden’s landing now selects the preparation clip for his weapon and whether the strike is critical. The right boot anchors the cut as the left steps into guard. Seamfinder sets the left rear boot and blends the moving weapon hand into its fitted forward carry before the right foot drives the point. The 48 mirrored samples across his three outfits preserved the windup and weapon pose, with at most 14 mm of rear foot drift. At The Unlocked Mill, his Tempered sword dealt 24 damage and Seamfinder dealt 21 to the same Roof marksman in two fresh Debug encounters. [Watch both map-to-combat exchanges](../build/review/arden-approach-plant/arden-clears-the-mill-road.mp4). Capture audio gain increased by 10 dB.

Sable slows into the heavier shielded stance over the final part of her approach. The revised step reduced her largest one-frame boot movement from 34.5 to 12.0 cm in the measured 1.36 m approach. She keeps her rear boot fixed within 1 mm after landing in the 48 ordinary and critical lance and javelin samples. The shield and spear reach the same prepared pose, and the two-tile throw keeps its stationary opening. The ground cue follows the planted ball of the foot for the sword and shielded approaches. Sable struck the Levy bow for 16 damage at The Lower Flood in the packaged browser build. [Watch Sable plant and thrust](../build/review/sable-approach-plant/sable-plants-at-lowwater.mp4). Capture audio gain increased by 10 dB.

Jory’s mare slows into the last 44 cm of the approach and sets each diagonal hoof pair in turn. One planted pair supports the horse until the other lands, and the rider’s boots and reins follow the fitted saddle motion. The 72 mirrored samples covered regular and charge approaches across his three outfits and both lance types. The supporting hooves stayed fixed, with at most 10.3 cm of hoof movement in one display interval. The camera closes on a mounted lance exchange against an adjacent archer, then preserves the full flight lane for ranged attacks. At the Lantern Quay, two 17-damage Willow lance thrusts left the Contract bow at 16/50 HP. [Watch the approach, both strikes and return](../build/review/jory-mounted-landing/jory-at-lantern-quay.mp4). Capture audio gain increased by 10 dB.

When Lyra uses **Slip the Guard**, she plants her rear boot, slips the front foot out, and brings the sword below the line of the guard. The camera looks along her flank before returning to the fitted contact. Criticals retain their dedicated anticipation. [Watch the complete Cinderford exchange](../build/review/lyra-slip-the-guard/slip-the-guard.mp4).

The attack forecast draws a gold mark between the visible sprites and a dashed rose return mark when the foe can counter. At compact widths, automatic camera framing keeps the pair between the portraits. Dismiss the forecast to return to the board view.

As the tactical camera pushes in, both fighters get ready on the map, starting with the first striker. Recruits with a distinct preparation frame use it. Older sprite sheets use their planted step. When one fighter is nearly behind the other, the camera swings to the side so both sprites read clearly before the cut. The poses hold through the aperture. The weapon release and damage play in the arena, and the map camera returns to its previous position and zoom.

Tactical condition labels follow their sprites and sit above carried-unit or chest badges. They hide with the health markers during the camera cut and return with the tactical view. Warping and rescues fade the label and its outline with the recipient.

The opening follows the distance between the two 3D fighters. A longbow exchange opens across both piers early enough to see both stances while the tactical map still surrounds them. Close exchanges open across the shorter space between their fighters.

The arena places weapon releases, contacts, and shield blocks on the side where they occur. Menu cues, map cues, and the Calm/Ablaze score keep their established mix. In a browser recording of Sera’s shot across Glass Harbor, the release favored the left channel by 1.06 dB and the hit favored the right by 2.25 dB.

### First browser exchange at the Drowned Archive

The cold browser capture of Jory at the intake stair measured 3 ms to place scenery, 59–67 ms to batch it and 544–573 ms to draw the first arena frame on ANGLE Metal. A separate CPU trace counted 97 shader and program status calls taking at least 2 ms each in that frame. Godot’s WebGL Compatibility renderer compiles these variants on their first visible draw. [Godot 4.5 shader compilation guidance](https://docs.godotengine.org/en/4.5/tutorials/performance/pipeline_compilations.html#compatibility)

An isolated warmup drew the actual room and pair offscreen while the save loaded. It reduced the exchange’s largest pause from 657 to 272 ms in the traced runs, and increased the longest map load pause from 2.2 to 3.9 seconds. A cold run with the arena’s directional shadows disabled took 3.37 seconds to draw the first arena frame. Both experiments stayed outside the release build.

The Archive now reuses eight painted mesh parts for each printer’s cabinet. In eight alternating pairs within one local Chromium session, median CPU construction and batching fell from 704 to 441 ms for the same tactical map and from 73 to 57 ms for its gallery. The equivalent headless macOS map samples measured 228 and 194 ms. The comparison isolates scenery construction from drawing, shader compilation, and save import. The tactical map still has 93,740 vertices and the gallery still has 12,666. [Timing samples](../build/review/archive-case-cache/construction-timings.json)

Staff users raise the staff and gather their free hand. A flash at the crystal is followed by a seal and rising light around the recipient. The health display starts rising when the seal opens. Both battle views show the same floor mark for each invocation. Discord draws broken rings under its target, Kindle light puts a sunburst on the chosen square, and Gather light opens three petals under each patient. Ordinary treatment and revival use the recovery circle.

When a Vesper staff’s Sleep seal reaches a fighter, their eyes close and their gaze drops. The closed eyes persist through a later hit while Sleep is active. The pose returns to its lowered gaze after the recoil.

Meret and Linnet’s ordinary treatments open on both fighters, move in on the caster’s gesture, and cut to the patient at the instant the seal opens. The two angles stay on the same side of the action and fit both horizontal placements and narrower windows. Adjacent grounded treatment now stages the allies 2.8 m apart. When personal dialogue occurs, each line has its own three-quarter shot. Revised grounded patients relax their stance with their feet planted. Sword users lower the blade away from the caster and lift the free hand when restored. At Needle Weir, Meret’s Mending staff restored 12 HP to Lyra, whose health rose from 43 to 55 as she responded to the seal. The 156 base and advanced mirrored samples kept both feet planted and the lowered sword tip at least 0.333 m above the ground. [Watch the treatment from the map through the return](../build/review/standing-treatment/meret-treats-lyra.mp4). Capture audio gain increased by 10 dB.

In **Two patients at Scribe’s Close**, choose Meret and target Sera one square east. The revised Ranger’s fall now settles against the bridge paving. Meret rolls the staff clear of her hood as she opens her palm. Both hands stay visible while she opens the seal. [Watch Meret revive Sera](../build/review/meret-gesture/sera.mp4). Sera braces with her free hand and brings her feet under her before standing. Choose Linnet and target Oren two tiles west. Linnet extends their hand toward him before lifting it, keeping their face visible at the seal’s opening. The browser exchange shows the map transition, both lines of dialogue, the 16 HP recovery and the return to the map. [Watch the revival](../build/review/linnet-revival/oren.mp4).

Ivo reaches low with his free hand and opens his palm upward for a revival. The camera keeps his staff crown and the fallen patient in the same frame, then shows the patient rise when the seal opens. His three Warden outfits use the same rooted motion. [See the exchange at Scribe’s Close](../build/review/ivo-revival-gesture/ivo-lifts-the-seal.jpg).

Bow shots stage the archer and target farther apart in the arena, with wider lanes at three and four tiles. Both fighters stay in frame through the arrow’s flight. A short, pale streak follows the fletching through the arena and fades as the arrow lands or passes the target. When an ordinary hit lands, the camera moves in on the recipient’s reaction and opens up again for the next arrow. Misses keep the wide view so the dodge and the arrow’s path stay visible. Guards, assists and authored critical reactions use their own framing. Quick Map uses the arrow model at tactical scale. Equipment range comes from the equipped bow.

At Cinderford on Hard, send Oren and Lyra toward the upper bridge and Sera to the west bank just south of them. End the phase to see her counter the Sun sworn. Sera now lowers her bow elbow and brings the string to her jaw, with a higher grip for elevated targets. The shot opens back out to both fighters as the arrow leaves the string.

Tem’s ordinary Scout bow and Watchtower bow preparations now move in on his planted stance and follow the draw toward his sight line. The three-tile Watchtower shot holds for another 0.11 seconds at full draw, accompanied by the bow strain sound, then pulls out across the 8.94 m arena as he releases. The fitted arrow continues from the string through the complete lane. At Weights and Measures, Tem’s Watchtower bow dealt 19 damage and the Weights office bow replied with 12. [Watch the exchange from the forecast to the map return](../build/review/tem-sighted-preparation/tem-at-the-weights-office.mp4). Capture audio gain increased by 10 dB.

In **A shot across the loading yard**, target the Ash-bank watch with Sera. The watch raises the bow at a cant, straightens it and lowers the elbow clear of the hood before shooting downhill. The loading yard now shows the 3D ovens and trees against the painted kiln district. In a bow duel, the ash bank rises under the archer with the height advantage. Move Sera to the same ridge for a level shot. With revised models, an Imperial Ranger’s ordinary counter opens on the archer as they lift and draw their bow. The camera returns to the full lane for flight and stays on the same side of the exchange. **Five arrows on the roof** shows the counter between Sable’s two spear throws.

On soft ground or the Glass Harbor decks, a missed arrow drops past the defender and settles point-first. Its fletching trembles briefly on impact. At the harbor, an arrow can lodge only where the pier has planks. The miss and counterattack keep their original timing.

A decisive hit returns to the fallen unit’s map square. The finishing shot holds both fighters as the fallen one begins to fade. The map opens on the same square and holds briefly as the settled sprite disappears, then returns to the player’s previous view. Rescuable allies keep their wounded sprite and countdown. The Binder keeps his ink escape.

Adjacent support strikes keep the lead, supporter and defender in the same shot. The lead backs out of the line while the supporter enters on their own feet or mount. After the assist, the supporter clears the lane and the lead returns before the counter. A finishing support strike stays with the supporter for the victory pose.

A partner guard has its own camera angle. The partner steps across the attack lane and braces before the enemy releases. The camera keeps the attacker, the guard and the protected ally in view. At Mill Gate, the Mill watch’s spear touches Sable’s raised shield, then she steps clear for Lyra’s follow-up.

A successful Lunge finishes with a raised shot of both fighters. The defender starts to give ground, then the attacker passes in a separate lane. Riders use a wider pass and keep their ground-driven gait. The health plates clear after the final strike, and the tactical view returns on the exchanged squares. Quick Map shows the same exchange with sprites.

From the project root, run the capture script in graphical Godot with a fresh output directory. It saves one compressed JPEG per stage of the exchange and maps each stage to its frame in `review.json`. Optional names after the output directory select individual starters.

```sh
mkdir -p build/review
review_dir=$(mktemp -d "$PWD/build/review/combat.XXXXXX")
godot --path . --script scripts/capture_combat_review.gd -- "$review_dir"
```

Add `--frames` after the output directory when you need a 24 fps sequence for motion timing or a video edit. Use a temporary directory for this sequence and keep the finished clip or the stills you want to refer to again.
