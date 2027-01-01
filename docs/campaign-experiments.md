# Campaign experiments

These independent switches are available in Debug, custom campaign drafts, and earlier saves. The normal title entry uses the curated release rules. Existing saves retain their chosen switches. Permadeath remains a separate toggle. Debug mode creates a temporary sandbox with a different save slot; disabling it restores the original live campaign. Use **Open debug tools** to load a chapter, make a selected ally fall, heal/revive units, or test the real retreat path.

From the title screen, open **Options → Debug mode → Open debug tools → Choose an experiment setup**. The chronicle selector opens built-in positions from The Roads Between, Poem, and The Binder’s Folio. The same search carries across the selection. Each setup saves in its chronicle’s Debug slot. Turn off Debug in Options to return to the title and your campaign.

In Debug, choose any combination of the experiment switches and permadeath before **Begin the chronicle**. The screen starts with the current rule choices, including selections made in title Options. Editing this screen is a draft: cancelling changes no chosen rules or save file. Beginning creates a fresh company with those switches, clearing earlier casualties, credits, pressure and other consequences. The first deployment saves the selected configuration. Starting inside Debug still uses only its separate slot.

Debug opens with campaign controls first. The fixed **Campaign experiments** and **Character studies** buttons jump between sections and move keyboard focus to the first control. Model comparisons and rig previews remain available below the campaign tools.

Choose **Checkpoint A** or **Checkpoint B** and use **Save experiment checkpoint** to remember the current war council or battle position, rules and combat seed. Keep the same starting point in A and save an alternate setup in B, or use both to keep separate experiments ready. **Restore experiment checkpoint** returns to the selected position. Both points remain reusable until you exit Debug mode. Each restore writes to the Debug save slot and appears in the experiment report.

Once both slots are filled, choose **Compare checkpoints A and B** to see each saved position, seed, pressure, credits, permanent losses, and rescue countdowns side by side. The comparison identifies changed campaign switches and tells you whether the saved random streams match. Open **Last chance rescue** and save A before ending the phase to compare with a B checkpoint after Oren’s death.

The casualty card names the effects earned by that loss. Legacy awards show the credit and any volunteer who joins. A sacrifice can show the company’s attack bonus and recovery on redeployment. A downed recruit keeps the rescue cue while their countdown is active.

The battle forecast shows what an ordinary hit sequence can do. **Downed if hits land** leaves a rescue opportunity. **Lost if hits land** marks an immediate permanent loss. **Defeat if hits land** warns that the fall can end the battle. A healed passenger can keep fighting after their carrier falls and releases them.

The debug seed control accepts whole numbers from 0 through 2147483647. **Apply seed to next rolls** changes the sandbox’s random stream immediately. Loading a chapter, clean-resetting a battle or reviving/resetting the company reuses that seed; ordinary penalty retreats follow the campaign’s restart rules. The same seed, settings and sequence of actions reproduce the same results.

**Test pressure and reset battle** accepts pressure 0–10, enables enemy preparation and rebuilds the current chapter using the selected seed. It keeps other trial switches and the consequence ledger. Load the chapter first, then choose pressure; a fresh-roster chapter load clears earlier consequences. The company experiment panel and debug report show the stat bonuses, held tonics and raider advance that will apply on the next deployment.

**Raise company and reset battle** raises currently available recruits to a chosen level, using ordinary growth and the selected combat seed. It never lowers a level, revives permanent losses, unlocks future recruits or removes a promotion. The section checkpoint remains unchanged, so a penalty retreat can still rewind this training. To start lower, load a chapter with a fresh roster; return to preparation to choose promotions once recruits reach level 10.

**Test selected ally falling** accepts only standing allies, so repeated testing cannot turn a permanent casualty back into a downed recruit. **Set rescue countdown** sets an uncarried downed ally’s remaining player-phase endings, from one up to the campaign’s rescue window. The standard window is two phases and authored campaigns can set up to four. Carried patients are paused and excluded. These actions use only the debug save slot.

**View experiment report** shows the chapter, phase and permadeath toggle, followed by fallen allies, patients awaiting rescue, carried allies, next-deployment recovery, reset pressure and credits. The JSON records the rules, seed, current random state, casualties, pressure, combatants, and the last 64 recorded actions. Choose **Save report JSON** to export the displayed record to a local file. The suggested filename includes the chapter, position and seed. Use **Copy restore code** to copy just the code for restoring that position in another Debug session.

With Debug enabled, choose **Transfer a local save → Open code file** and select the experiment report. Poem puts its restore code in the text field. Choose **Import pasted code** to load it into the current Debug slot. For an authored campaign, start the matching draft before opening its report.

**Choose an experiment setup** includes three positions that use the ordinary phase, result and battle-menu controls. With the default combat seed `472019`, **Enemies prepare after Lyra falls** starts Lyra at 1 HP on the bridge approach. End the phase and regroup after the defeat. **Retreat with a permanent loss** starts at Glass Harbor with Oren lost. The battle menu returns you to Kingsroad with his legacy credit intact. **Sacrifice & recovery** starts Oren exposed and the Ash guard wounded. End the phase, then move Sera to (4, 5) and attack the guard at (5, 6). Start that setup again and turn off **Sacrifice costs & openings** in Options to compare the forecast, shot outcome and Oren’s subsequent deployment.

With reset pressure enabled during a battle, the report shows the chapter, pressure and number of raiders that would advance after a retry. Choose **Compare enemies** to see each enemy’s tile, health, attack, speed, defense and held tonics at that destination. A changed field shows its pressure-zero value followed by the retry value. The copied report keeps both values under `retry_deployment`. The preview uses the rally point selected by the campaign rules.

With **Enemies prepare after resets** on, each pressure point normally advances chest and supply raid orders by one enemy phase. A raid can start as early as phase one, once its raider can act. Named raiders on the board can use their preparation moves to close in on the target. At the Bent Mile the Toll chest porter gets his order on phase three after one retry. The Foraging gang still arrives on phase three. **Preview next attempt → Compare enemy preparations** shows both dates after a defeat. Try **The porter left early** in Debug.

**Choose an experiment setup → Last chance rescue** starts Oren downed with one player-phase ending left, Lyra beside him and Ivo already spent. Save an experiment checkpoint before acting. Select Lyra, then Oren, and choose **Rescue Oren** before ending the phase. After the enemies act, move Lyra west beside Ivo, select Ivo and use **Rescue & triage → Heal carried Oren**. The countdown stays paused while carried, and healing returns Oren with his action spent. Restore the experiment checkpoint and end the first phase to observe the committed loss from the same position and seed. Both branches use ordinary rules and the separate Debug slot. The original rescue tutorial remains available with everyone ready.

With a ready staff user selected, a carrier’s tile turns green when their passenger can be healed. Click the carrying badge above the carrier to open triage for that patient. **Heal carried** confirms the action. Escape returns to the map with the staff user still selected.

**The last round at Hallow** uses the release rules on Hard with Permadeath on. Finish the fight immediately with Lyra to carry both patients out. To test the first rally, heal Ivo or Sera with Esme, end the phase and finish Prior Ash next turn. The victory record shows who will join at Kingsroad. Tovin arrives if Sera died and Maelin arrives if Ivo died. Both can arrive together. The company still needs the role at the rally and receives no legacy credits.

**The last round at Hallow with recovery** starts with the same positions and seed with Permadeath off. Both patients can return at Kingsroad even if their countdowns expire. Try Phase Recall before the fight ends to recover the opening position.

**Choose an experiment setup → Who answers the loss** places Ivo and Sera at Hallow Abbey with one phase ending left. Select Esme and heal Ivo to test Tovin’s arrival, or heal Sera to test Maelin’s arrival. Lyra can move beside the other patient and rescue them before the phase ends. Save an experiment checkpoint to try both choices from the same position and seed. Return to the war council to read the earned arrival scenes.

In Quick map battles, a lethal hit that leaves an ally at death’s door keeps their figure visible in the wounded pose and shows the countdown immediately. A fallen carrier’s carrying badge clears when the passenger is released. Ordinary defeated units still fade away.

## Terrain and combat skills

The campaign editor, new-campaign screen and Options offer these combat and movement experiments. Both armies use the terrain and combat skills.

| Switch | In battle |
| --- | --- |
| Class terrain costs | Rangers spend one movement in forest and Corsairs spend one on hills. Riders spend three on either terrain. Movement highlights and enemy reach use these costs. |
| Wrath | At half health or lower, the fighter gains 20 critical points. The forecast includes the bonus. |
| Sol | A critical hit heals its attacker for half the HP actually removed, rounded down. Overkill adds no healing. |
| Pavise | A Knight who has not moved takes half damage from a sword, axe or lance. Bows and magic bypass the guard. |
| Far guard | A Bastion who has not moved takes half damage from bows and magic at two or more tiles. |
| Second wind | A Sword Dancer, Outrider or Pathfinder earns a fresh move and action after defeating an enemy with a solo attack once per player phase. |

Enable **Shove and swap**, **Dance**, or **Pass field tonics** to add **Assist an ally** to the tactical command panel. Choose an adjacent ally to see the available actions. Shove displays the destination and checks terrain and occupancy. Swap exchanges both positions, including carried patients. Dance lets a Duelist refresh a spent ally of another class. Passing a tonic transfers a single dose, up to two per ally. Each command spends the helper’s action.

Enable **Smite** to give Knights and Corsairs a two-tile assist. Select an adjacent, grounded ally under **Assist an ally**. Preview the landing and confirm to spend the helper’s action. One water tile can be cleared when the far bank is passable. Both squares must be scouted and clear of units. A carried patient goes with their carrier. The ally keeps their remaining move and action. Try **Across the ferry cut** in Debug to send Sera into bow range.

Enable **Reposition** to guide an adjacent grounded ally past the helper and onto the opposite square. The helper spends their action and stays on their square. The ally keeps their remaining move and action. The landing must be open, passable, and in sight. Partners and patients move with their carrier. In Debug, try **Room on the towpath** to bring Sera into bow range while Oren holds the bridgehead.

With **Covering withdrawal** on, a ready ally can choose **Assist an ally** and bring an adjacent ally one square back. The helper takes the next square in the same direction and spends their action. The ally keeps whatever movement and action they had left. Both need passable landings, and the rear square must be empty and scouted. Passengers stay with their carriers. Try **Last off the service bridge** in Debug to withdraw Arden and the wounded Tem before Mara cuts the span.

Enable **Millwheel Round** to give Wardens the mill workers’ two-part call. Once per deployment, a Warden can sing it to refresh every adjacent spent ally except other Wardens and Duelists. Select **Sing Millwheel Round** to see exactly who will act again. The singer spends their action. Silence prevents singing. The opportunity returns at the next deployment.

Enable **Second wind** for all three eligible promotions, or teach it to an eligible recruit at camp with **Assign combat skills** on. The combat forecast shows when a defeat will earn the extra action. A pair, a planned support strike, or Encircle makes the attack ineligible. An Outrider who earns Second wind gets a full move from the attack tile. If it has already been spent, ordinary mounted retreat can still use any movement left after a subsequent attack.

Try **Ride for the leases** in Debug. Jory reaches the east winch and attacks the wounded Mill watch. His remaining mounted retreat falls short of the lease roll. Second wind gives him the move and action he needs to reach it and stop the East tally detail. Use phase recall to compare the same opening with the rule off.

In the Common Charter, a fighter can spend their action at the raiders’ ferry in Chapter 14, the beacon shutter in Chapter 21, the mill’s shift bell in Chapter 23, or the muster roll in Chapter 25. Reaching the site before its named reinforcement arrives cancels that arrival. Campaign authors can assign this effect to their own tile events.

## Weapon and staff durability

With **Weapon and staff durability** switched on, a specialty melee weapon starts with 18 uses, magic and ranged weapons with 12, and staves with 8. Each attempted strike costs one use, including counterattacks and misses. A successful staff action costs one use. The last use can stop a follow-up or leave a fighter unable to counter again that phase. Both armies draw their unlimited basic gear when their next phase begins.

The 3D scene shows **Spent** beside an exhausted weapon or staff. A sword, axe or lance sheds a few chips if its final close-range strike makes contact. A staff’s crystal dims after its final treatment reaches the recipient. The map reports the spent item when the exchange ends.

In an attack forecast, **Last use if reached** names the numbered strikes that would exhaust their weapons. A miss still spends the use. The weapon keeps that use if the exchange ends before that strike.

Each recruit keeps the remaining uses for each weapon across chapters and equipment changes. At the war council, open the recruit’s **Equipment** page and choose **Repair** beside a worn item. Each recruit may restore one item per chapter. Turning off durability suspends wear and permits use of exhausted items. Turning it back on restores the saved counts.

The Debug setups **One edge left at Cinderford** and **Nell’s relay at Greywood** put the last strike and the battlefield assists within reach on the opening turn.

## Courier objectives

At Windscar Pass, **Courier objectives** makes delivery the victory condition. Use **Locate dispatch** in **Positions** to check the pickup at (1, 5) and the receiving station at (20, 14). The pickup entry names the ally starting there. In **The embassy packet at dawn**, Silas starts on the packet, with Bram beside him. Compare the earned routes for the other slots, or swap Bram into slot two so he can collect the packet himself. With courier objectives off, the company holds the pass for six enemy phases.

Enable **Courier objectives** for Chapter 19, **Weights and Measures**. The original desks and soldiers stay in place. The scales ledger begins in the eastern counterseal room at (13, 2). Bring it to the receiving station on the west road at (0, 8). Look for the brass balance at the office and the green-pennant cart at the handoff. The late escort enters near that road on enemy phase four.

On the pickup square, choose **Collect scales ledger**. A carrier can spend an action on **Assist an ally → Pass dispatch**, or carry the ledger all the way to the station and choose **Deliver scales ledger**. A downed courier drops the ledger immediately. A standing ally can recover a dropped dispatch on its tile or from an adjacent tile while the drop is clear of enemies. Press **G** to locate the dispatch or its destination. A resumed battle keeps the holder or drop position.

At Lantern Quay, **Courier objectives** adds the pilots’ manifest alongside the seven-phase defense. Collect it at the outer sounder’s pier and carry it to the receiving station at the east mooring. The quay ferry shortens the trip with **Field ferries** on. Delivery brings witnesses to the House of Measures and gives the company a separate footbridge over Pale Weir’s feeder channel. Try **Names on the pilots’ manifest** in Debug.

With **Escort civilians** on at Pale Weir, Marta uses that footbridge to reach the gauge house four enemy phases sooner. The north towpath still reaches the house. On Hard, cover her final approach against the Stone road escort. The West Beacon opening reacts to the reading she sends or to news of her detention. Try **The mark at the feeder channel** in Debug.

To author a mission, choose **Add a dispatch** on the editor’s Battle tab. Name it and set the receiving station. Use the chapter’s objective tile or turn on **Separate pickup tile**. **Optional delivery** keeps the primary victory condition and makes delivery available as a battlefield consequence. Enable **Courier objectives** on the Rules tab to use the dispatch. The editor checks that a route connects the deployment area, pickup and receiving station.

## Starting positions

At the war council, choose **Positions** to arrange the selected company before deployment. Select two numbered tiles or list entries to swap them; empty starting tiles can be used too. The preview includes Hard reinforcements and any raider advance from reset pressure. Select a red marker or use the enemy chooser to inspect the prepared enemy’s portrait, equipment, health, effective stats and possible attack reach. Stationary guards show attacks from their own tile; mobile foes include reachable positions. Staff users show healing power and no attack overlay. Selecting a blue starting tile returns to swapping. **All enemy reach** or **R** adds pale red coverage for every prepared enemy while keeping an inspected foe’s reach darker. A **!** on a blue slot marks possible enemy attack reach, including empty starting tiles. These overlays update with the draft and reset when the planning screen closes. Preparing the draft does not advance the live campaign, countdowns or random stream. **Restore default positions** resets the draft; **Cancel** or Escape discards it; **Apply formation** keeps the positions and saves the camp.

Position choices carry forward to the next chapter’s numbered starting tiles. Removing or losing an ally leaves the surviving placements intact, and new selections fill free slots. Experiments that require Lyra still require her deployment, but she can use any starting tile. Old saves without a formation keep their previous placement; loading an active battle preserves its existing unit positions.

Select an occupied starting slot to see the blue squares that ally can reach on the first turn. A small square marks a named field site or signal lamp in reach. Hover over a tile to see its movement cost. With fog active, the preview uses the company’s opening sight. Choose the same slot again to clear the preview or another slot to swap places.

With **Fog and scouting** enabled, the map shades tiles outside the draft formation’s opening sight. Moving a Ranger between starting tiles updates sight immediately, including the enemy picker and the **Scouted reach** overlay. Apply the formation to open the battle with the sight shown in the preview.

Inspect a sentry to see small gold diamonds for their patrol stops. The filled diamond marks the next stop. In fog, the sentry and each stop need to be in the draft formation’s opening sight. If an inspected enemy is outside **Focus starting tiles**, the map opens back out to show where they are.

## Complete combat scene starters

In Debug tools, choose **Stage a combat encounter**. Eight starters cover sword, lance, bow, staff healing, axe, magic, duelist and mounted combat across village, river, abbey, harbor, mountain, observatory and furnace settings. The selected ally and marked target are already in range; press **Enter** to preview an attack and **Enter** again to confirm. Healing takes one Enter press. The initial tactical view stays clear of forecast portraits.

Each starter replaces the temporary Debug campaign. It uses fresh recruits, ordinary growth to at least level 3 or the chapter’s one-based number, standard equipment and the selected combat seed. Permadeath and the campaign experiments are off; action saves are on in the separate Debug slot. Repeating a starter reproduces the same position and random stream. Hits, criticals and victories are not forced. The original campaign is restored when Debug is disabled.

While in a Debug battle, **M → Combat encounters** opens the same list directly. Escape or its Return button goes back to the battle menu without changing the current position. The shortcut shares a row with Options and is absent from ordinary campaigns.

The encounter list offers **Original models** and **Revised models** buttons for all ally and enemy classes. Its status shows whether the sandbox uses the original, revised or mixed set. Debug tools also offers individual class switches. Both controls apply to the temporary Debug campaign. Use **Options → Presentation → All 3D battles** for the full scene, or Quick map mode to compare. The starters exercise the map zoom, chapter scenery, combat camera, health display, soundtrack transition and return through normal gameplay.

The full-company chooser also offers equipment choices for every compatible item, alongside normal equipment. Explicit choices place the target at the item’s maximum range: throwing spears at two tiles, Watchtower bows at three, and Beacon staves at two. The starter uses a chapter where both recruit and equipment are available, then equips the item through the ordinary rules. Its detail text shows the resulting chapter and distance before starting. Recruitment, promotion and equipment choices remain selected when returning to the chooser; changing recruit resets training and equipment. The original eight quick starters retain their normal equipment and placement.

Choose a battlefield to use that chapter’s tactical map, enemies, lighting and close-up scenery. All twelve chapters are listed; those before the recruit or equipment unlock are disabled. **Suggested battlefield** uses the original starter location, adjusted for unlocks. A selected chapter stays selected across model comparisons and compatible loadout changes. An incompatible recruit or item returns it to Suggested battlefield. The details show the training level before staging: chapter changes can alter stats and combat odds, so use the same chapter and seed when comparing models. Browsing the selector does not write a save or change the campaign; staging records the chosen chapter in Debug’s action history.

**Face the chapter commander** places an attacking recruit in weapon range of that battlefield’s named commander. The detail text names the opponent. Confirming the attack plays the normal first-encounter caption. Restaging starts a fresh sandbox encounter and plays the line again. The switch clears when selecting a staff user, so healing continues to target an injured ally.

## Current rules

| Switch | Behavior |
| --- | --- |
| Permadeath | Dead recruits remain unavailable after victory. Read support memories and memorial dossiers remain. Lyra falling loses the attempt. |
| Save every action | Movement, combat, healing, rescue/drop and phase changes save before their presentation. No movement undo. With permadeath, deaths commit during battle and survive retries. Saves include RNG and enemy action flags, so resuming an interrupted enemy phase does not repeat its resolved attacks. |
| Restart the current section | With permadeath on, defeat or a requested retreat returns to chapters 1, 5 or 9. Growth and chapter progress rewind to that section’s checkpoint; recorded casualties, legacy purchases, volunteers, injuries and pressure persist. Lyra must deploy. |
| Enemies prepare after resets | Works with either permadeath setting. Defeat or retreat raises pressure by one, capped at ten. Each pressure point adds 2 enemy HP and 1 power. Enemies begin with two held healing tonics, reduced by pressure, and can use remaining tonics when badly hurt. Non-boss Corsairs and Rangers get up to one legal preparation move per pressure point. They cannot attack during preparation. Lyra must deploy and her death ends the attempt. Reloading an in-progress save resumes it without an additional penalty. |
| Death’s door & rescue | A lethal hit downs an ally for two player-phase endings. They occupy their tile but cannot act, counter or be attacked. A clickable map badge shows the remaining two or one player-phase endings. Any ally on the same or an adjacent tile can rescue them, consuming an action. With a ready non-staff ally selected, click the adjacent downed unit to open their rescue choice and countdown; returning to battle preserves your move. Staff clicks retain direct healing. Carrying pauses bleeding and costs 2 movement. A persistent badge identifies the carrier. Rescue/drop have short skippable map feedback after their action checkpoint. Drop consumes an action and needs a free adjacent tile. Choose **Rescue & triage → Choose drop tile**, then click a gold tile or use arrows/Enter. Escape or right-click cancels the drop choice without undoing the carrier’s movement. Staff healing revives a downed ally with their action spent; a carried healed ally is placed on a free adjacent tile if possible, otherwise remains carried until dropped. Victory evacuates downed allies. A downed unit dropped onto a seize objective cannot secure it; healing them to positive HP can. If nobody can act, the attempt is lost. |
| Rescue loads | Carrying starts at a 2-movement cost. A Knight patient adds one and a mounted rescuer subtracts one. The triage screen shows the cost before committing. |
| Stabilize wounds | A ready adjacent ally can spend one action and one field tonic to extend a downed ally’s last phase by one. Use it once per fall. The patient stays on their tile and still needs healing or rescue. |
| Harder enemy forces | At deployment, enemies gain `6 + chapter index` HP, `2 + floor(chapter index / 2)` power, `1 + floor(chapter index / 4)` speed and `floor(chapter index / 3)` defense. This combines with reset pressure. Fresh deployments in chapters 5, 9 and 12 also add one Field Warden who heals injured enemies. |
| Death events & legacy supplies | With permadeath, each non-lord death commits immediately and grants one legacy credit, once per recruit. The first loss can bring Faye early; the third can bring Noor early. The first permanent Warden loss enlists Maelin, and the first permanent Ranger loss enlists Tovin. They can deploy from the next war council, where their arrival scenes enter Company memories. The war council’s experiment panel offers early shared equipment access: tempered sword (1 credit/1 loss), war hammer (2/2), Watchtower bow (3/3), Rally lance (2/2) and Vigil staff (2/2). Purchased stock cannot be bought repeatedly. Once an item reaches its normal chapter unlock, it says “Available in arsenal” and cannot consume credits. Purchases and enlistments persist through section restarts. |
| Sacrifice costs & openings | The first terminal fall per recruit in a chapter grants surviving allies +2 attack through the next player turn. If they return, they start attempts through the following chapter with 4 HP missing and one tonic instead of two. Base maximum HP and permanent growth are unchanged. Healing can restore the missing health. This works with either permadeath setting. |

The Rally lance and Vigil staff keep early-access choices available into later sections. The lance unlocks normally in chapter 10: compared with the Gatekeeper pike, it trades one might for 15 accuracy and two less weight. Effective speed still has a zero floor. The staff unlocks in chapter 11 and heals 16 HP at one or two tiles, six more than the Beacon staff, but weighs three more. Promotion healing bonuses apply normally. Each early legacy purchase costs two credits after at least two permanent losses; either item is freely available at its normal chapter without casualties. Purchases survive section rewinds and remain usable if the legacy switch is disabled. The arsenal's equipped summary shows healing power for staves. Alternative items preview actual attack or healing and effective speed with signed changes from the equipped item, including promotion bonuses and the zero-speed floor. Locked items can be compared without unlocking or equipping them. These are experimental choices, not a claim that loss rewards are balanced.

Hard support is announced in the camp briefing. Field Wardens use the same healing rules and staff presentation as allied healers, gain no experience, and cannot attack. Inspection shows their healing power and intent; enemy danger overlays still represent attacks. Existing version-6 battle saves retain their exact formation when loaded. Changing the switch affects the next deployment, without inserting or removing units from a live battle.

A paired nine-run heuristic survey compared three seeds across ordinary, hard recovery and committed-section campaigns. Ordinary runs matched exactly. New Wardens performed 22 healing actions; the number of completed campaigns stayed the same, while casualties increased in some runs and decreased in others. This demonstrates support behavior and tactical variation, not a uniformly harder campaign or human balance approval.

The war council marks recovering recruits and previews their actual starting HP; their dossier explains the reduced tonic supply. These previews use the same rules as deployment and disappear when the cost expires or its switch is disabled.

In the release campaign, ending a phase opens the loss review when a permanent casualty or Lyra’s defeat is imminent. Choose an ally’s rescue, stabilization or revival order to see where they can help. **Return to battle** preserves the countdown. The explicit phase-ending command commits the outcome. The same review appears when automatic phase ending would cause the loss.

Gold target tiles identify adjacent allies a selected non-staff unit can rescue; staff targets remain green. The end-phase button warns how many uncarried allies will bleed out, with their names on hover. Carrying or healing them clears the warning. No extra confirmation is added.

With a ready healer selected, point to a green tile or move the map cursor there to see the patient’s HP after treatment. The terrain card marks a downed patient with **Revive**, including when an ally is carrying them.

If a carrier falls with no free adjacent tile, both allies remain at that position. A two-person badge opens a chooser with each ally's health or bleed-out countdown. Escape or **Return to battle** keeps the current selection and movement. Standing allies take precedence for ordinary tile occupancy; the chooser still reaches the patient underneath. The first revival can stand at the shared position. If another ally is already standing there, a second revival needs a free adjacent tile and appears there with its action spent. If no tile is free, healing consumes nothing; rescue remains available, including from the same tile. A healed carried ally can still remain safely carried until a drop is possible. Triage explains a blocked revival and offers reachable revival actions alongside rescue.

Selected units show carrying, recovery and active sacrifice openings in one compact status line. Hover it for the effective carrying movement, bonus duration and recovery explanation.

Staff revival now identifies the recovery at the moment the healing light arrives: **REVIVED · ACTION SPENT** in a close-up, or **Revived · +HP** in quick map feedback. The recovered ally still waits until their next action, including when surrounded and safely remaining carried. Ordinary healing keeps its existing health-only feedback. Skipping does not change the already committed recovery.

Casualty portrait cards distinguish needing rescue, withdrawing and permanent loss. Every recruit has original lines. Lyra receives a withdrawal line. Cards follow both full and quick battles, including bleed-outs, and can be skipped with a click or Tab.

At section breaks, the relief-column event brings recruits scheduled for that chapter and the following chapter to the rally point. Thirty-nine original lines cover relief arrivals, volunteers, retreats and section memorials. These scenes play once at camp, persist across section restarts and can be replayed as named company memories. With death legacies enabled, the first permanent loss in each section earns its memorial. A final-battle memorial plays before the epilogue. Completed campaigns retain an archive whose return controls lead back to the epilogue. Retreats describe the regent retaking the road while survivors withdraw to a rally point. Chapter dialogue adapts to permanent losses as described below.

Each memorial names the recruits whose permanent losses earned legacy credits in that section. Replay from **Company memories** includes names added after the first reading. The roll uses the existing ledger and stays available after a retreat or save transfer.

A toggle change applies immediately where possible. Enemy difficulty and returning-unit supplies apply when deploying the next attempt. Disabling a switch does not erase already committed deaths, purchases or pressure. Debug tools can intentionally bypass consequences for inspection: **Reset current battle** is a clean rebuild; **Test reset / section retreat** exercises the actual penalty path.

## Story after permanent losses

Opening and closing scenes preserve mission information even when their original speaker has died. Personal exchanges also check the companions they address: for example, a lost Oren receives a short memorial after the first battle instead of Lyra telling him he can go home. The campaign contains 59 authored alternate lines; all 103 original lines and their order remain when their participants survive.

Closing scenes include casualties from the current battle before chapter progression records them. Downed allies who can be evacuated and ordinary knockouts with permadeath off keep their original conversations. Section restarts retain dialogue appropriate to committed losses. Previously read support conversations remain replayable memories with their original speakers. Resolution changes no campaign resources, saved story flags or RNG.

Authoring uses optional `requires` companion IDs on a line and an ordered `when_absent` list of alternatives. A line needs its speaker and required companions alive; otherwise the first available alternative is used, or the line is omitted. Alternatives carry mission reports or a rewritten response rather than silently handing a dead character’s personal history to someone else. All 180 relevant loss combinations retain a scene, and the actual original/alternate lines fit the dialogue panel at three supported sizes.

## Save recovery and limits

When a named commander first fights your company, the game records the line as seen with the resolved action. **Save every action** commits both before the caption appears. An interrupted reload keeps the line seen and the attack resolved. A section retreat restores the story flags from the section checkpoint, so commanders can speak when you reach them again. Debug records stay in the sandbox save.

Saves use an increasing sequence number. Loading selects the newest validated primary, recovery or completed temporary checkpoint. With action saving enabled, both the primary and recovery files contain the current checkpoint; recovery cannot silently rewind to the previous action. A failed checkpoint displays a warning and blocks further player actions until saving succeeds. An interrupted enemy phase resumes only enemies that have not acted. A decisive enemy exchange ends without incrementing the turn or applying next-phase terrain healing. Result screens offer a transfer code for the current outcome and a save retry if needed; action-save failures also block retreat or retry until the checkpoint can be written.

Browser builds also write and read back one localStorage recovery record per save slot before reporting success. Loading compares that record with the filesystem checkpoints, including when the filesystem has no campaign yet. This covers a reload while the engine's asynchronous IndexedDB flush is pending. The normal and debug records remain separate. If browser storage rejects a write or its read-back check, saving reports failure. A transfer code can preserve the current position. In a headless Chromium run of **The Last Margin**, clearing the disposable profile’s game IndexedDB and reopening the page recovered the committed withdrawal from localStorage. Continue opened the victory with four allies evacuated and Ivo carried to safety.

The extra record uses the public [Web Storage API](https://developer.mozilla.org/en-US/docs/Web/API/Storage/setItem) through [JavaScriptBridge](https://docs.godotengine.org/en/4.5/classes/class_javascriptbridge.html). It avoids depending on Godot's private filesystem internals. [Godot 4.5.1's implementation](https://github.com/godotengine/godot/blob/4.5.1-stable/platform/web/js/libs/library_godot_os.js) performs the filesystem sync asynchronously without returning storage errors to the game script. Browser data clearing, private-session disposal, storage eviction and device failure can still remove local saves; keep transfer-code backups for long experiments.

This is a local experimentation harness, not tamper-resistant ironman enforcement. Players can deliberately change toggles, use debug tools, or import an older exported save. An external process killing the game before a resolved action can finish writing is outside the guarantee. No server-side authority is involved.

With section restarts and permadeath enabled, the route map marks reached section starts with diamonds and identifies the current retreat point. Selecting a historical chapter shows its own four-chapter section without moving the current rally point or exposing future briefings. The section aids disappear when either switch is off.

If a defeat sends the company to an earlier chapter, **View rally on atlas** traces the withdrawal before you choose **Regroup and retry**. Press **Esc** or choose **Return to result** to close the preview.

The atlas records committed losses beside the chapter where each ally fell. Select a reached seal to read its names.

Before retreating, the battle menu and defeat screen show the destination chapter, next pressure level, enemy bonuses, held tonics and raider preparation. Open **Preview rally company** or **Preview next attempt** to see the starting company and reserves. With reset pressure enabled, **Compare enemy preparations** shows the changes to actual enemy deployments. The preview includes section rewinds and caps pressure at 10. You can inspect it during the player phase while keeping your current battle and save.

The victory report shows starting HP and tonics for each ally whose recovery penalty carries into the next chapter. This also applies to allies who returned after an earlier attempt and ended the battle standing. A downed ally can be evacuated and still have a prior injury to recover from.

The attack forecast marks extra damage from a sacrifice opening when it affects the attack. Hover over that combatant’s forecast card for the breakdown. The displayed damage includes the bonus.

## Matched experiment comparison

Run the bounded nine-configuration comparison with the project’s Godot binary:

```sh
GODOT_BIN=godot python3 scripts/benchmark_experiments.py
```

The default driver records 45 runs (nine configurations × five matching seeds), including failed campaigns, in `build/review/matched-experiments.json`. Use `--output path/to/result.json` for a separate record. It captures the source revision, whether the checkout was dirty, rules-file hashes and engine output. Script failures stop the run; a campaign losing within its two-retry limit is retained as a valid result. No player saves are accessed.

Repeat `--profile` and `--seed` to select a smaller matched comparison. Add `--equip ITEM_ID` for up to one preferred item per weapon kind. During preparation, compatible recruits switch only once the item is normally unlocked or purchased through the existing legacy rules. Before then they retain their current equipment. The report records each actual change and every deployed recruit's item. This is an explicit loadout experiment, not an optimal-equipment strategy; legacy purchases still follow their fixed stock order, which can spend credits before a requested item is affordable.

```sh
GODOT_BIN=godot python3 scripts/benchmark_experiments.py \
  --profile ordinary --profile hard_legacy --profile hard_committed \
  --seed 309 --seed 17 --equip rally_lance --equip vigil_staff \
  --output build/review/late-supply-comparison.json
```

For a matched baseline, run the same profiles and seeds without `--equip`, using a different output path. Invalid IDs, repeated profiles/seeds and conflicting items of the same weapon kind are rejected before starting the engine. Seeds from 0 through 2^63 − 1 retain their exact integer value. Existing completed comparison records are historical evidence; use separate output paths to preserve them.

### Recoverable losses on Hard

Compare Hard campaigns with recovery, death’s door and reset pressure. The two profiles differ only in **Sacrifice costs & openings**. Each battle records affected redeployments and opening strikes whose damage increased, including hits that secured a knockout. Follow-ups and counterattacks are outside that count.

```sh
GODOT_BIN=godot python3 scripts/benchmark_experiments.py \
  --profile hard_recoverable_pressure --profile hard_recoverable_all \
  --carry-patients --output build/review/hard-recovery-sacrifice.json
```

### Carrying patients

Use `--carry-patients` to give the benchmark planners a rescue strategy in profiles with death’s door. An ally can spend their action picking up a patient who is about to bleed out when no ready healer can reach them. Carriers try to reach healing range while avoiding exposed tiles. Each battle records rescues, revivals, phase endings with a paused countdown, and bleed-outs, with the units involved and the turn of each event.

```sh
GODOT_BIN=godot python3 scripts/benchmark_experiments.py \
  --profile hard_death_door --output build/review/death-door-baseline.json
GODOT_BIN=godot python3 scripts/benchmark_experiments.py \
  --profile hard_death_door --carry-patients --output build/review/death-door-carrying.json
```

Both strategies reached the ending on all five fixed seeds. The carrying strategy performed four rescues, three carried revivals, and held the countdown through three player-phase endings. Permanent losses fell by one on seeds 472019, 17, and 8675309. Seed 2026 finished with no losses and seed 309 with 23 in both runs. The sample measures the behavior of these two planners under the same seeds.

### Earlier comparison

At source `338e125b4584d1198818eec8b66c5b26055f6bd3`, ordinary recovery, Hard recovery, Hard recovery with sacrifice costs and Hard permadeath with death’s door each completed all five seeds. Hard permadeath alone, with legacies, with section relief, with reset pressure, and with all three each completed four. Death’s door reduced the completed-campaign median permanent losses from 19.5 to 1, but one seed still ended with 23 losses. These small deterministic samples do not establish human win rates or fair difficulty.

All 48 chapter outcomes, turn counts and terminal-fall lists for the four matching seed-472019 runs agree with the separate actual app campaigns. The comparison itself runs only Rules and the existing tactical planner: default equipment, earned promotions/supports, no carrying strategy and no disk/UI verification. Eligible legacy purchases are recorded but not equipped. Reset pressure also changes the first deployment by supplying two enemy tonics and requiring Lyra, so its toggle is not an isolated stat-scaling comparison. No balance values changed in response to this survey.

### Later-section app continuity

At source `e653e32bdf3f4f71007db124c2d0f56c7a8c444d`, a targeted campaign started through the new rule controls with permadeath, action saving, Hard forces, section restarts, reset pressure and death legacies enabled. It used seed 309 because the earlier survey reached the ending with few losses, increasing the chance of reaching both later-section checks. This selection is not a representative balance sample.

The actual battle-menu retreats from chapters 6 to 5 and 10 to 9 preserved the casualty/supply ledger and restored surviving roster records from their section-start checkpoints. A natural lord defeat during the replayed chapter 5 exercised an additional result-screen retry. Pressure reached 3. All eight rule values stayed intact through 996 exact save comparisons; 470 legal player actions completed 15 played attempts over 107 turns. The ending retained 17 permanent losses and seven available recruits. The two voluntary retreats happened before acting and are recorded separately from those played attempts.

The first five chapter outcomes, turn counts and casualty lists matched the earlier no-retreat rules run. Later growth and outcomes changed after the actual rewinds and pressure increases. Twelve promotions and six support conversations are event counts, including possible repetition after rewinds. Dialogue and announcements were dismissed through their normal input paths. This is headless app integration, with no forced wins or losses, and does not establish rendered quality, physical input, browser behavior or human difficulty.

## Initial balance measurements

The optional [automated probe](../scripts/benchmark_trials.gd) runs three seeds with permadeath off and on, hard forces, sacrifice costs, action saving and the first promotion branch. It uses legal tactical actions and no reset-pressure bonuses. On November 4, 2026, all six runs cleared twelve chapters:

| Seed | Permadeath off: total turns | Permadeath on: total turns |
| --- | ---: | ---: |
| 472019 | 75 | 80 |
| 17 | 72 | 81 |
| 309 | 81 | 86 |

The third permadeath run ended with two standing allies in its final six chapters. These results show greater attrition and longer fights than the baseline campaign, not that the difficulty is fair for a person. Rescue decisions, repeated-reset escalation, legacy purchases and alternate deployments need playtesting. The ordinary campaign regression remains separate so tuning the experiment cannot silently change its default rules.

Run the probe with the project’s Godot binary:

```sh
godot --headless --path . --script scripts/benchmark_trials.gd
```

### Death’s-door probe

On November 5, 2026, the same six hard-campaign runs were repeated with death’s door enabled. The planner now recognizes downed and carried patients, prioritizes imminent bleed-outs, and approaches patients outside staff range. Planning does not mutate the battle or consume random rolls. All six runs cleared twelve chapters:

| Seed | Permadeath | Total turns | Staff revivals | Terminal losses |
| --- | --- | ---: | ---: | ---: |
| 472019 | Off | 71 | 6 | 0 |
| 472019 | On | 71 | 6 | 0 |
| 17 | Off | 74 | 17 | 1 |
| 17 | On | 76 | 22 | 2 |
| 309 | Off | 78 | 28 | 4 |
| 309 | On | 86 | 4 | 22 |

A revival is a successful staff action that returns a downed unit to positive HP; repeated revivals count separately. Terminal losses count defeat episodes across chapters, so returning units can be counted again with permadeath off. Victory evacuation is not counted as a staff revival. The large difference between the two seed-309 runs is evidence that attrition remains sensitive to campaign state. The planner still does not choose carrying/dropping actions, so these runs measure staff recovery rather than the full rescue strategy. They do not establish human fairness or visual quality.

```sh
godot --headless --log-file /tmp/poem-rescue-probe.log --path . --script scripts/benchmark_trials.gd -- --death-door
```

## Pair up

Choose **Debug → Choose an experiment setup → Two at the bridge**. Select Oren, open **Assist an ally**, and pair up behind Lyra. Oren lends her two defense. She can cross the bridge at her normal pace and still act if she had her action when he joined. **Switch lead** puts Oren in front and changes the bonus to Lyra’s two attack. **Separate** lets the lead choose an open adjacent square. Either command spends both partners’ actions. If the lead falls, the supporting fighter returns to the battlefield.

A Knight lends defense. Wardens and Arcanists lend resistance. Rangers, Riders and Duelists lend speed. Vanguards and Corsairs lend attack. A dispatch stays with the lead when partners switch. A wounded patient still uses the ordinary rescue rules.

**Partner guard meter** requires both **Pair up** and **Partner guard**. A pair earns one mark at the end of each combat exchange it survives. At three marks the partner blocks the next landed hit, including a siege bell strike. The forecast accounts for a full meter before the exchange starts. A miss preserves the full meter. An exchange that spends the guard leaves the meter empty.

The marks carry through turns and saves. Switching lead, separating, handing the partner to another ally, or losing the lead clears the marks. Try **Keep the shield ready** in Debug to start with two marks and the Crown scout within reach.

## Gates and drawbridges

At **Lowwater** in the expanded chronicle, a grounded ally at the floodgate can spend an action to lower a three-tile deck across the middle of the channel. The highlighted span previews the new route. The deck makes it easier to reach the raiders’ ferry before it brings reinforcements, but Strake’s troops gain a short route toward the beds. Waiting at the control leaves the arms up. The deck stays down through a save and resume and rises again on a fresh deployment.

With **Gates and drawbridges** enabled, finish a unit’s action at Needle Weir’s west-bank winch in Chapter 15 to lower the keeper’s plank. It gives the company a third crossing and gives the Ward surveyor a route back across the water. In Chapter 17 the chain south of the kiln opens the delivery shutter into the inner yard. Each passage stays open for both armies, resumes with the battle save and closes on redeployment.

At Pale Weir, **Switch the decks** lowers the direct settling crossing and lifts the old towpath deck. Teal marks the route that opens and copper marks the one that closes. Clear anyone off the towpath first, including escorted civilians. The shorter route reaches the Lower lock surveyor’s range sooner. The switch and its West Beacon story beat persist in the battle save. **Two decks, one chain** sets up the choice in Debug. The campaign editor’s **Lift a linked deck** uses the same direction and length as the new deck.

For an authored map, choose **Story → Tile dialogue → Open a gate or lower a footbridge**. Set the visiting square to the winch and the target to water for a bridge or a wall for a gate. The editor checks that the winch can be reached from deployment.

## Field ferries

Enable **Field ferries** at **The Lantern Quay**. The turquoise-marked berth on the middle pier takes an ally directly across to the outer moorings. **Cross on quay ferry** spends their action and takes their paired companion or rescued patient along. The far berth needs to be scouted, passable and empty. The boat stays at the arrival berth. A fighter can spend an action at the opposite berth to call it back empty.

With **Fog and scouting** on, finish an action at the hooded lamp beside the ferry at (18, 8) to light the north gangway. Recovering the delivery book at Kiln Court gives the deck watch oil to light it before deployment. Turn the hood toward the far ferry berth to scout the landing. Gold previews new sight and violet previews returning fog. The Upper slip bow can disappear from view as the ferry route becomes available. With **Contested signal lamps** on, a pursuing foe that reaches the lamp can put it out. Try **A light for the ferry** in Debug with Meret at the lamp and Jory carrying the pilots’ manifest.

From the outer berth, the company can reach the pilots’ seal post before the cutters arrive. The first crossing changes the next chapter’s opening. Try **The knot at the outer berth** in Debug. Jory begins beside the boat, and Oren can call it back. A battle save and Phase recall preserve the position of the boat.

At **Scribe’s Close**, enable **Escort civilians** and **Field ferries**. An ally at the moored annex skiff can spend an action on **Ferry with Nessa** when she is on or next to the berth. Both passengers land on the far bank. Cover her walk to the annex before the battle ends. When she reaches shelter after taking the skiff, the Outlying levy patrol arrives on enemy phase five at Mill Gate instead of phase three. **The skiff before the bell** in Debug starts with three phases left.

## Supply convoy and trading

Enable **Supply convoy and trading** and open a recruit’s **Equipment → Supply convoy**. There is one additional copy of each specialty weapon or staff as its chapter or legacy unlock arrives. Existing equipped, worn and forged gear stays with its owner. Each recruit can carry up to three different specialty items, including equipment for another class. Class basics are always available.

In battle, select **Field pack** to ready a carried weapon or staff for free, or spend the selected fighter’s action to give, take or swap equipment with an adjacent ally. A recruit who receives a weapon can equip it and use it on their own turn. Remaining uses and forge tiers travel with each copy. The ordinary retry restores the deployment loadout, and a section restart restores that section’s opening stock.

When the attack forecast is open, use **Weapon [X]** to cycle through carried weapons that can reach the target. Press **Y** to go back. The forecast updates with the equipped weapon, and equipping spends neither the attack nor a weapon use. **Field pack** also offers weapons for targets at other ranges.

## Recover fallen allies’ gear

Enable **Recover fallen allies’ gear** with Permadeath and Supply convoy. Victory lists specialty weapons and staves recovered from each permanently fallen ally. The next council puts them in the convoy with their uses and forge tiers intact. Evacuation and defeat leave the fallen gear in the field.

## Campaign route choices

Enable **Campaign route choices** before finishing Chapter 19, **Weights and Measures**. At the council you can take the lock hands to Pale Weir or lead the west villages to the beacon. The first route is a daylight fight against Surveyor Noll. The second asks you to hold the signal house overnight. Local crews take responsibility for the other operation.

Both routes reach **Three Witnesses** in Chapter 22. At the abbey the lock hands can cut off the Lower gate soldiers, or the beacon villages can stop the West road reserve. The witnesses bring different physical evidence into the writing room. The atlas marks the local crews’ front and traces the company’s actual march. Recruits scheduled to arrive during the split remain available at the next council. A wounded recruit still pays their recovery cost on the next deployment the company actually reaches.

In the campaign editor’s **Route** tab, enable the two-operation choice on the chapter that hosts the council. Write the briefing and both orders. The next two chapters supply the alternate battles. The third is the reunion, where each road can intercept a named reinforcement. In **Story**, a later scene can respond to which road the company took. Disabling the experiment after a council preserves its decision.

## Assign combat skills

Enable **Assign combat skills** and open a recruit’s company record at the war council. **Prepare skills** offers one slot from level one and a second at level ten. Remove a skill to free its slot. Changes carry into deployment, saves and later chapters. Turning the switch off suspends personal skills and keeps the loadout. Whole-army Wrath, Sol and Pavise can still be enabled separately.

The six Charter recruits each bring a starting skill. Sable can hold position with Pavise. Meret’s Field dressing adds three HP to each staff heal. Jory gains critical chance at low HP with Wrath. Tem’s Steady hand adds eight hit. Linnet gains ten avoid with Light step on ground that grants no avoid. Arden can recover HP on a critical hit through Sol. Camp training can change each of these. In the campaign editor, set **Company → Starting skill** to choose a recruit’s first assignment.

**Stand fast** gives a Knight a second counter when they begin a defense above half health and have held their square. It comes after the attacker’s follow-up, if both fighters survive. The Knight still needs enough weapon uses and reach. Weapon break can stop both counters. Try **Rook at the abbey gate** in Debug, then restart and move him before ending the phase to compare.

## Company rally orders

Enable **Company rally orders** to give nearby standing allies a temporary bonus. A Vanguard’s **Close ranks** adds two defense. A Ranger’s **Sight the line** adds twelve weapon hit. A Warden’s **Ward in step** adds three resistance. The recipient must stand within two tiles of the caller and can receive one order at a time.

The preview names each ally who will receive the order. The caller spends their action, and the other fighters can act as usual. The bonus remains through the enemy phase and the save records it until the next player phase. Try **Hold together at Cinderford** in Debug to compare Sera’s order against the Crown scout with Lyra’s defense order.

## Leader claims the primary standard

With **Leader claims the primary standard** enabled, the leader always deploys on seize maps. Send them to the primary standard. Standing allies and local companies can hold the secondary standards. When a map requires a defense, keep the leader on the primary standard through enemy phase. Recover them before they bleed out if death’s door is enabled. A final fall loses the battle even with permadeath off.

Switching it on during a battle without the leader applies at the next deployment. The rule applies to seize objectives, including a war table with multiple standards. Try **The tollhouse standard** in Debug. The Nintendo DS manual describes how Marth claims seize points in *Shadow Dragon*. [Nintendo’s Shadow Dragon manual](https://www.nintendo.com/eu/media/downloads/games_8/emanuals/nintendo_ds_21/Manual_NintendoDS_FireEmblemShadowDragon_EN.pdf#page=10)

## Two commanders in the Drowned Archive

In **Beneath the Flood Line**, Brann holds the gallery and the examiner guards the plate vault. Both must fall to recover the original survey. The upper bridge brings the company under the gallery bow. The lower service bridge reaches the vault lamp. If the east watch signed its roll at Charter Steps, their gangway gives the company a shorter southern approach. Use **G** or the field map to find a commander once they come into sight. Try **Two fronts at the Archive** in Debug for a turn with both fights in reach.

## High ground

Enable **High ground** to raise the marked ridges at West Beacon and the terraces at Charter Steps. A grounded fighter attacking downhill gets +15 hit and +2 damage before defenses. Attacking uphill costs 15 hit. Same-height exchanges and exchanges involving an airborne fighter use the ordinary forecast. Both armies use the same rule. The terraces keep the movement cost of the ground underneath.

At West Beacon, contest the northern rise before the watcher can fire into the road, or take the low route past the sanctuary and leave a defender on the southern ridge. At Charter Steps, the outside approach avoids the stair guard’s terrace but exposes a unit to the reserve road. Inspect the terrain to identify high ground and compare the forecasts before taking either route.

With **Fog and scouting** enabled, a grounded ally on a marked ridge sees one tile farther. Their lantern still adds three tiles. In **One step up the ridge** at West Beacon, Tem reveals Picket Chief Linn by climbing to the crest.

## Engine anchors

Enable **Engine anchors** to give Vael three sources of power worth three attack each. One is on Reddeep’s lower furnace walk. The other two are in the Sun Engine’s upper gallery and condenser passage. Move an ally onto an amber collar and choose **Release** to spend their action. The collar goes dark and Vael’s combat forecast updates. Releasing the furnace anchor reduces his starting attack in the later battle and changes the arrival dialogue.

A battle save preserves releases. Phase recall can reverse releases made in the current player phase. Redeploying closes the collars on the current map. In Debug, choose **Cut the engine’s feed** to compare the same forecast before and after Rhea or Oren releases an anchor.

## Forecast rain

At **Greywood** in **The Roads Between**, enable **Fog and scouting** with **Forecast rain**. The downpour on turns two through four cuts each scout’s range by one tile. Paved tracks and bridge boards stay fast, and lamps and staff light keep their full range. The lower track bypasses the Creek watch. At the upper crossing, you can spend an action to raise a lantern, or reach the lamp shelter and open its shutter to keep the far bank in sight. Try **When the creek disappears** in Debug.

Enable **Forecast rain** at the Bent Mile. Rain falls during turns two and three. Plain ground costs two movement for both armies, and paved paths and bridges still cost one. Airborne riders keep their usual movement. The war council gives the schedule and the phase plate tracks it. The map and close-ups show the same storm.

Try **Rain on the Bent Mile** in Debug. Bram’s quickest route from the fork to the toll gap takes the paved road in rain. In clear weather, the direct field crossing costs four movement. The campaign editor can set the first rainy turn and the duration for a battlefield. [Intelligent Systems’ Blazing Blade weather Q&A](https://www.nintendo.co.jp/n08/ae7j/qanda/page18.html)

## Nightfall

With **Nightfall** and **Fog and scouting** enabled, Needle Weir darkens at the start of turn four. Scouts on either side see one tile less. Signal lamps and temporary staff light keep their usual reach. Take the catwalk before dark or spend an action opening its lamp to keep the far boards visible.

In Debug, choose **Before the water goes dark**. Use **Nightfall next turn** to see the expected fog at the company’s current positions. End the phase to see the map and its arenas take on the cooler light. Save transfers keep the turn and rule setting.

## Snowdrifts

Enable **Snowdrifts** at Windscar Pass. Snow fills the upper stair on turns two through four. Entering each drift costs one extra movement for either army, including riders on the ground. Reedwing riders fly over it at their ordinary cost. The route across the pass takes 11 movement from Bram’s fork through the upper stair in clear weather and 13 via the sheltered sheep track in snow. Ground cover and the six-turn defense remain the same.

In **Below the snow line** in Debug, select Bram to compare his reach to the upper stair at (7, 2). Turn off Snowdrifts in the battle options to clear the way. Select Lyra on the ridge and attack one tile east to see the snowfall from the fight. Saving or recalling a phase preserves whether the schedule was active there.

In a custom campaign, turn on **Snowdrifts** under **Rules**. In **Battle**, choose **Schedule snowdrifts**, set the starting turn and duration, and use the **Snowdrifts** brush on plain, hill, or forest. The briefing can include a clue about the sheltered route. A battlefield can schedule either rain or snow.

## Crosswinds

Enable **Crosswinds** in campaign rules. At Glass Harbor on turns two and three, each marked square beside the salt pier costs reedwings one extra movement. Both armies pay the same cost when moving or using Canto. Ground troops use their ordinary costs. Blue marks show the gusts on tiles currently in sight. They disappear on turn four.

Open **The shelter of the salt pier** in Debug. Select Bram at (5, 4) and check his reach to the exposed water at (5, 8). Send Vela south to the windbreak at (4, 6) and spend her action there to shelter the channel. Bram can cross that turn. At the campaign editor’s **Battle** tab, use **Schedule crosswinds** to set the wind’s start, duration, area, and an optional windbreak.

Raising the windbreak earns **Canvas screen** at Windscar Pass. Choose it under **Positions** to send the last two deployment slots to the upper bend at (5, 5) and (6, 5), or keep the company on the main road. If you recovered the harbor flour, **Flour cart track** is also available. Debug’s **The canvas between the rocks** opens the council with both approaches earned.

## Flood surges

Turn on **Flood surges** for Chapter 14, **The Lower Flood**. Six HP are at stake on the five marked planks of the south bridge after enemy phases two and five. The north bridge stays above the water. The ferry rope on the far bank is reachable before the second surge. A fighter can cross at any time. Where they stand when the enemy phase ends determines whether they take damage.

If you sounded the **Drainage signal** at the Sun Engine, the crew brings a skiff to Lowwater. Enable **Pump crew’s landing** in **Positions** to start the last two slots on the pump road. One can reach the medicine cache on turn one. The other four start by the evacuation landing and must defend it while the southern party is across the river.

Wave marks identify exposed squares. Select the forecast above **End player phase** to cycle through them. On a surge turn the command panel names exposed allies. Hover over the forecast or give it keyboard focus to see teal landing marks for allies the current could move if positions hold. In fog, the forecast uses the company’s current sight. Water leaves each standing fighter at one HP or more. Paired companions and carried patients stay sheltered. Saving and resuming preserves the phase and its schedule.

In **Positions**, the hazard switch marks the affected tiles and gives the first turn of high water, steam or ink. Hover over a marked tile to check timing and damage. You can keep the hazard marks visible while checking enemy reach. Fog hides unscouted ink tides.

Try **The guides’ two crossings** in Debug at Old Aqueduct. The guides’ copy from Windscar opens the tailrace bridge at (18, 16). Sending the ravine recall earned **Cistern stair** for slots five and six. Either forward ally can reach the tally on turn one. Check the watch’s reach before choosing who will take it.

At **Old Aqueduct** in Chapter 8, the lower walk surges after enemy phases three and six. Choose **Open upper sluice** at (7, 1) to open the old millrace and clear the warnings. The closing scene follows the water down to the village. **Turn the old sluice** in Debug starts just before the first surge.

At **Pale Weir**, the tailrace can carry exposed grounded fighters one clear tile east after enemy phase four and again every two phases. Arrowheads mark the direction. Flying and carried units take no damage. A paired unit travels with its carrier, and an occupied or impassable landing stops the move. Finish an action at the spillway brake to stop both the current and the HP loss. Try **Half a tooth before the white scratch** in Debug.

At the **Drowned Archive**, five marked tiles on the service road flood after enemy phases four and seven. A surge costs up to 6 HP and can push either army one square south onto a clear landing. The millstone bridge at (8, 20) stays dry, and the bindery punt lands above the surge. If you opened the petitioners’ gate at Charter Steps, the ferryman holds back the first surge until enemy phase six. Try **The fourth bell under the Archive** in Debug for a position just before the first surge.

In the campaign editor, enable **Mark a floodplain**, set the first phase, interval and HP loss, and paint passable tiles with the **Floodplain** brush. Right-click or Backspace erases a square. Assign a tile scene under **Stop surges after** to let its completion divert the water for the current attempt. The same hazard applies to both armies.

## Siege bells

Enable **Siege stations** and visit the east pontoon at Lantern Quay in Chapter 18. The **Quay sounder** has two charges for the whole battle. Either army can move a unit onto its square and ring it against one visible target at a distance of three to six tiles. The forecast lists each target and their resulting HP. The shot deals 15 damage minus half resistance (rounded down) and terrain cover, with a minimum of one. A braced partner can take the hit. The bell uses its own charges and spends the operator’s action. The shot has no counter or follow-up.

Enemy range overlays include bell shots from reachable stations. A pursuing enemy can move onto an empty platform and fire in the same action. Remaining charges resume from a battle save. A new deployment replenishes the station. The first ring at Lantern Quay changes the following chapter’s weighhouse scene.

At West Beacon in Chapter 21, the **North rail windlass** has one bolt. Move a bow wielder onto its square to fire at visible enemies four to eight tiles away. The shot deals 19 damage minus defense and terrain cover, with a minimum of one, and spends the station’s bolt. A braced partner can take the hit. The enemy can use the windlass with the same restrictions. Try **One bolt on the north rail** in Debug and compare the chief and the watcher before firing.

The score swells into Ablaze during a shot and returns to Calm at the same point in the music before the first-use scene.

In the campaign editor, add a **Tile dialogue** scene on a reachable square and enable **Place a siege station**. Choose **Tide bell** or **Windlass**, name it, and give it 1–5 charges or bolts. The tile’s dialogue plays the first time either army fires, and you can use that event in later scenes.

## Breakable walls

With **Breakable walls** enabled, Chapter 19’s scale partition separates the west office from the counterseal desk. Inspect the wall to see its remaining strength. Select a fighter in weapon range and click the amber wall tile for a forecast, or choose **Strike Scale partition** from the command panel. Each blow spends the fighter’s action and one weapon use when durability is enabled. Axes and magic remove two strength. Other attacking weapons remove one. Staves cannot strike a wall.

When the partition opens, the courier and the guards can both cross. Pursuing enemies can choose to break through when the shortcut is worth the actions it costs. Partial damage survives a save. An open passage stays open if the experiment is turned off mid-battle. A new deployment restores the wall. Opening the weighhouse partition exposes a water mark that the lock keeper recognizes in Chapter 20.

At the Drowned Archive, the same rule makes the service bridge breakable. Select an ally in weapon range and choose **Strike Service bridge**. The last blow opens water between the banks, making both armies use other crossings. Clear the deck first. A unit, a civilian, an undelivered dispatch, or an ally who can still undo their move off the bridge can hold it open. Try **Boards in the intake** in Debug and compare the examiner’s approach before and after the cut.

Opening the petitioners’ gate at Charter Steps earns the **bindery punt** in the Drowned Archive with **Field ferries** on. The punt crosses from (7, 15) to (9, 15), one step from the vault shutter. The lower bridge can stay cut while allies use the punt. The Low stair sweep’s route to the west bank grows from six to twelve movement points in **A boat above the broken bridge**. In fog, point at the crossing command or focus it with the keyboard to preview new sight in gold and returning fog in violet.

In the campaign editor, enable **Place a breakable structure** in **Story → Tile events**. Select **Wall** on a wall tile or **Bridge deck** on an existing bridge tile. Set the name, strength (1–9), and the dialogue that plays on the last strike. Later scenes can respond to the event.

## Rescue loads

Open **The weight of the shield** in Debug. Oren has one phase left, and Ivo waits near the north crossing while the sentries hold their posts. Lyra would carry Oren at a cost of three movement. Bram’s horse lowers the cost to two, so he can reach Ivo on the following phase. Try the same position with **Rescue loads** off to recover Lyra’s three-step route. The cost changes immediately when a patient is handed over or put down.

## Field surrender

At the Bent Mile, the East bridge bow walks four stops between the main bridge and the toll chest. Inspect him to see when his rounds take him away from the bridge. With **Field surrender** on, reduce him to a third of his health and place two allies beside him. Grant safe conduct to unlock **Stokers’ yard** in Kiln Court’s **Positions**. It moves slots five and six to the stoking gate flank. Impounding his bow sends the weapon to the convoy on victory if **Supply convoy** is also on.

Enable **Field surrender**. Inspect a soldier to see the HP threshold. At one-third health or less, the soldier will accept terms if two standing allies occupy adjacent tiles. The ally who makes the offer spends their action. The other ally can have already acted. Commanders and named recruits available for a field conversation keep their own encounters.

**Grant safe conduct** removes the soldier alive and marks the approach of one unreported enemy reserve, if one remains. Deselect the active unit and choose **Reserve reports** to focus its entry tile and see the arrival time in the terrain card. The report marks the approach through fog while surrounding tiles stay unscouted. **Impound** is available when the convoy is enabled and the soldier carries a specialty weapon or staff. Win the battle to collect that copy with its remaining uses. Either agreement recovers any chest keys currently held by the soldier. Accepted surrenders count toward clearing the field. The terms save before the soldier steps away. Press Tab to skip the departure.

At the Bent Mile, the terms offered change whom Lyra meets at the kiln. In the campaign editor, a later opening or closing can respond to **Granted safe conduct** or **Impounded surrendered arms** in an earlier chapter.

In **The surgeon’s pass** at Kiln Court, Meret can grant the Granary surgeon safe conduct. The surgeon asks the Lantern Quay Road patrol to carry two patients, delaying its arrival from enemy phase four to five. Impounding her Vesper staff instead adds it to the convoy on victory. The Debug setup opens with the surgeon already at the surrender threshold. With **Renewal** on, waiting gives her time to recover.

In **The Roads We Keep**, the Drowned Archive’s muster roll opens a ceasefire with Dame Vey. Enable **Field surrender**, hold both standards, and put a ready ally beside her. **Offer ceasefire** spends that ally’s action and lets Vey withdraw at any health. The remaining companies can still contest both flags, and the Hard-mode capital relief still arrives. If the company holds through the enemy phase, Vey attends the signing and answers one of the people listed on the roll. Try **The roll at the rail** in Debug.

## Raids on supply posts

Enable **Raids on supply posts** before deploying at the Bent Mile. The Foraging gang enters from the southwest on enemy phase three and heads for the West flour shed. Finish an allied action on the shed’s tile to send its flour on to the kiln and bring the visitor’s tonic stock back to two. Blocking the tile or stopping the gang buys time. If the gang reaches it first, it spends its action taking the supplies. The next chapter shows the result. Suspending or changing the switch preserves whichever outcome already happened.

At the war council the briefing names the raider and their first possible phase. On the map select **Next site** or press **J** to find the post. The terrain card shows its status. Authors can assign a raider and start phase in **Story → Tile events** and link either result in **Battlefield consequences**. Fire Emblem’s original manual describes the pressure from thieves approaching villages. [Nintendo’s original Fire Emblem overview](https://www.nintendo.com/jp/famicom/software/fmc-fe1/index.html)

On the **Council War Table**, the North signal company turns toward the abbey medicine from enemy phase three. The **North saddle** puts two allies within six movement points of the post at (18, 7), two squares west of the abbey standard. Finish an action there to save the medicine and replenish the visitor’s tonics. The closing scene follows whoever reaches the crate first. Try **Two bottles before the bell** in Debug. The campaign editor supports the same supply post on any tactical atlas.

Reading the Drowned Archive’s infirmary ledger before leaving brings the two lists to the abbey nurse. The **Council War Table** opening records Lyra’s answer, and the raid starts on enemy phase five. Try **The nurse’s second list** in Debug to inspect the new date and leave the crate unclaimed on phase three. Reset pressure still advances the raid. Earlier active finales resume with their original schedule.

## Reinforcements wait on arrival

With **Reinforcements wait on arrival** enabled, new enemy reserves wait at their entry squares through their arrival turn. They can counter if attacked. They join the danger overlay once they can move, attack or raid. A suspended battle keeps a reserve’s pause, even if you turn the switch off after it arrives.

## Allied reserves

At **Lowwater Camp**, enable **Allied reserves** and leave Sable out of the starting formation. Finish an action at the ferry painter before the Dike raider arrives on enemy phase five. After the rope is cut, Sable reaches the marked landing from player phase two onwards. Leave the square clear. She steps onto the board before reporting the riders on the levee. Press **Tab** to skip the entrance. She can act on arrival with her usual equipment and any recovery penalties. Try **Sable’s boat** in Debug to start with Oren at the rope.

On a scouted tile, a teal marker indicates a clear allied landing. The marker turns amber if someone occupies the tile or the ground becomes impassable. Select the reserve’s order to see the tile and its status in the terrain card.

Try it with **Raids on supply posts** at the Bent Mile. The Foraging gang still appears on enemy phase three. Waiting until phase four gives the company one more player phase to reach the West flour shed.

## Camp practice bouts

Turn on **Camp practice bouts** and open an armed recruit’s company record at the war council. The court lends standard weapons and scores a single exchange by damage dealt. The company can enter one recruit per chapter. Open practice awards 25 XP for a win or 10 for a draw. HP, equipment, and the campaign’s combat rolls stay with the company, so a knockout in the ring never counts as a campaign loss.

With **Camp forging** enabled, the guild keeper accepts one ingot as a stake. A win returns the stake, adds one ingot, and awards 30 XP. A draw returns the stake and awards 10 XP. The result saves when the match begins, and skipping the combat plays through to the same score. Try **An ingot in the practice court** in Debug to compare recruits and seeds. The arena experiment draws on Fire Emblem’s loaned-weapon matches and its nonlethal arena rules. [Nintendo’s Sacred Stones manual](https://www.nintendo.co.jp/3ds/ambassador/pdf/man_pajj.pdf#page=18) · [Nintendo’s Genealogy of the Holy War manual](https://www.nintendo.co.jp/data/software/manual/27023.pdf#page=22)

## Field armories

Enable **Field armories** and **Supply convoy and trading** to buy gear during a battle. Move a recruit onto an armory and choose **Visit**. Each armory sells one specialty item for a set number of forge ingots, spends the visitor’s action, and puts the item in their pack. A recruit with a full pack can make room by trading before visiting. With action saves enabled, the purchase saves before any receipt dialogue.

At Lantern Quay the boatbuilder offers a Throwing spear, a Watchtower bow, or a Mending staff for one ingot. The company keeps the gear and receipt after a victory, and the receipt opens a line in **Weights and Measures**. Retrying the battle restores the stock and unspends the ingot. Choose **The boatyard’s spare gear** in Debug to try the purchase. The experiment takes its cue from Fire Emblem’s battlefield shops. [Nintendo’s Sacred Stones manual](https://www.nintendo.co.jp/3ds/ambassador/pdf/man_pajj.pdf#page=18)

At Reddeep, finish an action at the smelters’ pay plate at (4, 5). The clue uncovers the night shift’s chest three tiles north, where a recruit can buy one Tempered sword, Mending staff, or War hammer for two ingots. **Three knocks at Reddeep** in Debug puts Hale one move from the clue and Lyra close to the chest, so they can read and buy in the same phase. Phase Recall hides the armory and refunds the purchase when both actions took place in the current phase.

## Combine supplies at camp

With **Supply convoy and trading** and **Weapon and staff durability** on, open a recruit’s convoy from the arsenal. A worn weapon or staff in that recruit’s pack can take the remaining uses of a matching spare from company stock. **Combine** previews both copies, the resulting uses and any excess beyond the item’s capacity. Confirm to consume the spare and save the result. A full pack can still combine. The carried copy keeps its smithwork, and the recruit keeps their camp repair. Forged spares stay available for withdrawal.

## Recover enemy gear

Enable **Recover enemy gear** and **Supply convoy and trading**. Marked opponents carry spare equipment in addition to what they wield. Inspect them or open the attack forecast to read the item. Defeat a carrier and win the chapter to send one copy to the convoy. A foe who survives, surrenders or never arrives keeps their baggage. Recalling the defeat also recalls the reward.

At Lowwater, cutting the ferry painter keeps the Dike raider away. Let the raider arrive and defeat him to recover the Tether staff from his baggage. It gives a Warden an early chance to try **Draw in** at Needle Weir and changes that chapter’s opening. Try **The hook from the flood** in Debug.

In the campaign editor, choose an enemy under **Encounters** and set **Recover on victory**. With the convoy and recovery rules on, any specialty item can serve as the reward. Use **Recovered enemy gear** as a condition in Story.

Choose **Equipped specialty item** to recover the weapon or staff the enemy actually carried. Its remaining uses and smithwork go into the convoy, including a spent item after the enemy draws a basic spare. Baggage theft applies to marked spare items. In **Five arrows on the roof** at Mill Gate, the Roof marksman starts with five uses on his Watchtower bow. If he counters Sable once before falling, the victory record lists four uses.

Enable **Steal enemy baggage** alongside **Locks, keys and theft**, **Recover enemy gear**, and **Supply convoy and trading**. A faster adjacent Duelist or Corsair can spend an action to put the marked spare into an open pack slot. An ally can trade for it during the same phase. The spare comes from the baggage, so the carrier keeps their equipped weapon. Victory records the recovery for the chapter’s story. Try **The raider’s spare** in Debug to have Nell take the Tether staff and hand it to Ivo at Lowwater.

## Mechanics backlog

This list tracks independently playable experiments for Poem. Checking an item means its rules can be reached from the game. Difficulty and player preference still need human judgment.

| Area | Playable now | Experiments still to build |
| --- | --- | --- |
| Formations | Pair up, switch lead, separate, nearby support ranks, rescue and drop, partner guard, Interpose, transfer partners and patients, adjacent support strikes, covering withdrawal, capture with surrender terms | — |
| Weapon combat | Triangle, weight, doubling, effectiveness, criticals, durability, field spares, camp repair, weapon triangle break, First draw, Measured guard, Quick volley, Vengeance, Cavalry charge, proficiency, forging, brave attacks, HP-cost combat arts, Drive Back, enemy commander arts, Lunge attacks, promotion weapons, and the Lamplight blade | — |
| Classes and commands | Two promotion branches per class, Wrath, Sol, Pavise, Last ward, Renewal, dance, the Millwheel Round refresh song, swap, shove, Slip through, mounted Canto, stealing, personal skill slots and starting assignments, flying routes, anti-air bows and one pre-promotion transfer into any of the eight classes | — |
| Field logistics | Tonics and handoffs, legacy shop, healing staves, Recall, Ward, Warp, group healing, Mirror decoys, dispatch relay, death’s door, keys and chests, Silence, Freeze, Venom, Restore, campaign fatigue, supply convoy, field equipment trades, battlefield armories, camp supply combination | — |
| Map pressure | Timed defenses, divided standards, staggered enemy reserves, interceptable reinforcements, signal-linked allied arrivals, independent local patrols, sentry circuits, Hold the line, winches, night fog and scouting, escape and evacuation, neutral civilian escorts, breakable walls, shared siege bells and windlasses, forecast rain and flood surges, enemy chest raids, raids on supply posts | — |
| Campaign | Chapter sections, reserve recruits, tile recruitment, enemy recruitment by conversation, support endings, battlefield-dependent story scenes and allied standards, persistent deaths, tactical world atlas, optional battles, campaign route choices and limited tactical rewinds | — |
| Army systems | Large-scale atlas battles with deployments and standards, command range, assignable battalions with three area gambits, four-square command presses with breakable armor, five temporary partner techniques, family notebooks with skill and practice inheritance | — |

Nintendo describes weapon break and tactical rewinds in *Engage*, and battalion gambits in *Three Houses*. Poem’s versions use its own cast, settings and balance. [Engage overview](https://www.nintendo.com/en-gb/Games/Nintendo-Switch-games/Fire-Emblem-Engage-2267157.html) · [Three Houses overview](https://www.nintendo.com/en-gb/Games/Nintendo-Switch-games/Fire-Emblem-Three-Houses-1175482.html)

## Renewal

With **Renewal** on, standing, uncarried Wardens on either side recover one fifth of their current maximum HP, rounded down, when play passes to their side. Player units enter the battle at their deployment health. Renewal restores health up to the active maximum, including under Wither. It spends no action, staff charge or tonic. The company can also prepare it individually under **Assign combat skills**.

Try **The two dressings** in Debug at Kiln Court. Sera can defeat the Granary surgeon with one ordinary hit at six HP. Let the enemy phase begin and the surgeon recovers to sixteen. Sera now needs her follow-up, while Meret recovers from fourteen to twenty-four on the company’s next phase.

## Scaled terrain recovery

Enable **Scaled terrain recovery** in campaign rules to make strongholds and sanctuaries restore one fifth of a fighter’s maximum HP, rounded down to at least one. The rule applies to both armies when the next player turn begins. Select a wounded ally and inspect restorative terrain to preview the exact amount that fits their remaining health.

With Sera at 12 of 24 HP in Cinderford, the sanctuary restores 4 HP under this rule. The standard 6 HP rule restores her to 18 instead. A high-HP commander on a stronghold can regain more than 6 HP, so coordinate attacks before the next turn. Campaign authors can enable the rule for a draft in **Rules**.

## Wounded movement

Enable **Wounded movement** to take 1 movement from a standing fighter at a quarter of their maximum HP or less. The rule applies to both armies and their mounted retreats. A fighter who can move keeps at least 1 movement. Healing above the threshold restores the fighter’s usual range immediately.

In Debug, open **One pace short of the bridge**. Oren starts at 8 of 32 HP with 3 movement. Ivo’s staff restores his fourth point of movement, enough to reach Cinderford’s upper bridge. Use **Phase recall** to compare the two approaches from the same position.

## Guard and break

From Chapter 6 the arsenal offers the Hookguard sword, Forkhead lance, and Bearded axe. Each reverses advantage, disadvantage, and weapon break against the other melee weapon families. If both sides use a reversal weapon, the usual triangle applies. Try them early in **Debug → Stage a combat encounter**, or assign them to a recruit or enemy in the campaign editor.

With **Elemental spell matchups** enabled, Ember has the edge over Gale, Gale over Thunder, and Thunder over Ember. If both fighters can cast from their equipped folios, the favored spell gains 15 Hit and 1 damage. The opposing spell loses the same amount. The forecast marks the elemental advantage on each side. Spell matchups only modify hit and damage.

Enable **Pair up** and **Partner guard** to give a paired lead the **Brace together** command. The supporting recruit physically steps in during 3D combat. The next hit deals zero damage, including a critical. A miss preserves the guard. The brace expires at the start of the next player phase. The guard also appears in forecasts and quick map battles.

Enable **Enemy guard formations** before deployment to let appointed Knights start on their leader’s tile. The leader gains two defense and starts with a full guard. The first landed hit uses the guard, and every subsequent exchange that leaves it unused earns one of the three marks needed to refill it. Defeat the leader and the escort takes an open square to fight alone. Try **A shield beside the sluice** in Debug at Pale Weir. Sera can spend the guard from two tiles away before Lyra attacks the mage. Phase Recall restores their opening positions and the ready shield.

Enable **Interpose** under Campaign rules. Select a grounded Knight, choose **Assist an ally**, and post them next to a grounded ally without a pair-up partner. The first enemy strike that lands in combat is blocked while they remain adjacent. A miss leaves the order ready. The Knight spends one fifth of their maximum HP, rounded up, only when they block. Eligible Knights must have more HP than the cost. The order expires at the next player phase.

Enable **Vengeance** under Campaign rules, or teach it to an individual Corsair. A Corsair at half HP or below adds one attack per three missing HP, up to eight, when initiating an ordinary axe attack. The exchange uses their starting HP, so midway healing or a counter leaves the forecasted bonus in place. Counters, support strikes, combat arts and Encircle use their ordinary damage rules.

## Find the seam

Enable **Find the seam** under Campaign rules or teach it to an individual sword Duelist. Each landed ordinary hit against an adjacent foe on the Duelist’s turn has a 25% chance to ignore half of the target’s base Defense, rounded down. Cover and Defense bonuses still apply. The forecast lists the ordinary and piercing damage. **Under the registry shield** in Debug places Nell beside the Registry steward. Seed 3 opens with an 8-damage piercing hit. Seed 1 opens with an ordinary 1-damage hit. Phase Recall restores the roll.

In **A cut before the bandage**, Mara starts at 26 of 52 HP at Mill Gate. With the supplied combat seed, the +8 bonus lets her defeat the Mill watch in one hit. Heal her with Ivo first and she takes a counter before finishing the watch with her follow-up. Phase recall lets you try both choices.

Try **Stand beside Tem** in Debug at Mill Gate. With combat seed 2, Sable takes the first javelin on her shield for 12 HP and Tem survives the follow-up with 1 HP. Ending the phase without posting Sable puts Tem at death’s door.

**Weapon triangle break** works for both armies. When the initiating fighter lands a damaging strike at triangle advantage, the opponent loses their counter and follow-up for that exchange. A missed or intercepted opener leaves the opponent able to retaliate. The forecast names this condition before you commit.

Watch for the two separating arcs at contact and **Guard broken · No counter** on the opponent’s battle plate. Quick map battles use the same impact cue. Try **A spear at the chain** in Debug to send Sable against the Contract swords at Lantern Quay.

**First draw** lets a sword Duelist at half HP or below take their first legal counter before the attack. Enable it for both armies, or prepare it on an individual Duelist with **Assign combat skills**. The forecast moves the counter to the start of the order. If it takes the attacker down, the exchange ends there. Break can still stop a later counter. Try **The blade at the bend** in Debug to compare Lyra’s attack with Sera’s bow shot from two tiles away.

## Measured guard

Enable **Measured guard** in Campaign rules, or teach it to an individual Knight with **Assign combat skills**. A defending Knight who holds position suppresses follow-up strikes from both fighters, including the extra counter from **Stand fast**. Opening consecutive strikes, ordinary counters and support strikes keep their place in the order. Sleep prevents the guard.

Try **Hold the mill road** in Debug at Mill Gate. Tem’s Ash recurve can fire its two opening arrows at the Mill watch. The watch can counter, and his guard stops Tem’s second volley. Farther south, leave Sable in place to hold the Grain cart rider to one throw on enemy phase. Campaign authors can enable the rule for a custom chronicle.

## Far guard

Enable **Far guard** in Campaign rules or teach it to a Bastion through **Assign combat skills**. While the Bastion holds position, bows and magic from two or more tiles do half damage, rounded down to a minimum of 1. This includes a ranged Lamplight edge. Sleep prevents the guard. Moving forfeits it until the next friendly phase.

Try **Hold beneath the roof** in Debug at Mill Gate. Sable can throw a javelin at either the Roof marksman or the Wheel house guard. Their counters deal 4 or 9 damage while she holds her ground. Recall the phase and move her two tiles west to the shift bell. Both enemies remain at the same range, and their counters rise to 9 or 19 damage. Finish an action on the bell to turn back the Granite dock crew due on enemy phase five. The forecast shows which Bastion has Far guard. When it absorbs part of a landed strike, the damage cue appears with a blue shield ring.

## Quick volley

Enable **Quick volley** in Campaign rules or teach it to a Ranger with **Assign combat skills**. A Ranger who initiates at half HP or below shoots any earned follow-up arrows before the ordinary counter. Adjacent support strikes still follow the opening arrows. **First draw** takes priority and **Measured guard** can prevent the follow-up. Weapon uses and the normal speed requirement still apply. Both armies can use the skill.

Try **Before the spear comes back** in Debug at Mill Gate. Tem’s Ash recurve fires two opening arrows. With Quick volley on, the follow-up comes next and can finish the watch before the spear comes back. Recall before ending the phase and turn the rule off to put the counter between the two volleys.

## Cavalry charge

Enable **Cavalry charge** for both armies or prepare it on an individual Rider with **Assign combat skills**. Ride at least three tiles in one straight line and start an adjacent lance attack against the foe directly ahead. The move and attack forecast mark a qualifying charge. It adds four speed for deciding both fighters’ follow-ups. Accuracy, damage per strike, and eligibility for an ordinary counter use their usual rules. Javelin throws, combat arts, and Encircle use their own timing. A detour, a forced relocation, or a move made on foot spends the chance for that approach.

Try **Three strides on the mill road** in Debug. At seed 1, Jory can ride directly toward the Mill watch from the west. He lands an opening thrust, takes a counter, then defeats the watch with his follow-up. Approach from the south and the two fighters exchange one hit each. The watch still has 5 HP. Both branches leave Jory at 50 HP. Recall the phase to compare the approaches.

## Command range

Enable **Command range** in Campaign rules. Standing Lyra and enemy commanders give ordinary fighters on their side 10 Hit within three tiles. Orders affect attacks, counters and support strikes. A fighter takes the nearest commander’s orders once, and a commander loses their reach while asleep, downed or carried. A spent commander can still give orders.

Select a commander to mark their range. Hover over a reachable destination or move the keyboard cursor there to preview who gains or loses the bonus. Inspect a commanded enemy to see their orders. If fog hides the commander, the forecast still includes the bonus and the map keeps that commander’s name and reach hidden.

Try **Orders under the chain** at Reed Crossing in Debug. Check Tarin’s attack on the guard one tile east. Move Lyra one tile east to bring Tarin within range, then have Oren strike the wounded Renn at the tollhouse door to cut the guard’s support.

## Lamplight blade

From Chapter 8, equip the **Lamplight blade** at the war council. Sword users can cut normally in close combat. At two tiles the blade sends a magical edge that tests resistance and takes no weapon advantage or disadvantage. Its ranged strike loses 2 might and 12 Hit. Pavise can reduce the close cut. Both attacks spend one use when durability is enabled.

Try **The edge of the lamplight** in Debug at Mill Gate. Have Arden attack the Mill watch two tiles east. Recall the phase, move Arden one tile east and forecast the close cut. The watch can answer either attack with his javelin. When using the campaign editor, select the blade for a sword recruit or enemy under **Encounters**.

## Slip through

Enable **Slip through** for Duelists in both armies, or teach it to one Duelist with **Assign combat skills**. The route preview marks the visible enemy squares a solo Duelist can pass. They finish on open ground with their action available. Commanders and armored presses still block movement. Carrying another unit prevents the maneuver. An unseen patrol can stop a blind advance even if the route has already passed a visible foe.

Open **Past the Toll Guard** in Debug. Move Nell past the guard on the high bridge to the road directly north of the east toll chest. Then pick the lock before the porter acts. Recall the phase to try the same position with the rule off.

## Long sight

Enable **Long sight** for player Sharpshooters or prepare it on one Sharpshooter with **Assign combat skills**. A Sharpshooter who holds position can start an attack one tile beyond their bow's usual range. Only the extra tile costs 20 Hit. Move first and the normal range applies. Counters and support shots use the equipped bow's normal range.

Open **A shot from the bend** in Debug to try Tem's four-tile longbow shot at West Beacon. The Ladder lookout cannot counter from that distance. Move one tile east and the normal three-tile forecast recovers the accuracy and shows the lookout's counter. Phase recall lets you try the other choice.

## Bow Accuracy at Range

With **Bow Accuracy at Range** enabled, bow attacks and counters lose 9 Hit for each tile beyond two, to a minimum of 5 Hit. At an extra tile reached by Long sight, the forecast uses the larger penalty. Two-tile shots keep their original odds.

Start **A shot from the bend** in Debug and move Tem one tile east. With the experiment enabled, Tem and the Ladder lookout each lose 9 Hit in the three-tile forecast.

## Last ward

Enable **Last ward** for Wardens on both sides, or teach it to an individual Warden with **Assign combat skills**. Once per battle, a weapon hit that would take a Warden from 2 or more HP to zero leaves them at 1 HP. Follow-ups can still take them down. Healing preserves the spent charge, and a new battle restores it. Terrain damage and status effects bypass the ward.

In **One breath in the gallery** in Debug, end the player phase to see Meret survive the Gallery bow’s arrow. Linnet can heal Meret on the next turn while the rest of the company deals with the bow. Restart with the same seed and switch **Last ward** off to see the same arrow put Meret at death’s door.

## Lunge attacks

Enable **Lunge attacks** to add an option to adjacent melee forecasts. Choose **Lunge** to mark your landing in teal and the foe’s in copper. Press **F** to frame both squares. The exchange uses both fighters’ starting terrain, and they trade squares afterward if the attacker deals damage and both survive. Each fighter must be able to enter the other square. Commanders, pinned fighters, and fighters unable to move hold their ground. Carried allies move with the carrier. The order spends the attacker’s mounted retreat.

Mobile enemies can lunge to take cover, gain high ground, or occupy a defense objective. Inspect one to see the warning. In **The borrowed stair** in Debug, Sable can take the Upper stair guard’s square at Charter Steps and leave Arden beside him. Use phase recall to compare with an ordinary attack. The exchange and the new positions are saved together.

## One-roll weapon accuracy

Turn on **One-roll weapon accuracy** in the campaign’s rules, the campaign editor, or live Options. A displayed hit value of 64% then gives exactly a 64% chance per strike. Under the default two-roll rule, the same rating yields 74.44%. Hover over **HIT** in the forecast to see the actual chance. Both armies apply the chosen rule to attacks, counters, and support strikes. Staff accuracy has its own switch.

## Battle rhythm

Enable **Battle rhythm** in the campaign rules or the campaign editor’s rules settings. Each fighter’s Hit and Avoid move through an eight-turn cycle, from −10 to +10. The rhythm advances for both armies when the next player turn begins. A fighter’s place in the cycle follows their identity through transfers and phase recalls.

Inspect a fighter to see their current and next modifiers. The weapon forecast combines the attacker’s Hit modifier with the defender’s Avoid before applying the usual caps. Counterattacks and support strikes use the same rule. Encircle keeps its guaranteed hit, and staff accuracy keeps its own rules.

In Debug, open **Hold together at Cinderford** and forecast Oren’s attack on the nearby raider. Change the option to compare both odds at the same position. Reload the starter with the same seed to repeat the comparison before either side has rolled.

## Staff invocations

Choose **Debug → Choose an experiment setup → Three staves at the gate**. Each staff retains its ordinary healing spell and gains a separate command when **Staff invocations** is enabled.

| Staff | Command | Effect |
| --- | --- | --- |
| Waymark | Recall | Draw an ally two or three tiles away to a free square beside the caster. A downed ally keeps their rescue countdown. |
| Solace | Ward | Give an adjacent ally five resistance until the next player phase. |
| Horizon | Warp | Send an adjacent ally to any free, passable square within four tiles of the caster. |
| Rivet | Mend gear | Restore up to four uses to damaged equipment held by an adjacent ally when Weapon durability is enabled. |
| Lantern | Kindle light | Illuminate a patch of fog from up to five tiles away for the next enemy phase. |
| Mirror | Raise decoy | Place a stand-in within three tiles to draw one attack from an enemy pursuer. |
| Tether | Draw in | Pull a visible rank-and-file enemy two or three tiles away to an open square beside the caster. |
| Briar | Raise brambles | Give an open square two cover and fifteen avoid until the next player phase. Entering costs two ground movement. |

Try **The wind at Scribe’s Close** in Debug. Use Meret’s **Ward** on Lyra and end the phase. On a magical hit that costs fewer HP because of the ward, its crest lights up on contact and shows how much health it preserved. The forecast still shows the effect of all five points of resistance. The contact cue counts the HP the target had left to lose.

In **One phase to bring Sera home**, Ivo can Recall Sera with one player phase left. Lyra can then carry her or Esme can move into healing range. Recall spends a charge and preserves the rescue window. Warp and Ward require a standing recipient.

The caster spends their action, gains 15 experience and spends one use if durability is enabled. A relocated ally retains their action state, their paired companion and any dispatch. The invocation list shows the eligible targets’ portraits and the number of open landings. On the map, **Next landing** or **J** cycles through those squares at the current zoom. Press **Enter** to cast at the highlighted square. Recall and Warp show both squares as the ally disappears and reappears. Draw in pulls its target along a blue tether. New sight appears when the transfer lands.

In **Across the flooded stacks**, use Meret’s Warp to send Sable to the vault shutter at (9, 16). Have Sable wait there to light the stairs. Linnet can Recall her to (7, 18) even after she has acted. The shutter stays lit. With revised models and 3D battles turned on, both Wardens cast in close-up before the transfer plays on the map. Quick Map plays the full cast on the board.

The three-use Mirror staff is available at **West Beacon**, through the convoy if **Supply convoy and trading** is on. It still heals at one tile. **Raise decoy** places a false sentry on empty, scouted ground. An ordinary pursuer that can get within weapon range spends its attack and one weapon use to break the image. Commanders and enemies following a reachable objective or raid order keep their orders. One decoy can stand at a time. Units can pass through its tile, and any remaining decoy fades at the start of the next player phase. Try **A false sentry at West Beacon** in Debug to compare a decoy with healing Lyra.

In **A sentry made of light**, Meret and Linnet can each raise a decoy at (8, 4) ahead of Lyra on the Drowned Archive bridge. Turn on revised models and 3D combat to see the selected Warden’s cast before the sentry rises on the map. Quick Map plays the seal and the rising sentry on the board. Use Phase Recall to try the other caster.

At **The Unlocked Mill**, the new Commons staff can heal an ally from up to two tiles away. With **Staff invocations** on, choose **Gather light** to preview and heal every injured standing ally within three tiles. Each receives half the caster’s usual healing, rounded up and capped by missing HP. The caster earns 30 XP once and spends one action. The blessing costs two staff uses with durability on. A carried or downed patient still needs individual treatment. Try **The mill yard infirmary** in Debug to compare spending both uses now, repositioning to reach a third ally, or using the two charges for separate treatments. The group blessing draws on the multi-ally recovery staff in the original Fire Emblem. [Nintendo’s original manual](https://www.nintendo.co.jp/data/software/manual/man_ta2j.pdf#page=35)

**A blessing for the mill yard** in Debug gives Meret and Linnet a Commons staff apiece. In the 3D battle view, the camera cuts to the selected Warden for their cast, then returns to the map to show both seals and health gains at once. Quick Map plays the seals on the board. Skip preserves the recorded staff use and healing. Recall the phase to reopen the same position and try the other Warden.

The Latch staff arrives at **Charter Steps**. With **Staff invocations** and **Gates and drawbridges** on, **Release latch** opens a visible, closed gate within three tiles. Both armies can immediately use the passage. The caster spends one action and one use when durability is active. The spell releases ordinary gate bars. Floodgate decks and raised drawbridges use their own controls. Try **The petitioners’ gate** in Debug to compare the spell with working the winch. The chapter records the opening either way. [Nintendo’s Mystery of the Emblem manual](https://www.nintendo.co.jp/clvs/manuals/ja/pdf/CLV-P-VAAGJ.pdf#page=45)

The three-charge Rivet staff arrives at the **Drowned Archive**. With **Staff invocations** and **Weapon durability** on, **Mend gear** shows the current and restored uses before the caster spends an action. Choose the adjacent ally’s equipped item, or a damaged item in their field pack with **Supply convoy and trading** on. A repaired item stays with its owner and keeps any smithwork. The camp smith refills the Rivet staff. Try **One rivet in the archive** in Debug to compare a broken longbow, Lyra’s worn sword, and an ordinary heal. [Nintendo’s Mystery of the Emblem manual](https://www.nintendo.co.jp/clvs/manuals/ja/pdf/CLV-P-VAAGJ.pdf#page=46)

The Tether staff arrives at **Three Witnesses** with two uses when durability is active. **Draw in** previews free arrival squares and leaves the enemy’s health, equipment, and allegiance intact. Hover over an arrival square to see the target’s weapon reach from there. Commanders and the command press hold their ground. With **Staff accuracy** active, a resisted cast spends the turn and charge. In Debug, use **Clear the ferry steps** to pull the east cloister guard north of Ivo. Tem can then read the ferry clause outside the guard’s javelin reach.

The Briar staff arrives at **Three Witnesses** with three uses and adjacent healing. **Raise brambles** targets an empty, visible plain or path tile within three squares on an outdoor battlefield. Only one patch can stand at a time. Both armies can cross it and use its cover. Fliers keep their normal movement and defenses. The patch withers at the next player phase, and Phase Recall restores the previous ground and staff uses. Try **A hedge in the lane** in Debug to compare Lyra’s counter forecast on the same square before and after Meret’s cast.

With revised models and 3D battles enabled, Meret presses one palm down and Linnet traces the ground before lifting their hand. The flash stays at ground level. The brambles grow after the view returns to the field. Quick Map plays the growth on the board, and Skip preserves the same cover and staff use. Phase Recall lets both Wardens try the same patch.

## Battlefield consequences

At the war council, **Field Reports** replays the chapter briefing and earlier battlefield reports that apply to the current campaign. At Crown Approach, the porter’s report appears if the company recovered Reddeep’s shift pay. It names the Gardeners’ walk as a starting approach. Replaying it uses the company’s current survivors and keeps preparations intact.

Finish an action on the **Carters’ Tally Board** at (17, 17) in No Toll on Bread. The carters explain how the potters mark a barrow for entry behind the loading yard. At Kiln Court, open **Positions** and choose **Cooling Sheds** to send slots five and six near the wash channel. The first four slots still approach the granary from the west. If the East bridge bow also received safe conduct, choose either flank from the same menu.

Escort Neri to the lockhouse at Needle Weir to unlock **Carters’ yard** at the Bent Mile. In **Positions**, choose the yard to move slots five and six behind the flour shed. Sable can reach the shed in one move from the yard, and Meret can get beside Kit before the first enemy phase. The first four slots stay on the main road. Try **Neri’s ribbon on the wicket** in Debug to compare the openings.

At Cinderford, **Escort civilians** adds Pell the ropewright. He heads for his shed unless an ally beside him chooses **Guide to ferry slip**. Escort him across the new plank before the company leaves Cinderford. At Reed Crossing, choose **Ropewright’s lane** under **Positions** and assign fighters to slots five and six to start them beside the lower deck. The other slots start on the main road. With **Gates and drawbridges** on, either wing can lower the deck. Try **Leave a coil on the bank** in Debug.

At Reed Crossing, the east millrace has two permanent bridges and a winch that opens a shorter crossing. Finish an action at the copyhouse before enemy phase nine to turn back the Lock-road collector. Carry that order into Greywood to send the Lantern patrol to the charcoal road on enemy phase four. Its usual arrival near the evacuation route is enemy phase two. Try **An order for the charcoal road** in Debug.

At Lantern Quay, spending the pilots’ seal at the chain desk recalls the South quay boarder and unlocks **Positions → Bonded yard** at **Weights and Measures**. Send slots five and six into the yard while the first four take the scales road. With **Gates and drawbridges** on, finish an allied action at the latch at (22, 9) to open the clerk’s wicket. A rider can reach the hidden watch roster in the same player phase. Both armies can use the open wicket. Spending the seal at the outer post instead gives the west scales to the Outer Pilots when **Local companies** is on. Try **One order for two berths** in Debug.

At the Old Aqueduct, choose **Read the gauge** at (23, 16) to unlock **Lens stair** at Starfall. Choose **Take the ledger** at (32, 7) to unlock **Millers’ road**. If you recover both, choose one route under **Positions** for slots five and six.

In Debug, **The hours the mills lost** starts at Starfall on Hard with both records. On the Lens stair, have Galen raise the east grille and send Noor through to read the mirror log on turn one. On the Millers’ road, have Galen raise the dispatch gate. Noor can reach (31, 11) on the first turn, within reach of the Post-house bow. The register takes another move.

Read the dispatch register at Starfall to unlock **Post road** at Reddeep. Choose it under **Positions** to start the last two allies at (22, 14) and (22, 15). The register still gives the post clerk evidence at the hearing.

In Debug, **Letters under the bell** starts on Hard with the register, the apprentices’ conversation and the mirror log. From **Apprentices’ stair**, Hale can release the furnace anchor on turn one. From **Post road**, have Hale muffle the shift bell at (24, 14) to stop the Slag-yard patrol. The mirror log adds the footboards at (25, 16), so Yuna can reach (26, 16) beside the vent crew on the same turn. The first steam burst comes after enemy phase six on either route.

With **Steam vents** on, Reddeep’s quench catwalk discharges after enemy phase four and every three phases thereafter, costing each exposed grounded fighter up to 7 HP. Reading the mirror log on Starfall’s east terrace gives Reddeep’s crew enough warning to hold the first burst until phase six. The Shift bailiff still arrives on phase four. An ally who finishes an action at the quench relief valve at (17, 11) stops the bursts for the rest of the battle. Try **Before the quench bell** in Debug.

Reddeep’s east yard offers the vent crew a second refuge. With **Gates and drawbridges** on, finish an allied action at the washhouse crank at (28, 14). The lifted shutter makes the washhouse six steps from the crew’s starting square. Use **Guide to the washhouse** with an adjacent ally to change the crew’s destination. Get them inside before the battle ends to unlock **Coal cart lane** under **Positions** at Crown Approach. Two allies can start in the lee of the scullery while the other four take the main approach. Try **Take the workers to the washhouse** in Debug.

Read the delivery book in **The Warm Granary** before enemy phase four. The night watch brings it to Lantern Quay and the grain skippers refuse passage to the Contract swords. The hired swords arrive at the east gangway on enemy phase five instead of taking the inner dock on phase three. An amber triangle marks their new landing. If you use the pilots’ seal to turn back the cutters, the swords still arrive. Try **A place on the grain barge** in Debug to face both eastern arrivals while choosing where to spend the seal.

After the watch arrives, use **Copy the cargo list** at the same desk. The hired swords keep their original timetable. The skipper offers two places at **Grain landing**, close to the storm bell and the pilots’ manifest. In Debug, **The watch and the cargo list** lets Sable send the book and Meret free Pella on turn four. Recall the phase and let the watch march to try the late action. **The watch and the cargo list at Lantern Quay** opens at the war council. Choose Grain landing in Positions to put Sera and Meret on the outer pier.

Deliver the scales ledger in **Weights and Measures** and the carpenter meets the company at **Pale Weir**. His beams give infantry a direct northern crossing to the surveyor. The Ward’s north-bank longbow covers the landing, and enemy infantry can cross the same beams on their turn. If the ledger stays behind, the channel keeps its middle and southern crossings.

At Mill Gate in Chapter 23, the north and south footbridges each cross both channels. Reach the shift bell at the north crossing before the dock crew arrives on enemy phase five. The crew will lay down their axes and bring the bell clapper to the council. If they march, a child brings the night shift’s thumbprints instead.

Read the east lease roll at Mill Gate before the tally detail arrives. It normally marches on enemy phase five. Lowering the east winch opens the shorter route and calls it forward for the next enemy phase, giving Jory until the end of the player phase to reach the board first. Try **A door opened from this side** in Debug to make that choice on turn four. At Charter Steps, the receipts make the Watch relief wait in the lower street until enemy phase five. The war council and the amber marker show the new time. The Granite reserve also arrives on phase five. Try **Two turns on the lower stair** in Debug.

If the East tally detail has already marched, finish an action at the board to collect the miller’s copy. The detail stays in play. At Charter Steps the copy draws the Granite reserve to the eastern registry lane at (18, 16) on phase five, while the Watch relief still takes the lower street on phase three. Campaign authors can add **Dialogue after the reserve arrives** to a reserve interception under **Story → Tile events**. Use **Visited after arrival** in **Outcomes** to link the late visit to a different scene or reinforcement approach.

**Next site [J]** cycles through scouted sites in deadline order, followed by sites without a current deadline. If two deadlines tie, the chapter’s order decides which comes first. At Mill Gate on turn four, the shift bell and lease board are both due on phase five. Lowering the east deck moves the tally detail forward, and the lease board moves ahead of the bell. Chest and supply raids use their current phase, including delays earned in earlier chapters and advances caused by reset pressure.

Escort Anwen to shelter at Charter Steps to unlock **Readers’ stair** in the Drowned Archive. In **Positions**, the approach moves slots five and six behind the stack partition while the rest of the company starts by the west intake. Send a Duelist to pick the copper proof case before the courier moves on enemy phase five. The split leaves fewer allies to reach the Archive’s two commanders. Try **The stair the readers kept** in Debug.

If the copper courier escapes the Drowned Archive with the counterproof, the East terrace outriders follow the stolen towpath in the Council War Table battle on Hard. They reach the mill stream’s south bank on enemy phase six. Inspect the outlined approach on the battlefield or its amber triangle on the field map to see their timing. When **Reinforcements wait on arrival** is enabled, you have the next player phase to respond. Try **The riders below the mill** in Debug.

The plate proof at (12, 18) in the Drowned Archive gives the Reed carters the measurements to rebuild their bridge. Finish an action on the proof tile before defeating the commanders. On the Council War Table, the bridge spans (12, 18) and (12, 19) across the west channel. The path from (12, 20) to the north bank costs three movement points once it opens. Both armies can cross.

Finish an allied action at the weights cupboard (7, 10) in **Weights and Measures** to refill tonics and take the night clerk’s survey. In **The Roads We Keep**, the lock crews use the three marked footings to build a crossing at (28, 18) through (28, 20). The route from the south-bank road to the lock stair goes from 19 movement points to 4. Both armies can cross. An older save that already records the cupboard visit also gets the bridge.

The Bent Mile’s drivers remember the boat at Lowwater. The north weir crew gives different evidence depending on the scales ledger. Ada’s ferry mark and the final landing register also respond to earlier map actions. These branches use the company’s actual campaign history when the chapter or its Debug replay opens.

In **Campaign editor → Story → Battlefield consequences**, add an opening or closing beat, choose a chapter and event, select **Completed** or **Missed**, and write the dialogue. The condition can refer to a visited tile, delivered dispatch or named opponent recruited. The chapter’s opening can read earlier battles. Its closing can also read the battle just fought. The dialogue editor can preview either passage directly.

## Personal encounters

Each Charter recruit has an exchange in their arrival chapter. Sable, Jory, Tem and Arden speak with their chapter’s commander the first time either initiates combat. Meret and Linnet have an exchange on their first successful staff heal. The same captions play before combat in both presentation modes. The save records each encounter together with the action, so it plays once unless the action is recalled. Arden’s encounter changes the opening at Charter Steps.

With **Battlefield conversations** enabled, Sable and Jory can talk at Lantern Quay, Meret and Linnet at Scribe’s Close, and Tem and Arden at Mill Gate. Press **H** to find a pair. Select either recruit from an adjacent tile and choose **Talk to** the other. Only the person who starts the conversation spends an action. The conversation can change the next chapter’s opening. At Scribe’s Close, Meret and Linnet arrange for the millwright to lay a plank across the cart lane’s end of the race. Try **The width of the litter** in Debug to hear it before the final enemy phase.

At Starfall, Galen and Noor can talk about two apprentices sent to the furnace. After victory, choose **Apprentices’ stair** under **Positions** at Reddeep. The last two slots deploy beside the lower catwalk at (11, 11) and (11, 12). The first four still take the main gate. Get the quench workers to shelter to read the apprentices’ names among the survivors. Try **Two empty beds at Starfall** in Debug. Let Galen start the conversation so Noor can still engage Sen and learn what happened to the valley dispatches.

At Mill Gate, have Tem and Arden talk about the order that shut the mill after dusk. The clerk’s reply opens **Clerk’s entrance** under **Positions** at Charter Steps. The last two allies start at (14, 12) and (15, 12), four and three movement from the watch roll on foot. On Hard, a member of that pair can sign the roll before the East watch relief marches when the company holds both flags. Four allies still approach both flags from the west. Try **Leave three lines** in Debug to compare the formations.

At Crown Approach, Rhea and Elian need to meet at the **Stable arch** (8, 5). Put either one on the tile and bring the other beside them. Rhea offers her seal to clear the ash workers’ stair. After victory, **Ash stair** under **Positions** sends the last two slots below the Sun Engine’s drainage bell. Turn the signal there to recall the Anchor detail before enemy phase four. Try **Rhea’s name in the book** in Debug.

In **The last two needles** on Hard, the company has both stairs, the larder crossing and the guard’s pass. The pass sends Boiler relief to (27, 21) on enemy phase seven. The first steam burst is due after phase five. The furnace feed at Reddeep is already cut, so Vael starts with two live anchors.

Choose **Bakehouse stair** in **Positions** and select Noor. Hover over the gallery anchor at (10, 1) to check its effect. Release it on turn one to reduce Vael’s attack bonus from six to three. Choose **Ash stair** instead and select Rhea. The drainage signal at (5, 11) shows the deadline for stopping the Anchor detail. **Sound evacuation** recalls it before enemy phase four and gives the pump crew a way out.

## Recruiting an opponent

Enable **Battlefield conversations** before deployment in *The Roads Between*. In chapter 15, keep Sable near the north road when the mounted courier arrives on enemy turn three. In chapter 21, take Tem to the beacon guard. A speech bubble marks the opponent. Select the named ally on an adjacent tile and choose **Talk**. The opponent joins on that square with their remaining health proportion and both units spend their actions. Killing a prospective recruit can cost the company that person permanently when permadeath is enabled. Surviving recruits who never spoke still have their later scheduled arrival.

At Pale Weir in chapter 20, take Meret to the lower towpath and choose **Talk to Linnet**. Before joining, Linnet treats the Ward’s wounded. After joining, Linnet can take up their Vigil staff for the company on the following player phase. The patient register appears in the opening at Scribe’s Close. Try **A book by the gauge** in Debug to start beside Linnet and use Phase Recall to replay the conversation.

The quay and mill bridge remember those conversations. In the campaign editor, choose a noncommander under **Encounters**, pick the future recruit and their speaker, and write their exchange. The opponent and recruit must share a class. A campaign can use the recruitment as a condition in its story editor.

## Mounted retreat

In **Debug → Choose an experiment setup → The narrow pier**, Bram can ride onto a bridge, throw his javelin and retreat onto the quay. Turn on **Mounted retreat (Canto)** to use the same rule with Jory or any allied Rider in the campaign. After an initiated fight the surviving rider may spend the movement they have left or choose **Hold position**. Rough terrain, other units and carried patients affect the remaining range. The rider gets one attack. Action saves record both the exchange and the chosen stopping point.

**Enemy mounted retreat** is a separate rule. After attacking, a surviving enemy Rider on a mobile order may spend the rest of its move to leave the company’s attack ranges or get out of a flood. Commanders and riders guarding a position hold their ground. Try **A javelin on the wagon road** in Debug. End the phase to see the Wagon outrider throw at Lyra and ride east. Turn the rule off to leave him within Lyra’s reach, or move Meret to (10, 7) and cast **Freeze** before ending the phase.

Enable **Dismount Riders** to trade a Rider’s action for a change of stance. On foot they lose two movement and Canto, use infantry terrain costs, and take ordinary damage from anti-cavalry weapons. Remount also spends an action. A Rider with a passenger or an airborne reedwing stays in the saddle. The stance survives a battle save and resets when the company deploys again.

**Indoor dismount** applies the on-foot rules to both armies on marked battlefields. Spare horses wait outside the Drowned Archive, and grounded Riders stay on foot through reinforcement arrivals, saves and Phase Recall. Airborne reedwings keep flying. Turn the rule off to restore mounts in the current battle. A Rider who previously dismounted by choice can still remount with their usual command. In Debug, try **Leave the horses at the intake**, then attack the reader one tile west with Bram.

## Night fog and signal lamps

With **Enemy scouting** enabled, enemies on fog maps share sight. Rangers can spot a fighter for another enemy, and heavy rain can hide that same fighter. A patrol can still follow its route, and enemies can still advance on known objectives. Attacks, hostile staves, siege bells and decoy strikes use the targets the enemy company can see when it issues an order.

Try **Beyond the watch’s sight** in Debug at Greywood. Sera stands five tiles from the Creek watch. The downpour cuts his sight to four. End the player phase, then reload the setup and turn off **Enemy scouting** to compare his response from the same position.

With **Enemy scouting** active, **Search last sightings** lets pursuing enemies check a square where they spotted an ally at the end of the previous enemy phase. A fresh sighting takes priority and current sight still determines attack targets. Battle saves and Phase Recall carry the reported squares. Try **Tracks in the rain** in Debug. Sera has slipped west from Greywood’s landing. End the player phase to watch the Creek watch check the empty tile, then compare the same position with the search rule off.

On maps with fog inactive, enable **Enemy order preview**, select an enemy, and choose **Preview order**. The arrow follows their planned movement, and a marked tile shows an intended target when there is one. The plan uses the start of the hostile phase. Prior enemy or local company orders can change it.

Press **I** to open the field chart. Blank squares are unexplored. Dim terrain shows the last route the company surveyed, including bridges and doors as they looked at the time. Enemies and active sites appear only in current sight. If **Scouting reports** is on, a hollow amber diamond marks an enemy’s last known square. Terrain surveys follow battle saves and phase recall. A move you can still undo previews sight without committing it to the chart.

In **The Unbound Cover**, either brush at the long paper wall can open a door to the other approach. An ally who crossed by the sheltered south road can draw from behind the wall and reach the north well without circling the strip. The opening also gives the enemy a route. Try **A brush on each side** in the Folio’s Debug menu.

On the south side of that wall, finish an action on the scribe’s rubbing at (23, 12). It uncovers a blue ink well at (26, 13). Paint from there to open a sheltered crossing behind the yard watcher. This road can carry both armies, and its light reveals the far bank. Painting it adds a traveller’s arrival to the ending. Try **The road under the rubbing** in Debug to start with Ivo on the clue and Oren one tile from the hidden well. Phase recall restores the unread rubbing and hides the well again.

In **Beneath the Flood Line**, the gallery and vault have shutter lamps. Read their sight previews and finish an action on either lamp to open it. The gallery lamp spots the bow across the upper intake. The vault lamp reveals the examiner and the approach to the copper plates. The new service bridge reaches the lower aisle. If the east watch lowered its gangway after Charter Steps, that route still reaches the vault sooner. Both lamps also light nearby combat scenes. Try **Light below the flood line** in Debug. Earlier Archive battles already in progress resume on their original layout.

In the tome, **Blot out ink roads** lets a unit close a crossing from either bank. Scout the span and clear everyone off it before spending the action. A gilded crossing loses its light when blotted. The original inkwell can redraw it. An enemy reserve alerted by the first stroke still assembles. Try **The ink behind us** in Debug.

**Advance into fog** lets a selected ally attempt the teal movement tiles beyond shared sight. An unseen enemy leaves that route in the preview. On contact the ally stops at the last open tile and spends their action. Use a scout or a lantern when you need to know the route before committing. Ordinary attacks and mounted retreats still use scouted ground.

Enable **Contested signal lamps** to let an enemy pursuer spend an action darkening a lit lamp it can reach. Station an ally on the lamp to protect it. At West Beacon, losing a relay lamp also sets back the signal objective. Try **Keep the charcoal lamp lit** in Debug.

At the Drowned Archive, the low vault shutter can be closed by the Low stair sweep. Keep Sable on it to see the examiner and the dry steps. Clear the lamp’s square and finish an allied action there to reopen it. Try **Keep a hand on the shutter** in Debug to compare holding the light with withdrawing over the service bridge.

Escort Marta to shelter at Pale Weir to start West Beacon with the charcoal relay lit. With **Fog and scouting** enabled, it reveals the watcher on the east bend and counts as one of the three signals. If the Torchrush crew puts it out, finish an action on the lamp to relight it.

Enable **Commander withdrawal** so Assayer Pell takes the seal toward the Records stair on enemy phase four at the House of Measures. Hold the exit to keep him on the field. The company can still win by holding the standards or delivering the dispatch. If Pell leaves, his orders bring the Canal foreman to Pale Weir one phase earlier and advance the Granite signal corps at West Beacon. Try **The seal at the stair** in Debug.

Press **I** for the field map and look for the orange arch at the Records stair. Point at Pell or the arch to see the connection when both squares are in sight. Choose the stair to center the map at the current zoom and read when the withdrawal starts. The terrain card names the ally holding the stair.

When a commander reaches a scouted exit, their sprite walks past the battlefield edge. Press **Tab** to skip that step. Action saves record the withdrawal before it plays.

**Fog and scouting** starts enabled in The Binder’s Folio, its standalone chapters and new Roads Between runs. In The Roads Between, fog covers Reed Crossing, Greywood, Kingsroad, Glass Harbor, Windscar Pass, Crown Approach, Needle Weir, Lantern Quay, Pale Weir, West Beacon and the Drowned Archive. Each standing ally scouts three tiles in every direction. Rangers scout five. **Raise lantern** spends the selected ally’s action and extends their sight by three through the enemy phase. The fog clears outward from the lantern before the game shows newly visible enemies and sites. Press **Tab** to skip the animation. The company can move and target within its shared sight. Hostile patrols know the ground and can attack from outside it.

On Hard at Cinderford, the Mill bridge watch covers the middle crossing with a three-tile bow. Its shorter-range limit gives an adjacent attacker an opening. Clear the watch and finish an action at the signal post (10, 7) before enemy phase three to prevent the Ferry levy from arriving. **Before the third mill bell** in Debug starts with the watch at seven HP and lets you compare interception with allowing the riders to arrive.

At **Reed Crossing** on Hard, the Tollhouse relief assembles at (14, 3) on the enemy phase after the toll lamp opens. If the shutter stays closed or fog is disabled, the relief keeps its enemy-phase-five schedule. Ivo can equip the Lantern staff from the war council and choose **Kindle light** to reveal Renn for one phase while the shutter remains closed. In Debug, **A light beneath the toll chain** starts on turn three with a three-charge Lantern staff and Lyra on the lamp. Compare the temporary patch of sight, the permanent signal, and the marked reinforcement approach. [See the actual browser comparison](../build/review/reed-hard-toll-relief/a-light-beneath-the-toll-chain.jpg).

At Cinderford, enable **Supply raids** and secure the orchard baskets before the raider moves on enemy phase four. At Greywood, the ferryman and his son lay a short crossing and light the east landing before deployment. Both armies can use the boards. The lamp reveals the Creek watch even in rain. If the baskets were lost, a unit can take either of the upstream or downstream bridges and finish an action at the lamp to light it. Try **A lamp for the ferryman’s boy** in Debug.

At Glass Harbor, use **Release the flour** at the marked barrels on (24, 16). At Windscar Pass, open **Positions** and choose **Flour cart track** to send slots five and six ahead of the main company. They start at (5, 11) and (6, 11), reveal the ravine post in fog, and can send Kest’s recall on turn one. The South road patrol still arrives on enemy phase three if the recall goes to the ravine. Keep it for the south road if the western line needs the reprieve. Recalling the Ravine patrol lets the guides show two allies the **Cistern stair** at Old Aqueduct. Try **The road the carters kept** in Debug.

On Hard at Glass Harbor, use **Raise storm flag** at (33, 19) before enemy phase eight to turn back the Mole relief. The signal lights the ravine lamp in Windscar before deployment. If the relief gets through, visit the same tile and choose **Help the pilot**. In Windscar’s **Positions**, choose **Pilot’s stair** to send slot six to (9, 21). The ravine lamp is dark, but Bram can light it on turn one and reveal the Sheep track bow. Try **A rope for the last pilot** in Debug.

At Crown Approach in **The Roads Between**, open the garden lamp at (7, 10) to see the service moat. If the quench workers reached shelter at Reddeep, their porter lights it and lays the planks before deployment. Spend another action at the lamp to turn it toward the palace gate. Gold tiles show new sight and violet tiles show where fog will return. Turning it back relights the moat. Try **A light the gate can see** in Debug.

At **Needle Weir**, finish an action at the western catwalk shutter to reveal the marksman guarding the crossing. Securing the Lowwater pump-yard supplies also starts the lockhouse lamp lit and its side plank lowered. The lamp reveals Neri’s shelter and the ground where the Lockhouse bailiff can appear on Hard. Try **A lantern on the catwalk** in Debug.

At **Pale Weir**, finish an action at the Middle lock lamp to reveal the sluice mage and the surveyor. On Hard, the Ward recognizes that signal and the Stone road escort assembles on the next enemy phase. The escort waits on early arrival. With the shutter closed or fog off, it arrives on enemy phase three. Bringing the scales ledger from the House of Measures opens the northern causeway and lights its lamp without alerting the escort. Try **An open shutter** in Debug to compare the two arrivals from turn two.

The Lower lock surveyor takes a four-stop circuit between the towpath and the stone road. He can leave it to attack and resumes from his pending waypoint when no attack is available. In **The surveyor makes his rounds** in Debug, Sera sees him from the towpath on turns one and five. With **Scouting reports** enabled, clearing an empty tile removes the old sighting. **Campaign Editor → Encounters** lets you give an armed sentry up to six distinct waypoints connected by land.

Enable **Hold the line** to let a standing Knight stop a grounded foe entering an orthogonally adjacent tile. The foe keeps their attack, and a rider spends their remaining movement for that action. An ally starting their next move on the line can leave it. Flyers and lone Duelists using **Slip through** can cross. The gold brackets and terrain card identify a line only when the company can see the Knight. An unseen line can interrupt an advance at the adjacent square. Try **Shields at the winch** in Debug. With **Assign combat skills** enabled, a Knight can learn Hold the line individually.

Try **Two lights in the gallery** in Debug to scout the Drowned Archive with a Lantern staff. Aim Meret at (8, 4) or Linnet at (9, 4). With 3D battles and revised models enabled, both show a personal casting gesture before the target seal opens. The spell spends one use and lights its area through the enemy phase.

To author this choice, create a signal lamp under **Story → Tile events**. In **Encounters**, select that lamp for **Arrive on field trigger** and set the scheduled enemy phase. The landing marker appears once the signal has been given and the company has sight of the approach.

Try **The two roads from Hallow** in Debug. The carters carried flour through the granary screen and the infirmary patients reached the garden door. Both routes are available in **Positions**. With Bram in slot six, the **Sisters’ track** puts the Towpath lamp within one move. The **Carters’ track** starts him on the east bank near the southern crossing. The main road puts him within reach of the bridge patrol.

At Kingsroad, the **North bridge lamp** reveals the bridge patrol and the road toward the checkpoint standard. The **Towpath lamp** reveals the Quay watch and the toll register along the southern road. The clerk leaves the Towpath lamp lit at deployment if the company read the attendance roll in Hallow Abbey. Use **Light bridge lamp** or **Light towpath lamp** on the corresponding tile to keep that road in sight. The Crown relief rider still receives his orders on enemy phase four unless you reach the register first.

Choose **Read toll register** before the relief rider arrives to start Glass Harbor with the **Market quay lamp** lit. **Read freight orders** at the east landing before enemy phase six to turn back the toll escort and earn the sling bridge. The porters match the drivers’ receipts and open the lamp along the first warehouse approach. The farther **Bonded quay lamp** answers to Faye’s separate conversation with Marshal Orr. Either lamp can still be lit by hand.

Visit the kiln lamp at Greywood before the Kiln relief arrives to recover Esme’s message. At Hallow Abbey, choose **Sickroom grate** under **Positions** to start the last two slots by the lower gallery while the others approach Prior Ash from the west. The southern path reaches the attendance roll without opening a gate. With **Hard campaign** and **Gates and drawbridges** on, opening the gallery wicket early makes the Tithe guard assemble that enemy phase. He would normally arrive on enemy phase three. Try **What the roll leaves out** in Debug. Select Rook or inspect the wicket to see gold footprints at (24, 11). Choose **Open gallery wicket** to open the path for Sera. The footprints turn red when the guard is due. If the approach is blocked, he can enter on a nearby tile. Recall before ending the phase to close the wicket again.

When a gate, winch or lamp can bring reserves forward, inspect it to see their approaches. The map marks only tiles in sight. A hidden approach still gives a warning without revealing its location.

Escort the vent crew to the western shelter at Reddeep to start Crown Approach with the **Scullery lamp** lit. It reveals the Larder guard and the route to the tonics. On Hard, the cooks’ message sends the Outer palace relief to the west road on enemy phase six. If the crew stays behind, the relief uses the east stair. An ally can still light the scullery lamp by hand. Try **A room above the kitchen** in Debug.

Compare **The cooks’ false orders** and **The last coal wagon** in Debug. Both start on Hard at Crown Approach with the quench workers’ bridge and the wage sheet. In **Positions**, choose **Gardeners’ walk** in the first setup. The amber triangle at (4, 8) marks the redirected relief. Hover to check the arrival phase. The marker appears only in starting sight.

In the second setup, the crew reached the washhouse. Choose **Coal cart lane** and send Hale to raise the shutter at (24, 13). Sera can light the scullery lamp at (24, 12) on the same turn. The Larder guard comes into view and the relief still takes the east stair.

Windscar’s two runners share **Kest’s recall**. Finish an action at (4, 5) before enemy phase three to turn back the South road patrol and give the wagons time. Send the recall from (6, 10) before enemy phase four to turn back the Ravine patrol instead. The guides then offer **Cistern stair** under **Positions** at Old Aqueduct. Its last two deployment slots begin within reach of the old gatekeeper’s tally.

Select an ally and point at a reachable tile, or move the keyboard cursor there. Pale blue marks new sight. Violet marks tiles that would fall back into fog after the move. The preview counts the company’s shared sight, including allied scouts, lanterns and painted roads. Enemies and sites stay hidden until the unit arrives. With **Advance into fog** enabled, **If reached** marks routes an unseen patrol could interrupt.

Turn on **Walls block scouting** to hide what lies beyond solid walls. The face of the wall stays visible, and a scout can look around an open corner. Hand lantern previews follow the same rule. Airborne scouts, permanent signal lamps and Lantern staff light can see over walls. Opening a gate or breaking a wall immediately opens the sightline. Try **Around the paper wall** in the tome’s Debug menu. Preview Sera’s lantern from behind the fold, then move her one tile south and one east to bring the Page cutter into bow range.

The southern binding well in **The Binder’s Folio** requires current sight of its destination. Move Sera to (13, 17) or raise a lantern beside the well, then spend Oren’s action to paint a sheltered road. The terrain card warns if moving Sera would put an unpainted landing back in fog. Drawing the road reveals the Gutter guard and keeps the binding shelter lit when Sera leaves. **Light across the binding** in Debug sets up the choice. Fog and scouting can be turned off to paint without a scout.

In **The Unwritten Road**, drawing the north ink road alerts the Rubric guard. Its approach is marked with two footprints if the far bank is scouted. It assembles at the start of the enemy phase, can counter if attacked, and first takes orders the following enemy phase. The south ink road does not alert the guard. Try **The hidden ink well** in the tome’s Debug menu to reach the north control. The response travels with a battle save, and phase recall restores the choice if the road was drawn during the current player phase.

In **The Last Margin**, the southern nib on the second river draws a gold-edged road. The landing keeps a four-tile radius in sight while the company prepares to reach the Knife slit. Inspect the nib to preview the area. The light persists with the road when you save and reload.

**The Binder’s Folio** puts all three battles in one chronicle. Choose **Enter the Binder’s Folio** from the title. **Fog and scouting** and **Draw ink roads** start on and appear together under **Battlefield rules**. On deployment, the illustration turns like a leaf to reveal the page under it. Move a unit onto an inkwell. Hover over **Draw an ink road** or focus the command with the keyboard to mark the newly lit tiles in gold. The dashed outline marks the span both armies can cross. When the brush reaches the far bank, the ink wash recedes from the landing and enemies come into view. **Tab** skips the brush and reveal. An open road keeps its span and landing visible even once the painter leaves. Gilded ink lights a wider area. Painting at the index well in the first chapter opens a narrow middle crossing in the first river of the second chapter. This shorter route runs close to the Black nib guard.

On **The Unwritten Road**, move Lyra one square east to the first well. **Paint east** draws a straight road and lights the bend where the Red ink keeper waits. **Paint north** draws a blue road that lights the grove and gives cover on the span. The well supports one open crossing at a time. A ready unit on the well can redirect the ink when the old span is empty and in sight. The preview shows new sight in gold and returning fog in violet. **A second stroke** in Debug starts with Oren ready to redirect the east road into the grove. With **Scouting reports** enabled, the chart keeps the keeper’s last sighting after he disappears. Recall the phase to restore the east road.

In **The Unbound Cover**, two wells share one charge of copper ink. The northern route reveals a watch and bow above the middle strip. The southern route lands near trees and leads to a second nib that reveals the loose leaf. The other west well dries when you commit a stroke. Use **One road through the cover** in Debug to compare the routes with phase recall.

**Paper runners** lets a Warden spend an action to fold a scout onto an adjacent scouted square once per manuscript battle. It has 4 Move, 2 sight and 1 HP. It can use inkwells and paper doors on the turn it unfolds. Enemies can target it, and tearing it leaves the company’s losses and rewards untouched. Each page starts with a fresh fold. Enable the rule in Battlefield rules, or use **A runner in the margin** in Debug.

In the linked and standalone versions of **The Unwritten Road**, the inkwell one tile east of Lyra’s default position can put the road back across the Binder’s blot. Draw it to show the Red ink keeper and give the next ally a direct route to the bend. Both armies can cross. Go around the blot to keep the shortcut closed or to bypass it with engineering disabled.

The small well west of the paper wall offers **Draw a door**. Inspect the command to see the squares that lose their wall shadow. The wall folds onto the page, giving both armies a two-tile route between its banks and the company a shorter approach to the crooked well. Try **A door between the lines** in Debug to open it with Oren and reveal the Page cutter. Spending a different action at the well leaves the wall standing.

In **The Last Margin**, the well at (30, 11) offers another paper door. Draw it to cut through the wall between the approaches to the Outer margin and the Knife slit. The company can switch exits without going around the east edge, and the open doorway lets ground scouts see into the lane on the other side.

The well at (24, 12) paints a short road to the dry fold in the center of the second river. Move another unit onto the fold at (27, 12) and draw south. This second stroke reveals the Slit keeper and opens a flank toward the Knife slit. Both armies can cross. The southern nib remains a direct route for Elsi. Try **The road in two strokes** in the Folio’s Debug menu. Both wells can be edited under **Story → Tile events**.

The well at (24, 6) reaches the forked inkwell at (27, 6). **Paint north** makes a permanent crossing into the trees. **Paint south** lights the Outer margin and reveals its archer for two turns. Only one route can take the ink. Inspect either command to preview its span and light, or point at the well on the field map to see both possible routes. Try **One stroke left** in the Folio’s Debug menu and use Phase recall to compare the choices.

The endpaper well at (24, 21) paints a permanent bend behind the Knife slit. The new road lights the landing at (28, 22), revealing the Binder’s first inscription and the Paper shearer if he has arrived. Finish an action on the inscription to carry its words into the ending. Try **A way through the endpaper** in the Folio’s Debug menu.

Read the inscription and evacuate **The Last Margin** to unlock **Unstitched seam** under **Positions** on the next page. Two allies can start at (23, 15) and (24, 15) on the middle bank while the others deploy west of the copper wells. Put Sera in slot three to reach and paint from the loose-leaf well on turn one. The road lights the names and the path to the clasp. Try **Leave a thread loose** in the Folio’s Debug menu.

The engraver’s well on the first page, at (13, 4), paints a route above the Red ink keeper. The road reveals the Upper margin watch and fades after two turns if the span is clear. The watch can cross it too. With **Scouting reports** on, the field map keeps a hollow diamond at the last sighting after the watch drops out of sight. Try **The engraver’s shortcut** in Debug. If you used the well, the Fold lamp at (20, 10) starts lit on the next page. It reveals the Seam scribe and the northern inkwell for the second river. You can also send a unit to the lamp and light it by hand.

In **The Last Margin**, the north nib on the second river lights both banks and reveals the Margin bow. The ink fades two player turns after painting. It recedes from the far bank toward the original well, and fog covers the landing again unless an ally can still see it. A figure on the span holds the road open to the next turn. Either inkwell can redraw the same road. Try **Two turns of ink** in Debug to start on the near bank, or **The brush on the far bank** to have Lyra paint back toward the company and reveal the Seam scribe. The longer southern route holds its light and gives Elsi time to cross.

When a road fades or is blotted, it leaves short stains in the water at the ends of the span. Inspect a stain in sight to read that the painted road washed away. Redrawing the road covers the stains again.

Before ending the phase, hover over or focus **Ink dries next turn** to see which clear spans would close in amber and which ground would lose sight in violet. Select the command to move the cursor to the far bank. On any fog map, **Light fades next turn** shows which tiles would fall out of sight when hand lanterns and staff lights expire. Both previews use the current formation. Movement, casualties and changes to the battlefield during the enemy phase can affect what the company sees next turn.

In **The Unbound Cover**, drawing the north copper road reveals the Copper watch, then the wider light expires at the start of the next player turn. The crossing and its landing stay in sight. Hover over **Bank light fades next turn** to see where fog will return. Send Sera onto the road to scout past the landing. The south copper road holds its light. Try **One road through the cover** in Debug to compare the two routes from the same formation.

The blue road in **The Unbound Cover** reveals the Yard watcher on his first circuit past the bank. He leaves the light, returns to the landing and can use the painted span to attack. With **Contested signal lamps**, he can put out the yard lamp if the company leaves it unguarded. Try **The road under the rubbing** in Debug.

**Enemy ink erasers** starts on in The Binder’s Folio. The Rubric guard can spend his action on the far bank to wash away the empty northern road once he has assembled. Hold the landing or keep a unit on the span to protect it. If the road closes, its scouting light goes out and the well can redraw it. The southern road gives the company an unchallenged crossing. Try **Keep the road in ink** in Debug. In the campaign editor, assign an **Enemy ink eraser** to a storybook ink well under **Story → Tile events**.

In the linked chronicle, **Escort civilians** gives Elsi a way out of **The Last Margin**. She waits beside the southern nib until there is a route to her folded shelter. Paint the gilded road to reveal the Slit keeper and bring the shelter into sight. Keep a fighter near Elsi as she walks across. Her escape and detention lead to different closing scenes. A civilian on a painted road prevents anyone from blotting it. Try **The map beneath the ink** in Debug.

**Enemy summons** starts enabled in **The Binder’s Folio**. The Copyist prepares the Closing rider for enemy phase six. On Hard, he also prepares the Amber proofreader for enemy phase five. A violet seal appears when the caster and landing tile are both in sight. Inspect it for the scheduled phase. Summons can counter as soon as they appear and take their first orders on the following enemy phase.

Defeat the Copyist to cancel his remaining summons. Silence, Sleep, or standing on the landing tile delays the next attempt. Pending summons survive a battle save. With the rule off, those enemies arrive as ordinary reserves.

At Glass Harbor, finish an action at either quay lamp to light the market or the bonded landing. Try **A light on the market quay** in Debug to reveal Admiral Vale and the bow above him. At West Beacon, send a runner to the north watch rail or the shutter east of the ridge. The eastern shutter also diverts the signal corps if you reach it before their arrival. Each lit station reveals a five-tile radius for the rest of the battle. Hand lanterns and permanent signals survive a mid-battle save. In the campaign editor, **Support fog of war** allows fog on an ordinary battlefield, and **Light a signal after an action on this tile** turns a tile scene into a permanent signal. Choose its sight distance with **Signal radius**.

Point at a scouted signal or use **Next site [J]** to see the squares it would light outside the company’s current sight. The terrain card gives the count. Enemies and sites in that area stay hidden until the signal opens.

Press **I** to open the north-up field map. Gold pennants mark public objectives. Teal squares mark scouted crossing controls, gold squares mark signal lamps, and coral diamonds mark visible enemies. A lamp takes on a brighter gold after it is lit. Click a square on the chart to center the battlefield there while keeping your zoom.

In the Folio, point at a scouted violet well or gold paper door on the field map to trace the crossing to its landing. Click its square to inspect the crossing on the battlefield. A dry well stays marked after its ink goes to another crossing. A painted road appears as solid ground on the chart. The preview leaves enemies concealed until the company sees them.

Switch on **Scouting reports** to keep a patrol’s last observed square on the chart after it disappears into fog. A hollow amber diamond marks the old square. Click it to inspect the turn, name and weapon from that sighting. Committed orders and the start of a player phase update the reports. Scouting the old square empty clears the mark. Seeing the patrol again updates its location and equipment. The reports travel with a battle save and return to their earlier state when you rewind the phase.

At West Beacon, light the north rail, charcoal pass and eastern ladder signals to win before the seven-phase deadline. Press **G** to cycle the three stations, or open the field map with **I** and find their gold pennants. Finish an action on a station’s square to light it. The red shutter still turns back the signal corps. A completed relay brings the abbey’s answer and opens a plank across the ferry ditch at Scribe’s Close. In Debug, choose **The abbey answers** to begin with two signals lit.

The Lantern staff becomes available at West Beacon. With **Staff invocations** and **Fog and scouting** enabled, select **Kindle light** and aim anywhere within five tiles that would uncover new ground. The preview counts the new squares and keeps hidden units concealed until casting. The light reveals a three-tile radius through enemy phase and costs one action and one staff use when durability is on. Try **A light over the ridge** in Debug to compare scouting with healing Lyra. Fire Emblem’s earlier manuals describe staves that target distant positions. [Nintendo’s Mystery of the Emblem manual](https://www.nintendo.co.jp/clvs/manuals/ja/pdf/CLV-P-VAAGJ.pdf#page=17)

## Local companies hold standards

With **Local companies hold standards** enabled, reading the north watch’s oil book in chapter 21 brings the West Ridge Lamplighters to the secondary standard in chapter 24. Taking the roll call in chapter 25 brings the Witness Plain Carters to their own town on the final war table. An empty standard that the locals guard flies green. A friendly unit can reinforce it. An enemy can take it, and clears the locals’ hold for as long as they occupy it. Lyra’s army still has to claim the primary standard and survive the required enemy phase.

At the Charter Steps, enable **Field engineering** and finish an action at the petitioners’ gate to shorten the southern route to the upper standard. The shortcut enters the Ward seal bearer’s range. On Hard, taking both standards summons the East watch relief with a Hookguard sword. The gate attendant carries her tally to the clerk after the gate swings open. If the gate stays locked, the clerk leaves room in the minutes for the witnesses he could not hear.

In the story editor, an opening battlefield consequence can assign a named local company to any secondary standard. A post linked to a route pin follows the town when the author moves it. The same saved deeds drive both the opening conversation and the battle objective.

### Local watch patrols

Enable **Local watch patrols** before deployment to put the local companies earned by earlier deeds on the board as green units. They take their own phase after your orders and before the enemy moves. They can step up to two tiles from their posts to attack, return to a clear post when they have no shot, and take healing from the company. A banner loses its local defender when the patrol moves away or falls. In **The Lamplighters’ watch** at Charter Steps, cover the western banner while the Lamplighters move to shoot.

The **Watch class** on an opening consequence sets whether the company fields a Ranger, Knight, or Vanguard. A suspended battle keeps the watch units deployed on that attempt and resumes any unfinished local ally phase.

## Weapon proficiency and camp forging

**Weapon proficiency** awards one training point for each strike, restorative casting or staff invocation. Late arrivals start with training in their class weapon. The six grades run from E to S. Advanced gear lists its required rank in the company arsenal. Previously equipped gear stays usable when enabling the experiment on an existing save. Each weapon rank adds two hit over E. With a staff, reaching C and A adds one healing each.

**Camp forging** gives the company two starting ingots and one more for each chapter advanced. Select a recruit’s equipment in camp and use **Forge** on a weapon or staff. Its three upgrades cost one, two and three ingots. Each weapon tier adds one might and two hit. Each staff tier adds one healing. The smith improves that recruit’s copy. Returning to an earlier chapter cannot generate extra ingots.

## Consecutive weapon strikes

Switch on **Consecutive weapon strikes** to try brave-style exchanges with the **Dueling blade**, **Willow lance** or **Ash recurve**. The initiating wielder strikes twice before the defender answers. A four-point speed lead allows a second pair after retaliation, for as many as four strikes. A defender using the same weapon gets a normal counter. The order strip shows each possible strike, with one durability use required for each. A fall ends the exchange immediately and a partner’s guard blocks only the first landed hit.

## Evacuation roads

Enable **Evacuation objectives** for chapter 16, *The Bent Mile*. The short chalk road leaves the map north through the toll wall. The longer wagon road runs east close to the reeve. Move a recruit onto a marked edge and choose **Escape**. A carrier takes their paired ally or rescued patient with them. Departed units leave the map and retain their equipment, training and wounds for chapter resolution. By default, the last standing unit must collect any stranded survivor before leaving. Fallen units remain subject to the campaign’s usual loss rules. After the first unit leaves, this battle stays a withdrawal even if the option changes.

With **Emergency withdrawal** on, the last standing ally can review a departure that leaves wounded allies on the field. The preview marks their tiles and names each person and their fate. The action completes the chapter immediately. Permadeath makes the losses permanent, and **Death events & legacy supplies** can award legacy credit. With permadeath off, the wounded return at the next council and **Sacrifice costs & openings** applies its configured recovery penalties. Lyra must be carried out if she is down. Try **One more trip to the fold** in Debug.

The road taken by the last unit determines what the company sees at Kiln Court. Authors can add up to four named edge exits to a rout map in the campaign editor. Each exit becomes a selectable event in the story editor.

## Keys, chests and stealing

At Kiln Court the door guard carries the key to the stamp drawer. The gallery archer carries the printers’ key at the Archive. Enable **Locks, keys and theft** to open those chests. A Duelist can pick a chest from its tile or an adjacent square. Any ally can open it with the right key once the enemy on its tile has been driven off. Keys drop when their holder falls. Faster Duelists and Corsairs can also take a key directly from an adjacent foe, or take one of the enemy’s actual held tonics if they have room for it. Opening and stealing each spend one action.

Also enable **Enemy tonic theft** to let marked enemy Duelists and Corsairs steal from adjacent allies with lower attack speed. A thief can hold one stolen tonic at a time and can drink it when wounded. A faster recruit with room in their pouch can take the tonic back. Try **A hand in the medicine pouch** in Debug, then end the phase and have Nell cross one tile east to recover a tonic. In the campaign editor, select a regular Duelist or Corsair in **Encounters** and turn on **Steal field tonics**.

Kiln Court’s drawer holds two smithing ingots. The printers’ case holds three. The same ingots enter the company’s forge balance, and a chest can pay out once per campaign. The option, the open lid, the kit and the script for reading its contents can all be tried independently of forging. In the campaign editor, choose **Place a locked chest** on a tile scene, then name the box, choose the enemy who holds its key, and set the reward.

At Reddeep, finish an action at the **Loading yard chalk mark** on (12, 17). Its directions unlock **Search ground** within three tiles. Choose **Find search area** or inspect the chalk mark again with the cursor or **Next site [J]** to outline the visible, passable ground covered by the clue. The exact cache stays buried until an ally searches it. Most allies search underfoot. Duelists and Corsairs also check adjacent tiles. An empty search still spends the action. The cache holds two smithing ingots and can pay out once. **The shift’s buried pay** in Debug starts Hale beside the clue and Nell beside the hidden square. Phase Recall restores the unopened cache.

Bring the wage sheet to Crown Approach to unlock **Positions → Gardeners’ walk**. Slots five and six start by the garden hedge while the first four take the main road. In **The Roads Between**, the ally in slot six can reach the garden reflector in one step. The moat still needs the quench workers’ planks. If you also escorted the vent crew to the washhouse, you can choose **Coal cart lane** in the same formation menu. Try **The names in the ash** in Debug. The payroll returns at the hearing after the Sun Engine.

Enable **Enemy chest raids** and **Locks, keys and theft** to contest the printers’ case at the Drowned Archive. From enemy phase two, the Gallery bow makes for the case, takes it, and heads for the orange escape tile in the southeast. A gold chest appears above a carrier in sight. Steal its key before it empties the case or block its escape to buy time. Defeat the carrier or take its surrender to recover the contents and the ingots. A faster Duelist or Corsair can also stand next to the carrier and spend one action on **Recover chest**. Try this with Nell in **Catch the toll porter** in Debug. If the carrier gets away, the final council has to copy the charter by hand.

On a locked chest in the campaign editor, enable **Order the keyholder to take this chest**. Choose a starting enemy phase and a passable map-edge escape tile. The keyholder must be a mobile enemy already on the field. The route must connect their starting tile, the chest and the exit. Under **Story**, a future scene can react to a successful raid.

On the field map [I], a gold diamond marks a carrier in sight and an orange square marks a visible raid exit. Point at a carrier to see a dotted line to their exit when both are visible. Select the orange square to center the battlefield and read which chest uses the exit.

If the Toll chest porter escapes at the Bent Mile, the impounded chest appears on Kiln Court’s east drying floor. The Drying floor guard has the key, and a Duelist can pick the lock. Recover the warrants and two ingots before defeating Olt. Securing the warrants at the Bent Mile still earns the earlier plank over the wash channel. Try **The chest on the drying floor** in Debug.

The evidence also travels. At the scales in chapter 19, opening the stamp drawer lets an injured brickmaker identify her missing-toed goose on the Ward’s receipt. Recovering the printers’ case puts a damaged letter F in the final assembly’s first proof. Meret and Linnet each recognize a different piece of the record. If either has fallen, the witnesses can still speak for themselves. The Kiln Court and Drowned Archive each have their own painted dialogue setting and close-combat scenery. Choose **Grain Yard** or **Print Room** in the editor to use those locations.

## HP-cost combat arts

Enable **Commander combat arts** to allow an enemy commander to choose an art on their turn. Inspect the commander on the map to see its name and HP cost. The commander compares its normal strikes with a single committed strike, accounting for support, guards, a possible counter and the health it would spend. The player and commander switches work independently.

In the attack forecast, select the art to see the fighter’s HP after payment, new damage and hit rates, and the actual strike order. Select **Use ordinary attack** to compare. Only confirming the attack spends HP. A missed or guarded art still costs HP and one ordinary weapon use when durability is enabled. An art cannot take the fighter’s last HP. Paying can put the fighter into Wrath range before the blow. The defender keeps all eligible counters.

| Weapon | Art | HP | Effect on one strike |
| --- | --- | ---: | --- |
| Sword | Slip the Guard | 3 | +1 might, +20 hit, +10 critical |
| Hookguard sword | Disarming Blow | 4 | +15 hit, disables a surviving foe’s physical weapon after the exchange |
| Practice sabre | Check the Blade | 2 | +12 hit, stops at 1 HP, no critical |
| Watchtower bow | Pinning Shot | 4 | −1 might, +15 hit, pins a surviving grounded foe on damage |
| Lance | Set the Point | 4 | +4 might, +15 hit |
| Kiln pike | Drive Back | 4 | +2 might, +10 hit, pushes a surviving foe |
| Axe | Split the Beam | 5 | +7 might, −10 hit |
| Bow | Still the String | 3 | +2 might, +30 hit |
| Magic | Draw the Ember | 4 | +4 might, +10 critical |

Each art uses the equipped weapon’s reach. An ordinary attack can still be better when a fighter qualifies for multiple strikes.

The Kiln pike is available in camp at Chapter 17. With **Supply convoy and trading** enabled, withdraw the copy from the convoy before equipping it. Equip it with **HP-cost combat arts** on to learn **Drive Back**. A damaging hit moves the foe one square directly away from the pike after counters if both fighters survive. Amber marks the landing. A blocked, occupied or unscouted landing leaves the foe in place. Commanders, anchored foes and flyers hold their positions. The strike still costs its usual HP and weapon use and foregoes mounted retreat. Knights and Riders keep their fitted outfits with the pike. Try **Make room at the kiln** in Debug. Strike the door guard with Sable, then send Meret through the square he leaves open.

Turn on **Disarming blows** to use **Disarming Blow** with the Hookguard sword, available from Chapter 6. It spends four HP on one strike. A damaging hit disables a surviving target’s physical attacks and counters after the exchange, through the end of their next phase. The target keeps their current counter and can still move on their turn. Commanders and spell users are immune. A Mending staff’s **Restore** can clear the condition earlier. Campaign authors can give a commander a Hookguard sword to use with **Commander combat arts**. Choose **Catch the guard’s weapon** in Debug to try Lyra’s attack and restore Oren in the same phase.

The Practice sabre is available from Chapter 2. Equip it with **HP-cost combat arts** and **Field surrender** enabled. **Check the Blade** makes one strike against an eligible enemy with at least 2 HP. The defender can still counter. To grant safe conduct after the exchange, use a second ready ally while both allies are adjacent to the wounded foe.

The Watchtower bow unlocks in Chapter 5. With **HP-cost combat arts** enabled, equip it to use **Pinning Shot** at two or three tiles. A damaging hit holds the surviving foe in place through their next enemy phase. The foe can still retaliate or attack from that square. Commanders, armored command presses, and airborne fighters resist the pin.

Try **Hold the ladder** in Debug at West Beacon. With **Revised models** on, Tem raises the Watchtower bow at an angle, sets both feet for the pull, and opens the camera to the three-tile lane at release. His Ranger, Sharpshooter, and Pathfinder outfits use the motion. After the return, **Pinned** marks the Ladder lookout on the map. Select him to see the reach of attacks from that square. Phase Recall lets you try Tem’s ordinary shot from the same tile.

Enable **Combat art training** in the campaign rules or the editor to earn arts through weapon practice. A recruit learns ordinary arts at family rank D and specialty weapon arts at rank C. Every attempted strike builds practice, including counters and misses. Practice is shared within a weapon family. You can leave **Weapon proficiency** off to try this without the rank bonuses or equipment restrictions. Turn on the relevant rules for the art you want to use.

In Debug, choose **One stroke from ready**. Lyra faces the Ropewalk bow at Cinderford with three Sword practice points. Forecast **Slip the Guard** to see the missing point, then attack normally. On the next player phase, forecast the same art and check its 3 HP cost. Recall the first phase before ending it to undo the practice as well as the attack.

## Enemy drawbridge crews

With **Gates and drawbridges** and **Enemy drawbridge crews** enabled, the Lower lock surveyor can spend an enemy action to work the far winch at Pale Weir. It lowers the settling deck and lifts the old towpath. Anyone standing on the span that would rise holds the winch in place. Taking the near winch first leaves both armies using the resulting route. With **Enemy order preview** on and fog off, inspect the surveyor to see the order. Try **The winch across the water** from Debug, then replay with Sable on the old deck.

## Heavy weapon recovery

With **Heavy weapon recovery** enabled, a fighter who starts an exchange and swings a Tempered sword, Gatekeeper pike, Kiln pike or Breaker axe loses 2 Defense and Resistance when the exchange ends. The original counter uses their defenses at the start of combat. A swing that misses still leaves the fighter overextended. The penalty lasts until the start of their next phase and applies to both sides.

Try **The guard after the blow** in Debug at Kingsroad. Check Lyra’s forecast, swing at the guard to her east, then inspect her before ending the phase. Use Phase Recall to replay the opening. Campaign authors can set the switch in **Rules**.

## Spell exertion

With **Spell exertion** enabled, the Gale folio costs 1 HP per cast, Ember costs 2, and Thunder costs 3. Both armies pay for each attempted spell, including misses, counters, support strikes and strikes against breakable walls. The caster must have at least one HP left after payment. Staves work at their usual cost.

The **Mothlight folio** is available from Chapter 7. A hit restores half the HP the foe actually loses, rounded down. Misses, fully blocked strikes and strikes against walls give no recovery. Mothlight restores HP on counters and costs 2 HP per release with Spell exertion enabled.

The attack forecast shows the price and how many strikes the caster can afford at current HP. Damage before a counter or follow-up can prevent it. **Draw the Ember** adds its 4 HP cost to the equipped folio’s price. In **The cost of thunder** in Debug, Tarin has enough HP for one spell. Have Ivo heal him first to see a second cast in the same forecast.

## Commander health reserves

Enable **The Binder’s spare leaf** on the Folio’s campaign options to give the final Binder a one-use reserve of 22 HP. When a strike or siege shot first reduces him to zero, he regains that amount, capped by his maximum HP. Overkill never carries into the reserve. The current exchange continues, including eligible counters and follow-ups. The clasp opens only on the final defeat.

Campaign authors can set **Reserve HP** for a commander in the **Encounters** tab and enable **Commander health reserves** for the campaign. A reserve already spent stays spent when you resume a battle. Phase Recall restores the reserve only when the recalled starting position still had it.

## Faultline axe

The Faultline axe becomes available at Mill Gate. Each strike that would hit a combatant has a 20% chance to turn back and deal up to 12 HP to the wielder. A backfire spends one weapon use with durability enabled. If both fighters are still standing, counters and follow-ups go ahead. The forecast flags backfire and the risk of a fall. The axe is too unstable for covering strikes from an adjacent ally. In the close-up, the flash starts at the axe edge while the damage number appears over the wielder. Corsairs keep their fitted outfits and motions when they equip it.

Try **A crack under the edge** in Debug. Mara starts with 11 HP and can fell the Mill watch in one clean hit. With seed 472019, the first strike puts her at death’s door. Recall the phase and heal her with Ivo to survive the same backfire. With seed 1, the axe holds and the watch falls. The experiment draws on Fire Emblem’s Devil Axe. [Devil Axe mechanics](https://fireemblemwiki.org/wiki/Devil_Axe)

## Escort civilians

At the Drowned Archive, select a standing ally within one tile of Kes and choose **Guide to the lamp room**. The command spends the ally’s action. Kes takes the baby one square south at the end of the enemy phase if the way is clear. Keeping the original route to the bindery lets him dry the letters that reveal the north saddle for the finale. The Council opening remembers either safe arrival. Try **One door for Kes** in Debug.

The Archive closing follows what happened to the letters. The bindery route supplies directions for a new flood notice and the North saddle. The lamp room saves one address for a single notice. If the Ward detains Kes, the printers put his name on a sheet for the hearing.

The Council signing follows the same record. The shepherd adds his winter gate to the survey, or the lamp keeper collects the addresses that fill in the gaps between houses. If Kes was detained, Lyra brings the clinic’s intake slip to the signing and sends the first order to both Ward gates. Kes returns to the clinic after the order goes out.

At Kiln Court, Pella is carrying seventeen clay buttons out of the granary. In the Drowned Archive, Kes is trying to reach the bindery. Switch on **Escort civilians** to put them on the field. Choose their name in the company command panel to locate them, then press it again to locate shelter. Their green diamond marks the person. They can share a military unit’s square.

Hover over an **Escort** command or focus it with the keyboard to mark the next step toward shelter. The arrow uses the current positions of visible troops and only follows a route in sight. After the enemy finishes acting, each civilian walks one square toward shelter along a passable route. Hostile troops can block a road. If an armed foe is on or beside the civilian at the end of that phase, a standing ally must also be on or beside the civilian to keep them free. Pursuing foes can move to intercept a civilian when they have no attack. A staff user can protect a civilian. Enemy healers cannot detain one.

At **Greywood** on Hard, the Charcoal guard occupies Eda’s sanctuary at (2, 10). She follows the road while the guard holds the door, then waits beside the occupied shelter. In sight, the shelter turns orange and its terrain card names the guard. Try **The blocked charcoal shelter** in Debug. End player phase five with Tarin beside Eda, then restart the setup and have him defeat the wounded guard from two tiles away. The clear shelter turns green and the next-step preview returns. Ending the phase now lets Eda reach shelter and plays her wheel scene. [Compare the actual browser outcomes](../build/review/greywood-charcoal-guard/edas-shelter.jpg).

At **Reed Crossing**, try **Two roads for the flour** in Debug. Select Mara and choose **Guide to the drying shed** to send the wagons one square east from the prepared fork. The drivers’ warning sends Greywood’s Kiln relief to the far bank on enemy phase six instead of five. Cover the five-step road to the mill from the same fork to unlock **Millers’ landing** in Greywood’s **Positions** screen. The last two deployment slots start by the eastern creek, one within a step of the lamp order that turns back the relief. Keep the rest of the company with Eda. Secure a shelter before taking Renn’s standard.

At **West Beacon**, Runa carries a map scratched on a lamp spindle. Cover the five-step road to the charcoal kiln at (16, 13). Her map lets the abbey cook lay two beams across the ditch at Scribe’s Close. An ally standing beside Runa can instead spend an action to guide her to the stone byre at (11, 15). She can reach it in two enemy phases from the starting square. The warning she sends from the byre delays the Ferry warrant runner from enemy phase three to five at Scribe’s Close. Lighting the last relay signal can end the battle while Runa is still on the road. Try **Runa’s two roads** in Debug.

If the Ward detains Pella at Kiln Court, it takes her to the tally pen beside the delivery book at (10, 7). Move an ally onto that tile and choose **Free Pella**. She resumes walking toward the cooling shed. Cover her all the way to shelter before defeating Quartermaster Olt. Her testimony delays the Late escort at the House of Measures from enemy phase four to phase six. Try **The tally pen** in Debug. At the House of Measures, compare **Pella’s buttons at the scales** with **Pella’s buttons in the tally pen**. With the testimony, the council and the amber triangle in Positions show the two-turn delay at (2, 8). Both Hard setups use the scales ledger objective. The escort still enters beside the receiving desk.

If the Ward detains Anwen at Charter Steps, she starts the Drowned Archive in the plate vault pen at (13, 17). Free her with a standing ally and guard her for three enemy phases as she walks south to (13, 20). Reach shelter before defeating the second commander to get her testimony to the council. The Terrace levy waits until enemy phase eleven, giving you two more turns to reach the bell. Sheltering Anwen back at Charter Steps still earns the Readers’ stair approach to the Archive. Try **The receipt from the pen** in Debug.

If the Ward detains Marta at Pale Weir, she starts the Drowned Archive in the east intake pen at (28, 19). Free her and cover the aisle three squares north to the printers. When she reaches shelter she corrects the Ward’s reading. With **Harder enemy forces** on, the Granite surgeons take the high road in the final chapter and arrive on enemy phase six instead of four. Marta and Anwen can both be held in the Archive, in separate pens. Try **The hour beside the reading** in Debug.

Winning the map early leaves their journey unresolved. Getting them to shelter or letting them be detained changes the later scene at the scales or the final assembly. In the editor, enable **Escort a civilian to shelter** on a dedicated tile scene, set their name and shelter coordinates, and write their arrival dialogue. The story editor offers both outcomes to later chapters.

## Partner and patient handoffs

Enable **Partner and patient handoffs**, then choose **Assist an ally** beside another standing ally. **Hand over** gives your passenger to the neighbor. **Take over** collects theirs. The recruit issuing the command spends one action. The receiving carrier must have room. A partner immediately lends their class bonus to the new lead and must brace again to guard them. A patient keeps their remaining bleeding time and stays protected in transit. A dispatch stays with its bearer. Try the exchange with Oren, Lyra and Ivo in **Debug → Two at the bridge**.

## Adjacent support strikes

With **Adjacent support strikes** enabled, an unpaired ally standing beside the attacker can strike between the opening attack and the defender’s first counter. They need a usable weapon that can reach the target from their own tile or the lead’s tile. The forecast names the supporter and shows their damage, hit chance and position in the exchange. When several neighbors qualify, the one with the highest expected damage lends a hand.

In full 3D battles, the lead steps aside for the supporter and returns before the defender can counter. The supporter’s name appears while their weapon is in play.

The helper gets one attempt per friendly phase, even if their own action has already been spent. A support blow uses one weapon charge, can miss, grants training and deals half their usual damage with a minimum of one on a landed hit. A braced guard can block it. It cannot critical, double or break a weapon triangle. Enemy formations can assist each other too. Paired formations, patient carriers and HP-cost combat arts use their own combat rules.

## Encircle formations

Enable **Encircle formations** in Campaign options. Put three ready, grounded allies on three sides of a grounded foe. Each ally needs an equipped sword, lance or axe that can attack at one tile. Select the foe with one of those allies, then choose **Encircle** in the forecast. The named flanking allies spend their actions pinning the foe. The lead spends one weapon use for a guaranteed hit with six extra damage. A surviving foe can counter. If all four sides are occupied, the forecast picks the first two eligible flankers in north, east, south, west order, skipping the leader.

Try **Three sides of the stair** in Debug. Arden and Sable hold the two approaches while Lyra faces the Upper stair guard. Compare the ordinary forecast with **Encircle**. Spending either ally’s action makes the formation unavailable. Use **Phase recall** to try the exchange again. The campaign editor can turn the rule on for a custom chronicle.

## Retaking a standard

In **The Roads We Keep**, Dame Vey guards the paved road until an ally raises the council flag. At the start of the enemy phase, she leaves for the council steps even if the abbey flag is still empty. She takes a reachable route toward the bearer and attacks the bearer when in range. If the standard empties, she holds where she stands. Drawing her away lets the other wing use the paved road.

Try **The flag above the rail** in Debug. Move Lyra north and end the phase, or leave the flag empty and compare Vey’s response. In the campaign editor, assign **Retake primary standard** to an armed enemy on a seize map. In Story, a phase scene can play once when an enemy with that order is ready to respond. Finale saves already in progress keep Vey’s earlier guard order.

## Status staves and cures

Enable **Status staves and cures** for hostile invocations and cures. The Beacon staff’s **Silence** seals a caster’s magic and staff commands within three tiles. The Vigil staff’s **Freeze** prevents movement within two tiles. The Vesper staff’s **Sleep** prevents an enemy within two tiles from moving, acting or countering. Conditions last through the afflicted unit’s next friendly phase. The Mending staff’s **Restore** clears them on an ally within two tiles, including at full HP.

Choose the invocation on the command panel and select its target. The caster spends one action and one staff use when durability is enabled. Enemy healers give an injured ally priority over binding a foe. The target’s inspection panel shows the active conditions.

Press **R** on the tactical map to see blue seals where a visible enemy can move and cast a hostile staff. Inspect a marked tile for the invocation names. Select a single enemy and press **T** to keep its range visible while selecting allies. The display follows current sight and usable movement. Silence still targets magic and staff users, and commanders are immune to Wither.

The Warm Granary’s surgeon carries a Vesper staff and can threaten either approach to the quartermaster’s yard. Keep a Warden in range to wake the first fighter sent in. In the Drowned Archive the gallery medic carries a Vigil staff. Try **Debug → Choose an experiment setup → Sleep at Crown Approach** to compare a guard’s forecast before and after Sleep.

The company can equip the Discord staff at the Drowned Archive. Cast **Discord** on a rank-and-file enemy within two tiles. On the next enemy phase, that unit attacks the closest fighter they can reach, favoring their own side when distances tie. The defender can counter. Commanders and staff users are immune to the cast, and **Restore** removes it early. Try **False colors in the archive** to make the upper gallery reader turn on the bowman. *The Sacred Stones* includes a status that makes units attack nearby fighters from either army. [Nintendo’s original manual](https://www.nintendo.co.jp/3ds/ambassador/pdf/man_pajj.pdf#page=29)

On clear maps, the target list previews whom an affected fighter could attack from the current positions. Earlier moves can change that order. The Discord cast still shows its own hit chance when staff accuracy is enabled.

The **Wane staff** also becomes available at the Drowned Archive. Both armies can use **Wither** against a rank-and-file opponent within three tiles. Maximum HP drops to three quarters of its usual value, rounded down with a minimum of one. The preview shows the resulting ceiling. A second cast cannot stack the effect. Restore or the end of the battle brings back the usual maximum, and current HP stays where it was. Try **The Wane staff** in Debug to cast Wither on the gallery reader and use Restore on Lyra. *Fates* uses a related effect for its Hexing Rod. [Fire Emblem Fates rods](https://serenesforest.net/fire-emblem-fates/inventory/rods/)

With **Harder enemy forces** on, the Stack infirmarian brings a Wane staff to the Archive’s east stacks on enemy phase four. Finish an action at the infirmary ledger at (29, 14) before that phase to send him back to the beds. The copper courier moves on phase five if Chest raids are on. Try **The second list** in Debug to read the ledger, rush the copper case, or send one fighter to each. A cast from fog marks the recipient on the map while the caster stays hidden.

Turn on **Staff accuracy** to compare guaranteed status effects with a displayed hit chance. Caster power raises the chance and the target’s resistance lowers it, including the protection from Ward. A resisted cast uses the action and one staff charge when durability is on. Healing, Restore and support invocations still resolve directly.

## Venom weapons

Enable **Venom weapons** or open **Debug → Choose an experiment setup → A Bitterreed at Kingsroad**. A damaging Bitterreed bow hit applies two phases of venom. Another hit refreshes the countdown. After each of the afflicted fighter’s own phases they lose up to four HP, down to a minimum of one. Being carried pauses the countdown. The forecast marks the risk, and the figure’s map marker shows the remaining phases. Mending staves can cast **Restore** with this experiment alone.

## Exposing strikes

Enable **Exposing strikes** or choose **An opening at Kingsroad** in Debug. A fighter who initiates an exchange with a Dueling blade and lands a damaging hit exposes a surviving target. The target loses up to three physical defense after the last strike and recovers at the end of its next friendly phase. A Mending staff can cast **Restore** immediately, even at full HP. A target carries one exposure at a time.

In the Kingsroad setup, check Sera’s shot at the Crown scout, then attack the scout with Lyra’s Dueling blade. The same shot forecasts six damage after exposure, up from three. Oren starts exposed so Ivo can demonstrate Restore during the same player phase.

The bow reaches two or three tiles. It enters company stock in Chapter 5. The Contract bow at Lantern Quay carries the same weapon. Hold the east pontoon with support from a Mending staff, or give ground and defend the lamp from the west. Campaign authors can assign the bow to either army.

## Campaign fatigue

Each attempted weapon strike adds one fatigue, including counters, support strikes and misses. A successful staff action adds two. Lyra is exempt. Everyone else has a personal limit of one quarter of maximum HP rounded up, with a minimum of five. Crossing the limit leaves the recruit free to finish the current battle.

When the army returns to camp, an exhausted recruit must sit out the next chapter. A ready reserve fills their place when one is available. You can still visit their dossier, equip them and read their supports. Sitting out one completed chapter clears all fatigue, even below the limit. Mid-battle saves retain fatigue already earned, including by recruits who have escaped the map. Turning the experiment off suspends fatigue gain, rest and deployment restrictions.

Enable **Rest draughts** alongside **Campaign fatigue** to give the company one shared draught per section. Use it in an exhausted recruit’s company record to clear their fatigue, then choose whether to add them to the formation. Unused stock expires at the next section. An ordinary retry keeps the spent draught. A section restart restores fatigue and supplies from its rally point. Try **One draught before Kingsroad** in Debug to choose between Oren and Ivo.

### Tactical rewinds

Enable **Tactical rewinds** before deployment to start with two recalls. After issuing an order, open the battle menu and choose **Recall phase** to spend one. The whole player phase starts again with its original positions, supplies, combat rolls and objective state. The opening position and remaining charges travel with suspended battles and transfer codes. A permanent loss closes the current phase, including its memorial and rewards. A fighter on death’s door can still be saved. Turning on the rule during battle first records the next player phase.

The camera holds its current view while a blue trace fades from each ally’s old position and a gold ring marks their restored square. The battle displays how many recalls remain. Press Tab or the controller’s Start button to skip the effect.

### The sampler at the Bent Mile

With **Escort civilians** enabled, Kit takes the southern drovers’ lane in Chapter 16. The cooper’s shed is close to the southwest reinforcement point. Keeping a rear guard there takes a fighter away from the escape routes and the attack on the reeve. If Kit reaches the shed, her flour sample changes the wording of the charter in Chapter 22. If the levy detains her, her father brings the seizure invoice to the hearing. Finishing the map early leaves the hearing without either encounter.

### Battalions and gambits

Enable **Battalions and gambits**. At the war council, open a recruit’s company record and choose a battalion. A recruit can captain one company. Taking a company from another captain transfers command immediately. Each captain can give one order per battle. The forecast lists every affected fighter and square before you commit.

| Company | Order | Battlefield effect |
| --- | --- | --- |
| Bridge Wardens | Hold the line | Face a three-square rank immediately in front of the captain. Visible enemies lose up to 4 HP and keep at least 1 HP. Ordinary foes stay pinned through their next phase and can still fight from their square. Commanders take damage and remain mobile. |
| Post Runners | Mark the road | Other standing allies within two tiles who still have their move and action gain two movement for the current phase. The extra movement also counts toward a Rider’s Canto. |
| Field Kitchens | Pass the bowls | Standing allies within two tiles, including the captain, recover up to 8 HP. A downed recruit needs rescue or staff healing. |

**Debug → Choose an experiment setup → Three companies at the ford** starts with all three companies deployed. Turning the experiment off prevents further orders. An order already issued lasts its announced duration. A new deployment replenishes each company.

### Armored command press

Enable **Armored command press** before deploying in *Beneath the Furnace* or *Beneath the Flood Line*. The captain and three press sections occupy a two-by-two square. Each intact section gives the captain four additional points of defense and resistance. Breaking a section frees its tile. The feed wheel takes six extra damage from axes, the type bed from magic, and the return latch from lances. Each section has its own HP and cannot retaliate. Breaking all three leaves the captain unable to counter, though they still attack during their own phase. Defeating the captain directly stops the whole press.

The archive’s two approaches reach different parts of the carriage. Dismantle it while Brann is still standing to learn what the printers did with its type in the final chapter. Encounter setup and current damage survive a suspend or a change of experiment settings. To try it directly, choose **The furnace press** in Debug.

Campaign authors can select a commander in **Encounters** and set **Command press extends** to one of four diagonals. Leave the three adjoining squares passable and clear of deployments. A later story scene can respond to **Broke all three press sections**.

### Charter friendships

Each of the six Common Charter recruits can build a three-rank friendship with an earlier companion. Keep the two within two tiles while fighting, healing or issuing orders. Open **Support conversations** in either recruit’s company record to read a ready scene. Nearby support bonuses use the strongest rank. Friendships and paired epilogues progress independently.

Meret and Mara’s **The Ferry Round** opens at Lantern Quay, continues at Scribe’s Close, and concludes at the Drowned Archive. The first scene needs one bond point. The next two need three and five.

Sable and Tovin’s **A Gate Both Ways** follows the watch on a flood gate from Needle Weir to the House of Measures and Charter Steps. Once Tovin enlists through Death events & legacy supplies, deploy both recruits to earn the one, three and five points needed for the three scenes.

Jory and Maelin’s **A Lamp Under the Eaves** begins with a patient transport at Lantern Quay. The two continue at Scribe’s Close and the Drowned Archive, with one, three and five bond points. Maelin must have joined through **Death events & legacy supplies**. Healing Jory can earn one point per turn and up to three per chapter.

Petra and Arden’s **The Width of the Road** starts at Mill Gate once Arden joins. They investigate cracks left by the flour levy and follow the dispute over a passing place through Charter Steps to the final council. The three scenes require one, three and five bond points. Fight within two tiles of your partner or use an assist such as **Swap** to build the bond.

Galen and Hale’s **Where the Pears Will Grow** starts at Kiln Court, follows the old furnace drain through Mill Gate, and ends at the final council. The scenes require one, three and five bond points. Galen earns progress when he heals Hale in the field.

Sera and Dax’s **The Harbor Copy** follows a chart from the chalk marks on Glass Harbor’s docks to Starfall and the House of Measures. It needs one, three and five bond points. A support scene uses the painting for the chapter where the conversation opens. Afterward, the support list returns to the selected conversation.

Sable and Arden’s **Leave the Line Up** begins when they recognize a mended Lowwater ferry rope at Mill Gate. Their next scenes take them below the Drowned Archive’s intake and to the council stair. The three scenes need one, three and five points.

Tem and Rhea’s **Three Short Lights** begins at West Beacon with an old Crown order. They make a distress signal any boat can use and test it as far as the Drowned Archive and the Council War Table. The scenes open at one, three and five bond points in chapters 21, 25 and 26.

Linnet and Tem’s **Six on the Page** follows a missing passenger from the ward at Scribe’s Close to the Drowned Archive and the final council. Healing Tem can build the bond. The scenes need one, three and five points and open in chapters 22, 25 and 26.

| Recruits | First conversation | Final conversation |
| --- | --- | --- |
| Sable and Oren | The Other Sleeve | Half the Bell |
| Meret and Ivo | The Empty Place | The Late Sitting |
| Jory and Nell | Wrong Door | Post Paid |
| Tem and Sera | Blind Bend | Two Bearings |
| Linnet and Noor | Sixteen and a Half | Room on the Page |
| Arden and Rhea | The Brass Hook | Off Duty |
| Petra and Arden | The Gouge in the Stone | The Width of the Road |
| Galen and Hale | The Pear on the Stair | Where the Pears Will Grow |
| Sera and Dax | Chalk Where It Washes | The Harbor Copy |

In the campaign editor, **Bonds → Add friendship** creates three conversations. Either member may have other friendships and one paired bond. Each pair has one set of scenes. **Add bond** creates a relationship that can also have a shared epilogue.

### Battlefield lessons

Enable **Battlefield lessons** and stand next to someone with whom the recruit has read a C, B or A support. Under **Assist an ally**, the teacher can spend their action to pass on a technique. The student keeps their own action and can move away. Each teacher can give one lesson per map, and each student can use one technique at a time. The technique lasts until the next player phase. A staff user can learn a defensive technique.

| Teacher | Technique | When it helps |
| --- | --- | --- |
| Knight | Set your feet | Gain 4 defense while holding position. |
| Arcanist or Warden | Read the signs | Gain 4 resistance against magical attacks. |
| Ranger | Pick a seam | Gain 15 accuracy against foes on terrain with an avoid bonus. |
| Rider or Duelist | Slip the line | Gain 12 avoid on enemy phase. |
| Vanguard or Corsair | Find the opening | Gain 3 weapon damage on player phase. |

Try **At Oren’s shoulder** in Debug. Oren can teach Lyra how to take a charge at the ford. Reverse their roles and Lyra can show Oren how to lead a charge across the ford.

### Public readings

In Chapter 22, *Three Witnesses*, the army can defend the writing room for eight enemy phases, rout the Ward, or carry the draft charter out to the public. Finish an ally’s action beside the lectern on its marked square. The three readings can happen in any order. The western scales sit on the riders’ approach, the east steps are within reach of the cloister guard’s javelin, and the kitchen stile lies near the lower gate soldiers’ arrival. Each visit is recorded once. If all three crowds have heard the terms and a standing ally occupies the writing room at the end of an enemy phase, the defense succeeds. The next chapter shows what the millers did with the public copy.

With **Escort civilians** on, a public record secured before the final phase gives the company a choice if Nessa is still outside shelter. **Finish the defense** ends the battle with the record. **Hold for the escort** plays on, with the writing room still at risk. Resolve the escort to finish early. The eight-phase limit and rout can also end the defense. If Nessa reaches shelter during the hold, she has a plank laid across the southern race at Mill Gate. Look for the tally marks on its post. Try **Stay for the last ferry** in Debug.

Finish an action at the tail brake at Pale Weir to unlock **Lockkeepers’ landing** at Scribe’s Close. In **Positions**, choose the landing to put slots five and six between the ferry channels. They can cover Nessa by the annex or head across the second bridge toward the compositor’s spare type. The Ferry warrant runner still arrives on its usual schedule. Try **Two dry coats at the ferry** in Debug, with Sable and Bram assigned to the landing slots.

With **Battlefield conversations** on, have Ari and Bram talk beside the old tow ring at (7, 10) at Pale Weir. The keeper replies at Scribe’s Close. Choose **Binders’ lane** in **Positions** to put slots five and six at (25, 11) and (25, 12), beyond the east channel and near the compositor’s yard. Keep the other four near the writing room. Try **At the old tow ring** for the conversation or **The roof with the lead patch** to compare both forward approaches in Debug.

In the campaign editor, choose a defense chapter, add a tile scene, and select **Count toward a public reading victory**. Name the place, choose its landmark, write the exchange and mark a reachable square. Every lectern in that chapter counts toward the same victory. Later dialogue can depend on **Secured every public reading**.

### Reedwing riders

Enable **Reedwing riders**. At camp, open a Rider’s company record and change **Mount** to **Reedwing** before deployment. A reedwing crosses open water, forest and hill for one movement point per tile. Walls and occupied enemy squares still block it. Its wings carry it above ground cover, sanctuary healing and flood surges. Any bow triples its weapon might against a reedwing. Switching the experiment off during battle leaves deployed mounts in place until the next deployment.

At Needle Weir, watch the Granite courier. At the Lantern Quay, the road patrol can cross the water. The same mount choice is available to campaign authors under **Encounters → Rider → Mount**. In Debug, **Wings over the salt piers** starts Bram on a reedwing with a javelin, within riding distance of an archer on the middle pier. Open enemy ranges before choosing where to end the flight.

In close-up, wingbeats carry the mount into the approach. It folds all four legs in flight, dips for a thrust and lowers to the floor on defeat. Its shadow softens as it gains height. Flying movement on the field and in the arena omits hoofbeats, dust and ground prints.

### Family traditions

Enable **Family traditions** and open the heir’s company record at the war council. Rook and each of the six Common Charter recruits have a notebook from an older relative. A fallen elder can still pass one down. The heir chooses one permanent technique. Light step and a class technique are available even if the elder never prepared a skill. With **Assign combat skills** enabled, the heir can also choose a compatible technique the elder has prepared.

If the two use the same weapon, the heir receives one practice point for every two earned by the elder, up to eight and within the weapon rank cap. The elder keeps their training. Switching the experiment off suspends the inherited technique. Already credited practice stays on the weapon record and affects combat when **Weapon proficiency** is enabled.

In Debug, start **The gatekeeper’s notebook**, then open Rook’s company record. His foster father Oren has earned twelve lance practice. Choosing any technique passes six points to Rook. Campaign authors can set the elder and write the passage in the recruit editor.

### Class transfers

Enable **Class transfers**, open a recruit’s company record, and choose **Change class**. Compare the movement, weapon and stat changes before confirming. Each living recruit may transfer once before promotion. Individual growth, level and XP carry over. The new class determines terrain costs, weapon, promotion paths and combat animations. Switching off the experiment closes further transfers. Existing postings stand.

### Limited promotions

Enable **Limited promotions** to spend one training seal on each level-ten promotion. The war council receives one seal at the start of each campaign section and carries any unspent seals forward. The company record shows the stock and both training paths before you spend. A fallen recruit’s seal stays spent on the current campaign timeline. Promotions taken while the option was off keep their existing paths and cost no seals.

**Debug → Choose an experiment setup → Two seals at Kingsroad** gives Lyra, Oren, Sera and Ivo level ten and two shared seals. Compare promotions across classes, or save a seal for a later arrival. In the campaign editor’s **Story** tab, **Training seals on arrival** sets an allowance of zero to four for any chapter. **Section allowance** uses the normal section rule.

**Advanced training** shows each promotion’s class techniques and whether the current rules grant them or let you prepare them in the company record. Choose a path to read what its technique does before confirming the promotion.

A Knight transferring to Rider keeps their lance, rank and practice. A Ranger transferring to Rider starts with an iron lance at rank E and keeps the bow among their possessions. Forging and durability stay with the original weapon. Incompatible prepared skills clear their slots. An incompatible inherited technique stays recorded in the notebook and becomes dormant. The field sprite takes the new class’s silhouette, weapon and animation, with the recruit’s cloth, hair and skin colors. A closed helmet takes the hair color on its plume. The recruit keeps their portrait and revised combat identity.

Try **Debug → A second set of colors** to change a member of the starting company and deploy them at Cinderford.

### Promotion weapons

Enable **Promotion weapons** to give Standard Bearers lances and Pathfinders swords alongside their original weapons. Promotion preserves the equipped item. Recruits who already hold an eligible promotion can learn the second family from their company record. The company keeps completed training if the rule is switched off.

Each family has its own weapon rank when **Weapon proficiency** is active. The second family starts at E. In battle, choose **Change field weapon** or open the **Field pack** with the convoy enabled. A change preserves the recruit’s action and determines their attack, counter and range. Basic weapons are always available in both trained families. A convoy requires recruits to carry any advanced item they want to use. Phase Recall restores the previous equipment and practice.

With **Revised models** selected, the recruit keeps their promoted outfit in either kit. Pathfinders use fitted cuts or thrusts and keep a quiver at the hip. Standard Bearers gain a fitted lance thrust and a separate throwing action for the javelin.

Try **Debug → Choose an experiment setup → Steel for the landing** to compare Lyra’s Standard Bearer and Sera’s Pathfinder paths at Cinderford. The campaign editor offers the same rule in **Rules**.

### Variable stat growths

Enable **Variable stat growths** before starting a chronicle or from Options. A recruit's company record lists the odds tied to their current class. Every stat rolls independently. HP above 100% guarantees one point and gives a chance at a second. The same recruit and level use the same rolls after loading, retrying or recalling a phase.

In **Debug → Experiment setups → Practice at Cinderford**, Ivo can heal Lyra immediately to earn a level. Restart with the same seed to repeat the result, or turn the rule off to compare fixed gains. In the campaign editor, use **Company → Set individual growth rates** to author all five rates for a recruit. Custom rates follow that recruit through class transfer.

### Camp experience

Enable **Camp experience** to bank 75 XP after a chapter victory, up to a company total of 300 XP. Open a living recruit’s company record at the war council to spend enough for their next level. A smaller balance buys partial progress. A section restart restores the pool and roster to the rally checkpoint.

Try **Debug → Choose an experiment setup → Lessons at Kingsroad** with 150 XP and two recruits close to a level. In the editor, set a custom award of 0–300 XP in the chapter’s **Story** workspace.

Enable **Camp drills** alongside **Camp experience** to spend 75 company XP for a permanent, chosen gain at the war council. The drill grants 2 maximum HP or 1 Power, Defense, Resistance, or Speed, up to the recruit’s stat cap. In **One afternoon at Kingsroad**, compare a known gain for Sera with spending 30 XP on her next level. The rest of the pool stays available to the company.

### The north saddle

If Kes reaches the bindery in the Drowned Archive, his letters lead to a sheltered route onto the abbey road in Chapter 26. In **Positions**, turn on **North saddle** and choose who goes in slots five and six. The other slots stay on the south road. Apply the formation to commit the choice. The north pair can reach the abbey earlier, with the rest of the company still working its way across the valley. Try **The road Kes brought back** in Debug to plan and deploy the split.

Deliver the manifest at Lantern Quay to unlock **Pilots’ landing** in Chapter 26. Slots five and six can start on the north bank of the mill stream near the east stair. The main company stays on the south road. If Kes reached the bindery too, **Positions** lets you choose between Main road, North saddle, and Pilots’ landing. Turn on **All enemy reach** to compare the routes before committing. The pilots’ ferry still waits for the main company with **Field ferries** enabled. Try **Two ways into the council** in Debug. In the campaign editor, add an **Offer a forward approach** option for each opening consequence you want players to choose between.

Cross on the pilots’ ferry during **The Roads We Keep** to bring its passenger list into the closing scene. The first crossing records the event. The pilot keeps the list herself if Jory has fallen.

### The wagon warrant

Chapter 26 gives the millers one train of wagons and two places to send it. Spend a recruit’s action at the Warm Granary before enemy phase four to deliver winter grain to the quarry. The Ash road riders take the sacks home and the signed receipt comes back at the charter meeting. Or reach the mill before enemy phase seven to turn the wagons across the bridge and cut off the Southern levy company. The other reserve still arrives. Keeping the wagons out of the fight leaves both reserves in play.

The sealed pages mark the orders. At Mill Gate, the deck at (21, 19) must be empty before the crew can turn the carts. The blockade closes that tile to ground units on both sides. Flying units can still pass. In **Both sides of the warrant**, the north bank costs 3 movement points from the order while the bridge is open and 11 after the blockade, counting the alternate crossing earned with the copper proof. Send someone across before using the warrant if you need them on the north bank. Phase recall restores the bridge and the warrant.

Miniature carts mark the chosen delivery. The other seal comes off the table. Inspect either site to see where the wagons went or whether the interception closed. Close-up battles show the covered grain wagon or the unhitched carts at Mill Gate. Campaign authors can link interception sites with a **Shared order** and set a deck to close when its order is delivered.
