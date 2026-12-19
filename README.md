# Poem

A playable tactical RPG prototype built with Godot 4.5.1 and GDScript. Lead a company of 30 regular recruits through the 26 chapters of **The Roads Between**, play the original 12-chapter **Poem** campaign, or escape a painted manuscript in **The Binder’s Folio**. Choose equipment and promotions, and build relationships between battles. The death legacies experiment can also enlist Maelin or Tovin after a permanent Warden or Ranger loss.

The campaign uses animated 2D sprites over textured 3D terrain. Combat zooms enlarge the sprites with tactical indicators hidden. The fighters emerge before the surrounding 3D arena, and the return opens on the same spot on the map with updated health and status. Browser and macOS exports run locally.

[Project status](#project-status) · [Screenshots](#screenshots) · [Play](#play) · [Controls](#controls) · [Campaign guide](#campaign-guide) · [Saves and options](#saves-and-options) · [Development](#development) · [Testing](#testing) · [Builds](#builds) · [Assets and credits](#assets-and-credits)

## Project status

The [1.0 release scope](docs/release-scope.md) sets the target campaign, rules, tools, and remaining playtest and polish work.

### Completed

- [x] Built **The Roads Between**, the default 26-chapter campaign with 30 regular recruits, equipment, promotions, and bond conversations. The original 12-chapter campaign has a separate save.
- [x] Turned the world atlas into a tactical battlefield in Chapters 12 and 26. Earlier locations become terrain and landmarks, and the battle atlas can show enemy reach and replay the reveal.
- [x] Expanded all 24 location maps with additional approaches, tactical choices and story consequences. Their boards range from 384 to 988 tiles. The final atlas has 1,176 tiles, and the editor supports battlefields up to 48 × 36.
- [x] Added animated 2D map sprites on 3D terrain, a zoom into animated 3D combat, and paired Calm and Ablaze arrangements that share a playhead.
- [x] Implemented the campaign experiment switches. They cover permadeath, action saves, casualty rewards and recruits, chapter-section retreats, enemy preparations after retries, rescue and revival, and sacrifice effects.
- [x] Added Debug mode with isolated test saves, reports, and restore codes.
- [x] Built a campaign editor for chapters, maps, encounters, rosters, story scenes, rules, and custom atlases. Drafts support local playtests and JSON transfer. [Campaign editor guide](docs/campaign-editor.md)
- [x] Added fog of war, hand lanterns, permanent signals, and a three-chapter storybook campaign where units paint roads across rivers of ink. The editor can preview starting sight and signal coverage, and supports wells reached by earlier crossings. [Fog and scouting](docs/campaign-experiments.md#night-fog-and-signal-lamps) · [Storybook maps](docs/campaign-editor.md#authoring)
- [x] Added timed position defense and Riverwatch, a one-chapter defense template you can play or edit from Open drafts. [Defense objective](docs/campaign-editor.md#authoring)
- [x] Built local Web and macOS packages. The [difficulty playtest notes](docs/balance-playtest.md) cover the original 13-chapter route.
- [x] Built portrait-based 3D heads and costumes for all 32 recruits, including the six Common Charter arrivals, eight enemy classes, and all 12 commanders. The live combat models retain their fitted gear, mounts, and promotion outfits across all 64 recruit promotion combinations. [Combat model guide](docs/combat-models.md) · [Blender source guide](assets/models/company/source/README.md)
- [x] Staged ordinary allied sword attacks around a planted passing step, animated blade contact, and a camera that stays on the same side when the defender counters. Ranged and mounted exchanges keep more room around their subjects.
- [x] Reviewed all eight combat starters in the running game. Tuned the non-sword camera beats, opened the view of the harbor, and added soft light on fighters in the observatory and furnace arenas. [Motion review](docs/combat-review.md)
- [x] Refined the combat roster’s faces, hair, costumes and motion across all base and promoted recruits, enemy classes and commanders. Staff invocations open a recovery seal at the recipient, and bows fire across a longer close-up lane. [Motion review](docs/combat-review.md)

- [x] Gave Sable, Meret, Jory, Tem, Linnet and Arden individual portraits, four-facing map sheets, 3D combat models, and class-specific actions. Their nine support scenes have three ranks across three pairs.
- [x] Added optional pair formations, class bonuses, courier handoffs, weapon wear and repairs, ally maneuvers, dance, terrain costs, Wrath, Sol and Pavise.
- [x] Added controllable crossings to Needle Weir and Kiln Court. Both armies can use an open passage. The campaign editor can author the winch, target and map scenery.
- [x] Gave Kiln Court a painted brickworks district and the Drowned Archive a flooded print room. Escorting Pella or Kes, recovering the stamp drawer, and opening the printers’ case determine which evidence reaches the witnesses later. [Escort civilians](docs/campaign-experiments.md#escort-civilians)
- [x] Added field recruitment, night scouting, mounted retreat, two evacuation roads, locked chests, theft, and local companies that can hold a standard in a later battle. [Campaign experiments](docs/campaign-experiments.md)
- [x] Added weapon proficiency, personal forging, consecutive attacks, five HP-cost combat arts, adjacent support strikes, and direct partner or patient handoffs. [Combat arts](docs/campaign-experiments.md#hp-cost-combat-arts)
- [x] Added Encircle, a three-unit formation that spends three actions to guarantee one stronger melee strike. [Encircle formations](docs/campaign-experiments.md#encircle-formations)
- [x] Added staff invocations for relocation, area healing, equipment repair, scouting and status effects. Enemy medics can use binding and restorative magic. [Staff invocations](docs/campaign-experiments.md#staff-invocations) · [Status staves and cures](docs/campaign-experiments.md#status-staves-and-cures)

- [x] Added optional campaign fatigue, a finite supply convoy and adjacent field trades. Weapons retain their uses and smithwork when passed between recruits. [Supply convoy and trading](docs/campaign-experiments.md#supply-convoy-and-trading)

- [x] Added commander combat arts, the Wardens’ Millwheel Round and field surrender. A prisoner can disclose a reserve approach or leave a weapon for the convoy. The player’s terms at the Bent Mile change the next chapter’s opening. [Field surrender](docs/campaign-experiments.md#field-surrender)

- [x] Painted thirteen Common Charter commanders for forecasts, challenge captions and critical cut-ins. Dame Vey also has her own portrait in the finale dialogue.
- [x] Wrote a personal exchange for each Charter recruit’s arrival battle. Four face their chapter commander and the two Wardens speak with their first patient. [Personal encounters](docs/campaign-experiments.md#personal-encounters)
- [x] Added three adjacent-ally conversations across the Charter roster. Their words change later chapter openings, and Meret and Linnet arrange a crossing at Mill Gate. [Battlefield conversations](docs/campaign-experiments.md#personal-encounters)
- [x] Added optional high-ground combat on the West Beacon ridges and Charter Steps terraces. Both armies see the effects in battle forecasts, and campaign authors can paint their own high ground. [High ground](docs/campaign-experiments.md#high-ground)
- [x] Added a three-tile bridge the player can lower at Lowwater. It shortens the trip to the raiders’ ferry and gives the Ward a new approach to the refuge. [Gates and drawbridges](docs/campaign-experiments.md#gates-and-drawbridges)
- [x] Timed all six Charter recruits’ map actions to their release poses and fitted their field selection bounds. Debug can stage each recruit with either promotion or their original class in the expanded campaign.
- [x] Linked the scales ledger to a usable northern bridge at Pale Weir. All six Charter recruits also have battlefield-dependent epilogues and memorials. Both changes can be authored in the campaign editor. [Battlefield consequences](docs/campaign-experiments.md#battlefield-consequences)
- [x] Composed a synchronized Calm/Ablaze work song for Lowwater, the weighing house and the abbey readings.
- [x] Painted two dialogue expressions for each Common Charter recruit and used them in campaign and friendship scenes.
- [x] Gave the final war table one wagon warrant to spend on feeding the quarry or closing the southern bridge. [The wagon warrant](docs/campaign-experiments.md#the-wagon-warrant)
- [x] Added camp class transfers with stat previews, rank and equipment handling, and personal colors on class sprites and combat models. [Class transfers](docs/campaign-experiments.md#class-transfers)
- [x] Added seven family notebooks with inheritable techniques and earned weapon practice. [Family traditions](docs/campaign-experiments.md#family-traditions)
- [x] Added reedwing mounts, flight paths over water, bow effectiveness and airborne patrols at two crossings. [Reedwing riders](docs/campaign-experiments.md#reedwing-riders)
- [x] Gave the abbey defense three public lecterns and an early victory that changes the following chapter. [Public readings](docs/campaign-experiments.md#public-readings)
- [x] Added five class-specific battlefield lessons that ranked partners can teach each other for one turn. [Battlefield lessons](docs/campaign-experiments.md#battlefield-lessons)
- [x] Wrote fifteen friendship arcs for the company. Each has three support conversations. All six Charter recruits have individual company notes, growth lines and critical portraits framed on their eyes. [Charter friendships](docs/campaign-experiments.md#charter-friendships)
- [x] Added a four-square command press to the furnace and archive, with three destructible sections and a story payoff for breaking the armor. [Armored command press](docs/campaign-experiments.md#armored-command-press)
- [x] Added three recruit-led battalions, forecasts for their field orders and a playable ford encounter in Debug. [Battalions and gambits](docs/campaign-experiments.md#battalions-and-gambits)
- [x] Added two optional phase recalls per battle. Charges persist across saves, and a permanent casualty locks the current phase. [Tactical rewinds](docs/campaign-experiments.md#tactical-rewinds)
- [x] Added a campaign fork at the scales. Lead the lock crews to Pale Weir or the west villages to the beacon. The choice changes the battle, testimony and reinforcements at the abbey. [Campaign route choices](docs/campaign-experiments.md#campaign-route-choices)
- [x] Gave all six Charter recruits a distinct starting skill. The company can prepare different skills at camp and unlock a second slot at level ten. [Assign combat skills](docs/campaign-experiments.md#assign-combat-skills)
- [x] Gave Lowwater two distinct crossings. The south bridge takes forecast surges while the north bridge stays dry. Campaign authors can paint their own floodplain and set its schedule. [Flood surges](docs/campaign-experiments.md#flood-surges)
- [x] Made the east pontoon at Lantern Quay a contested siege position, and the partition behind the west scale in Weights and Measures a breakable shortcut. Both encounters have campaign-editor controls and later story consequences. [Siege bells](docs/campaign-experiments.md#siege-bells) · [Breakable walls](docs/campaign-experiments.md#breakable-walls)

### To do

- [x] Implemented the experiments currently listed in the mechanics backlog. [Mechanics and outstanding work](docs/campaign-experiments.md#mechanics-backlog)

- [ ] Playtest difficulty with people. Compare permadeath on and off and check whether rescue, retry pressure, and sacrifice create worthwhile decisions. [Playtest sheet and automated comparison](docs/balance-playtest.md)

## Screenshots

![Sable, Meret, Jory, Tem, Linnet and Arden with their portraits, battle models and tactical sprites](docs/screenshots/common-charter-company.jpg)

**Tactical battles.** At Cinderford, the forecast shows Lyra’s strike, the scout’s possible counter, and when her Dueling blade will break.

![Lyra and the Crown scout face each other across the Cinderford forecast, with movement tiles, portraits, health and the order of strikes](docs/screenshots/cinderford-forecast.jpg)

<details>
<summary>More screenshots: 3D combat and equipment</summary>

**3D combat.** The camera closes in on the same exchange in Cinderford. Lyra’s sword deals 7 damage before the scout’s axe counter.

![Lyra lands her sword strike on the Crown scout, with Cinderford’s mill and market stall behind them](docs/screenshots/cinderford-combat.jpg)

**Company arsenal.** Compare weapons and their effects on attack and speed before equipping them.

![Lyra’s arsenal shows her Company sword and the changes in attack and speed for the Dueling blade and Tempered sword](docs/screenshots/lyra-arsenal.jpg)

</details>

## Play

### From source

1. Install **Godot 4.5.1, standard edition**. The project uses GDScript and the Compatibility renderer; no third-party runtime packages are required.
2. Import [project.godot](project.godot) in the editor and let asset imports finish.
3. Press **F5** to launch the game. Choose **Begin** on the title screen to start a campaign.

### From a local export

For a browser build, serve the exported folder from the repository root:

```sh
python3 -m http.server 8060 --bind 127.0.0.1 --directory build/web
```

Open [localhost:8060](http://localhost:8060) in a desktop-size browser. Music starts after **Begin** or **Continue**. Keep the exported files together and serve them over HTTP.

The browser loading screen shows campaign artwork, a labeled progress bar, and readable startup errors. It gives way to the title screen once the game has started.

For macOS, extract `build/native/Poem.zip` and launch the application inside it.

Exports are generated locally and ignored by Git. If `build/web/index.html` or the native archive is missing, follow [Builds](#builds) first. You can also play directly in the editor without export templates.

### Your first battle

1. At the war council, choose your deployment and open recruit portraits to inspect equipment and abilities. **Ready** shows recruits available to deploy, and **Deployed** shows your current company. Use **Find by name or class** to narrow either view. **Positions** lets you swap allies between starting tiles, including empty tiles. Choose **Apply formation** to keep the draft. Red markers show enemy details and possible attack reach. On fog maps, swapping allies updates starting sight and the available enemy markers. **R** shows the reach of the enemies on the map, with **!** marking threatened starting tiles. For a withdrawal, **Locate an exit** highlights a named exit on the full map.
2. Select an ally, then hover a reachable tile to preview the route and the movement it spends. Click the tile to move. Canto shows the cost against the rider’s remaining movement. Routes through fog keep the cost hidden until you can see the ground.
3. Select an enemy, review the forecast, and confirm the attack. If several enemies are in weapon range, use **Prev** and **Next** beside **Target** to compare forecasts. A staff user can instead select an injured ally within range to heal.
4. Use **Wait** to commit movement without attacking. Right-click or press **Escape** to undo an uncommitted move.
5. End the player phase when ready. Complete the displayed objective to advance to the next chapter.

During battle, press **R** to show enemy attack ranges. Darker tiles are within several foes’ reach. Hover a tile or move the cursor there for the exact count. Select an enemy and press **T** to keep its range marked in violet. Phase Recall keeps the mark if that foe is still in sight after the recall. Hostile staff ranges use a separate blue mark.

Large battlefields open on the deployed company by default. Set **Opening map view** in Options to always frame the company or open on the overview when starting or continuing a battle. Press **Shift+F** to frame the company again. **F** focuses the selected unit or the company leader and fits both fighters when a forecast is open. **Home** shows the whole battlefield. The camera commands are available from **Menu [M]**.

Press **I** for the field map. It outlines the camera’s view and marks the allies and enemies in sight. Click a square on the chart to pan there at the current zoom. **Shift+I** focuses the chart. Use the arrow keys to choose a square, **Enter** to center it, and **Escape** to return focus to the battlefield. With a controller, open the field map from the battle menu and use the D-pad, **A**, and **B**.

Enable **Scouting reports** under **Options → Campaign** to record last sightings in fog battles. A hollow amber diamond marks the last reported square. Select it on the chart to see the turn it was scouted.

## The Roads Between

**Begin the chronicle** opens the 26-chapter **The Roads Between**. Choose Standard or Hard and set the Permadeath toggle before deployment. In Hard Cinderford, a longbow watch guards the mill signal post. Seize the post before the third enemy phase to turn back the Ferry levy. At Hard Reed Crossing, the toll lamp calls the Tollhouse relief early. Use Ivo’s Lantern staff to scout temporarily and keep the phase-five schedule. At Hard Greywood, clear the Charcoal guard from Eda’s shelter before she reaches the door, and protect her until she gets inside. The second half, **The Common Charter**, follows the company from a flood evacuation to a struggle over control of the valley’s crossings. Six recruits join across three new sections, with early relief arrivals when permadeath and section restarts are enabled.

**Fog and scouting** starts enabled at Reed Crossing, Greywood, Kingsroad, Glass Harbor, Windscar Pass, Crown Approach, Needle Weir, Pale Weir, West Beacon and the Drowned Archive in a new Roads Between run. Use a Ranger or **Raise lantern** to spot hidden enemies. At Crown Approach, the garden reflector can light either the service moat or the palace gate. Debug and custom campaign drafts can change the scouting rules.

**Continue The Roads Between** opens its local save. A save from the first 13 chapters resumes in place, and a completed 13-chapter run resumes at **The Lower Flood** in Chapter 14. Older save codes can also be imported from the title. Open the shorter route in **Campaign editor → Open drafts → Copy Poem’s campaign**.

Open **Route** at the war council and choose a completed chapter to read what happened after the battle. **Revisit closing scene** plays its dialogue using the outcomes and surviving company from that chapter.

The atlas used in briefings becomes the battlefield twice. Chapter 12 asks the company to seize the capital standard on a 34 × 23 chart. Chapter 26 uses a 42 × 28 chart with routes through Needle Weir, the north saddle, and the outer council terraces. Hold both standards through an enemy phase. Press **V** during either battle to review the atlas, show enemy reach, or replay the reveal. Use **Both sides of the warrant** in Debug to start with six allies split across the final chart.

## The Binder’s Folio

Choose **Enter the Binder’s Folio** on the title screen to play three manuscript battles as one story. The Binder traps Lyra’s company in an illustrated tome. Use Sera or a hand lantern to scout ahead, then move a unit onto an inkwell. Hover over **Draw an ink road** or focus it with the keyboard to see the tiles it will uncover. The command spends the unit’s action to paint a crossing either army can use. The span and its landing stay visible while the road is open. Your company and its experience carry over to the next page. Restoring the names at the index well opens a narrow crossing in **The Last Margin** and changes who makes it out of the book. Fog, walls that block sight, field engineering and evacuation start enabled. The chronicle has its own continue slot. A completed two-chapter save resumes before The Unbound Cover.

In the opening battle, move Lyra one tile east to the first well. **Paint east** reveals the guard at the bend. **Paint north** lights the grove and folds up paper cover. Grounded units from either army get Cover 2 and Avoid +10 on the blue span. A ready unit at the well can redirect the ink once the existing crossing is empty. The old road closes and its light goes out. Try **A second stroke** in Debug to start with Oren at the well and the east road already open.

Enable **Paper runners** under **Battlefield rules** to fold a scout out of the manuscript once per battle. Spend a Warden’s action to place it on a clear adjacent square. The camera moves in as the paper folds, then returns to your view. Press **Tab** to skip the animation. The runner can move, see two tiles, and draw an ink road or door that same phase. One hit tears it. The company can leave it behind when it escapes. Try **A runner in the margin** in Debug to start with Ivo just south of the first inkwell.

The engraver’s well at (13, 4) on the first page gives the company a route above the Red ink keeper. Painting from the well reveals the Upper margin watch and keeps the landing lit for two turns. If sight falls away, the field map keeps the watch’s last reported position. The mark beside the well turns up again on the next page. Try **The engraver’s shortcut** in Debug to start with Oren beside the brush.

At the southern binding well (13, 18), take a Ranger to the riverbank or raise a lantern to bring the landing into sight. Another unit can then paint a covered copper road to the binding shelter. Its light exposes the nearby Gutter guard, and the shelter refills tonics. Blue and violet on a move preview show where sight would open and where fog would return. The terrain card warns when moving the scout would put an unpainted landing back in fog. **Light across the binding** in Debug starts with Oren at the well.

On the first page, the two blue wells share one supply. Use the upper well to reveal the clasp approach for two turns, or the lower well to lay a permanent road below the index. The first road painted commits the ink to that well. If the upper road fades, it can be redrawn at the same well. The index well still has its own ink. **The last blue ink** in Debug starts with an ally at each blue well.

On the first page, scout below the paper wall to find the middle inkwell. Inspect the paper-door well to see the dashed passage and its landing. Hover over **Draw a door** or give it keyboard focus to check the ground it will uncover. Enemies there stay hidden until the wall folds. Past the door, the middle inkwell paints a four-tile bend and lights the sheltered far bank. Enable Debug mode and choose **The crooked line** to try the bend with Oren already at its well.

Before ending a phase, hover over or focus **Ink fades next turn** to see closing crossings in amber and returning fog in violet. An occupied span stays open and appears in teal. The review button names a visible holder when it can and moves the cursor to their tile. On **The Last Margin**, the paired inkwells on the north crossing let a unit paint it back from either bank.

In the linked Folio, an ink tide reaches the northern landings on enemy phase five and every three phases after that. Ink soaks into the visible tiles and costs exposed fighters up to 7 HP. The southern route for Elsi stays dry. Finish an action at the blotting fold beside the first northern well to close its leaf and stop the tide. **Before the ink rises** in Debug starts with Sera at the fold.

**The Unbound Cover** is a 38 × 24 finale. Its west wells share a single charge of copper ink. The north crossing is faster and exposes the company to a bow, while the south crossing has more cover and leads toward a leaf of crossed-out names. Each stroke parts the ink fog around its landing. If Elsi reached shelter on the previous page, she lights the yard before deployment. Try both roads with **One road through the cover** in the Folio’s Debug menu.

With **Field surrender** enabled, bring two allies beside the wounded Loose-leaf keeper. Granting safe conduct records his pass, marks an approaching reserve if one is waiting, and adds a closing scene. With supply convoy enabled, impound his Dueling blade instead to receive it after victory.

### Standalone chapters

Open **Campaign editor → Open drafts → Copy The Unwritten Road**. The Binder traps the company on a 32 × 22 manuscript spread. On turn one, move Lyra one tile east to the first inkwell. Hover over **Paint east** or **Paint north** to preview the route and the ground it will reveal. Either army can use the crossing. The outer margins also connect the banks.

Fog and scouting start enabled. Rangers see five tiles and most allies see three. Hover over or focus **Raise lantern** to preview the tiles it would uncover. Activating it spends the selected unit’s action to extend their sight by three tiles through the enemy phase. Once an inkwell is in sight, **Next site** or **J** finds it and the terrain card explains which road it paints. On the field chart (**I**), hollow squares mark previously scouted ink wells and door brushes. Select one to pan back to it. Regain sight to check its current routes and ink supply. Finish an action on the marginal lantern to open it and spot foes up to five tiles away for the rest of the battle. The chapter has its own continue slot on the title screen.

Enable **Blot out ink roads** to cut a crossing behind the company. Once the entire span is in sight and empty, a unit on either bank can blot it out for one action. The original inkwell can redraw the road. Try **The ink behind us** in Debug.

While playing **The Unwritten Road**, enable **Debug mode** in Options. In Debug tools, choose **Choose an experiment setup → The hidden ink well**. Sera can reveal the crossing from her starting square, and Oren can move onto the well and paint it. Turn Debug mode off to restore your original campaign.

**The Last Margin** is a 34 × 24 manuscript battle. Open **Campaign editor → Open drafts → Copy The Last Margin**. Paint a crossing on each of two ink rivers and evacuate through the Outer margin or the Knife slit. The southern crossing on the second river keeps the far bank in sight once painted. Inspect its nib to preview the area it will reveal. Bring wounded allies along and watch for riders behind you. The final exit determines the closing scene. The chapter has its own continue slot and an editable copy in the campaign library.

## Campaign editor

Chapter 19 has an optional courier mission. Enable **Courier objectives** to take the scales ledger out of the eastern office and carry or relay it to the west road. **G** locates the ledger and its receiving station.

Open **Campaign editor** from the title screen or Debug tools. Start a new draft or copy Poem’s campaign from **Open drafts**. Organize up to 32 chapters, paint terrain, place enemies and reinforcements, and write briefings and dialogue. Edit the roster and bonds, choose the recruits who arrive at section breaks, and set the starting rules, legacy supplies, and rewards for permanent losses. [Campaign editor guide](docs/campaign-editor.md)

Use **Save draft** for the local library and **Transfer JSON** to copy a campaign between the browser and macOS builds. **Play from start**, **Play chapter**, and **Resume playtest** use a save tied to that edition of the draft. Return to the editor from the war council, battle menu, or ending.

**Open drafts → Copy The Roads Between** opens the complete 26-chapter chronicle for editing or individual chapter playtests. **Copy Poem with the Valley battle** opens the earlier 13-chapter route. **Add valley battle** inserts that tactical board in any draft. Set terrain in Route to carry earlier chapter pins onto later war tables. In Poem’s original campaign, reach Crown Approach and open **Route → Unroll the war table** to try the encounter with the current company.

**Open drafts → Copy The Binder’s Folio** opens all three manuscript battles and their linked outcomes. **Support fog of war** allows an authored chapter to use the **Fog and scouting** rule. **Starting sight** previews opening visibility for the current playtest deployment.

On the war table, each standard shows its current holder on its flag and terrain card. A furled flag marks an unheld standard. After a Valley victory the camera returns to the atlas as the grid fades and earlier chapter seals reappear. Click or press **Tab** to go directly to the result.

## Controls

These controls apply to campaign battles; menus and the visual workshop have their own context-sensitive actions. The attack forecast shows a numbered strike order; counters and follow-ups occur only while both units remain standing.

| Action | Control |
| --- | --- |
| Select a unit, move, or choose a target | Left-click |
| Move the map cursor | Arrow keys |
| Select a tile or confirm a forecasted attack | Enter |
| Cycle ready allies | Q / E |
| Cycle enemies in attack range while a forecast is open | [ / ] |
| Wait with the selected ally | W |
| Cancel a drop choice, selection, or uncommitted move | Right-click / Escape |
| Rescue a downed ally | Select an adjacent ready ally, then click the gold patient tile or choose Rescue & triage |
| Find downed allies | Choose Next downed ally or press K. The cursor visits the shortest bleed countdowns first, then carried allies |
| Find a withdrawal exit | Choose Next exit or press G to cycle through the marked exits |
| Place a carried ally | Rescue & triage → Choose drop tile, then click a gold tile or press Enter |
| End the player phase | Space |
| Toggle enemy threat ranges | R |
| Keep the selected enemy’s reach visible | T, or **Track** in its sidebar |
| Open or close the battle menu | M; Escape also closes it |
| Open or close the atlas during a Valley battle | V; choose **Atlas** on the map to open it |
| Zoom the tactical map | Mouse wheel / + / − |
| Pan the tactical map | Middle-button drag |
| Zoom in on the selected unit or the company leader | F |
| Fit the whole battlefield | Home |
| Frame your standing company | Shift+F |
| Toggle the field map | I |
| Focus the field map | Shift+I |
| Skip an ink-road or paper-fold escape animation, chapter card, phase announcement, combat scene, or casualty card | Tab |
| Play combat animation at double speed | Hold Shift, or click **Fast ×2** to toggle |
| Inspect 3D combat at half speed in Debug mode | Hold Z |
| Reveal or advance dialogue | Fresh Space / Enter |
| Read revealed lines in the current conversation | H or **History**; H / Escape returns |
| Apply Options or return from save transfer | Fresh Escape |
| Skip the current dialogue sequence | Fresh Escape |

With a standard gamepad, use the **D-pad** to move the battle cursor, **A** to select or confirm, **B** to back out, and **LB / RB** to cycle ready allies or compare targets in an open attack forecast. Press **Y** to focus the order panel, then use the D-pad and **A** to choose an order. **B** returns to the field. Press **X** for enemy ranges and **Start** for the battle menu. During an animation, **Start** skips it. In dialogue, **A** reveals or continues and **Start** skips the scene. In a browser, press a controller button after the game has focus so the browser can detect it.

Recruits change expression during campaign scenes and support conversations, including the six Common Charter arrivals.

History pauses text reveal while you reread the current conversation and returns to the same position. Arrow keys, Page Up/Down and Home/End scroll the transcript. Dialogue keys act once per fresh press; held keys do not dismiss following lines. Menu back-navigation also requires a fresh Escape for each level. Enter or Space activates **Skip scene** when that button has keyboard focus.

Click an enemy to inspect its stats and reach. **Track [T]** keeps that enemy’s range visible in purple while you choose allies; it updates with movement and clears when the enemy falls or a new attempt begins. You can track several foes independently of the all-enemy **R** overlay. These map annotations are temporary and excluded from saves. The terrain card follows the pointer or keyboard cursor and shows movement costs and bonuses. Keyboard cursor movement keeps distant tiles in view; map zoom and pan are preserved when returning from combat. Chapter and casualty cards also accept a click to skip. Full combat scenes have **Fast ×2** and **Skip** buttons between the health panels; speed toggles last only for that exchange and clear when the app loses focus. Skip during the opening map zoom returns directly to the map without revealing the combat arena.

## Campaign guide

### Roster and objectives

- **30 regular recruits across 8 starting classes** in The Roads Between. Recruits have portraits, dossiers, battle calls, casualty dialogue, and epilogues.
- **26 authored chapters** in The Roads Between, including the Valley battle fought on the campaign atlas. The original 12-chapter Poem, the three-chapter Binder’s Folio, and each standalone tome chapter have separate local saves.
- Named enemy commanders have individual portraits, model palettes, critical calls, and clickable crown markers on the map.
- Persistent levels and experience, deployment selection, and an experimental permadeath toggle.

### Equipment and combat

Open a recruit's portrait at the war council, then **Equipment**, to choose from 27 weapons and staves. Supplies unlock by chapter. Enable **Supply convoy and trading** to limit specialty stock and pass individual items between recruits. Each alternative previews the recruit’s resulting attack or healing and effective speed, with changes from their equipped item. Enemy equipment appears in models, inspection panels, and forecasts.

The release campaign offers ten staves. Lantern arrives at Chapter 2, Reed Crossing, and Commons enables group healing at Chapter 10. Waymark can Recall an ally with four charges, Solace wards against magic with six charges, Horizon can Warp an ally with three charges, and Vesper has four uses for treatment or Sleep. Recall can bring a downed recruit into reach of another ally for carrying or treatment. Their bleed countdown continues until someone helps them. Debug and custom campaigns retain the full staff catalog, including the **One phase to bring Sera home** experiment.

Every item has its own inventory artwork. The arsenal, company cards, selected-unit panel, forecasts and combat HUD show the icon for the actual equipped weapon, spellbook or staff. Legacy supplies and the Debug equipment chooser use the same icons.

**Permadeath** starts off in the release campaign setup. Either setting gives fallen allies a rescue window. With Permadeath on, every committed action is saved, expired casualties stay lost, and defeat returns the company to its section rally point. With it off, casualties withdraw for the battle and Lyra’s defeat returns the company to chapter preparation. Two Phase Recalls are available per battle with Permadeath off. A locally saved permanent run rejects older codes for that same run, including any code that omits a committed loss. Memorials and relief arrivals follow the story.

When a downed ally will bleed out at the end of the phase, choose **Review losses** to see the expected withdrawal, recovery penalty, permanent loss, or regroup. Choose a ready ally’s rescue or revival option to put the cursor on a tile where they can intervene.

Debug and the campaign editor expose independent campaign experiments: section restarts, increasing enemy preparation after resets, rescuable downed allies, stronger enemy forces, death-triggered legacy supplies, and sacrifice costs/openings. Choices on the new-campaign screen remain a draft until you begin; cancelling preserves the current rules and save. Beginning applies the selected switches to a fresh company, and the first deployment saves them. Harder forces also add a healing Field Warden to fresh deployments in chapters 5, 9 and 12; camp announces their presence. See the [experiment rules and initial balance measurements](docs/campaign-experiments.md) for the exact behavior and current limits.

Use **Debug tools → Stage a combat encounter** to inspect a fight or healing action. The original campaign also offers eight quick starters. Press Enter to preview an attack, then Enter again to confirm; healing takes one press. These replace only the temporary Debug campaign and retain your model and combat-display choices. During a Debug battle, **M → Combat encounters** reopens the list; Escape returns without changing the current position. Its current/revised buttons compare whole model sets inside Debug without changing the campaign’s presentation preference.

Choose **Debug tools → Replay dialogue** to preview any chapter opening or closing and all 39 support conversations, including locked ranks. Turn on **Apply current campaign losses** to preview survivor dialogue for the current Debug roster. Replays use the usual portraits, backdrops, text speed, and history. They leave campaign progress and bond ranks intact.

Under **Choose anyone in the company**, select one of the 30 regularly scheduled recruits in The Roads Between or one of the 24 in the original campaign. Choose the base class or either promotion, then **Stage chosen recruit**. Editor campaigns use their authored rosters and maps. Promoted starters receive ordinary growth to at least level 10 and the normal training bonuses. The displayed chapter respects the recruit’s arrival; equipment and combat rolls remain ordinary. Your selection stays available when you return to compare model sets or replay the same seeded encounter.

The battlefield chooser lists every chapter in the active campaign. Chapters before the recruit or equipment becomes available are disabled. **Suggested battlefield** retains the original starter location; choosing a chapter uses its actual tactical map, enemies, combat scenery and lighting. Allies receive normal growth to at least the displayed chapter level, so changing battlefields can change combat odds. If a new recruit or item makes your selected chapter unavailable, the chooser returns to the suggested battlefield. Browsing choices changes no campaign progress; **Stage chosen recruit** replaces only the Debug sandbox.

Turn on **Face the chapter commander** to stage an attack against the named commander on the selected battlefield. This plays their first-encounter line and uses the chosen recruit, equipment, and seed. Selecting a staff user returns the chooser to a healing setup.

Enable **Debug mode · temporary sandbox**, then open **Debug tools**, to try these safely. Tools load any chapter, set a reproducible combat seed or reset pressure, heal or revive the company, make a selected ally fall, and exercise the actual reset/section-retreat path. Experiment reports include a restore code for the current position and up to 64 recent battle/checkpoint changes, with RNG before/after and save outcomes. This history is held only for the current Debug session and is not included in save-transfer codes.

**Choose an experiment setup** offers seeded starting positions, including a last-use weapon, a dance relay, a paired bridge defense and a three-staff exercise. Search by setup name, chapter, location or rule. The last-chance rescue begins with Oren one tick from bleeding out and Ivo’s action already spent, so carrying Oren preserves the chance to heal him next turn. **Rescue or retry at Old Aqueduct** starts Chapter 8 at pressure one. You can save Lyra and Tarin through healing and carrying, or let the phase end and redeploy on the same map at pressure two. Each setup explains its switches and actions. Starting one replaces the temporary sandbox, where you can still change every rule independently. Debug saves use a separate slot. Turning Debug mode off restores the campaign state from when you enabled it, including unsaved progress.

Combat includes weighted terrain movement, occupancy, the weapon triangle, critical hits, counters, and speed follow-ups. Equipment weight reduces combat speed. A four-point speed advantage grants a follow-up. Physical attacks check Defense, while magic checks Resistance. The default averages two rolls for a weapon hit. Enable **One-roll weapon accuracy** to use the displayed chance directly. Hover over **HIT** to see the actual chance per strike in either mode.

**Seamfinder** and **War hammer** triple weapon might against armored Knights; **Rider-stop pike** does so against mounted Riders. Forecasts show effective attacks and counters. Pale cross and golden objective tiles restore 6 HP at the start of a player turn.

Presentation includes weapon-specific projectiles, distinct Ember/Gale/Thunder spells, continuous counters and follow-ups, critical portrait accents, animated health meters, and terrain-matched arenas. Full 3D battles begin by enlarging the engaged map sprites before the transition covers the battlefield. Options let you choose full 3D, player-only, or quick-map battles.

Each named commander speaks the first time they fight your company. The line changes for a recruit with a connection to that chapter. The portrait caption appears in 3D and Quick map combat. Press **Tab** to dismiss it.

### Promotions and supports

At level 10, open **Advanced training** in a recruit's dossier to compare two permanent promotion paths. There are 16 advanced paths across the eight base classes. Training retains level, experience, and equipment, and costs no consumable.

The roster has 39 support conversations across 13 partnerships, including Maelin and Tovin if both join. Fighting or healing within two tiles of a partner earns one point per pair per turn, capped at three per chapter. Camp cards show when a conversation is ready. Open **Support conversations** in the dossier to read or replay it.

Read support ranks grant +5 Hit/Avoid per rank while the partner is nearby. Rank A also adds one damage.

Pairs who read their Rank A conversation and both reach the ending share an epilogue. The company record also keeps the names of recruits lost along the way. Each of the six Common Charter recruits has a survivor passage and a memorial tied to a specific battlefield event. For example, escorting Pella to shelter at the kiln changes what the company remembers about Meret.

### Character viewer and workshop

Open **View character** from a dossier to rotate a recruit's 3D preview and choose attack, reaction, defeat, or finishing poses. Staff users can preview healing. **Run / trot** loops the combat gait in place while you rotate or zoom the outfit. **Play again** restarts the selected action; **Escape** returns to the record or training choice.

In the model viewer, press **+** or **−** to zoom and **Home** or **0** to restore the fitted view. You can also scroll to zoom and double-click to fit.

The viewer’s **Original models** and **Revised models** choices only affect that preview. Switching keeps selector focus, facing and zoom, and restarts the selected action when supported. **Use current settings**, or reopening the viewer, returns to your Options or Debug appearance choice.

Choose **Critical attack**, **Critical shot** for archers, **Critical cast** for Arcanists, or **Critical throw** with a javelin to replay the complete preparation and strike. Revised sword, axe, bow, spear and spell users also offer a **Finishing flourish**. In Debug source studies, melee fighters and Rangers can aim at standing or mounted targets; Wardens can choose standing or mounted allies. Styled characters look toward the selected target, and changing it preserves the selected critical action or healing preparation. Choose Target: none to clear both aim and gaze.

New profiles start with **Revised models** for the full company and ordinary enemies. Choose **Original models** under **Options → Character models** to switch. The setting is stored on this device, separately from campaign records. Debug tools also offer independent class switches and source studies for all eight anonymous enemy classes, with equipment and original faction styling. The revised sword fighters include a fitted point-first estoc thrust. All revised character classes hold a stronger recoil for critical hits; compare **Hit reaction** and **Critical reaction** in the character viewer. All twelve named commanders retain their individual colors and insignia on the revised bodies. Unlisted promotion paths, commanders and equipment use the original models.

These recruits retain revised bodies after advanced training:

| Recruits | Promotion paths | Fitted details |
| --- | --- | --- |
| Lyra, Cassian, Rhea | Standard Bearer / Dawnblade | Mantles, tabards and sashes |
| Nell, Silas, Yuna | Sword Dancer / Oathkeeper | Mantles, armor and moving cloth |
| Sera, Ari, Faye | Sharpshooter / Pathfinder | Bracers and rigid belt pouch |
| Mara, Dax, Hale | Stormbreaker / Trailguard | Layered shoulders, bracers and tabards |
| Oren, Petra, Rook | Bastion / Sentinel | Armor, cloth and Bastion shield rim |
| Tarin, Vela, Noor | Star Sage / Spellwarden | Articulated front stoles and original folios |
| Ivo, Esme, Galen | Luminary / Wayfarer | Long stoles, split sashes and rigid belt pouch |
| Bram, Una, Elian | Outrider / Iron Lancer | Mounted shoulder armor, bracers and leg-following cloth |


The title screen's **Character & map workshop** runs a separate skirmish with the same animated sprite foundation over either 2D tiles or 3D terrain. It does not write campaign saves. See the [reusable sprite package](visuals/README.md) for its preview scene, controls, and integration contract.

### Prototype status

The full campaign is implemented, but visual quality and balance still need review. Combat figures combine original procedural outfits with optional licensed skeletal bodies and fitted animations. Portraits are generated illustrations. Character art and animation need further refinement. Voice acting and multiplayer are outside the current build.

Automated campaign coverage does not replace a complete human balance playthrough. Rendered review of the latest presentation changes and browser performance measurement are also pending.

## Saves and options

Saves are local to the device and, in a browser, the browser origin. The game supports saving during the player phase and at camp, with autosaves after actions. Saves include RNG state, validate loaded data, retain the previous save as a backup, and move changed map layouts back to preparation.

Browser storage can be cleared by the browser. Returning to the war council restarts the current map from its pre-battle roster.

### Transfer a save

1. Choose **Transfer a local save** on the title screen or at the war council, or **Transfer code** from the battle menu or result screen.
2. Copy the `POEM1:` code. Battle transfer exports the live state and returns to the same map.
3. In the destination build, open the transfer screen. Paste the code or choose **Open code file** to select its text file, then choose **Import pasted code**.

To import a campaign draft’s code, start the matching draft version in **Campaign Editor** and open transfer from its war council. Open transfer from the title screen for a code from a built-in chronicle.

In a browser, **Open browser copy / paste** provides a native text field. Paste there, choose **Use code**, then **Import pasted code**. Nothing is uploaded.

Failed autosaves display a warning and a phase-status marker. Keep the game open and use a transfer code to preserve current progress if device storage cannot be written.

### Preferences

**Options** is available from the title screen, war council, and battle sidebar. Fixed **Presentation**, **Audio** and **Campaign** shortcuts jump to the corresponding settings and keep keyboard focus visible. Use **Find a campaign rule** to search by rule name or effect. You can set the starting speed for 3D battles, music and effects volume, dialogue speed, and automatic phase ending. The **Fast ×2** button overrides the speed for the current exchange. Preferences are stored on the device separately from campaign saves.

Choose **Listen to campaign music** in Options to open the music room. Select a theme to see where it plays in the campaign, then switch between **Calm** and **Ablaze** without restarting it. The room uses the current music volume. Returning resumes the campaign music where it was paused.

The score blends into Ablaze as the tactical camera zooms into weapon combat. Quick Map begins its blend as the exchange starts, and staff close-ups begin theirs as the arena appears. Returning to the map or skipping an exchange brings back Calm on the same playhead. The blend takes about 450 ms at every combat speed.

Reed Crossing, Greywood, and Glass Harbor have their own quiet battlefield ambience. It continues through the switch to 3D combat and follows the **Effects** volume.

## Development

Run commands below from the repository root. Python 3 is required for the test runner and packaging tools. Node.js runs browser checks. FFmpeg packages the lossless soundtrack for the Web build. NumPy supports optional audio and texture generation, and Pillow is also needed for texture generation.

The [project configuration](project.godot) selects the Compatibility renderer for browser parity and a 1440 × 900 logical viewport. Keep gameplay rules independent of presentation.

| Area | Entry points |
| --- | --- |
| Simulation, actions, campaign state, and persistence | [rules.gd](scripts/rules.gd) |
| Pathfinding, enemy behavior, and automated play planning | [tactics.gd](scripts/tactics.gd) |
| Menus, input, board rendering, and orchestration | [main.gd](scripts/main.gd) |
| Roster, classes, and chapters | [campaign.json](data/campaign.json) |
| Dialogue, biographies, and epilogues | [story.json](data/story.json), [characters.json](data/characters.json), [casualty_lines.json](data/casualty_lines.json), [campaign_trial_scenes.json](data/campaign_trial_scenes.json) |
| Promotions and support conversations | [promotions.json](data/promotions.json), [supports.json](data/supports.json), [supports.gd](scripts/supports.gd) |
| Map sprites and reusable renderers | [campaign_map_unit.gd](scripts/campaign_map_unit.gd), [visual package](visuals/README.md) |
| Map navigation and tactical overlays | [tactical_camera.gd](scripts/tactical_camera.gd), [map_overlay.gd](scripts/map_overlay.gd), [terrain_card.gd](scripts/terrain_card.gd) |
| Combat actors and playback | [fighters.gd](scripts/fighters.gd), [fighter_actor.gd](scripts/fighter_actor.gd), [combat_playback.gd](scripts/combat_playback.gd) |
| Combat framing and feedback | [combat_camera.gd](scripts/combat_camera.gd), [combat_hud.gd](scripts/combat_hud.gd), [combat_transition.gd](scripts/combat_transition.gd) |
| Scenery and static batching | [scenery.gd](scripts/scenery.gd), [static_batch.gd](scripts/static_batch.gd) |
| Optional authored combat models | [combat_models.gd](scripts/combat_models.gd), [model catalog](data/combat_models.json), [integration guide](docs/combat-models.md) |

The authored combat-model catalog starts empty; procedural actors remain the fallback. See [art direction](docs/art-direction.md) and [visual requirements](docs/visuals-2d/README.md) for asset provenance and production targets.

### Authoring tools

The `section_starts` list in [campaign.json](data/campaign.json) gives the zero-based chapter indices of the rally points. Start with `0` and list later starts in chapter order. In [campaign_trial_scenes.json](data/campaign_trial_scenes.json), append the same index to `relief_`, `memorial_`, and `retreat_` when authoring a section’s scenes.

Each chapter’s `route_position` places its seal on the illustrated route. Coordinates run from `[0, 0]` at the upper left to `[1, 1]` at the lower right. The route offers a separate reached-chapter list when the seals overlap.

Each chapter’s `score_theme` selects a Calm/Ablaze pair by ID from [themes.json](assets/audio/themes.json). Chapters can share a theme across section boundaries. An omitted or unknown ID uses the catalog’s `first_chapter` defaults. A theme without `first_chapter` plays where a chapter names it explicitly. The music room shows the resulting chapter assignments.

A chapter’s optional `lighting` object overrides its environment palette. Use hex colors for `sun`, `top`, and `horizon`, and nonnegative numbers for `energy`, `ambient`, and `haze`. The map and arena share the resulting palette. Omitted or invalid values inherit the environment defaults.

- [author_maps.py](scripts/author_maps.py) authors map geometry, deployment, squads, landmarks, and tactical briefings.
- [index_sprites.gd](scripts/index_sprites.gd) generates sprite-region metadata from alpha bounds without modifying source images.
- [package_visuals.py](scripts/package_visuals.py) creates a clean starter project and `build/Reusable2DVisuals.zip` for reuse in another game.
- [generate_score.py](scripts/generate_score.py) renders the initial score and effects. [render_campaign_music.py](scripts/render_campaign_music.py) renders the later campaign themes and the Valley score. Both require NumPy. Populate the local sample cache with [fetch_score_samples.py](scripts/fetch_score_samples.py). The initial generator also supports `--synthetic` for oscillator-only rendering.

**Regeneration warning:** [generate_content.py](scripts/generate_content.py) is a legacy full-content generator. Running it overwrites campaign data, original placeholder sprites, and audio. Use focused authoring scripts for normal edits.

## Testing

After importing the project in the editor, run all default Godot suites:

```sh
GODOT_BIN=/path/to/godot python3 scripts/test_local.py
```

Replace `/path/to/godot` with the executable for Godot 4.5.1. If `godot` is already on your `PATH`, omit `GODOT_BIN`.

Run selected suites by passing their names:

```sh
GODOT_BIN=/path/to/godot python3 scripts/test_local.py rules saves controls
```

The [runner](scripts/test_local.py) writes logs to `build/logs/`, stops promptly on script errors, and uses a 90-second deadline by default. Suites that play many encounters get longer deadlines. Default suites cover rules, movement, persistence, campaign progression, controls, menus, audio, and presentation. The [campaign suite](tests/test_campaign.gd) checks 72 chapter victories across three seeds, both promotion branches, and a complete permadeath campaign with saved casualties.

After exporting and packing the Web build, `node tests/test_web_loading.cjs` checks its actual startup script with DOM/engine doubles: progress, successful dismissal, retained canvas and safe failure notices. The full build command runs this automatically. It does not open a browser or verify rendered appearance.

For a one-off headless check against a staged save, use the same deadline and script-error handling as the suite runner.

```sh
python3 scripts/test_process.py --timeout 30 -- godot --headless --path . --log-file "$PWD/build/rehearsal.log" --script build/rehearsal.gd
```

The Python score-render check is separate from the default runner. It requires NumPy and the cached instrument bank:

```sh
python3 tests/test_score_render.py
```

To generate local QA checkpoints, run:

```sh
mkdir -p build/logs
godot --headless --log-file "$PWD/build/logs/qa-saves.log" --path . --script scripts/make_qa_saves.gd
```

Transfer codes are written to `build/qa-saves/`, which is ignored and excluded from release archives.

## Builds

### Export templates

Use the official **4.5.1** export templates to match the engine. The checked-in [export presets](export_presets.cfg) expect these local files:

| Downloaded template | Local path |
| --- | --- |
| `web_nothreads_debug.zip` | `.tools/templates/web_debug.zip` |
| `web_nothreads_release.zip` | `.tools/templates/web_release.zip` |
| `macos.zip` | `.tools/templates/macos.zip` |

Alternatively, clear the presets' custom template paths and install the standard templates through Godot. Templates are not checked in.

### Build and validate both targets

```sh
GODOT_BIN=/path/to/godot scripts/build_local.sh
```

The [build script](scripts/build_local.sh) imports assets, validates the model catalog, runs all default suites, exports and postprocesses the browser build, tests its packed resources, and packages macOS.

The Web preset uses the postprocessed loading page for the dawn painting. Run the build script for the final browser loader and cover. The macOS preset uses the engine’s startup splash.

For a focused development build, pass the affected suite names explicitly:

```sh
GODOT_BIN=/path/to/godot scripts/build_local.sh iris_palette face_blink authored_identity
```

This replaces the full test run with those suites. If you already ran the relevant source suites, use `scripts/build_local.sh --export-only`. Both forms import assets, check the combat model catalog, run the browser loader and packed-resource checks, and verify the archives before replacing the ZIPs. On macOS the script also checks the application signature. Omit suite names for the complete regression, or use `--help` for command usage.

Each checkout runs one export at a time. The next run clears abandoned release staging after the previous export processes exit.

| Output | Purpose |
| --- | --- |
| `build/web/` | Browser files to serve locally |
| `build/Poem-Web.zip` | Browser archive with local serving instructions |
| `build/native/Poem.zip` | macOS application archive |
| `build/logs/` | Import, test, and export logs |

### Preview data and gameplay changes in the browser

After a successful browser build, export a temporary data pack using the existing loader, engine and score files. Import any changed assets in Godot first. Changes to the loading page, Web JavaScript or soundtrack need a fresh browser build.

```sh
GODOT_BIN=/path/to/godot python3 scripts/preview_local.py
```

Open `http://127.0.0.1:8061`. Use `--port` to select another port. Press **Ctrl+C** to stop the server and clear the temporary pack. On macOS and Linux, the next preview also clears abandoned packs from the same checkout after an interruption. The packaged builds stay available at their usual paths.

### Export individual targets

With `godot` on your `PATH` and assets already imported:

```sh
mkdir -p build/web build/native build/logs
godot --headless --log-file "$PWD/build/logs/web.log" --path . --export-release Web
python3 scripts/pack_web.py
godot --headless --log-file "$PWD/build/logs/native.log" --path . --export-release macOS
```

Run [pack_web.py](scripts/pack_web.py) after every Web export. It compresses the WASM engine for browser-side decompression through `DecompressionStream` and converts the exported loading image to lossless WebP. It also adds the loading panel and builds lossless score pairs. The browser downloads each pair when its theme is first played and schedules both stems on a shared audio clock. The files can be served by an ordinary static server. Individual exports do not run the test suites or create `build/Poem-Web.zip`. [Loading markup](web/loading-panel.html) · [Loading styles](web/loading.css)

## Assets and credits

Story, music composition, raster illustrations, and procedural 3D figures are original prototype work. The campaign draws on fourteen 32-bar stereo themes. Each has Calm and Ablaze arrangements on the same sample timeline. *The Weight of One Sack* returns in chapters 14, 19 and 22 as the grain moves from the landing to the scales and the witnesses read its tally aloud. Combat, healing, and phase cues have separate effects.

- Font license: [SIL Open Font License](assets/fonts/OFL.txt).
- Instrument recordings: [CC0 license](assets/audio/VSCO-LICENSE.txt), [credits](assets/audio/VSCO-CREDITS.txt), and [source paths and hashes](assets/audio/orchestra-sources.json).
- Generated art: [prompts and provenance](docs/art-direction.md) and [portable sprite generation records](visuals/source/generation-prompts.json).

Font and instrument licenses and credits are included in the local exports.
