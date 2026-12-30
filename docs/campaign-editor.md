# Campaign editor

Poem campaigns are ordered sets of battles, recruit arrivals, section checkpoints, and story scenes. Choose a blank campaign with **New draft**, or choose **Open drafts → Copy The Roads Between** to edit all 26 chapters. **Copy Poem with the Valley battle** opens the earlier 13-chapter draft, with the war table between Crown Approach and the Sun Engine. In that battle, stop at Reed Crossing, Hallow Abbey, or Windscar Pass and finish an action to hear from the valley. The same versioned document can be exported as JSON and opened in either build.

From the title, choose **Begin the chronicle** to play the preselected 26-chapter **The Roads Between**. It uses the rules you choose and keeps its own local save. **Continue The Roads Between** also opens saves from the 13-chapter release. Completed runs resume at Chapter 14, and battles in progress retain their current positions. **Transfer a local save** at the title also accepts older save codes from that release.

Copy Hold the Valley Roads opens a tested Hard campaign at Chapter 12 with a fixed playtest seed. Hold Reed Crossing, Hallow Abbey, and the capital at the same time. The draft includes Merrin’s relief company and Aster’s recruitment after two losses. Change individual switches in Rules to run the experiment with a different setup, or use Play from start to begin at Cinderford.

Under **Rules**, use **Find a campaign rule** to search names, effects, and controls. Searching for `raid phases advanced` shows the retry pressure switch and its settings. Clear the field to return to the full list, playtest setup, and legacy supplies.

With **Permadeath** enabled, choose a later chapter and open **Rules → Play after losses…**. Select the allies who fell at the end of the preceding chapter. The council uses that company’s survivor dialogue and any memorials, replacement recruits, or legacy credits your rules grant. To try Aster’s arrival, copy **Hold the Valley Roads** and select Oren and Sera. **Resume test** opens the save for the same chapter, losses, seed, and starting retry pressure. The original draft and ordinary playtest save are preserved.

**Copy Signals in the Valley** opens the version with a defense, three reserve enemies, and the abbey signal scene. Set the **Permadeath** toggle beside the button before copying. Both playtests start in the editor at Chapter 12 with the same seed, Harder enemy forces, retry pressure, and Death’s Door.

Use **Find chapter…** to jump by chapter number, title, or location. For example, enter `Drowned Archive` to open **Beneath the Flood Line**. Press Enter to open the highlighted chapter in your current editor tab.

Under **Story**, write the ordinary Tactical notes and the separate **Hard formation notes**. The latter appears at the war council when Hard is enabled. In Cinderford, the Hard placement and a tile event that stops the Ferry levy both appear in the draft. In Reed Crossing, inspect the Hard Tollhouse relief under Enemy arrivals. The toll lamp is its field trigger and enemy phase five is its scheduled deadline.

Use **Move to…** above the Battle workspace to move the selected chapter to a specific number. The preview shows where it will land in the current order. Chapter-linked recruits, scenes, and standards follow their chapter. Check campaign flags links that reorder a war table ahead of a required route location.

In **Story → Linked chapters**, **Events used here** lists the battlefield events this chapter responds to. **Consequences elsewhere** shows which other chapters use events from the selected battle. Each entry shows its condition, when it takes effect, and any dialogue or field changes. **Edit consequence** jumps to the exact opening or closing rule. **Show source** opens the underlying tile event, delivery, conversation, or recruitment encounter. For example, open chapter 25 in **Copy The Roads Between** to follow the Archive’s Counterproof Box to the crossing it opens at the Council.

Use **Story → Find consequence…** to search the selected chapter by its source event, effect, or dialogue, including lines used when a speaker is absent. Try `supply raid` in **The Roads We Keep**. The result shows the Drowned Archive’s infirmary ledger, and **Edit consequence** jumps to the Abbey medicine rule.

Turn on **Search all chapters** in the same dialog to find rules elsewhere in the draft. Search `ash yard pay` to see both the Gardeners’ walk at Crown Approach and the hearing after the Sun Engine. Each result names the destination and the original event. **Edit consequence** switches to the destination chapter and focuses that rule.

Choose **Preview crossing** on a linked bridge to see that square’s close-up arena. The preview opens with the state that satisfies the rule. Switch **Event completed** to compare the other outcome. For the Pale lock crossing, open **The Roads We Keep** and find the weights cupboard in **Events used here**. Return with Escape to keep your chapter, scroll position and draft.

Choose **Play this state** to open the battle’s war council with that event completed or missed. Both outcomes use the same Rules and Playtest setup as **Play chapter**, with separate autosaves for each crossing state. Use **Return to editor** in camp or in the battle menu to resume the chapter and Story tab you were editing.

On a **Storybook folio**, a crossing opened by an earlier chapter appears as a gilt ink road. Set **Crossing name** to write its name on the map and in its close-up arena. In **The Binder’s Folio**, painting the index crossing on the first page writes **Road of Names** across the narrow river in **The Last Margin**.

For other linked events, select **Test outcome** and choose **Play with event completed** or **Play with event missed**. Each choice starts the destination chapter and keeps its own autosave. In **The Roads We Keep**, enable **Field ferries** and test the **Delivered pilots’ manifest** outcome from **The Lantern Quay**. Delivering it brings the boat to AD-22 and makes **Pilots’ landing** available in Positions.

When a chapter links to several earlier events, choose **Play with earlier events…** under **Events used here**. Check the events that happened in this rehearsal. With **Permadeath** enabled, use **Fallen allies** to record losses from the previous chapter in the same test. Each combination uses the current seed and retry pressure and has its own save. To continue it, choose the same events and losses and select **Resume test**.

At the Sun Engine, combine the two conversations from The Last Oath with **Night Larder** to open both stair approaches and the service bridge. Mark Elian and Rhea as fallen to see Lyra give their instructions while the routes they opened remain available.

Under **Story → Battlefield consequences**, give an opening bridge a **Crossing name** to show it on each tile of the open span. A named crossing on a war table also appears once in the battlefield’s landmark **Index**, which jumps to the middle of the span.

In **Story → Tile events**, use **Site name** for the terrain card and **Action button** for the command a standing ally can use. For example, name a desk “Toll register” and give it the command “Read toll register”. The command spends the same action as waiting on that tile. Leave the field blank to use the ordinary command. For a reserve interception with late dialogue, use **Action after arrival** to name the visit once the reserve has already entered the battle. Dedicated controls such as floodgates and sieges have their own buttons.

Use Recruit on visit in Story’s Tile events to offer a reserve or a recruit scheduled for a later chapter. A standing ally recruits them by finishing an action on the tile. They join the company for the next deployment. The site can also play dialogue and replenish field tonics. In battle, choose Next site or press J to cycle through available tile events in sight.

Company shows the recruit’s portrait and tactical sprite as you change appearance or class. Use Starting equipment to assign any weapon compatible with their class. The recruit arrives with it equipped. Chapter and legacy unlocks govern later choices from the shared arsenal. Preview 3D model opens the selected recruit with their equipped weapon. Choose a combat action to see the animation, then use Return to editor to resume editing the same recruit.

**Import portrait** takes a PNG or JPEG up to 6 MB and 8 megapixels. The editor center-crops it to 2:3, preserves PNG transparency, and uses it in dialogue, forecasts and the company record. Choose **Map sprite… → Save PNG template** to export the recruit’s poses. Edit the transparent 512 × 256 PNG and return to **Import PNG**. Its four rows face south, west, east and north. Each row has two idle frames, two steps, windup, action, hurt and down. The anchor is (32, 58) within each 64 × 64 cell. The editor can reduce the sprite palette to fit the 96 KB size limit. Both images travel in the campaign JSON. The catalogue controls restore the corresponding artwork.

## Authoring

The chapter list shows play order and section starts. Authors can insert, duplicate, move, and remove chapters. A stable chapter key links its recruit arrivals, story scenes, and route pin, so reordering a battle moves its associated material with it. The first chapter always starts a section.

Each section can have its own relief, withdrawal, and memorial scenes. They follow the chapter when you reorder the campaign. Section restart rules trigger relief and withdrawal. Death events trigger memorials and add the names of the fallen. Read scenes can be replayed from the company’s records.

At a section break, use Relief company in Story to assign specific recruits, including reserves without a scheduled chapter. With permadeath and section restarts enabled, those recruits join at the rally point and carry forward after withdrawal. Use scheduled relief to draw from that chapter and the next.

In Rules, choose which items appear under Legacy supplies, how many permanent losses make each item available, and how many credits it costs. Legacy purchase required keeps an item out of the regular arsenal until the company secures it.

Open **Rules → Equipment balance** and find an item by name or family. Edit weapon might, hit, critical bonus and weight, or adjust a staff’s healing and weight. Advanced gear also has controls for durability, required proficiency and the chapter when stock opens. The stock date follows its chapter when you reorder the campaign. Changes apply to both armies, including items already equipped at deployment. Use **Restore catalogue values** to clear an item’s edits. The settings travel in the draft JSON and apply when you start a playtest from the edited draft.

Legacy arrivals can give a recruit an early or reserve-only entry after a loss. Set the number of recorded losses, choose which fallen class can trigger the arrival, and write the scene. Use Higher priority and Lower priority to choose which recruit arrives when multiple entries qualify for the same loss.

The map workspace combines a terrain brush with controls for deployment tiles, enemy placements, hard-mode reinforcements, and the objective. Authors can resize a board and choose its battlefield environment and score. Use Preview arena beside Environment to see and hear the close-up surroundings for the highlighted tile. The Encounters workspace assigns the commander, chapter-wide enemy levels, individual level overrides, classes, strategies, and compatible equipment. Set an enemy’s arrival turn and phase to bring them in as reinforcements. Arrivals use the nearest open passable tile if the marked tile is occupied. The editor identifies blocked tiles, overlapping placements, and missing objective markers before playtest. The runtime uses its regular tactical rules and two-stage combat presentation.

In **Encounters**, select a commander, soldier, or Hard-only reserve and choose **Preview 3D model**. The viewer places the enemy in the close-up terrain from their starting tile, with nearby landmarks and battlefield ambience. It uses the draft’s equipment, appearance, portrait, and map sprite. Select an action to see how the enemy wields the weapon. **Return to editor** restores the same encounter.

With **Reedwing riders** enabled in **Rules**, a Rider marked **Reedwing patrol** previews the flying mount and its animated winged map sprite.

In **Battle**, choose **Find on map** to locate a deployment tile, enemy, tile event, standard, defense position, or exit on the current chapter’s board. You can also enter a tile’s coordinates, such as `24, 12`. Choose **Show on map** to move the grid cursor there and keep the current zoom.

Choose a class under **Battle → Deployment Routes** to see how far one move reaches from the starting formation. Blue tiles are reachable in one move from at least one deployment slot. Inspect any tile for the lowest movement cost from deployment, or to see that it has no route. This terrain preview includes the draft’s class terrain costs, indoor dismount, and weather on turn one. Try **Reedwing** to outline a flying route across water. Unit positions and fog do not limit the preview.

On a chapter with an opening consequence that offers an approach, use **Starting Approach** to compare it with the main road. Gold numbers show which slots move. The preview assumes the selected approach’s story condition is met. Try **Binders’ lane** in **Three Witnesses** to check how much ground slots five and six can cover across the eastern channel. The selection stays in the editor preview.

For a defeat-commander objective, select a named enemy in **Encounters** and turn on **Co-commander** to require their defeat as well. Co-commanders start on the board in every difficulty. The first commander still controls chapter-specific dialogue and mechanisms such as the command press. The field map marks each commander in sight, and **G** cycles between them.

Select the first commander and enable **Commander can withdraw** to plan a retreat. Choose **Choose exit on map**, select a passable edge tile connected to the commander, and confirm with **Place exit**. Within the map, the arrow keys move the cursor and **Enter** selects its tile. Set the first enemy phase and choose whether escape ends the attempt.

Select an enemy beside an eligible Knight in **Encounters**, then choose the Knight under **Shield escort**. Both must start on the board. Enable **Enemy guard formations** under Rules to deploy the Knight on the leader’s tile with a full guard. Choose **None** to remove the assignment.

Select an armed non-commander in **Encounters**, choose **Sentry**, and use **Add patrol route**. Enter two to six distinct waypoints on connected land. **Edit on map** shows numbered waypoints. Click an unmarked land tile to append a stop, or select a numbered waypoint and click where it should move. Right-click or Backspace removes a stop. Use **Apply waypoints** to save the changes to your draft. The sentry circles through the points in order when free to move. In **Positions** or in battle, select a visible sentry to mark its patrol stops in gold. A filled diamond marks the next stop on its circuit. Fog hides stops outside the company’s current sight.

In Battle, open **Lighting** and enable **Override environment lighting** to choose the sun, upper sky, horizon, key strength, fill strength, and arena haze. **Preview arena** shows the authored palette at the selected tile. Draft export includes these settings. A world map battle uses its own palette on the war table and inherits a region’s palette when a duel takes place in that region’s arena.

On a regular battle map, use **From West**, **From North**, **From East**, or **From South** in the arena preview to compare attacks approaching the selected tile. The preview keeps the selected tile and weather as you change direction.

For a map with **Schedule rain** enabled, switch on **Scheduled rain** in **Preview arena** to see the same tile during the first rainy turn. Switch it off to return to the clear view. The preview keeps the saved schedule and campaign rules in place.

In Battle, choose **Schedule rain** to set the first wet turn and the number of turns it lasts. Enable **Forecast rain** in the campaign rules. During the storm, plain tiles cost two movement for grounded fighters. Paved paths remain open at their usual cost. On fog maps, **Rain shortens scouting range** takes one tile off each unit’s sight for the duration. Permanent signals and staff light keep their normal reach.

In Battle, enable **Support fog of war** for a chapter that should use the campaign’s **Fog and scouting** rule. **Base sight** sets the chapter’s ordinary scouting radius from two to six tiles. The default is three, and Rangers always see two farther. **Starting sight** shows coverage from the opening deployment with fog active. Moving a deployment or changing **Base sight** immediately updates the preview.

Use **Riders fight on foot** to mark an enclosed battlefield. With **Indoor dismount** enabled in Rules, both sides leave their horses outside and cannot remount on that map. This also applies to scheduled Rider reserves.

Enable **Walls block scouting** in Rules to make blocked terrain cut off the company’s ground sight. **Starting sight** shows the shadows. Gates and breakable walls let ground scouts see farther once opened. **Signal coverage** shows the full area a signal reveals above the walls.

In **Story → Tile events**, set a signal to light when a standing ally finishes an action on that tile. **Signal radius** sets how far it reveals for the rest of the battle, from two to nine tiles. Ordinary signals reach five tiles. Use `{visitor}` in the signal scene’s text to name the ally who lights it. Select a lamp under **Battle → Signal coverage** to highlight and count the tiles it will reveal.

On a signal site, enable **Add a turnable reflector**. Give each beam a name and a passable target tile. Both beams use the same signal radius. The first action lights the first beam. A later action on the control turns the light to the other beam. **Signal coverage** lists both targets so you can check each one as you build.

On a survival battlefield, enable **Count toward a signal relay victory** on each signal you want in the relay. With **Fog and scouting** enabled, lighting every relay signal wins the chapter. Each signal needs a reachable square of its own. Choose **Completed the signal relay** in Story to attach closing dialogue or an opening scene or crossing in a later chapter. West Beacon and Scribe’s Close in **Copy The Roads Between** show a complete example.

To start a battle with a signal lit, choose **Signal lit at deployment** under an opening **Battlefield consequence**. Link a scouting lamp or relay signal to an earlier event being completed or missed. Give the signal its own tile scene. The war council lists signals that will start lit. West Beacon uses Marta’s arrival at shelter to light the charcoal relay. The Last Margin uses the engraver’s shortcut to light the Fold lamp.

Enable **Enemy pursuers can darken this lamp** on a scouting lamp or reflector with its own tile scene. With **Contested signal lamps** enabled in the battle rules, pursuers can spend an action on the unguarded tile to put the light out. An ally can reopen it by finishing an action there. Relay lamps already use that rule.

With **Fog and scouting** on in the draft rules, **Preview arena** shows nearby signal fixtures with their shutters closed. In the **Tile events** list, signals and storybook ink crossings are labeled with their type and coordinates.

A defense with public readings and a civilian escort offers **Hold for the escort** if the readings secure an early victory while the escort still needs help. Enable **Escort civilians** in Rules to use it. In Story, **Sheltered after securing the record** can link a later opening scene or bridge to the escort reaching shelter during that extra defense. Scribe’s Close and Mill Gate provide the linked example.

Choose **Storybook folio** under **Map scenery** to paint on the leaves of an open book. An inkwell uses the same tile event fields as a floodgate. Put the control on walkable ground adjacent to water, then set the direction and crossing length. With field engineering enabled, an ally can spend their action on **Draw an ink road**. Either army can cross. Give two routes the same control tile and ink supply with different directions to offer a choice. Copy **The Unwritten Road** from **Open drafts** for a one-stroke well with an exposed approach east and a sheltered path north.

Choose **Bend left** or **Bend right** under **Road shape** to add one sideways tile midway through the stroke. Left and right follow the direction of painting. All four tiles of the middle well’s bent crossing in **The Binder’s Folio** start as water, and the shifted landing must be walkable. The Battle grid shows the new span as you edit.

Choose **Ink Road Preview** on the **Battle** tab to trace one stroke from its well to the marked landing. With **Fog and scouting** enabled, gold shows the tiles the crossing will light. The summary shows the span, how long the ink and bank light last, and any terrain problem. In **Copy The Last Margin**, compare the two wells at (24, 10) and (24, 17) to see how much more of the bank the southern road lights.

On a folio map, a plain tile scene with dialogue gets a small paper marker once the company scouts its square. The endpaper crossing in **The Last Margin** lights a marked inscription on its landing. Its closing consequence is authored under **Story**.

To create a paper door, add a tile event on walkable ground next to a wall. Enable **Open a paper passage or footbridge**, then target the wall. Leave the square straight across from the event walkable. With field engineering enabled, a grounded ally at the event can choose **Draw a door**. Inspect the well in battle to see the passage and landing. If **Walls block scouting** is on, hover over or focus the command to highlight the extra tiles it will uncover. The wall folds flat and both armies can pass. A door can sit beyond an ink road or another door if the company can reach the well in that order. The second chapter of **Copy The Binder’s Folio** shows a door beyond the second river.

Enable **Draw from either side** to place a second well opposite the first. Leave that tile free of other events. Either brush opens the same wall and plays its scene once. The paired wells in **The Unbound Cover** let the company switch between the north and south approaches after crossing the copper road.

In **Encounters**, use **Arrive when opened** on a reserve to link it to a bridge, gate or ink well in the same chapter. The reserve assembles in the next enemy phase after the control is used. It first acts the following turn. Its approach is marked when the landing is scouted. A dormant reserve does not prevent victory on a rout map. The Rubric guard in **The Unwritten Road** shows the north-road setup.

Enable **Also arrive on the scheduled enemy phase** and set **Arrival turn** if the reserve should march on its own when the crossing stays shut. Opening the crossing early brings it forward and gives the company one enemy phase before it can act. A reserve that marches on its own follows the campaign’s usual assembly rule. The Unlocked Mill uses this for the East tally detail.

On a war table, make two **Tile events** stop different reserves and give both the same **Shared order**. Either visit spends the order. Enable **Close a bridge when this order is delivered** on an event and place the deck marker on an adjacent bridge tile. Keep an alternate route to each objective. The cart crew waits until the marked deck is empty. The Council War Table shows how to put the choice beside an existing crossing.

Use **Allied reserves** in **Encounters** to set a recruit, player phase, and landing square. Open **Choose landing on map**, click a passable tile or select it with the arrow keys and **Enter**, then choose **Place landing**. Choose **Wait for tile scene** if an action on the map should give the signal. Adding an order enables the **Allied reserves** rule in the draft. A recruit must have joined by this chapter and sit out the opening formation. An occupied landing delays the arrival until the next clear player phase.

For an independent defender, assign a local company to a secondary standard in an opening battlefield consequence under **Story**. Choose its **Watch class** and enable **Local watch patrols** under **Rules**. The company fields a green unit when the consequence’s condition is met. It acts before the enemy phase and shares its sight with the player.

On a land battlefield, choose **Far winch crew** under **Story → Tile events** on a floodgate. Assign a uniquely named pursuer or sentry from the opening or reserve roster. With **Enemy drawbridge crews** and **Gates and drawbridges** on, the crew can lower the new deck from the other bank. A linked deck only lifts when it is empty. The field draws a second winch on the far bank.

Select a crossing in **Battle → Drawbridge Preview**. The gold route ends at the far winch, crossed tiles show the deck that will lift, and a ring marks the assigned enemy’s placement. A ground route warning checks the authored terrain before the deck moves. Units on the map can still block a route during play. **Pale Weir → Tile 8, 12** shows both decks and the Lower lock surveyor.

To hide supplies, put a written clue on a dialogue tile, then choose **Bury a supply cache** on a separate tile event. Choose the clue under **Search after reading**, set the radius from that clue, and enter the ingot reward. The cache must be reachable on foot and fall inside the search radius. It stays hidden in play and requires **Locks, keys and theft**. **Beneath the Furnace** at Reddeep includes a cache at (10, 18).

An ink well can sit on an island reached by another ink road. The editor follows available crossings from the deployment area and flags wells that are still cut off. You can put the tile events in any order. With **Gates and drawbridges** enabled, **Check campaign** also includes ink roads when checking access to seize and defense objectives.

To make a forked inkwell, give two ink-road events the same tile and **Shared ink supply**, then assign a different direction to each. Connect their far banks by land so either route can serve the same approach. The player chooses one stroke from the well. **Copy The Binder’s Folio** includes a permanent crossing into cover and a temporary crossing that lights the Outer margin.

On either branch of the fork, enable **Let this well redirect its ink**. A ready unit can close the current road and paint another with one action. The existing span must be clear and scouted. Keep every route for that supply on the same tile, with no return brushes. The opening well in **The Unwritten Road** uses this option.

Ink roads can also lead to evacuation exits on the edge of the field. **Copy The Last Margin** in **Open drafts** gives you a 34 × 24 example with two rivers, four wells and two exits. With field engineering enabled, the editor follows the connected roads when checking each exit. Open Story to edit the ending attached to the last ally’s exit.

**Copy The Binder’s Folio** gives you all three manuscript battles in a single editable chronicle. In the second chapter’s **Story** tab, the opening scene tied to the first chapter’s index well has a bridge reward. When the earlier event occurred, the bridge is passable from deployment and appears as a gilded ink road on a folio map. In **The Unbound Cover**, the north and south wells have the same **Shared ink supply** and use **Ink pigment → Copper**. The pigment colors the inkwell, brush and finished road. You can give any storybook crossing a pigment under **Story → Tile events**.

Use **Summoning caster** on a reserve to bind its arrival to an Arcanist or Warden with a unique name who deploys at the start in every difficulty. The reserve uses its assigned enemy phase and its placement marks the landing tile. Turn on **Enemy summons** under **Rules**. Defeating the caster cancels their remaining summons. The Copyist in **The Binder’s Folio** is a working example.

Enable **Engine anchors** under **Rules**. In **Story → Tile events**, place an engine anchor on passable ground and give it a network ID. In **Encounters**, give an Arcanist commander the same ID. Each intact anchor on that network adds three attack, including anchors from earlier chapters. An ally can spend their action at a collar to release it. The furnace feed at Reddeep and the two collars in the Sun Engine share `sun_engine`.

Enable **Field ferries** under **Rules**. In **Story → Tile events**, place a ferry on a passable berth and set the other berth two to twelve tiles away in a straight line over open water. The ferry begins at the tile event. Its dialogue plays on the first crossing. That crossing can be used as a battlefield consequence in a later chapter. The Lantern Quay has a working route.

Enable **Carry nearby civilians** on the ferry to let an ally take one active escort passenger along. The civilian must stand on or next to the moored berth, and the far berth must be clear. Give the civilian a reachable shelter as usual. In **Story**, **Ferried to safety** is available when the chapter has both a passenger ferry and a civilian. It triggers when the passenger reaches shelter after crossing.

A ferry can also appear on an atlas battlefield. In an opening story consequence, choose a ferry under **Ferry ready at deployment** to tie its availability to a previous battlefield outcome. The Council War Table’s ferry checks whether the Lantern Quay manifest was delivered.

The bindery punt in the Drowned Archive uses an earlier tile event under **Ferry ready at deployment**. Opening the petitioners’ gate at Charter Steps moors it at (7, 15). The service bridge uses a separate tile event, so breaking the deck keeps the punt available.

Enable **Offer a forward approach** on an opening battlefield consequence to give the player an alternate formation. Name the approach and set one or two clear tiles. When the condition applies, the player can choose the named approach in **Positions**. It moves the last numbered slots while keeping the same deployment limit. Neri reaching shelter at Needle Weir unlocks **Carters’ yard** at the Bent Mile. Anwen reaching shelter at Charter Steps unlocks **Readers’ stair** in the Drowned Archive, and Kes reaching the bindery there unlocks **North saddle** at the Council War Table.

Under **Story → Battlefield conversations**, choose the two allies and write their lines. Enable **Meet at a tile** to name a meeting place and mark a passable square. One ally stands on the marked square and the other stands beside them. Either can spend an action to start the conversation. The editor marks the square with three dots. Enable **Battlefield conversations** under **Rules** to use the scene in play. Press **H** to locate scouted meeting places and available speakers. At Crown Approach, Rhea and Elian’s conversation at the Stable arch unlocks **Ash stair** for the last two deployment slots at the Sun Engine.

Set **Far-bank light radius** on a storybook ink road to reveal the landing and its surroundings after the crossing is painted. Set it to zero to light only the crossing and landing. **Turns of far-bank light** gives the wider light a deadline independent of the crossing. Enter zero to keep the wider light as long as the road is open. Enable fog support on the battlefield and **Fog and scouting** in Rules. The north well in **The Unbound Cover** lights its bank for one turn, while the south well keeps its light.

Enable **Scout landing before painting** to keep the road unavailable while fog hides its destination. Either bank can supply the sight needed for a two-sided well. The condition uses shared sight from allies and light sources, and applies while **Fog and scouting** is on. The binding well on the first Folio map uses it.

Enable **Fold paper cover along the road** on an inkwell to give grounded units on the painted span Cover 2 and Avoid +10. Both armies gain the protection and use the span at the usual movement cost.

For a separate well, use **Reveal well after reading** to choose a dialogue-only tile event in the same battle. Finish an allied action on that clue to unlock the well. It appears on the map and chart once the company has sight of its tile. Put the clue where the company can reach it before painting. The link survives draft transfer, and phase recall restores the clue to its earlier state.

Set **Turns before ink fades** to make a painted crossing temporary. Zero keeps the ink in place. The span and its light disappear at the start of the specified player turn if the road is clear. Units, downed allies, civilians, and an undelivered dispatch can hold the span open until the next turn. Any ally can redraw it at the well. The north nib in chapter two of **The Binder’s Folio** gives the company two turns of light.

Enable **Paint from either bank** on a storybook ink road to put a matching well on its landing. Leave that tile free of other tile events. Both wells open the same span and share its ink supply and expiry. The crossing’s light radius applies around both banks. The editor marks the return well with a **W**.

In **Encounters**, enable **Commander can withdraw** for the primary enemy. Set a reachable edge square and the first enemy phase when they can leave. The commander tries to clear an opposing unit from the exit before using it. Enable **Defeat if the commander escapes** for a required interception. Use **Commander withdrew through the marked exit** in a story outcome to branch dialogue or change a later reserve’s orders.

Give two or more wells the same **Shared ink supply** name to make their routes alternatives. Connect the near banks to each other by land and do the same for the far banks. The first road commits the ink to its well for the battle, even after the road fades or is blotted out. Chapter one of **The Binder’s Folio** uses blue roads to show the choice between a short-lived scouting route and a lasting crossing.

To add an ink tide, select **Schedule a field hazard → Ink tide** on a storybook battlefield, then paint the affected land tiles with **Floodplain**. Set the first enemy phase, interval, and HP loss. With **Flood surges** enabled, the battle marks scouted hazard tiles and applies nonlethal damage after the scheduled phases. Set **Stop hazard after** to a reachable tile scene if an ally can divert it. The Last Margin uses the blotting fold to protect the northern landings.

Under **Story → Tile events**, add a tile scene on a reachable storybook tile and enable **Place an ink seal**. With **Ink seals** enabled, a seal binds the first grounded fighter left on it after an enemy phase. The fighter can still act and counter from that square. Movement returns at the end of their next friendly phase or when Restore clears the ink. The seal is spent for the current attempt and can be referenced in linked story outcomes.

In Battle, **Ink well access** outlines opening wells in teal and wells reached after a crossing in gold. Red outlines mark a well with no approach or an invalid crossing. The count updates as you edit terrain and tile events.

Choose **Tile events** in the Battle map’s tool list and select a square to open its event in Story. Selecting an empty square creates a tile event there. The keyboard cursor and Enter open the same editor. In Story, **Show on map** returns to the selected event’s square, including events that follow a route pin.

The **Tile events** shortcuts at the top of Battle and Story open the chapter’s existing event list. The Battle shortcut selects the event under the grid cursor when there is one. To create an event from this view, choose **Add tile scene**.

Enter an optional **Site name** to identify a landmark in the event list and on the tactical terrain card. The name appears when the tile is in sight. A concealed well still needs its clue, and a landmark keeps its name after its event is used.

Choose **House of Measures** under **Map scenery** for a paved court with a weighing office and a counterseal desk. A blocked square near a secondary standard can hold the balance. A blocked square near the primary standard can hold the counterseal desk. Preview arena favors the office closest to the selected tile.

Choose **Scribe’s Close** under **Map scenery** for the public scriptorium and its courtyard painting. On defense maps, the writing table marks the defended position. In **Story → Tile events**, set the reading landmark to scales, ferry, or kitchen. The furniture comes into view in a nearby close-up, and the table holds a sealed copy after the scene is read.

Choose **Village** and **The Unlocked Mill** under **Map scenery** for a watermill and a narrow stone-lined race. Draw at least three consecutive water tiles north to south for the wheel. A blocked cell near the objective can hold a storage shed. The first tile event that turns back an enemy reserve gets the shift bell, and visiting it in time hangs a strip of blue cloth from its post.

Choose **Castle** and **Charter Steps** for a paved council square. The portico sits behind the primary standard, and secondary standards fly green banners. Add a gate site that opens a blocked land tile to place the oak doors. The open doors fold away from the control.

Choose **Print Room** for an archive floor over stone. Each tile scene that stops a reserve gets a muster desk. Reading the roll adds sealed copies to its table. A civilian escort places a bindery stove at the authored shelter.

On a **Storybook** map, an escort can cross a painted road when **Field engineering** is enabled. Connect the civilian and shelter by land or through ink wells the company can reach. The fold at the shelter is revealed by scouting or by nearby gilded ink.

In a civilian tile event, enable **Approach an occupied shelter** if the civilian should walk toward the destination while an enemy holds it. They wait outside the occupied square until the enemy leaves or falls. The visible shelter marker turns orange and the terrain card names its guard. The option travels with the draft and applies to either destination. Greywood uses it for Eda’s charcoal shelter.

In a civilian tile event, enable **Allow a second refuge** and choose its name and map square. A nearby ally can spend an action to redirect the civilian. Both destinations must be reachable. The Story tab can use **Sheltered at alternate refuge** for the new outcome. The original **Sheltered** condition applies to the primary shelter.

Use **Dialogue at the second refuge** for the scene that plays when the civilian reaches that square. The tile event’s original dialogue plays on arrival at the primary shelter.

Enable **Allow rescue after detention** to set a holding pen for a civilian. Place it on its own reachable square with a path to shelter. The Battle grid marks it with **!**. An ally can spend an action on the pen to free the captive. **Freed from detention**, **Sheltered**, and **Detained** can each drive story consequences. Kiln Court uses them for Pella and the hearing at the House of Measures.

For a flooded settlement, choose **Village** as the environment and **Lowwater Camp** under **Map scenery**. The evacuation shelter follows the objective marker. A skiff and short mooring appear beside it when the board has a nearby stretch of unobstructed shore. Draw water to the north or south edge to continue the channel beyond the playable grid.

Choose the **Road** environment and **Bent Mile** scenery for a weigh station and flour wagons. Paint a path square between two wall tiles and leave both approaches clear to place the raised toll boom. Nearby close-up fights use the same checkpoint.

On a battlefield or tactical atlas, open **Story → Tile events** and enable **Place a supply post under threat**. Set its name and earliest enemy phase, and pick a mobile, named enemy present on all difficulties. **Reinforcements wait on arrival** delays attacks and raids until the following enemy phase. Give the post its own tile and a walkable route from both sides. The post can use the same **Refill the visiting ally’s field tonics** and dialogue settings as other tile scenes. **Battlefield consequences** can respond to securing the post or to an enemy raid.

In an opening **Battlefield consequence**, select a post under **Change Supply Raid** and set its **Alternate Raid Phase**. The new date applies when the earlier event matches. The war council and terrain card show the resulting date after retry pressure and the raider’s arrival are taken into account. Choose **None** to restore the post’s regular schedule.

Enable **Place a field armory** on its own accessible tile. Give the armory a name, set a price from one to five forge ingots, and choose up to four distinct specialty weapons or staves. The site dialogue plays when a recruit buys an item. Use **Battlefield consequences** to let the purchase affect later scenes. Turn on **Field armories** and **Supply convoy and trading** in Rules before playtesting the shop.

To conceal an armory, make a dialogue-only tile event on a different reachable square. Select that event under **Reveal Armory After Reading**. The chest, map entry, and **Visit** command appear once an ally finishes an action and reads the clue. Choose **Always available** for a shop players can visit as soon as they reach it.

Use Preview score in Battle to listen to the selected chapter theme. Calm and Ablaze share the same playhead. Close the preview to return to your draft.

Drag to paint a continuous line with the terrain brush. Leaving and reentering the board starts a fresh line in the same stroke. Undo terrain and Redo terrain reverse whole brush strokes. On the focused Battle grid, use Command-Z or Control-Z to undo and add Shift to redo. When **Resize map** reduces a dimension, the preview marks discarded tiles in red and counts marked locations beyond the new edges. Resizing starts a fresh terrain history for that chapter.

Open **Map overview** beside the zoom controls to see the whole chapter. The gold outline shows the area in the editor’s current view. Click a tile, or move with the arrow keys and press **Enter**, to center the grid there at the same zoom.

Use Edit terrain rows in Battle to copy or paste the full grid as text. Each character represents one tile, and the dimensions match the current grid. Apply terrain records one undoable edit. Deployment, objectives, scene positions, and inherited route terrain keep their current placement.

Switch on **Fill connected area**, then point to a tile or use the arrow keys on the grid. The outline and tile count show what the brush will replace. Click or press **Enter** to apply the fill. The fill stops at different terrain and inherited route tiles. **Undo terrain** reverses the whole fill.

Choose **Copy terrain area** from the Battle grid’s brush menu and select opposite corners. On this chapter or another, choose **Paste terrain area**. Use **Rotate 90°** to turn the copied tiles clockwise or **Flip horizontally** to mirror them from left to right. Point to the upper-left tile to preview the placement, then click or press **Enter**. Each paste can be undone as one edit. Deployment positions, objectives, tile events, and inherited route locations keep their assignments. Press **Escape** to return to the terrain brush.

Use Move placement to relocate a deployment tile or enemy with its equipment, level, strategy, and arrival settings. Select another placement to swap their tiles. Right-click or press Escape to cancel the selection.

Use Copy placement to repeat an enemy or deployment position on empty passable tiles. Enemy copies keep their equipment, level, Hard assignment, and arrival settings. Click more tiles to repeat the same source, or press Escape to clear the selection.

Place up to twelve deployment tiles per battle. The war council and section rallies use that chapter’s capacity. The Positions screen previews the authored map and its prepared enemies. Select two numbered tiles or two names in the list to swap their positions.

For a seize battle, use Extra standard in Battle to add more objectives. Win by holding every standard at once with standing allies. Right-click or press Backspace to remove an extra standard. The Battle grid, Positions screen, and war table show all required tiles. During battle, the objective shows how many are held. Press **G** to locate a single standard or cycle through several. Check campaign flags standards cut off from deployment.

On the tactical field, the flag rises and changes color when a company takes the square. The neutral flag hangs lower. Fog hides the flag where the company has no current sight. At Cinderford, the nearest flag in sight can appear beside the fighters in a close-up. At the bridge, its pole stays on the bank and the cloth carries its motion through the cut and back.

In a commander battle, **Find commander [G]** jumps to a commander in sight and cycles through them when more than one is visible. The field chart marks the same positions. A commander hidden by fog keeps their position concealed until scouted.

On a seize map, turn on **Defend the Standards** and set **Enemy Phases to Hold** to one, two, or three. Have a standing ally on every standard at the start and end of each enemy phase. A phase that starts or ends with a standard unheld resets progress. Action saves keep the phase in progress and the number already completed. Choose **Open drafts → Copy The Second Watch → Play chapter** to defend the Cinderford landing and ford through two phases.

Choose **Defend a position** under Objective to create a timed defense. Use the **Objective** brush to mark a passable tile and set the **Phase limit**. The company wins by keeping enemies off that tile for the required number of enemy phases or by defeating every enemy and its reinforcements. An enemy who takes the tile wins immediately. The tile can be left unoccupied, but pursuing enemies will move toward it. Enemy deployments and reinforcement markers belong on other tiles. During battle, choose **Inspect defense** or press **G** to find the position. To try a complete example, choose **Open drafts → Copy Riverwatch → Play chapter**.

In Story, add a phase scene and choose When a standards defense begins to play it as the company starts its first defense. The scene plays before the enemy acts. Its action save remembers when the dialogue has finished.

Use **Battle dialogue** at the top of **Story** to jump to the phase scene controls. Choose **Weather** to require scheduled rain or snow. Set the schedule under **Battle** and enable its rule under **Rules**. The scene plays once when its turn and phase or battlefield event coincides with that weather. Chapter seven of **The Roads Between** has an example on player turn three during the Windscar snowstorm.

Under **Story → Tile events**, choose a recruit in **Personal visit** to write dialogue for them when they finish an action on that tile. Choose another recruit to write a separate version. **Remove visit** clears the selected recruit’s version. The lamp, recruit, or other tile effect is shared across versions. Visitors with no lines use the standard scene. If the tile has only personal dialogue, it waits for a recruit with a scene. Windscar’s ravine waylamp has a scene for Una.

Enable **Enemy scouting** under **Rules** to make enemies share sight on chapters that support fog. Rangers, marked ridges, fog-blocking terrain and heavy rain all affect the squares they can scout. In **Battle**, **Enemy sight** marks the opening enemy formation’s coverage. **Weather on turn** applies the chosen rain schedule to those same placements.

In Encounters, choose Arrive to contest the standards for a reserve you want to send in when that defense starts. It deploys at the start of the enemy phase and can act right away. The reserve uses its normal arrival time whenever the chapter uses immediate capture.

On the war table, the camera pulls back as those reserves settle onto the chart. The overview fits the window as you resize. Press Tab to skip the arrival and return to the battle view.

Preview deployment lists the enemies on the opening board and the reserves that join later. It shows when each reserve will arrive, its marked tile, and how retry pressure changes its stats and held tonics.

In Encounters, set a chapter’s Hard enemy bonuses for maximum HP, attack, speed, and defense. These apply to the on-map enemies and later reinforcements when Harder enemy forces is enabled. Retry pressure still adds its own bonuses and uses the rally chapter’s settings after a section restart.

Use Hard only on a selected enemy to move it between difficulty groups. Its position, equipment, and arrival stay with it. The commander deploys in every difficulty.

Open **Encounters → Enemy arrivals** to read the reserve schedule in phase order. Choose **Hard** to include its additional troops. The list shows reserve tiles, signal and crossing triggers, standard defense, summoners, and changes from earlier events. Arrivals that depend entirely on a field event appear under **Field triggers**. Select a reserve to jump to its orders. The difficulty choice controls this list and can be changed without editing the draft.

Choose **View on map** to check the landings against the opening deployment. **Wave** filters by phase or field trigger. A number shows the planned turn, `?` marks a field trigger, and an arrow marks an alternate route from an earlier event. Hover over a marker or move the keyboard cursor to it to read the reserve’s name and timing. **View as list** returns to the same difficulty.

Set Retry deployment on an enemy who starts on the map to choose whether they advance as a raider. Class default uses the campaign’s usual raider classes. The commander stays at their deployment tile during retry preparation. Timed reinforcements enter on their assigned phase.

Preview deployment compares the chapter’s initial enemies at pressure zero with a chosen pressure. The list includes positions, combat stats, and held tonics. It uses the authored chapter, its Hard settings, and a fresh company, with the same preparation rules as a playtest.

Choose **View on map** to see where raiders start at the selected pressure. A hollow circle marks each moved raider’s original square, and an arrow points to the prepared position. Hover over either square or inspect it with the arrow keys to compare HP, attack, and held tonics. **View as list** returns to the same pressure and includes scheduled reserves.

When chest or supply raids are enabled, **Raid orders** compares the phase at pressure zero with the phase at the chosen pressure. On the map, inspect a gold diamond at a chest or supply post to read its order. At the Bent Mile, pressure one advances the toll chest raid from enemy phase four to three. The Foraging gang still arrives on enemy phase three for the flour shed.

The story workspace edits the chapter name, location, briefing, opening, and closing. Authors can also place dialogue at the start of a chosen player or enemy phase. An unfinished scene resumes when its battle is loaded. Dialogue lines use the campaign roster and portrait catalogue. The company workspace edits recruit names, introductions, classes, base stats, arrivals, epilogues, and initial deployment. Add up to sixteen recruits with their own identities and a catalogue appearance. Use the recruit ID shown in the picker when you write their dialogue. The Bonds workspace pairs recruits, sets the chapter and points required for each rank, and edits its conversations and shared epilogue. The company earns those points in battle and reads the scenes at camp. Campaign settings record the draft’s default experiment switches.

Choose **Company → Recruit arrivals…** to find a recruit by name, class, or arrival. Enter a chapter number to see the planned joins, battlefield talks, and recruitment sites for that chapter. Search `legacy` for arrivals that depend on permanent losses. In **The Roads Between**, search `Linnet` to see the early talk with Meret at Pale Weir and the scheduled arrival at Scribe’s Close. Selecting a result opens that recruit’s record while keeping the editor on the current chapter.

On a battlefield with fog support, choose **Schedule nightfall** in Battle and set its first turn. Enable **Nightfall** and **Fog and scouting** under Rules. To compare the company’s coverage before and after dark, enable the starting sight preview and change **Sight on turn**.

Use the **High ground** brush on plain, path or hill tiles to paint raised terrain. Marks appear in the editor, and the **High ground** rules switch raises those tiles and applies uphill and downhill combat effects in battle. The brush is available on battlefield maps.

Use **Schedule a field hazard** to place a flood surge or steam vent. Set the first enemy phase, the interval and the HP loss, then mark passable squares with **Hazard tiles**. For a flood surge, **Current direction** can carry a grounded fighter one tile to a clear, passable landing. A tile scene can stop the bursts. **Flood surges** and **Steam vents** are independent campaign switches. To move the first burst based on an earlier battlefield event, set **Alternate first hazard phase** on one opening consequence under **Story**. The hazard keeps its interval and damage.

In a battlefield’s tile scenes, place a floodgate control on a reachable bank. Set the direction and the number of water tiles the deck spans. Its far end needs a passable bank. Enable **Gates and drawbridges** to make the command available during battle. The tile scene can also supply the dialogue read when the deck is lowered.

To make a crossing that the company can destroy, place a tile event on an existing bridge tile, enable **Place a breakable structure**, and select **Bridge deck**. Leave fixed objectives, reserves and other events off that tile. With **Breakable walls** on, an ally in weapon range can spend an action to strike it. The final strike turns the bridge tile into water and can trigger a battlefield consequence.

An authored gate on a blocked land tile can also be opened with the **Latch staff**. Enable **Staff invocations** and **Gates and drawbridges**. Use **Company → Starting equipment** to give the staff to a Warden in the draft. **Release latch** shares the winch’s tile scene and any linked story consequences.

Give a Warden the **Briar staff** under **Company → Starting equipment** to use **Raise brambles** with **Staff invocations** enabled. Open outdoor plain and path tiles can take the patch. It lasts through the enemy phase and is available as cover to both armies.

In **Story → Personal encounters**, choose a recruit and write what they say the first time they face the commander or heal an ally on that map. You can set a portrait expression and add a reply. The encounter becomes available as a condition under **Battlefield consequences**, so a later opening, closing, or epilogue can refer back to it.

In **Story → Battlefield conversations**, pick two company members and write their dialogue. With **Battlefield conversations** enabled in the campaign rules, either person can start it from an adjacent tile. The speaker spends their action. Choose **Spoke in battle** under **Battlefield consequences** to use the conversation in a later chapter. Meret and Linnet’s conversation at Scribe’s Close opens a footbridge at Mill Gate.

Seize, Defend, and Survive chapters can branch on **Commander survived the victory** or **Commander fell before victory**. Choose the condition under **Battlefield consequences** for a closing scene or a later chapter. The Roads Between uses survival scenes at Lowwater and Needle Weir and both outcomes at the final council. The northern ridge goes around Vey’s javelin range, and holding both flags with her alive changes who takes the first bridge watch.

An opening consequence can also place a bridge at deployment. Under **Battlefield consequences**, choose the earlier battle event and set **Bridge ready at deployment**. The list offers straight spans of one to six water tiles between walkable banks. Gates and winches keep their own crossing controls. The bridge carries both armies whenever the chosen condition holds.

To make a locked chest depend on an earlier battle, add it as a tile event and choose it under **Stock chest at deployment** in an opening consequence. A chapter can give each chest one delivery condition. The chest, key and contents are available only when that condition holds and **Locks, keys and theft** is enabled. Kiln Court uses **Enemy escaped with · East toll chest** from the Bent Mile to stock the impounded chest on the drying floor.

To carry a prisoner into a later battle, give the civilian in the later chapter a holding pen under **Tile events**. In an opening consequence, select the earlier event and choose the civilian under **Prisoner held at deployment**. With **Escort civilians** enabled, the matching outcome starts the civilian in their pen. A ready ally can free them and escort them to shelter. Each prisoner can have one opening condition. The sheltered civilian then becomes available as a source for another consequence.

For a chapter with evacuation exits, **Withdrew with wounded left behind** is available under **Battlefield consequences**. It records an explicit **Emergency withdrawal** separately from the route taken. Use it in that chapter’s closing or a later opening. Turn on **Evacuation objectives** and **Emergency withdrawal** in Rules to try the choice in a draft.

An opening consequence can also **Change reserve arrival**. Choose an existing named enemy with a timed arrival. Set **Arrival X** and **Arrival Y** to change the approach, or set **Arrival turn** to bring the wave in earlier or later. Zero keeps the original turn. You can change both. The reserve keeps its original player or enemy phase and difficulty group. Give each reserve one alternate arrival. At Charter Steps, the Mill Gate lease roll moves the Watch relief from enemy phase three to five. At the Council War Table, the stolen counterproof sends the Hard-mode outriders down to the mill stream.

In **Encounters**, give a regular enemy a **Safe conduct event** key. The key must be unique within the chapter and can use letters, digits and underscores. Start it with a letter or underscore. In **Story**, choose **Granted safe conduct to [enemy name]** for a closing or later opening consequence. Add **Surrender dialogue** to give the same enemy a line to speak before the player chooses terms. Enable **Field surrender** to try it in battle. At Kiln Court, granting the surgeon safe conduct delays the Road patrol at Lantern Quay by one turn.

For a seize battle with one commander and a standard that must be held through an enemy phase, set **Allow a commander’s ceasefire** on an opening consequence. Choose the earlier event that makes the commander willing to hear terms. With **Field surrender** on, a ready ally beside the commander can spend an action to propose the ceasefire once every standard is held. Add a closing consequence for **Accepted a commander’s ceasefire** to show what the agreement changes.

In **Company**, choose a battle under **Battle remembered in epilogue** to add a passage to that recruit’s ending. Write the survivor passage, the memorial, or both. The passage appears when the company completed the chosen event. A surviving recruit can have both a Rank A ending and a battlefield passage. Removing the source chapter clears the link. If you delete the event itself, the editor asks you to choose a replacement before starting the campaign.

Use Edit loss dialogue to give a line an alternate if its speaker or a required recruit has fallen. This applies to chapter scenes, battle dialogue, section scenes, and legacy arrivals. The game uses the first alternate whose speaker and required recruits are still alive. Edit the original line in the same dialog to keep its conditions.

Use **Preview after losses** to select one or more fallen recruits and check which lines survive. In Chapter 1, select Oren to hear Lyra deliver the evacuation briefing. The simulation is local to that preview.

Choose **Preview dialogue** below a scene to read the current draft with its names, portraits, and game dialogue controls. This also works for bond scenes and drafts with unfinished battles. Press **Esc** or choose **Return to editor** to resume editing at the same place.

Dialogue art follows the chapter’s environment when you reorder chapters. War-table scenes show the campaign atlas, including any chart imported in Route.

In Story, use Add tile scene to give a battlefield location its own dialogue. The Battle grid marks those tiles. A standing ally triggers the scene after finishing an action there, and the terrain card shows whether dialogue is still available. If you load a saved action that triggered an unfinished scene, it plays before you resume battle. On a war table, link a scene to an earlier Route pin to follow that pin and use its location art in the game and editor preview. Deleting the linked chapter keeps the scene on its last tile.

Enable Refill the visiting ally’s field tonics on a tile scene to bring that ally’s supply back to two. Hallow Abbey uses this in the Valley campaign draft. A cache without dialogue stays available until an ally who needs tonics finishes an action there.

In battle, a small marker shows each unused site. Green crosses mark tonic caches. The marker disappears after the site is used.

The chapter picker and editing controls sit above the Battle, Encounters, Story, Route, Company, Bonds, and Rules workspaces. Click the illustrated chart in Route to place the active chapter’s pin, or use the percentage fields for precise positioning. Save draft keeps a local copy. Transfer JSON lets you open or save a campaign file on your device, and also accepts pasted JSON. Playtest can start at the first war council or the selected chapter. If another chapter is unfinished, Test this battle still opens a ready chapter with its own save. A single-battle test returns directly to the editor after victory.

Use Copy in Open drafts to start a separate edition of a saved campaign. Use Remove to free its place in the library.

To bring one chapter into the draft you are editing, select the chapter it should follow. Open **Open drafts**, choose **Use chapter…** under the source draft, and pick the chapter to copy. The copy keeps its map, placements, story, and chapter rules. It uses the destination campaign’s company, global rules, and route atlas. Earlier event links still need their source chapters in the destination campaign. Check those links in Story before starting a playtest. Choose **Save draft** when you want to keep the change. The source draft stays as it was.

Check campaign lists the battles that need edits and flags required standards, defense positions, and ink wells that are cut off. Select a chapter to open its Battle workspace, or choose the button below a route warning to focus the exact square. Jumping to an ink well also turns on the Ink well access overlay. You can still test a disconnected objective while you work on the map.

In Rules, Playtest setup lets you override the combat seed or choose a starting level of retry pressure. Enable Enemies prepare after resets to set the starting pressure. A saved draft remembers its selected chapter and setup when you save or start a playtest. Each setup opens its own playtest save. The campaign JSON carries the campaign rules while the local library remembers these playtest choices on this device.

To share a reproducible setup, choose **Transfer JSON → Include playtest setup in saved file**, then **Save JSON file**. Opening that file restores the selected chapter, seed setting, and starting retry pressure. Select **Play from start** or **Play chapter** to begin a fresh playtest with those settings.

**Story → Linked chapters → Play with earlier events…** remembers the events and fallen allies from your last test. Reopen it and choose **Resume test** to use that checkpoint again. Save the draft to remember the choices in the library. If you share the selected chapter with **Include playtest setup in saved file**, the recipient can open the same dialog and start with those choices.

Enable **Enemies prepare after resets** in Rules to set the effect of each point of retry pressure. The defaults add 2 maximum HP and 1 attack per enemy, spend one of each enemy’s two tonics, and give each raider up to one move before deployment. Set individual effects to zero to test them independently. These bonuses apply alongside the chapter’s Hard bonuses. The preparation screen and Debug report use the authored values.

Enable **Sacrifice costs & openings** in Rules to set the allied attack bonus, the recovery HP penalty, and the tonics returning allies start with. The defaults are +2 attack, 4 HP missing, and one tonic. Set the attack to zero to test recovery by itself. Set the HP penalty to zero and tonics to two to test the opening by itself.

Enable **Death’s door & rescue** in Rules to give downed allies one to four player phases for treatment. The default is two. Rescue pauses the countdown, and staff healing revives the ally. The battlefield badge shows the remaining phases. Enable **Stabilize wounds** to let a nearby ally spend one action and one field tonic on the patient’s last phase, extending the deadline by one phase.

In a full campaign playtest, open **Options → Debug mode** to branch from the current war council or battlefield. Try enemy pressure, a different seed, or an ally’s fall in a separate Debug save for that draft. The Debug report compares the draft’s own enemies and rally chapters. Turn Debug mode off to restore the position where you enabled it.

## When the map becomes a battlefield

The reveal uses the same illustrated valley shown during campaign briefings. Deploying for the late route battle opens on the familiar chart from directly overhead. The camera tilts toward the war table as the grid spreads from the capital and the army pieces arrive. Paper rustles as the chart opens, and a wooden contact sounds as the first piece settles. The score continues on the same playhead. Click or press Tab to move directly to the tactical view. Drawn roads become cheap approaches, mountain passes use hill movement, marked crossings carry troops over otherwise blocked water, and the illustrated capital becomes the objective stronghold.

Use **Atlas note** in Route to add a short survey entry to a chapter’s briefing. Players can read it after reaching the chapter and see it again from the late battle’s atlas. The original chart has survey entries at Reed Crossing, Hallow Abbey, Old Aqueduct, and Starfall. Notes you write follow their chapters if you move or reorder their pins.

On a war table, select **Reveal origin** in the Battle tools and choose the tile where the tactical grid should first appear. The same point closes the chart after a victory. Right-click or press Backspace to restore the default. The reveal defaults to the primary standard in a seize battle and the marked position in a defense battle.

Choose **Preview atlas reveal** in Battle to watch the current chart unfold with your selected origin, standards, and starting company. Use **Replay reveal** to see it again, or press **Esc** whenever you want to return to the editor.

The route battle keeps the existing classes, weapons, forecasting, and rules switches. Allied sprites stand on octagonal counters and enemy sprites stand on hexagonal counters. Each piece represents a company led by a character. Miniature crossings, abbeys, forests, hills, and strongholds rise with the grid at reached sites. Their tiles come from the same chapter pins used on the route screen and the terrain card gives their names. The close-up shows the commanders and the terrain where their pieces met. The original score, “The Roads Between,” moves from Calm to Ablaze on the same playhead during each exchange. Earlier route screens hint at the grid with a faint cartographer’s scale.

The editor offers a Valley war table chapter template. Its terrain and markers use normalized coordinates on the same route illustration, so the route pin and the authored board align at different window sizes. In Poem, open Route at Crown Approach and choose Unroll the war table. That encounter brings the current company, formation, bonds, and trial state into a separate playtest save. Choose Save and return to route to leave it, then Resume the war table to pick up where you stopped. Each chronicle has its own optional war-table save. That encounter treats the Valley as its section rally. In the full **The Roads Between** campaign, the Valley battle belongs to the section that starts at Starfall. The section restart rule applies with permadeath enabled.

To carry an earlier location into a war table battle, set its terrain in Route. Moving that chapter’s pin moves the terrain on each later table. The Battle grid marks inherited tiles and names them when inspected. If entries share a tile, the latest preceding chapter with assigned terrain takes priority. The table keeps the terrain painted under each inherited tile so the paint returns if the pin moves or the assignment is cleared. The seize objective keeps its painted terrain.

Close-up battles at reached war-table sites can bring back local scenery. Reed Crossing’s tollhouse returns on its bridge tile, and Kingsroad’s bridge overlooks the canal and cargo hoist. Hallow Abbey brings back its floor mosaic and any memorial lamps. Windscar Pass shows the ridge and signal fires, and the capital stronghold uses the raised gate.

Route briefings show each reached location’s survey mark. The same marks appear in the editor’s war-table overlay and on the battlefield’s terrain card. Choose Next landmark or press L to inspect places from earlier chapters in campaign order. Use Index beside Next landmark to jump directly to a named place. Locations sharing a tile have separate entries in the index.

During a war-table battle, press **V** or select **Atlas** to reread the earlier briefings. **Show battle grid** overlays the terrain and standards. **Show units** marks your company, foes, downed allies, and control of the standards. **Show enemy reach** shades tiles enemies can attack from their current positions, including after they move. With any layer on, select a tile with the pointer or use the arrow keys with the atlas focused to see its occupants, health, and standard holder. With enemy reach on, the readout also gives the number of enemies that can attack that tile. Open the atlas with a ready ally selected to trace legal routes and see their movement cost. **Inspect selected tile** returns to the battlefield at its survey mark.

Choose **Replay reveal** in the battle atlas to watch the chart become the battlefield again. Click or press Tab to skip. The scene returns to the current camera and selected unit.

Resizing during the atlas reveal or victory keeps the board in view from Home. If you resize in the atlas, battle menu, or Options, returning to battle fits Home to the new size. A manual pan or zoom stays where you left it.

The atlas remembers its layers while you move between it and the same battlefield. Loading a battle opens the atlas with all layers off.

When a defeat sends the company back to an earlier chapter, **Preview rally company** lists the starting deployment, available reserves, and permanent losses before regrouping. The same preview is available in **Review losses** if ending the phase would cause that retreat.

With reset pressure enabled, **Compare enemy preparations** shows changes to starting positions, combat stats, held tonics, and raid dates. In **Rules**, set **Raid phases advanced** to choose how many phases each pressure point removes from a chest or supply raid order. Set it to zero to keep authored dates. Orders start no earlier than the first enemy phase in which the raider can act.

Use Reuse this environment on later war tables in Route to give the tile that chapter’s close-up surroundings and ambience. For chapters with a named Map scenery setting, nearby land encounters can also use that scenery. Built-in locations including Glass Harbor and Starfall offer their original arenas by default. The war-table overlay names the chosen arena. Use Preview arena below the overlay to open the actual close-up scenery at that pin. When several eligible pins share a tile, the latest preceding chapter supplies it.

Choose a battle in the War-table overlay in Route to see its effective terrain and seize objective over the atlas. The readout follows the selected pin. Moving a pin or changing its inherited terrain updates the overlay as you edit.

Choose a later seize battle in the overlay and switch on Require this pin as a standard to make that location part of the victory condition. Its standard follows the pin when it moves. Deleting the linked chapter leaves a standard on its last tile.

Use Open atlas image in Route to use your own PNG or JPEG for a campaign. The picker accepts images up to 6 MB and 8 megapixels. Poem centers the image in a 3:2 crop, sizes it to 1,200 by 800 pixels, and stores it inside the campaign JSON. The route screen and war tables use the same picture. Place chapter pins and paint the table’s terrain against that picture.

Use Add blank war table in Route to paint your own geography. It inserts a battle after the selected chapter and opens a 24 by 16 grid on the current atlas. Use Width, Height and Resize map to change it up to 48 by 36 tiles. Zoom in enlarges the tiles around the highlighted square. Middle-drag to pan, use the arrow keys to move the highlight, or choose Fit map to see the whole grid. The base grid starts with a stronghold objective and plain terrain. Earlier route pins stay at the same place on the illustration and supply terrain, standards and linked scenes to their corresponding tiles on the resized board.

## Game data and playtest

A campaign document contains its format and version, title, ordered chapters, roster settings, bonds, and defaults. Chapter entries carry the campaign fields for terrain, deployments, encounters, objectives, music, and scenery alongside their story scenes. The editor resolves stable recruit arrival and bond chapter keys to chapter indices when it makes a runtime copy. Removing a chapter moves those arrivals and conversations to the next surviving chapter, or the previous chapter if it was the finale. Each playtest runs against its own copy and saves independently of the normal campaign.

Verification covers draft import and export, chapter edits and arrival remapping, editor layout at narrow widths, a complete two-chapter playtest, and a turn on the valley grid. The world-map encounter must use the same image as the route view and enter its tactical and 3D combat paths through the normal controls.

Open **Edit line details** in a dialogue panel to choose the speaker’s portrait expression. The dropdown lists the faces painted for that recruit’s appearance. The text editor shows a cue as `recruit_sable [concerned] | Ada went back?`. The same notation works in alternate dialogue after losses. Leave out the brackets for the neutral portrait.

Use **Backdrop** in the same dialog to choose **Riverside inn** for a line. The cue appears as `{folio_inn}` after any expression. A surviving alternate uses the line’s backdrop unless it names its own. Choose **Chapter art** to restore the chapter’s painting. **Preview dialogue** shows the backdrop change in sequence.

Open **Story → Guest speakers** to give a civilian or other story character a name and an optional PNG or JPEG portrait. Use the displayed ID in dialogue, such as `guest_01 | I’ve left an empty chair by the door.` The speaker and portrait travel with the exported campaign. **Preview dialogue** shows them before playtest.

In **Encounters**, choose **Guest art** for a commander, regular opponent or reserve. The guest’s portrait appears in dialogue, enemy inspection, combat forecasts and close-up health panels. Select **No guest art** to clear the link. A guest can be deleted after removing their dialogue and encounter references.

In **Story → Guest speakers → Map sprite…**, save a PNG template and draw over its poses. Import the finished transparent 512 × 256 PNG to use all 32 frames for the linked opponent. The sheet travels with the exported campaign and plays on the tactical map and in Quick Map. Choose **Use catalogue** to restore the linked outfit’s map sprite.

Add a **First exchange** line to give that opponent something to say when they first fight a company member. It plays before the exchange in close-up and Quick Map. The action save records the line, and Phase Recall or a fresh attempt lets you hear it again. Keep it to one line of up to 144 characters.

Choose an **Appearance** from the fitted looks available for the enemy’s class. It sets their portrait, directional map sprites and 3D outfit. Guest art can supply a portrait and map sprite for the outfit.

## Snowfall

Enable **Snowdrifts** under **Rules**. In **Battle**, choose **Schedule snowdrifts**, set the first snowy turn and duration, and add an optional briefing note. The **Snowdrifts** brush marks the plain, hill and forest tiles that cost one extra movement when the snow comes in. Right-click or press Backspace to remove a mark. Clear an existing rain schedule before adding snow to the same battlefield.

Enable **Snow shortens scouting range** to reduce ordinary unit sight by one tile while the snow falls. Signal lamps and staff light keep their full range. Above the map grid, choose **Starting sight** or **Enemy sight**, then set **Weather on turn** to preview the corresponding formation in clear weather or snow.

Enable **Crosswinds** under **Rules**. In **Battle**, choose **Schedule crosswinds** and set the first windy turn and duration. Enter the map coordinates of the area’s top-left tile, then its width and height. A reedwing entering each blue square spends two movement during the wind. Ground units use their usual costs. Cropping a battlefield trims the area to the new map bounds.

Choose a dialogue-only tile event under **Windbreak** to let a grounded ally shelter the area for the rest of the battle. Connect the site to the deployment area by a route a ground unit can use.

Select a tile and open **Preview arena**. Toggle **Scheduled snow** to compare the clear arena and the first snowy turn, including drifts near the selected tile and the storm ambience. Return to the editor to resume work on the same tile.
