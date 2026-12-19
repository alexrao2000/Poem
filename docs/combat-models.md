# Authored combat models

**Revised models** are the default for new preferences. They cover the 24 main recruits, both legacy recruits, ordinary enemies, named commanders, and all 16 promotion paths. Knights use fitted armor, shields, melee thrusts and thrown spears. CC0 Quaternius rigs and selected clips drive original Poem faces, costumes, colors, and equipment. Unlisted outfits and equipment use the original models.

**Options → Character models** offers both sets. The game retains saved appearance choices, and older settings files without a model choice use the original set. **Restore defaults** selects the revised set. The preference is stored on the device. Debug sessions inherit it and offer separate temporary class switches.

Godot 4.5 imports `.glb` and `.gltf` into scenes and exports those imported resources for both browser and native builds. Put model files and their textures under `assets/models/`. Prefer a `.tscn` wrapper around the imported scene when adding weapons, a mount, `BoneAttachment3D` effect sockets, or other accessories. The wrapper and all dependencies must remain local. The project exports all resources, so catalog references are included even when no `.tscn` directly references them.

The character viewer offers **Use current settings**, **Original models** and **Revised models**. Switching retains selector focus, facing and zoom, cancels the old actor’s pending replay and restarts the selected action when possible. Reopening uses the active settings again. Unsupported revised outfits show a notice and use the original model. The [viewer-selection check](../tests/test_preview_models.gd) covers all recruits and promotions, real switches, controls at three sizes and exact campaign and preferences file comparisons.

A ground Rider’s character preview offers **Mounted** and **On foot**. The selection updates the map sprite and 3D action together. It keeps the chosen model style, facing, zoom and replay within the viewer. Reopening starts in the unit’s current stance.

## Campaign combat art

New profiles use **Revised models** by default. The normal campaign selector attaches the Blender-built portrait mesh and outfit to the class rig and preserves equipped gear, mounts, enemy identity, and promotion layers. Lyra retains her separately sculpted base costume. Original models and the source-rig studies remain available in their existing menus.

Ordinary sword cuts use a planted rear foot, a passing step, and a shared follow-through. The duel camera stays on one side of the line during a melee counter. Ranged and mounted exchanges use wider framing.

Cassian sits back on both boots and draws the blade toward his shoulder before the passing step. Vanguard, Standard Bearer and Dawnblade use this preparation for ordinary sword cuts. At contact, his sword and feet meet the same marks as the shared cut.

Oren brings his shield forward before setting the lance. He shifts through his front leg as the point reaches the target, then brings the shield and lance back into carry. Both boots stay planted through the thrust. Knight, Bastion and Sentinel use the motion for ordinary melee lance attacks.

Petra lowers the shield beside her hip, levels her lance early and shifts forward through the thrust. The camera moves in on ordinary ground exchanges so the guard and point are visible together. Knight, Bastion and Sentinel use the preparation with their fitted spears, pikes and lances.

Rook sets the shield across his body before a surviving physical hit and rolls his weight back over planted boots. A critical hit bends his knees further and turns the plate as he catches the blow. He keeps his lance in hand while he recovers. **Hit reaction** and **Critical reaction** replay both sequences on Knight, Bastion and Sentinel.

Hale lowers the head of his held axe or hammer after a decisive blow, glances down and brings it back into carry over two planted feet. A three-quarter shot keeps the weapon and the ground beneath it visible. Corsair, Stormbreaker and Trailguard share the gesture for six held weapons, including the Faultline axe. Select **Finishing flourish** in the model viewer to replay it.

After a successful **Drive Back**, the camera pans toward the defender’s landing while the attacker holds guard. The defender backs away and settles into guard before the map returns. The shot follows foot and mounted fighters in the same lane and leaves room for both at narrow widths.

Nell slips her lead foot outward and lowers the sword before stepping into her ordinary cut. Her rear boot stays planted until contact. Duelist, Sword Dancer and Oathkeeper use the same feint.

Yuna pivots out of an incoming strike while her rear foot holds. She lets the weapon pass, brings her lead foot back and resets her blade before a possible reply. The melee camera rises to show the crossing blades and footwork. Duelist, Sword Dancer and Oathkeeper use the step with all six swords. Select **Evasion** in the model viewer to replay it.

Silas lowers his sword, checks the road past his opponent and returns to guard with both boots planted. The camera closes on Silas for the gesture before widening for the map return. Duelist, Sword Dancer and Oathkeeper use the same finish with each of his four swords, including the estoc. Select **Finishing flourish** in the model viewer to replay it.

Meret and Linnet have separate staff animations with their base and advanced outfits. Meret leans toward the patient and holds her free hand low with an open palm. Linnet raises their free hand and traces a short sign before bringing it back toward their chest. Both plant their feet and keep the staff in its supporting hand. They hold the final gesture until the recipient’s seal opens, then lower the free hand through the recovery. The model viewer’s Heal action plays the full sequence.

For ordinary healing between grounded allies, Meret and Linnet get a close three-quarter shot that keeps the free hand and staff crown visible. The flash stays on the caster through its release. The camera cuts to the recipient when the seal opens and their health rises, then widens to include both allies. Meret turns her palm down in reassurance, while Linnet brings the sign back to their collar. During adjacent ordinary treatment, the revised patient straightens into a relaxed stance with both feet fixed. Sword patients lower the sword and respond with their free hand, while other jobs retain their fitted equipment. Personal dialogue moves to the speaker’s close-up and returns to the treatment framing. The recovery motion begins with the seal and health rise.

Hostile staff casts use a separate motion on each Warden and both advanced outfits. Meret raises her free hand and presses it palm-down as the staff flares. Linnet draws their sign high and sweeps it outward. The camera follows the gesture before cutting to the target’s seal or the resistance cue. A staff such as Vigil keeps its ordinary treatment motion when used to heal an ally.

Meret’s olive surgeon’s sling wraps over her shoulder and follows it as she moves. A stitched leaf runs above the medicine pocket. Two bottles, shears and rolled dressings sit along the front. The fitted sling is visible in the character viewer and the Ward cutaway at Scribe’s Close.

With a Solace staff, Meret presses an upright palm toward the ally for **Ward**. Linnet traces an arch and draws the hand across to close it. The camera cuts to the recipient as the shield seal rises, and Quick Map shows the same blue seal at tile scale. **Ward** in the model viewer plays each gesture on Warden, Luminary and Wayfarer. Try both casts in **Two wards at Scribe’s Close** in Debug.

Linnet’s violet stole falls over both linen shoulders. The red tallies and gold edging bend with the sleeves, and a small leather register case hangs from the belt. Compare the fitted model with their portrait in **Close-up**, then watch the shoulder cloth follow the raised palm during **Ward**.

With a Commons staff, Meret opens **Gather light** from a low palm and sweeps her hand outward. Linnet traces a loop in front of their chest and lifts their open hand. The close-up holds on the caster and staff. The tactical view returns for the seals and health gains at every recipient, including allies behind the caster. **Gather light** in the model viewer replays the gesture on all three Warden outfits.

With a Lantern staff, Meret cups an open hand below the new light. Linnet raises their hand and turns it outward to uncover the lantern. The close-up holds each gesture through the flare at the staff crown. The targeted ground stays under fog until the gold seal opens on the tactical map. Equip a Lantern staff in the model viewer to replay **Kindle light** on Warden, Luminary and Wayfarer. **Two lights in the gallery** in Debug puts both Wardens at the Drowned Archive.

With a Mirror staff, Meret sweeps her free hand low and turns her palm upright. Linnet draws their fingers down from above shoulder height. Both keep the staff in their right hand and their feet planted. The staff flashes in the close-up. The camera returns to the map and holds on the target tile as the decoy rises inside the mirror seal. Equip the Mirror staff and choose **Raise decoy** to replay the gestures on Warden, Luminary and Wayfarer.

Meret opens **Warp** from her waist. Linnet lifts their hand before sweeping it forward. Both reach out and draw the hand inward for **Recall**, with Meret gathering low and Linnet bringing the hand across their collar. The staff lights during the close-up. The ally stays at the departure tile until the map seals open. Equip Horizon or Waymark to replay either motion on Warden, Luminary and Wayfarer in the model viewer.

With a Rivet staff, Meret steadies her free hand low before pressing down. Linnet rolls their palm up and pushes it forward to set the rivet. A close-up shows each gesture, then the camera cuts to the recipient for the amber seal and the item’s old and new uses. Quick Map shows the same change. Equip the Rivet staff and choose **Mend gear** to replay the cast on Warden, Luminary and Wayfarer.

Meret ducks behind her forearm when an attack misses. Linnet pulls their free hand in and turns side-on. Both keep their feet planted and their staves in hand, then return to ready. **Evasion** in the model viewer plays each motion through recovery.

When they survive a critical blow from a physical weapon, Meret lowers into a deeper brace and holds her ribs with both feet down. Linnet turns and catches their weight with a back step, then draws that foot under them. Both keep their staves in hand. The camera moves closer after impact and widens once they recover. **Critical reaction** in the model viewer shows the full motion on Warden, Luminary and Wayfarer outfits.

Sable wears a folded watch scarf fastened by the heron from her portrait. Two fringed ends fall over the blue plates, and the outer end carries embroidered reeds. The Knight, Bastion and Sentinel use the fitted scarf in combat and on their map sprites. The Knight’s atlas leaves extra space around the spear at the same on-map scale.

The same watch heron appears in gold on Sable’s combat shield. It follows the curved face through her guard, strike and recovery. The Knight keeps the narrow rim, and the Bastion’s broader rim carries the same mark.

Sable slows into the last step, sets her rear boot, and closes her leading boot into the spear-and-shield stance. The contact cue uses the planted boot. She brings the shield forward before lowering her spear into the thrust. She keeps the shield up through the recovery and uses the same planted brace when she intercepts a hit for a partner. Her Knight outfit and both promotions use the motion. Javelins retain their long-range throw.

On a critical javelin throw, Sable sinks behind her shield and draws the spear back over her shoulder. Both feet stay down as she drives her arm forward. The camera moves closer for the brace and opens the lane as the spear flies. She lifts the shield back into guard with an empty hand. The model viewer’s **Critical throw** plays the entire movement.

When Sable survives an ordinary physical hit, she raises her shield into the attack. The strike and damage cue meet the shield face. Her weight shifts onto her rear foot with both feet planted, then she regains her stance before countering. Melee contact gets a lower three-quarter shot, and projectiles keep the firing lane in view. The Knight, Bastion and Sentinel outfits share the recoil.

On a miss, Sable shifts behind one leg and turns the shield edge outward as the strike passes. Both feet stay planted, and her spear remains in its fitted carry. Melee misses use the low three-quarter shield view. Against projectiles, the camera keeps both fighters in frame. She straightens and squares the shield before countering. **Evasion** in the model viewer plays the slip and recovery for her Knight, Bastion and Sentinel outfits.

After a decisive hit, Sable lowers the rim of her shield to look beyond the opponent, brings it back into guard, and keeps both feet planted. She lifts a held spear into carry, or finishes with her throwing hand empty after releasing a javelin. A front three-quarter shot holds the gesture before the camera returns to the battlefield. **Finishing flourish** previews the motion on Knight, Bastion and Sentinel.

Tem gathers the bow low over a planted stance and settles at full draw before release. His fingers open and the drawing hand follows through while the arrow crosses the arena. For a critical shot he sinks deeper at the knees, tilts the bow as it rises, and straightens it before the shot. The camera moves in from the front as he draws and cuts back to both fighters before release. Ranger, Sharpshooter and Pathfinder use both motions. The two-tile Scout bow leaves 7.30 metres between fighters. The Watchtower bow’s three-tile shot opens that to 8.94 metres. Ordinary preparations use a close three-quarter view of his hands, bow and stance. The three-tile Watchtower release adds a short hold at full draw and follows the bow strain with a pullback over the complete arrow lane.

Tem starts with an arrow on the string. For each additional shot, he lifts one from his hip quiver, carries it to the bow, and sets it on the string. The camera closes on the nock and opens again for the flight. The quiver and grip fit Ranger, Sharpshooter and Pathfinder. Choose **Nock and shoot** in the model viewer, or use **Before the spear comes back** in Debug to see three reloads in a four-arrow exchange.

When Tem survives a critical hit from a physical weapon, he rolls the bow across his body and catches his weight on his rear foot. The forward foot stays planted as he steps back and then brings his rear foot under him. The camera keeps both boots and the low bow in frame, then widens for the next shot. The bow stays empty until Tem readies another arrow. **Critical reaction** in the model viewer plays the recovery on Ranger, Sharpshooter and Pathfinder.

After a decisive shot, Tem rolls his bow low and looks down the lane with both feet planted. The camera moves to his side for the gesture and widens before the map return. His bow stays empty through the finish. Select **Finishing flourish** in the model viewer to play it on Ranger, Sharpshooter or Pathfinder.

Jory leans into the mounted approach. In the final step, the mare plants a diagonal pair of hooves ahead of the body, then picks up and sets the remaining pair as she comes to a stop. The saddle height follows the supporting hooves, and Jory’s stirrups and reins stay fitted. As he lowers the lance, his horse drops its forequarters over four planted hooves. The saddle moves with the horse, and Jory settles upright as he lifts the lance to carry. His Rider outfit and both promotions use the approach, thrust, and recovery. At two tiles, the javelin uses its mounted throw.

On foot, Jory draws the lance back as he loads his rear leg, then bends through the front knee to deliver the point. Both boots stay planted through the ordinary thrust and recovery. Rider, Outrider and Iron Lancer use the gesture after dismounting. The melee camera closes on the preparation when both fighters are on foot.

Each dismounted outfit has its own four-facing map atlas rendered from the fitted model. The scarf, armor and lance carry through the tactical movement and attack poses. The character viewer reads the same atlas as the battlefield.

For a critical javelin, Jory gathers the reins as his horse rocks back onto its hindquarters. He draws the spear overhead, drives forward from the saddle, then comes upright with his throwing hand empty. All four hooves stay planted. The camera closes on the preparation and widens for the projectile. Select **Critical throw** to see the full motion on Rider, Outrider, and Iron Lancer.

After a decisive hit, Jory sits back as the horse settles on all four hooves. He raises a held lance before lowering it to carry, or brings his empty hand toward the reins after throwing a javelin. The left hand stays on the reins. The camera closes on the mounted finish and returns to the wider shot for the transition to the map. Rider, Outrider and Iron Lancer use the new motion. **Finishing flourish** in the model viewer previews the mounted lance finish.

Arden closes the last part of his approach by planting his right boot and stepping into the fitted sword guard. With an estoc he plants his left boot and brings the point into his ready grip. Both ordinary and critical attacks use the corresponding landing stance. Arden sets his sword in a high guard with both feet planted. His weight shifts forward as he cuts, then he lifts the edge back to guard before settling. Vanguard, Standard Bearer and Dawnblade use the same guard, cut and recovery in ordinary and critical exchanges. With an estoc, Arden sets the point, steps forward with his rear foot planted, and retracts the blade before returning to guard. On a critical hit he lowers his stance and steps farther into the thrust. The camera moves in on the point while keeping the planted foot in view.

After a decisive hit, Arden lowers the blade away from the road and calls the company forward with his free hand. A front three-quarter shot keeps the blade, gesture and both boots in view before the return to the map. Select **Finishing flourish** in the model viewer to play it with his sword or estoc.

For a miss with Arden’s fitted sword, his left foot holds while his right foot lifts and steps outside the strike. He brings his right foot back under him and returns to high guard before a possible follow-up. The closer melee shot keeps Arden and the passing weapon in frame. Vanguard, Standard Bearer and Dawnblade use the sidestep and can preview it under **Evasion**.

With the estoc, Arden draws the point low and outward as his right boot steps back. His left foot holds while his torso turns away from the blow. He brings the estoc back into its forward carry before preparing the next thrust. Vanguard, Standard Bearer and Dawnblade use this motion. Equip the estoc and select **Evasion** in the model viewer to replay it.

For a two-tile Lamplight critical, Arden gathers the light above his shoulder with both boots planted. He sweeps the blade down across his body, leaving a green arc as the edge flies from the tip. The camera closes on his preparation and cuts wide before the release. Vanguard, Standard Bearer and Dawnblade share the motion. **Lamplight cast** and **Critical Lamplight cast** in the model viewer play both animations from ready through recovery.

The fitted roster uses the original garment colors with woven cloth, worked leather, and brushed steel. The detail follows each garment’s UVs and fades at screen sizes that can no longer resolve the grain. Lyra’s mantle and trim use the same detail with their existing floor contact. Defeated fighters use the standard fade, including their finished surfaces.

Hair has directional strand shading over the painted colors on the fitted heads. The shading bends with the hair UVs. Fine grain fades at tactical distances, and the broader directional sheen remains visible as the camera moves.

The fitted faces ease into class-specific focus during preparation. Critical anticipation narrows the lids further and holds the expression through weapon release. Guards and hits have their own intensity. Blinking still takes priority, and hit-stop pauses the expression with the rest of the fighter.

Fitted ears, necks and exposed hands use the same skin base color and diffuse shading as the sides of the painted head. This removes the change of tone where the separate head mesh meets the outfit.

The arena starts in a higher, wider shot after the tactical zoom. The camera descends over 360 ms as the veil opens, with most of that movement visible after the opaque cut. It reaches the working shot before the first attack or staff cast.

Confirm **Advanced training** at the war council to see the recruit’s original outfit turn and give way to their promoted outfit. The recruit performs their finishing gesture when one is available. The result lists the applied gains. The campaign saves at confirmation, before the scene begins. **Skip reveal** opens the result immediately. **Quick Map** returns straight to training with a save notice.

The authoring scripts and in-engine capture commands are in the [company art source guide](../assets/models/company/source/README.md).

## Authoring contract

- Model faces local **-Z**, Y is up, feet sit at Y=0. The existing camera expects a roughly 1.8–2-unit standing character. Use catalog scale/yaw/offset for an explicit correction. There is no automatic bounding-box normalization.
- Bake locomotion in place. The cinematic moves the outer actor; root translation inside a walk/attack clip would otherwise double its movement.
- Keep the imported skeleton, skin, mesh and animation tracks together. The adapter does not retarget bones or combine unrelated skeletons.
- Include an AnimationPlayer and clips covering idle, advance, windup, strike, hit, evade and down. Map existing asset names; no renaming is required. Idle/advance loop. Other phases hold their final frame. A single slash can be split into windup and strike at its contact frame.
- Animation sections are played at a speed that fits the cinematic phase duration. Animations do not apply damage, consume randomness or dispatch gameplay events. Avoid method, audio and gameplay-property tracks in supplied clips.
- Optional `projectile`, `impact` and `gaze` sockets point to Node3D nodes within the model. Place `gaze` at eye height so a procedural opponent can look toward it; without one, the adapter uses a point 0.55 units above the impact socket. A Marker3D under BoneAttachment3D is suitable. Without sockets, effects use the existing chest-height position.
- Include weapons, class clothing, and mounted geometry in the scene. The adapter does not graft procedural equipment onto an authored skeleton.
- Use compact meshes and atlas textures with the Compatibility renderer in mind. Keep separate enemy palettes and test the model gallery, melee, ranged, hit, dodge and defeat poses in both target builds before considering an asset complete.
- Record author, license, source URL and any modifications alongside each acquired asset. Do not include Nintendo assets.

## Catalog

`data/combat_models.json` contains `version: 1` and four dictionaries. Selection tries `characters[unit.id]`, then `promotions[unit.promotion]`, then `classes[unit.job]` for allies or `enemy_classes[unit.job]` for enemies. An invalid candidate is recorded in the model library's `issues` list and the next candidate is attempted. If none succeeds, the existing procedural actor is used.

Example entry inside `characters` (the example asset is not shipped):

```json
{
  "lyra": {
    "scene": "res://assets/models/lyra/lyra.tscn",
    "player": "Rig/AnimationPlayer",
    "scale": 1.0,
    "yaw": 0.0,
    "offset": [0, 0, 0],
    "sockets": {
      "projectile": "Rig/Skeleton3D/WeaponHand/Release",
      "impact": "Rig/Skeleton3D/Chest/Impact"
    },
    "poses": {
      "idle": {"clip": "Idle"},
      "advance": {"clip": "Run"},
      "windup": {"clip": "SwordSlash", "from": 0, "to": 0.42},
      "strike": {"clip": "SwordSlash", "from": 0.42, "to": 0.68},
      "hit": {"clip": "Hit"},
      "evade": {"clip": "Dodge"},
      "down": {"clip": "Defeat"}
    }
  }
}
```

`from` defaults to zero and `to` defaults to the clip length, in seconds. Named animation libraries use Godot's `library/clip` name. Optional `throw_windup` / `throw` and `cast_windup` / `cast` mappings fall back to windup and strike. Supply dedicated staff-casting clips for healers; their `projectile` socket should sit at the staff crown. Optional `critical_hit` falls back to the authored `hit` section. Optional `guard`, `recover` and `victory` fall back to idle. A `guard` socket can place blocked projectiles and contact flashes on a shield; without one they use the authored `impact` socket. Supply a `victory` section for the brief finishing hold after a resolved defeat. An optional `victory_flourish` plays for 220 ms before this hold; models without it go straight to the existing finish. All paths are relative to the instantiated model root. Each actor gets its own animation resources, so sharing a clip between an idle loop and an attack segment does not change the other actor's playback.

Run `GODOT_BIN=/path/to/godot python3 scripts/test_local.py models` for adapter and full cinematic checks using an in-memory authored scene fixture. The fixture is never included in the game. Run `scripts/check_combat_models.gd` through Godot after adding assets to validate the actual catalog. Headless checks cannot establish visual quality; a final art review is still required.

References: [Godot 4.5 model formats](https://docs.godotengine.org/en/4.5/tutorials/assets_pipeline/importing_3d_scenes/available_formats.html), [AnimationPlayer sections](https://docs.godotengine.org/en/4.5/classes/class_animationplayer.html), [BoneAttachment3D](https://docs.godotengine.org/en/4.5/classes/class_boneattachment3d.html).

Optional `trail_inner` and `trail_tip` sockets enable swept melee ribbons. Both must resolve to distinct animated Node3D positions on the held weapon. Their world positions are sampled during the strike, including the model's scale/yaw/offset. Models without a usable pair keep the painted contact-accent fallback. These presentation sockets do not change weapon reach or combat rules.

## Local CC0 source prototypes

`assets/models/quaternius/` contains female/male peasant outfits, trimmed head/neck meshes, eyes, brows and rigged hair assembled from the locally supplied Standard packs. These packs contain only peasant/ranger outfits, not the entire armor collection shown in the promotional image. The [provenance manifest](../assets/models/quaternius/provenance.json) records archive hashes and modifications; the supplied licenses are retained beside it and in both exported packages.

Regenerate with Python's standard library and the three local ZIPs:

```sh
python3 scripts/import_quaternius.py --outfits /path/to/outfits.zip --base /path/to/base.zip --animations /path/to/animations.zip
```

The assembler verifies the named bone hierarchy, preserves separate mesh inverse binds, trims the base body below the head/neck influences, and converts mannequin animation offsets to the outfit rest pose. It includes eleven in-place clips: idle, sword-ready, sword attack, jog, chest hit, death, roll and four casting clips (enter, exit, held idle and release). Godot removes the `_Loop` suffix from imported clip names. Two broken eye/hair normal filenames in the source archive are resolved only when the adjacent bytes match its explicitly labeled Unity/Godot texture copy.

Unused body vertices, mannequin data and unselected animations are removed; the two binary buffers total about 4.5 MB. Original texture bytes remain intact, with Godot imports capped at 1024 pixels and mipmaps enabled. An isolated software pose study showed coherent head/clothing attachment. Its image was byte-identical before and after buffer compaction; it is not a game screenshot or shader review.

Validation: `python3 -m unittest discover -s tests -p test_quaternius_import.py -v` checks source hashes/licenses, buffer reachability, indices, normalized attributes, rotation remapping and import settings. `GODOT_BIN=/path/to/godot python3 scripts/test_local.py source_models models` checks 110 actual imported poses (about 1.58 million skinned-vertex samples), one shared 65-bone skeleton per model, eye attachment, bounded geometry, clip track types, runtime texture dimensions and the authored adapter. These checks do not establish weapon contact, character identity or rendered-game quality.

## Inspecting the source models

Choose **Close-up** in a company or Debug model viewer to see the face and upper costume in the ready pose. Drag or use the turn buttons to inspect either side. Choosing another pose restores the full action view.

Enable **Debug mode** in Options, open **Debug tools**, then choose **View female duelist rig** or **View male duelist rig**. Both open the ordinary rotating/zooming outfit viewer with the imported skeleton, selected clips and an original Poem iron sword. The source figures are labeled as studies; they do not replace a recruit or write a save. Closing the viewer returns to the same debug tools; leaving debug restores the original campaign.

The two wrapper scenes attach the sword to `hand_r`, plus chest/eye and blade-edge sockets. The palm offset is fixed through animation. The sword clip uses 0–0.36 s for preparation, 0.36–0.433 s for the forward crossing, and 0.433 s onward for recovery. The measured crossing is approximately 1.6 m forward and 1.3 m high; this is the unmodified source clip. The optional arm fit described below adjusts that crossing to the actual opponent.

The viewer now samples animated bone-space bounds, rather than imported rest-pose mesh boxes. Each mesh's weighted vertices are enclosed by its influencing bones' bind-space boxes; only those box corners are transformed during playback. Actual skinned-vertex checks verify containment. Direct animation seeks also synchronize bone attachments before weapon/contact sampling. Source-study tests cover 720 pose/rotation/viewport layouts, wrist attachment, fixed palm offsets, clip sections, replay and debug isolation; ordinary outfit framing and adapter regressions remain covered. Assembled visual review remains outstanding.

Both imported scene instances declare `[editable path="Rig"]` in their wrappers. Direct project loading retained nested additions without it, but the release PCK dropped their weapon/chest/face attachments. The declaration fixes both exported rigs; packaged-resource smoke exercises the real debug preview and its blade sockets.

## Optional authored arm contact

A model entry may define `contact` with `skeleton` (a relative node path) and `bones` (wrist, elbow, upper arm, in that order). All three must form a direct parent chain. Its `trail_inner` and `trail_tip` sockets must belong to a BoneAttachment3D on that wrist. Invalid bindings reject that candidate and preserve the library's existing fallback behavior.

The presentation modifier runs after the animation, following Godot's [SkeletonModifier3D contract](https://docs.godotengine.org/en/4.5/classes/class_skeletonmodifier3d.html). It chooses a contact point on the blade's solid outer section, solves the two arm lengths with the authored elbow side, then refines rotations within bounded joint offsets. It does not translate or scale bones, move the grip, alter weapon range, change hit rolls or apply damage. Strike blends into the correction; recovery blends back to the authored motion. Direct socket samples restore the original animation input to avoid accumulating corrections.

The debug viewer's **Target** selector compares the original strike with standing/mounted target heights. The marker follows model rotation; selecting a target replays the attack. Disabling it restores the source motion. Twenty fitted targets across both rigs and directions pass within 6 mm of the actual blade segment. Eight full cinematic checks cover mounted hits and shield blocks, including counterattacks/criticals, within the same measured tolerance. Grip transforms, arm lengths/scales, repeated samples, invalid bindings, campaign state and RNG remain checked. An isolated skinned pose study was inspected; actual rendered gameplay, browser performance and complete roster styling still need review.

## Equipped swords and motion compatibility

The debug studies offer iron, dueling and tempered swords. Selection rebuilds the actor with the existing game's exact blade, guard, material colors and trail endpoints, retaining the inspection angle. It does not equip or unlock an item in the campaign. Both source rigs keep fitted contact with all three swords.

An optional model entry `equipment` identifies a node implementing `configure_equipment(kind, item) -> String`; it returns an empty string on success. Equipment is built before animation/effect sockets are resolved. Optional `supported_items` is a nonempty list of item IDs. An item outside that list skips the candidate and preserves normal fallback, without treating an intentional exclusion as a broken model. The sword rigs support the estoc with a separate point-first pose adapter; unknown equipment still falls back.

Six actual rig/item combinations verify original mesh vertices, colors, trails and fitted contact. Runtime viewer switching, active-target replacement, compact controls and unchanged campaign/RNG are covered; exported-package smoke uses a tempered sword and a mounted target. Invalid equipment specifications leave no partial actor. The catalog checker now supplies a declared supported item and cannot silently pass a filtered-out entry without instantiating it.

## Original character styling

**Character styling** in either debug study switches between the supplied source figure and Nell (female rig) or Silas (male rig). Their original sculpted head, painted face, hair and skin/cloth palette follow the imported skeleton. Brown leather retains the supplied texture; cloth tint preserves its shading and normals. All replacements/materials belong to the actor instance. Changing swords keeps styling and facing; turning styling off restores the source figure. Neither choice changes the campaign.

Optional model-spec `appearance` names a node implementing `configure_identity(id) -> String`, with an empty string meaning success. The adapter forwards pose changes and opponent references to descendant listeners implementing `combat_pose`; the original blink/reaction controller respects hit-stop. Dyed materials participate in the existing defeat fade. The shared original face-index mapping is unchanged for procedural actors.

Validation covers private materials and expressions, original source visibility, equipment switches, contact fitting, all three viewer sizes and head/hair framing through rotated action poses. Standalone exported-package smoke builds both styled figures. An isolated software geometry/material comparison was inspected for silhouettes, head/neck fit and palette masking; it is not an in-game screenshot or a GPU shader review. Actual rendered-game review remains outstanding.

## Ground-distance playback

Optional `stride` entries specify `length` (model-space metres per cycle), a `skeleton` path, two `feet` bone names and two ascending `contacts` phases in [0, 1). Only the `advance` pose uses this clock. Actual signed ground travel advances the clip, including easing, reversal, actor/model scale and facing. Stationary actors hold the pose; relocations exceeding two cycles rebase without a burst of footfalls. Existing imported entries without `stride` retain ordinary timed playback.

The source root-motion jog covers 5 m per loop, but the outfit retarget changes the foot path. Least-squares fits to both toe bones over planted phases .06–.18 and .56–.68 give 5.4124 m/cycle for the female rig and 5.6643 for the male rig. Contacts occur at .05/.55. These values reduce measured horizontal stance slip to about 1.2 cm across that interval; this is timing calibration, not a full foot-lock solver. Ground effects use the lowest toe projected onto the arena floor. The debug viewer explicitly supplies virtual travel at the clip's nominal speed while keeping the figure in place.

Paused `AnimationPlayer.seek` does not advance an active crossfade in Godot 4.5.1. The adapter advances its blend clock by the travelled clip-time equivalent before seeking, preventing the old pose from freezing underneath a moving cursor. This was isolated with two constant-property clips; the source clips contain bone transforms only. See the [AnimationPlayer API](https://docs.godotengine.org/en/4.5/classes/class_animationplayer.html).

`authored_stride` checks 54 eased approaches across rates, scales and headings, stationary/reverse/teleport behavior, real toe drift, invalid configuration cleanup and four actual cinematic approaches with sound-contact/dust signals and unchanged simulation/RNG. Source-study preview and standalone exported-package smoke exercise in-place playback.

## Trying the revised duelists in battles

The attack forecast prepares the two fighters for the 3D close-up while the forecast is open. Changing the matchup discards the prepared fighters. Confirming quickly still works and builds any remaining fighter during the transition. Quick Map skips this preparation.

In **Options → Debug mode → Open debug tools**, enable **Revised duelist models**. Nell and Silas then use the styled skeletal models in normal battles and outfit previews with iron, dueling or tempered swords, before promotion. Estoc thrusts, promotion costumes, other recruits and enemies keep their current models. The toggle starts off each debug session and clears when Debug mode ends. It does not change equipment, stats, RNG, the normal model catalog or either campaign save; experiment reports include the presentation choice separately from the restore code.

`debug_models` exercises the actual toggle, six rig/item bindings, ordinary outfit preview, critical-hit, missed, victory and defeat exchanges and fallback boundaries. It verifies exact live-campaign restoration and an untouched normal disk save. A battle-menu regression found during this check is also fixed: returning from Debug tools, or rebuilding Options after restoring preferences, no longer tries to update a freed tactical panel. Existing debug controls still pass at three viewport sizes.

The combat evade mapping uses the first 0.1667 s of `Hit_Chest` as a standing recoil alongside the existing sideways dodge. The full supplied unarmed `Roll` remains in the source asset but is no longer used for armed evasion: measured held-sword geometry penetrated the floor by over 40 cm midway through the roll. Seventeen samples for each rig/sword combination keep the standing dodge's actual blade and guard above the floor; an isolated idle/recoil geometry study was inspected.

Optional `framing` supplies per-shot camera distance margins from 1 to 2 for `wide`, `windup`, `impact` and `finish`. The director uses the largest requested margin among the two actors, preserves the same focus/lens/axis, and eases to that distance through the normal shot tween. The duelist studies request 1.14 only for windup: the original camera put raised blades inside the top HUD margin at 1024×640 and 1280×720. All 1,080 sampled head/weapon layouts now fit across both directions, infantry/mounted opponents, five pose/shot combinations and three viewport sizes. Ordinary combat framing and impact/finish distances remain unchanged.


## Opponent attention on styled rigs

Revised characters turn their heads toward the opponent during ready, approach, attack and recovery poses. Throw preparation, critical throws, ranged recovery and healing aliases retain the same attention blend; Wardens look toward the ally receiving their cast. `authored_gaze.gd` bounds the target in actor space to about 26 degrees horizontally and 18 degrees vertically, then uses Godot's native `LookAtModifier3D` on the Head bone. This avoids interpreting the supplied rig's tilted rest axes as anatomical yaw/pitch. Influence enters gradually; hit, evade, defeat and finishing clips retain their complete authored head motion. Hidden, rear, invalid or removed targets release tracking, and hit-stop freezes it with the actor.

Study targets now supply both weapon contact and an eye-height gaze socket, 0.55 m above the contact marker. Target: none clears both aim and gaze. Warden studies add standing/mounted ally targets at the actual 4 m healing spacing and preserve Heal or Healing preparation on a recipient change. The ten-viewer/20-target check includes native gaze, three-size face bounds and controls, clearing, teardown and exact campaign/RNG isolation.

The original replacement heads now meet a small cropped section of the supplied skinned neck, retaining its weights, UVs, normals and inverse binds. The crop excludes the source chin so it cannot protrude through the smaller original face. Immutable neck meshes are cached across previews; palette and defeat opacity remain private to each actor. Unstyled source figures remain unchanged.

`authored_gaze` checks both final head attachments and skin poses across 36 headings/target heights/offsets, normalized neck weights, bounded deformation, source preservation, cache reuse, reaction release, hit-stop and invalid-target teardown. The `javelin_gaze`, `rider_javelin_gaze` and `healing_gaze` checks cover 432 special-action cases across twenty-seven base/promoted outfits, both headings and two target heights, including native head/neck agreement and uninterrupted influence. Export smoke also exercises a mounted-height gaze. The inspected four-panel software geometry study is an asset review, not assembled-game or GPU rendering.


## Company cloaks on the revised duelists

Styled Nell/Silas retain their original blue forked company cloaks, including the shared embroidered mark and individual palette. `authored_cloak.gd` fits the original 72-triangle cut to the supplied shoulder width and upper-spine rest transform. The existing bounded cloth motion follows combat poses and freezes during hit-stop. Only these instance-owned materials opt into a world-height floor clamp after cloth displacement, preventing the falling source clip from sending the cloak below the arena. This is a simple floor constraint, not simulated fabric or body collision.

Imported presentation listeners can implement `materials_remapped(copies)` to keep live controllers bound when defeat creates private fading materials. The cloak and original face use this hook; surviving actors and source material caches stay untouched. Tests cover 306 actual shoulder-edge samples, identity/material isolation, floor-plane relocation, hit-stop/hidden clocks, fade rebinding, original cloak regressions, wide/finish framing and complete debug battles. The eight-panel isolated software asset study was inspected; GPU floor shading and assembled appearance still require review.


## Fitted equipped grip

Source fall and recoil clips open the sword hand. Equipment may now implement `configure_animations(player) -> String`, called after the adapter creates private animation copies. The duelist equipment derives fifteen right-finger rotations from its sword-ready pose, relaxing them slightly toward rest to leave room for the hilt, and uses that grip throughout those copies. Missing profiles return an error; repeated setup does not accumulate tracks or progressively reopen the fingers. The free hand, wrist, arm, translations/scales, clip timing and shared source assets remain unchanged.

The imported handles have 14 mm (female) / 17 mm (male) radii instead of the larger procedural actors' 27 mm radius. Their lengths, guards, blades and effect sockets remain unchanged. An isolated hand study caught finger intersections with the old thick handle; the fitted grasp was inspected from the palm side. `authored_grip` checks 1,836 clip samples across both rigs, three swords and two headings, actual fingertip-to-hilt proximity, every non-finger bone, source independence, repeat setup and missing-profile errors. Other equipment/source/contact/debug regressions and packaged falling-grip smoke cover integration.


## Casting study

**Debug tools → View male casting rig / View female casting rig** open separate source studies. **Character styling** gives them Tarin or Vela's original face, hair, palette and full company cloak. Ember, Gale and Thunder keep their original printed folios; the source animation casts with the free left hand. The right hand supports the tome in front of the torso using `skeletal_hold.gd`, a two-bone arm solve driven by the current chest pose. Reach clamps during the fall instead of stretching the arm. The separate **Revised casting models** toggle opts Tarin and Vela into debug battles and outfit previews before promotion. It is independent of the duelist comparison and resets when Debug mode ends. Enemies, other recruits, changed classes and unsupported equipment retain the normal model builder.

The common `authored_hand_pose.gd` fits private equipment finger tracks, leaving the casting fingers untouched. Imported actors sample custom skeletal constraints for immediate socket queries as well as native animation updates; direct sampling respects modifier influence and restores the source pose. The new wrapper retains the required editable Rig declaration. Source-study identity, label and default equipment now come from the study catalog.

`authored_caster` checks 918 poses across three folios and two headings, stable repeated sampling, unchanged bone transforms, book floor clearance, native/direct blend agreement and hit-stop. Standing targets resolve within 0.1 mm; the unreachable fall target stays within 4.6 cm while preserving arm lengths. The actual viewer is exercised at three sizes with style/equipment switches and replay. Three complete elemental cinematics verify charge and projectile origins at the free palm with unchanged campaign/RNG. The inspected four-pose software asset study is not assembled-game rendering; the outfit remains a body/casting prototype.

`debug_caster` checks six complete exchanges, all three elements, mounted opponents, criticals, dodges, finish/defeat and four phase-specific skips. Campaign, disk save, RNG, camera and audio-clock ownership survive the comparison unchanged. `caster_framing` samples 648 head/folio/casting-palm layouts across both headings, foot/mounted targets, six poses and three window sizes, including full cape bounds in wide/finish shots. These are input/resource/projection checks, not an assembled rendering review.

Styled imported identities now bind their original loose hair beneath the attached head. The shared bounded motion controller retains braid/long-hair scalp roots, keeps fringe/face geometry fixed, and obeys actor hit-stop and visibility. Defeat fades include loose meshes. The female caster reuses the source clip library without duplicating its buffers, and her support solve clamps the unreachable fall target within 8 mm. Her isolated four-pose asset study was inspected; assembled GPU rendering is still unreviewed.


## Skinned caster robes

Styled Tarin/Vela retain the original folded mage garment and gold hem over the source outfit. `authored_robe.gd` fits the waist and length in skeleton rest space, pins the waistband to the pelvis, then blends each side through its thigh/lower leg. An open front and rear vent let opposite legs move without pulling one continuous back panel. The gold hem joins the final fabric row without an overlapping surface, so it stays visible during deformation. The denser vertical fold mesh stays shared per fitted body; each actor owns its fabric and trim materials. Existing procedural garment defaults are unchanged.

The shared character shader now permits floor contact independently of cape flutter and embroidery. This keeps a falling skinned robe above the actor's current arena floor. The browser renderer applies skinning in its [skeleton pass](https://github.com/godotengine/godot/blob/4.5-stable/drivers/gles3/shaders/skeleton.glsl) before the material's [vertex stage](https://github.com/godotengine/godot/blob/4.5-stable/drivers/gles3/shaders/scene.glsl); the floor constraint therefore operates on the posed garment. This remains a simple floor constraint, not body collision or cloth physics. Assembled GPU appearance is unreviewed.

Material-remap listeners are discovered independently of pose listeners, allowing a nonanimated garment controller to rebind its floor uniforms after defeat clones its materials. `authored_robe` checks 612 actual skinned poses, inverse binds, packed normalized weights, fixed waist, finite deformation, edge stretch, animated bounds, cache reuse, private materials and relocated floor contact after fading. Camera checks include the skinned robe in wide and finishing shots. Isolated idle/cast/fall and eight running-phase studies inform the fit.


## Lyra’s Vanguard model

The Vanguard study reuses the female sword rig and fits Lyra’s original long hair, soft face, ivory shoulder mantle, lapels, gold fastening and full company cloak. The normal revised-model preference includes her from chapter one with supported swords before promotion. Debug tools provides an independent **Revised Lyra model** switch and source study. Enemies, unsupported weapons and promotion outfits retain the normal builder.

`authored_mantle.gd` fits the garment to the upper spine, with separate private fabric/metal batches and floor/fade bindings. A diagnostic asset close-up exposed intersections with the supplied bodice. The final collar flare and lapel depth were checked against actual skinned torso vertices in nine poses; the covered region clears the body. The original source outfit is unchanged beneath it. Pose, viewer, mounted-contact and camera checks include the mantle. The isolated software asset study is not an assembled-game rendering review.


### Revised silhouette outlines

Styled source actors use `authored_outline.gd` and `authored-outline.gdshader`, with a 2.5 mm maximum local shell. Unlike the rigid procedural helper, this pass uses native `NORMAL`, which follows the renderer's skin transform; no source mesh/color/skin buffers are rewritten. Each actor owns its main-material copies and shell passes. All surface slots are handled, including the two male arm materials. Hidden source heads, painted expression cards, printed folio pages, transparent/emissive materials and unknown shaders are excluded.

The outline driver runs after the cloth drivers, copying the exact cloth clock/drive and floor plane. Flattened shells sit 0.5 mm below the fabric plane to avoid coplanar ink. The defeat material remap updates both sides of each pair and the identity's live dye references. Inherited hit-stop and visibility suspend motion. This adds one draw pass per eligible surface; actual browser GPU cost and assembled appearance still need measurement. Isolated software comparisons are asset studies, not GPU screenshots.


Revised cloak/robe/mantle linen uses `fabric_detail=0.25` in the original character shader. The mix is centered on the current atlas quadrant’s measured linear RGB mean `(0.661445, 0.568573, 0.449824)`, preserving mean brightness and color rather than whitening the material. The company embroidery is composed afterward and retains its contrast. Other users keep the shader default `1.0`. Before/after close studies used bilinear sampling to avoid exaggerating weave with nearest-neighbor sampling; actual GPU appearance remains unreviewed. If the linen atlas is replaced, remeasure this neutral point.


### Additional recruit identities

A study may list `campaign_characters` to offer its fitted rig to additional canonical recruits of the same base class and weapon. Each gets a separate specification and live identity/material state; meshes and source animations remain shared. Missing or incompatible recruits are rejected. `study_character` remains the representative in the source viewer. Female Duelist now covers Nell/Yuna; female Arcanist covers Vela/Noor. Together with Lyra, Silas and Tarin, seven recruits use the opt-in revised campaign models. Promotions, enemy units, changed classes and unsupported items still fall back. No campaign save or simulation changes are involved.


The Vanguard group now includes Lyra/Rhea on the female wrapper and Cassian on `study_vanguard_male.tscn`. Male palm offsets, grip width, stride and contact intervals come from the verified male sword study. The identity adapter’s exported `mantle_depth` defaults to 1; Cassian selects 1.2, eliminating the measured 9.76 mm torso protrusion found in the initial falling pose. No source body or animation changes are needed. All nine base Vanguards, Duelists and Arcanists are now covered by the revised preference.


### Warden staff studies

`warden`/`warden_female` are source studies for Ivo/Esme, using the supplied casting clips and original robe/cape identities. `cast_windup`/`cast` are explicit aliases so the study UI exposes healing. `authored_staff.gd` fits the right-palm grip and original field/mend/beacon staff; healing uses its actual crown marker, while the free left hand gestures. The shaft is 14/17 mm in radius to match the fitted female/male fingers. Emissive crowns retain their original glow and have no outline.

`staff_hold.gd` extends the exact arm solver through a `target_pose()` hook. Eight corners bound the original prop in wrist space. If that target would place the staff beneath the actor's floor, the target turns toward horizontal and rises only as needed; a bounded orientation search keeps the target box above the floor. The arm still obeys its existing length limits, and direct samples restore animation inputs. This adjusts the wrist and prop together; it does not squash the staff or detach it. The initial unchanged wrist sent the staff about 35 cm below ground. Dense final fall samples clear it on both bodies; the male arm has at most 10.5 mm of clamped target reach error. Actual GPU rendering and general body collisions remain unreviewed. The revised campaign preference now includes Ivo, Esme and Galen. A separate `revised_warden` debug switch controls their temporary comparison without changing the preference; promotion and unsupported-equipment fallback remain.


Revised trouser materials (dye mode 2) now set `dye_detail=0.35`, interpolating normalized texture shading toward the base dye. This softens the supplied high-contrast folds without modifying the source texture. Skin, tunic/leather and normal-map strength retain their previous treatment; the shader defaults to full detail. Isolated ivory/blue/purple comparisons at strengths 1/.35/.55/.75 informed the choice, with actual GPU appearance still unreviewed.


## Corsair models

The revised campaign option and independent **Revised Corsair models** debug switch cover Mara, Dax and Hale before promotion, using both source bodies, original faces/hair/colors and short company cloaks. Iron axes, hatchets, great axes and war hammers retain their original heads and trail sockets. The source study offers Mara and Dax as body representatives. Its target distance now comes from the same melee-spacing function as actual combat.

`authored_axe.gd` shares the fitted palm/finger setup with swords and narrows the existing grip/shaft to the source hands. `weapon_floor.gd` uses the original animated wrist while clear, then adjusts the arm to keep broad heads above the floor during falls. It shares conservative prop bounds and bounded orientation fitting with `staff_hold.gd` through `prop_floor.gd`. Consistent blade-face alignment avoids the abrupt half-turn found when a prototype chose whichever face was closest. Standing source swings, mesh/animation resources and bone lengths are unchanged.

Dense checks cover 4,240 equipped poses across both bodies and all four items, both sides and elevated floors, native/direct partial influence, fading and less than 1 cm fitted blade contact error against foot/mounted heights. Camera projection covers 6,480 layouts at three sizes. Actual attack/counter/block/critical/dodge/defeat playback and ordinary campaign appearance preserve resolved simulation and saves. The isolated software character study has been inspected; assembled GPU appearance/performance remains unverified.


## Ranger studies

Debug offers `ranger_female` (Sera) and `ranger_male` (Ari), with scout bow, recurve and longbow choices. The ordinary revised-model option covers all twenty-four recruits, including Sera, Ari and Faye; a separate Ranger debug switch permits isolated comparisons. Faye shares the female rig while keeping her own face, hair and palette. The supplied selected library has no bow clip, so four private clips drive an original carry/draw/release/recovery pose while retaining source body breathing. `BowIdle` keeps the complete 2.5-second source loop. No source file or shared animation resource is changed.

`authored_bow.gd` fits the original grip and center limbs, reuses the private right-finger pose and mirrors it into the left hand's rest frame. At full draw, the mean index/middle fingertip reaches the actual nock. `bow_hold.gd` solves both arms together, with a modest upper-torso turn and preserved source head direction. Aim accounts for the palm offset. The string joins the moving nock and original bow tips; release retains the drawing hand's position while the string returns. The imported actor forwards aim, completed-pose and projectile-release notifications to equipment listeners. This keeps the held arrow hidden through recovery in both replay and real combat.

The floor correction preserves the animated wrist rotation, lifts the hand and pulls it inward within the existing arm reach. A small bend reserve avoids the unstable nearly straight elbow. The common arm solver exposes `bend_pole`; animated weapon constraints transport their source elbow plane instead of abruptly choosing a prop-defined plane. Staff and book support retain their existing pole. Dense tests cover 3,894 bow poses per body, including 513 samples per fall, actual string/arrow/limb vertices, unchanged bone inputs, finite partial influence and all three arm-joint rotations. Actual camera, projectile-tip launch, critical/missed counter, defeat, skip and map-return flows are also tested. These are geometry/behavior checks, not assembled GPU or performance review.


## Knight source studies

`knight_female` (Petra) and `knight_male` (Oren) fit the original segmented cuirass, shoulder plates, fauld, thigh plates, elbow guards, vambraces, knee guards, greaves and shield to the supplied skeleton. Original faces, hair, colors and short cloaks remain. The shield has leather mounts and a dedicated guard socket, so blocked exchanges land on its face. These studies support Company/Willow lances, both pikes and throwing spears. The ordinary revised preference now includes Oren, Petra and Rook before promotion; a separate Knight debug switch permits isolated comparisons.

The animation pack has no spear clip. Four private clips retain source breathing while `lance_hold.gd` solves a fitted right arm toward the resolved contact point. The grip moves back along the existing shaft without changing its length; the grip cylinder and shaft radius remain fitted to the source palm/fingers. Standing and mounted targets at 2.1 m, on either side and offset toward shields, have under .004 mm measured tip error. The supplied wrist’s fall orientation would leave the spear upright, so a private fall parameter turns it to the ground beside the body. The original source assets are unchanged.

Rigid armor is not flattened by a cloth shader. A private Death01 root-position track lifts the complete outfit enough to clear the floor while retaining the source rotations. `data/knight_fall_fit.json` stores 43 female/45 male keys. Reproduce the calibration with:

```sh
/path/to/Godot --headless --path . --script scripts/calibrate_knight_floor.gd -- /tmp/knight-fall-fit.json
```

The tool samples 257 actual skinned/rigid outfit poses per body. A six-sample maximum envelope followed by a bounded Gaussian filter stays above the measured correction, with a 2 mm margin. Curve reduction limits interpolation error to .4 mm. Dense regression samples use 513 fall times and seven other motion categories plus the ready loop. The complete relocated outfits clear the floor by at least 11.57 mm (female) / 13.89 mm (male); four-lance checks separately verify grip, shaft/head/lug clearance, smooth wrist/elbow/shoulder motion, exact input restoration and repeatable private clips. Recalibrate and rerun these checks whenever fitted geometry or fall motion changes.

Knight metal uses the steel tile’s measured linear RGB average `(0.229348, 0.231699, 0.239027)` with 15% detail. The configurable `paint_average` defaults to the prior linen mean, leaving other materials unchanged. The taller ready spear uses a 1.22 camera-distance multiplier in wide/preparation views and 1.28 during impact/reactions; both bodies fit 648 checked layouts each across foot/mounted opponents and three sizes. These are projection and behavior checks, not GPU visual approval.

Source-study metadata can set `aim_targets: true` for equipment-driven aiming without the older blade-contact modifier. `clear_aim()` clears those listeners as well as legacy contact. Equipment modifiers rebind their attachment lists after identity setup, ensuring late-added cloaks and plates are included in direct pose samples; native/direct partial-influence comparisons cover all attachments.


Javelins have three additional private windup/throw/recovery clips. The right arm raises outside the shoulder along a curved wrist path; its bend plane rotates through the middle of the raise to avoid a folded-arm singularity. The torso winds up while the head keeps its facing, then unwinds into release. Fingers open during the final part of the throw and remain open throughout the separate recovery. Ready or a new preparation restores the weapon. The same equipped javelin still uses the fitted thrust at melee range.

`ImportedFighter` permits equipment to select its recovery clip and provide the actual held projectile. For the revised javelin, `CombatProjectile` snapshots the held weapon's geometry, private materials, scale and roll, positioning its real leading tip at the flight origin. Its initial aimed elevation matches the flight arc tangent. Misses continue beyond the contact point; the snapshot survives actor cleanup. Existing projectile builders remain available to ordinary fighters and other weapon types. Source viewers expose preparation, throw and throw-recovery actions alongside melee actions.

During 3D combat, a brief glint follows the leading tip and a tapered streak follows the rear of the shaft along the flight arc. Fitted javelins use the held shaft's measured length. The cues fade as the spear reaches the hit or finishes its missed flight. Quick Map uses the tactical projectile.


## Rider source studies

Debug source viewers now include `rider_female` (Una) and `rider_male` (Bram), with all five lance choices. These studies retain the original horse, tack, faces, hair, palette and short cloak, using a fitted source body with a cuirass, shoulder plates and vambraces. The ordinary revised-model preference also includes Bram, Una and Elian before promotion; Elian shares the male rig with his own identity and horse palette. A separate Rider debug switch supports independent comparisons.

`ImportedRider` preserves the imported actor's pose, travel and effect interfaces. `AuthoredMount` reuses the existing 1.8 m distance-driven horse gait, levels the hooves and applies the same measured support height to horse and rider. Actual stirrup nodes locate both feet; the left hand holds a fitted rein socket outside the horse's neck. A single fourteen-bone constraint restores all input rotations after direct samples, matching native partial influence. Mount meshes are built before identity outlines and material capture, so defeat fading covers the complete outfit and horse.

Private pelvis tracks keep the seat at 1.61 m above the nominal floor. Melee preparation follows the lance with a 0.68-radian torso lean, allowing infantry-height contact without stretching the elbow; the head retains its facing. Thrown attacks retain the fitted overhead raise and weapon snapshot. `RiderDown` uses a seated upper-body slump and relaxed sideways lance while keeping the rein hand and feet supported. These are original pose adjustments over the supplied selected source clips; the licensed meshes and shared clips remain unchanged.

Jory’s mare has a long, side-swept mane. Bram’s horse has a short roached crest, Una’s has tied button braids, and Elian’s wears a running braid. The shaded locks follow the fitted neck and share the existing mane material. The individual silhouettes appear in both mounted combat model sets.

Dense checks cover 1,290 seated poses per body, horse-body/neck clearance, full geometry floor clearance, fourteen-bone continuity, exact melee targets and fitted projectile release. Separate gait checks cover 771 support samples per body plus native/direct attachment agreement and actual distance-based contacts. Camera tests include horse, head, armor and lance at both attack distances, both directions, foot/mounted opponents and three sizes. The victory shot uses 1.65 distance padding to keep the hooves above the combat HUD. Isolated software asset studies supplement these checks; they are not GPU gameplay review.


## Enemy source studies

The Debug source viewer offers all eight anonymous enemy classes, using the fitted infantry and mounted bodies. Styling applies the existing enemy faces, uniforms, masks, hoods and imperial emblem. The Vanguard wears light armor, the Knight retains its closed helmet and hidden face, and the Rider uses the existing enemy horse and saddle colors. The 31 equipment choices retain the corresponding fitted grip, contact, casting or throwing behavior. **Revised models** selects these anonymous enemies as well as the company. The independent Debug enemy toggle inherits the appearance preference on entry, resets on exit and appears in experiment reports.

The wrapper selects `AuthoredIdentity.enemy_job`; ordinary recruit wrappers leave it empty. Enemy styling reads the existing enemy appearance profile without modifying it or aliasing a recruit. The cloak adapter selects the existing imperial texture on private materials. The viewer clones its presentation record, marks it as an enemy and preserves that faction when rebuilding the study. Company model selectors reject enemy study entries. No enemy rules, stats, inventory or campaign save changes accompany the visual study.


## Full-outfit fall support

Styled infantry use `data/authored_fall_fit.json`: 28 private root-height curves cover all 21 recruits and seven anonymous enemy outfits. This extends the Knight correction to source bodies, custom heads, hair and headgear that otherwise crossed the floor midway through a fall. Mounted studies retain their seated `RiderDown` clip. Shared source animations remain unchanged.

`AuthoredIdentity.configure_animations` runs after the equipment adapter on the actor's private animation library. The runtime replaces only the `Death01` root-position track; it performs no geometry scans. Unstyled Knight studies retain their earlier body-specific fallback fit. Reproduce the full outfit calibration with:

```sh
/path/to/Godot --headless --path . --script scripts/calibrate_authored_falls.gd -- /tmp/authored-fall-fit.json
```

The offline tool samples 257 complete poses per outfit, excludes separately shader-clamped cloth, builds a conservative smoothed height envelope and reduces it within .4 mm. The seven dense floor suites check 14,364 poses, private/source clip ownership and native/direct attachment agreement. Weapon suites separately retain their continuity, grip and ground-clearance checks. Broad axe heads use a clearance plane raised by the outfit's root support: this preserves their established smooth wrist correction instead of abruptly releasing it as hair or armor raises the body. It does not change standing swings or source bone lengths.

The eight enemy outfits were inspected as isolated software geometry/material studies. These are not assembled gameplay captures, and do not establish GPU appearance, frame rate or audio quality.


`revised_enemy_models.gd` selects only matching enemy class/weapon pairs with supported equipment. Unknown or mismatched bosses, promotions, other teams and unknown equipment fall back to the original builder. All twelve known chapter commanders retain their original palette and identity on the fitted enemy bodies. The current campaign has seven enemy combat classes; Warden recovery is supported by the model selector and source study, but enemy healers are not added to chapter formations by this visual change. All 77 ordinary campaign enemy loadouts now select revised bodies, including the three Vanguard estoc users.

The preference and debug switch change presentation only. Character classes, enemy loadouts, difficulty, campaign records and RNG are unchanged. The global authored-model catalog remains empty, and the current models remain the initial preference.


## Estoc thrust and fall recovery

The six sword source studies (two Duelists, two Vanguards, and both enemy sword families) support the estoc. `estoc_hold.gd` builds private ready/preparation/thrust/recovery clips from the fitted idle animation. The wrist target uses the actual equipped tip and a small upper-spine lean, retaining the original grip, weapon dimensions, bone lengths and head facing. The adapter owns contact correction, so the slash-specific modifier is omitted. Critical attacks use the same fitted thrust with the existing critical preparation and cut-in.

The estoc trail is a narrow 0.032 m ribbon centered on its tip rather than the full blade edge. Combat hit effects use the captured contact point, avoiding a displacement when the defender begins its recoil pose. The source viewer retains standing/mounted target selection and repeatable action controls. These changes affect presentation only.

Private clips without authored root translation receive a rest-position key after fall support is fitted. This clears the fall's vertical offset when the source viewer or playback returns to a standing pose; existing authored root tracks and shared source resources are preserved. The same reset applies to unstyled Knight studies.

Focused verification covers both bodies/facings and five target heights, dense preparation/thrust/recovery continuity, fixed grip/bone lengths, floor clearance, native/direct attachment agreement, eight ordinary player/enemy thrust exchanges, source viewers and skips. Four camera suites cover 4,320 estoc layouts. Fall recovery checks cover 34 outfits and 344 down-to-living pose transitions. Isolated software geometry studies supplement these checks; assembled rendering remains a separate review.


## Revised commanders

The revised enemy selector recognizes commanders only through the existing team, boss flag, name and class match. Their appearance merges into a private class palette before constructing the fitted head, hair, armor, cloak and mounted saddle cloth. Ordinary soldiers keep the unmodified class palette. Unknown or mismatched commanders and promoted records continue through the original builder. The normal revised appearance preference and existing independent enemy debug switch control this selection.

Optional `configure_unit_identity(unit)` and `configure_unit_mount(unit)` hooks allow adapters to inspect the read-only presentation record; adapters exposing only the original ID-based methods remain compatible. Commander metadata is attached before the actor enters the scene tree, so previews and combat observers see the same identity.

Debug tools includes a twelve-name **View commander rig** selector. It constructs a separate chapter fixture, uses that commander's actual equipment, and returns to Debug tools without changing campaign data, the enemy toggle or RNG state. It shares the source viewer's rotation, zoom, target and replay controls.

In **Debug tools → Character studies**, open an enemy class rig and turn on **Fitted outfit** to inspect the portrait-fitted combat model. Use **Close-up** for hair and costume, or choose an action to see the whole figure in motion. Changing the outfit or weapon keeps the current facing, zoom and supported action. **Character styling** also lets you return to the source rig. The battle model settings and campaign save are independent of the study.

Checks cover all twelve palettes, painted faces, armor, crests/jewels and mounted colors; 1,548 full-outfit fall samples and fall recovery; three preview sizes; twelve ordinary critical/counter exchanges using the individual calls and portraits; six fitted melee contacts and six ranged impacts. Isolated untextured software geometry was inspected separately from the outstanding assembled GPU review.


## Revised promotion outfits

The revised preference and independent class debug comparisons cover Standard Bearer and Dawnblade on Lyra, Cassian and Rhea, Sword Dancer and Oathkeeper on Nell, Silas and Yuna, Sharpshooter and Pathfinder on Sera, Ari and Faye, Stormbreaker and Trailguard on Mara, Dax and Hale, Bastion and Sentinel on Oren, Petra and Rook, Star Sage and Spellwarden on Tarin, Vela and Noor, Luminary and Wayfarer on Ivo, Esme and Galen, and Outrider and Iron Lancer on Bram, Una and Elian. The ordinary **Advanced training → Preview outfit** action shows the selected costume without committing training. All sixteen campaign paths are fitted. Explicit `supported_promotions` entries gate them; unknown paths still fall back.

`authored_promotion.gd` fits the existing costume designs to the source skeleton. Chest and arm pieces use separate bone anchors; subdivided tabards and split sashes have private pelvis/thigh/calf skins. Personal palettes, faces, hair, company cloaks, equipment and original bone lengths remain. The promoted mantle replaces the base Vanguard mantle. Pathfinder belt pouches follow the pelvis and retain rigid materials; only cloth meshes and their trim receive cloth floor correction. Sharpshooter bracers follow the solved bow-arm joints. Cloth and its trim share floor correction and private outline/fade materials. This is a fitted skin, not a cloth simulation.

The slash contact adapter accepts an optional ancestor torso bone with a 0.2-radian limit. It first attempts the ordinary arm correction, then uses the chest only for residual reach to elevated mounted targets. Manual queries restore every corrected input rotation; native playback uses the same solve. Estoc thrusts retain their separate fitted controller.

Acceptance includes all forty-eight costumes and their fall/standing/travel poses, normal training previews, four sword choices, actual mounted/guard/critical exchanges, and camera bounds at three viewport sizes. Software geometry projections are a limited fit check; assembled GPU appearance, cloth/body intersections in every pose, frame rate and browser review remain outstanding.

Stormbreaker and Trailguard reuse the original shoulder plates, bracers, crossbelt and tabard patterns. Three male outfits need their own private fall-support curves; the remaining three keep the existing recruit curve. The offline `calibrate_promotion_falls.gd` tool accepts `OUTPUT.json CLASS` after `--`. It samples rigid/body geometry without shader-corrected cloth, writes candidate curves, and requires dense validation before merging them into `authored_fall_fit.json`. It does no runtime mesh scanning. The final six outfits pass 3,078 dense falls, 816 living poses and another 3,096 equipment-specific falls.

Axe contact opts into `follow_edge`, choosing the nearest point along the fixed cutting edge as the arm turns. It retains the 0.2-radian torso bound and fixed bone lengths. Revised hatchet/hammer users approach 5 cm closer to mounted chests; the original rig keeps its usual spacing, with 3 cm more clearance for the war hammer to avoid crowding its shield contacts. `approach_spacing()` supplies the actor-specific distance to combat and the source viewer. The revised moving-mounted-target fixture covers 528 samples across all four weapons; the sword fixture retains its original correction behavior.

Bastion and Sentinel retain the fitted Knight cuirass, forearm shield and original lance geometry. The promotion driver passes the existing shield mount to the costume builder, so Bastion receives its broader original rim at the same 0.83 fitted scale; Sentinel keeps the base rim. These six outfits use the existing private recruit fall curves. Dense checks cover 3,078 falls and 816 living poses, plus 3,870 falls across all five lance items. Promotion camera coverage includes melee and javelin actions for all three identities (7,776 layouts). These are geometry/projection checks, not GPU screenshots.

Star Sage and Spellwarden retain original folios, printed pages, robes and casting hands. `authored_stole.gd` fits each original upper/front/hem pattern with a private six-bone skin spanning chest, pelvis, thighs and calves. Upper and lower pieces share a waist boundary; 16,524 sampled seam pairs remain joined through nine living/falling actions. The same private outline, floor correction and defeat fade apply to the stole and hem. Spellwarden shoulder plates and bracers retain the separate arm anchors. Six outfits pass 3,078 rigid/body fall samples and 816 living-pose samples without new support curves; casting camera checks cover 3,888 layouts. Software fit studies remain separate from assembled-game visual review.

Luminary and Wayfarer retain each Warden’s original staff, crown socket, face, hair, robe and palette. Luminary reuses the joined stole skin at its longer 0.75 m pattern length; Wayfarer combines split leg-following sashes with a rigid pelvis-mounted pouch. All six fits pass 3,078 dense falls, 816 living poses and 2,322 staff-specific falls. The longer stoles pass 8,262 seam samples, and all three identities pass 3,888 camera layouts. Field healing is exercised through ordinary map input with both promotions, all three staves, mounted recipients, quick-map preference, skips and level growth.


Outrider and Iron Lancer fit all three mounted recruits. Their original horses, tack, rein hand, stirrup support and lance geometry remain. The existing cloth skins follow the seated hips and legs, while armor follows the solved arm bones. Checks include 7,740 seated poses with promoted cloth/plate clearance against the horse torso and neck, 4,626 gait samples, private defeat materials and 7,776 camera layouts. Whole-outfit floor checks include planted hooves at ground level; they do not apply the infantry body-clearance margin to those hooves. This completes fitting for 48 recruit/path combinations across all sixteen campaign promotions.

## Reusing loaded model scenes

Each model builder retains a successfully loaded `PackedScene` for subsequent encounters and previews. It still instantiates fresh actors, clones their animation libraries and creates private identity, cloth and defeat materials. Supported-item validation and fallback run on every build. The cache dies with the builder; source resources remain resident for that lifetime. No live actor is pooled or carried between battles.

A headless measurement through the running application compared seven builds each of Lyra, Tarin, Ivo and Bram, both unpromoted and with one promotion. Excluding the first sample, median actor construction fell from 135.69–186.13 ms to 8.29–19.39 ms. First-use loading still costs time. These CPU timings are local measurements, not browser FPS or rendered-transition approval.

Battle setup now prefetches source scenes for the units in that chapter before animated announcements. It follows the same selected builders, identity/promotion checks and supported-item filters as actual construction, including independent Debug overrides. Restored battles and returning from Options use the same path. Original models and map-only combat skip it. Each encounter creates its own actors, animation libraries and identity materials.

Three fresh headless processes compared cold construction, first-chapter prefetch and whole-catalog prefetch. Cold Lyra/Oren construction took 185/147 ms; chapter prefetch reduced those construction steps to 17/18 ms, moving about 315 ms of loading into setup. This reserves about 91 MiB of tracked engine memory earlier. Whole-catalog loading offered no meaningful extra benefit, so unused families remain unloaded. Loading is synchronous and does not require threads or change the web export's server requirements. Godot documents that ordinary [resource loading blocks its calling thread](https://docs.godotengine.org/en/4.5/tutorials/io/background_loading.html); this change moves that cost rather than removing it. Browser/GPU performance remains unmeasured.

## Revised sword finishing gesture

Supported revised sword users now make a brief blade lift before settling into the existing victory hold. A private `SwordFinishFlourish` clip drives a bounded, two-bone arm solve for 220 ms; the wrist rises about 10 cm and the blade tips upward. It applies only during a resolved finishing flourish, then disables itself for the quiet hold, attacks, reactions and travel. Source clips, bone lengths, grip and final victory pose remain unchanged.

Equipment adapters may supply an `additional_poses()` dictionary for their generated private clips. Explicit catalog mappings take precedence, and the combined mappings pass the ordinary clip/interval validation. This finishing gesture is specific to revised swords.

Coverage includes 4,752 sampled poses across six sword recruits, their twelve promoted outfits, four blades and both headings (minimum weapon height 0.818 m above the actor floor; peak wrist lift 0.0982 m). The 7,776 camera layouts include all eighteen outfits and three viewport sizes. Ten actual exchanges cover six promoted victories, an enemy counter-kill, survival without a finish, and skipping the flourish or held pose. Four affected grip/estoc/adapter/original-finish suites pass. An eight-pose untextured software geometry study was inspected; assembled GPU appearance and timing remain outstanding.

## Critical sword anticipation

The sword adapter creates a private `SwordCriticalAttack` clip from its fitted attack. A 0.26-radian torso turn builds through preparation, then unwinds to the exact original contact pose. Only the animated upper-spine rotation track differs; the source lower-body motion, grip and weapon dimensions remain intact. The actual strike selects this clip only after critical preparation; idle, ordinary windup, guard, reaction and victory clear that selection. Explicit catalog pose mappings keep precedence. All 4,896 pose/contact samples across eighteen base/promoted outfits and four blades preserve lower-body support and weapon clearance, with contact gap below 1 mm. All 15,552 camera layouts, twelve actual normal/critical/victory/counter/survival/skip exchanges and three other affected regressions pass. The eight-pose isolated geometry comparison was inspected; in-game rendering remains unreviewed. Packed-resource verification passes, including the critical clips and precise contact for all twelve promoted sword outfits.

## Inspecting generated actions

The outfit viewer now offers a complete **Critical attack** replay for supported sword, axe, lance, bow and magic actors. It plays critical preparation and the real strike in sequence. In Debug studies, switching the target between standing and mounted preserves that selected action. **Finishing flourish** appears whenever the instantiated actor supplies it, including source and styled sword studies; unsupported imported actors no longer offer a placeholder flourish.

The imported preview camera activates each pose’s equipment and expression listeners before measuring its envelope. Critical strike aliases receive their real preparation state. Replay, replacement and closing still cancel queued actions, and inspection does not modify campaign state or RNG. Sixteen source/styled study combinations, 32 actual standing/mounted contacts, current-model critical replay, three-size controls and replacement/close flows pass. The existing 72-outfit and 720-source-layout suites plus caster/Warden regressions pass. Both local exports and archive integrity pass. The external packed-resource check opens a styled source study and replays its generated critical attack through the actual selector, alongside all forty-eight revised outfit checks.


## Corsair critical anticipation

The axe adapter now creates a private `AxeCriticalAttack` variant using the shared source-attack anticipation builder. It adds a 0.34-radian torso turn and 0.10-radian backward lean, compared with the sword’s 0.26-radian turn. Only the upper-spine rotation changes, and it returns exactly to ordinary contact. Lower-body animation, source bones, grips, weapon heads and normal swings retain their existing behavior. Critical preparation selects the private strike; subsequent ordinary preparation clears it. Source and styled Corsair studies expose the complete critical replay.

All 2,448 samples across nine base/promoted outfits and four weapons pass, with minimum weapon clearance 0.7600 m and elevated target gap below 1 mm. All 7,776 camera layouts and twelve actual exchanges (21 swings, including critical-to-ordinary transitions, an enemy counter and preparation/strike skips) pass. The isolated eight-pose geometry comparison was inspected. Eight Corsair source/styled studies and their 16 real targets pass, alongside five affected axe/sword/viewer regressions and all 4,896 sword anticipation samples. Both local exports and archive integrity pass. Packed-resource checks include critical contacts for all six promoted Corsairs and all forty-eight revised outfits. Assembled GPU review remains outstanding.


## Lance critical preparation

Revised Knights and Riders keep their ordinary spear carry and thrust. During critical melee preparation, the arm solve draws the tip 12 cm farther back and turns the upper torso by 0.18 radians. Both offsets unwind through the thrust, reaching the exact ordinary contact point. The existing fitted arm, seated legs, rein hand and head orientation remain active; no bone positions/scales or shared source clips change. Recovery, ordinary windup, reactions and throws clear the critical state. Complete critical replays are available in both source and styled studies.

All 19,008 sampled poses across eighteen base/promoted outfits, four weapons, two headings and two target heights pass. Minimum weapon floor clearance is 1.076 m; maximum target error is below 1 mm. Ninety additional seated-body samples preserve body/armor/costume clearance from the horse torso and neck. All 11,664 camera layouts and 24 actual exchanges pass, including 42 critical/ordinary thrusts, enemy counters, preparation/strike skips and exact campaign/RNG/map restoration. Sixteen source/styled previews and 32 actual target selections pass. The eight-pose isolated geometry study was inspected. Both ordinary lance and both javelin regressions pass. The shared axe-exchange and sword-viewer regressions pass. Both local exports and archive integrity pass. The external packed-resource check verifies critical contact and state reset for all twelve promoted lance outfits, alongside all forty-eight revised outfit checks. Assembled GPU review remains outstanding.


## Ranger critical draw and continuous aiming

Revised critical shots draw the string 36 cm, compared with the ordinary 30 cm, and add 0.12 radians to the upper-body turn. The drawing fingertips follow the deeper nock; release holds the hand back while the string returns and the fitted arrow departs. The critical state survives recovery until the next ordinary action, so the hand does not jump forward at recovery entry. Source/styled Ranger studies offer a complete **Critical shot** replay and standing/mounted targets four meters away. Clearing the target restores neutral aim.

Dense testing first reproduced a 0.564-radian drawing-wrist jump at the start of both ordinary and critical draws. The drawing elbow now blends from its source plane instead of switching immediately to the drawing pole. A second discontinuity came from applying full elevated-target aim only above 1% lift; aiming now blends through the lift. Full-draw nock contact and arrow alignment retain their exact endpoints.

All 41,796 critical and 41,796 ordinary draw/release/recovery samples pass across nine base/promoted outfits, three bows, both headings and two target heights. Maximum sampled joint step is 0.0631 radians, with connected fingertips and minimum weapon floor clearance 0.486 m. Both existing 3,894-pose bow fitting suites, 5,832 camera layouts, eight source/styled previews and 24 actual arrow flights pass. Actual exchanges include normal misses after critical hits, enemy counters, preparation/projectile skips and exact campaign/RNG/map restoration. The isolated eight-pose study was inspected. The existing 720-layout source-study and Ranger interaction/exchange suites pass. Both local exports and archive integrity pass. The packed-resource check covers critical draws/releases and ordinary resets for all six promoted Rangers, the actual critical target selector, and all forty-eight revised outfits. Assembled GPU review remains outstanding.


## Arcanist critical gathering

The folio adapter supplies private `CriticalSpellEnter` and `CriticalSpellRelease` clips. Only the free upper-arm rotation changes: a 0.36-radian lift builds through gathering, then unwinds to the exact ordinary release pose at 0.2 seconds. The baker samples each source parent orientation before inserting the local rotation, preserving the rest of the source clip and the supporting book hand. It stops sampled playback before adding library entries. Critical preparation selects the release variant; ordinary actions and recovery clear it. The viewer offers **Critical cast** in source, styled and ordinary supported previews.

All 7,020 samples across nine base/promoted outfits, three folios and both headings preserve source bone positions/scales and book support. Minimum palm lift is 0.0754 m, minimum book height 0.9657 m, maximum sampled upper-arm step 0.0393 radians, and the release point matches the ordinary source endpoint. All 5,832 camera layouts and eight source/styled previews pass. Actual exchanges cover 24 critical/ordinary spell flights and 26 gathering effects following the live palm, enemy counters, preparation/projectile skips and exact campaign/RNG/map restoration. Both existing 918-pose caster suites and the shared Ranger preview pass. The isolated eight-pose comparison was inspected. Both local exports and archive integrity pass. Packed-resource checks cover critical gathering/releases and recovery for all six promoted Arcanists, the actual critical-cast selector, and all forty-eight revised outfits. Assembled GPU review remains outstanding.

Repeated construction through the running headless app measured median 9.89 ms for Tarin and 13.38 ms for Star Sage over six warm builds after the first sample. Tarin’s first build took 146.61 ms. These are CPU construction timings, not browser frame-rate measurements.

## Critical javelin preparation

Revised Knights and Riders keep a separate critical throwing flag. Their existing overhead raise adds a 0.20-radian torso turn; an extra 8 cm draw enters only after the initial shoulder sweep to retain wrist continuity. Both offsets vanish at release, preserving the normal fitted weapon transform, snapshot projectile, grip opening and empty-hand recovery. Ordinary actions clear the flag. Source and styled studies expose Critical throw preparation and a complete Critical throw replay; standing/mounted targets retain ranged spacing and selected action. Dense outfit, horse-clearance, camera and actual-flight checks cover all six recruits and their twelve promoted outfits. The software geometry study is an isolated untextured projection, not assembled GPU review.

## Optional iris palettes

The revised identity adapter passes an optional `appearance.iris_color` hexadecimal color to its private face-expression material. Measured cool iris source cells 0 and 6 support the original hue mask; brown cell 1 uses a narrower lower-iris mask that excludes its similarly colored upper lid. Missing/invalid values and other source cells retain the original painting. Lyra, Tarin, Sera, Una, Vela, Silas and Elian use these bindings; promotions inherit the same identity field. Unconfigured shared-atlas neighbors remain unchanged. The default procedural builder does not request the override. This adds no image resource or save field. The color-space and mask rationale is in [art direction](art-direction.md#portrait-matched-iris-palettes); assembled GPU review remains outstanding.

## Revised lance finishing gesture

`authored_lance.gd` supplies a private `LanceFinish` clip through `additional_poses()`. Its bounded `finish` channel changes only the fitted carry target in `lance_hold.gd`; attacks, reactions and travel reset the channel. The mounted subclass inherits the hand target while retaining its separate rein and leg constraints. The source/styled action viewers expose this clip automatically.

All six lance recruits and their twelve promoted outfits share the gesture. Actual exchanges cover melee, critical throws, enemy counters, survival without a finish and cancellation in four phases. Dense fitting covers three spear shapes, both headings and all eighteen outfits, with 7,020 samples and a maximum sampled joint step of 0.0368 radians. Six framing suites include 1,944 finishing layouts across three sizes. Packed checks cover every promoted knight/rider. These checks and the isolated geometry study do not establish GPU rendering quality.

## Revised spell finishing gesture

`spell_finish.gd` creates a private `SpellFinish` copy of Idle, modifying only `upperarm_l` and `hand_l` rotation tracks. `authored_folio.gd` exposes the first 240 ms through `additional_poses()`. The complete source duration remains intact so unchanged tracks keep their interpolation; playback uses the ordinary short finishing interval. Unsupported rigs return a model validation error before any sampled pose changes.

All three Arcanists and six promoted outfits support the gesture. The dense suite covers 3,510 samples over three folios and both headings, with exact book-support preservation, fixed bone positions/scales, a minimum 0.09996 m palm movement and maximum sampled arm/wrist step of 0.01247 radians. Three camera suites cover 5,832 layouts, including 972 finishing layouts. Actual exchanges and previews cover promoted/counter victories, survival, four skip phases, replay and unchanged campaign/RNG/map state. GPU appearance remains unreviewed.


## Death-door recovery

Full healing cutaways retain a recipient’s wounded pose until staff light arrives. [Meret’s and Linnet’s recovery clips](../scripts/fighter_recovery.gd) start at the fitted floor pose. They tuck one heel at a time, brace on the ground with the free hand, then return to their ready stance. Meret presses her palm against her knee for a beat. Linnet turns and brings an open hand toward their chest. Both keep their staff in their right hand. The camera cuts to the patient when the seal opens and rises with them. This applies to their Warden, Luminary and Wayfarer outfits.

Sera gets her first boot under her as she braces with her left hand. She draws the other boot back and pushes up to the ready stance with the bow still in her right hand. Her Ranger, Sharpshooter and Pathfinder outfits share the motion and retain their fitted floor and idle poses.

Sable sets her right foot, gathers her left underneath her, and raises her shield as she stands. The shield follows her forearm and the lance stays in her right hand. Knight, Bastion, and Sentinel use the same recovery timing. The camera keeps Sable in view from the moment the staff seal opens until she reaches her ready stance.

Tem tucks his right boot, brings his free hand across his vest, and rises with the bow he held on the ground. Ranger, Sharpshooter, and Pathfinder share a measured fall curve for his fitted hip quiver. Tem and Sera both blend their bows into the ready grip over the rise and keep the bow empty until they stand.

Arden braces with his free palm, sets his left boot, and brings his sword back to guard as he rises. Vanguard, Standard Bearer, and Dawnblade use this recovery. The estoc follows his wrist from the floor into its fitted ready grip.

Mounted Jory gathers his mare’s reins as he lifts his shoulders and returns the lance to its seated carry. All four hooves stay planted through the brace. Rider, Outrider, and Iron Lancer use the same motion. The mounted staff shot keeps Jory’s face and the mare’s feet in view from the seal to the ready pose.

Dismounted Jory draws his right boot underneath him, steadies himself with his free hand and brings the lance up from its wounded grip. The right boot stays planted as the left follows. His standing recovery works for the same three outfits.

Other [imported actors](../scripts/imported_fighter.gd) play their private fitted `down` interval backward, then return to forward idle. The [current actor](../scripts/fighter_actor.gd) blends to ready while retaining mounted pelvis support. A separate recovery socket lets [staff light](../scripts/combat_heal.gd) follow the moving torso.

The [pose checks](../tests/test_revival_poses.gd) cover the six Charter Warden outfits with 126 authored samples, 78 ordinary revised outfits with 1,014 reverse samples, and all 24 current figures. The [healing checks](../tests/test_revival_feedback.gd) exercise both Wardens in Scribe’s Close as well as ordinary, carried, mounted, and surrounded healing. Skip returns to the committed battle state.

The model viewer’s **Revival** action replays ready → fall → wounded hold → rise → ready for both model sets and source/styled studies. The [preview controller](../scripts/preview_action.gd) owns the hold timer, so changing actions or closing the view cancels every queued step. The [viewer checks](../tests/test_revival_preview.gd) cover six actual viewers, three sizes, replacement during the hold and exact campaign/save isolation.

Rescuable falls retain the down pose through the 3D finish, without creating the terminal material fade. The wider finishing shot retains the wounded recipient and uses mounted framing when either combatant rides. The caption reads NEEDS RESCUE; permanent deaths keep their normal departure and last words. The `downed_cinematic` suite checks eight actual actions at three viewport sizes, contact ordering, committed saves, Skip and suspended-stage cleanup. These are state and projection checks, not rendered approval.
