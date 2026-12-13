# Art direction and asset provenance

Target: the readable sprite-on-3D tactical presentation and close-up 3D combat of Fire Emblem Awakening and Fates. Reference screenshots are linked in DEVELOPMENT.md; no reference pixels are included in the game.

## Exploratory 2D visual requirements

The [reusable 2D requirements package](visuals-2d/README.md) explores animated pixel characters with either 2D tilemaps or 3D terrain, informed by Dyadem's presentation. The implemented [visual foundation](../visuals/README.md) contains original generated sprite and environment atlases, a validated catalog, shared animation playback, effects, two map adapters, and a portable preview. The title screen's Character & map workshop runs both renderers against the same separate tactical skirmish. The main campaign's renderer and separate 3D combat remain in place. Exact art prompts and provenance are in `visuals/source/generation-prompts.json`; production gaps and integration context are in [integration notes](visuals-2d/integration-notes.md).

The first build's floating board, flat spheres, identical block sprites and wooden mannequin combatants were rejected by the user. Do not treat that aesthetic as the target. The current rebuild is an intermediate step, not an equivalent of the reference games.

## Original raster assets

Created with the built-in image-generation tool on 2026-10-29, then copied into the project. Alpha is preserved for sprites. Godot uses atlas regions; no Nintendo assets or extracted game models are used.

- `assets/art/terrain-atlas.png`: square 2-by-2 ground atlas. Prompt: original painterly medieval tactical RPG diffuse textures; equal quadrants without gutters; top-left sage grass with moss and tiny golden blades, top-right gray-beige irregular cobblestones with moss seams, bottom-left ochre dirt and fine gravel, bottom-right worn blue-gray slate flagstones; orthographic materials, no perspective, text, border or objects; subdued hand-painted albedo. Terrain shader selects quadrants in world space, reduces saturation, and uses mipmaps.
- `assets/art/class-sprites.png`: transparent 4-column, 2-row atlas. Prompt: eight original detailed hard-pixel Japanese fantasy tactical map sprites, full body, equal cells, three-quarter front view from above, three-head-tall proportions, blue/cream/gold/silver palette. Top row: female sword commander with chestnut hair and white mantle; silver armored lance knight; hooded archer; blue-coated mage with cyan orb. Bottom row: white-robed staff healer; chestnut mounted lancer; rugged red-haired axe warrior; short-haired blue-scarfed duelist. No text, labels, background, grid, existing characters or cell overlap. The generated sheet has some padding imperfections; regions are inset to suppress neighboring fragments. The earlier class sheet remains with the source art. The campaign and portable workshop use the animated catalogs.

## Current combat art

The normal revised-model setting uses Blender-built portrait heads and costumes for all 32 recruits, eight enemy classes, and 25 named commanders. Lyra’s base costume uses her dedicated Blender sculpt. The same rig and equipment attachments carry the models through promotions, weapons, and mounted combat. Live browser and macOS runs show the map sprites, camera cut, attack and counter, and return to the updated map.

The sword exchange now uses a planted rear foot, a passing step, and a short hit hold. The camera moves closer for foot duels and keeps space for ranged weapons and mounts. The paired Calm and Ablaze music tracks use the same playhead. [Combat model guide](combat-models.md)

A three-tile longbow shot opens a wider arena lane than a two-tile shot. The arrow’s flight, camera move and target reaction stay aligned through the extra travel.

If the window changes shape during the map cut, the held view keeps both sprites at the same scale. Ink fills any area the held image cannot cover without clipping a fighter. The aperture opens from the resized map image toward the live arena.

In harbor fights across a straight channel, the close-up keeps the water between the two piers. Each deck has its own planks, end beams, and mooring piles. The freight orders can earn a sling bridge across the gap in Glass Harbor, and close-ups at that crossing then show a joined deck.

Glass Harbor uses broader, softer crests. The arena turns and offsets its wave pattern to match the water around the combatants on the map. Fog keeps its muted water tint and the same wave timing.

The next visual priorities are broader arena dressing, individual attack and reaction clips beyond the shared class repertoire, and frame-rate measurement across browsers and devices.

### Crown Approach’s garden wicket

A low limestone arch with a clay cap, an open oak gate, and clipped hawthorn mark the walk west of the moat. The capitals and beds use the existing stone atlas, and the foliage uses the existing painted leaf cards. The same arch and joinery stand behind nearby fights. The reflector lamp sits clear of the opening in the close-up. On the tactical map the entire wicket follows the shared fog texture.

### Hallow Abbey’s garden horizon

A 1,774 × 887 painting wraps the distant fields and river behind the Abbey’s stone arcade and garden trees. Built-in image generation produced the painting on December 12, 2026. [Committed panorama](../assets/art/hallow-abbey-horizon.webp) · [Generation prompt](hallow-abbey-horizon-prompt.txt)

### Mill Gate’s far bank

Millrace close-ups look across the working channel toward willows, stubble fields and a distant stone bridge. The 2,172 × 724 painting wraps behind the physical wheel, banks, sheds and crossings. Scheduled rain uses the simpler ridges so nearby weather shapes the view. Built-in image generation produced the painting on December 11, 2026. [Committed panorama](../assets/art/mill-far-bank.webp) · [Generation prompt](mill-far-bank-prompt.txt)

### Reddeep’s washhouse

Fights near the east washhouse open onto the lower valley. A 2,172 × 724 panorama wraps the broken ridge, charcoal sheds and stream behind the physical gantry. The foreground service roofs sit lower here so the valley reads behind a foot duel or a longer throw. The new painting was made with built-in image generation on December 11, 2026. [Committed panorama](../assets/art/reddeep-lower-works.webp) · [Generation prompt](reddeep-lower-works-prompt.txt)

### Kiln Court’s outer yard

The [1774 × 887 skyline](../assets/art/kiln-court-skyline.webp) is an original matte painting made with built-in image generation on December 10, 2026. The arena wraps the painted sheds, brick kiln and low walls around the physical brick stacks and carts. The eye-height projection keeps the yard in view as the bow camera turns down the shooting lane. [Generation prompt](kiln-court-skyline-prompt.txt)

### The Bent Mile

[The Bent Mile toll road](../assets/art/bent-mile-road.webp) is an original 1672 × 941 illustration made with built-in image generation on December 1, 2026. The raised, red-lashed toll bar frames the road. Flour wagons and the open weighing shed also appear on the battlefield and in close-up combat.

<details>
<summary>Generation prompt</summary>

> Original hand-painted landscape for Poem, an original medieval tactical RPG. Wide 16:9 chapter dialogue background, eye-level view looking east along the Bent Mile, a muddy rural wagon road that bends across a low sheep ridge. A plain timber toll gate is set between rough pale stone walls, one raised red-lashed split-oak boom and a narrow wicket, visibly practical rural infrastructure. On the right, a low slate-roofed toll shed with a weighing beam shelters coarse flour sacks. One long wooden wagon loaded with uneven sacks waits on the curve; a second simple handcart closer to the left carries a half-open sack revealing fine flour on its rim. Wet cobbles break up the country track. Worn thorn hedges, rambling bracken, mossy wall caps and low farmland rise beyond the checkpoint. A shift from warm late-afternoon light through broken grey cloud to slate green shade, quietly tense. Subtle brush grain, believable medieval joinery, restrained period fantasy colors, readable mid-distance silhouettes and painted atmosphere, premium tactical-fantasy setting illustration. Leave breathing room for two portrait figures in the middle left and right. Keep the lower third simple cobbles and wet ground underneath text. Original design and framing. No people or horses in foreground, no imposing castle, no clear lettering, UI, graphics, stencil, framing border, watermark, modern street, photoreal CGI or direct references to any existing game.

</details>

### Lowwater Camp

[The evacuation landing at Lowwater](../assets/art/lowwater-landing.webp) is an original 1672 × 941 illustration made with built-in image generation on December 1, 2026. The painting appears in dialogue and at the war council. The ochre shelter, wet timber mooring and spare oars recur on the tactical map and in nearby ground-level fights.

<details>
<summary>Generation prompt</summary>

> Original chapter background artwork for Poem, an original tactical fantasy RPG. Paint a 16:9 landscape virtual camera view at standing height looking diagonally across Lowwater's Evacuation Landing, after a river burst its banks at grey early morning. A clearly readable ochre waxed-canvas shelter on the dry side of the wet bank frames the right edge, with wooden stretchers and stacked folded sage blankets under the awning. A simple unpainted open wooden rescue skiff with two spare oars and a folded pale linen bundle is moored alongside a short wet timber landing, prominent at lower middle-right. Wide continuously flooded slate green river (not ocean) across the central field, backed by a handful of worn cream plaster and slate roof medieval worker houses, with dark water and tents around lower foundations. A modest low timber footbridge glimpsed in the middle distance. Flood debris as small reeds and a strand of grass along the near muddy left bank. Soft overcast silver sky, a pale opening near the horizon, subtle cool green light on the roofs and a small pool of warm light from the shelter, lived-in and quietly urgent. The scene should read clearly behind translucent dialogue panels, with scenery rather than people, and the visible lower left dark enough for light type. Premium hand-painted fantasy location art, nuanced muted earth tones, controlled contrast and watercolor-gouache penwork, painterly brush grain, deliberate perspective and plausible medieval joinery. Keep the focal points away from the far edges. Avoid castle silhouette, ocean, looming mountains, banners, symbolic objects, words, lettering, UI, frame, photorealistic CGI, plastic highlights or modern objects. This is an original location and visual composition.

</details>

### Lantern Quay

[Lantern Quay at dusk](../assets/art/lantern-quay-dusk.webp) is an original painting made with built-in image generation on December 1, 2026. The 1672 × 941 painting appears in chapter dialogue and at the war council. On the tactical map and in nearby arenas, an animated iron brazier carries the same amber color against the dusk palette. The campaign editor offers Lantern Quay under **Map scenery**.

Lantern Quay’s tactical water and close-up water use the same layered ripple shader. Each scene places the amber reflection at its local beacon, keeping the map surface stable while a close-up plays.

<details>
<summary>Generation prompt</summary>

> Use case: illustration-story. Asset type: wide 16:9 background painting for the story scenes and war council of Poem, an original medieval tactical RPG. Depict Lantern Quay from the stone wharf just after sunset. A single tall iron beacon at the right-hand landing burns amber. Its flame and a wavering reflection are the main accent. Two narrow rough timber pontoons cross separate cuts of slate-blue harbor water toward the same lower landing. The outer sides are framed by stacked stone harbor buildings, a low seawall and three weathered lateen grain boats with subdued ivory sails beyond the moorings. Small brass lamps mark the channel. A hillside settlement appears in the blue distance. Grounded medieval hand-painted architectural matte painting, painterly gouache and oil finish, crisp controlled contours, rich indigo shadow with warm reflected lanternlight, atmospheric depth, restrained grain, and a classical Japanese tactical fantasy art sensibility. Quiet waterside eye-level view with the horizon and visually important details in the upper half. Keep the middle open for two 2D character portraits and the lower third low contrast with simple wet paving or water for dialogue. No visible people, lettering, UI, symbols on sails, branding or watermark. Original harbor, original buildings and original beacon.

</details>

### Scribe’s Close

[The Scribe’s Close courtyard](../assets/art/scribes-close.webp) is an original 1672 × 941 illustration made with built-in image generation on December 1, 2026. The scales, ferry bell, and kitchen pot correspond to the three reading stations. The clerk’s table marks the room to defend. A rolled and sealed copy appears at each table once its reading has been heard.

The ferry channels have a pale bevel above darker waterline masonry. The tactical banks and fighting ground by the ferry annex reuse the same coping stone. Iron rings face the water beside the crossings.

Behind the ferry shelter, a painted panorama adds the old stone bridge, pollarded trees and slate houses on the far bank. Built-in image generation supplied the painting. The game uses a 1680 × 840 WebP with mipmaps for the changing arena angles. [Source asset](../assets/art/scribes-far-bank.webp) · [Generation prompt](scribes-far-bank-prompt.txt) · [Browser comparison](../build/review/scribes-painted-far-bank/over-the-ferry-canal.jpg).

<details>
<summary>Generation prompt</summary>

> Use case: illustration-story. Original chapter scene painted for the fantasy tactics game Poem. Wide 16:9 backdrop, dense crafted painterly JRPG environmental concept art with semi-realistic architecture, matte gouache textures and clean values. Thirteenth-century fictional rural abbey's public scriptorium opens directly onto a quiet well-used stone courtyard, seen from a human standing under a carved low limestone arcade bay just before morning. A freestanding sturdy oak reading table, bound folio, stacked folded copies and an open brass balance with two unequal weights are in the left middle ground. Beyond the near arches a small bell hangs on an oak post beside steps toward a ferry road, and distant open slate-roofed kitchen shelter under a pale plume of oven smoke. One simple swathe of desaturated blue cloth and dull red wax color draw attention to a place where working people will inspect a contract. Rain-washed flagstones, soft light striking the right of the warm cream columns, cool shadow with indigo, aged oak brown, moss and small grass tufts. Show a small lived-in religious estate, intimate ordinary objects and three diverging approaches, pale spring sky through stone, eye level, asymmetric perspective, no grand fantasy spectacle. Keep the bottom quarter mostly stone for a dialogue overlay. Leave open middle and right for character silhouettes superimposed later. No people, legible text, lettering, insignia, modern objects, panels, borders, watermarks. Full bleed. The picture should read at 16:9 with safe edges for adjacent aspect ratios.

</details>

### The Unlocked Mill

[The Unlocked Mill](../assets/art/unlocked-mill.webp) is an original 1672 × 941 illustration made with built-in image generation on December 1, 2026. The cutaway millstone, silvery oak and bronze shift bell anchor the battlefield. The waterwheel carries its rotational phase through the approach, close-up exchange and return. A teal strip on the bell records the dock crew’s release.

Weathered retaining stone lines the millrace, with narrower coping stones along the top and ripples running down the channel. The crossing earned by Meret and Linnet uses three lengthwise boards on two joists. An ochre rag marks the near end. Exchanges by this crossing take place on the towpath with the boards and rag visible across the water. The cloth keeps its wind phase when the camera cuts back to the map.

<details>
<summary>Generation prompt</summary>

> Use case: illustration-story. Full-bleed 16:9 chapter illustration for Poem, an original medieval tactics game. A working watermill on two narrow millraces at the moment its wooden doors reopen. Draw a modest rural mill precinct where actual milling is visible: the broad wheel with iron-bound timber buckets turns down into the near race on the left beside a low weathered timber and limestone wheelhouse with a clay-grey gabled roof. The straight stone cartway crosses both separate channels toward the mill yard. In the distance, a shorter wooden footbridge leads to an open wheelwright’s shelter and one cast bronze shift bell on a restrained dark timber stand. A second pair of footboards toward the low south bank hints at a separate crossing without cluttering the picture. A few flour sacks, wet flour on a sill, an oilcloth bundle and a low stack of firewood give scale. The gate hung half open has a dark old iron bolt and no crest. Pale ochre winter sun catching the silvered oak, a mossy retaining wall, muddy faded olive grass, rippled steel-green water with restrained cream foam toward the wheel, distant thinning mist. Grounded original matte gouache and oil environmental art with detailed wood joinery, confident form shadows, warm edge light with cool grey shadow. A waist-high eye-level oblique viewpoint, a gentle S into the landscape, simple wet foreground for dialogue and open middle-right for a superimposed portrait. No visible people, textile hero insignia, writing, labels, screens, borders, logos, modern objects, or grand castles. Depict a waterwheel turning into a narrow race, not a windmill.

</details>

### Charter Steps

[Charter Steps](../assets/art/charter-steps.webp) is an original 1672 × 941 illustration made with built-in image generation on December 1, 2026. It depicts an open civic square with two worn stone landings, a three-arched council portico and a side gate where an attendant keeps a tally. The same gate, slate and council standards appear on the map and in nearby close-ups. The slate leaves the bench when the gate is opened and the attendant takes it to the clerk.

At the East watch registry, green and linen panels sag over a pair of braced oak posts. The roof shades the two orders and leaves room to stand in front of the counter. Nearby combat shows the same canopy, including the town’s seal after Arden signs.

### The Drowned Archive

The archive’s oak bridges cross still water between the old print desks. Stone foundations surround the lifted floor. The bindery stove marks Kes’s shelter, and the muster desk keeps sealed copies after the company reads the roll. Nearby fights show the desk, the printing press, and the gallery piers in front of the [original archive painting](../assets/art/drowned-archive.webp).

The [east stack hall](../assets/art/archive-east-stacks.webp) has its own 1774 × 887 painting, made with built-in image generation. The combat camera moves past 3D arches, a water channel and two hanging lamps in front of the painted paper racks. The engraving bench still follows the copper case’s location. [Generation prompt](archive-east-stacks-prompt.txt)

### Opening company study

Revised models for Lyra, Oren, Sera, and Ivo paint their eyes and expressions directly onto a denser sculpted head. The face still blinks, narrows for critical attacks, reacts to hits, and closes on defeat. Each recruit has individual head and eye proportions. The new faces also carry through their revised promotions.

The base outfits add a split, gold-edged mantle and navy doublet to Lyra, a tucked blue scarf and steel plate crest to Oren, a blue folded scarf behind Sera’s feather clasp, and parted waves and a buckled medicine strap to Ivo. The fittings follow the existing skeletons and use the dialogue portraits as reference. Headless pose checks cover the model bindings and Lyra’s cloth clearance. Final materials and silhouette judgments need live combat review.

## Character portraits and typography

`assets/portraits/company-a.png` through `company-d.png` contain all 24 individual original portraits in 3-by-2 atlases. Generated with the built-in image tool on 2026-10-29; complete prompts are preserved in `docs/portrait-prompts.json`. Transparent backgrounds are preserved and Godot clips each atlas region at runtime. These appear in recruitment, dossiers, dialogue and selected-unit panels.

Display headings use Cormorant Garamond from https://github.com/google/fonts/tree/main/ofl/cormorantgaramond under the included `assets/fonts/OFL.txt`.

The second presentation pass adds elbow/knee articulation, weapon-specific attack preparation and strikes, dodges, reactions and falling poses; projectiles for bows/magic; chapter-specific combat scenery and lighting; selection-centered camera zoom; and crossfades that remain stable during consecutive fights. Meshes remain procedural placeholders and need a substantial art pass.

## Environment and character materials

`assets/art/environment-atlas.png` contains original painted oak leaves, willow leaves, bark and masonry. `assets/art/character-materials.png` contains original linen, steel, chainmail and leather. Both were generated with the built-in image tool on 2026-10-29; exact prompts are in `docs/environment-prompt.txt` and `docs/character-material-prompt.txt`. Godot samples atlas quadrants directly; no external raster editing was used.

Character material shading uses Godot’s documented toon render modes: https://docs.godotengine.org/en/4.4/tutorials/shaders/shader_reference/spatial_shader.html. These are still procedural mesh approximations, not finished authored character models.

## Individual map sprites

`assets/sprites/company-a.png` through `company-c.png` contain all 24 recruits in original full-body sprite art derived from the project’s own portraits and earlier class sprite style. Exact creation and layout-refinement prompts are in `docs/map-sprite-prompts.json`. `scripts/index_sprites.gd` reads alpha bounds and writes `data/sprite_regions.json`; it does not alter pixels. Hand-chosen search regions accommodate the widest weapons without including neighboring characters. The original static sheets and crop data remain available for art reference.

The campaign map uses the [animated class catalog](../visuals/README.md) for all eight classes, extended by [individual recruit animations](../campaign_visuals.json). All 24 recruits have twelve original source poses each, with four directional facings, walking, attack and recoil states. Enemies and missing optional recruit art use class sheets. Formation slots, recruit previews before joining and portrait fallbacks use the first idle frame from the same catalog. The release archives draw from the animated campaign and workshop sheets. [Generation prompts](recruit-animation-prompts.json) preserve the inputs and original character references alongside the earlier static art. The [atlas indexer](../scripts/index_recruit_animations.py) reads transparent separators and records crop regions and foot pivots without editing source pixels. Constant pixel density prevents differently sized crops from stretching. Each pose anchors its lowest visible foot pixel, and west attacks mirror their right-facing contact pose around that pivot. The campaign adapter adds team tint, selection/spent markers, sprite-sized mouse picking and healing effects while keeping the portable renderer independent of campaign rules.

`assets/ui/weapons/` contains six original SVG weapon silhouettes authored directly as vector paths: sword, lance, axe, bow, tome and staff. The same lookup supplies combat nameplates, unit inspection and the arsenal. Their isolated asset render was checked on dark blue and parchment backgrounds; in-game bounds are covered by the combat/forecast layout checks.

The six Common Charter recruits use their fitted combat outfits as the source for their [twelve promotion atlases](../charter_promotions.json). Each outfit has 32 poses across four directions. The atlases retain foot pivots, hoof contacts and weapon release points when the crop changes between poses. Advanced training previews both map outfits before the player chooses a path.

## Facial texture and model inspection

Lyra’s combat hair uses a crown fitted to her sculpted head, with a shaped hairline, the temple braid, and shorter asymmetric locks around her cheeks. The outfit viewer and battle close-ups use the same geometry. The opening study established the portrait and silhouette targets now used across the company.

`assets/art/face-features.png` is an original transparent eight-face feature atlas generated with the built-in image tool on 2026-10-29. Exact prompt: `docs/face-features-prompt.txt`. It supplies painted eyes, brows, nose and mouth details on curved 3D facial surfaces; characters remain fully 3D during combat. Each recruit selects a feature variant, skin/hair palette and short/long/bearded silhouette. Sculpted hair locks, collars, harnesses, armor trim and boot fittings add depth to the shared rigs. The company record's combat-model viewer exposes rotation and attack poses for visual review.

Water uses a shared world-space animated ripple shader. Ground receives broad color variation, tree crowns have varied heights/asymmetry, and village arenas include a cart, barrels and fences. These remain prototype art rather than a claim of matching finished 3DS character quality.

Mounted combat figures use chestnut, ivory and gray coats for Bram, Una and Elian, following their map identities. The [mount builder](../scripts/mount_visuals.gd) adds saddles, bordered saddlecloths, bridles, reins, stirrups, tapered manes, ears, eyes and articulated tails. Head and tail motion stay separate from tactical actor movement. Shared strand materials allow rigid details to batch inside their own joints: the full 24-character roster now combines 1,774 rigid source meshes into 1,057 batches, plus three separately animated rein meshes, verified against unbatched positions, normals and UVs in eight poses. This measures mesh submissions, not browser frame rate.

The [recruit profiles](../data/characters.json) also select individual cloth and cape colors. The [hair builder](../scripts/character_hair.gd) provides ponytails for Sera and Yuna, braids for Mara/Faye/Vela, Esme's side braid, Una's bun and curls for Petra/Ari, alongside the existing long, short, bearded and bald silhouettes. These are procedural improvements to identity continuity, not imported production character models.

The [outline pass](../scripts/character_outline.gd) follows the compact character silhouettes and stronger figure edges visible in this [Awakening combat reference](https://www.superphillipcentral.com/2013/02/fire-emblem-awakening-3ds-review.html). It uses a thin reverse-culled shell, following [Godot's outline technique](https://docs.godotengine.org/en/4.5/tutorials/3d/standard_material_3d.html#grow), with separately smoothed edge directions encoded in otherwise unused vertex colors. This closes faceted corners without softening the base model's lighting. Painted face cards, transparent details and emissive pieces are excluded; original shared materials are not changed. Outlined batches add a rendering pass beyond the base-mesh counts above. Current game rendering and browser frame rate still need direct visual measurement.

The [blade builder](../scripts/weapon_blades.gd) creates closed sword, axe and spear meshes with central ridges or beveled cutting edges. Held and thrown spears share a leaf-shaped head. Geometry checks cover closed edges, nondegenerate faces, winding and unchanged reach; combat checks retain actual contact with infantry and mounted opponents. Arrow and spear flight tracks the leading vertex, with the shaft behind it, so the visible tip reaches the impact point without overshooting. Launch starts with the shaft near the animated hand.

Campaign sprites now use a compact rendering scale, guided by the tile-relative figures in this [Fates tactical reference](https://www.ebgames.com.au/product/3ds/157962-fire-emblem-fates-conquest-preowned). Idle recruit artwork occupies 0.8–1.2 world units in height on one-unit tiles; enemy class art uses the same campaign pixel size. Source pixels, atlas density, foot pivots and the portable renderer stay intact. Sprite-sized picking uses the resulting projected bounds. Dock and bridge arena plank tops align with the fighters' zero-height ground plane, with water below and no coincident central ground sheet.

The same map reference informs persistent HP bars and soft contact shadows beneath campaign sprites. Blue/red borders identify team while green/amber/red fills show remaining health; solid team plates are replaced by a shared radial shadow. Natural outdoor shores use the [river-bank height field](../scripts/river_bank.gd): adjacent and diagonal land determines a continuous slope into the water, with deterministic width variation and matching tile seams. Town canals and harbor masonry keep their constructed edges. Neither change alters terrain rules or the portable sprite package.

At Reed Crossing, a narrow band of animated foam follows the shoreline triangles on the tactical map and in close-up combat. The band fades into deeper water and runs downstream. Fights on the deck retain the far bank’s foam at their own water level. The strips share a material in each view and join the existing scenery batches.

Seizing the Reed Crossing tollhouse saves the victory, then cuts back to the chain as its near end drops into the channel. The camera restores the tactical view before the chapter report. Tab skips the shot, and a reloaded victory already shows the open water.

The battle command panel now groups Save, local transfer, options and the war council inside a centered menu, leaving unit actions and End Phase on the map. M opens it; Escape resumes the same selection and uncommitted movement. Compact spacing is checked at 1024×640 and 1280×720 alongside the standard 1440×900 layout. Keyboard focus stays within the menu, and its buttons still use the existing save, transfer and options flows.

Infantry pose endpoints lower the body and leg roots together using the lowest boot sole as support. Actual boot vertices are checked across seven classes and six poses to keep a supporting foot at ground level without sinking. Mounted actors keep their seated posture and horse gait. Approach locomotion remains a procedural stride rather than full foot-locking IK.

Miss reactions begin before the strike reaches contact. Arrows, spears and spells retain the original aim point while the defender steps aside; melee trails likewise pass the original contact location. Actual cinematic checks observe the defender already evading at release/contact and back on the combat axis before returning to the map, with unchanged simulation state and RNG.

The [paired forecast cards](../scripts/battle_forecast.gd) move the two-unit comparison from the narrow command sidebar onto the battlefield, informed by the portrait-and-stat arrangement in this [Fates reference](https://www.superjumpmagazine.com/replay-review-fire-emblem-fates-for-nintendo-3ds/). Original portraits, blue/red headers, parchment panels, weapon icons, HP meters and aligned damage/hit/critical values retain the project's own artwork. The cards leave the command sidebar and help strip clear, hide during combat, and dismiss when the keyboard cursor chooses another tile. Display values are the existing rules' forecast, not a new damage calculation.

The [enemy portrait atlas](../assets/portraits/enemy-classes-v1.png) supplies eight original class archetypes for inspection, forecast, combat nameplates and critical cut-ins. [Prompts and provenance](enemy-portrait-prompts.json) record the built-in image tool and project-owned style reference. These are shared class portraits, not unique portraits for every named foe. Opposing card portraits face inward even when the enemy initiates combat. [Enemy headgear](../scripts/enemy_headgear.gd) adds matching open hoods, half masks, helmet crests and cavalry cheek guards to procedural 3D opponents; all detail remains attached to and batched within the head.

Original foliage card atlas: `assets/art/foliage-cards-v1.png`, made with built-in image generation, then edited through the same tool for wider transparent gutters. Prompt record: `docs/foliage-card-prompts.json`. Oak/willow sprays now form crossed alpha-cut cards in tree crowns, with gentle shader wind; 3D trunks and branches remain. No downloaded third-party models are included. In-game visual verification is pending browser permission; alpha gutters and all scene constructors are checked locally.

## Two-speaker dialogue

All 24 original roster portraits now have transparent dialogue variants in `assets/portraits/dialogue-*-v1.png`. The generated files are copied unchanged; atlas rectangles use measured transparent gutters rather than an assumed equal grid. The dialogue shader discards alpha below 0.13 to remove residual background haze. The fourth sheet has narrow shoulder joins near its first column boundary; the measured region keeps that crop at the existing bust edge. Characters face inward; listeners dim without leaving the scene. The panel and busts adapt to 1024×640, 1280×720 and 1440×900. Runtime checks cover all 103 story and 192 support lines; current rendered appearance still needs visual review.

Generation prompt: [dialogue-portrait-prompt.txt](dialogue-portrait-prompt.txt). Source and generated file paths: [dialogue-portrait-provenance.json](dialogue-portrait-provenance.json). These are edits of this project’s original roster art, with no game-reference artwork included as source.

### Dialogue expressions

`assets/portraits/dialogue-lyra-expressions-v1.png` is an original three-expression sheet derived from this project’s Lyra portrait with built-in image generation on 2026-11-22. The [prompt and provenance](dialogue-expression-provenance.json) record the source and generated-file hash. Source pixels and alpha remain unchanged; three measured 724×724 regions have transparent gutters above the dialogue shader’s cutoff. [Expression metadata](../data/dialogue_expressions.json) is optional: unsupported values retain the original portrait, while same-speaker changes reuse the current control and entrance. Twenty-one campaign lines carry authored tags without changing their text or loss alternatives. Source art is inspected separately from rendered-game appearance.

Five more sheets give Oren, Sera, Ivo, Mara and Tarin three expressions each. In total, the six sheets cover 47 campaign lines and 47 lines in nine support scenes. The [company prompts and provenance](company-expression-provenance.json) include the two padding and transparency edits to Tarin’s sheet.

The six expression sheets use [texture import compression](https://docs.godotengine.org/en/4.5/classes/class_resourceimportertexture.html#class-resourceimportertexture-property-compress-mode) at quality 0.96. The source PNGs retain their recorded hashes. Decoded exports match the source alpha channel and atlas dimensions exactly. The color comparison and a decoded portrait inspection guided the choice. Each archive is 5.93 MB smaller.

Nine full-size chapter paintings use texture import quality 0.98. The browser data pack is 11.96 MB smaller. Browser and macOS packages decode the same dimensions and pixels for all nine, with a mean channel difference of 0.57–0.85 on a 255-point scale compared with the previous import. The 99th-percentile difference is three levels for each image. The source WebP files retain their hashes. [Godot texture import options](https://docs.godotengine.org/en/4.5/classes/class_resourceimportertexture.html#class-resourceimportertexture-property-compress-mode)

Nell, Bram, Esme, Rook, Faye and Cassian bring the total to twelve expressive recruits. Their [generated sheets and prompts](second-company-expression-provenance.json) follow the same original-art and export checks. Alternate lines can take a different expression after a story loss.

Vela, Dax, Una, Silas, Petra and Ari extend this system to the harbor, pass and aqueduct. Their [original sheets and prompts](third-company-expression-provenance.json) use the same measured crops and export compression.

Noor, Galen, Yuna, Hale, Elian and Rhea complete the 24 regular recruits. Their [original sheets and prompts](late-company-expression-provenance.json) document the source crops. Hale uses 723-pixel squares in a slightly different source canvas. The campaign assigns expressions to all 103 main lines, ten loss alternatives and 191 support lines.

Maelin and Tovin each have two expressions for their loss-triggered arrivals and all three ranks of their shared support. The hospice Warden listens with concern before offering to take over the rounds. The Ranger’s grief gives way to resolve as he offers to guide the company. The eight arrival lines and sixteen new support lines use the existing dialogue presentation. [Built-in image generation prompts and source crops](reserve-expression-provenance.json).

## Chapter light and weather

The twelve chapters define their own sky, sun and ambient light. Glass Harbor uses warm dusk, while Windscar Pass uses a cooler sky and pale blue sun. Map and arena share those colors. The arena adds distance haze beyond the fighters. Greywood’s tactical map carries 36 slanted rain streaks. Close-ups add more rain for a total of 84. Both views share the wind direction, faded loop endpoints and ground ripples. The active scene continues the weather clock through the camera cut.

Greywood mixes two original fir crowns with its broadleaf trees. Windscar Pass uses two sparse pine crowns behind its rocks. The same four cutouts appear on the tactical maps and behind the fighting lanes. Each tree has a tapered trunk and three crossed cards with root-pinned wind. The cards share a mipmapped atlas and join the existing static batches. [Source prompt and image hash](conifer-crown-prompt.json).

During Windscar’s snow window, the shader catches pale snow on the upper edges of the pine boughs. The darker needles below still show through. The tactical view, ravine arena and upper ridge share the same atlas and receive the clear finish again when the snow ends.

Greywood’s pitched canvas refuge sits in the clearing northwest of the lantern road. The front opens between two folded flaps and faces the road. A small paper lamp rests on a strapped supply chest at the entrance. Nearby 3D battles use the same shelter and supplies behind the fighters.

Cinderford’s market stall sits between tile centers west of the fountain. Its rust and linen canopy hangs between two wooden rails. The arena places the same stall behind the fighters, clear of the houses, cart and fence.

Reed Crossing’s dry-ground arenas join the fight floor to a winding bank. Fourteen small reeds sit where the ground slopes into the river. The distant bank supports the trees and towers, and towers keep their left-to-right order from the map. Bridge fights retain the raised deck, rail, and lower water level.

At Kingsroad, a seven-plank landing sits beside the canal hoist. The timber piles reach below the waterline, and the landing carries through from the tactical map into nearby 3D battles. Both watchtowers hang russet standards on brass rails. Each banner keeps its position in the wind cycle when its tower appears in the close-up and when play returns to the map.

Six chapters have authored water palettes with their own swell size, direction and pace. Reed Crossing has quick, green ripples. Glass Harbor has broader blue-gray swells, and Old Aqueduct runs slowly along the stone channels. The map and its close-up arena use the same chapter material. The opening fountain keeps its soft basin ripples.

At Old Aqueduct and Needle Weir, water flows from each stone spillway in translucent strands. The two curtains meet the pool around the working wheel, and broken rings of foam spread from their landing points. Both effects use procedural materials and receive the arena’s light and fog.

Five outdoor arenas have their own skyline. Reed Crossing sits below low, cool banks, Kingsroad has warm open hills, and Greywood rises behind its firs. Cinderford and Windscar Pass keep the rolling foothill and mountain profiles. Each skyline uses three distant layers with a palette that lightens toward the horizon.

Windscar’s scheduled snowfall uses a winter painting of the same mountain profiles. Frost catches the horizontal slate faces and dusts the ground in both views. The darker trails and distinct raised drifts still mark the route. The storm painting shares the clear panorama’s projection and 1774 × 887 crop. [Built-in ImageGen prompt](windscar-storm-prompt.txt).

On Windscar’s tactical board, connected blocked cells form shale shelves and extend into the approaches at the sides of the pass. Each walking edge meets the game surface and the road openings remain clear. Snow catches upward faces while the slate joints stay visible. Clear and snowy turns share one mesh for each board shape.

In the snowy arena, the main ridge uses that same slate finish. Shared lighting normals soften the largest triangle edges while preserving the shelf angles and the positions of the beacons and firs.

The pass braziers use staggered stone courses, forged straps, an iron rim, and charred fuel. Animated flame and ember meshes keep their phase from the tactical view into the arena. The cairns sit on the same slope positions in clear weather and snow.

West Beacon’s shutter lamps have translucent glass, a brass wick cup, and a vented iron hood. The wick catches and flickers when a signal opens. Both the tactical post and its combat shelter use the same fixture and the same saved signal state.

A 1,600 × 800 matte painting carries the West Beacon arena past the basalt ridge into dark wooded hills, a winding river and distant village lights. The compressed texture wraps behind both combat directions. The nearby cairns, rock shelves and signal shelter are still built into the arena. [West Beacon valley painting](../assets/art/west-beacon-valley.webp) · [Built-in generation prompt](west-beacon-valley-prompt.txt)

An open signal lantern casts a wider, warmer pool across the close-up road. The light comes from the wick’s fixture, follows the station when the combat direction changes, and disappears when the shutters close. [Tem’s three-tile draw in the earlier and current light](../build/review/west-beacon-wick-light/light-at-the-ladder.jpg)

Standard forest and mountain maps carry a moving wash over unscouted ground. Rain cools the forest wash, while snow gives the mountain wash a lighter edge. The board and surrounding scenery share the same pigment and drift. The wash feathers within the adjacent unscouted square using a texture of the current sight mask. Enemy sprites, sites, and targeting still follow the exact tile boundaries. A raised lantern uses the same paint as the wash recedes.

Greywood’s creek runs under the combat bridge. The deck follows whichever sprite occupied the crossing and spans between both if both stood on it. The damp track meets the planks at foot height. Water, reeds and boulders stay below or outside the fighting lane, with a rail behind the fighters. Footfalls and dust use the deck’s measured footprint, while the lamp shelter and trees sit on the banks.

The kiln lamp shelter has slate courses, pinned oak braces, a stone plinth and two open lamp ledges. A wax seal and the stone paperweight sit on its order shelf. The same lamp mesh occupies the high or low ledge from the tactical board to the arena. The creek bank leaves the shelter’s signal clear when another lantern would sit directly in front of it.

## Contact timing and guarded hits

Damaging contact holds actor processing locally for 55 ms (100 ms for criticals), after a 35 ms recoil lead. The camera, effects, UI and shared music timeline continue. This uses node-bound tween processing, described in the [Godot 4.5 Tween documentation](https://docs.godotengine.org/en/4.5/classes/class_tween.html); tests cover procedural joints, imported AnimationPlayers, cancellation and combat skipping. No global time scale changes. Zero-damage hits have a guard stance and restrained gray glint instead of damaging sparks. `scripts/combat_accents.py` generates the original short metallic sound without rewriting the soundtrack; the main score generator also includes it.

## Ground transitions and bridge openings

A small per-chapter RGBA control texture preserves the four original ground paintings at tile centers and blends only near boundaries. The world-space shader adds slight edge variation and uses mirrored texture repeats to avoid abrupt wrapping seams. All ground cells share one material, and the natural river banks use that material too. Water in masonry channels has zero painting weight, normalized out at the edge. Bridge cells now contain water at -0.07 rather than opaque ground under the raised planks. All 38 bridge cells and all twelve chapter control maps are checked; static geometry and UV equivalence remain verified after batching (13,637 source meshes → 635 batches). Rendered appearance and browser performance still need direct review.

## Bow draw and map framing

The wooden bow grip now sits at the holding hand. Two string segments stay fixed at the bow tips and meet the arrow nock while it draws back 0.30 world units. The drawing arm uses a bounded two-segment constraint, with a small inward bow-arm angle so every archer can reach the string. The drawing hand releases during the shot; the nocked arrow hands off continuously to the flying tip. Tests sample the whole windup at infantry/mounted target heights in both directions, and compare geometry in all tested batched poses.

Sera raises the bow at an angle, then draws as she levels it and briefly holds her aim before release. Her Ranger, Sharpshooter, and Pathfinder outfits use the same ordinary preparation with each bow. Her critical draw and braced rise still have their own poses.

The map action card fits its contents, freeing its previously empty lower area. A smaller terrain readout and one-line contextual hints leave more of the landscape visible; the complete control guide remains in the M-key menu. Layout and focus checks cover all tactical states at 1024×640, 1280×720 and 1440×900.

## Campaign menu layouts

The war council, dossiers, equipment, title, options, credits, training confirmations, results and model viewer now fit 1024×640 through 1440×900. Primary actions remain visible outside scrolling narrative/reading areas. The council preserves its roster and briefing in two responsive columns. All menu scroll areas follow keyboard focus; save transfer keeps at least 160 px of editable code area. The `menus` suite checks 492 layouts across the full roster, every chapter and both training choices, including last-entry reachability and unchanged progression. This verifies bounds and interaction state, not rendered styling.

## Staff recovery presentation

Staff healing follows the battle-animation preference: full/player modes use the shared map zoom and arena return; map-only mode retains its short field cue. Tonic use remains a field action. The existing rules resolve health, 30 XP and support gain once before the sequence. Both participants keep allied nameplates, with the recipient's meter starting at pre-heal HP and rising when the light arrives.

Procedural staff users have separate preparation/release poses with an upright staff constraint. Light leaves the actual crown, follows three fixed curved strands, then blooms around the recipient's chest with two foot-level rings, rising motes and a green recovery number. Mounted recipients use rider-height contact while the rings stay at the ground. The effect uses additive geometry and no extra lights or gameplay RNG. Healing never triggers recoil, dodge, hit stop or damaging sparks. Early skip and skip during the light return to the map with the resolved result intact. The synchronized score blends through the same existing calm/Ablaze timeline.

The recovery suite checks all three staff rigs in both directions, transformed effect parents, mounted height, actual field actions, repeated-input locking, rising HP, animation preferences, skip cleanup, score restoration and unchanged resolved progression. Imported actors accept optional cast mappings and otherwise use their windup/strike sections. These are runtime and geometry checks, not a rendered review.

## Focused critical portrait strip

Criticals use a 156 px full-width strip above the combat nameplates, with a closer eye-level portrait crop, a soft slanted edge, 22 directional background streaks and the existing original battle call. Enemy portraits and text swap sides as well as facing inward. The strip enters in 90 ms, holds with moving streaks for 340 ms and exits in 100 ms; the same skip callback cancels any phase.

`data/critical_portraits.json` records measured eye centers from the project's four original roster sheets and eight-class enemy sheet. Runtime nested atlas crops leave the source PNGs unchanged. No game art was extracted or copied. All 32 portraits are checked at three desktop sizes for atlas boundaries, full quote visibility, separation from text and clearance above combat HP. Tests also observe both entrance directions, moving streaks during the hold, the actual critical exchange and early cancellation without altering outcomes.

A new original 320 ms synthesized air/chime cue begins with the strip. `scripts/combat_accents.py --effect cutin` regenerates it independently; the full score generator includes the same function. It uses its own fixed synthesis seed and does not touch either score arrangement or game RNG. Runtime checks do not substitute for a rendered or listening review.

Named commanders have a separate first-encounter caption. It uses their regular portrait and either the chapter’s original challenge or a line written for a recruit involved in that story. Quick maps center the caption above the battlefield with room for the unit panel. In 3D, the caption appears before the fighters advance. Tab uses the existing skip input.

## Battlefield ambience

All twelve battlefields use original eight-second stereo PCM loops. Cinderford has a quiet dawn bed with distant calls, the Old Aqueduct adds water droplets, Starfall uses a low night wind, and Crown Approach has brief cloth rustles. Each loop keeps its playhead across the tactical map, 3D battle and camera return. A short fade handles scene changes, while the Effects setting controls ambience volume. The Calm and Ablaze arrangements use their existing synchronized streams. [Field audio renderer](../scripts/render_field_audio.py)

The Valley chart has its own quiet room loop. When the camera drops into close-up combat, the ambience fades to the local terrain and returns to the room as the camera pulls back. The Valley’s score keeps playing across both views.

Scheduled snow brings a low wind that swells across the pass. Scheduled rain brings a stereo patter. The weather loop stays at the same playback position through close-up combat and weather-triggered dialogue. When the weather clears, the ordinary terrain ambience returns.

Warm light separates the war table from its outdoor battlefields. Stained oak, brass rails, and slotted corner fasteners frame the parchment. The reveal begins with the route’s familiar chapter seals, which fade as the grid ink reaches them and miniatures rise. Miniatures make wooden contacts as they move. The tactical zoom starts in the room’s palette, takes on the local arena color under the veil, and restores the room on return.

When the camera closes in on a Valley exchange, a short paper sweep follows the camera move. The ink takes on a warmer tone near the two units and fades farther away. The full grid returns with the tactical camera.

Quick map attacks also blend into Ablaze and start the return to Calm after the last strike. Consecutive attacks take up the blend from its current gain on the same live decoder.

## Tactical action tracking

Moving units receive a short camera pan only when their full sprite bounds lie outside the readable map area. The camera follows them at that area's edges without changing the chosen zoom, map angle or lens offset. Map-only attacks and recovery frame both participants before the cue appears; the next player phase returns attention to the first standing ally. Normal full-arena transitions retain their existing view restoration.

Framing projects feet and upper-body points, reserves room for the command/terrain cards and respects the board's camera limits. Because clamping a world axis shifts both screen axes in the angled view, the destination is reprojected before movement, avoiding an extra corrective pan. Visible actions add no camera wait. Headless projection tests cover 18 frames and 363 tracking samples across three actual SubViewport sizes, raised ground, real enemy movement, visible map damage numbers, unchanged rules/RNG and existing cinematic ownership.

## Chapter atmosphere

All twelve tactical maps and battle arenas now carry restrained local atmosphere: tumbling leaves in forest/road scenes, rising embers in the furnace/engine, cool motes at the observatory and faint warm dust elsewhere. Each scene uses one MultiMesh with 14–32 particles, no collision, no extra lights and no cast shadows. The particles have fixed local seeds, fade before recycling, remain within explicit culling bounds and stop updating while their world or arena is hidden. At this checkpoint static scenery counted 13,637 source meshes / 635 batches; atmosphere adds one instanced object to each visible scene. No frame-rate claim is made.

Arena fighters have a soft contact shadow beneath their torso and grounded foot. Horses get a longer footprint beneath the saddle and hooves. The shared ground quad uses a private material that fades with a defeated fighter and stays under moving units as they cross the arena. Directional light still casts the longer silhouette across the ground. The contact is depth-tested and uses no separate light, texture, or render pass.

A step in a snowy arena leaves a shallow boot or hoof impression. The center darkens where the snow is pressed, with a thin rim of displaced powder around it. Each mark uses the actual step position and travel direction, fades on the combat clock, and clears with the arena when the camera returns to the map.

At the end of The Unbound Cover, the Binder’s brass clasp releases three handwritten slips. The pages lift at slightly different times and settle across the opened cover. The same positions carry through to the tactical page when the fight ends or the player skips the animation.

Transforms and colors are uploaded together in a 16-float public MultiMesh buffer. Godot 4.5.1 headless individual instance getters return defaults, so tests inspect the submitted buffer instead. The [dummy renderer source](https://raw.githubusercontent.com/godotengine/godot/4.5-stable/servers/rendering/dummy/storage/mesh_storage.h) and [Compatibility buffer implementation](https://raw.githubusercontent.com/godotengine/godot/4.5-stable/drivers/gles3/storage/mesh_storage.cpp) explain that distinction and the public row/color layout. Tests cover every environment, actual uploaded geometry bounds, deterministic motion, low opacity, hidden suspension, loop fades and scene cleanup.

Camera-facing dust/embers and recovery glow explicitly preserve their scale. Transparent accents disable fog so fully faded quad edges cannot become visible; see the [Godot BaseMaterial3D properties](https://docs.godotengine.org/en/4.5/classes/class_basematerial3d.html#class-basematerial3d-property-billboard-keep-scale). These changes are resource/runtime checked; the current game remains unreviewed in a rendered browser/native view.

## Critical anticipation

Critical attacks deepen the preparation pose before the eye-level portrait strip. Sword/axe users raise and coil the weapon further; spears draw back with a stronger torso turn; magic opens both arms; thrown spears use a distinct overhead coil. Archers keep their proven shoulder/nock geometry and add a focused head pose. The original strike endpoint and reach remain unchanged.

Optional authored `critical_windup` and `critical_throw_windup` clips take precedence when supplied. A critical throw falls back to a dedicated throw preparation before generic windup. Geometry checks cover grounded infantry, bow contact in both directions, melee reach after the stronger anticipation and all 24 rigs before/after batching. The live cinematic check confirms the pose is established before the portrait appears. Rendered appearance is still unverified.

## Descending map-to-combat zoom

The 420 ms map approach now moves its look point toward the engaged pair while lowering the camera from the tactical angle to 38 degrees and adding a small yaw turn. Orthographic size still closes to five units; the existing radial veil conceals the arena swap. Pitch/yaw interpolate separately so the horizon stays level throughout. The return restores the exact captured tactical transform and lens values. Checks measure continuous zoom/descent, initial transform continuity, final pair centering, interrupted navigation ownership and complete return through combat/healing.

## Progression feedback

Ordinary XP uses a compact bottom panel. A level-up uses the recruit's transparent dialogue portrait alongside a five-row stat display, old/new level numbers and a segmented sequence: fill the XP meter, play the original 720 ms four-note bell figure, settle at the actual retained XP, then reveal actual HP/Power/Defense/Resistance/Speed values and their gains. Zero gains use a muted dash. The level limit uses a full meter and explicit label; multi-level gains retain their aggregate resolved values. Continue is available by mouse as well as the existing keyboard dismissal and automatic timeout.

The view does not award XP, roll growth or modify the roster. Checks cover all 24 recruits in both display modes at three desktop sizes (144 layouts), sequential reveals, actual numbers, caps, multi-level rewards, cue timing and early dismissal. `scripts/combat_accents.py --effect levelup` regenerates the original sound independently; the full score generator also includes it. Existing paired music files are unchanged. Rendered and listening review remain outstanding.

## Fitted tiled roofs

The previous roof slabs left the existing gable peak protruding by about 0.035 world units. The new closed roof underside follows the exact gable equation, with overhanging eaves, six shallow overlapping tile courses per slope, staggered joints and small ridge caps. Three subdued slate/clay/weathered palettes vary buildings without changing their walls, footprints or movement rules. Roof identity is derived from the original map location and passed through nearby combat context so the same building retains its palette in the arena.

Each palette uses one cached mesh under 600 triangles, with a shared vertex-color material. Geometry checks measure 204 roof/gable intersections, face winding/normals, overhangs and all eight campaign house/warehouse identities in their actual backdrops. Full static batching checks preserve triangles, positions and UVs across all maps/arenas; map counts at that checkpoint were 13,501 source meshes / 625 batches. These are geometry checks, not rendered appearance or frame-rate measurements.

Cinderford’s seven cottage chimneys have open stone rims and drifting smoke. Each cottage keeps its plume timing when it appears in a close-up. The arena rotates the village wind into the fight’s camera orientation and gives the cottages more room below the top of the frame. Nearby pairs keep a gap between their eaves. All visible wisps share one instanced mesh in each view.

## Equipped action reach

The blue movement region now has an orange action envelope showing where the selected unit could attack after a legal move. Staff users receive green healing reach instead. The envelope excludes blue cells to keep movement readable, while immediately attackable enemies or healable allies retain a stronger target highlight. After moving, reach originates only at the new tile; undo restores the larger preview. A short contextual legend explains the colors.

The preview reads the actual equipped item's minimum/maximum range and only projects from legal stopping cells, excluding occupied endpoints, impassable terrain and off-board targets. It never moves a unit or resolves a simulated action. Checks compare 528 equipment/chapter/movement cases against actual attack/healing legality and exercise exact overlay geometry, raised terrain, real movement/undo, stationary bow blind spots, staff styling and spent-unit cleanup. Replacing tactical overlays now detaches old nodes immediately, keeping names and contents consistent even with multiple updates in one frame.

## Wind-driven standards and sails

The twelve objective markers replace solid flag boxes with pole-pinned cloth grids, forked free edges, a restrained gold border and an original diamond device. Both campaign boats now attach canvas directly to their masts; nearby arena boats use the same cloth. Existing original linen paint provides texture. Each cloth uses 144 triangles and two low-amplitude waves whose displacement fades to zero at the attached edge, with a small downward drape. Analytic normals track the wave, and both sides receive lighting. No extra lights or physics bodies are introduced.

Glass Harbor’s two boats use a shared timber hull with a raised prow, squared stern, and bowed sides. The hull has 140 triangles in a closed mesh, with painted boards and a deck under the mast. The sail’s upper edge meets a fitted wooden yardarm. The tactical map and nearby combat arenas use the same hull and sail.

The cottage walls and gables use lime plaster, the warehouse uses ochre plaster, and the framing uses oak. Tactical bridges and arena planks share the weathered deck wood. One mipmapped atlas holds all four original paintings. World-space projection sets the scale in each scene, and an inset keeps filtering inside the chosen swatch. [Source prompt and image hash](plaster-timber-prompt.json).

Per-instance phase pauses with a hidden map/arena and wraps at the waves' shared period. The cloth node stays out of static batching, preserving local dimensions and explicit deformation bounds. The implementation follows Godot's [spatial shader coordinate conventions](https://docs.godotengine.org/en/4.5/tutorials/shaders/shader_reference/spatial_shader.html) and [custom geometry bounds](https://docs.godotengine.org/en/4.5/classes/class_geometryinstance3d.html#class-geometryinstance3d-property-custom-aabb).

Checks cover attachment geometry under transformed parents, grid winding, forked/rectangular silhouettes, conservative wind/sag envelopes, material parameters, phase wrap/pause, static-batch exclusion, all map instances, actual boat backdrops and cleanup. Headless checks do not execute a rendered review of the wind shader. Current static map counts are 13,487 source meshes / 611 batches, plus fourteen separate cloth meshes across all twelve maps; this is not a frame-rate measurement.

## Weapon follow-through

Attack contact now flows into a 160 ms weapon-specific recovery before a 120 ms return to ready. Swords and axes carry the arm/body turn past contact; spears retract the grip while remaining aimed; bows lower the released hand; spell users lower their casting arms. The defender settles or falls alongside that recovery. Released arrows and javelins remain hidden until the ready stance reloads them. The contact endpoint, hit stop and resolved result remain unchanged.

An optional authored `recover` mapping takes precedence; unmapped authored actors use their existing idle section. Checks cover planted feet, actual weapon-tip displacement/ground clearance, spear grip retraction, delayed reload, all 24 rigs before/after batching, complete counter/follow-up order and skipping during recovery. The added presentation does not move either combatant's engagement position or consume gameplay RNG.

## Paired campaign score

Cinderford opens with “A Standard at Dawn.” Reed Crossing’s “The River Keeps Its Course” carries a flute melody over harp and sustained strings. Ablaze moves the melody to strings, with horn answers and a 3–3–2 bass and drum pulse. Each of the twelve chapters has a distinct original 32-bar theme with two arrangements on identical decoded timelines. The compositions combine original note and harmony timelines with CC0 VSCO recordings and synthesized percussion. Chapter assignments, recording provenance and licenses are in `data/campaign.json` and `assets/audio/`.

A short harp and strings cue accompanies the first committed companion loss in a casualty sequence. It uses the same CC0 orchestra recordings and follows the Effects setting.

Changing act crossfades over 450 ms, with at most one outgoing player. That outgoing player retains its actual running decoder/playhead while the new pair loads; it is never duplicated or sought backward for the fade. Moving between chapters within an act keeps the current stream and playhead. Combat still blends the two synchronized arrangements without restarting them. Muting during a transition cancels the outgoing source and any volume tween. Camp, dialogue and direct battle/load entry all select the chapter’s theme before presentation.

Godot imports the WAVs as QOA. Loop endpoints use the composition’s frame count. A headless test mixes all 22 imported streams through their complete duration and checks the playhead at every chunk and after wrapping. [AudioStreamWAV format semantics](https://docs.godotengine.org/en/4.5/classes/class_audiostreamwav.html) · [AudioStreamPlayback.mix_audio](https://docs.godotengine.org/en/4.5/classes/class_audiostreamplayback.html#class-audiostreamplayback-method-mix-audio)

Checks cover all twelve chapter mappings, exact paired durations, continuous combat mixing, interrupted fades, mute, unchanged roster/RNG and resources inside the release package. New raw renders have peaks below 0.88 and seam steps below 0.022; listening review remains outstanding. Rapid menu replacement also exposed a deferred layout callback holding a freed Control; deferred sizing now resolves a weak reference before calling it.

## Sparse painted ground cover

An original four-cell transparent atlas adds low grass, ferns, shoreline reeds and a few cream wildflowers. It was generated and gutter-refined with the built-in image tool; the selected PNG is unchanged at `assets/art/ground-cover-v1.png`. Exact prompts and source output paths are recorded in `docs/ground-cover-prompts.json`. `scripts/index_ground_cover.py` only measures alpha bounds/root pivots into JSON; runtime UVs use those bounds. All four plants retain more than ten percent transparent margin within their cells.

There are 192 deterministic clumps across the campaign’s natural outdoor maps. Planting stays near eligible plain/forest/hill tile edges, away from road, wall, shrine, objective, bridge and building-footprint cells. Reeds require a natural adjacent water tile; hill plants avoid the existing boulder. Stone and industrial chapters do not receive meadow plants. Each clump uses two crossed cards/four triangles with measured ground pivots, a shared material and cached geometry. Root-weighted subtle wind survives static batching through UV2; batching now preserves each source’s extra culling margin. Small clumps cast no additional shadows.

Outdoor combat cutaways use the same plants beyond the engagement corridor, grounded on the actual central/distant floor height. River arenas keep plants out of background water, and wooden bridge cutaways omit them. Tests inspect the complete card envelope, open standing area, deterministic chapter placement, root/wind weights, original alpha gutters, arena clearance and batching equivalence. Current static map geometry totals 13,554 source meshes / 626 spatial batches across all twelve maps, plus the existing fourteen cloth instances and atmosphere. These are geometry/resource checks; current rendered appearance and browser FPS remain unverified.

## Promotion silhouettes and outfit previews

All sixteen training branches now layer distinct costumes onto the original recruit rigs. Defensive paths add overlapping shoulder lames, bracers, longer tabards or a shield rim; mobile paths use shorter mantles and split sashes. Spell/staff branches distinguish layered stoles, protective plate and small sun/star devices. Pathfinder/Wayfarer add a travel satchel, and Stormbreaker uses one reinforced shoulder with crossed harness straps. `data/promotion_looks.json` separates these visual choices from the actual promotion bonuses.

The twenty-four recruits retain their individual face, hair, cloth/cape palette and mount. Promotion construction never replaces a joint, weapon or socket; added rigid parts join the existing material/joint batches and outline pass. The optional authored-model catalog still takes precedence, and these shipped actors remain procedural. Unpromoted, enemy and incompatible preview data retain their existing looks.

Training confirmation now offers “Preview outfit.” It builds an isolated copy with the proposed branch, using the existing rotatable model view and ready/windup/strike controls. Escape or Return restores the same training decision; neither preview nor return grants bonuses or saves a choice. Normal dossier viewing retains its return route.

Checks cover all 48 recruit/branch combinations, distinct geometry for both paths of each class, preserved personal appearance, matching animated joint transforms and projectile origins, one geometry/UV batching comparison per branch, unchanged roster/RNG and actual preview input/return. The menu audit now checks 528 layouts, including short-window training previews and confirmations. Export smoke checks construct all sixteen costumes from the packaged resources. Current rendered appearance remains unverified.

The hit-stop isolation test now observes actual process frames with only its expiry timer paused, then separately checks automatic restoration. This avoids assuming that a short startup timer guarantees a newly created tween has already updated. Production hit-stop timing is unchanged.

## Outward armor lighting and tailored caster robes

The shared ascending-ring shell constructor had reversed winding: a simple elliptical shell measured an average radial-normal agreement of −0.88545. Reversing its triangle order gives +0.88545, so torso/armor/collar/trim faces and their outline expansion point outward. All base and promoted recruit shells now have per-vertex lighting/outline and triangle-orientation checks; geometry positions, rigs and contact reach are unchanged.

Caster skirts now use a shared original mesh with eight restrained folds, a widening split front, an uneven ankle-length edge and a separate fitted gold hem. The fabric uses 192 triangles and the hem 64, replacing the two cone/cylinder pieces without adding nodes or joints. The existing cloth colors, UV painting and rigid body animation are retained. Checks cover caching, winding, non-degenerate triangles, the open front, bounded dimensions and ground clearance through ready, preparation, contact and recovery, plus the existing 24-rig batching equivalence. These are still procedural garments rather than skinned cloth simulation.

Source review also found duplicate back-face normal flips in foliage, wind cloth and ground-cover shaders. Godot 4.5 Compatibility maps `cull_disabled` to `DO_SIDE_CHECK` in its [material compiler](https://raw.githubusercontent.com/godotengine/godot/4.5-stable/drivers/gles3/storage/material_storage.cpp), and its [scene fragment pipeline](https://raw.githubusercontent.com/godotengine/godot/4.5-stable/drivers/gles3/shaders/scene.glsl) orients back-face normals before running user fragment code. The extra flips have been removed; custom vertex normals remain. This conclusion comes from engine source, not a rendered comparison.

## Dedicated enemy army sprites

Eight enemy class identities now use their own original crimson, charcoal and steel atlas, with natural skin, hair and brown horses. Hooded infantry, helmeted knights, veiled healers and scarfed skirmishers give the army a coherent silhouette language. The full-sheet red multiplier is removed for these assets, while the existing gray spent-state treatment and red health-bar borders remain. Unavailable optional artwork still falls back to tinted portable class sprites.

The unchanged generated PNG contains 96 poses. A spacing pass and targeted cavalry-lance correction removed visible overlaps; the metadata indexer reads actual transparent separators and foot pivots without altering pixels. A constant source density avoids pose-to-pose resizing, and westward attack frames mirror around their foot pivot. Portable class animation timings and gameplay rules remain unchanged. The atlas still has two-step movement and shared attack/recoil poses; it is not a frame-for-frame recreation of the reference games.

`docs/enemy-atlas-prompts.json` records all three built-in image generation prompts and the selected source. `enemy_visuals.json` keeps campaign army art separate from the portable visual workshop. Pixel checks cover all 96 frame edges; runtime checks cover all eight classes, five states, four directions, authored-color preservation, spent shading, and missing/malformed supplement fallback. The atlas itself was inspected, but the latest running game still needs rendered visual review.

## Cape bending through combat

The existing cape joint still follows the character, while a shared shader function adds small bends toward the hem. The shoulder edge remains fixed. Advance, strike, recovery and reactions smoothly increase motion, then settle toward a restrained ready-state ripple. Displacement is bounded below 8 cm; mesh culling margins cover 10 cm. Analytic inverse-transpose normals follow the bend for lighting and the thin outline, and both passes use the same function and actor-owned clock. Local hit stop freezes that clock with the fighter instead of leaving cloth animated by global shader time.

Each cape owns its fabric and outline materials. Shared armor, weapons and body fabric never opt into deformation. Rebinding after rigid batching preserves independent state; source geometry and this deformation adds no mesh batches (the current roster totals 1,786 sources / 1,066 joint batches). Tests exercise all 24 recruits, attachment geometry, per-actor material isolation, paired clocks, action-to-idle settling and real hit-stop pause/resume. Export checks include the new shader dependency. This is bounded procedural secondary motion, not physical cloth simulation; rendered tuning remains pending.

## The campaign route

The war council's Route button opens an original illustrated valley map: riverside towns, forest road, ruined abbey, causeway, harbor, eastern pass, aqueduct, hilltop monastery and northern capital. The unchanged generated parchment illustration is `assets/art/campaign-valley-v1.png`; its exact built-in generation prompt is recorded in `docs/campaign-map-prompt.json`. Normalized landmark positions keep the overlay aligned when the map is fitted to its available space without stretching or cropping.

Dotted roads, numbered seals and a small pulsing standard show the company's progress. Reached chapters reveal their existing title, place and tactical briefing in a scrollable side panel. Future seals reveal no briefing, and all browsing is read-only: no chapter jumps, battles, roster changes or save mutations. The return button and Escape lead back to the war council. Runtime checks cover all twelve chapters at three desktop sizes, marker bounds and hit-target separation, actual button navigation, locked selection, and campaign-state isolation. The full menu audit now covers 564 layouts. The illustration was inspected separately; the assembled running interface still needs rendered review.

## Cleaner facial features and a shaped head

`assets/art/face-features-v2.png` replaces the overly realistic facial decal with eight simpler original anime-style eye, brow, nose and mouth sets. Existing iris/feature assignments are retained. The source is copied unchanged, with the selected fresh-generation prompt and rejected reference-preserving edit recorded in `docs/face-features-v2-prompts.json`. Pixel checks confirm transparent gaps, isolated cells and no visible red/yellow mask-edge colors at the actual alpha threshold. The earlier atlas remains available as source history.

A shared original 512-triangle head mesh now narrows at the jaw, broadens at the cheeks and incorporates a small nose. Its width/height and head joint retain the existing hair, ears and helmets. The feature overlay reuses the exact 256 front triangles with a 3 mm forward offset, keeping painted eyes and mouths fitted to the skin rather than intersecting an independently curved patch. Geometry is cached by feature variant. The separate nose primitive is removed, reducing the base roster to 1,773 source meshes; indexed skin geometry remains compatible with the existing joint batches.

Checks cover closed manifold edges, non-degenerate outward faces, feature/skin vertex alignment, atlas UV bounds, every recruit's material binding and all 48 promotion combinations. These remain procedural characters, and the new face/head combination still requires rendered inspection in combat.

## Enemy identity across views

The second enemy map atlas aligns the eight class archetypes with their existing portraits and close-up headgear: short dark hair and half-masks for vanguards, closed plumed knight helms, olive ranger hoods, plum mage hoods, ivory healer veils, mounted steel helmets, bearded corsairs and masked duelists. `assets/art/enemy-units-v2.png` is copied unchanged from the built-in image tool; its exact two-reference edit prompt is in `docs/enemy-identity-prompt.json`. All 96 frames have freshly measured transparent separators and foot pivots. Cavalry uses a slightly smaller constant source scale to stay within the map silhouette envelope.

`data/enemy_looks.json` gives the procedural actors corresponding hair, face variants, cloth and cape colors. Anonymous enemies select these profiles independently of recruit IDs, including the natural brown horse; personal goggles, signature mantles and named mounts stay with the company. Tests compare eight archetypes against 24 deliberate recruit-ID collisions, alongside atlas edges, all animation states/directions and rigid batching. Earlier image revisions remain in the repository as provenance but are excluded from release exports.

## Interface sound and score shutdown

Three original synthesized plucks in `scripts/ui_accents.py` supply a 45 ms cursor tick, 145 ms rising confirmation and 115 ms falling back cue. They use short smooth envelopes, deterministic oscillators and no extracted or sampled game audio. Exported PCM peaks are below .18, with zero endpoints and near-zero DC; listening review is still pending. Regenerating these files does not touch the paired campaign scores.

Common buttons, portrait buttons, route markers and changed keyboard map tiles use a dedicated interface voice at the saved effects volume. Hover and focus share a 70 ms cooldown, accepted presses suppress hover for 120 ms, and duplicate activation within 30 ms stays quiet. Disabled controls and cursor movement clamped at an edge are silent. This voice cannot interrupt an active combat effect. Return controls and supported Escape routes use the descending cue.

Runtime checks exercise actual button signals and cursor movement, mute/volume, priorities and unchanged game/music state. Score shutdown now explicitly stops the current and outgoing crossfade players. Twenty-eight integration suites share a shutdown helper that stops voices and gives the mixer 200 ms of monotonic time to release imported one-shot playback resources before engine exit. An isolated immediate-quit probe reproduced the warning, while the drained probe exited cleanly. This delay is test-only. The foliage batching check now reads the imported texture resource, avoiding a source-image export warning.

## Weapon releases and elemental anticipation

`scripts/release_accents.py` generates seven original deterministic mono PCM effects without touching the paired soundtrack: a light sword stroke, broader axe sweep, short lance thrust, plucked bowstring, ember rush, airy gale and electrical thunder snap. All are 140–340 ms, with smooth zero endpoints, near-zero DC and measured peaks below .39. No extracted game audio is used. Melee cues begin with the stroke; ranged cues wait until the held arrow/spear is released and the projectile starts. The existing hit/guard/critical sounds remain tied to contact.

The three folios also gather their element around the live casting socket during anticipation: warm embers, mint crescents or violet bolts inside a restrained ring. Four additive meshes remain within 36 cm of the socket, follow the actor through critical windup, and fade over 120 ms at the actual release position. No lights or gameplay randomness are added. Skipping anticipation removes the effect without launching a projectile or playing contact audio.

Tests exercise transformed stage parents, all three caster identities in both directions, socket/facing attachment, geometry bounds, release anchoring and actor removal, along with actual counters, misses, all three spells and skip restoration. The effects preserve campaign state and RNG. These are runtime/resource checks; rendered appearance and listening review remain outstanding.

## Open folios and a free casting hand

Casters hold an open original folio in the left palm while the right hand gathers and releases magic. Two angled covers and page blocks, gold corner fittings, a binding and a narrow ribbon replace the closed block book. `scripts/spellbook.gd` creates a shared 128×192 manuscript texture from geometric strokes and a lozenge; it contains no borrowed alphabet or game artwork. The isolated page texture was inspected. Printed page surfaces retain their own material without an expanded silhouette shell.

A bounded reading orientation keeps the book facing upward through locomotion, anticipation, release, recovery and reactions; the down pose releases that orientation while retaining hand attachment. The release pose separates the hands, and magic projectile sockets now come from the free hand. Staff and physical weapon sockets are unchanged.

Nine hundred sampled poses cover all three casters, six promoted variants and the enemy mage in both directions. Checks cover palm attachment, actual printed-face normals, casting-hand clearance, material/texture sharing and batching. Full-roster animated geometry remains equivalent: 1,791 source meshes become 1,012 joint batches, six more batches than before. Elemental anticipation, real exchanges and all 48 promotion looks also pass. The assembled characters still need rendered inspection.

## Open casting hands

The three caster identities, their promoted forms and the enemy mage now have small original bare hands matching their skin colors. A tapered palm, four gently bent fingers and a mirrored thumb replace each oval glove. The two shared meshes each contain 276 triangles after excluding collapsed primitive pole faces; UVs, inverse-transpose normals and closed finger caps remain intact. Their bounds fit within the previous glove envelope. A 1.5 mm silhouette width preserves gaps between the fingers without changing other character outlines.

Both palms face upward during casting and reading, then return to their local rest orientation in the down pose. The folio rises 3 cm within its holder to clear the palm, while the magic socket sits 10 cm above the right palm. Tests check actual book vertices against the palm plane throughout 900 pose samples, mirrored bounds, closed edges, nonzero area, outward winding, finger materials and the live release socket. All other weapon grips retain their existing geometry. Full-roster batching preserves animated geometry at 1,791 source meshes / 1,018 joint batches. These are geometry and runtime checks; the assembled hands still need rendered inspection.

## Dawn title illustration

`assets/art/title-dawn-v1.png` is an original 1536×1024 painted valley at dawn: a torn blue-and-ivory sun standard, a road and river, a distant citadel and small traveling silhouettes. The built-in image tool produced the illustration; it was inspected and copied unchanged. `docs/title-dawn-prompt.json` records the exact prompt and generated source path. No reference-game pixels or symbols are included.

The title, credits and title-origin options/save-transfer screens display the painting with aspect-preserving fill and 3% overscan. A very small slow drift never reveals an empty edge. The title menu narrows to 500 px, keeping the banner visible beside it. The backdrop ignores pointer input and suspends the covered map's visibility and process modes, restoring each original value when its screen exits. Campaign-origin menus retain their existing context.

Tests sample 630 crop positions across the three supported desktop sizes, check banner visibility, hidden-clock suspension and exact scene-state restoration, then use real title buttons to navigate credits, options, save transfer and campaign entry. All 564 menu layouts pass, and the export smoke check requires the title resource. The source illustration is reviewed; assembled-screen visual review remains pending.

## Painted chapter conversation backgrounds

Three original four-panel atlases now provide all twelve locations: Cinderford, Reed Crossing, Greywood, Hallow Abbey, Kingsroad, Glass Harbor, Windscar Pass, Old Aqueduct, Starfall, Reddeep, Crown Approach and the Sun Engine. Each 1536×1024 sheet is copied unchanged, and the four measured 764×508 regions inset each quadrant by two pixels. Atlas textures are cached and clip filtering to their selected region. The earlier original dawn painting served only as a style reference.

The abbey sheet was corrected through the image tool to remove the bell that the story says was taken. A separate original river view removes the barrier chain for chapter two's closing scene; the final closing conversation uses natural dawn instead of the still-active Sun Engine. `data/dialogue_scenery.json` maps chapter/phase to source art. `docs/dialogue-scenery-prompts.json` records all five exact generation/edit prompts and generated paths. The selected assets are `assets/art/dialogue-places-1-v1.png`, `dialogue-places-2-v1.png`, `dialogue-places-3-v1.png` and `dialogue-river-open-v1.png`.

Opening, closing and support conversations select their current location beneath the existing transparent speaker portraits. A lighter 20% shade keeps the scene readable while separating it from the portraits. Aspect-fill preserves proportions. Title and dialogue now share the same visibility/process-state lifecycle, so covered maps pause and restore exactly when each painted screen exits. Backdrops ignore input and never advance gameplay RNG.

Checks cover all twelve locations, 108 background fits, the two closing variants, actual victory-to-closing-to-next-chapter navigation, finale completion, support progression and all 885 dialogue layouts. Export checks require every location and closing asset. Source illustrations were inspected; the assembled running dialogue remains unverified visually.

## Chapter deployment card

Each deployment now opens with an original blue/ivory/gold chapter card over the live battlefield. Chapter number, title and location sit between thin rules and small geometric ornaments in the existing Cormorant typeface. A 200 ms fade in, 800 ms hold and 200 ms fade out lead into the normal player-phase ribbon. The camera and synchronized score continue unchanged.

A full-screen input surface prevents a skip click from becoming a tactical order. Click or Tab dismisses the card, with its own skip state so it cannot skip the following phase ribbon or combat. Deployment keeps commands locked until both announcements finish. Checks cover all twelve chapter names at three desktop sizes, text bounds, automatic completion, pointer/keyboard skip and real deployment/turn ordering without changing campaign state. Assembled appearance remains unverified.

### Idle eyelids

`assets/art/face-features-blink-v1.png` is an unchanged transparent image-generation edit of the current face atlas. Exact prompt/reference/source provenance is in `docs/face-blink-prompt.json`. Both images are 1774×887. The face shader samples the closed variant only within cell V 0.34–0.55, preserving the original brows, nose and mouth, and retains the 0.22 alpha cutoff and toon diffuse response. Individual actors blink for 105 ms at staggered 3.1–4.8-second idle intervals without using gameplay RNG. Hidden actors and local hit-stop suspend those clocks. Geometry, texture isolation and runtime states are tested; final rendered appearance is unverified.

### Finishing a combat exchange

A resolved defeat holds the surviving fighter in a restrained weapon-rest stance for 0.6 seconds (0.28 seconds settling). Sword, axe, lance, bow, folio and staff poses use distinct arm positions; infantry keeps its supporting foot planted and mounted actors retain their seat. The finishing camera moves toward the fighter’s facing side while staying on the established side of the combat axis, with extra distance for mounts. Tab cancels the hold and restores the map. Tested geometry and layout bounds do not replace a rendered animation review.

### Loose hair motion

Existing long back lengths, ponytails, braids and the side braid now retain a dedicated `HairFall` joint beneath the head. Root placement preserves every source transform, and rigid batching remains within that joint. A deterministic critically damped rotation uses restrained style-specific limits (0.06–0.14 radians); cap/bang/face geometry stays on the head. Actual vertices stay within a tested 12 cm displacement envelope. Ten recruits and the two long-haired enemy profiles share this behavior; hit-stop and hidden presentation suspend it. The roster uses 1,791 sources / 1,028 batches, with no measured FPS claim.

### Tactical travel audio

`scripts/travel_accents.py` renders eight original mono 22.05 kHz PCM clips, each 100 ms for a boot or 150 ms for paired hooves. Soft ground, stone and timber combine filtered noise and short resonances. Snow uses a dry burst of fractured grains followed by a softer compression sound. The peak amplitudes range from 0.103 to 0.161, with zero endpoints and negligible DC. Travel cues follow the ground material and use two independent voices seven dB below the Effects setting. Alternate contacts vary pitch by three percent. Cues occur at tile arrival every other movement step and at the final planted stop. During a scheduled snowfall, marked snowdrifts use the two snow sounds and a small blue-white powder puff. [Original snow cues](../build/review/snow-contacts/boot-and-hoof-on-snow.wav).

### Equipped item silhouettes

`data/equipment_looks.json` defines all 24 weapon appearances separately from combat statistics. `equipment_visuals.gd` builds cached closed blade/head meshes and keeps each class’s prior contact reach. The war hammer is blunt and beveled; the hatchet has one blade; narrow swords, broad tempered steel, braced pike lugs, three bow limb profiles, elemental folio covers/ribbons and different staff crowns distinguish the arsenal. Bowstrings use the actual limb height. Thrown spears inherit equipped head width and colors. Source geometry/material fingerprints distinguish all items; 960 pose samples and real javelin playback pass. The later Rally lance and Vigil staff reuse the fitted iron-lance and mend-staff geometry with separate steel/grip/accent palettes, preserving contact reach and revised-model compatibility. Default roster: 1,786 sources / 1,066 joint batches. Final rendered inspection remains outstanding.

### Tactical selection polish

The keyboard cursor is now one flat corner mesh with ivory marks and a dark blue outline, replacing eight shaded blocks. A 2.5% scale pulse stays within the selected tile. Selected-unit rings flatten to 45% of their former tube height and pulse by 4.5%; hidden campaign sprites suspend idle motion. The selected-unit card reuses the combat health gauge at a compact size with ratio-dependent green, amber and red fill, alongside exact HP/ATK values. Existing interaction and layout checks cover the integration; rendered appearance remains unreviewed.

### Named commanders

`assets/portraits/commanders-v1.png` is the unchanged framed revision of twelve original commander portraits. Exact generation/edit prompts and source paths are in `docs/commander-portraits-prompts.json`; `data/commanders.json` records measured atlas regions, eye-focus points, model palettes and original critical calls. The source is 1254×1254, with measured column dividers at 312/626/940 and row dividers at 410/820; four-pixel insets exclude the borders. Named models share their class silhouettes while matching personal cloak/armor/hood colors, plume colors and mage circlets. `assets/ui/commander.svg` is an original vector crown used above the existing class map sprite. Crown hit bounds participate in unit picking. Named identities require the actual enemy commander flag and matching name/class, with class fallbacks for ordinary soldiers and unknown saves. All twelve chapter lookups, model isolation, portrait crops, 36 critical layouts and real critical-call integration pass. Full gameplay rendering remains unreviewed.

### Opponent gaze

A separate `Gaze` joint above the existing `Head` lets procedural combatants look toward their opponent’s live eye position without replacing animated head poses. Pitch is limited to ±0.32 radians and yaw to ±0.45, with smooth settling. Recoil, evasion, defeat and finishing poses relax that offset. Both fighters are bound by weak references at cinematic setup; hidden presentation and hit-stop freeze the controller. Tests cover 384 roster/facing/height/pose samples, moving and deleted targets and real mutual binding. The extra transform adds no mesh batches. Authored models may provide an optional gaze socket; otherwise the adapter returns a point above its impact socket. Rendered animation review remains pending.

### Preparation portrait cards

The council replaces long biography/stat rows with two columns of compact parchment cards. Each leads with its original portrait, name, class, level, HP and equipped weapon icon/name. A blue border and “IN COMPANY” label distinguish deployment; locked recruits retain their join chapter and disabled controls. Support-ready labels remain visible. Full statistics, biography, equipment and supports stay in the dossier. The deployment button restores the same scroll position and keyboard focus after the new grid has laid out. The opaque council shares the painted-screen scene suspension, loaded at runtime to avoid a measured Godot 4.5.1 preload shutdown-retention issue. Interaction, capacity, lifecycle and existing desktop layout checks pass; assembled rendering remains unreviewed.

### Fortified towers

Six authored tower landmarks now use `fortification.gd` instead of plain cylinders and eight box merlons. Seven staggered courses contain small physical joints and restrained stone-color variation; three projecting bands, closed wedge battlements and an inset deck retain a readable fortified silhouette. Each shared mesh has 2,080 triangles and one vertex-color stone material. Map positions and the 1.4 m base footprint are unchanged, and nearby combat backdrops reuse the same geometry at their existing larger scale. Geometry tests inspect actual top intersections to distinguish merlons, open gaps and deck height, as well as all triangle normals/winding and both map/arena bindings. Current map totals: 13,554 source meshes / 616 batches. Rendered review remains outstanding.

### Combat travel footwork

Procedural approach gait now advances by signed distance along the fighter’s facing direction: 1.6 m per infantry cycle and 2.8 m for mounts. Stationary fighters hold the stride; backward reach adjustments reverse it. Infantry hips and legs share the computed supporting-foot height, and pose tweens relinquish those translations during travel. Horse head movement follows its gait phase while the rider retains a seated pose. Approach duration scales with distance at 5 m/s within 0.18–0.65 seconds, and Tab cancels the travel tween before preparation begins. Tests sample actual boot vertices over 2,304 roster/facing/direction steps, stationary behavior, consistent frame subdivision, mounted seating, pose ownership and a real skipped approach with full tactical restoration. This is improved procedural travel; it is not a claim of authored animation or complete horizontal foot locking, and rendered review remains pending.

### Forecast weapon matchups

Small original vector triangles now sit beside forecast weapon names: green/up for advantage and red/down for disadvantage, with text tooltips and separate horizontal space. Neutral pairings and unavailable counters hide the marker. `Rules.forecast()` exposes its existing triangle modifier so presentation does not duplicate matchup logic or change damage/hit calculations. Tests cover all 36 family pairings, both sides, no-counter cases and roster layouts at 1024×640, 1280×720 and 1440×900.

### Tiered town fountain

`fountain.gd` replaces the opening-town stack of cylinders with a lathed lower basin, tapered pedestal and upper bowl. Two inset water disks reuse the existing ripple material with proper planar UV/tangent frames. Four thin crossed-ribbon jets leave the upper bowl and land above the lower water, with moving glints and softened edges in `fountain-flow.gdshader`; depth testing remains active. The shader uses Godot’s documented [fog-disabled mode](https://docs.godotengine.org/en/4.5/tutorials/shaders/shader_reference/spatial_shader.html#render-modes) to keep faded edges clear. All three meshes are cached, total 1,056 triangles and remain inside the existing tile. Map and nearby arena bindings, actual basin/water height intersections, jet bounds and twelve-map batching pass. Current scenery totals: 13,554 sources / 616 batches, plus cloth and atmosphere. Rendered water appearance remains unreviewed.

### Dialogue readiness

The active speaker’s name now sits on a compact blue plate with ivory display lettering and a restrained gold border. A small original diamond appears at the opposite side of the header only when the line has finished typing; its opacity pulses between 0.4 and 0.9. The existing action button shows “Reveal text” during typing and “Continue” afterward, with matching keyboard hints and tooltips. Main refresh/reveal actions update that state immediately; hidden stages suspend the pulse. Actual two-step button behavior, instant-text preference, speaker continuity and all 885 story/support layouts pass. No dialogue text or progression changes.

## Castle gatehouse

The castle arena's old flat wall and freestanding column row are replaced by a closed-mesh arched gatehouse, recessed open iron grille, cornices, battlements and six engaged square buttresses. The 35-meter backdrop remains nine meters behind the combat center; supports leave the central approach clear. Shared masonry has 216 triangles and an actual curved void, with separate wedge-stone arch trim. Ray tests verify the opening, header and piers; grille bounds follow the arch and the entire castle assembly retains its original width. All twelve map and arena batching comparisons pass. This is original procedural architecture; rendered review remains pending.

## Combat travel contacts

Procedural actors emit alternating contact signals at stride extrema, driven by signed ground travel rather than a timer. The existing six original foot/hoof samples play through the separate travel voices at the effects setting minus seven dB. Arena surface selection follows the actual backdrop floor, including wooden harbor decking. Final tween travel is applied before the attack pose takes ownership; stationary counters, hidden actors and non-travel poses emit no extra steps. Imported models retain their animation ownership and may opt into the same contact signal. Forward/reverse and single/multiple-frame strides, real sword exchanges and mounted harbor combat are tested without changing simulation or music. Listening review remains pending.

## Curled combat gloves

`grip_hand.gd` replaces the non-caster oval gloves with original closed palm, finger and thumb surfaces. Four curved digits leave a central longitudinal grip channel, and thumb/palm geometry mirrors by hand. The meshes remain within the former 15 × 17 × 13 cm bounds and attach directly to the existing elbow joints; weapon sockets and reach are unchanged. A separately cached leather surface limits finger outlines to 1.5 mm. Geometry tests cover closed surfaces, outward faces, grip clearance, both handed shapes and roster/enemy wrist attachments through six poses. All 22 weapon appearances and rigid-batch geometry remain valid. The default roster uses 1,786 source meshes / 1,066 joint batches. Rendered review remains pending.

## Portrait-led forecasts and finishing lines

The saved Fates forecast reference was re-inspected for its larger opposed portraits above compact statistics. Poem now stages the existing original transparent recruit dialogue cutouts and enemy portraits above 214-pixel stat cards. Portraits remain outside the name and value rows, below the top HUD, inside their own side's horizontal bounds and clear of the command sidebar. Even at 1024 × 640 they leave over 200 pixels of central battlefield open. Artwork ignores pointer input; all values, matchup arrows and confirmation rules remain unchanged. Tests cover all 24 recruits at three desktop sizes, real retargeting, cinematic concealment/restoration and keyboard controls.

Each recruit also has an original `finish_quote` in `data/characters.json`, grounded in their existing biography. Only a confirmed player survivor receives it, during a 0.95-second skippable finishing stance. Enemy and unknown identities retain the prior name-only 0.60-second finish. All 24 full captions fit the narrowest supported viewport; actual kills, counter kills, surviving exchanges and Tab skips keep their existing outcome and map restoration. No voice recordings are implied. Assembled visual review remains pending.

The forecast's original crossed-blade target cue follows the actual sprite's projected top edge as the map camera moves. It ignores input and hides beneath portraits, cards, the top HUD or outside the playable area; it can reappear after panning and pauses with the cinematic forecast. Portraits start at least 112 pixels below the viewport top, leaving clearance beneath the battle header. All 58 suites passed for the portrait/finishing pass; after this cue and clearance adjustment, forecast, controls and complete presentation flows were rerun before refreshing both exports.

## River-scroll panel ornament

`assets/ui/river-scroll.svg` is an original hand-authored 96-pixel vector tile of curled stems, leaves and a small central diamond. It repeats at 10–12 percent opacity inside the existing blue/red combat-nameplate polygons and forecast header rectangles, behind all text and borders. The standalone two-color sample was inspected; Godot's imported asset contains 1,598 stroke pixels with transparent spacing. Existing HUD and forecast layout suites pass, and no sizes or input regions changed. Texture drawing follows the [Godot 4.5 CanvasItem API](https://docs.godotengine.org/en/4.5/classes/class_canvasitem.html#class-canvasitem-method-draw-colored-polygon). No reference-game pixels are included; assembled game review remains pending.

## Held combat fast-forward

A temporary `combat_playback.gd` overlay owns the presentation clock for one full cinematic, including map-to-arena transitions. Holding Shift doubles the prior clock scale; releasing it restores that scale. A key held on entry is honored, focus loss clears acceleration, and explicit completion or scene cleanup restores the previous value. Tab remains skip, while the map's Space shortcut remains separate. The bottom hint fits all three desktop sizes. Map-only combat never creates the controller.

The already-resolved event sequence, roster state, RNG and restored tactical camera remain identical in normal and accelerated test exchanges. The synchronized calm/Ablaze stream and audio pitch are unchanged. Godot documents that [Engine.time_scale changes animation/timer deltas but does not speed audio playback](https://docs.godotengine.org/en/4.5/classes/class_engine.html#class-engine-property-time-scale). The existing combat presentation uses transforms and tweens, not physics bodies. Tests exercise real input dispatch, focus loss, teardown, a measured faster exchange, a mid-approach Tab skip and the map-only preference. Rendered and listening review remain pending.

## Mounted seat and ground contact

Headless inspection of actual source vertices found the mounted pelvis 18.5 cm above the saddle and the standing hooves 4.5 cm below the arena floor. The horse body and legs now meet the existing rider height: saddle/pelvis contact is exact at rest, and standing hoof minima are at ground level. Rider weapon sockets, reach, camera height and tactical position stay unchanged. The seated legs spread around the mount, and repositioned stirrup steps meet each boot's actual lowest point.

A separate registered Horse root preserves the body, head, tail and leg hierarchy through batching. Ground correction uses the four animated hoof ellipsoids and moves the horse and rider roots together. It runs after pose writes as well as during signed-distance locomotion, so walking-to-attack transitions retain contact. Defeat retains a torso slump while the pelvis is constrained to the saddle and the legs stay seated. The 2,304 roster travel samples include 288 mounted samples; ten mounted poses, including defeat, are sampled through their transitions, with actual hoof, saddle and boot/stirrup checks. Weapon-motion, finishing-camera and complete rig-batching comparisons pass. Counts remain 1,786 sources / 1,066 batches. Rendered animation review remains pending.

## Swept melee trails

`combat_trail.gd` now records the actual weapon edge during the 3D strike. Equipment supplies its furthest blade/head vertex, including each axe/hammer width, and procedural actors transform it through the animated grip. Sword/axe ribbons fade toward their inner edge; lance tips carry a narrow perpendicular stroke so a straight thrust still has visible width. History is capped at twelve samples and 22 triangles; stationary samples and degenerate faces are dropped. The final pose is sampled before a brief fade releases the effect.

Tests exercise all thirteen equipped melee items in both directions, match the sampled tip to actual source vertices, preserve world positions under transformed parents, verify geometry limits and cleanup, and observe the real cinematic beginning the ribbon during its strike. Normal/accelerated exchanges retain their outcomes. Authored rigs can provide optional `trail_inner`/`trail_tip` sockets; missing or coincident endpoints retain the earlier painted contact-accent fallback. Rendered effect review remains pending.

Forecast damage keeps its large numeral and adds a separate small green ×2 badge when the rules grant a follow-up. The badge is absent for an unavailable counter; both elements are centered together inside their damage column.

## Grounded approach dust

Combat foot/hoof contacts create a bounded pair or trio of soft, non-additive billboards. Their origin comes from the animated sole ellipsoid instead of the actor center and survives joint mesh batching. Signed travel determines drift even during retreat. Soft ground uses muted tan, hard ground a fainter gray, and wooden decks no dust. The puffs remain below the knees, retain depth testing, fade over 300 ms and release when the arena hides; no gameplay random stream is used. Effects muting changes audio only. Geometry and a real muted cinematic are tested; rendered appearance remains pending.

## Knight shield silhouette

The heavy-infantry shield now has a clipped upper edge, tapered point and shallow bowed face. A raised metal border surrounds an original diamond and paired river chevrons. Body and trim share 64 cached source triangles and the existing left forearm attachment; both friendly and enemy knights inherit their own clothing/metal palettes. Closed topology, outward normals, actual surface separation, living-pose ground clearance and rig batching are checked. The source silhouette was reviewed as a standalone SVG study, not a gameplay render.

## Archer quivers

The original back quiver now has an open annular lip, tapered leather walls and a recessed floor. Four staggered shafts enter this cavity; each has three small ivory feathers above the opening. A single tilted attachment keeps the container and arrow tails aligned through the body animation. Fine feather outlines use a 1 mm shell. Four cached material meshes replace the prior cylinder and four independent sticks; the roster now totals 1,786 sources / 1,066 joint batches. Actual opening/clearance rays, body topology, archer poses and batching equivalence pass; assembled rendering remains pending.

## Foreground combat framing

The Awakening reference uses strong perspective depth and a prominent foreground fighter. Combat now looks across the engagement axis at about 33 degrees, with a 5.4 m base infantry radius and 7.35 m mounted radius. The vertical composition leaves room for captions and the lower HUD; preparation/contact camera shifts are deliberately small. In the fixed 4 m ranged fixture, a 1.8 m foreground figure occupies 46.4% of view height, while the farther figure occupies 31.3%; the prior foreground result was 30.1%. The lens stays at 46–48 degrees.

The camera audit uses actual SubViewport dimensions and transformed head/boot/hoof bounds: 2,880 layouts across all recruits, both sides, 1.3/4 m gaps, mixed mounts, idle/preparation/critical/impact/recoil poses and three desktop sizes. Heads and soles clear the caption, viewport edges and HUD. Finishing-camera behavior is retained. Projection, transition, recovery and restoration checks pass; rendered camera/art review is still unavailable.

## Tactical readiness and selection

Spent campaign sprites now use cached grayscale frames plus even dimming, rather than retaining colored clothing beneath a tint. Frames are created only when requested, preserve source transparency and crop dimensions, and are discarded when the catalog reloads. Ready units restore the original cached frame immediately. This uses Godot’s [Image.adjust_bcs](https://docs.godotengine.org/en/4.5/classes/class_image.html#class-image-method-adjust-bcs) at zero saturation; source assets remain unchanged.

The selected unit carries a shared flat blue corner mesh inside its tile, below the ivory keyboard cursor and above route overlays. The old raised gold ring and spent check mark are removed from campaign presentation. HP fills and blue/red faction borders stay colored. Pixel, pivot, source-integrity, cache and actual controls/terrain checks pass; the portable sprite workshop retains its independent presentation.

## Layered outdoor ridgelines

Village, road, forest, river and mountain arenas replace the separate ellipsoid hills with three continuous heightfields. Each layer has an original crest profile, a different depth and a slightly cooler palette. Countryside uses smooth hill transitions; mountain profiles use sharper rises. All boundaries taper to the distant ground plane. The nearest relief starts 26 m behind the fighters, beyond the landmarks and approach space.

Six cached source meshes supply the two families; three layers total 2,304 triangles per arena. The distant geometry does not cast shadows into the fighter shadow atlas. Geometry checks cover exact shared seams, opaque restrained colors, normalized upward normals, nondegenerate clockwise faces, distinct skylines and arena placement. All map/arena batching and actual scene transitions pass. A separate SVG profile study was reviewed; this is not a rendered-game review or FPS measurement.

## Quieter combat text

The large top caption is reserved for the confirmed survivor’s finishing line. Routine weapon, damage, miss and healing headlines are removed because those events already have active nameplates, local numbers, health meters and critical cut-ins. The bottom Shift/Tab hint remains available throughout. Live exchange/healing checks keep the action area free of duplicate captions, while finishing checks require the character line to remain visible.

## Fractured stone silhouettes

Three original cached rock forms replace the shared spherical boulder shape. Uneven rings form broad shoulders, smaller upper planes and a buried base; face normals stay faceted. Each closed mesh uses 72 triangles, projects the existing stone material onto its faces, and stays within the former horizontal unit radius and upper envelope. Coordinate-derived variant selection preserves gameplay random state and every existing map/arena transform. Closed-edge, nondegenerate winding, outward normal, UV and batching checks pass. Source/batch counts remain unchanged; rendered review is pending.

## Spoked roadside cart wheels

Village and road carts now have open six-spoke wooden wheels with curved rims and narrow iron tires. Four wheels share one cached 232-triangle mesh and material; their original scale and lateral footprint are retained. Tires meet the cart’s ground plane, while two axles and four small bearings connect the hubs to the bed. Rays verify actual rim/spoke solids and open gaps; transformed-geometry checks verify ground contact and axle support. All map/arena batching checks pass. The cart remains a scenery prop and changes no terrain rules.

## Bowed wooden barrels

The warehouse, cart and roadside barrels now use a twelve-stave bowed profile with a slightly recessed lid and fitted iron hoops. Three cached meshes provide 222 triangles in two shared materials; vertex colors distinguish the wood staves and lid marks. The closed wooden body, physical inset, hoop clearance and original footprint are verified from geometry. Existing placements and scales remain fixed. Replacing seven primitive pieces with three lowers the twelve-map total to 13,554 sources / 616 batches, with all map/arena geometry preserved through batching. This is not a measured frame-rate improvement.

## Continuous pose contact and defeat expressions

Infantry now derives its support height from the currently interpolated thigh/knee rotations after each pose update. It no longer interpolates between endpoint heights independently of the legs. This removes the measured 18 mm floor penetration during hit-to-defeat and 28 mm during the preview's return from defeat. Actual boot geometry is checked through 2,184 transition samples across all 21 infantry recruits; the pelvis and upper legs share the same support offset. Distance-driven travel retains the same constraint.

Defeat holds the existing closed-eyelid atlas instead of reopening the eyes for every non-idle pose. Living reactions and finishing poses remain attentive. Per-actor materials, opaque helmets, hidden suspension and hit-stop behavior are retained; no source image is changed. Rendered animation review remains pending.

## Responsive combat skip

Tab cancels active pose tweens, pauses, projectile flight and healing travel/bloom as soon as the cinematic processes input. Returning to the map retains its short conceal/reveal transition. Hit-stop cancellation restores both actors explicitly; interrupted trails, projectiles, spell gathering and recovery effects release their nodes, and a skipped pre-contact strike produces no later impact. Nine phase-specific integration cases enforce a two-frame response while preserving resolved HP, saves, RNG, score ownership and camera restoration. Headless timing improved from 277–511 ms to 6–8 ms across windup, strike, projectile, hit and defeat; rendered/browser latency remains unmeasured.

## Missed physical projectiles

Arrows and thrown spears retain the original target and flight arc, then carry along their arrival tangent on a resolved miss. Follow-through is capped at 0.9 m and 35% of the original 230 ms flight time, keeping the projectile clear of the dodging figure with a bounded extension to the exchange. The actual leading tip stays on the continued path; both directions and mounted/infantry height differences are checked. Hits and magical projectiles retain their existing trajectories. Skip releases the flight immediately. These geometry and integration checks do not replace rendered review.

## Critical recoil

Confirmed critical damage uses a stronger torso/head recoil and deeper knee bend, while maintaining the live ground or saddle constraint. Cape and loose hair have a stronger bounded response, and the gaze relaxes with the reaction. Guarded hits keep their existing pose and do not acquire a damage hold. The actual cut-in sequence is checked for critical recoil during hit-stop; 2,880 roster head/sole layouts, 2,184 infantry transition samples, mounted seating and authored-model fallback pass. An optional `critical_hit` clip overrides the normal `hit` fallback for imported models. Rendered motion tuning remains pending.

## Combat weapon-matchup markers

The paired combat nameplates reuse the forecast's green upward and red downward weapon-advantage arrows. Each marker sits between the weapon icon and name; neutral pairings and staff healing hide it. The cinematic supplies the existing rules' triangle value for both participants, so counters and follow-ups retain the same relationship without recalculating any outcome. Layout checks cover all recruits at three desktop sizes, with separate space for icon, marker, weapon name and health. Forecast behavior and all 36 weapon pairings remain unchanged.

## Floating tactical result text

The tactical camera reserves horizontal space for the actual 28 px label and vertical space for its complete rising/fading path. This corrects clipping and terrain-card overlap when an action pans back from the opposite board edge. Healing labels use their measured center, including wider amounts. The 4,200 layout cases cover all 140 cells, three window sizes, opposite pan origins and five text forms; real damage, miss, guarded-hit and recovery sequences also verify their full visible lifetime. Movement tracking keeps its existing margins and speed.

## Quick-map evasion

Defenders face incoming attacks, then move 0.14 m sideways on a resolved miss. The short outward movement holds through contact and returns before field control resumes. The presentation offset leaves tile coordinates and terrain height unchanged; final facing persists after sprite refresh. Actual playback and movement checks pass. Rendered motion remains unreviewed.

## Two-stage finishing gestures

Surviving fighters briefly lift or draw back their weapon, then settle into the existing relaxed hold. Sword, axe, lance, bow, book and staff use separate arm silhouettes while the feet or saddle remain supported. The extra movement lasts 220 ms and remains immediately skippable. Imported models play this phase only when an authored `victory_flourish` section exists.

The finishing camera aims 0.5 m higher for lance wielders to keep their raised tips below the caption; other weapons retain the lower composition so staff ends stay above the health panels. Tests now use explicit viewport dimensions and inspect actual weapon vertices in both phases across 288 roster layouts, alongside planted-foot and real cinematic checks. These checks establish geometry and lifecycle behavior; rendered animation review remains pending.

## Fitted Bastion shield ornament

The Bastion promotion widens the existing gold border along the pointed heater-shield outline and keeps its river crest. It replaces the standard trim rather than overlaying a round torus or duplicating gold surfaces. All ornament vertices are supported by the bowed panel; the previous circular trim left 103 of 153 vertices outside it. The replacement retains the base ornament’s 28 triangles, follows the off-hand joint, and passes costume/batching checks for all promoted recruits.

## Readable floating combat results

Damage, missed attacks, guarded hits and recovery text follow their existing rise/pop/fade animation, with a small screen correction when the full outline would leave the shot or overlap the lower health panels. The contact flash and healing bloom remain at the resolved impact position. Correction preserves camera depth, so the text keeps its perspective size.

Bounds come from [Label3D’s generated text geometry](https://docs.godotengine.org/en/4.5/classes/class_label3d.html#class-label3d-method-generate-triangle-mesh), expanded for the outline. The new audit covers 1,440 moving-camera layouts, both sides, mixed mounted/infantry pairs, melee/ranged spacing and three viewport sizes. Only 91 layouts require correction. Actual combat, staff healing and skip tests retain their timing and cleanup. Rendered typography review remains pending.

## Prepared shield guards

A resolved block raises the defender’s guard during attack preparation. The knight’s shield has an independent joint: it turns smoothly toward the opponent instead of inheriting the forearm’s backward tilt, then returns to its resting orientation with the next pose. A lower guard stance keeps the panel in front of the upper body.

Blocked arrows and spears aim at the shield’s bowed surface, and the restrained guard flash appears there. Other defenders keep their normal impact attachment. Authored models can provide a `guard` socket; omission falls back to their configured impact socket. Actual melee and ranged sequences are checked from both sides, including early preparation, contact position, no damage hold, unchanged results and skip cleanup. The additional joint does not increase roster source or batch counts.

## Focused critical expressions

`assets/art/face-features-focus-v1.png` is an original expression variant of the existing eight-face atlas, created with the built-in image-generation tool. The [prompt record](face-focus-prompt.json) includes the exact source, request and output. Both atlases are 1774×887; no raster pixels were modified after generation. The standalone atlas was inspected for stronger brows, matching eye colors, isolated cells and transparency.

Critical preparation selects the focused brow/eye region and retains it through strike or throw. Recovery and reactions restore the ordinary face; defeat still closes the eyes. The shader samples the original nose and mouth throughout. Each fighter owns its expression material. Tests verify transparent seams, iris registration, all 31 visible roster/enemy faces, real cut-in/contact timing, recovery and defeat reset, and hit-stop/visibility behavior. Rendered in-game expression tuning remains pending.

## Formed breastplates and fitted trim

Existing armored outfits replace the open rounded chest shell with an original four-section cuirass. A narrow waist, broad upper chest and central ridge give the plate distinct front facets; upper and lower caps close the 64-triangle form. The existing steel material and personal costume palette remain in use.

Two gold bands are fitted to the plate with a 1.5 mm surface clearance. Their shared 20-triangle mesh uses the same indexed format as the other gold fittings, retaining the existing batch count. Closed-edge, winding, UV, actual surface-ray, ground-clearance, promotion and before/after batching checks pass. The roster now uses 1,786 source meshes and 1,066 joint batches. This remains a procedural art pass; assembled rendering and frame rate are unmeasured.

## Timed facial hit reactions

Normal and critical damage briefly use the existing closed-eyelid artwork for 90 and 140 ms of actor animation time. The longer critical flinch remains synchronized with the stronger body recoil. Local hit-stop freezes both the expression and its timer; repeated hits restart it, while the next active pose restores attentive eyes. Defeat retains its sustained closure. Tests cover all visible faces, real critical contact, repeated reactions, hidden suspension and skipping. No additional raster asset is required.

## Directional quick-map hit recoil

Map-only damage moves the defender 0.08 m away from the attacker, or 0.14 m on a critical hit, then returns within the existing result-cue timing. Misses retain their sideways evasion and blocked hits remain planted. A shared reaction controller cancels prior motion and restores the exact tile before a new reaction or normal movement. Actual playback checks verify peak distance, direction, terrain height, interruption and unchanged simulation.


## Whole-outfit viewer framing

The former fixed camera placed geometry behind the controls or outside the screen in 532 of 2,016 sampled base-roster layouts at 1024×640. The viewer now measures the actual outfit and weapon through its available actions and builds a rotation-safe envelope. Its perspective camera centers that envelope in the remaining space beside the actual control panel, preserving a stable frame while the character turns or replays poses. Resizing the window recomputes the fit; unexpected geometry expansion also enlarges the frame.

The audit covers all 24 recruits and both promotion branches: 72 outfits, thirteen sampled actions, twelve rotations and three viewport sizes, or 33,696 complete mesh-bound layouts. It also checks the real action selector, restoration of the ready face/pose after sampling, closing the viewer, and unchanged roster/RNG. This establishes bounds and interaction behavior, not rendered styling.


## Sword and axe contact at target height

Measured fixed slash poses missed the mounted impact point by up to 0.987 m. Sword and axe strikes now blend their upper arm and forearm toward the resolved target during contact, preserving the existing windup, torso/leg stance, weapon grip and bone lengths. Recovery blends back into its authored follow-through. The solve retains the elbow side and twist, clamps unreachable external targets, and does not move the fighter root or track a dodging defender.

Checks cover all nine sword/axe recruits with every compatible equipped blade or hammer, both directions, infantry/mounted heights and normal/critical preparation: 288 cases with intermediate grounded-weapon and repeated-constraint checks. Four real exchanges additionally verify mounted targets and prepared shields. At very close axe guards the shield meets the solid head a few centimetres inward from its tip; rays against actual weapon triangles confirm contact rather than requiring an impossible folded-arm endpoint. Simulation, saves, RNG, hit stop, misses, counters and recovery retain their existing ownership. Rendered animation review remains pending.


## Release and impact easing

Strike/throw poses now use accelerating quadratic easing through the same duration; hit and critical-hit reactions use a quick cubic ease-out. Normal idle, preparation, guard and recovery transitions retain their existing curves. At the existing 35 ms delay before local hit-stop, the defender's torso now reaches 64.5% of its recoil rather than 19.6%, so the brief freeze holds a more legible reaction. No pause, contact endpoint, audio timing or simulation result is changed. The small camera kick also follows the current attack direction, reversing for counters before its bounded rebound and return to zero.

Pose samples cover all six weapon families and both normal/critical preparations, plus actual pre-hit-stop reaction timing. Existing grounded weapons, height-aware contact, trails, exchange, critical-flinch and skip checks remain required. Rendered motion review remains pending.


## Reins attached to the rider

The old fixed straps ended 36–75 cm away from the free-hand grip across sampled mounted poses. Each horse now has two closed curved leather straps connecting its animated bridle fittings to that hand. Outward curve controls keep the straps around the neck. The 136-triangle mesh follows joint motion, remains outside rigid batching, skips rebuilds when its endpoints are unchanged, and freezes with the actor during hit-stop. It adds no separate outline or shadow pass.

All 1,024 cases cover three recruits and the enemy rider, both facings, sixteen poses sampled through transitions, and both batching modes under a transformed parent. Checks inspect actual mesh closure, normals, bounded geometry, bridle/hand attachment, neck clearance and hit-stop ownership. The full roster now has 1,780 rigid sources / 1,063 joint batches plus three moving rein meshes. Outfit preview bounds refresh when a moving mesh changes. These are geometry/runtime checks; rendered review remains pending.


## Articulated mounted approaches

Each horse now has four lower-leg joints at the existing knee/hock centers. Distance-driven travel folds front and rear lower legs in opposite directions during the returning stride, with a smooth weight ramp into the existing approach transition. Standing, attack, reaction and finishing poses settle these joints back to their original stance. Ground support and footfall origins use the combined hip/knee transform, preserving the rider's seat and stirrup contacts. This remains a procedural gait rather than a claim of full foot-locking animation.

Checks cover actual hoof geometry, both travel directions and facings, all three recruits, gradual entry/settling, frame-subdivision independence, quiet stationary/hidden actors, real approach skipping, reins and complete rigid batching. Reparenting existing lower legs adds articulation without additional meshes or batches: 1,780 rigid sources / 1,063 joint batches plus three dynamic rein meshes. Rendered motion review remains pending.


## Direct outfit inspection

The character viewer now accepts drag rotation and bounded scroll zoom in the area beside the controls. Zooming closer shifts the aim toward the character's face; double-click restores the stable full-outfit fit while retaining the chosen rotation. A compact hint sits below the model area. Existing turn buttons and action selection remain available. Release outside the viewer, a missing held-button state and focus loss all cancel dragging.

The default 33,696 outfit layouts still fit. Another 432 projection cases keep the face visible at both zoom limits across every base/promoted outfit and three sizes. Actual input dispatch covers panel isolation, repeated wheel steps, both zoom limits, drag across the panel, release/focus cleanup and exact fit restoration, preserving roster/RNG. The 564 menu layouts and training return paths also pass. Pointer tests explicitly size the headless Window and send complete wheel press/release pairs. Rendered interaction review remains pending.


## Cape edging and embroidered faction marks

`assets/art/cape-company.svg` and `cape-imperial.svg` are original vector artwork authored directly for Poem. Their diamond motif develops the existing map standards: the company uses an open split mark and curved hem, while imperial capes use a closed mark and angular hem. Both preserve transparent margins and leave most of the fabric unmarked. Their standalone source previews were inspected.

The existing cloth material blends the alpha mask into its painted linen on the cape's outer face. Thread color derives from the recruit's metal palette, darkening on ivory fabric and lightening on dark fabric. The lining retains its base fabric. The artwork moves with the existing cape UVs and deformation, adds no geometry or rendering pass, and uses mipmaps for perspective views. Shared body materials remain unmarked.

Checks cover 24 base recruits, all 48 promoted outfits, eight enemy classes, contrasting thread, sparse transparent source masks, mipmaps, per-actor cloth/outline ownership and preserved rigid geometry. Counts remain 1,780 rigid sources / 1,063 batches plus three dynamic rein meshes. Current assembled character rendering remains unverified.

Lyra’s revised Vanguard outfit carries two details from her company portrait into combat. A navy stand collar rises above her ivory mantle, with an opening beneath the chin and gold piping along the folded edge. The gold clasp carries the company’s split diamond. Both details follow the upper spine. The piping shares the existing gold batch, and the collar and clasp inlay share one additional navy batch.


## Estoc thrust preparation

The equipped estoc uses a low, point-first preparation and a short release into the existing height-aware contact solve. Its critical preparation draws the blade farther back and turns the torso before release. Broad swords retain their overhead cuts; weapon identity selects the motion from the appearance catalog without changing combat rules. The wrist points the actual blade at its target during preparation and recovery. Authored model animations retain ownership.

Checks cover every sword recruit on both sides against infantry and rider heights, normal/critical preparations, forward blade alignment through the release, bounded travel, grounded geometry and unstretched joints. Six actual sword/estoc/axe exchanges cover riders and prepared shields with unchanged saves/RNG. Rendered motion review remains pending.


## Portrait-specific hair fronts

Twenty-one recruits now select swept, parted, tousled, cropped or receding fronts from their appearance profiles, following the existing original portrait sheets. Seven smoothed, tapered locks form each front; the receding version moves its scalp cap to the back of the head. Bald and curly styles retain their separate silhouettes, and braids, ponytails and loose lengths retain their motion ownership. Isolated geometry silhouettes were inspected from the front and an oblique angle.

Three shared strand shades replace five near-duplicate shades in the fronts, preserving the same 1,780 rigid source meshes while reducing the full roster to 1,021 joint batches, plus three dynamic rein meshes. Head checks cover nondegenerate strand triangles, eye clearance, five distinct deterministic shapes and every recruit binding. Hair motion, batching equivalence, promotion outfits and full-mesh viewer bounds remain required. Assembled character rendering remains unreviewed.

Lyra’s portrait braid uses three tapered strands that weave from the crown past her left temple. The ends sit inside her existing hair cap. The braid follows the head and leaves the loose hair’s motion independent. It uses one mesh and one material in both combat model sets.


## Individual jaw and nose profiles

Recruit appearance profiles now select one of four original head meshes: tapered, soft, angular or broad. Three lower-face rings vary the chin and jaw, with a smaller or stronger integrated nose. Scalp, ears, overall height, feature-cell layout and attachment points stay shared. Each of the eight expression variants uses the selected head's exact front triangles at the existing 3 mm offset, giving 32 cached fitted feature meshes. Unknown profiles and ordinary enemies use the original tapered shape.

Standalone head geometry was inspected from front and oblique views. Tests cover closed topology, outward normals, nondegenerate faces, distinct geometry, fitted expression vertices and UV isolation for all four shapes and 32 feature combinations, plus every recruit's actual mesh binding. Facial-state, cut-in, rigid batching and outfit checks cover their existing behavior. No roster mesh count or rendering pass is added; assembled facial appearance remains unreviewed.

The sculpted skin now has soft brow and jaw shadows, warmer cheeks and a small highlight along the nose. The depth mask confines those changes to the front of the head. Both combat model sets retain each recruit’s skin palette, fitted expressions and defeat fade. The face uses one separate material batch per actor, with the existing mesh and texture coordinates.

Oren’s short beard follows the jawline from his portrait. It uses the same head material, with a soft edge around the mouth and fine grain that fades at a distance. Both model sets keep his original expression decals and the same head geometry.


## Clouded arena skies

An original procedural layer gives the arena an open, cloud-filled backdrop. It samples broad cloud banks and thin wisps directly on the dome. Both fade gradually at the horizon and meet at the longitude seam and zenith. Forest and mountain use cooler palettes, Starfall has its own night cover, and engine and furnace interiors hide the layer. [Fates combat reference](https://www.legendra.com/media/screenshots/3ds/fire_emblem_if/fire_emblem_if_screen_10.jpg)

The cached 1024 × 512 cover uses the existing Godot sky material. Chapter lighting saves and restores its tint and opacity alongside fog and sunlight. Checks cover deterministic generation, texture reuse, coverage, seam and pole continuity, the softness of the horizon during close combat, and chapter palette restoration. [Godot sky material](https://docs.godotengine.org/en/4.5/classes/class_proceduralskymaterial.html#class-proceduralskymaterial-property-sky-cover)


## Beards that frame the mouth

The former oval beard blocked all three sampled mouth rays for Dax, Galen and Hale. Original closed beard shells now frame a real mouth opening beneath the nose, with raised cheek/chin relief and separate full/long lower silhouettes. Galen uses the longer shape from his portrait; the other recruits and generic bearded enemies use the full shape. Each replaces the prior single mesh at the same head attachment, preserving palette, animation and batching.

Standalone shell silhouettes were inspected. Checks cover all 120 triangles per variant, closed consistently oriented edges, lip/nose clearance through actual geometry, shared caches, default fallback and real recruit attachments after outline processing. Full-roster counts remain 1,780 rigid sources / 1,021 joint batches plus three dynamic rein meshes. Assembled face rendering remains unreviewed.


## Infantry approach blending

Beginning an infantry approach previously replaced the current leg angles immediately; a sampled critical-preparation-to-travel transition jumped the hip by 0.775 radians before any travel occurred. Infantry now capture their current hip/knee angles and ease into the distance-driven stride over the existing 200 ms approach preparation. Weapon poses regain ownership through their existing transitions. This changes neither travel duration nor the signed-distance gait/contact schedule.

Checks cover every infantry recruit's exact first-frame stance, gradual entry, complete stride ownership, grounded boot geometry throughout entry and stopping, stationary/reverse movement, frame subdivision and real approach interruption. This is transition smoothing, not horizontal foot locking or authored motion capture. Rendered motion review remains pending.


## Point-by-point combat health pips

The combat health display now separates ordinary HP totals into individual beveled pips, informed by the segmented meters in the Fates reference linked above. When a larger total would make pips narrower than roughly four pixels, contiguous integer HP ranges share a segment. A tiny final remainder merges with its preceding group. The numeric readout, faction colors, delayed gold damage trail and existing animation durations retain their behavior.

Checks cover eight HP totals from 1 to the 999 save cap at four meter widths, full/empty/partial fills, contiguous HP coverage, exact animated and delayed values, bounded segment counts and non-overlapping geometry. The 24-recruit HUD layouts, interrupted damage, real combat and healing checks pass. An isolated vector study of the pips was inspected at full, partial and grouped totals; assembled HUD review remains pending.


## Estoc point trail

The estoc's short thrust now leaves a narrow 3.2 cm ribbon centered on its actual tip, perpendicular to the blade. This matches its new point-first motion instead of carrying a broad sword's lengthwise sweep; spears retain their 5 cm tip ribbon. All 26 equipped/facing trail cases check transformed endpoints, exact tip/width alignment, nondegenerate bounded geometry and cleanup. Real cut and thrust exchanges preserve resolved state and own one trail each. Rendered effect review remains pending.


## Tapered infantry boots

Infantry now wear an original closed leather boot with a tapered toe, defined flat sole and narrower ankle collar, replacing the oval foot primitive. The shared 80-triangle mesh retains the same overall footwear bounds and existing material/joint attachment. Riders retain their established stirrup-fitted footwear.

Infantry ground support and dust origins now use the actual cached boot vertices under the current leg transforms. This keeps the flat soles on the arena floor through movement and combat instead of treating them as the former ellipsoid. Checks cover closed oriented topology, outward lighting normals, exact support points across pose angles, actual visible-geometry binding, all roster movement/pose samples and preserved rider contacts. The infantry camera aim rises by 5 cm to retain head/caption clearance with the flat sole support; the closer foreground framing stays in place. An isolated front/side mesh study was inspected. Rendered character review remains pending.


## Restrained combat mouths

`assets/art/face-features-serious-v1.png` is an original edit of the existing eight-face atlas made with the built-in image-generation tool. The exact input, output and prompt are recorded in `docs/face-mouth-prompt.json`. Generated pixels and alpha are stored unchanged in the versioned output; the 1774 × 887 canvas retains all eight mouth centers within three pixels of the original fit. The output was inspected separately from the game.

The face shader selects only the lower mouth region for active combat poses or an idle fighter watching a live opponent. Focused critical eyes and hit-flinch eyelids remain independent, and the nose stays on the original texture. Victory/flourish restore the relaxed mouth; casual previews return to it when a weak opponent reference expires. Authored model materials retain their own expression ownership. Pixel registration, alpha isolation, all visible recruit/enemy faces, lifecycle and real critical-contact checks cover the change. Assembled expression review remains pending.


## Elemental contact silhouettes

Confirmed spell damage adds one original spatial mesh at the recipient's floor: seven tapering tongues for Ember (189 triangles), three rising helical ribbons for Gale (186), or a crossed, branched vertical Thunder discharge (38). Their palettes match the existing gathering and flight. Shapes are cached, additive, depth-tested and unshadowed, with no additional lights. Infantry and mounted contact height controls their vertical extent; a 0.46-second growth/fade ends independently of the readable damage number. Misses, guards and unknown spell IDs omit the burst.

The isolated mesh silhouettes were inspected as a static vector study. Checks cover 306 normal/critical animation samples, finite nondegenerate geometry, floor clearance under transformed parents, bounded opacity without repeated flashes, event gating, actual three-folio exchanges and skip cleanup. Combat numbers retain their layout checks and simulation/RNG ownership is unchanged. Rendered in-game effect tuning remains pending.


## Elemental contact audio

`scripts/impact_accents.py` synthesizes three original 22,050 Hz mono contact cues: Ember's short low-pressure onset and crackle (0.42 s), Gale's filtered gust and falling resonant edge (0.38 s), and Thunder's single electrical crack with a short inharmonic body (0.48 s). Source peaks are 0.426, 0.388 and 0.539; RMS levels are 0.057, 0.046 and 0.037. Each waveform removes DC and fades to zero without normalizing away their different levels. No samples or motifs from the reference games are used.

Actual equipped folios select these cues at confirmed damaging contact in both arena and compact map feedback. Critical spells layer the existing critical accent; zero damage uses Guard and misses do not play a damage impact. Decoder tests measure headroom, duration and silence, while actual normal/critical/guard/miss exchanges preserve results, saves and RNG. The existing three paired calm/Ablaze themes retain their sample-aligned clocks and effect volume settings. These are synthesis/runtime checks; listening review remains pending.


## Shaped enemy knight helmet

Enemy knights replace the oval helmet/flat face bars with three original cached meshes: a hollow faceted shell (516 triangles), recessed dark eye-slit lining (8), and a closed fitted nasal strip (68). The shell has a narrower jaw, raised crown and actual opening through its front; the dark liner stays behind that opening without an outline pass. Segmented trim follows the front surface, with its back maintaining approximately 1 mm of clearance. The existing animated head attachment, red/commander crest and anonymous closed-helmet identity remain in place.

An isolated depth-tested software mesh study was inspected from three angles. Checks cover closed oriented metal topology, nondegenerate faces/normals, front/back ray intersections, trim clearance and actual animated enemy binding. Full roster batching, all commander appearances, face states and 2,880 combat camera layouts pass. The player roster remains 1,780 rigid sources / 1,021 batches plus three moving reins; rendered in-game helmet review remains pending.


## Closed fitted shoulder armor

Existing armored Vanguard, Knight and Rider outfits now use capped shoulder plates rather than open sleeves. Four cached variants cover mirrored light/heavy forms: a raised crown and an outer edge dropping 6.5 cm below the inner edge, with a fitted narrow gold rim. Each plate has 96 triangles and its rim 24; the two pieces replace the prior shoulder shell and cylindrical band one-for-one. Cloth sleeves and promotion layers retain their own silhouettes.

An isolated three-angle mesh study was inspected. Checks verify closed outward topology, exact left/right mirroring, actual rim-to-plate clearance, player/enemy bindings, the existing shoulder attachments and posed ground clearance. All 48 promotion looks, 33,696 outfit-viewer layouts, 2,880 combat camera layouts and full rigid batching pass. The roster remains 1,780 rigid source meshes / 1,021 batches plus three moving reins. Rendered in-game armor review remains pending.


## Continuous combat exit and nameplate handoff

The map return now begins from the actual close tactical view captured over the engaged units before entering the arena. A 0.25-second eased pullback restores the player's exact transform, orthographic size, horizontal/vertical offsets and lens, along with the navigation zoom target. Previously only size animated after position/rotation had already jumped back to the old map center, so the tight return could show a different tile. Navigation owns and can cancel the complete return tween.

Opposing nameplates now enter inward by 36 pixels with a 0.18-second fade and dismiss outward during the existing 0.12-second concealment. No extra wait is added. Layout recomputes around the current animation progress when resized; HP, portrait state and simulation remain separate. Checks cover the actual pair-centered handoff, panned/offset view round trips, cancellation, incoming/dismissing HUD interruption, in-flight resize, healing, real attacks and all existing fast-forward/skip cleanup. Rendered motion tuning remains pending.


## Continuous luminous spell flight

Magic flight replaces six opaque trailing spheres with one crossed ribbon wake, sampled from the existing analytic flight path. Its center fades along the last 28% of travel, with transparent side edges and a tapered end; each update uses at most 64 triangles in one surface. The distinct flame core, wind crescents and electrical forks now use additive materials, with a small camera-facing radial halo. All flight glow meshes omit shadows. Spherical core backfaces are culled to avoid doubling their brightness. Including the halo, each spell uses four fewer mesh instances than before.

Projectile roots preserve authored world dimensions beneath rotated/scaled parents; physical shafts and tips retain their actual launch/contact positions. Checks cover 64 elemental path samples, vertical and mounted-height flights, actual triangle/alpha bounds, halo definition, no tail ahead of the projectile, physical miss overflight, real folio exchanges and skip cleanup. An isolated software additive study was inspected using the actual gradient snapshot. This is not an in-game frame: headless generated-texture readback can be null after early material binding, so the study reads the immutable gradient before binding and does not substitute an opaque fallback. Rendered motion and brightness tuning remain pending.

### Grounded elemental preparation

The free-hand gathering now has an original companion seal on the caster's floor: a fine double ring, central company diamond and distinct flame, wind or thunder marks. Each element shares one immutable soft-edged mesh (516 / 544 / 552 triangles) with an owned additive material. The 1.4 m footprint grows into place with anticipation, stays horizontal beneath transformed actors and expands slightly as release fades it over the existing 120 ms. It respects depth, adds no light or shadow, and does not change windup timing.

An isolated top/oblique geometry study was inspected. Checks cover all magic recruits, both facings, three poses, strength samples, transformed hand/floor attachment, release anchoring, bounded geometry and real cinematic/skip cleanup. The game RNG, spell outcomes and paired score remain separate. Assembled effect review remains pending.

### Pale growth panels and personal reactions

The reward card now uses pale cream stat rows, dark ink, a navy scrollwork heading and teal gain badges, informed by the readable light-panel/dark-nameplate contrast in Awakening's level-up interface. The existing dialogue portrait remains beside the actual resolved values; unchanged stats retain a quiet dash. The small XP-only card shares the same colors without expanding into a level-up screen. A 160 ms upward fade settles the card independently of the XP count and sequential gain reveal.

Each of the 24 recruits has an original `growth_quote` in the character profile. A real level increase shows that line beneath the stats and allows three seconds before automatic dismissal, with immediate Continue/keyboard dismissal retained. Ordinary XP keeps its earlier 800 ms hold. Checks cover all 144 roster/viewport/reward layouts, text fit, both entrance and reveal cancellation, resized entry, level caps, multi-level gains, real progression and unchanged roster/RNG. Colors were checked for at least 4.5:1 text contrast on their stat/background surfaces. This is runtime/layout verification; assembled visual review remains pending.

### Articulated soles and forged knee guards

Infantry boots now attach to a separate ankle joint at the existing shin endpoint. The ankle compensates for hip/knee rotation, keeping the actual sole plane level while the existing support calculation places the lowest foot on the floor. Joint lengths, stride distance, attack poses and mounted stirrup bindings are retained. This improves foot orientation; it does not add horizontal foot locking.

A shared closed 104-triangle knee shell replaces each spherical cover. Its width follows a curved front with a shallow central ridge, tapered lower point, inner surface and closed rim. An isolated leg study exposed intersections in the initial flat fan; the final segmented shell clears the underlying trouser, collar and greave at 360 sampled rays across three rigs and four poses. Closed topology, lighting normals, actual sole planes, all roster motion/stance samples, equipped blade contacts and combat-camera layouts are checked. Rigid source count remains 1,780; ankle articulation changes joint batches from 1,021 to 1,057, plus the three existing moving reins. Assembled animation review remains pending.

### Terrain emblems and reward-button contrast

Nine original vector emblems identify plain, path, bridge, forest, hill, stronghold, sanctuary, blocked ground and water beside the terrain heading. Their muted ink, metal, green and water colors match the existing weapon-icon treatment. The readout still derives movement, cover, avoidance and healing from the rules, and its icon ignores pointer input. The standalone symbols were inspected at large and 24-pixel sizes; actual inspection across all twelve chapters selects the matching imported asset and keeps the name unobstructed.

The reward Continue button now explicitly owns its light text colors, correcting a dark-on-dark combination inherited from the surrounding paper theme. Normal, hover, pressed and keyboard-focused states measure 9.53:1, 6.76:1, 11.86:1 and 9.53:1 contrast in the real reward UI. A transparent focus outline preserves the button fill; layout, rollover and immediate dismissal checks pass.

### Distance-driven planted infantry strides

Infantry travel now solves the existing 36 cm thigh and 38 cm shin against two alternating foot paths. During stance, a foot moves backward relative to the body at exactly the body's signed ground speed, keeping the supporting sole fixed in world space. The returning foot follows a raised path; pelvis height follows the supporting leg without stretching either segment. The 200 ms entry blend and weapon-pose handoff remain separate. Robed casters use a shorter 1.2 m cycle and lower lift; other infantry retain a 1.6 m cycle. This keeps every tested robe hem more than 1 cm clear of the ground instead of lowering it through the floor.

The approach tween now updates locomotion immediately after writing the actor's position. [Godot processes tweens after node `_process`](https://docs.godotengine.org/en/4.5/classes/class_tween.html), so relying only on the actor callback would otherwise leave the limbs one frame behind an accelerating body. Checks measure 3,552 world-plant samples under both facings, forward/reverse travel, actor and parent scales, plus all-mesh clearance through 2,800 samples across 70 base/promoted/enemy infantry outfits. Actual cinematic frames verify the same planting and current root position after the tween; maximum sampled drift is below 0.01 mm. Existing movement contacts, visibility, entry/stop transitions, Tab skipping, mounted gait, saved outcomes and RNG retain their checks. These are geometry/runtime measurements; rendered motion tuning remains pending.

### Running counterbalance

Melee infantry now lean slightly forward, turn their shoulders with the signed stride and swing the free arm opposite its leg. Shield carriers use a smaller swing. The torso and arm capture their current rotations for the same 200 ms entry blend, then weapon preparation reclaims those joints. Bow, folio/staff and seated poses keep their existing hand constraints. Movement distance drives the motion, so a stationary actor does not pump its arms in place.

Checks cover all recruits, exact first-frame continuity, gradual entry, bounded torso/arm travel, protected shield motion, stationary and weapon-pose ownership, full outfit clearance, the actual planted approach, rigid batching and all existing playback skips. Mesh and batch counts are unchanged. Rendered motion review remains pending.

### Defeat exit during the finishing shot

After the existing 300 ms fall, a defeated fighter fades over 320 ms while the survivor starts the finishing pose and the camera reframes. The held victory line keeps its existing timing. Infantry, rider, horse, weapon, face, cape and outlines share the exit; the roster viewer's Down pose remains visible for inspection.

The defeated actor receives private material copies, including every outline pass. Face and cloth controllers bind to those copies. Only the fading actor uses cached coverage variants of the three known character shaders; ordinary actors retain their original opaque shaders. Standard skin/metal materials use alpha blending during the fade. Authored cutout/hash surfaces use the same temporary blended path with their original alpha textures; existing blended/depth-prepass surfaces retain their mode. An unknown authored shader keeps its fall appearance until the common hide endpoint. This avoids the engine's Forward+-only geometry transparency property and the [missing GLES alpha-hash implementation](https://github.com/godotengine/godot/issues/103094) in the Compatibility browser renderer. [Godot geometry transparency](https://docs.godotengine.org/en/4.5/classes/class_geometryinstance3d.html#class-geometryinstance3d-property-transparency), [material transparency modes](https://docs.godotengine.org/en/4.5/classes/class_basematerial3d.html#enum-basematerial3d-transparency).

The new default `combat_defeat` suite checks 120 roster/material samples, shared-cache isolation, active face/cape bindings, imported surface slots, transparent multipliers and immediate cancellation. Real finish checks cover normal kills, counters, mounted defeat, interrupted flourish/hold, simulation invariance and map restoration. The default suite count is 67. Rendered fade quality and first-use shader timing remain unmeasured while browser access is unavailable.

### Resolve the field at the combat handoff

Enemy turns now keep the pre-exchange tactical figures until their resolved attack is presented. Previously, rebuilding the field immediately after applying the AI plan could remove a defeated target before a quick-map hit, or before the arena zoom. The surviving attacker already reaches its chosen tile through the movement animation.

Full cinematics now rebuild map sprites and health bars behind the return veil, before revealing the field and before any XP card. This removes defeated figures at the return instead of leaving them standing through the reward, and updates damage, healing and spent tint together. The simulation still resolves combat exactly once. The new `map_exchange` suite observes normal/counter defeats, surviving damage, healing, skipping, real enemy turns and counterattack rewards at these handoffs; the default count is 68.

### Cavalry skull and fitted bridle

The lowered muzzle and compact head silhouette in this [Awakening cavalry reference](https://www.gamerguides.com/fire-emblem-awakening/guide/class-list/basic-classes/cavalier) informed an original tapered horse skull and muzzle. The two closed regions use 160 and 96 triangles, replacing overlapping ovals. Shorter ears and a lowered forelock follow the new shape. The head rests 0.4 radians downward; its existing breathing/travel movement now adds to that rest angle instead of replacing it.

A closed 184-triangle bridle follows the actual faceted head surface, with a complete noseband and two cheek straps. It replaces three floating rectangular strips while retaining the bit and animated rein attachments. The original three recruit coat palettes and enemy coat are unchanged. The isolated head geometry was inspected from front, oblique and side views; assembled-game rendering remains pending.

The new `mount_visuals` suite checks topology/outward volume, 166 actual strap-clearance rays, retained eye placement and 224 live head-posture samples. Existing rein, locomotion and batching checks pass. The default suite count is 69; roster geometry now uses 1,774 rigid source meshes / 1,057 joint batches plus three dynamic reins.

### Facing the map-to-arena exchange

Both tactical sprites now turn toward the exchange before the map-to-arena zoom. Survivors keep that direction when the field returns, including healing and skipped combat. The four cardinal facings are checked at the actual hide/reveal boundary, including the raised bridge approach, without changing coordinates or simulation state.

### Quick-map defeat exit

Confirmed lethal quick-map hits now retain the reaction briefly, then fade the sprite, health bar, commander insignia and soft contact shadow together over 180 ms. The 40 ms onset delay and fade fit inside the existing 240 ms damage-number animation; no extra combat wait is added. Selection brackets clear immediately. Only the departing sprite switches from alpha-cutout to translucent coverage, and only its shadow material is cloned. Ordinary map figures retain their prior rendering path.

`map_exchange` checks all 24 recruits and a commander, animation/opacity ownership, shared-shadow isolation, repeated notifications, teardown during an exit and actual enemy kills/counter-kills. Existing map camera, recruit art and preference checks pass. Rendered blending quality remains pending.

### Planted cavalry steps

Mounted approaches now alternate diagonal support pairs with a two-segment leg solve. Each grounded hoof moves backward through local space at the horse's forward rate; the other pair lifts through a curved return. Separate ankle joints keep hoof soles level, and the existing support calculation carries the body, saddle, rider and stirrups together. Signed ground distance and transformed scale determine stride progress, so stationary or reversed motion does not pump the legs.

The new `mount_stride` suite checks 8,936 consecutive transformed/reversed support samples (maximum measured drift 0.092 mm), ten full cavalry outfits and eight planted contacts in a real cinematic. Existing 2,304 roster travel samples, 2,184 infantry transitions, 1,024 rein poses, preview framing, finishing shots, skip cleanup and travel audio pass. An isolated eight-frame horse geometry study was inspected; assembled animation review remains pending. The default runner now has 70 suites, with unchanged 1,774 rigid sources / 1,057 joint batches plus three dynamic reins.

### Continuous arena entrance

The arena camera now continues a restrained inward/downward move through the existing 220 ms reveal, then settles into the exact wide combat composition. Previously it held still as the veil opened. Focus, lens, framing axis, reveal duration and the phase-aligned music handoff are retained. This extends the continuous zoom direction described in the [Awakening reference](https://www.nintendolife.com/news/2012/10/first_impressions_fire_emblem_awakening), using original camera choreography rather than a claim to duplicate its animation.

An additional 2,880 head/sole projection samples cover the full entrance for all recruits, both sides, mixed mounts and three sizes. Five real defeat/counter/survival/heal/skip exchanges confirm camera movement during reveal and exact tactical restoration. Existing acceleration, cancellation and healing checks pass. Rendered timing review remains pending.

### Shaped cavalry body and neck

Two original closed profile meshes replace the mount's oval torso and upright oval neck. The 256-triangle torso defines the chest, withers, raised belly and haunches; the 160-triangle neck slopes toward the existing head. Mane roots now follow its actual back edge. Saddle, stirrup, leg, head and rein attachment positions are retained, as are the four coat palettes.

An isolated standing/travel study was inspected from front, oblique, side and rear. Topology/winding, complete outfits, world-planted hooves, saddle contact and 1,024 rein-pose checks pass; rein clearance now measures the actual faceted neck instead of the old ellipsoid. All 72 outfit previews, sixteen promotion profiles and defeat-material ownership still pass. Source/batch totals remain 1,774 / 1,057 plus three dynamic reins. Assembled rendering remains unreviewed.

### Arena forecast strip

Combat nameplates now retain damage, hit and critical odds in a compact pale strip beneath each name, informed by the paper-stat/dark-nameplate separation in the inspected Awakening/Fates interfaces. Damage includes the follow-up multiplier; unavailable counters show dashes and effective damage uses dark red ink. The row replaces the class subtitle during attacks, keeping the existing portrait, plate height and arena clearance. Healing retains the class subtitle.

Rules captures both forecasts and HP maxima before any strike, support gain or level-up, then includes that snapshot with the resolved exchange. This prevents the arena from displaying newly gained power or maximum HP before the reward screen. The snapshot does not consume randomness or alter results. All 24 recruits at three sizes fit complete three-digit doubled damage and percentages, and every stat foreground exceeds 4.5:1 contrast on parchment. Real level-up exchanges retain their captured odds/maxima; out-of-range counter states, 525 rules assertions, AI checks, all sixty automated chapter victories, progression and playback pass. Rendered layout review remains pending.

### Repeatable outfit actions

The outfit viewer's action playback now returns through a meaningful starting pose. Attack, cast and throw previews use their preparation; recovery previews include the preceding strike; reactions and finishing poses return through ready. Previously Play again merely reapplied the held endpoint and could show no movement. A single controller cancels queued poses when the selection changes or the viewer closes.

Actual selection/replay, rapid replacement and close-during-playback pass for infantry, cavalry and staff users. The authored-animation adapter also replays its clip sections and cancels replacement actions correctly. All 72 outfit bounds, 564 menu layouts and promotion preview flows remain checked without changing progression.

### Commander headroom through close shots

The framing audit now includes all eight ordinary enemy classes and all twelve chapter commanders, with five bounded gaze orientations per pose. It exposed helmet crests entering the caption area during ranged windup/impact shots. The camera now budgets for the taller silhouettes and retains the wide shot's 48-degree lens through preparation/contact, while keeping the small inward movement and directional focus shift.

All 5,280 recruit/enemy/commander head-and-sole layouts and 5,280 entrance layouts pass at three sizes, including mixed cavalry. Combat text remains bounded across 1,440 moving-shot layouts; real playback, skip, healing and field-return cases pass. This verifies projection clearance rather than rendered composition.

### Class-specific cloak cuts

Five original cached cuts now distinguish the company silhouettes: the existing full cloak for vanguards and casters, cropped mantles for knights/corsairs, a left-shoulder half-cloak for rangers, forked tails for duelists and a shorter riding cloak. Class defaults support an optional `appearance.cape_cut` override. Each cut keeps the original 72-triangle budget, shoulder attachment, full embroidery UVs and bounded cloth/outline motion.

The previous full cloak covered 192 of 384 sampled quiver-body vertex rays from behind. The ranger half-cloak covers none; all nine base/promoted ranger outfits retain more than 25 mm of lateral clearance to the actual quiver parts, including cloth motion and outline allowance. An isolated five-cut geometry study was inspected. Motion, hit-stop, faction/thread ownership, all 72 viewer outfits, sixteen promotion profiles, batching and defeat-material isolation pass. Roster totals remain 1,774 sources / 1,057 batches plus three dynamic reins. Rendered in-game review is pending.

### Elbow armor and sleeve continuity

A shared original 120-triangle closed guard replaces spherical metal elbow covers on armored outfits. Its tapered cup has a rear point and lateral wings, with explicit flat normals retaining the forged silhouette. Unarmored outfits instead continue their existing cloth color across the joint. Animation joints, forearm lengths, hand and weapon sockets are unchanged.

An isolated arm comparison was inspected. Closed topology, outward normals, UV bounds, all roster armor/cloth bindings, 288 equipped slash contacts, actual exchanges, locomotion, 72 outfit previews, promotions and private defeat materials pass focused checks. Rigid roster totals become 1,774 sources / 1,073 batches plus three dynamic reins. This verifies geometry and behavior; in-game material appearance still needs rendered review.

## Wang variation for natural ground

Following the user-linked [Wang tile explanation](https://www.spritecook.ai/blog/wang-tiles-explained), the requested 2026-11-04 trial derives sixteen grass tiles and sixteen earth tiles from the existing original [ground painting](../assets/art/terrain-atlas.png). The [generator](../scripts/generate_wang.py) uses quiet shared edge strips, independent centers and minimum-error quilting cuts. It records the source hash and layout in [atlas metadata](../assets/art/terrain-wang.json). Regeneration needs Python, NumPy and Pillow; the game loads only the generated PNG.

Position-hashed shared edges select stable variants without consuming campaign randomness. Natural ground and banks retain the chapter control weights; cobble and slate retain their original sampling because quilting cut through their large stones in the first study. Four existing surface samples become two Wang samples and two original samples. Explicit gradients and eight-pixel reflected gutters bound mip footprints; no geometry is added.

The [texture comparison](previews/wang-ground-comparison.png) samples the old mirror rule and new tiles over the same area. It is a texture study, not a rendered-game capture. Seam, gutter, reproducibility, chapter bindings and existing terrain/batching checks cover the change; assembled shader appearance and browser performance remain unverified. Run `python3 -m unittest discover -s tests -p test_wang.py -v` for the atlas checks.


### Casualty portrait cards

All 24 recruits now have original lines for being downed, withdrawing and permanent loss. A quiet parchment card uses the existing portrait, a restrained outcome heading and a short line after map return. It occupies the space left of the tactical sidebar and above the command strip at 1024×640, 1280×720 and 1440×900. Click or Tab dismisses it; it also clears automatically. Lyra retains the retreat outcome used by the campaign reset rule.

The initial wrapped label inherited an oversized minimum height before it had a width. Setting the wrapping width before adding text resolved that layout fault. All 216 roster/outcome/size layouts and actual quick/3D casualty exchanges pass, along with unchanged HP, actions and RNG. Cards also follow bleed-out after its checkpoint. These are behavior/layout checks, not a rendered review of the new presentation.

### Rescue feedback

Rescue and drop use short map transfers rather than an arena cutaway. The patient travels between the two adjacent positions over 280 ms while their figure, health bar, countdown and private shadow fade together. A small gold RESCUED / SET DOWN cue clears within 480 ms; Tab skips the sequence. The existing action camera frames both positions, with narrow/wide viewport and sidebar-clearance checks. Saving precedes presentation.

A new original vector badge, `assets/ui/carrying.svg`, depicts an ally being supported beside the existing medical cross. It remains above a carrier, participates in unit picking, and clears after dropping or releasing the patient. It does not display a countdown because carrying pauses bleeding. Runtime tests cover actual rescue/drop, skipping, unchanged resolved state, private opacity ownership and exported resources. Assembled visual review remains outstanding.

### Raised terrain in the combat zoom

The tactical zoom and radial transition now share the midpoint of the units’ actual map positions, including bridge and sanctuary heights. Previously the handoff aimed at height zero, below the raised figures. Flat-ground framing is unchanged. The return still begins from the captured close view and restores the player’s exact pan, zoom, lens and offsets.

The expanded actual-exchange test first reproduced the old raised-focus failure. Verification covers bridge/ground and sanctuary/ground pairs, three viewport sizes, four facings, healing, defeats and skipping. Projection and state checks are separate from the outstanding rendered timing review.

### Revised sword finishing punctuation

The revised sword models now lift the blade briefly after a confirmed victory, then settle into their existing quiet hold. This adds a small finishing gesture to the source-body animation instead of cutting directly to a still pose. The existing personal line, survivor framing and defeated actor’s fade remain in place; Tab can interrupt either part.

The private arm solve preserves the grip and source body motion. Dense pose, actual combat/skip and camera checks cover base and promoted sword outfits. The isolated software study shows the blade lift and final hold on both body rigs with a sword and estoc. It does not establish rendered animation quality.

### Revised critical sword preparation

Critical sword attacks now wind the upper torso a further fifteen degrees during preparation, then unwind into the exact normal contact pose. This distinguishes the body motion before the existing portrait cut-in without changing the point of impact or source foot support. Ordinary preparation, reactions and finishing clear the critical variant.

The first nine-degree study was too subtle in an isolated geometry comparison; the fifteen-degree version retains weapon/torso camera clearance. Dense pose/contact checks and actual normal/critical/skipped exchanges cover all sword families and base/promoted outfits. The comparison is an untextured software study, not an in-game animation review.


### Revised Corsair critical preparation

Axe and hammer critical attacks now pull the upper body farther back before the hit: roughly nineteen degrees of turn with six degrees of backward lean. The ordinary attack keeps its existing preparation. Both reach the same final contact pose so the heavier anticipation does not shift the hit away from its target.

The isolated comparison covers Mara and Dax in both promoted costumes with a great axe and war hammer. It shows the changed upper-body and weapon silhouette while the feet retain their source stance. This is an untextured geometry study; assembled rendering and motion timing remain unreviewed.


### Revised lance critical preparation

Critical lance attacks now draw the point back another 12 cm and turn the shoulders about ten degrees, then drive forward into the existing target. This is a tighter preparation than the sword/axe backswing and retains the Knight’s shield or Rider’s rein hand. Ordinary thrusts keep their previous motion.

The isolated pose comparison covers promoted Petra and Bram with a light lance and Rider’s Bane. The difference is restrained: the weapon hand sits farther back while the feet or seated lower body retain support. Source geometry and camera projection checks do not replace the outstanding in-game animation review.


### Revised Ranger critical draw

Critical bow shots now hold a slightly deeper draw and a more turned upper body before release. The drawing hand stays back as the string returns. The gesture keeps the fitted archery stance.

The finer motion samples also exposed two ordinary-shot discontinuities: the drawing arm’s elbow plane changed at the first positive lift, and elevated-target aiming switched on abruptly. Both now blend through the draw. The isolated promoted Sera/Ari comparison shows full-draw geometry; assembled motion and rendering still need review.


### Revised Arcanist critical gathering

Critical casts raise the free palm during the gathering effect, then lower it into the original forward release. The supporting folio stays in place. This gives the charge a distinct held gesture before the existing portrait cut-in while keeping spell departure consistent with the ordinary cast.

The isolated Vela/Tarin comparison covers both promoted costumes and two folios. It shows the higher gathering hand and unchanged book support. Camera and attachment checks pass; assembled lighting, effects and timing still need visual review.

## Shared map and arena ground

Close-up grass and earth use the tactical map’s existing edge-matched terrain atlas, shared derivative-controlled mip sampling and physical texture scale. Standalone surfaces select their own grass/earth bank without a tactical weight texture. Stone and wood retain their existing paintings. Arena floor selection now follows the same terrain/chapter rules as the map, including cobblestone in abbey, aqueduct and castle scenes and earth on engine hills. This reuses original assets and adds no geometry; material bindings, atlas seams and batching are checked, while rendered appearance remains pending.


## Held wounded map poses

Allies at death’s door hold the final frame of their existing `hurt` clip, with its original foot pivot, full opacity, warm tint and rescue countdown. Facing changes and movement cleanup preserve that pose; a healed unit resumes normal idle. Mounted recruits retain their own wounded rider artwork. No new raster art or rotation-based bounds are introduced.

The previous code continued idle and set a Sprite3D node roll. Source inspection shows that [Godot 4.5.1’s ordinary billboard material](https://github.com/godotengine/godot/blob/4.5.1-stable/scene/resources/material.cpp#L1180-L1201) replaces model orientation with camera axes, retaining only axis lengths when scale preservation is enabled. The fix selects authored pixels instead of relying on that discarded rotation. This source finding is not a rendered comparison.

The new pose check covers all 24 recruits, class fallbacks, four facings and spent states (384 combinations), plus 2,304 projected quad/countdown bounds at three sizes and two zooms. Real casualty, countdown refresh, rescue/carry/drop, revival and checkpoint flows verify that wounded presentation persists until recovery without changing simulation or shared artwork.

## Jory’s on-foot defense

Jory rotates his shoulder and keeps the spear in carry when he takes an ordinary hit on foot. A critical counter makes him lean back, drop through both knees, and rise into guard. The motion uses both planted boots across Rider, Outrider, and Iron Lancer with five lances. The 3D viewer replays the same hit and recovery as combat. [Compare the Archive counter](../build/review/jory-foot-recoil/the-archive-counter.jpg).

## Elian’s mounted recovery

Elian braces his shoulders after an ordinary hit and raises the haft into guard. A critical draws him back in the saddle and brings the camera closer as he gathers the reins. Both moves keep the hooves planted across three outfits and six fitted lances, including the javelin. [See the critical exchange at Crown Approach](../build/review/elian-mounted-recovery/elian-takes-the-heavy-counter.mp4).

## Nell’s duck beneath the sword

Nell folds through both knees with her boots planted, draws the blade close and returns to guard before her follow-up. Her Duelist, Sword Dancer and Oathkeeper outfits use the same fitted evasion through six swords. Yuna keeps her own outside pivot. [See the Greywood exchange](../build/review/nell-duck/under-the-patrol-blade.mp4).

## Crown Approach’s stone road

A band of worn limestone and slate edging leads through the gate. The tactical map, arena floor and inner passage sample the same paving coordinates. Along-the-road and across-the-road fights keep the paving oriented with the field. The shared masonry arches now use clockwise exterior faces and flat normals, so the gate’s cut stones render across the opening. [Compare the map and combat frames](../build/review/crown-road/through-the-crown-gate.jpg).

## Revised axe finishing motion

Dax rolls the axe up and glances along the quay, keeps his boots planted, then lowers it into guard. The same motion fits his Corsair, Stormbreaker and Trailguard outfits with six held weapons. The [Glass Harbor exchange](../build/review/dax-axe-finish/dax.mp4) shows the move after a Company axe victory, including the map transition and return. The fit checks cover both headings and continuous clearance. Hale retains his own axe settle.

Revised Corsairs now make a restrained axe/hammer settle before the existing held victory pose. A private 200 ms animation is played over the shared 220 ms finishing beat: the fitted wrist rises about 10 cm while the head levels below the face. The native arm solver rotates fixed-length bones and retains the existing grip, source breathing, weapon dimensions and outfit attachments. Leaving the flourish clears its influence. Ordinary surviving exchanges do not flourish; enemy victories and both finish-phase skips use the existing cinematic ownership.

The motion covers Mara, Dax and Hale, Stormbreaker and Trailguard, all four axe/hammer profiles and both headings. Dense fitting, finish-camera projection, actual exchanges, source/styled preview controls and packed-resource checks pass. An isolated untextured static study was inspected for geometry, and a slowed software motion study is available locally. Both omit painted faces, game shading, lighting, shadows and audio. Assembled rendered review remains outstanding. No new source artwork or third-party animation was added.

## Ranger finishing gesture

The optional revised Rangers settle their bows after a resolved win. A private 200 ms clip draws the carrying hand inward roughly 6 cm and rolls the bow 0.25 radians before returning to the held victory pose. The elbow retains its resting plane so the wrist movement does not twist the forearm. Released arrows stay hidden throughout the finish and return only for the next ready/advance/preparation pose. Source and styled viewers expose the gesture; ordinary shots retain their existing draw/release/recovery.

Dense motion, three-size framing, actual promoted and enemy-counter victories, interruption and packed-resource checks pass. The local software study shows isolated untextured geometry; it is not a rendered-game review.

## Resizing a critical portrait strip

The critical strip follows live viewport changes instead of retaining its starting width. Portrait crop masking, quote width and streaks reflow together. Entrance and exit use normalized travel, preserving the running animation rather than replaying the accent. The supported 1024×640, 1280×720 and 1440×900 layouts retain the readable hold, inward-facing portraits and combat-HP clearance. Actual cinematic resize, skip, map restoration, commander and packaged-resource checks pass; these are runtime layout checks, not rendered browser review.

The player/enemy phase ribbon now reflows during viewport changes too. Its existing 140 ms entrance, 360 ms hold and 140 ms exit retain their progress and direction while labels follow the new width and center height. Live turn transitions, terminal enemy results, skip isolation and saved-state reload pass the expanded phase suite. Chapter and casualty cards already subscribe to size changes.

## Portrait-matched iris palettes

Optional revised models read `appearance.iris_color` to match seven existing portraits: brown for Lyra, Una and Elian; blue or blue-gray for Tarin and Silas; muted green for Sera; teal for Vela. The original paintings remain unchanged: the shader recolors only measured iris pigment, preserving painted intensity, dark pupils, white glints and other facial regions. The ordinary and focused textures use the same mask; closed eyes keep the existing eyelid painting. Current default models and untinted revised companions retain the original palette.

Cool cells 0 and 6 remain separated from warm lid ink by hue. Brown cell 1, shared by Sera and Vela, instead restricts tint to brighter lower-iris pigment, with zero coverage at or above local V 0.404. Both atlas variants preserve their measured protected pixels and linear luminance; roughly 3,000 pixels per expression receive coverage in cell 1. A numerical coverage plot was inspected, without editing any raster artwork. Thirty-nine base/promoted faces, five expressions, unconfigured shared-cell neighbors, all 24 current-model fallbacks and seven actual critical-to-victory scenes pass. This is CPU formula and resource/state verification, not rendered-face approval.

Bright pigments can exceed the available RGB range after hue replacement. Direct channel clipping previously reduced linear luminance by up to 0.00802 in the sampled artwork. The shader now reduces saturation toward a gray with the same luminance until the color fits. Black has no defined hue and uses that gray directly. Fourteen portrait/expression measurements preserve luminance and protected pixels to CPU rounding precision; 8,008 black/white/primary-color boundary samples stay within range and preserve luminance. GPU precision and appearance remain unmeasured.

The palette works in linear light and branches on Godot’s documented [OUTPUT_IS_SRGB](https://docs.godotengine.org/en/4.5/tutorials/shaders/shader_reference/spatial_shader.html#global-built-ins). The [pinned 4.5.1 Compatibility shader](https://github.com/godotengine/godot/blob/4.5.1-stable/drivers/gles3/shaders/scene.glsl#L1748) runs user fragment code before its albedo-to-linear conversion, so the new code converts inputs and output explicitly on that path. Read-only CPU formula checks cover both atlas variants and color paths; runtime checks cover private bindings, expression changes, actual critical/victory scenes and export resources. No GPU color or assembled-face review is claimed.

## Knight and Rider finishing gesture

Revised spear users briefly draw their weapon upward and back, turning it closer to vertical before the existing victory hold. The same hand target applies to foot and mounted bodies; the rider retains its rein hand and seated legs. Melee and thrown-spear victories use the gesture. After a throw, the held spear becomes visible at the beginning of this finishing action, while ordinary throw recovery still keeps it hidden.

The private 240 ms source interval is played by the existing 220 ms flourish. Its peak moves the wrist roughly 7.4 cm; a 0.14-radian turn keeps the gesture restrained. Dense motion, promotion, camera, actual victory/skip, preview and packaged-resource checks pass. The isolated software comparison shows the pose change without game textures, lighting, shadows or audio. Assembled rendering and timing remain unreviewed.

## Arcanist finishing gesture

Revised Arcanists briefly move the free casting arm outward and turn the wrist before returning to the held victory. The folio stays on its original support, and the body retains its idle motion. Tarin, Vela and Noor use the same gesture in both advanced outfits, including enemy Arcanist counter-victories. Staff users retain their existing recovery presentation.

The private animation changes only the free upper-arm and wrist rotation tracks. Its 240 ms interval is played by the existing 220 ms flourish. Keeping the copied clip’s full source duration preserves untouched interpolation exactly; the selected interval controls the short playback. Godot documents the relationship between animation endpoints, key placement and interpolation in [Animation.length](https://docs.godotengine.org/en/4.5/classes/class_animation.html#class-animation-property-length).

Dense motion, source preservation, camera bounds, actual victories/skips and preview replay pass. The isolated eight-pose software comparison was inspected without game materials, lighting, shadows or audio. Rendered appearance and timing remain unreviewed.

## Pointer playback controls

Full combat scenes now place two compact controls in the gap between the health panels: **Fast ×2** toggles the presentation clock, and **Skip** requests the existing return transition once. Their 112×44 targets remain separate from both health panels and the bottom keyboard hint at all three supported sizes. Shift and Tab remain available. Pointer and keyboard speed ownership are separate: releasing Shift does not clear a latched pointer toggle, and application focus loss clears both. Completion and teardown restore the exact prior clock scale.

Headless GUI input tests click the actual controls, including during melee and healing scenes, and check layout, mixed input, repeated skipping, focus loss, unchanged resolved campaign/RNG and exact map restoration. The existing faster-playback and nine phase-specific keyboard skips pass. Audio stream ownership and pitch remain unchanged. Browser interaction and rendered appearance remain unreviewed.

## Skipping the opening zoom

Tab or Skip during the tactical push finishes the existing concealment and returns directly to the map. It no longer builds and briefly reveals an unwanted arena. This keeps the transition continuous while avoiding scenery, fighter, HUD and effect construction for a scene the player has already dismissed. Normal completion and opening cancellation share exact map framing, lighting, control visibility and presentation-clock restoration. The resolved combat outcome and save checkpoint remain unchanged.

Headless checks cover early and late pointer/keyboard requests, both model sets, melee and healing, plus ordinary cinematic regression and packed cancellation. This does not establish rendered transition quality or browser frame rate.

## Individual inventory artwork

Each of the 24 catalog items has original vector artwork using the shapes and colors of its equipment appearance. Swords differ in blade and guard, polearms in spearhead and lugs, and axes include the hammer silhouette. Bows, spellbooks and staves retain their own outlines and accents. The arsenal, company cards, selected-unit panel, forecasts and combat HUD use the resolved item; category-only records retain the existing family icon. Existing control sizes are unchanged.

The [inventory art script](../scripts/generate_inventory_icons.py) generates the SVGs using only the Python standard library: `python3 scripts/generate_inventory_icons.py`. Optional `--review --output build/review/inventory-icons` uses Pillow to make a source-art contact sheet. This is not a gameplay capture.

All 24 imported item resources, actual arsenal/company/forecast/HUD bindings, category fallback and existing menu bounds passed five affected suites. Both local exports, packaged item resources and the equipped Vigil staff summary passed, followed by ZIP integrity. Source artwork was inspected at 28px and 20px on light and dark backgrounds; all stroke bounds fit the 48px canvas. Assembled game appearance remains unreviewed.

Legacy supply buttons and the Debug equipment chooser also use these icons. The chooser's selected value and popup entries match; switching recruits restores the normal-equipment artwork, and purchased stock retains its identity. Standard [button](https://docs.godotengine.org/en/4.5/classes/class_button.html#class-button-theme-constant-icon-max-width) and [popup](https://docs.godotengine.org/en/4.5/classes/class_popupmenu.html#class-popupmenu-theme-constant-icon-max-width) icon limits cap both at 24px. Three affected suites, actual purchases and encounter staging, three-size bounds, both exports and packaged icon bindings passed. No new art or gameplay rules were introduced.

## Browser loading presentation

The [loading panel](../web/loading-panel.html) uses the existing title painting behind an opaque parchment card, a serif title, a labeled native progress bar and a scrollable error region. [Its styles](../web/loading.css) constrain the card to the viewport and shorten it on low-height screens. No new images, fonts or network dependencies are added. Source text/background contrast ratios are 7.55 for body text, 4.85 for the subtitle and 6.90 for error text.

The [packer adapter](../scripts/web_loading.py) preserves Godot's startup code apart from a presentation-mode attribute; successful startup still removes the entire overlay. The [exported-loader check](../tests/test_web_loading.cjs) covers progress and startup/failure ownership with DOM/engine doubles. Repeated packing and the archived HTML pass; runtime assets and the native archive are unchanged. These checks do not establish rendered browser appearance or screen-reader behavior.

## Visible sprite enlargement before combat

The [tactical camera](../scripts/tactical_camera.gd) now uses cubic easing into and out of the combat push. Previously, most of its enlargement happened while the covering fade was already nearly opaque. The new timing retains the 0.42-second duration, final camera size, 38-degree pitch, complete concealment before arena construction and exact return to the player's view.

Headless comparison used 54 matched setups: three actual viewport sizes, three melee/ranged encounters, three starting zoom levels and panned/unpanned views. At half opacity, standard-view sprite height grew 1.43× with the previous curve and 2.85× with the revised curve. Both combatants stayed inside the viewport at that measured handoff in every revised case. This is a projection measurement, not a gameplay capture.

The expanded [camera check](../tests/test_map_camera.gd) verifies useful enlargement while the map is still visible, exact endpoints and restoration, and unchanged campaign/RNG/files. Opening skips and accelerated playback still pass. Four affected suites, both exports, packaged growth and cancellation checks, exported-loader verification and archive integrity passed. Rendered transition quality remains unreviewed.

The same approach and pullback now suppress tactical health bars, selection brackets and commander/rescue/carry/shared-tile badges. Sprites and contact shadows remain visible. On return, refreshed units keep indicators hidden until the camera settles, then expose their current health and status before control resumes. Four affected suites cover 384 wounded poses, repeated carrier/shared/commander transitions, normal and early/late-skipped combat/healing, and map-only feedback. This is scene-state verification; assembled appearance remains unreviewed.

## Held critical sword recoil

The optional revised Vanguard and Duelist studies select the first 0.1 seconds of the existing chest-hit animation for critical reactions. The full source clip moves from recoil toward recovery; retaining its early segment keeps the stronger pose until the normal idle or defeat transition. Ordinary hits, attack contacts, hit-stop durations and source animations are unchanged. The selection covers all six recruits, both promotion paths and anonymous/commander sword models.

The [reaction check](../tests/test_sword_reactions.gd) covers 80 fitted variants and 2,080 source samples in both headings, with at least 0.242 m additional backward head displacement at the critical endpoint and a 0.775 m minimum sword clearance. Actual exchanges verify frozen source cursors and spine poses during eleven local hit stops, including seven criticals, plus fatal/surviving reactions and Skip. These are geometry and scene-state checks, not rendered or audible approval.

Both local exports, packaged reaction intervals, exported-loader checks and ZIP integrity passed. An eight-pose untextured software study was inspected for four promoted sword users; it omits game lighting, face paint, shadows and cloth shader behavior. The first two recovery checks used an insufficient manual looping-animation fixture; waiting for the actual idle transition corrected the fixture without changing the implementation. The failed attempts remain in the local evidence record.

The same held segment now applies to revised Corsairs and Rangers, including their two promotions and corresponding enemies/commanders. The [axe/bow reaction check](../tests/test_axe_bow_reactions.gd) reuses the actual-actor sampler for 70 variants and 1,820 source samples, with a 0.472 m minimum weapon clearance. A shared [contact check](../tests/helpers/reaction_hold.gd) verifies source cursor and spine freezing inside each real exchange. The sword sampler remains at 80 variants/2,080 samples after sharing its setup.

Five affected suites passed. Axe, bow and sword scene checks retain 33 frozen contacts, including 21 criticals, plus recoil Skip, released arrows, finishing poses and unchanged campaign/RNG/camera. Both exports, packaged promoted/commander intervals, the loader check and archive integrity passed. An eight-pose untextured software comparison of promoted axe/bow users was inspected; rendered game appearance remains unreviewed. Registry 363; the complete 361 baseline remains separate.

The same source interval now also covers optional revised Arcanists and Wardens. The [caster/staff sampler](../tests/test_caster_reactions.gd) passes 70 variants and 1,820 samples across all equipment, promotions and anonymous counterparts. Minimum prop clearance is 0.426 m. The [staff-recipient scene check](../tests/test_staff_reaction_exchange.gd) exercises healers taking damage; shared contact assertions remain separate from their healing behavior.

Four affected suites passed, including 16 actual frozen contacts (11 critical), promoted staff recipients, enemy healer defeat, recoil Skip and ordinary healing. Both exports, packaged promoted/commander intervals, loader checks and ZIP integrity passed. The eight-pose software source study was inspected. The first new staff-scene attempt omitted turn flags on its fifth roster-derived attacker; adding those fixture fields corrected the test without a production change. The initial failure remains archived. Registry 365; complete 361 baseline retained separately.

The final family extension covers revised Knights and Riders, using the same early source segment without changing ordinary hits. Separate [knight](../tests/test_knight_reactions.gd) and [rider](../tests/test_rider_reactions.gd) checks each cover 60 variants and 1,560 source samples across all six lances, both promotions and their enemy counterpart. The rider contact check additionally freezes the horse clock, head and seated support during real local hit-stop.

Five affected suites pass: 120 knight/rider variants, 3,120 source samples, eleven actual hit stops including seven criticals, recoil Skip, seated support and lance fitting. Both exports, reaction intervals for every promoted character and named commander, loader checks and ZIP integrity pass. The final eight-pose software study was inspected. Across successive family checkpoints, the focused reaction pass covers 340 fitted variants and 8,840 samples; this is not a single-revision complete regression. Registry 367; the full 361 baseline remains separate.

## Moving observatory and engine landmarks

The [shared mechanism](../scripts/clockwork_orbit.gd) gives the observatory and engine two independently moving rings in both map landmarks and close-up backdrops. The outer engine ring has eight visible markings; its core breathes by two percent with a small warm color shift. Each mechanism uses four mesh batches without extra lights or shadows. Its bounded clock pauses while hidden, and normal scene teardown releases it after combat or Skip. Large arena mechanisms remain behind the fighting lane. Source-geometry inspection and state/bounds tests do not substitute for an assembled rendering review.

## Tactical ground contacts

Walking sprites use the existing terrain contact timing for small dust accents, scaled to 55 percent of the close-up combat effect. Infantry produces two puffs and mounted movement three, with quieter stone color and no dust on wooden bridges. Effects drift behind the step, stay above the contact plane and fade within 0.3 seconds. They remain visible when sound is muted and are removed when their map is hidden or rebuilt. The cue uses no campaign randomness and changes no movement or save timing.

### Common Charter dialogue expressions

Each of the six Charter recruits now has a pair of expression portraits drawn from their original bust. Sable’s worried look appears when she learns Ada went back for the toll book. Tem narrows his eyes at the duplicated cargo figures and brightens when he recognizes the printer’s letter. Arden looks down when he remembers guarding the mill and meets the delegates’ eyes when he asks for signed wage receipts. The campaign and friendships use 24 expression cues across the six sheets.

The six expression sheets use Godot’s texture import compression at quality 0.96. The four commander atlases use 0.99. All ten retain their dimensions and exact alpha from the original PNGs, and the source art remains available for future edits. A decode comparison measured mean color error between 1.27 and 2.36 on the 255-point scale. The ten imported textures occupy 8.66 MB less in both builds.

### Arden’s descending cut

For a critical sword strike, Arden lowers his stance and draws the blade behind his shoulder. The camera leaves room above the raised sword, then follows the descending arc into the opponent. His Vanguard, Standard Bearer and Dawnblade outfits share the cut and its return to high guard. The baked motion plants both feet and uses the live contact solver for the final blow.

## Commander forecast portraits

All 25 named commanders use transparent busts in the combat forecast so the map stays readable behind the card. The seven forecast sheets are under `assets/portraits/forecast-commanders-*.webp`. The atlas rectangles in `data/commander_forecast_portraits.json` follow the visible silhouette gutters. Dialogue, briefings and critical close-ups draw from the original portrait sheets.

<details>
<summary>Image generation prompts</summary>

**Opening**

Edit this original Poem game portrait atlas, which we own. Produce one square transparent PNG asset, exactly 2 columns × 2 rows of equal square cells, using only the four original portraits in the TOP row of the reference. Assign them in reading order: top-left the masked dark-haired Captain Voss (source row 1 column 1); top-right the closed silver-helmeted Tollmaster Renn with a large red plume and polished engraved armor (source row 1 column 2); bottom-left the olive-hooded, red-bandanna archer Hunter Cale with the shoulder quiver (source row 1 column 3); bottom-right the dark-haired Prior Ash with the plum hood and small violet forehead ornament (source row 1 column 4). This is a cleanup edit for in-game combat forecasts, retaining the original painted faces, design, complexion, cloth and helmet colors, direction looking to the right, and detailed embroidery. Isolate only each painted figure, removing every brown background, frame border, or checkerboard. True transparency behind the hair, plume, shoulders and other silhouette edges. Leave a clear equal transparent margin of roughly 6 percent on every side in each cell, including near the middle split so no other cell is touched. Each portrait is a chest-up cutout with the full near shoulder, a complete head and a clean cropped chest base. Use the same pan and scale throughout, height roughly 84 percent of its cell. Keep the dark internal shadows inside the eyes, armor and clothing opaque. Preserve exactly these four identities, poses and details. No new facial expressions, costumes, grates, words, borders, glow, extra ornaments, characters, objects or pixels outside the silhouettes.

**Middle**

Edit this original Poem game portrait atlas, which we own. Output one square transparent PNG atlas, strictly equal 2 columns × 2 rows, using the four original portraits from the MIDDLE row of the input with their painted identity and material retained. Grid mapping: top-left Marshal Orr, open-faced stern man with shiny silver-gold helmet and red horsehair plume (source row 2 column 1); top-right Admiral Vale, wavy dark-haired man with patterned charcoal mask and red collar (source row 2 column 2); bottom-left General Kest, fully enclosed dark engraved helmet and cream-white plume, red cloak (source row 2 column 3); bottom-right Engineer Mal, fully closed warm bronze-grey helmet with narrow black visor and red horsehair plume, warm brown armor and navy underclothes under burgundy neck mantle (source row 2 column 4). No other figures. Keep original face, skin tone, expression, direction looking to the right, detail, nuanced painted texture and costume colors. Remove all of the dark fabric/background behind the painted figures, and remove the reference frame/grid. True alpha transparency around hair and silhouette with no colored matte or drawn checkerboard. Each cell has an equal scale chest-up portrait with entire head, both shoulders as far as possible, and the chest cut in a clean consistent horizontal line. Put about 5 percent clear alpha margins at all cell edges and center gutters so portraits cannot touch any other cell. Keep dark costume shadows opaque, never remove part of the face or the visor. No extra text, jewelry, marks, border, glow, or other characters. This is cleanup of the original art for in-game forecast cutouts, retaining the reference design.

**Late**

Edit this original Poem game portrait atlas, which we own. Make a 2×2 square transparent PNG using the four painted commander portraits from the BOTTOM row of the input. Put each in an exactly equal quadrant with generous alpha padding and a completely empty strip down the middle and across the middle. TOP LEFT: Astrologer Sen, the young adult stargazer in the embroidered navy hood with a small blue stone over her forehead (source row 3 column 1). TOP RIGHT: Warden Flint, the gunmetal closed knight helmet with a red plume, tarnished brass trim, dark riveted armor and burgundy cloak (source row 3 column 2). BOTTOM LEFT: the Lord Regent’s Guard, the polished bright silver and gold closed helmet with a cream plume and crimson cloak, ornate gold shoulder engraving (source row 3 column 3). BOTTOM RIGHT: Regent Vael, mature stern man with prominent nose and black curls, embroidered wine-purple hood and violet stone at his brow (source row 3 column 4). Use the same face, skin tone, orientation looking to the right, fabric colors, exact helmet style and original painterly style. Remove every trace of the brown/black background and painted borders around the figures. True alpha outside each cut-out silhouette, no fake checkerboard, new border, glow, text, props or other figures. Keep dark shadows inside arms, hoods and visor fully opaque. Arrange the four at a matching chest-up scale with clean horizontal bases, complete hair, plumes, heads and shoulder silhouettes, and clear alpha around all tops and sides. Every portrait must fit entirely inside its own quadrant.

**River**

Edit this four-character Poem portrait atlas, original art owned by our team. Keep all four original characters in the same reading order in a transparent 2×2 PNG. Remove the dark painted background, cell border and grid completely, making genuine alpha transparency around each portrait. Preserve the original head, skin, expression, costume details, fabric colors, right-facing three-quarter direction and painterly style. Keep deep shadows on each person opaque. Use clear, equal margins inside every individual cell on top, at the sides and a generous clear center cross so none of the four portraits touches a neighbor. Full head and shoulders, chest-up crop, consistent matching scale. No glow, symbols, text, background pattern, checkerboard, borders or extra people. Character placement and identifying details: top left Captain Strake, bearded man in dark wave-etched open helmet with river emblem and red cloak; top right Keeper Hedd, stern auburn-haired woman in an open cap with a pale work apron over armor; bottom left Reeve Durn, heavy man with a charcoal beard and quilted ochre armor with a bridge crest and red mantle; bottom right Quartermaster Olt, older man with darker complexion, silver curls, round spectacles and ledger slips in the blue-grey cowl.

**Coast**

Edit this original four-character Poem portrait sheet, owned by our team, into a genuine alpha-transparent 2×2 atlas in the same cell order. Extract the existing painted figures and remove all of the dark background, grid and borders. Preserve the original right-facing three-quarter poses, expressions, head silhouettes, complexions, fabric colors, metalwork and embroidery. Top left Captain Fennel, woman with darker complexion, gray streak in thick tied curls, small gold earring, and burgundy coat with embroidered breaking wave. Top right Assayer Pell, bald older man with light weathered skin, long grey moustache and bright engraved plate with a crimson mantle. Bottom left Surveyor Noll, younger red-brown-haired woman in navy embroidered hood with a gray shawl, freckles, and round silver compass clasp. Bottom right Picket Chief Linn, bearded man in low metal helmet, fur shoulder and burgundy scarf. Keep the dark internal shadows fully opaque. Leave clear alpha gutters between the people, full upper head and both shoulders, clean chest-up crop in each case. No other figures, props, background color, painted checkerboard, frames, words, embellishments or effects.

**Abbey**

Clean up this original Poem four-character portrait sheet owned by our team. Return the four existing painted portraits in the same 2 by 2 order against true transparent alpha. Carefully remove dark backdrop and grid only. Preserve the original chest-up composition, detailed faces, expression, three-quarter rightward facing orientation, hair, skin tones, colors, skin detail, trims, armor and painterly shading. Top left, Dame Vey’s herald, dark-skinned short-cropped young adult under a light embroidered cloth veil, gilt collar, red scarf. Top right, Provost Barrow, weathered older man with wavy gray sideburns and long mustache, dust-marked charcoal coat and pale padded shoulders. Bottom left, Gate Captain Edrin, young curly-haired scarred man in silver armor with a red sash. Bottom right, Archivist’s Guard Brann, stern older silver-haired woman wearing richly etched armor and a narrow red cloth tabard. Each cell should contain just one distinct portrait, full head, shoulders and a clean cropped chest base, with transparent margins and an even gap between cells. No modifying faces or making generic copies. Remove the frame and backgrounds without changing any internal shadows. No drawn checkerboard, other characters, text, backdrop, scenery or glow.

**Dame Vey**

Edit the supplied original portrait of Dame Vey for the game Poem. We own the source. Isolate the existing right-facing, older silver-haired commander as a single true-alpha transparent portrait of her complete head and torso. Preserve her exact gray braided bun, hair pin, eyebrow expression, age, face shape, natural wrinkles, complexion, blue-grey eyes, ivory scarf with muted red lines, gilt-lined charcoal armor, contour-map gold engraving and burgundy cloak. Remove the flat painted background entirely. Keep the expression and painted color and texture, and keep her original clear commanding silhouette. A narrow clear margin around the outer hair and above her head, clean chest crop, natural opaque internal shadows. No added glow, figures, darkness outside the hair, noticeable backdrop, checkerboard, text or graphic frame.

</details>

## House of Measures

The west office on the tactical board holds the brass scale. The east office holds the counterseals and the second ledger. The close-up camera shows the nearer office from the fighting lane.

<details>
<summary>Image generation prompt</summary>

Paint an original realistic illustrated landscape for Poem, a medieval tactical RPG set in an agrarian river valley. Wide 16:9 background painting, 1672 by 941 framing. Scene title for context only: House of Measures; do not render lettering. Two separate offices face onto one market courtyard. Show the west weighing office on the left, limewashed stone under a deep open slate roof, with a large historically credible brass beam balance supported on a dark oak stand, two pans on fine chains, cast weights ordered by size, a rough oak cart-scale platform and two plain grain sacks. On the far right, a taller square counterseal office stands behind a narrow stone passage and high courtyard wall. A little iron-grated wood window and open window shelf hold two blank large ledgers and plain clay or brass stamps. A broad strip of worn gray cobbles and puddles through the lower half leaves room for the game's dialogue panel. Keep the middle open enough to see a low town roof across the back of the yard. Powder-blue overcast daylight after rain, a little warmth reflected from brass and old paper. Matte painterly material textures, clear doorway shapes, weathered mortar, Scottish border / Low Countries medieval mercantile masonry, muted ink-blue, grey ochre, aged brass, lightly clouded atmospheric distance. Fine detail and natural roughness, grounded sense of scale. Neither stage decoration nor castle throne room. No human figures, modern objects, signs, emblems, subtitles, HUD, or borders. No existing game design or recognizable intellectual property.

</details>
