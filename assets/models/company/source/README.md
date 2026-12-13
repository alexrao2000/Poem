# Company combat art

The Blender generator builds an outfit and skinned head for 32 company members, eight class enemies, the 25 chronicle commanders and The Binder. Lyra uses her separately sculpted costume before promotion. She uses the company fitting for Standard Bearer and Dawnblade. The game attaches the meshes to its existing combat skeleton and keeps class equipment, promotion details and mounts on their established sockets. Voss wears his brass-edged faceplate and layered mantle. Renn has a crested helm and toll-house tabard. Cale wears a padded hunting hood, folded red face wrap and leather shoulder guards. Ash wears a chapel stole and a garnet circlet. Orr rides a dark bay and wears an open crested helm. Vale wears gold cords and a dark engraved mask. Kest has an ivory plume and dark plate. Mal wears copper-riveted steel and carries tools at his belt. Sen has a midnight-blue hood and star embroidery. Flint wears layered furnace plates, the Regent’s Guard has silver livery, and Vael casts from a fitted male rig with embroidered robes and a violet circlet. The thirteen Charter commanders have individual costumes, including Strake and Hedd’s open helmets, Vey’s scarf and cuirass, Noll’s compass, Olt’s spectacles and ledger cases, and Linn’s fur shoulder wrap and horse palette.

## Regenerate

From the project root, use Python with Pillow and NumPy and Blender 4.5. Pass an absolute working directory to Blender. Add character IDs after that path to rebuild a subset.

```sh
python3 assets/models/company/source/portrait_maps.py build/review/company-art
/Applications/Blender.app/Contents/MacOS/Blender -b -t 6 --factory-startup \
  --disable-autoexec --python-exit-code 1 \
  --python assets/models/company/source/build_company.py -- "$PWD/build/review/company-art"
godot --headless --editor --path . --import
GODOT_BIN=godot python3 scripts/test_local.py company_art
```

For a browser-based sprite bake, export the standalone studio with `GODOT_BIN=godot python3 assets/models/company/source/export_sprite_studio.py build/commander-studio`. Serve that directory and open its index with `?officers=compositor` or a comma-separated list of other IDs. The studio exposes the completed PNG sheets and frame data in `window.poemSpriteOutput`. Use `index_commander_sprites.py` to import the sheets and their JSON frame data into the game.

The face baker uses the existing game portraits and the checked-in landmark measurements. For revised portrait crops, run the baker with `--crops-only`, then measure again with the macOS Vision tool.

```sh
swift assets/models/company/source/landmarks.swift build/review/company-art/portraits \
  assets/models/company/source/landmarks.json
```

Godot extracts each embedded face texture on import. Keep the generated GLBs, face PNGs and Godot import settings together.

Bram’s unpromoted Rider selects the `BramRidingClothes` mesh in his GLB. Its wool mantle and leather harness use the same hand, torso and shoulder joints as his original outfit. The GLB also includes the standard costume for promotions and class transfers.

Sera’s unpromoted Ranger selects `SeraRoadClothes`, with a folded blue neckerchief, green hood, leather shoulder guards, and a feather hung from her brass compass. The hood has an exposed blue lining at the neck, and the scarf folds over the chest so the color stays visible in profile during the bow draw. The old preview clasp is hidden under this fitting. The parted crown and temple curls follow her head. Copper strands catch light through the tied waves, which blend into the upper spine. The original face texture projects farther into the cheeks for three-quarter shots. Her promoted and transferred outfits share the head and use the standard costume. The Ranger’s quiver, bow and draw motions use their existing sockets and joints.

Sera’s bow arm wears a curved leather string guard with two bound straps and stitched edges. Her draw arm has a shorter wrap that leaves the wrist free. Both outfits use the fitted guards, weighted to their respective forearms so they follow the draw and recovery.

Faye’s unpromoted Ranger selects `FayeWoodlandClothes`. Her green mantle, sewn branch motifs, carrying strap and shoulder guards follow the existing Ranger joints. Sharpshooter and Pathfinder use the standard costume. All three share the new braid, feather pin and original face map.

Ari’s unpromoted Ranger selects `AriFalconerClothes` with a hemmed teal mantle, a linen scarf and a leather harness with a brass falcon pin. Sharpshooter and Pathfinder keep their costumes. His curls and sewn hood carry through all three outfits.

Tovin’s unpromoted Ranger selects `TovinSurveyClothes`. The folded field collar and leather harness follow his torso and the shoulder cloth follows his arms. His curled hair and tied slate headband carry through Sharpshooter and Pathfinder. The three outfits use the same sighting draw and fitted arrow release.

Oren’s unpromoted Knight selects `OrenBridgeArmor`. The skinned breastplate and overlapping pauldrons replace their generic armor, and the scarf folds around the collar and breastplate. His shield, cape, lance and lower armor use their established attachments. Both Knight promotions and class transfers select the standard company costume.

Rook’s unpromoted Knight selects `RookAbbeyArmor`. The nicked breastplate, layered blue scarf and pewter clasps move with his torso while the overlapping upper plates move with his shoulders. The shield, lance and lower armor use their existing mounts. Both promotions keep their standard costumes and share the cropped waves, silver temples and short beard.

Petra’s unpromoted Knight selects `PetraAqueductArmor`. Her engraved breastplate and linen collar sit under a leather harness with a spanner pouch. The shield, cape and weapon attach as before. Both promotions keep their standard costumes and share the copper curls and brass goggles.

Ivo’s unpromoted Warden selects `IvoInfirmaryClothes`. The shoulders carry his violet stole, and the leather strap ends at a pelvis-bound medicine pouch with a bottle and lavender. The outfit uses the existing robe hem and staff attachment. Luminary and Wayfarer use the standard company costume. All three revised outfits share his wavy fringe and nape curls, fitted to the existing head joint and face texture.

Galen’s unpromoted Warden selects `GalenGardenClothes`. The embroidered mantle and crossed lapels follow the shoulders and chest, and the herb pouch follows his belt. The robe uses the existing skinned garment with olive wool, an ivory opening and a stitched vine near the hem. The cape and staff retain their attachments. Luminary and Wayfarer use the standard costume with the same tied silver hair and curled beard. Broad, tapered locks and a curved moustache carry the beard silhouette through profile shots.

Mara’s unpromoted Corsair selects `MaraRiverCoat`. The brass-edged coat collar, wrapped scarf and laced linen front follow her torso, and the fitted leather shoulders follow her arms through the axe swing. Stormbreaker and Trailguard use the standard company costume.

Dax’s unpromoted Corsair selects `DaxQuayClothes`, with a folded indigo scarf, brass buckles and doubled hemp line. Both straps follow his torso. Stormbreaker and Trailguard use the standard company costume. All three share his rounder shaved crown and full beard.

Hale’s unpromoted Corsair selects `HaleFurnaceClothes`. The quilted work vest, blue shoulder cloth and slung pick follow the torso. The open linen collar and brass buckles frame the fitted head. Stormbreaker and Trailguard keep their standard clothes and share the short curls, silver temples and ash-gray beard.

Vela’s unpromoted Arcanist selects `VelaLightkeeperClothes`. The embroidered cape collar and lighthouse clasp follow the torso, and the long cape keeps its animation. The braid runs over her right shoulder and weights into the upper spine, with the gold circlet and sea-glass earrings following the head. Star Sage and Spellwarden use the standard costume with the same head.

Noor’s unpromoted Arcanist selects `NoorObservatoryRobes`. The star-stitched mantle, pleated ivory inset and astrolabe pendant follow her torso. Her hair drapes over both shoulders and blends into the upper spine. The gold temple chain and blue earrings follow the head in all three outfits. The base cape, robe and folio retain their attachments.

General Kest wears a pointed steel visor with a continuous eye slit, brass hinges and two neck plates. His pale horsehair bends toward the upper spine as it falls behind the helmet. The fittings use his existing Knight skeleton, pike and shield.

Una’s unpromoted Rider selects `UnaEmbassyCoat` on horseback and on foot. The embroidered cream sleeves follow the arms, and the salmon scarf and pewter clasp follow the torso. Both promotions keep their standard costume. All three share the chignon, laurel comb and pearls.

Elian’s unpromoted Rider selects `ElianOfficerArmor` on horseback and on foot. The breastplate and gilt leaves follow his torso, the layered pauldrons follow his arms, and the indigo mantle moves between them. Outrider and Iron Lancer keep their own armor and share the fitted silver waves.

Cassian’s unpromoted Vanguard selects `CassianFieldCoat`. His ivory sash, gilt cords and fitted shoulder plates follow the existing torso and arms while his pale cape keeps its animation. Standard Bearer and Dawnblade use the standard costume. All three share the side-parted waves and the dark ribbon at his nape.

Rhea’s unpromoted Vanguard selects `RheaOfficerJacket`. Her embroidered blue sleeves and shoulder mantle bend with her arms, and the silver breastplate follows her torso. Standard Bearer and Dawnblade use the standard costume. The auburn waves and gilt hairpin carry through all three outfits.

Tarin’s unpromoted Arcanist selects `TarinObservatoryCoat`. Its high indigo collar, folded linen, shoulder embroidery and linked chart clasps share the original torso and arm joints. His existing robe and folio remain in use. Star Sage and Spellwarden use the standard company costume.

Nell’s unpromoted Duelist selects `NellCourierCoat`, with a folded blue scarf, brass waymark, and leather dispatch harness. Both Duelist promotions use the standard company costume. All three outfits retain the original blue cape animation and share the asymmetric fringe and gold hoop fitted to the head joint.

Yuna’s unpromoted Duelist selects `YunaPalaceJacket`. The brocade yoke and ivory panels follow the chest, the embroidered bands follow the shoulders, and the split coat follows the thighs. Sword Dancer and Oathkeeper use the standard company costume. All three share her high ponytail and tied gold cords, with the loose tail weighted to the upper spine.

Silas’s unpromoted Duelist selects `SilasWatchCoat`. The standing collar frames his face, the blue scarf and rhombus clasp follow his chest, and the studded shoulders follow his arms. His cloak stays animated. Both Duelist promotions keep their standard costume and use the same swept hair, short beard and face map.

Esme’s unpromoted Warden selects `EsmeAbbeyClothes`. The veil blends from the head to the upper spine. The embroidered stole and bell pendant follow the torso, and the brass sleeve bands follow the arms. Both Warden promotions use the standard company costume. Her silver braid falls over her right shoulder, with the loose end weighted to the upper spine. The crown band and earrings follow the head joint in all three outfits.

Maelin’s unpromoted Warden selects `MaelinHospiceClothes`. The folds in her indigo scarf follow the upper back. Her clasped linen shawl follows the chest and left arm. The loose end of her right-shoulder plait blends into the upper spine. Luminary and Wayfarer use the standard company costume and share her portrait face map and russet hair ties.

The horse uses a shared Blender sculpt for the shoulders, barrel, haunches and neck. Its local dimensions match the live saddle, head and leg joints, and the vertex colors provide shading under each rider’s coat palette. Rebuild it independently of rider outfits.

Godot builds the animated head beside that sculpt. The brow, cheek, muzzle and lip share a painted surface. The ears, low-profile eyes, forelock and bridle follow the head joint. Jory’s mount has a blaze and Bram’s has a shorter forehead star. The mane follows the crest and the tail has its own tapered locks. Edit the head in `scripts/mount_head.gd`, the hair in `scripts/mount_hair.gd` and the assembly in `scripts/mount_visuals.gd`.

```sh
/Applications/Blender.app/Contents/MacOS/Blender -b -t 4 --factory-startup \
  --disable-autoexec --python-exit-code 1 \
  --python assets/models/company/source/build_mount.py -- assets/models/company/horse_anatomy.glb
godot --headless --editor --path . --import
GODOT_BIN=godot python3 scripts/test_local.py mount_visuals mounted_reins
```

## Review in the game renderer

```sh
godot --path . --script "$PWD/assets/models/company/source/capture_company.gd" \
  -- "$PWD/build/review/company-art/native"
godot --path . --script "$PWD/assets/models/lyra/source/capture_fight.gd" \
  -- "$PWD/build/review/company-art/fight" --production
```

The first command renders the actual combat models in a village arena. Add character IDs after the output directory to select a subset. Add `--variants` to include enemy classes, commanders, and promotions, and `--full-body` for a wider view of the costume and mount. A promotion uses the character and promotion IDs joined by the underscore, such as `lyra_dawnblade`. The second records a complete first-chapter exchange with the campaign's normal art setting, including the map transition, sword strike, counterattack and return.

The six Common Charter identities use portraits from `assets/portraits/charter-*.png` and appearance data from `data/charter_cast.json`. After importing the rebuilt GLBs, run `godot --path . assets/models/company/source/render_charter_sprites.tscn` with a renderer. It writes six four-direction atlases and `charter_visuals.json`. Add `-- --promotions` to render the twelve advanced outfits into `assets/sprites/charter-promotions/` and index them in `charter_promotions.json`. Use `--headless` and add `--index-only` after the argument separator to re-index verified existing sheets without changing their pixels. The studio can also render in an isolated Web export, with PNG buffers and asset records available in `window.poemSpriteOutput`. Append `?wardrobe=base` for the base outfits. Sable’s base atlas uses wider cells to fit her whole lance at the same sprite scale. The combat gallery script accepts `--charter --full-body` after its output path.

Tem’s olive cowl spreads into two short shoulder panels over the linen sleeves. Their folded cloth and bound edges follow the skinned sleeves through the bow draw. His leather strap crosses from the shoulder to the hip quiver. Ranger, Sharpshooter and Pathfinder share the cowl, with the existing promotion fittings and fitted head. A single-character rebuild can use an `identities.json` containing just that character and the shipped face texture in `faces/`.

Meret’s surgeon’s sling is skinned through the torso and over her upper arm. The leaf stitches and fitted medicine pocket follow the same surface as the strap. Use the game’s **Close-up** view and a Ward cast to see the shoulder and pocket in motion.

Linnet’s violet shoulder cloth and red tally stitches use the existing sleeve weights. The leather case follows the pelvis, so it stays at the belt during the staff gesture.

Add `-- --on-foot` for the three on-foot Charter Rider atlases and `charter_on_foot.json`. The isolated Web studio uses `?stance=foot` for the same pass. The atlas uses Jory’s dismounted combat rig and his fitted lance preparation in all four facings.

The commander sprite studio poses the same fitted rigs and equipment used in combat. It writes transparent sheets and frame data for the chronicle commanders, the Binder and the Loose-leaf keeper. The indexer packs each figure without resampling it, checks for clipped silhouettes and keeps its foot pivot, weapon release point and hoof contacts. Pass `--only the_binder` or `--only loose_leaf_keeper` to the indexer to update one atlas. The studio also accepts `?officers=the_binder` in a separate web export.

The ordinary Imperial Arcanist and Warden use a fitted plum hood and ivory veil. The openings follow the brow and cheeks, and the cloth at the shoulder weights into the upper spine. Their portraits and spell and staff motion use the existing face maps and combat rig.

The ordinary Imperial Knight uses a closed plate visor and a red horsehair crest. The crest follows the motion of the existing head and hair joints.

The ordinary Imperial Vanguard wears a vented faceplate, a brass-edged cuirass and a pinned oxblood wrap. The faceplate and swept fringe follow the head joint. The wrap and harness follow the existing collar and torso joints. To regenerate only this outfit with the shipped face texture, copy `imperial_vanguard_imperial_vanguard.png` from the parent directory over `faces/imperial_vanguard.png` in the bake directory and pass `imperial_vanguard` as the final Blender argument.

The ordinary Imperial Duelist wears an embossed leather face covering, tied hair, a standing red collar, and a wool wrap over the sword belt. Rebuild with `imperial_duelist` and its shipped face texture. If the silhouette changes, regenerate its fall track with `scripts/calibrate_authored_falls.gd -- OUTPUT.json --company Duelist imperial_duelist` and check the full pose against the floor.

The ordinary Imperial Corsair wears a red scarf, crossed leather straps and a low hair knot. Shorter bangs leave more of his face visible, and the cropped brown beard uses its own painted material on the head joint. The loose hair at the neck follows the upper spine. Rebuild with `imperial_corsair` and its shipped face texture, then fit the fall curve for `--company Corsair imperial_corsair`.

The ordinary Imperial Rider wears an open helm with engraved wings, a swept red crest, and the Imperial cuirass and scarf. The face bake uses the near eye and cheek from the portrait on both sides of the head. Rebuild with `imperial_rider`, then fit its on-foot fall curve with `--company Rider imperial_rider`. The mounted outfit uses the seated defeat animation.

```sh
godot --path . res://assets/models/company/source/render_commander_sprites.tscn \
  -- "$PWD/build/review/commander-sprite-bake"
python3 assets/models/company/source/index_commander_sprites.py build/review/commander-sprite-bake
```
